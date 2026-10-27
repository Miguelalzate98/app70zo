import 'package:intl/intl.dart';

/// Horas de corte permitidas: de medianoche (0) a mediodía (12).
final List<int> horasCortePermitidas =
    List<int>.unmodifiable(List<int>.generate(13, (i) => i));

/// Devuelve la fecha de la noche (jornada) a la que pertenece [momento].
///
/// En una discoteca la noche cruza la medianoche: con corte a las 6, algo
/// que ocurre el sábado a las 2:00 a. m. pertenece a la noche del viernes.
DateTime fechaDeJornada(DateTime momento, {required int horaCorte}) {
  if (!horasCortePermitidas.contains(horaCorte)) {
    throw RangeError.range(horaCorte, 0, 12, 'horaCorte');
  }
  final desplazado = momento.subtract(Duration(hours: horaCorte));
  return DateTime(desplazado.year, desplazado.month, desplazado.day);
}

/// "Noche del viernes 23 de octubre".
///
/// Requiere haber llamado initializeDateFormatting('es') (lo hace main.dart).
String nombreJornada(DateTime fechaJornada) {
  final texto = DateFormat("EEEE d 'de' MMMM", 'es').format(fechaJornada);
  return 'Noche del $texto';
}

/// Texto para mostrar una hora de corte: "6:00 a. m.".
String etiquetaHora(int hora) {
  if (hora == 0) return '12:00 a. m. (medianoche)';
  if (hora == 12) return '12:00 p. m. (mediodía)';
  return '$hora:00 a. m.';
}
