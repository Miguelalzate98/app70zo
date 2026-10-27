/// Cálculos del inventario, sin base de datos (fáciles de probar).
library;

enum EstadoStock {
  /// Hay suficiente.
  normal,

  /// Igual o por debajo del mínimo: hay que comprar.
  bajo,

  /// No queda nada.
  agotado,
}

EstadoStock estadoStock(int stock, int minimo) {
  if (stock <= 0) return EstadoStock.agotado;
  if (stock <= minimo) return EstadoStock.bajo;
  return EstadoStock.normal;
}

/// Total de unidades contadas: cajas completas más unidades sueltas.
int totalContado({
  required int cajas,
  required int sueltas,
  required int unidadesPorCaja,
}) {
  return cajas * unidadesPorCaja + sueltas;
}

/// "3 cajas + 5 und" cuando el producto viene en cajas; si no, "41 und".
String describirUnidades(int unidades, int unidadesPorCaja) {
  if (unidadesPorCaja <= 1 || unidades < unidadesPorCaja) {
    return '$unidades und';
  }
  final cajas = unidades ~/ unidadesPorCaja;
  final sueltas = unidades % unidadesPorCaja;
  final textoCajas = cajas == 1 ? '1 caja' : '$cajas cajas';
  return sueltas == 0 ? textoCajas : '$textoCajas + $sueltas und';
}

/// Margen sobre el precio de venta (0.4 = 40 %). null si no hay precio.
double? margen({required int costo, required int precio}) {
  if (precio <= 0) return null;
  return (precio - costo) / precio;
}

/// "40 %"
String formatoPorcentaje(double valor) => '${(valor * 100).round()} %';
