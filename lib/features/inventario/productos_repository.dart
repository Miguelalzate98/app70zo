import 'package:drift/drift.dart';

import '../../core/bitacora/bitacora.dart';
import '../../core/database/database.dart';
import '../../core/database/ids.dart';
import '../../core/errores.dart';
import '../../core/utils/formato.dart';
import '../../core/utils/jornada.dart';
import 'calculos.dart';
import 'tipo_movimiento.dart';

/// Un producto con su categoría y su stock (suma de movimientos).
class ProductoConStock {
  const ProductoConStock({
    required this.producto,
    required this.categoria,
    required this.stock,
    required this.cantidadMovimientos,
  });

  final Producto producto;
  final Categoria categoria;
  final int stock;
  final int cantidadMovimientos;

  EstadoStock get estado => estadoStock(stock, producto.stockMinimo);

  /// Todavía no se le ha hecho el conteo inicial.
  bool get sinConteoInicial => cantidadMovimientos == 0;

  /// Lo que vale el stock a precio de costo.
  int get valorCosto => stock > 0 ? stock * producto.costoUnitario : 0;

  /// Lo que se recibiría vendiendo todo el stock a su precio de venta.
  int get valorVenta => stock > 0 ? stock * producto.precioVenta : 0;
}

/// Lo que se escribe en el formulario de un producto.
class DatosProducto {
  const DatosProducto({
    required this.nombre,
    required this.categoriaId,
    required this.presentacion,
    required this.unidadesPorCaja,
    required this.costoUnitario,
    required this.precioVenta,
    required this.stockMinimo,
  });

  final String nombre;
  final String categoriaId;
  final String presentacion;
  final int unidadesPorCaja;
  final int costoUnitario;
  final int precioVenta;
  final int stockMinimo;
}

/// Un movimiento con el nombre de quien lo registró.
class MovimientoConUsuario {
  const MovimientoConUsuario(this.movimiento, this.nombreUsuario);

  final Movimiento movimiento;
  final String? nombreUsuario;
}

// ---------------------------------------------------------------------------
// Categorías
// ---------------------------------------------------------------------------

class CategoriasRepository {
  CategoriasRepository(this._db, this._bitacora);

  final AppDatabase _db;
  final Bitacora _bitacora;

  Stream<List<Categoria>> observarTodas() {
    final consulta = _db.select(_db.categorias)
      ..where((t) => t.eliminadoEn.isNull())
      ..orderBy([
        (t) => OrderingTerm.asc(t.orden),
        (t) => OrderingTerm.asc(t.nombre),
      ]);
    return consulta.watch();
  }

  Future<void> crear(String nombre) async {
    final limpio = _validarNombre(nombre);
    await _db.transaction(() async {
      await _verificarNombreLibre(limpio);
      final ordenMaximo = _db.categorias.orden.max();
      final fila = await (_db.selectOnly(_db.categorias)
            ..addColumns([ordenMaximo]))
          .getSingle();
      final id = nuevoId();
      await _db.into(_db.categorias).insert(
            CategoriasCompanion.insert(
              id: Value(id),
              nombre: limpio,
              orden: Value((fila.read(ordenMaximo) ?? -1) + 1),
            ),
          );
      await _bitacora.registrar(
        entidad: 'categoria',
        entidadId: id,
        accion: 'crear',
        descripcion: 'Agregó la categoría "$limpio"',
      );
    });
  }

  Future<void> renombrar(Categoria categoria, String nombre) async {
    final limpio = _validarNombre(nombre);
    if (limpio == categoria.nombre) return;
    await _db.transaction(() async {
      await _verificarNombreLibre(limpio, exceptoId: categoria.id);
      await _escribir(categoria.id, CategoriasCompanion(nombre: Value(limpio)));
      await _bitacora.registrar(
        entidad: 'categoria',
        entidadId: categoria.id,
        accion: 'actualizar',
        descripcion:
            'Renombró la categoría "${categoria.nombre}" a "$limpio"',
      );
    });
  }

