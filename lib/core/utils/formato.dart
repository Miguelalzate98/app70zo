import 'package:intl/intl.dart';

/// Formatea un valor en pesos colombianos, sin decimales: $12.500
String formatoPesos(num valor) {
  final redondeado = valor.round();
  final digitos = redondeado.abs().toString();
  final texto = StringBuffer();
  for (var i = 0; i < digitos.length; i++) {
    if (i > 0 && (digitos.length - i) % 3 == 0) texto.write('.');
    texto.write(digitos[i]);
  }
  final signo = redondeado < 0 ? '-' : '';
  return '$signo\$$texto';
}

/// "24 oct 2026, 10:15 p. m."
///
/// Requiere haber llamado initializeDateFormatting('es') (lo hace main.dart).
String formatoFechaHora(DateTime fecha) {
  return DateFormat('d MMM yyyy, h:mm a', 'es').format(fecha);
}
