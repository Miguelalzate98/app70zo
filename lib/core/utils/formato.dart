import 'package:intl/intl.dart';

/// Separa miles con punto, sin signo de pesos: 12.500
String separarMiles(int valor) {
  final digitos = valor.abs().toString();
  final texto = StringBuffer();
  for (var i = 0; i < digitos.length; i++) {
    if (i > 0 && (digitos.length - i) % 3 == 0) texto.write('.');
    texto.write(digitos[i]);
  }
  return valor < 0 ? '-$texto' : texto.toString();
}

/// Formatea un valor en pesos colombianos, sin decimales: $12.500
String formatoPesos(num valor) {
  final redondeado = valor.round();
  final signo = redondeado < 0 ? '-' : '';
  return '$signo\$${separarMiles(redondeado.abs())}';
}

/// Cantidad con signo: +12, -3, 0.
String conSigno(int valor) => valor > 0 ? '+$valor' : '$valor';

/// "24 oct 2026, 10:15 p. m."
///
/// Requiere haber llamado initializeDateFormatting('es') (lo hace main.dart).
String formatoFechaHora(DateTime fecha) {
  return DateFormat('d MMM yyyy, h:mm a', 'es').format(fecha);
}

/// "vie 23 de oct"
///
/// Requiere haber llamado initializeDateFormatting('es') (lo hace main.dart).
String formatoFechaCorta(DateTime fecha) {
  return DateFormat("EEE d 'de' MMM", 'es').format(fecha);
}
