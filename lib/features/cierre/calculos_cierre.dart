/// Cálculos del cierre de la noche, sin base de datos (fáciles de probar).
library;

import '../../core/utils/formato.dart';

/// Lo vendido de un producto según el conteo.
///
/// Si se contó menos de lo que dice la app, la diferencia se vendió.
/// Si se contó más, no se vendió nada y sobra la diferencia (puede ser un
/// error de conteo o una compra sin registrar).
({int vendido, int sobrante}) calcularVendido({
  required int stockSistema,
  required int contado,
}) {
  final diferencia = stockSistema - contado;
  if (diferencia >= 0) return (vendido: diferencia, sobrante: 0);
  return (vendido: 0, sobrante: -diferencia);
}

/// Stock con el que empezó la noche, a partir del de ahora y de los
/// movimientos de la noche (entradas, salidas y ajustes).
int stockInicial({
  required int stockSistema,
  required int entradas,
  required int salidas,
  required int ajustes,
}) {
  return stockSistema - entradas + salidas - ajustes;
}

enum EstadoCaja {
  /// El dinero recaudado es igual a lo vendido.
  cuadra,

  /// Entró menos dinero del que corresponde a lo vendido.
  faltante,

  /// Entró más dinero del que corresponde a lo vendido.
  sobrante,
}

/// Diferencia de caja: positiva si sobra dinero, negativa si falta.
int diferenciaCaja({required int recaudado, required int esperado}) =>
    recaudado - esperado;

EstadoCaja estadoCaja(int diferencia) {
  if (diferencia == 0) return EstadoCaja.cuadra;
  return diferencia < 0 ? EstadoCaja.faltante : EstadoCaja.sobrante;
}

String etiquetaCaja(EstadoCaja estado) => switch (estado) {
  EstadoCaja.cuadra => 'Cuadra',
  EstadoCaja.faltante => 'Faltante',
  EstadoCaja.sobrante => 'Sobrante',
};

/// Día anterior a una jornada (las jornadas son fechas sin hora).
DateTime jornadaAnterior(DateTime jornada) =>
    DateTime(jornada.year, jornada.month, jornada.day - 1);

/// La noche que lo normal es cerrar a esta hora (null si ya está cerrada).
///
/// Es la noche actual, salvo entre las 4:00 p. m. y las 8:00 p. m.: a esa
/// hora la noche actual apenas empieza, y si la anterior no se cerró, lo
/// normal es que se esté cerrando esa (con retraso).
///
/// [dias]: días que abre la discoteca (1 = lunes ... 7 = domingo). Una
/// noche de un día que no abre no se propone para cerrar con retraso.
DateTime? nocheParaCerrar({
  required DateTime ahora,
  required DateTime actual,
  required Set<DateTime> cerradas,
  Set<int>? dias,
}) {
  final anterior = jornadaAnterior(actual);
  final empezando = ahora.hour >= 16 && ahora.hour < 20;
  final abreAnterior = dias == null || dias.contains(anterior.weekday);
  if (empezando && abreAnterior && !cerradas.contains(anterior)) {
    return anterior;
  }
  if (!cerradas.contains(actual)) return actual;
  return null;
}

/// Noches anteriores a [actual] que quedaron sin cerrar, de la más vieja a
/// la más reciente.
///
/// Solo cuenta los días que abre la discoteca ([dias]) y las noches
/// después del primer cierre (una app recién empezada no pide cerrar noches
/// de antes). Mira hasta [maxDias] días atrás.
List<DateTime> nochesAtrasadas({
  required DateTime actual,
  required Set<DateTime> cerradas,
  Set<int>? dias,
  int maxDias = 31,
}) {
  if (cerradas.isEmpty) return const [];
  final primera = cerradas.reduce((a, b) => a.isBefore(b) ? a : b);
  final resultado = <DateTime>[];
  for (var i = maxDias; i >= 1; i--) {
    final noche = DateTime(actual.year, actual.month, actual.day - i);
    if (!noche.isAfter(primera)) continue;
    if (dias != null && !dias.contains(noche.weekday)) continue;
    if (cerradas.contains(noche)) continue;
    resultado.add(noche);
  }
  return resultado;
}

/// "lun 2 de nov, mar 3 de nov y mié 4 de nov". Si son más de 4, las
/// primeras 4 y "y 3 más".
String listaDeNoches(List<DateTime> noches) {
  final textos = [for (final n in noches.take(4)) formatoFechaCorta(n)];
  if (textos.isEmpty) return '';
  final resto = noches.length - textos.length;
  if (resto > 0) return '${textos.join(', ')} y $resto más';
  if (textos.length == 1) return textos.first;
  return '${textos.sublist(0, textos.length - 1).join(', ')} '
      'y ${textos.last}';
}

/// Noches que quedaron cerradas más de una vez (por ejemplo, desde el
/// celular y el iPad casi al mismo tiempo). Recibe las noches de los
/// cierres vigentes. La más reciente primero.
List<DateTime> nochesRepetidas(Iterable<DateTime> jornadasVigentes) {
  final vistas = <DateTime>{};
  final repetidas = <DateTime>{};
  for (final jornada in jornadasVigentes) {
    if (!vistas.add(jornada)) repetidas.add(jornada);
  }
  return repetidas.toList()..sort((a, b) => b.compareTo(a));
}
