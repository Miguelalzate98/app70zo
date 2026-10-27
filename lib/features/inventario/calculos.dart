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

/// Costo promedio ponderado después de una compra.
///
/// Mezcla el costo de lo que ya hay con el de lo que llega. Si no hay
/// stock (o es negativo), el costo nuevo es el de la compra.
int costoPromedio({
  required int stockActual,
  required int costoActual,
  required int unidadesCompradas,
  required int costoCompra,
}) {
  if (unidadesCompradas <= 0) return costoActual;
  if (stockActual <= 0) return costoCompra;
  final total = stockActual * costoActual + unidadesCompradas * costoCompra;
  return (total / (stockActual + unidadesCompradas)).round();
}

/// Costo de una unidad a partir del costo de la caja.
int costoUnidadDesdeCaja(int costoCaja, int unidadesPorCaja) {
  if (unidadesPorCaja <= 1) return costoCaja;
  return (costoCaja / unidadesPorCaja).round();
}

/// Valor de una línea de compra.
///
/// Si el costo se escribió por caja, las cajas se cobran a ese valor y las
/// unidades sueltas a la parte proporcional.
int subtotalLinea({
  required int cajas,
  required int sueltas,
  required int unidadesPorCaja,
  required int costo,
  required bool costoEsPorCaja,
}) {
  if (costoEsPorCaja && unidadesPorCaja > 1) {
    return cajas * costo +
        sueltas * costoUnidadDesdeCaja(costo, unidadesPorCaja);
  }
  return (cajas * unidadesPorCaja + sueltas) * costo;
}
