/// Cálculos del pedido sugerido, sin base de datos (fáciles de probar).
library;

/// Semanas que de verdad tienen datos dentro de la ventana de historial.
///
/// Si la app lleva poco tiempo en uso, el promedio se calcula sobre los
/// días que hay (mínimo una semana), no sobre toda la ventana.
double semanasConDatos({
  required DateTime desde,
  required DateTime hasta,
  DateTime? primerDato,
}) {
  final inicio =
      primerDato == null || primerDato.isBefore(desde) ? desde : primerDato;
  final dias = hasta.difference(inicio).inDays + 1;
  final semanas = dias / 7;
  return semanas < 1 ? 1 : semanas;
}

class Sugerencia {
  const Sugerencia({
    required this.promedioSemanal,
    required this.objetivo,
    required this.unidades,
  });

  /// Unidades que se consumen en una semana (ventas + salidas).
  final double promedioSemanal;

  /// Stock con el que se quiere quedar después de comprar.
  final int objetivo;

  /// Unidades a comprar (ya redondeadas a cajas completas si aplica).
  final int unidades;
}

/// Cuánto comprar de un producto.
///
/// objetivo = consumo esperado en las semanas de cobertura + stock mínimo.
/// A comprar = objetivo - stock actual, redondeado hacia arriba a cajas
/// completas cuando el producto viene en cajas.
Sugerencia sugerir({
  required int stock,
  required int minimo,
  required int consumo,
  required double semanasHistorial,
  required int semanasCobertura,
  required int unidadesPorCaja,
}) {
  final promedio = semanasHistorial <= 0 ? 0.0 : consumo / semanasHistorial;
  final objetivo = (promedio * semanasCobertura).ceil() + minimo;
  final faltan = objetivo - (stock > 0 ? stock : 0);
  var unidades = faltan > 0 ? faltan : 0;
  if (unidades > 0 && unidadesPorCaja > 1) {
    final cajas = (unidades / unidadesPorCaja).ceil();
    unidades = cajas * unidadesPorCaja;
  }
  return Sugerencia(
    promedioSemanal: promedio,
    objetivo: objetivo,
    unidades: unidades,
  );
}

/// "12,5" con una cifra decimal (o sin decimales si es entero).
String formatoPromedio(double valor) {
  final redondeado = (valor * 10).round() / 10;
  if (redondeado == redondeado.roundToDouble()) {
    return redondeado.toInt().toString();
  }
  return redondeado.toString().replaceAll('.', ',');
}

/// Para cuántos días alcanza lo que hay, según lo que se vende por semana.
/// Devuelve null si el producto no tiene ventas (no hay cómo calcularlo).
String? textoAlcance({required int stock, required double promedioSemanal}) {
  if (promedioSemanal <= 0) return null;
  if (stock <= 0) return 'ya no queda';
  final dias = (stock / promedioSemanal * 7).floor();
  if (dias < 1) return 'no alcanza ni para 1 día';
  if (dias == 1) return 'alcanza para ~1 día';
  if (dias > 60) return 'alcanza para más de 2 meses';
  return 'alcanza para ~$dias días';
}
