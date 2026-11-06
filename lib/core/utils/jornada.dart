import 'package:intl/intl.dart';

/// Horas de corte permitidas: de medianoche (0) a las 4:00 p. m. (16).
final List<int> horasCortePermitidas =
List<int>.unmodifiable(List<int>.generate(17, (i) => i));

/// Devuelve la fecha de la noche (jornada) a la que pertenece [momento].
///
/// En una discoteca la noche cruza la medianoche. Con corte a las 16
/// (4:00 p. m., hora en que abre), todo lo que pase desde el viernes a las
/// 4:00 p. m. hasta el sábado a las 3:59 p. m. es la noche del viernes.
DateTime fechaDeJornada(DateTime momento, {required int horaCorte}) {
  if (!horasCortePermitidas.contains(horaCorte)) {
    throw RangeError.range(horaCorte, 0, 16, 'horaCorte');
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

/// Texto para mostrar una hora de corte: "6:00 a. m.", "4:00 p. m.".
String etiquetaHora(int hora) {
  if (hora == 0) return '12:00 a. m. (medianoche)';
  if (hora == 12) return '12:00 p. m. (mediodía)';
  if (hora > 12) return '${hora - 12}:00 p. m.';
  return '$hora:00 a. m.';
}

// ---------------------------------------------------------------------------
// Horario de la discoteca
// ---------------------------------------------------------------------------

/// La discoteca abre a las 4:00 p. m. (16 h)...
const horaApertura = 16;

/// ...y cierra a las 4:00 a. m. del día siguiente.
const horaCierreLocal = 4;

/// true si a esta hora la discoteca está abierta (4 p. m. a 4 a. m.).
bool discotecaAbierta(DateTime momento) =>
    momento.hour >= horaApertura || momento.hour < horaCierreLocal;

/// "Cierra en 3 h 20 min" o "Abre en 5 h 10 min".
String textoProximoCambio(DateTime momento) {
  final abierta = discotecaAbierta(momento);
  final hoy = DateTime(momento.year, momento.month, momento.day);
  DateTime cambio;
  if (abierta) {
    cambio = momento.hour >= horaApertura
        ? hoy.add(const Duration(days: 1, hours: horaCierreLocal))
        : hoy.add(const Duration(hours: horaCierreLocal));
  } else {
    cambio = hoy.add(const Duration(hours: horaApertura));
  }
  final falta = cambio.difference(momento);
  final horas = falta.inHours;
  final minutos = falta.inMinutes % 60;
  final texto = horas > 0 ? '$horas h $minutos min' : '$minutos min';
  return abierta ? 'Cierra en $texto' : 'Abre en $texto';
}