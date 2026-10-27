import 'package:drift/drift.dart';

import '../../core/bitacora/bitacora.dart';
import '../../core/database/database.dart';
import '../../core/database/ids.dart';
import '../../core/errores.dart';
import '../../core/utils/formato.dart';
import '../../core/utils/jornada.dart';
import '../inventario/calculos.dart';
import '../inventario/productos_repository.dart';
import '../inventario/tipo_movimiento.dart';

enum TipoCompra {
  compra('compra', 'Compra'),
  devolucion('devolucion', 'Devolución al proveedor');

  const TipoCompra(this.codigo, this.etiqueta);

  final String codigo;
  final String etiqueta;

  static TipoCompra desdeCodigo(String codigo) => TipoCompra.values
      .firstWhere((t) => t.codigo == codigo, orElse: () => TipoCompra.compra);
}

class DatosProveedor {
  const DatosProveedor({
    required this.nombre,
    this.telefono = '',
    this.nit = '',
    this.notas = '',
  });

  final String nombre;
  final String telefono;
  final String nit;
  final String notas;
}

/// Un producto dentro de una compra que se está registrando.
class LineaNueva {
  const LineaNueva({
    required this.productoId,
    required this.cajas,
    required this.sueltas,
    required this.costoUnitario,
    required this.subtotal,
  });

  final String productoId;
  final int cajas;
  final int sueltas;
  final int costoUnitario;
  final int subtotal;
}

/// Una compra para la lista, con nombres en lugar de ids.
class CompraResumen {
  const CompraResumen({
    required this.compra,
    required this.proveedor,
    required this.usuario,
    required this.cantidadProductos,
  });

  final Compra compra;
  final String proveedor;
  final String? usuario;
  final int cantidadProductos;

  TipoCompra get tipo => TipoCompra.desdeCodigo(compra.tipo);
}

class LineaConProducto {
  const LineaConProducto(this.linea, this.producto);

  final LineaCompra linea;
  final Producto producto;
}

class DetalleCompra {
  const DetalleCompra({
    required this.compra,
    required this.proveedor,
    required this.usuario,
    required this.anuladaPor,
    required this.lineas,
  });

  final Compra compra;
  final Proveedor proveedor;
  final String? usuario;
  final String? anuladaPor;
  final List<LineaConProducto> lineas;

  TipoCompra get tipo => TipoCompra.desdeCodigo(compra.tipo);
}

// ---------------------------------------------------------------------------
// Proveedores
// ---------------------------------------------------------------------------

class ProveedoresRepository {
  ProveedoresRepository(this._db, this._bitacora);

  final AppDatabase _db;
  final Bitacora _bitacora;

  Stream<List<Proveedor>> observarTodos() {
    final consulta = _db.select(_db.proveedores)
      ..where((t) => t.eliminadoEn.isNull())
      ..orderBy([
        (t) => OrderingTerm.desc(t.activo),
        (t) => OrderingTerm.asc(t.nombre),
      ]);
    return consulta.watch();
  }

  Future<Proveedor> crear(DatosProveedor datos) async {
    final limpio = _validar(datos);
    return _db.transaction(() async {
      await _verificarNombreLibre(limpio.nombre);
      final proveedor = await _db.into(_db.proveedores).insertReturning(
            ProveedoresCompanion.insert(
              nombre: limpio.nombre,
              telefono: Value(_vacioANulo(limpio.telefono)),
              nit: Value(_vacioANulo(limpio.nit)),
              notas: Value(_vacioANulo(limpio.notas)),
            ),
          );
      await _bitacora.registrar(
        entidad: 'proveedor',
        entidadId: proveedor.id,
        accion: 'crear',
        descripcion: 'Agregó el proveedor "${limpio.nombre}"',
      );
      return proveedor;
    });
  }

  Future<void> actualizar(Proveedor proveedor, DatosProveedor datos) async {
    final limpio = _validar(datos);
    await _db.transaction(() async {
      await _verificarNombreLibre(limpio.nombre, exceptoId: proveedor.id);
      await (_db.update(_db.proveedores)
            ..where((t) => t.id.equals(proveedor.id)))
          .write(
        ProveedoresCompanion(
          nombre: Value(limpio.nombre),
          telefono: Value(_vacioANulo(limpio.telefono)),
          nit: Value(_vacioANulo(limpio.nit)),
          notas: Value(_vacioANulo(limpio.notas)),
          actualizadoEn: Value(DateTime.now()),
          pendienteSync: const Value(true),
        ),
      );
      await _bitacora.registrar(
        entidad: 'proveedor',
        entidadId: proveedor.id,
        accion: 'actualizar',
        descripcion: 'Editó el proveedor "${limpio.nombre}"',
      );
    });
  }

