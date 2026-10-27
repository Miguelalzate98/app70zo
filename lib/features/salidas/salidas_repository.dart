import 'package:drift/drift.dart';

import '../../core/bitacora/bitacora.dart';
import '../../core/database/database.dart';
import '../../core/database/ids.dart';
import '../../core/errores.dart';
import '../../core/utils/formato.dart';
import '../../core/utils/jornada.dart';
import '../inventario/productos_repository.dart';
import '../inventario/tipo_movimiento.dart';

/// Un producto dentro de una salida que se está registrando.
class LineaSalida {
  const LineaSalida({required this.productoId, required this.unidades});

  final String productoId;
  final int unidades;
}

/// Una salida para la lista, con el nombre de quien la registró.
class SalidaResumen {
  const SalidaResumen(this.salida, this.usuario);

  final Salida salida;
  final String? usuario;

  TipoMovimiento get tipo =>
      TipoMovimiento.desdeCodigo(salida.tipo) ?? TipoMovimiento.cortesia;
}

class ProductoDeSalida {
  const ProductoDeSalida(this.movimiento, this.producto);

  final Movimiento movimiento;
  final Producto producto;

  /// Unidades que salieron (el movimiento las guarda en negativo).
  int get unidades => -movimiento.cantidad;
}

class DetalleSalida {
  const DetalleSalida({
    required this.salida,
    required this.usuario,
    required this.anuladaPor,
    required this.productos,
  });

  final Salida salida;
  final String? usuario;
  final String? anuladaPor;
  final List<ProductoDeSalida> productos;

  TipoMovimiento get tipo =>
      TipoMovimiento.desdeCodigo(salida.tipo) ?? TipoMovimiento.cortesia;
}

/// Totales de una noche (sin contar las anuladas).
class TotalesSalidas {
  const TotalesSalidas({
    this.cantidad = 0,
    this.unidades = 0,
    this.valorCosto = 0,
    this.valorVenta = 0,
  });

  final int cantidad;
  final int unidades;
  final int valorCosto;
  final int valorVenta;

  static TotalesSalidas de(Iterable<Salida> salidas) {
    var cantidad = 0;
    var unidades = 0;
    var costo = 0;
    var venta = 0;
    for (final salida in salidas) {
      if (salida.anulada) continue;
      cantidad++;
      unidades += salida.unidades;
      costo += salida.valorCosto;
      venta += salida.valorVenta;
    }
    return TotalesSalidas(
      cantidad: cantidad,
      unidades: unidades,
      valorCosto: costo,
      valorVenta: venta,
    );
  }
}

class SalidasRepository {
  SalidasRepository(this._db, this._bitacora, {required this.usuarioActual});

  final AppDatabase _db;
  final Bitacora _bitacora;
  final String? Function() usuarioActual;

  Stream<List<SalidaResumen>> observarRecientes({int limite = 400}) {
    final salidas = _db.salidas;
    final usuarios = _db.usuarios;
    final consulta = _db.select(salidas).join([
      leftOuterJoin(usuarios, usuarios.id.equalsExp(salidas.usuarioId)),
    ])
      ..where(salidas.eliminadoEn.isNull())
      ..orderBy([OrderingTerm.desc(salidas.fecha)])
      ..limit(limite);

    return consulta.watch().map(
          (filas) => [
            for (final fila in filas)
              SalidaResumen(
                fila.readTable(salidas),
                fila.readTableOrNull(usuarios)?.nombre,
              ),
          ],
        );
  }

