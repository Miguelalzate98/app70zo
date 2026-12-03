import 'package:excel/excel.dart' as xl;

import '../../core/plataforma/compartir_archivo.dart';
import '../../core/utils/formato.dart';
import 'calculos.dart';
import 'productos_repository.dart';

/// Descarga (o comparte, en el celular) la lista de productos con lo que
/// hay en bodega, en Excel. Los costos y ganancias solo van si es admin.
Future<void> compartirExcelProductos(
  List<ProductoConStock> productos, {
  required String discoteca,
  required bool esAdmin,
}) {
  final hoy = DateTime.now();
  String dos(int n) => n.toString().padLeft(2, '0');
  final fecha = '${hoy.year}-${dos(hoy.month)}-${dos(hoy.day)}';
  return compartirArchivo(
    bytes: excelProductos(productos, discoteca: discoteca, esAdmin: esAdmin),
    nombre: 'productos_$fecha.xlsx',
    tipo: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    asunto: 'Productos e inventario $discoteca',
  );
}

String _estado(ProductoConStock item) {
  if (item.sinConteoInicial) return 'Sin contar';
  return switch (item.estado) {
    EstadoStock.normal => 'Bien',
    EstadoStock.bajo => 'Por agotarse',
    EstadoStock.agotado => 'Agotado',
  };
}

List<int> excelProductos(
  List<ProductoConStock> productos, {
  required String discoteca,
  required bool esAdmin,
}) {
  final libro = xl.Excel.createExcel();
  xl.CellValue t(String texto) => xl.TextCellValue(texto);
  xl.CellValue n(int numero) => xl.IntCellValue(numero);
  xl.CellValue d(double numero) => xl.DoubleCellValue(numero);

  final activos = productos.where((p) => p.producto.activo).toList()
    ..sort((a, b) {
      final c = a.categoria.nombre.compareTo(b.categoria.nombre);
      return c != 0 ? c : a.producto.nombre.compareTo(b.producto.nombre);
    });

  // ---- Resumen
  final resumen = libro['Resumen'];
  final enBodega = activos.fold<int>(0, (s, p) => s + p.valorCosto);
  final siVendes = activos.fold<int>(0, (s, p) => s + p.valorVenta);
  final unidades =
      activos.fold<int>(0, (s, p) => s + (p.stock > 0 ? p.stock : 0));
  final porAgotarse = activos
      .where((p) => !p.sinConteoInicial && p.estado == EstadoStock.bajo)
      .length;
  final agotados = activos
      .where((p) => !p.sinConteoInicial && p.estado == EstadoStock.agotado)
      .length;
  for (final fila in <List<xl.CellValue>>[
    [t(discoteca)],
    [t('Productos e inventario'), t(formatoFechaHora(DateTime.now()))],
    [],
    [t('Productos'), n(activos.length)],
    [t('Unidades en bodega'), n(unidades)],
    [t('Por agotarse'), n(porAgotarse)],
    [t('Agotados'), n(agotados)],
    if (esAdmin) ...[
      [],
      [t('Plata en bodega (a costo)'), n(enBodega)],
      [t('Si vendes todo'), n(siVendes)],
      [t('Ganancia esperada'), n(siVendes - enBodega)],
    ],
  ]) {
    resumen.appendRow(fila);
  }

  // ---- Productos
  final hoja = libro['Productos'];
  hoja.appendRow([
    t('Producto'),
    t('Presentación'),
    t('Categoría'),
    t('Hay'),
    t('Mínimo'),
    t('Estado'),
    if (esAdmin) ...[
      t('Costo c/u'),
      t('Venta c/u'),
      t('Ganas c/u'),
      t('Margen %'),
      t('Plata en bodega'),
      t('Si vendes todo'),
    ],
  ]);
  for (final item in activos) {
    final p = item.producto;
    final ganas = p.precioVenta - p.costoUnitario;
    hoja.appendRow([
      t(p.nombre),
      t(p.presentacion),
      t(item.categoria.nombre),
      n(item.stock),
      n(p.stockMinimo),
      t(_estado(item)),
      if (esAdmin) ...[
        n(p.costoUnitario),
        n(p.precioVenta),
        n(ganas),
        p.precioVenta > 0
            ? d((ganas * 1000 / p.precioVenta).round() / 10)
            : t(''),
        n(item.valorCosto),
        n(item.valorVenta),
      ],
    ]);
  }

  // ---- Por pedir: lo que está por agotarse o agotado.
  final pedir = activos
      .where((p) => !p.sinConteoInicial && p.estado != EstadoStock.normal)
      .toList();
  if (pedir.isNotEmpty) {
    final hojaPedir = libro['Por pedir'];
    hojaPedir.appendRow([
      t('Producto'),
      t('Categoría'),
      t('Hay'),
      t('Mínimo'),
      t('Estado'),
    ]);
    for (final item in pedir) {
      hojaPedir.appendRow([
        t(item.producto.presentacion.isEmpty
            ? item.producto.nombre
            : '${item.producto.nombre} ${item.producto.presentacion}'),
        t(item.categoria.nombre),
        n(item.stock),
        n(item.producto.stockMinimo),
        t(_estado(item)),
      ]);
    }
  }

  if (libro.sheets.containsKey('Sheet1')) libro.delete('Sheet1');
  libro.setDefaultSheet('Productos');
  return libro.encode() ?? <int>[];
}