  Future<void> cambiarActivo(Categoria categoria, bool activo) async {
    if (categoria.activo == activo) return;
    await _db.transaction(() async {
      if (!activo) {
        final productosActivos = await (_db.select(_db.productos)
              ..where(
                (t) =>
                    t.categoriaId.equals(categoria.id) &
                    t.eliminadoEn.isNull() &
                    t.activo.equals(true),
              ))
            .get();
        if (productosActivos.isNotEmpty) {
          throw ErrorValidacion(
            'La categoría "${categoria.nombre}" tiene '
            '${productosActivos.length} productos activos. Cámbialos de '
            'categoría o desactívalos primero.',
          );
        }
      }
      await _escribir(categoria.id, CategoriasCompanion(activo: Value(activo)));
      await _bitacora.registrar(
        entidad: 'categoria',
        entidadId: categoria.id,
        accion: activo ? 'activar' : 'desactivar',
        descripcion: '${activo ? 'Activó' : 'Desactivó'} la categoría '
            '"${categoria.nombre}"',
      );
    });
  }

  String _validarNombre(String nombre) {
    final limpio = nombre.trim();
    if (limpio.isEmpty) {
      throw const ErrorValidacion('El nombre no puede quedar vacío.');
    }
    if (limpio.length > 40) {
      throw const ErrorValidacion('El nombre debe tener máximo 40 caracteres.');
    }
    return limpio;
  }

  Future<void> _verificarNombreLibre(String nombre, {String? exceptoId}) async {
    final consulta = _db.select(_db.categorias)
      ..where(
        (t) =>
            t.eliminadoEn.isNull() &
            t.nombre.lower().equals(nombre.toLowerCase()),
      );
    if (exceptoId != null) consulta.where((t) => t.id.equals(exceptoId).not());
    if ((await consulta.get()).isNotEmpty) {
      throw ErrorValidacion('Ya existe la categoría "$nombre".');
    }
  }