  Future<void> cambiarActivo(Proveedor proveedor, bool activo) async {
    if (proveedor.activo == activo) return;
    await _db.transaction(() async {
      await (_db.update(_db.proveedores)
            ..where((t) => t.id.equals(proveedor.id)))
          .write(
        ProveedoresCompanion(
          activo: Value(activo),
          actualizadoEn: Value(DateTime.now()),
          pendienteSync: const Value(true),
        ),
      );
      await _bitacora.registrar(
        entidad: 'proveedor',
        entidadId: proveedor.id,
        accion: activo ? 'activar' : 'desactivar',
        descripcion: '${activo ? 'Activó' : 'Desactivó'} el proveedor '
            '"${proveedor.nombre}"',
      );
    });
  }

  DatosProveedor _validar(DatosProveedor datos) {
    final nombre = datos.nombre.trim();
    if (nombre.isEmpty) {
      throw const ErrorValidacion('El nombre no puede quedar vacío.');
    }
    if (nombre.length > 60) {
      throw const ErrorValidacion('El nombre debe tener máximo 60 caracteres.');
    }
    return DatosProveedor(
      nombre: nombre,
      telefono: datos.telefono.trim(),
      nit: datos.nit.trim(),
      notas: datos.notas.trim(),
    );
  }

  Future<void> _verificarNombreLibre(String nombre, {String? exceptoId}) async {
    final consulta = _db.select(_db.proveedores)
      ..where(
        (t) =>
            t.eliminadoEn.isNull() &
            t.nombre.lower().equals(nombre.toLowerCase()),
      );
    if (exceptoId != null) consulta.where((t) => t.id.equals(exceptoId).not());
    if ((await consulta.get()).isNotEmpty) {
      throw ErrorValidacion('Ya existe el proveedor "$nombre".');
    }
  }
}

String? _vacioANulo(String texto) => texto.isEmpty ? null : texto;

// ---------------------------------------------------------------------------
// Compras y devoluciones
// ---------------------------------------------------------------------------

class ComprasRepository {
  ComprasRepository(this._db, this._bitacora, {required this.usuarioActual});

  final AppDatabase _db;
  final Bitacora _bitacora;
  final String? Function() usuarioActual;

  /// Compras más recientes primero.
  Stream<List<CompraResumen>> observarRecientes({int limite = 300}) {
    final compras = _db.compras;
    final proveedores = _db.proveedores;
    final usuarios = _db.usuarios;
    final lineas = _db.lineasCompra;
    final cantidad = lineas.id.count();

    final consulta = _db.select(compras).join([
      innerJoin(proveedores, proveedores.id.equalsExp(compras.proveedorId)),
      leftOuterJoin(usuarios, usuarios.id.equalsExp(compras.usuarioId)),
      leftOuterJoin(
        lineas,
        lineas.compraId.equalsExp(compras.id),
        useColumns: false,
      ),
    ])
      ..addColumns([cantidad])
      ..where(compras.eliminadoEn.isNull())
      ..groupBy([compras.id])
      ..orderBy([OrderingTerm.desc(compras.fecha)])
      ..limit(limite);

    return consulta.watch().map(
          (filas) => [
            for (final fila in filas)
              CompraResumen(
                compra: fila.readTable(compras),
                proveedor: fila.readTable(proveedores).nombre,
                usuario: fila.readTableOrNull(usuarios)?.nombre,
                cantidadProductos: fila.read(cantidad) ?? 0,
              ),
          ],
        );
  }

  Stream<DetalleCompra?> observarDetalle(String compraId) {
    final consulta = _db.select(_db.compras)
      ..where((t) => t.id.equals(compraId));

    return consulta.watchSingleOrNull().asyncMap((compra) async {
      if (compra == null) return null;

      final proveedor = await (_db.select(_db.proveedores)
            ..where((t) => t.id.equals(compra.proveedorId)))
          .getSingle();

      final lineas = _db.lineasCompra;
      final productos = _db.productos;
      final filas = await (_db.select(lineas).join([
        innerJoin(productos, productos.id.equalsExp(lineas.productoId)),
      ])
            ..where(lineas.compraId.equals(compra.id))
            ..orderBy([OrderingTerm.asc(productos.nombre)]))
          .get();

      return DetalleCompra(
        compra: compra,
        proveedor: proveedor,
        usuario: await _nombreUsuario(compra.usuarioId),
        anuladaPor: await _nombreUsuario(compra.anuladaPor),
        lineas: [
          for (final fila in filas)
            LineaConProducto(fila.readTable(lineas), fila.readTable(productos)),
        ],
      );
    });
  }

