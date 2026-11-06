import 'dart:io';

import 'package:excel/excel.dart' as xl;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../../core/utils/compartir.dart';
import '../../core/utils/formato.dart';
import '../../core/widgets/logo.dart';
import '../inventario/calculos.dart';
import 'reporte.dart';

String textoPeriodo(Periodo p) =>
    '${formatoFechaCorta(p.desde)} a ${formatoFechaCorta(p.hasta)}';

String _nombreArchivo(Periodo p, String extension) {
  String f(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
  return 'reporte_${f(p.desde)}_a_${f(p.hasta)}.$extension';
}

Future<void> _compartirArchivo(
  List<int> bytes,
  String nombre,
  String tipo,
  String asunto,
) async {
  final carpeta = await getTemporaryDirectory();
  final archivo = File('${carpeta.path}/$nombre');
  await archivo.writeAsBytes(bytes, flush: true);
  await SharePlus.instance.share(
    ShareParams(
      files: [XFile(archivo.path, mimeType: tipo)],
      subject: asunto,
      sharePositionOrigin: origenCompartir(),
    ),
  );
}

// ---------------------------------------------------------------------------
// Excel
// ---------------------------------------------------------------------------

Future<void> compartirExcel(Reporte reporte, {required String discoteca}) {
  final bytes = excelReporte(reporte, discoteca: discoteca);
  return _compartirArchivo(
    bytes,
    _nombreArchivo(reporte.periodo, 'xlsx'),
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    'Reporte $discoteca ${textoPeriodo(reporte.periodo)}',
  );
}

List<int> excelReporte(Reporte reporte, {required String discoteca}) {
  final libro = xl.Excel.createExcel();

  xl.CellValue t(String texto) => xl.TextCellValue(texto);
  xl.CellValue n(int numero) => xl.IntCellValue(numero);

  final r = reporte.resumen;
  final margen = reporte.margen;
  final resumen = libro['Resumen'];
  for (final fila in <List<xl.CellValue>>[
    [t(discoteca)],
    [t('Periodo'), t(textoPeriodo(reporte.periodo))],
    [],
    [t('Noches cerradas'), n(r.noches)],
    [t('Unidades vendidas'), n(r.unidades)],
    [t('Total vendido'), n(r.ventas)],
    [t('Costo de lo vendido'), n(r.ventas - r.ganancia)],
    [t('Ganancia'), n(r.ganancia)],
    if (margen != null) [t('Margen'), t(formatoPorcentaje(margen))],
    [t('Promedio por noche'), n(r.promedioVentas)],
    [],
    [t('Compras netas'), n(reporte.totalCompras)],
    [t('Debes de esas compras'), n(reporte.deudaCompras)],
    if (r.recaudado > 0) ...[
      [],
      [t('Dinero recibido'), n(r.recaudado)],
    ],
  ]) {
    resumen.appendRow(fila);
  }

  final noches = libro['Noches'];
  noches.appendRow([
    t('Noche'),
    t('Unidades'),
    t('Venta'),
    t('Costo'),
    t('Ganancia'),
  ]);
  for (final c in reporte.noches) {
    noches.appendRow([
      t(formatoFechaCorta(c.jornada)),
      n(c.unidadesVendidas),
      n(c.ventasEsperadas),
      n(c.costoVendido),
      n(c.ventasEsperadas - c.costoVendido),
    ]);
  }

  final productos = libro['Productos'];
  productos.appendRow([
    t('Producto'),
    t('Categoría'),
    t('Unidades'),
    t('Venta'),
    t('Costo'),
    t('Ganancia'),
  ]);
  for (final p in reporte.productos) {
    productos.appendRow([
      t(p.nombre),
      t(p.categoria),
      n(p.unidades),
      n(p.ventas),
      n(p.costo),
      n(p.ganancia),
    ]);
  }

  final categorias = libro['Categorías'];
  categorias.appendRow([t('Categoría'), t('Unidades'), t('Venta')]);
  for (final c in reporte.categorias) {
    categorias.appendRow([t(c.nombre), n(c.unidades), n(c.ventas)]);
  }

  final compras = libro['Compras'];
  compras.appendRow([
    t('Proveedor'),
    t('Facturas'),
    t('Compras'),
    t('Devoluciones'),
    t('Neto'),
    t('Debes'),
  ]);
  for (final p in reporte.proveedores) {
    compras.appendRow([
      t(p.nombre),
      n(p.cantidad),
      n(p.compras),
      n(p.devoluciones),
      n(p.neto),
      n(p.debe),
    ]);
  }

  if (reporte.metodos.isNotEmpty) {
    final metodos = libro['Dinero recibido'];
    metodos.appendRow([t('Medio de pago'), t('Valor')]);
    for (final m in reporte.metodos.entries) {
      metodos.appendRow([t(m.key), n(m.value)]);
    }
  }

  if (libro.sheets.containsKey('Sheet1')) libro.delete('Sheet1');
  libro.setDefaultSheet('Resumen');
  return libro.encode() ?? <int>[];
}

// ---------------------------------------------------------------------------
// PDF
// ---------------------------------------------------------------------------

/// Las fuentes básicas del PDF solo tienen caracteres latinos (Latin-1).
String _latino(String texto) => texto
    .replaceAll('\u202F', ' ')
    .replaceAll('\u00A0', ' ')
    .replaceAll(RegExp(r'[^\u0000-\u00FF]'), '');

Future<void> compartirPdfReporte(
  Reporte reporte, {
  required String discoteca,
}) async {
  final bytes = await pdfReporte(reporte, discoteca: discoteca);
  await _compartirArchivo(
    bytes,
    _nombreArchivo(reporte.periodo, 'pdf'),
    'application/pdf',
    'Reporte $discoteca ${textoPeriodo(reporte.periodo)}',
  );
}

Future<List<int>> pdfReporte(
  Reporte reporte, {
  required String discoteca,
}) async {
  final documento = pw.Document(title: 'Reporte $discoteca');
  final r = reporte.resumen;
  final gris = PdfColor.fromInt(0xFF666666);
  final negrita = pw.TextStyle(fontWeight: pw.FontWeight.bold);

  pw.Widget titulo(String texto) => pw.Padding(
        padding: const pw.EdgeInsets.only(top: 16, bottom: 6),
        child: pw.Text(
          _latino(texto),
          style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
        ),
      );

  pw.Widget fila(String etiqueta, String valor, {bool fuerte = false}) =>
      pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 2),
        child: pw.Row(
          children: [
            pw.Expanded(
              child: pw.Text(_latino(etiqueta), style: fuerte ? negrita : null),
            ),
            pw.Text(_latino(valor), style: fuerte ? negrita : null),
          ],
        ),
      );

  pw.Widget tabla(List<String> encabezados, List<List<String>> datos) =>
      pw.TableHelper.fromTextArray(
        headers: encabezados.map(_latino).toList(),
        data: [for (final f in datos) f.map(_latino).toList()],
        headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9),
        cellStyle: const pw.TextStyle(fontSize: 9),
        headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
        cellAlignments: {
          for (var i = 1; i < encabezados.length; i++)
            i: pw.Alignment.centerRight,
        },
      );

  final margen = reporte.margen;
  final logo = await logoParaPdf();

  documento.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.letter,
      margin: const pw.EdgeInsets.all(32),
      build: (contexto) => [
        if (logo != null)
          pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 8),
            child: pw.Image(logo, width: 60, height: 60),
          ),
        pw.Text(
          _latino(discoteca),
          style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
        ),
        pw.Text(_latino('Reporte del ${textoPeriodo(reporte.periodo)}')),
        pw.Text(
          _latino('Generado el ${formatoFechaHora(DateTime.now())}'),
          style: pw.TextStyle(color: gris, fontSize: 10),
        ),
        titulo('Resumen'),
        fila('Noches cerradas', '${r.noches}'),
        fila('Unidades vendidas', separarMiles(r.unidades)),
        fila('Total vendido', formatoPesos(r.ventas), fuerte: true),
        fila('Costo de lo vendido', formatoPesos(r.ventas - r.ganancia)),
        fila(
          margen == null
              ? 'Ganancia'
              : 'Ganancia (${formatoPorcentaje(margen)})',
          formatoPesos(r.ganancia),
          fuerte: true,
        ),
        fila('Promedio por noche', formatoPesos(r.promedioVentas)),
        pw.SizedBox(height: 6),
        fila('Compras netas', formatoPesos(reporte.totalCompras)),
        fila('Debes de esas compras', formatoPesos(reporte.deudaCompras)),
        if (r.recaudado > 0)
          fila('Dinero recibido', formatoPesos(r.recaudado)),
        if (reporte.noches.isNotEmpty) ...[
          titulo('Venta de cada noche'),
          tabla(
            ['Noche', 'Unidades', 'Venta', 'Ganancia'],
            [
              for (final c in reporte.noches)
                [
                  formatoFechaCorta(c.jornada),
                  '${c.unidadesVendidas}',
                  formatoPesos(c.ventasEsperadas),
                  formatoPesos(c.ventasEsperadas - c.costoVendido),
                ],
            ],
          ),
        ],
        if (reporte.productos.isNotEmpty) ...[
          titulo('Lo que más se vendió'),
          tabla(
            ['#', 'Producto', 'Unidades', 'Venta', 'Ganancia'],
            [
              for (var i = 0; i < reporte.productos.length; i++)
                [
                  '${i + 1}',
                  reporte.productos[i].nombre,
                  '${reporte.productos[i].unidades}',
                  formatoPesos(reporte.productos[i].ventas),
                  formatoPesos(reporte.productos[i].ganancia),
                ],
            ],
          ),
        ],
        if (reporte.categorias.isNotEmpty) ...[
          titulo('Ventas por categoría'),
          tabla(
            ['Categoría', 'Unidades', 'Venta'],
            [
              for (final c in reporte.categorias)
                [c.nombre, '${c.unidades}', formatoPesos(c.ventas)],
            ],
          ),
        ],
        if (reporte.proveedores.isNotEmpty) ...[
          titulo('Compras por proveedor'),
          tabla(
            ['Proveedor', 'Facturas', 'Neto', 'Debes'],
            [
              for (final p in reporte.proveedores)
                [
                  p.nombre,
                  '${p.cantidad}',
                  formatoPesos(p.neto),
                  formatoPesos(p.debe),
                ],
            ],
          ),
        ],
        if (reporte.metodos.isNotEmpty && r.recaudado > 0) ...[
          titulo('Dinero recibido'),
          for (final m in reporte.metodos.entries)
            fila(m.key, formatoPesos(m.value)),
        ],
      ],
    ),
  );
  return documento.save();
}
