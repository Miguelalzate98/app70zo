import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../../core/plataforma/compartir_archivo.dart';
import '../../core/utils/compartir.dart';
import '../../core/utils/formato.dart';
import '../../core/utils/jornada.dart';
import '../../core/utils/whatsapp.dart';
import '../../core/widgets/logo.dart';
import 'calculos_cierre.dart';
import 'cierres_repository.dart';
import 'widgets_cierre.dart';

/// Lo vendido de una categoría.
class GrupoVendido {
  GrupoVendido(this.nombre);

  final String nombre;
  final lineas = <LineaConProductoCierre>[];

  int get unidades => lineas.fold(0, (s, l) => s + l.linea.vendido);
  int get venta =>
      lineas.fold(0, (s, l) => s + l.linea.vendido * l.linea.precioVenta);
}

/// Lo vendido, agrupado por categoría (la de más venta primero) y, dentro
/// de cada una, de más a menos vendido.
///
/// [categorias]: id de la categoría -> nombre.
List<GrupoVendido> vendidoPorCategoria(
  DetalleCierre detalle,
  Map<String, String> categorias,
) {
  final grupos = <String, GrupoVendido>{};
  for (final l in detalle.lineas.where((l) => l.linea.vendido > 0)) {
    final nombre = categorias[l.producto.categoriaId] ?? 'Otros';
    grupos.putIfAbsent(nombre, () => GrupoVendido(nombre)).lineas.add(l);
  }
  for (final g in grupos.values) {
    g.lineas.sort((a, b) {
      final porUnidades = b.linea.vendido.compareTo(a.linea.vendido);
      return porUnidades != 0
          ? porUnidades
          : a.producto.nombre.compareTo(b.producto.nombre);
    });
  }
  return grupos.values.toList()..sort((a, b) => b.venta.compareTo(a.venta));
}

String nombreProductoCierre(LineaConProductoCierre l) =>
    l.producto.presentacion.isEmpty
        ? l.producto.nombre
        : '${l.producto.nombre} ${l.producto.presentacion}';

