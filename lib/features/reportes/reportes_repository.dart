import 'package:drift/drift.dart';

import '../../core/database/database.dart';
import '../compras/compras_repository.dart';
import '../inventario/tipo_movimiento.dart';
import 'reporte.dart';

/// Lee de la base de datos todo lo que necesita un reporte.
class ReportesRepository {
  ReportesRepository(this._db);

  final AppDatabase _db;

  Future<Reporte> generar(Periodo periodo) async {
    final desde = periodo.desde;
    final hasta = periodo.hasta;

    // Cierres vigentes del periodo.
    final cierres = await (_db.select(_db.cierres)
      ..where(
            (t) =>
        t.jornada.isBetweenValues(desde, hasta) &
        t.anulado.equals(false) &
        t.eliminadoEn.isNull(),
      ))
        .get();
    final idsCierres = cierres.map((c) => c.id).toList();

    // Lo vendido en esos cierres, con producto y categoría.
    final lineas = _db.lineasCierre;
    final productos = _db.productos;
    final categorias = _db.categorias;
    final filasLineas = idsCierres.isEmpty
        ? <TypedResult>[]
        : await (_db.select(lineas).join([
      innerJoin(productos, productos.id.equalsExp(lineas.productoId)),
      innerJoin(
        categorias,
        categorias.id.equalsExp(productos.categoriaId),
      ),
    ])
      ..where(lineas.cierreId.isIn(idsCierres)))
        .get();

    final lineasVendidas = [
      for (final fila in filasLineas)
        _lineaVendida(
          fila.readTable(lineas),
          fila.readTable(productos),
          fila.readTable(categorias),
        ),
    ];

    final recaudos = idsCierres.isEmpty
        ? <RecaudoCierre>[]
        : await (_db.select(_db.recaudosCierre)
      ..where((t) => t.cierreId.isIn(idsCierres)))
        .get();

    // Compras y devoluciones vigentes.
    final compras = _db.compras;
    final proveedores = _db.proveedores;
    final filasCompras = await (_db.select(compras).join([
      innerJoin(proveedores, proveedores.id.equalsExp(compras.proveedorId)),
    ])
      ..where(
        compras.jornada.isBetweenValues(desde, hasta) &
        compras.anulada.equals(false) &
        compras.eliminadoEn.isNull(),
      ))
        .get();

    // Lo pagado a cada compra (contado + abonos).
    final pagos = _db.pagosCompra;
    final suma = pagos.valor.sum();
    final idsCompras = [
      for (final fila in filasCompras) fila.readTable(compras).id,
    ];
    final pagado = idsCompras.isEmpty
        ? <String, int>{}
        : {
      for (final fila in await (_db.selectOnly(pagos)
        ..addColumns([pagos.compraId, suma])
        ..where(
          pagos.compraId.isIn(idsCompras) & pagos.eliminadoEn.isNull(),
        )
        ..groupBy([pagos.compraId]))
          .get())
        fila.read(pagos.compraId)!: fila.read(suma) ?? 0,
    };

    // Salidas sin venta vigentes.
    final salidas = await (_db.select(_db.salidas)
      ..where(
            (t) =>
        t.jornada.isBetweenValues(desde, hasta) &
        t.anulada.equals(false) &
        t.eliminadoEn.isNull(),
      ))
        .get();

    // Ajustes por conteo (incluye sobrantes encontrados al cerrar).
    final ajustes = await (_db.select(_db.movimientos)
      ..where(
            (t) =>
        t.jornada.isBetweenValues(desde, hasta) &
        t.tipo.equals(TipoMovimiento.ajuste.codigo) &
        t.eliminadoEn.isNull(),
      ))
        .get();

    return construirReporte(
      periodo: periodo,
      cierres: cierres,
      lineas: lineasVendidas,
      recaudos: [
        for (final r in recaudos) RecaudoCrudo(r.nombreMetodo, r.valor),
      ],
      compras: [
        for (final fila in filasCompras)
          CompraCruda(
            proveedor: fila.readTable(proveedores).nombre,
            esDevolucion: TipoCompra.desdeCodigo(fila.readTable(compras).tipo) ==
                TipoCompra.devolucion,
            total: fila.readTable(compras).total,
            pagado: pagado[fila.readTable(compras).id] ?? 0,
          ),
      ],
      salidas: [
        for (final s in salidas)
          SalidaCruda(
            tipo: s.tipo,
            unidades: s.unidades,
            costo: s.valorCosto,
            venta: s.valorVenta,
          ),
      ],
      ajustes: [
        for (final a in ajustes) AjusteCrudo(a.cantidad, a.costoUnitario ?? 0),
      ],
    );
  }

  LineaVendida _lineaVendida(
      LineaCierre linea,
      Producto producto,
      Categoria categoria,
      ) {
    final nombre = producto.presentacion.isEmpty
        ? producto.nombre
        : '${producto.nombre} ${producto.presentacion}';
    return LineaVendida(
      productoId: producto.id,
      producto: nombre,
      categoria: categoria.nombre,
      unidades: linea.vendido,
      precioVenta: linea.precioVenta,
      costoUnitario: linea.costoUnitario,
    );
  }
}