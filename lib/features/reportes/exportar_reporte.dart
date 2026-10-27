import 'dart:io';

import 'package:excel/excel.dart' as xl;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../../core/utils/formato.dart';
import '../cierre/widgets_cierre.dart';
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

  final resumen = libro['Resumen'];
  final r = reporte.resumen;
  for (final fila in <List<xl.CellValue>>[
    [t(discoteca)],
    [t('Periodo'), t(textoPeriodo(reporte.periodo))],
    [],
    [t('Noches cerradas'), n(r.noches)],
    [t('Unidades vendidas'), n(r.unidades)],
    [t('Ventas según conteo'), n(r.ventas)],
    [t('Recaudado'), n(r.recaudado)],
    [t('Diferencia neta'), n(r.recaudado - r.ventas)],
    [t('Faltantes'), n(r.faltanteTotal)],
    [t('Noches con faltante'), n(r.nochesConFaltante)],
    [t('Costo de lo vendido'), n(r.ventas - r.ganancia)],
    [t('Ganancia bruta'), n(r.ganancia)],
    [t('Compras netas'), n(reporte.totalCompras)],
    [t('Pérdidas por salidas (costo)'), n(reporte.costoPerdidas)],
    [t('Faltantes de inventario (costo)'), n(reporte.diferencias.valorFaltante)],
  ]) {
    resumen.appendRow(fila);
  }

  final noches = libro['Noches'];
  noches.appendRow([
    t('Noche'),
    t('Unidades'),
    t('Ventas'),
    t('Recaudado'),
    t('Diferencia'),
    t('Costo'),
    t('Ganancia'),
  ]);
  for (final c in reporte.noches) {
    noches.appendRow([
      t(formatoFechaCorta(c.jornada)),
      n(c.unidadesVendidas),
      n(c.ventasEsperadas),
      n(c.recaudado),
      n(c.diferencia),
      n(c.costoVendido),
      n(c.ventasEsperadas - c.costoVendido),
    ]);
  }

  final productos = libro['Productos'];
  productos.appendRow([
    t('Producto'),
    t('Categoría'),
    t('Unidades'),
    t('Ventas'),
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

  final metodos = libro['Recaudo'];
  metodos.appendRow([t('Método de pago'), t('Valor')]);
  for (final m in reporte.metodos.entries) {
    metodos.appendRow([t(m.key), n(m.value)]);
  }

  final compras = libro['Compras'];
  compras.appendRow([
    t('Proveedor'),
    t('Compras'),
    t('Cantidad de compras'),
    t('Devoluciones'),
    t('Neto'),
  ]);
  for (final p in reporte.proveedores) {
    compras.appendRow([
      t(p.nombre),
      n(p.compras),
      n(p.cantidad),
      n(p.devoluciones),
      n(p.neto),
    ]);
  }

  final perdidas = libro['Pérdidas'];
  perdidas.appendRow([
    t('Tipo'),
    t('Registros'),
    t('Unidades'),
    t('Costo'),
    t('Valor de venta'),
  ]);
  for (final p in reporte.perdidas) {
    perdidas.appendRow([
      t(p.tipo.etiqueta),
      n(p.registros),
      n(p.unidades),
      n(p.costo),
      n(p.venta),
    ]);
  }
  final d = reporte.diferencias;
  perdidas
    ..appendRow([])
    ..appendRow([t('Faltantes de inventario'), t(''), n(d.unidadesFaltantes), n(d.valorFaltante)])
    ..appendRow([t('Sobrantes de inventario'), t(''), n(d.unidadesSobrantes), n(d.valorSobrante)]);

  if (libro.sheets.containsKey('Sheet1')) libro.delete('Sheet1');
  libro.setDefaultSheet('Resumen');
  return libro.encode() ?? <int>[];
}

// ---------------------------------------------------------------------------
// PDF
// ---------------------------------------------------------------------------

/// Las fuentes básicas del PDF solo tienen caracteres latinos (Latin-1).
String _latino(String texto) => texto
    .replaceAll(' ', ' ')
    .replaceAll(' ', ' ')
    .replaceAll(RegExp(r'[^\u0000-ÿ]'), '');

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

  documento.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.letter,
      margin: const pw.EdgeInsets.all(32),
      build: (contexto) => [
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
        fila('Ventas según conteo', formatoPesos(r.ventas)),
        fila('Recaudado', formatoPesos(r.recaudado)),
        fila(
          'Diferencia neta',
          textoDiferencia(r.recaudado - r.ventas),
          fuerte: true,
        ),
        fila(
          'Faltantes',
          '${formatoPesos(r.faltanteTotal)} en ${r.nochesConFaltante} noches',
        ),
        fila('Costo de lo vendido', formatoPesos(r.ventas - r.ganancia)),
        fila('Ganancia bruta', formatoPesos(r.ganancia), fuerte: true),
        if (margen != null) fila('Margen', formatoPorcentaje(margen)),
        fila('Compras netas', formatoPesos(reporte.totalCompras)),
        fila('Pérdidas por salidas (costo)', formatoPesos(reporte.costoPerdidas)),
        if (reporte.noches.isNotEmpty) ...[
          titulo('Ventas por noche'),
          tabla(
            ['Noche', 'Unidades', 'Ventas', 'Recaudado', 'Diferencia'],
            [
              for (final c in reporte.noches)
                [
                  formatoFechaCorta(c.jornada),
                  '${c.unidadesVendidas}',
                  formatoPesos(c.ventasEsperadas),
                  formatoPesos(c.recaudado),
                  textoDiferencia(c.diferencia),
                ],
            ],
          ),
        ],
        if (reporte.metodos.isNotEmpty) ...[
          titulo('Recaudo por método de pago'),
          for (final m in reporte.metodos.entries)
            fila(m.key, formatoPesos(m.value)),
        ],
        if (reporte.productos.isNotEmpty) ...[
          titulo('Productos vendidos'),
          tabla(
            ['Producto', 'Unidades', 'Ventas', 'Ganancia'],
            [
              for (final p in reporte.productos)
                [
                  p.nombre,
                  '${p.unidades}',
                  formatoPesos(p.ventas),
                  formatoPesos(p.ganancia),
                ],
            ],
          ),
        ],
        if (reporte.categorias.isNotEmpty) ...[
          titulo('Ventas por categoría'),
          tabla(
            ['Categoría', 'Unidades', 'Ventas'],
            [
              for (final c in reporte.categorias)
                [c.nombre, '${c.unidades}', formatoPesos(c.ventas)],
            ],
          ),
        ],
        if (reporte.proveedores.isNotEmpty) ...[
          titulo('Compras por proveedor'),
          tabla(
            ['Proveedor', 'Compras', 'Devoluciones', 'Neto'],
            [
              for (final p in reporte.proveedores)
                [
                  p.nombre,
                  formatoPesos(p.compras),
                  formatoPesos(p.devoluciones),
                  formatoPesos(p.neto),
                ],
            ],
          ),
        ],
        titulo('Pérdidas'),
        if (reporte.perdidas.isEmpty)
          pw.Text('Sin salidas sin venta en el periodo.')
        else
          tabla(
            ['Tipo', 'Registros', 'Unidades', 'Costo', 'Valor de venta'],
            [
              for (final p in reporte.perdidas)
                [
                  p.tipo.etiqueta,
                  '${p.registros}',
                  '${p.unidades}',
                  formatoPesos(p.costo),
                  formatoPesos(p.venta),
                ],
            ],
          ),
        pw.SizedBox(height: 6),
        fila(
          'Faltantes de inventario en conteos',
          '${reporte.diferencias.unidadesFaltantes} und · '
              '${formatoPesos(reporte.diferencias.valorFaltante)}',
        ),
        fila(
          'Sobrantes de inventario en conteos',
          '${reporte.diferencias.unidadesSobrantes} und · '
              '${formatoPesos(reporte.diferencias.valorSobrante)}',
        ),
      ],
    ),
  );
  return documento.save();
}