  Stream<DetalleSalida?> observarDetalle(String salidaId) {
    final consulta = _db.select(_db.salidas)
      ..where((t) => t.id.equals(salidaId));

    return consulta.watchSingleOrNull().asyncMap((salida) async {
      if (salida == null) return null;

      // Incluye los movimientos retirados para que una salida anulada
      // siga mostrando qué productos tenía.
      final movimientos = _db.movimientos;
      final productos = _db.productos;
      final filas = await (_db.select(movimientos).join([
        innerJoin(productos, productos.id.equalsExp(movimientos.productoId)),
      ])
            ..where(movimientos.referenciaId.equals(salida.id))
            ..orderBy([OrderingTerm.asc(productos.nombre)]))
          .get();

      return DetalleSalida(
        salida: salida,
        usuario: await _nombreUsuario(salida.usuarioId),
        anuladaPor: await _nombreUsuario(salida.anuladaPor),
        productos: [
          for (final fila in filas)
            ProductoDeSalida(
              fila.readTable(movimientos),
              fila.readTable(productos),
            ),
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

  Future<Salida> registrar({
    required TipoMovimiento tipo,
    required String motivo,
    required List<LineaSalida> lineas,
    String responsable = '',
  }) async {
    if (!tipo.esSalida) {
      throw const ErrorValidacion('Tipo de salida no válido.');
    }
    final motivoLimpio = motivo.trim();
    final responsableLimpio = responsable.trim();
    if (motivoLimpio.isEmpty) {
      throw const ErrorValidacion('Escribe el motivo de la salida.');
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
    if (lineas.any((l) => l.unidades <= 0)) {
      throw const ErrorValidacion('Cada producto debe tener al menos 1 unidad.');
    }

    return _db.transaction(() async {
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

      var unidades = 0;
      var costo = 0;
      var venta = 0;
      for (final linea in lineas) {
        final producto = productos[linea.productoId];
        if (producto == null) {
          throw const ErrorValidacion('Uno de los productos ya no existe.');
        }
        final stock = stocks[producto.id] ?? 0;
        if (linea.unidades > stock) {
          throw ErrorValidacion(
            'De "${producto.nombre}" hay $stock en el inventario y quieres '
            'sacar ${linea.unidades}. Si el inventario está mal, corrígelo '
            'con un conteo.',
          );
        }
        unidades += linea.unidades;
        costo += linea.unidades * producto.costoUnitario;
        venta += linea.unidades * producto.precioVenta;
      }

      final usuarioId = usuarioActual();
      final salida = await _db.into(_db.salidas).insertReturning(
            SalidasCompanion.insert(
              tipo: tipo.codigo,
              motivo: motivoLimpio,
              responsable: Value(
                responsableLimpio.isEmpty ? null : responsableLimpio,
              ),
              fecha: Value(ahora),
              jornada: jornada,
              usuarioId: Value(usuarioId),
              unidades: unidades,
              valorCosto: costo,
              valorVenta: venta,
            ),
          );

      for (final linea in lineas) {
        final producto = productos[linea.productoId]!;
        await _db.into(_db.movimientos).insert(
              MovimientosCompanion.insert(
                productoId: producto.id,
                tipo: tipo.codigo,
                cantidad: -linea.unidades,
                fecha: Value(ahora),
                jornada: jornada,
                usuarioId: Value(usuarioId),
                costoUnitario: Value(producto.costoUnitario),
                nota: Value(motivoLimpio),
                referenciaId: Value(salida.id),
              ),
            );
      }

      final nombres = [
        for (final linea in lineas)
          '${linea.unidades} ${productos[linea.productoId]!.nombre}',
      ].join(', ');
      await _bitacora.registrar(
        entidad: 'salida',
        entidadId: salida.id,
        accion: tipo.codigo,
        descripcion: '${tipo.etiqueta}: $nombres'
            '${responsableLimpio.isEmpty ? '' : ' ($responsableLimpio)'}'
            ' · $motivoLimpio',
        detalle: {
          'unidades': unidades,
          'valorCosto': costo,
          'valorVenta': venta,
        },
      );
      return salida;
    });
  }

  /// Anula una salida: sus unidades vuelven al inventario.
  Future<void> anular(Salida salida, String motivo) async {
    final motivoLimpio = motivo.trim();
    if (motivoLimpio.isEmpty) {
      throw const ErrorValidacion('Escribe el motivo de la anulación.');
    }

    await _db.transaction(() async {
      final actual = await (_db.select(_db.salidas)
            ..where((t) => t.id.equals(salida.id)))
          .getSingle();
      if (actual.anulada) {
        throw const ErrorValidacion('Esta salida ya está anulada.');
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
      await (_db.update(_db.salidas)..where((t) => t.id.equals(actual.id)))
          .write(
        SalidasCompanion(
          anulada: const Value(true),
          motivoAnulacion: Value(motivoLimpio),
          anuladaPor: Value(usuarioActual()),
          anuladaEn: Value(ahora),
          actualizadoEn: Value(ahora),
          pendienteSync: const Value(true),
        ),
      );

      await _bitacora.registrar(
        entidad: 'salida',
        entidadId: actual.id,
        accion: 'anular',
        descripcion: 'Anuló una salida (${TipoMovimiento.etiquetaDe(actual.tipo).toLowerCase()}, '
            '${actual.unidades} und, ${formatoPesos(actual.valorCosto)}): '
            '$motivoLimpio',
      );
    });
  }
}
