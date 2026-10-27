/// Cálculos del cierre de la noche, sin base de datos (fáciles de probar).
library;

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
