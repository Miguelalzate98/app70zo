import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../../core/utils/formato.dart';
import '../../core/utils/jornada.dart';
import '../inventario/calculos.dart';
import 'cierres_repository.dart';
import 'widgets_cierre.dart';

/// Resumen del cierre en texto, listo para WhatsApp.
String textoCierre(DetalleCierre detalle, {required String discoteca}) {
  final cierre = detalle.cierre;
  final vendidos = detalle.lineas.where((l) => l.linea.vendido > 0).toList()
    ..sort((a, b) => b.linea.vendido.compareTo(a.linea.vendido));

  final texto = StringBuffer()
    ..writeln('*$discoteca · Cierre*')
    ..writeln(nombreJornada(cierre.jornada))
    ..writeln();
  if (cierre.anulado) {
    texto
      ..writeln('*CIERRE ANULADO*: ${cierre.motivoAnulacion ?? ''}')
      ..writeln();
  }
  texto
    ..writeln('Unidades vendidas: ${cierre.unidadesVendidas}')
    ..writeln('Ventas según conteo: ${formatoPesos(cierre.ventasEsperadas)}')
    ..writeln('Recaudado: ${formatoPesos(cierre.recaudado)}');
  for (final recaudo in detalle.recaudos) {
    texto.writeln('   ${recaudo.nombreMetodo}: ${formatoPesos(recaudo.valor)}');
  }
  texto
    ..writeln('*Diferencia: ${textoDiferencia(cierre.diferencia)}*')
    ..writeln('Ganancia bruta: ${formatoPesos(detalle.gananciaBruta)}');

  if (vendidos.isNotEmpty) {
    texto
      ..writeln()
      ..writeln('*Más vendidos*');
    for (final l in vendidos.take(10)) {
      texto.writeln('   ${l.linea.vendido} · ${_nombre(l)}');
    }
  }

  final sobrantes = detalle.lineas.where((l) => l.linea.sobrante > 0).toList();
  if (sobrantes.isNotEmpty) {
    texto
      ..writeln()
      ..writeln('*Hubo más de lo esperado*');
    for (final l in sobrantes) {
      texto.writeln('   +${l.linea.sobrante} · ${_nombre(l)}');
    }
  }

  if (cierre.nota != null) {
    texto
      ..writeln()
      ..writeln('Nota: ${cierre.nota}');
  }
  texto
    ..writeln()
    ..write(
      'Cerró ${detalle.usuario ?? 'sin usuario'} · '
      '${formatoFechaHora(cierre.fecha)}',
    );
  return texto.toString();
}

String _nombre(LineaConProductoCierre l) => l.producto.presentacion.isEmpty
    ? l.producto.nombre
    : '${l.producto.nombre} ${l.producto.presentacion}';

Future<void> compartirTexto(DetalleCierre detalle, {required String discoteca}) {
  return SharePlus.instance.share(
    ShareParams(text: textoCierre(detalle, discoteca: discoteca)),
  );
}

/// Genera el PDF del cierre y abre el menú para compartirlo.
Future<void> compartirPdf(DetalleCierre detalle, {required String discoteca}) async {
  final bytes = await pdfCierre(detalle, discoteca: discoteca);
  final carpeta = await getTemporaryDirectory();
  final j = detalle.cierre.jornada;
  final nombre = 'cierre_${j.year}-${_dos(j.month)}-${_dos(j.day)}.pdf';
  final archivo = File('${carpeta.path}/$nombre');
  await archivo.writeAsBytes(bytes, flush: true);
  await SharePlus.instance.share(
    ShareParams(
      files: [XFile(archivo.path, mimeType: 'application/pdf')],
      subject: 'Cierre ${nombreJornada(j)}',
    ),
  );
}

String _dos(int n) => n.toString().padLeft(2, '0');

