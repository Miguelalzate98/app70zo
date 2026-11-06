/// Productos que casi no se venden: cálculos sin base de datos (fáciles de
/// probar).
library;

/// Si con lo que se vende el stock alcanza para más de estos días, el
/// producto "se vende poco".
const diasParaLento = 60;

/// Lo que se sabe de un producto para decidir si está quieto.
class DatoQuieto {
  const DatoQuieto({
    required this.productoId,
    required this.nombre,
    required this.categoria,
    required this.stock,
    required this.costoUnitario,
    required this.vendido,
    required this.creado,
    this.ultimaVenta,
  });

  final String productoId;
  final String nombre;
  final String categoria;
  final int stock;
  final int costoUnitario;

  /// Unidades vendidas en los días revisados.
  final int vendido;

  /// Cuándo se creó el producto en la app.
  final DateTime creado;

  /// Noche de la última venta (de toda la historia), o null si nunca.
  final DateTime? ultimaVenta;
}

class ProductoQuieto {
  const ProductoQuieto({
    required this.dato,
    required this.valorCosto,
    this.diasQueAlcanza,
  });

  final DatoQuieto dato;

  /// Lo que vale el stock a precio de costo (dinero quieto).
  final int valorCosto;

  /// Con lo que se vende, para cuántos días alcanza el stock. null si no
  /// se vendió nada.
  final int? diasQueAlcanza;
}

class ReporteQuietos {
  const ReporteQuietos({
    required this.dias,
    required this.noches,
    required this.sinVentas,
    required this.lentos,
    required this.nuevos,
  });

  /// Días revisados (puede ser menos de lo elegido si los cierres
  /// empezaron hace poco).
  final int dias;

  /// Noches cerradas en esos días.
  final int noches;

  /// Con stock y sin ninguna venta, del que más dinero tiene quieto al
  /// que menos.
  final List<ProductoQuieto> sinVentas;

  /// Se venden, pero el stock alcanza para más de [diasParaLento] días.
  final List<ProductoQuieto> lentos;

  /// Productos creados dentro de esos días: todavía no se pueden juzgar.
  final int nuevos;

  int get valorSinVentas => sinVentas.fold(0, (s, p) => s + p.valorCosto);
  int get valorLentos => lentos.fold(0, (s, p) => s + p.valorCosto);
  int get valorQuieto => valorSinVentas + valorLentos;

  bool get sinCierres => noches == 0;
  bool get todoRota => sinVentas.isEmpty && lentos.isEmpty;
}

/// Días que se pueden revisar: los pedidos, o menos si la primera noche
/// cerrada es más reciente. [hoy] y [primeraNoche] son fechas de noche.
int diasRevisables({
  required int pedidos,
  required DateTime hoy,
  DateTime? primeraNoche,
}) {
  if (primeraNoche == null) return pedidos;
  final desdePrimera = DateTime(hoy.year, hoy.month, hoy.day)
          .difference(
            DateTime(primeraNoche.year, primeraNoche.month, primeraNoche.day),
          )
          .inDays +
      1;
  if (desdePrimera < 1) return 1;
  return desdePrimera < pedidos ? desdePrimera : pedidos;
}

/// Separa los productos que no se venden y los que se venden poco.
/// [desde] es la primera noche revisada.
ReporteQuietos calcularQuietos({
  required List<DatoQuieto> datos,
  required int dias,
  required int noches,
  required DateTime desde,
}) {
  final sinVentas = <ProductoQuieto>[];
  final lentos = <ProductoQuieto>[];
  var nuevos = 0;

  if (noches > 0 && dias > 0) {
    for (final d in datos) {
      if (d.stock <= 0) continue;
      final valor = d.stock * (d.costoUnitario < 0 ? 0 : d.costoUnitario);
      if (d.vendido <= 0) {
        if (d.creado.isAfter(desde)) {
          nuevos++;
          continue;
        }
        sinVentas.add(ProductoQuieto(dato: d, valorCosto: valor));
        continue;
      }
      final alcanza = (d.stock * dias / d.vendido).round();
      if (alcanza > diasParaLento) {
        lentos.add(
          ProductoQuieto(dato: d, valorCosto: valor, diasQueAlcanza: alcanza),
        );
      }
    }
  }

  int porValor(ProductoQuieto a, ProductoQuieto b) {
    final v = b.valorCosto.compareTo(a.valorCosto);
    return v != 0 ? v : b.dato.stock.compareTo(a.dato.stock);
  }

  sinVentas.sort(porValor);
  lentos.sort(porValor);
  return ReporteQuietos(
    dias: dias,
    noches: noches,
    sinVentas: sinVentas,
    lentos: lentos,
    nuevos: nuevos,
  );
}

/// "unos 75 días", "unos 4 meses", "más de un año".
String textoDuracion(int dias) {
  if (dias >= 365) return 'más de un año';
  if (dias >= 90) return 'unos ${(dias / 30).round()} meses';
  return 'unos $dias días';
}
