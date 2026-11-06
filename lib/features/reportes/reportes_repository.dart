import 'package:drift/drift.dart';

import '../../core/database/database.dart';
import '../compras/compras_repository.dart';
import '../inventario/productos_repository.dart';
import '../inventario/tipo_movimiento.dart';
import 'quietos.dart';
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

  /// Productos que casi no se venden en los últimos [dias] días (hasta la
  /// noche [hoy]).
  Future<ReporteQuietos> quietos({
    required int dias,
    required DateTime hoy,
  }) async {
    final cierres = _db.cierres;
    final lineas = _db.lineasCierre;

    // Si los cierres empezaron hace poco, se revisan solo esos días.
    final filaPrimera = await _db.customSelect(
      'SELECT MIN(jornada) AS primera FROM cierres '
      'WHERE anulado = 0 AND eliminado_en IS NULL',
      readsFrom: {cierres},
    ).getSingleOrNull();
    final revisados = diasRevisables(
      pedidos: dias,
      hoy: hoy,
      primeraNoche: DateTime.tryParse('${filaPrimera?.data['primera']}'),
    );
    final desde = DateTime(hoy.year, hoy.month, hoy.day - (revisados - 1));
    final hasta = DateTime(hoy.year, hoy.month, hoy.day);

    final idsCierres = [
      for (final c in await (_db.select(cierres)
            ..where(
              (t) =>
                  t.jornada.isBetweenValues(desde, hasta) &
                  t.anulado.equals(false) &
                  t.eliminadoEn.isNull(),
            ))
          .get())
        c.id,
    ];

    // Unidades vendidas de cada producto en esos días.
    final sumaVendido = lineas.vendido.sum();
    final vendido = idsCierres.isEmpty
        ? <String, int>{}
        : {
            for (final fila in await (_db.selectOnly(lineas)
                  ..addColumns([lineas.productoId, sumaVendido])
                  ..where(
                    lineas.cierreId.isIn(idsCierres) &
                        lineas.eliminadoEn.isNull(),
                  )
                  ..groupBy([lineas.productoId]))
                .get())
              fila.read(lineas.productoId)!: fila.read(sumaVendido) ?? 0,
          };

    // Última noche en que se vendió cada producto (toda la historia).
    final ultimaVenta = <String, DateTime>{};
    final filasUltima = await _db.customSelect(
      'SELECT l.producto_id AS producto, MAX(c.jornada) AS ultima '
      'FROM lineas_cierre l JOIN cierres c ON c.id = l.cierre_id '
      'WHERE l.vendido > 0 AND l.eliminado_en IS NULL '
      'AND c.anulado = 0 AND c.eliminado_en IS NULL '
      'GROUP BY l.producto_id',
      readsFrom: {lineas, cierres},
    ).get();
    for (final fila in filasUltima) {
      final fecha = DateTime.tryParse('${fila.data['ultima']}');
      if (fecha != null) {
        ultimaVenta['${fila.data['producto']}'] =
            DateTime(fecha.year, fecha.month, fecha.day);
      }
    }

    // Productos activos con su categoría y su stock.
    final productos = _db.productos;
    final categorias = _db.categorias;
    final filas = await (_db.select(productos).join([
      innerJoin(categorias, categorias.id.equalsExp(productos.categoriaId)),
    ])
          ..where(
            productos.activo.equals(true) & productos.eliminadoEn.isNull(),
          ))
        .get();
    final stock = await consultarStock(_db, [
      for (final f in filas) f.readTable(productos).id,
    ]);

    final datos = <DatoQuieto>[];
    for (final f in filas) {
      final p = f.readTable(productos);
      datos.add(
        DatoQuieto(
          productoId: p.id,
          nombre: p.presentacion.isEmpty
              ? p.nombre
              : '${p.nombre} ${p.presentacion}',
          categoria: f.readTable(categorias).nombre,
          stock: stock[p.id] ?? 0,
          costoUnitario: p.costoUnitario,
          vendido: vendido[p.id] ?? 0,
          creado: p.creadoEn,
          ultimaVenta: ultimaVenta[p.id],
        ),
      );
    }
    return calcularQuietos(
      datos: datos,
      dias: revisados,
      noches: idsCierres.length,
      desde: desde,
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