/// Las fuentes básicas del PDF solo tienen caracteres latinos (Latin-1).
/// Cambia los espacios especiales por espacios normales y quita el resto
/// (por ejemplo, emojis en el nombre de un producto).
String _latino(String texto) => texto
    .replaceAll('\u202f', ' ')
    .replaceAll('\u00a0', ' ')
    .replaceAll(RegExp(r'[^\u0000-\u00ff]'), '');

Future<List<int>> pdfCierre(
  DetalleCierre detalle, {
  required String discoteca,
}) async {
  final cierre = detalle.cierre;
  final documento = pw.Document(title: 'Cierre ${nombreJornada(cierre.jornada)}');
  final gris = PdfColor.fromInt(0xFF666666);

  pw.Widget fila(String etiqueta, String valor, {bool negrita = false}) {
    final estilo = negrita ? pw.TextStyle(fontWeight: pw.FontWeight.bold) : null;
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        children: [
          pw.Expanded(child: pw.Text(_latino(etiqueta), style: estilo)),
          pw.Text(_latino(valor), style: estilo),
        ],
      ),
    );
  }

  documento.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.letter,
      margin: const pw.EdgeInsets.all(32),
      build: (contexto) => [
        pw.Text(
          _latino(discoteca),
          style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
        ),
        pw.Text(_latino('Cierre - ${nombreJornada(cierre.jornada)}')),
        pw.Text(
          _latino(
            'Cerró ${detalle.usuario ?? 'sin usuario'} - '
            '${formatoFechaHora(cierre.fecha)}',
          ),
          style: pw.TextStyle(color: gris, fontSize: 10),
        ),
        if (cierre.anulado)
          pw.Padding(
            padding: const pw.EdgeInsets.only(top: 8),
            child: pw.Text(
              _latino('CIERRE ANULADO: ${cierre.motivoAnulacion ?? ''}'),
              style: pw.TextStyle(
                color: PdfColors.red,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),
        pw.SizedBox(height: 16),
        fila('Unidades vendidas', '${cierre.unidadesVendidas}'),
        fila('Ventas según conteo', formatoPesos(cierre.ventasEsperadas)),
        fila('Recaudado', formatoPesos(cierre.recaudado)),
        for (final r in detalle.recaudos)
          fila('    ${r.nombreMetodo}', formatoPesos(r.valor)),
        fila('Diferencia', textoDiferencia(cierre.diferencia), negrita: true),
        fila('Costo de lo vendido', formatoPesos(cierre.costoVendido)),
        fila('Ganancia bruta', formatoPesos(detalle.gananciaBruta), negrita: true),
        if (cierre.nota != null) ...[
          pw.SizedBox(height: 8),
          pw.Text(_latino('Nota: ${cierre.nota}')),
        ],
        pw.SizedBox(height: 16),
        pw.TableHelper.fromTextArray(
          headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9),
          cellStyle: const pw.TextStyle(fontSize: 9),
          headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
          cellAlignments: {
            for (var i = 1; i <= 7; i++) i: pw.Alignment.centerRight,
          },
          headers: const [
            'Producto',
            'Inicial',
            'Entradas',
            'Salidas',
            'Ajustes',
            'Contado',
            'Vendido',
            'Valor',
          ],
          data: [
            for (final l in detalle.lineas)
              [
                _nombre(l),
                '${l.linea.stockInicial}',
                '${l.linea.entradas}',
                '${l.linea.salidas}',
                conSigno(l.linea.ajustes),
                describirUnidades(l.linea.contado, l.producto.unidadesPorCaja),
                l.linea.sobrante > 0
                    ? '0 (+${l.linea.sobrante})'
                    : '${l.linea.vendido}',
                formatoPesos(l.linea.vendido * l.linea.precioVenta),
              ].map(_latino).toList(),
          ],
        ),
        pw.SizedBox(height: 8),
        pw.Text(
          'Vendido = inicial + entradas - salidas + ajustes - contado. '
          '(+N) indica unidades de más encontradas en el conteo.',
          style: pw.TextStyle(color: gris, fontSize: 8),
        ),
      ],
    ),
  );
  return documento.save();
}
