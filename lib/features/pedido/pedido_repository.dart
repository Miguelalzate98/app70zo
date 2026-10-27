import 'package:drift/drift.dart';

import '../../core/database/database.dart';
import '../compras/compras_repository.dart';
import '../inventario/tipo_movimiento.dart';

/// Consumo de un producto en la ventana de historial y su último
/// proveedor.
class ConsumoProducto {
  const ConsumoProducto({
    required this.vendido,
    required this.salidas,
    this.proveedor,
  });

  final int vendido;
  final int salidas;
  final Proveedor? proveedor;

  int get total => vendido + salidas;
}

class DatosPedido {
  const DatosPedido({
    required this.desde,
    required this.hasta,
    required this.primerDato,
    required this.consumos,
    required this.proveedores,
  });

  final DateTime desde;
  final DateTime hasta;

  /// Primera noche cerrada dentro de la ventana (null si no hay).
  final DateTime? primerDato;

  /// id del producto -> consumo.
  final Map<String, ConsumoProducto> consumos;

  /// Último proveedor al que se le compró cada producto.
  final Map<String, Proveedor> proveedores;
}

class PedidoRepository {
  PedidoRepository(this._db);

  final AppDatabase _db;

  Future<DatosPedido> consultar({
    required DateTime hasta,
    required int semanas,
  }) async {
    final desde = DateTime(hasta.year, hasta.month, hasta.day - 7 * semanas + 1);

    // Lo vendido en los cierres vigentes de la ventana.
    final cierres = _db.cierres;
    final lineas = _db.lineasCierre;
    final suma = lineas.vendido.sum();
    final filasVentas = await (_db.selectOnly(lineas).join([
      innerJoin(cierres, cierres.id.equalsExp(lineas.cierreId)),
    ])
          ..addColumns([lineas.productoId, suma])
          ..where(
            cierres.jornada.isBetweenValues(desde, hasta) &
                cierres.anulado.equals(false) &
                cierres.eliminadoEn.isNull(),
          )
          ..groupBy([lineas.productoId]))
        .get();
    final vendido = {
      for (final f in filasVentas) f.read(lineas.productoId)!: f.read(suma) ?? 0,
    };

    final primera = cierres.jornada.min();
    final filaPrimera = await (_db.selectOnly(cierres)
          ..addColumns([primera])
          ..where(
            cierres.jornada.isBetweenValues(desde, hasta) &
                cierres.anulado.equals(false) &
                cierres.eliminadoEn.isNull(),
          ))
        .getSingle();
    final primerDato = filaPrimera.read(primera);

    // Salidas sin venta (cortesías, roturas...) también consumen stock.
    final m = _db.movimientos;
    final sumaSalidas = m.cantidad.sum();
    final filasSalidas = await (_db.selectOnly(m)
          ..addColumns([m.productoId, sumaSalidas])
          ..where(
            m.jornada.isBetweenValues(desde, hasta) &
                m.tipo.isIn(TipoMovimiento.salidas.map((t) => t.codigo)) &
                m.eliminadoEn.isNull(),
          )
          ..groupBy([m.productoId]))
        .get();
    final salidas = {
      for (final f in filasSalidas)
        f.read(m.productoId)!: -(f.read(sumaSalidas) ?? 0),
    };

    // Último proveedor de cada producto (compras vigentes, la más nueva
    // primero; nos quedamos con la primera que aparece por producto).
    final compras = _db.compras;
    final lineasCompra = _db.lineasCompra;
    final proveedores = _db.proveedores;
    final filasProveedor = await (_db.select(lineasCompra).join([
      innerJoin(compras, compras.id.equalsExp(lineasCompra.compraId)),
      innerJoin(proveedores, proveedores.id.equalsExp(compras.proveedorId)),
    ])
          ..where(
            compras.tipo.equals(TipoCompra.compra.codigo) &
                compras.anulada.equals(false) &
                compras.eliminadoEn.isNull(),
          )
          ..orderBy([OrderingTerm.desc(compras.fecha)]))
        .get();
    final ultimoProveedor = <String, Proveedor>{};
    for (final fila in filasProveedor) {
      final productoId = fila.readTable(lineasCompra).productoId;
      ultimoProveedor.putIfAbsent(
        productoId,
        () => fila.readTable(proveedores),
      );
    }

    final ids = {...vendido.keys, ...salidas.keys};
    return DatosPedido(
      desde: desde,
      hasta: hasta,
      primerDato: primerDato,
      consumos: {
        for (final id in ids)
          id: ConsumoProducto(
            vendido: vendido[id] ?? 0,
            salidas: salidas[id] ?? 0,
          ),
      },
      proveedores: ultimoProveedor,
    );
  }
}