/// Resumen del cierre en texto, listo para WhatsApp.
String textoCierre(
  DetalleCierre detalle, {
  required String discoteca,
  Map<String, String> categorias = const {},
}) {
  final cierre = detalle.cierre;

  final texto = StringBuffer()
    ..writeln('*$discoteca · Cierre*')
    ..writeln(nombreJornada(cierre.jornada))
    ..writeln();
  if (cierre.anulado) {
    texto
      ..writeln('*CIERRE ANULADO*: ${cierre.motivoAnulacion ?? ''}')
      ..writeln();
  }

  // Lo primero que se quiere saber: cuánto se vendió y si la caja cuadró.
  texto.writeln('💰 *Venta: ${formatoPesos(cierre.ventasEsperadas)}*');
  if (cierre.recaudado > 0) {
    final estado = estadoCaja(cierre.diferencia);
    texto.writeln(
      estado == EstadoCaja.cuadra
          ? '✅ La caja cuadra'
          : '⚠️ Caja: ${textoDiferencia(cierre.diferencia)}',
    );
  }
  final top = [...detalle.lineas.where((l) => l.linea.vendido > 0)]
    ..sort((a, b) => b.linea.vendido.compareTo(a.linea.vendido));
  if (top.isNotEmpty) {
    texto
      ..writeln()
      ..writeln('🏆 *Lo más vendido*');
    const medallas = ['🥇', '🥈', '🥉'];
    for (var i = 0; i < top.length && i < 3; i++) {
      texto.writeln(
        '${medallas[i]} ${nombreProductoCierre(top[i])}: '
        '${top[i].linea.vendido}',
      );
    }
  }
  texto
    ..writeln()
    ..writeln('📋 *Detalle*')
    ..writeln();

  for (final grupo in vendidoPorCategoria(detalle, categorias)) {
    texto.writeln('*${grupo.nombre.toUpperCase()}*');
    for (final l in grupo.lineas) {
      texto.writeln(
        '   ${l.linea.vendido} x ${nombreProductoCierre(l)} '
        '(${formatoPesos(l.linea.precioVenta)}) = '
        '${formatoPesos(l.linea.vendido * l.linea.precioVenta)}',
      );
    }
    texto.writeln();
  }

  texto
    ..writeln('Unidades vendidas: ${cierre.unidadesVendidas}')
    ..writeln('*Total de venta: ${formatoPesos(cierre.ventasEsperadas)}*');
  if (cierre.recaudado > 0) {
    texto.writeln('Dinero recibido: ${formatoPesos(cierre.recaudado)}');
    for (final recaudo in detalle.recaudos) {
      texto.writeln('   ${recaudo.nombreMetodo}: ${formatoPesos(recaudo.valor)}');
    }
    texto.writeln('Caja: ${textoDiferencia(cierre.diferencia)}');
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

Future<void> compartirTexto(
  DetalleCierre detalle, {
  required String discoteca,
  Map<String, String> categorias = const {},
}) {
  return SharePlus.instance.share(
    ShareParams(
      text: textoCierre(detalle, discoteca: discoteca, categorias: categorias),
      sharePositionOrigin: origenCompartir(),
    ),
  );
}

/// Abre WhatsApp con el resumen de la noche ya escrito (se elige a quién).
Future<bool> enviarCierreWhatsApp(
  DetalleCierre detalle, {
  required String discoteca,
  Map<String, String> categorias = const {},
}) {
  return abrirWhatsApp(
    null,
    textoCierre(detalle, discoteca: discoteca, categorias: categorias),
  );
}

/// Genera el PDF del cierre y abre el menú para compartirlo.
Future<void> compartirPdf(
  DetalleCierre detalle, {
  required String discoteca,
  Map<String, String> categorias = const {},
}) async {
  final bytes = await pdfCierre(
    detalle,
    discoteca: discoteca,
    categorias: categorias,
  );
  final j = detalle.cierre.jornada;
  final nombre = 'cierre_${j.year}-${_dos(j.month)}-${_dos(j.day)}.pdf';
  await compartirArchivo(
    bytes: bytes,
    nombre: nombre,
    tipo: 'application/pdf',
    asunto: 'Cierre ${nombreJornada(j)}',
  );
}

String _dos(int n) => n.toString().padLeft(2, '0');

/// Las fuentes básicas del PDF solo tienen caracteres latinos (Latin-1).
/// Cambia los espacios especiales por espacios normales y quita el resto
/// (por ejemplo, emojis en el nombre de un producto).
String _latino(String texto) => texto
    .replaceAll(' ', ' ')
    .replaceAll(' ', ' ')
    .replaceAll(RegExp(r'[^\u0000-ÿ]'), '');

Future<List<int>> pdfCierre(
  DetalleCierre detalle, {
  required String discoteca,
  Map<String, String> categorias = const {},
}) async {
  final cierre = detalle.cierre;
  final documento =
      pw.Document(title: 'Cierre ${nombreJornada(cierre.jornada)}');
  final gris = PdfColor.fromInt(0xFF666666);

  pw.Widget fila(String etiqueta, String valor, {bool negrita = false}) {
    final estilo =
        negrita ? pw.TextStyle(fontWeight: pw.FontWeight.bold) : null;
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

  final grupos = vendidoPorCategoria(detalle, categorias);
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
        fila(
          'Total de venta',
          formatoPesos(cierre.ventasEsperadas),
          negrita: true,
        ),
        if (cierre.recaudado > 0) ...[
          fila('Dinero recibido', formatoPesos(cierre.recaudado)),
          for (final r in detalle.recaudos)
            fila('    ${r.nombreMetodo}', formatoPesos(r.valor)),
          fila('Caja', textoDiferencia(cierre.diferencia)),
        ],
        if (cierre.nota != null) ...[
          pw.SizedBox(height: 8),
          pw.Text(_latino('Nota: ${cierre.nota}')),
        ],
        pw.SizedBox(height: 16),
        pw.Text(
          'Lo que se vendió',
          style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 6),
        pw.TableHelper.fromTextArray(
          headerStyle:
              pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9),
          cellStyle: const pw.TextStyle(fontSize: 9),
          headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
          cellAlignments: {
            for (var i = 1; i <= 3; i++) i: pw.Alignment.centerRight,
          },
          headers: const ['Artículo', 'Vendidas', 'Precio', 'Total'],
          data: [
            for (final grupo in grupos) ...[
              [
                grupo.nombre.toUpperCase(),
                '${grupo.unidades}',
                '',
                formatoPesos(grupo.venta),
              ].map(_latino).toList(),
              for (final l in grupo.lineas)
                [
                  '   ${nombreProductoCierre(l)}',
                  '${l.linea.vendido}',
                  formatoPesos(l.linea.precioVenta),
                  formatoPesos(l.linea.vendido * l.linea.precioVenta),
                ].map(_latino).toList(),
            ],
            [
              'TOTAL',
              '${cierre.unidadesVendidas}',
              '',
              formatoPesos(cierre.ventasEsperadas),
            ].map(_latino).toList(),
          ],
        ),
      ],
    ),
  );
  return documento.save();
}