  Future<String?> _nombreUsuario(String? id) async {
    if (id == null) return null;
    final usuario = await (_db.select(_db.usuarios)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    return usuario?.nombre;
  }

  /// Registra una compra (suma al stock y actualiza el costo promedio) o
  /// una devolución al proveedor (resta del stock, el costo no cambia).
  Future<Compra> registrar({
    required TipoCompra tipo,
    required String? proveedorId,
    required List<LineaNueva> lineas,
    String numeroFactura = '',
    String nota = '',
  }) async {
    final idProveedor = proveedorId ?? '';
    if (idProveedor.isEmpty) {
      throw const ErrorValidacion('Elige el proveedor.');
    }
    if (lineas.isEmpty) {
      throw const ErrorValidacion('Agrega al menos un producto.');
    }
    final ids = lineas.map((l) => l.productoId).toList();
    if (ids.toSet().length != ids.length) {
      throw const ErrorValidacion(
        'Hay un producto repetido. Junta las cantidades en una sola línea.',
      );
    }
    for (final linea in lineas) {
      if (linea.cajas < 0 || linea.sueltas < 0) {
        throw const ErrorValidacion('Las cantidades no pueden ser negativas.');
      }
      if (linea.costoUnitario < 0 || linea.subtotal < 0) {
        throw const ErrorValidacion('Los valores no pueden ser negativos.');
      }
    }

    return _db.transaction(() async {
      final proveedor = await (_db.select(_db.proveedores)
            ..where((t) => t.id.equals(idProveedor)))
          .getSingleOrNull();
      if (proveedor == null) {
        throw const ErrorValidacion('El proveedor no existe.');
      }

      final configuracion = await (_db.select(_db.configuraciones)
            ..where((t) => t.id.equals(idConfiguracion)))
          .getSingle();
      final ahora = DateTime.now();
      final jornada =
          fechaDeJornada(ahora, horaCorte: configuracion.horaCorteJornada);

      final productos = {
        for (final p in await (_db.select(_db.productos)
              ..where((t) => t.id.isIn(ids)))
            .get())
          p.id: p,
      };
      final stocks = await consultarStock(_db, ids);
      final usuarioId = usuarioActual();
      final esCompra = tipo == TipoCompra.compra;

      final total = lineas.fold<int>(0, (suma, l) => suma + l.subtotal);
      final compra = await _db.into(_db.compras).insertReturning(
            ComprasCompanion.insert(
              tipo: tipo.codigo,
              proveedorId: proveedor.id,
              fecha: Value(ahora),
              jornada: jornada,
              numeroFactura: Value(_vacioANulo(numeroFactura.trim())),
              total: total,
              usuarioId: Value(usuarioId),
              nota: Value(_vacioANulo(nota.trim())),
            ),
          );

      var unidadesTotales = 0;
      final cambiosCosto = <String>[];

      for (final linea in lineas) {
        final producto = productos[linea.productoId];
        if (producto == null) {
          throw const ErrorValidacion('Uno de los productos ya no existe.');
        }
        final unidades = totalContado(
          cajas: linea.cajas,
          sueltas: linea.sueltas,
          unidadesPorCaja: producto.unidadesPorCaja,
        );
        if (unidades <= 0) {
          throw ErrorValidacion('Falta la cantidad de "${producto.nombre}".');
        }
        final stock = stocks[producto.id] ?? 0;

        var costoResultante = producto.costoUnitario;
        if (esCompra) {
          costoResultante = costoPromedio(
            stockActual: stock,
            costoActual: producto.costoUnitario,
            unidadesCompradas: unidades,
            costoCompra: linea.costoUnitario,
          );
          if (costoResultante != producto.costoUnitario) {
            await (_db.update(_db.productos)
                  ..where((t) => t.id.equals(producto.id)))
                .write(
              ProductosCompanion(
                costoUnitario: Value(costoResultante),
                actualizadoEn: Value(ahora),
                pendienteSync: const Value(true),
              ),
            );
            cambiosCosto.add(
              '${producto.nombre}: ${formatoPesos(producto.costoUnitario)} → '
              '${formatoPesos(costoResultante)}',
            );
          }
        } else if (unidades > stock) {
          throw ErrorValidacion(
            'No puedes devolver $unidades de "${producto.nombre}": '
            'en el inventario hay $stock.',
          );
        }

        await _db.into(_db.lineasCompra).insert(
              LineasCompraCompanion.insert(
                compraId: compra.id,
                productoId: producto.id,
                cajas: linea.cajas,
                sueltas: linea.sueltas,
                unidades: unidades,
                costoUnitario: linea.costoUnitario,
                subtotal: linea.subtotal,
                costoAnterior: producto.costoUnitario,
                costoResultante: costoResultante,
              ),
            );

        await _db.into(_db.movimientos).insert(
              MovimientosCompanion.insert(
                productoId: producto.id,
                tipo: esCompra
                    ? TipoMovimiento.compra.codigo
                    : TipoMovimiento.devolucionProveedor.codigo,
                cantidad: esCompra ? unidades : -unidades,
                fecha: Value(ahora),
                jornada: jornada,
                usuarioId: Value(usuarioId),
                costoUnitario: Value(linea.costoUnitario),
                referenciaId: Value(compra.id),
              ),
            );
        unidadesTotales += unidades;
      }

      await _bitacora.registrar(
        entidad: 'compra',
        entidadId: compra.id,
        accion: esCompra ? 'crear' : 'devolucion',
        descripcion: esCompra
            ? 'Registró una compra a "${proveedor.nombre}" por '
                '${formatoPesos(total)} ($unidadesTotales unidades)'
            : 'Registró una devolución a "${proveedor.nombre}" de '
                '$unidadesTotales unidades (${formatoPesos(total)})',
        detalle: {
          if (numeroFactura.trim().isNotEmpty) 'factura': numeroFactura.trim(),
          if (cambiosCosto.isNotEmpty) 'cambiosDeCosto': cambiosCosto,
        },
      );
      return compra;
    });
  }

  /// Anula una compra o devolución: retira sus movimientos y, si nadie
  /// cambió el costo después, devuelve el costo anterior.
  Future<void> anular(Compra compra, String motivo) async {
    final motivoLimpio = motivo.trim();
    if (motivoLimpio.isEmpty) {
      throw const ErrorValidacion('Escribe el motivo de la anulación.');
    }

    await _db.transaction(() async {
      final actual = await (_db.select(_db.compras)
            ..where((t) => t.id.equals(compra.id)))
          .getSingle();
      if (actual.anulada) {
        throw const ErrorValidacion('Esta compra ya está anulada.');
      }
      final esCompra = TipoCompra.desdeCodigo(actual.tipo) == TipoCompra.compra;

      final lineas = await (_db.select(_db.lineasCompra)
            ..where((t) => t.compraId.equals(actual.id)))
          .get();
      final ids = lineas.map((l) => l.productoId).toList();
      final productos = {
        for (final p in await (_db.select(_db.productos)
              ..where((t) => t.id.isIn(ids)))
            .get())
          p.id: p,
      };
      final stocks = await consultarStock(_db, ids);

      if (esCompra) {
        for (final linea in lineas) {
          final stock = stocks[linea.productoId] ?? 0;
          if (stock - linea.unidades < 0) {
            final nombre = productos[linea.productoId]?.nombre ?? 'un producto';
            throw ErrorValidacion(
              'No se puede anular: de "$nombre" ya salieron unidades de esta '
              'compra (quedan $stock y la compra trajo ${linea.unidades}). '
              'Corrige con un conteo de inventario.',
            );
          }
        }
      }

      final ahora = DateTime.now();
      await (_db.update(_db.movimientos)
            ..where((t) => t.referenciaId.equals(actual.id)))
          .write(
        MovimientosCompanion(
          eliminadoEn: Value(ahora),
          actualizadoEn: Value(ahora),
          pendienteSync: const Value(true),
        ),
      );

      if (esCompra) {
        for (final linea in lineas) {
          final producto = productos[linea.productoId];
          if (producto == null) continue;
          final costoSigueIgual =
              producto.costoUnitario == linea.costoResultante;
          if (costoSigueIgual && linea.costoAnterior != linea.costoResultante) {
            await (_db.update(_db.productos)
                  ..where((t) => t.id.equals(producto.id)))
                .write(
              ProductosCompanion(
                costoUnitario: Value(linea.costoAnterior),
                actualizadoEn: Value(ahora),
                pendienteSync: const Value(true),
              ),
            );
          }
        }
      }

      await (_db.update(_db.compras)..where((t) => t.id.equals(actual.id)))
          .write(
        ComprasCompanion(
          anulada: const Value(true),
          motivoAnulacion: Value(motivoLimpio),
          anuladaPor: Value(usuarioActual()),
          anuladaEn: Value(ahora),
          actualizadoEn: Value(ahora),
          pendienteSync: const Value(true),
        ),
      );

      await _bitacora.registrar(
        entidad: 'compra',
        entidadId: actual.id,
        accion: 'anular',
        descripcion: 'Anuló una ${esCompra ? 'compra' : 'devolución'} de '
            '${formatoPesos(actual.total)}: $motivoLimpio',
      );
    });
  }
}