  Future<void> _escribir(String id, CategoriasCompanion cambios) async {
    await (_db.update(_db.categorias)..where((t) => t.id.equals(id))).write(
      cambios.copyWith(
        actualizadoEn: Value(DateTime.now()),
        pendienteSync: const Value(true),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Productos
// ---------------------------------------------------------------------------

class ProductosRepository {
  ProductosRepository(this._db, this._bitacora);

  final AppDatabase _db;
  final Bitacora _bitacora;

  /// Todos los productos con su stock, ordenados por categoría y nombre.
  /// Se actualiza solo cuando cambia un producto o un movimiento.
  Stream<List<ProductoConStock>> observarConStock() {
    final productos = _db.productos;
    final categorias = _db.categorias;
    final movimientos = _db.movimientos;

    final suma = movimientos.cantidad.sum();
    final cantidad = movimientos.id.count();

    final consulta = _db.select(productos).join([
      innerJoin(categorias, categorias.id.equalsExp(productos.categoriaId)),
      leftOuterJoin(
        movimientos,
        movimientos.productoId.equalsExp(productos.id) &
            movimientos.eliminadoEn.isNull(),
        useColumns: false,
      ),
    ])
      ..addColumns([suma, cantidad])
      ..where(productos.eliminadoEn.isNull())
      ..groupBy([productos.id])
      ..orderBy([
        OrderingTerm.asc(categorias.orden),
        OrderingTerm.asc(categorias.nombre),
        OrderingTerm.asc(productos.nombre),
      ]);

    return consulta.watch().map(
          (filas) => [
            for (final fila in filas)
              ProductoConStock(
                producto: fila.readTable(productos),
                categoria: fila.readTable(categorias),
                stock: fila.read(suma) ?? 0,
                cantidadMovimientos: fila.read(cantidad) ?? 0,
              ),
          ],
        );
  }

  Future<Producto> crear(DatosProducto datos) async {
    final limpio = _validar(datos);
    return _db.transaction(() async {
      await _verificarNoRepetido(limpio.nombre, limpio.presentacion);
      final producto = await _db.into(_db.productos).insertReturning(
            ProductosCompanion.insert(
              nombre: limpio.nombre,
              categoriaId: limpio.categoriaId,
              presentacion: Value(limpio.presentacion),
              unidadesPorCaja: Value(limpio.unidadesPorCaja),
              costoUnitario: Value(limpio.costoUnitario),
              precioVenta: Value(limpio.precioVenta),
              stockMinimo: Value(limpio.stockMinimo),
            ),
          );
      await _bitacora.registrar(
        entidad: 'producto',
        entidadId: producto.id,
        accion: 'crear',
        descripcion: 'Creó el producto ${_nombreCompleto(producto)}',
        detalle: {
          'costo': limpio.costoUnitario,
          'precio': limpio.precioVenta,
          'unidadesPorCaja': limpio.unidadesPorCaja,
          'stockMinimo': limpio.stockMinimo,
        },
      );
      return producto;
    });
  }

  Future<void> actualizar(Producto producto, DatosProducto datos) async {
    final limpio = _validar(datos);

    final cambios = <String>[];
    final detalle = <String, Object?>{};
    void anotar(String campo, Object antes, Object despues, String texto) {
      if (antes == despues) return;
      cambios.add(texto);
      detalle[campo] = {'antes': antes, 'despues': despues};
    }

    anotar('nombre', producto.nombre, limpio.nombre,
        'nombre "${producto.nombre}" → "${limpio.nombre}"');
    anotar('presentacion', producto.presentacion, limpio.presentacion,
        'presentación "${producto.presentacion}" → "${limpio.presentacion}"');
    anotar('categoria', producto.categoriaId, limpio.categoriaId,
        'categoría');
    anotar('unidadesPorCaja', producto.unidadesPorCaja, limpio.unidadesPorCaja,
        'unidades por caja ${producto.unidadesPorCaja} → '
        '${limpio.unidadesPorCaja}');
    anotar('costo', producto.costoUnitario, limpio.costoUnitario,
        'costo ${formatoPesos(producto.costoUnitario)} → '
        '${formatoPesos(limpio.costoUnitario)}');
    anotar('precio', producto.precioVenta, limpio.precioVenta,
        'precio de venta ${formatoPesos(producto.precioVenta)} → '
        '${formatoPesos(limpio.precioVenta)}');
    anotar('stockMinimo', producto.stockMinimo, limpio.stockMinimo,
        'mínimo ${producto.stockMinimo} → ${limpio.stockMinimo}');

    if (cambios.isEmpty) return;

    await _db.transaction(() async {
      await _verificarNoRepetido(
        limpio.nombre,
        limpio.presentacion,
        exceptoId: producto.id,
      );
      await _escribir(
        producto.id,
        ProductosCompanion(
          nombre: Value(limpio.nombre),
          categoriaId: Value(limpio.categoriaId),
          presentacion: Value(limpio.presentacion),
          unidadesPorCaja: Value(limpio.unidadesPorCaja),
          costoUnitario: Value(limpio.costoUnitario),
          precioVenta: Value(limpio.precioVenta),
          stockMinimo: Value(limpio.stockMinimo),
        ),
      );
      await _bitacora.registrar(
        entidad: 'producto',
        entidadId: producto.id,
        accion: 'actualizar',
        descripcion: 'Editó ${_nombreCompleto(producto)}: '
            '${cambios.join(', ')}',
        detalle: detalle,
      );
    });
  }

  Future<void> cambiarActivo(Producto producto, bool activo) async {
    if (producto.activo == activo) return;
    await _db.transaction(() async {
      await _escribir(producto.id, ProductosCompanion(activo: Value(activo)));
      await _bitacora.registrar(
        entidad: 'producto',
        entidadId: producto.id,
        accion: activo ? 'activar' : 'desactivar',
        descripcion: '${activo ? 'Activó' : 'Desactivó'} el producto '
            '${_nombreCompleto(producto)}',
      );
    });
  }

  DatosProducto _validar(DatosProducto datos) {
    final nombre = datos.nombre.trim();
    final presentacion = datos.presentacion.trim();
    if (nombre.isEmpty) {
      throw const ErrorValidacion('El nombre no puede quedar vacío.');
    }
    if (nombre.length > 60) {
      throw const ErrorValidacion('El nombre debe tener máximo 60 caracteres.');
    }
    if (datos.categoriaId.isEmpty) {
      throw const ErrorValidacion('Elige una categoría.');
    }
    if (datos.unidadesPorCaja < 1) {
      throw const ErrorValidacion('Las unidades por caja deben ser 1 o más.');
    }
    if (datos.costoUnitario < 0 || datos.precioVenta < 0) {
      throw const ErrorValidacion('Los valores no pueden ser negativos.');
    }
    if (datos.stockMinimo < 0) {
      throw const ErrorValidacion('El mínimo no puede ser negativo.');
    }
    return DatosProducto(
      nombre: nombre,
      categoriaId: datos.categoriaId,
      presentacion: presentacion,
      unidadesPorCaja: datos.unidadesPorCaja,
      costoUnitario: datos.costoUnitario,
      precioVenta: datos.precioVenta,
      stockMinimo: datos.stockMinimo,
    );
  }

  Future<void> _verificarNoRepetido(
    String nombre,
    String presentacion, {
    String? exceptoId,
  }) async {
    final consulta = _db.select(_db.productos)
      ..where(
        (t) =>
            t.eliminadoEn.isNull() &
            t.nombre.lower().equals(nombre.toLowerCase()) &
            t.presentacion.lower().equals(presentacion.toLowerCase()),
      );
    if (exceptoId != null) consulta.where((t) => t.id.equals(exceptoId).not());
    if ((await consulta.get()).isNotEmpty) {
      final texto = presentacion.isEmpty ? nombre : '$nombre $presentacion';
      throw ErrorValidacion('Ya existe el producto "$texto".');
    }
  }

  Future<void> _escribir(String id, ProductosCompanion cambios) async {
    await (_db.update(_db.productos)..where((t) => t.id.equals(id))).write(
      cambios.copyWith(
        actualizadoEn: Value(DateTime.now()),
        pendienteSync: const Value(true),
      ),
    );
  }
}

String _nombreCompleto(Producto producto) {
  return producto.presentacion.isEmpty
      ? '"${producto.nombre}"'
      : '"${producto.nombre} ${producto.presentacion}"';
}

// ---------------------------------------------------------------------------
// Movimientos y conteos
// ---------------------------------------------------------------------------

class InventarioRepository {
  InventarioRepository(this._db, this._bitacora, {required this.usuarioActual});

  final AppDatabase _db;
  final Bitacora _bitacora;
  final String? Function() usuarioActual;

  /// Últimos movimientos de un producto, con quién los hizo.
  Stream<List<MovimientoConUsuario>> observarDeProducto(
    String productoId, {
    int limite = 100,
  }) {
    final movimientos = _db.movimientos;
    final usuarios = _db.usuarios;
    final consulta = _db.select(movimientos).join([
      leftOuterJoin(usuarios, usuarios.id.equalsExp(movimientos.usuarioId)),
    ])
      ..where(
        movimientos.productoId.equals(productoId) &
            movimientos.eliminadoEn.isNull(),
      )
      ..orderBy([OrderingTerm.desc(movimientos.fecha)])
      ..limit(limite);

    return consulta.watch().map(
          (filas) => [
            for (final fila in filas)
              MovimientoConUsuario(
                fila.readTable(movimientos),
                fila.readTableOrNull(usuarios)?.nombre,
              ),
          ],
        );
  }

  /// Registra un conteo físico. [contados] = id del producto -> unidades
  /// que hay realmente.
  ///
  /// Por cada producto se crea un movimiento con la diferencia entre lo
  /// contado y lo que dice la app: "Inventario inicial" si es la primera
  /// vez, o "Ajuste por conteo" después. Devuelve cuántos productos
  /// cambiaron.
  Future<int> registrarConteo(Map<String, int> contados) async {
    if (contados.isEmpty) {
      throw const ErrorValidacion('No contaste ningún producto.');
    }
    if (contados.values.any((cantidad) => cantidad < 0)) {
      throw const ErrorValidacion('Las cantidades no pueden ser negativas.');
    }

    return _db.transaction(() async {
      final configuracion = await (_db.select(_db.configuraciones)
            ..where((t) => t.id.equals(idConfiguracion)))
          .getSingle();
      final ahora = DateTime.now();
      final jornada = fechaDeJornada(
        ahora,
        horaCorte: configuracion.horaCorteJornada,
      );

      final ids = contados.keys.toList();
      final productos = {
        for (final p in await (_db.select(_db.productos)
              ..where((t) => t.id.isIn(ids)))
            .get())
          p.id: p,
      };
      final stocks = await consultarStock(_db, ids);

      var conCambios = 0;
      var iniciales = 0;
      final detalle = <String, Object?>{};

      for (final entrada in contados.entries) {
        final producto = productos[entrada.key];
        if (producto == null) continue;

        final yaContado = stocks.containsKey(producto.id);
        final actual = stocks[producto.id] ?? 0;
        final diferencia = entrada.value - actual;

        // Un ajuste en cero no aporta nada; el inicial sí se guarda, aunque
        // sea cero, para dejar constancia de que el producto se contó.
        if (yaContado && diferencia == 0) continue;

        await _db.into(_db.movimientos).insert(
              MovimientosCompanion.insert(
                productoId: producto.id,
                tipo: yaContado
                    ? TipoMovimiento.ajuste.codigo
                    : TipoMovimiento.inicial.codigo,
                cantidad: diferencia,
                fecha: Value(ahora),
                jornada: jornada,
                usuarioId: Value(usuarioActual()),
                costoUnitario: Value(producto.costoUnitario),
              ),
            );

        if (yaContado) {
          conCambios++;
        } else {
          iniciales++;
        }
        detalle[producto.nombre] = {
          'antes': actual,
          'contado': entrada.value,
          'diferencia': diferencia,
        };
      }

      if (conCambios > 0 || iniciales > 0) {
        final partes = <String>[
          if (iniciales > 0) '$iniciales con inventario inicial',
          if (conCambios > 0) '$conCambios con ajuste',
        ];
        await _bitacora.registrar(
          entidad: 'inventario',
          accion: 'conteo',
          descripcion: 'Registró un conteo de inventario: ${partes.join(' y ')}',
          detalle: detalle,
        );
      }
      return conCambios + iniciales;
    });
  }
}

/// Stock de cada producto que tiene al menos un movimiento vigente.
/// Los productos sin movimientos no aparecen en el mapa.
Future<Map<String, int>> consultarStock(
  AppDatabase db,
  List<String> productoIds,
) async {
  final movimientos = db.movimientos;
  final suma = movimientos.cantidad.sum();
  final filas = await (db.selectOnly(movimientos)
        ..addColumns([movimientos.productoId, suma])
        ..where(
          movimientos.productoId.isIn(productoIds) &
              movimientos.eliminadoEn.isNull(),
        )
        ..groupBy([movimientos.productoId]))
      .get();
  return {
    for (final fila in filas)
      fila.read(movimientos.productoId)!: fila.read(suma) ?? 0,
  };
}
