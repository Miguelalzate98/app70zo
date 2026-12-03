import '../../core/database/database.dart';

/// Totales de varias noches cerradas (sin contar cierres anulados).
class ResumenNoches {
  const ResumenNoches({
    required this.noches,
    required this.unidades,
    required this.ventas,
  });

  final int noches;
  final int unidades;
  final int ventas;

  int get promedioVentas => noches == 0 ? 0 : (ventas / noches).round();
}

/// Los cierres vigentes más recientes, de la noche más nueva a la más vieja.
List<Cierre> ultimasNoches(Iterable<Cierre> cierres, {int cantidad = 7}) {
  final vigentes = cierres.where((c) => !c.anulado).toList()
    ..sort((a, b) => b.jornada.compareTo(a.jornada));
  return vigentes.take(cantidad).toList();
}

ResumenNoches resumirNoches(Iterable<Cierre> cierres) {
  var noches = 0;
  var unidades = 0;
  var ventas = 0;
  for (final cierre in cierres) {
    if (cierre.anulado) continue;
    noches++;
    unidades += cierre.unidadesVendidas;
    ventas += cierre.ventasEsperadas;
  }
  return ResumenNoches(noches: noches, unidades: unidades, ventas: ventas);
}
