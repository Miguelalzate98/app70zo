import 'package:app70zo/features/cuenta/servicio_drive.dart';
import 'package:app70zo/features/reportes/quietos.dart';
import 'package:flutter_test/flutter_test.dart';

DatoQuieto _dato(
  String id, {
  int stock = 10,
  int costo = 1000,
  int vendido = 0,
  DateTime? creado,
}) =>
    DatoQuieto(
      productoId: id,
      nombre: id,
      categoria: 'Ron',
      stock: stock,
      costoUnitario: costo,
      vendido: vendido,
      creado: creado ?? DateTime(2026, 1, 1),
    );

void main() {
  final desde = DateTime(2026, 10, 8);

  group('productos que casi no se venden', () {
    test('sin ventas y con stock: aparece, ordenado por dinero quieto', () {
      final r = calcularQuietos(
        dias: 30,
        noches: 12,
        desde: desde,
        datos: [
          _dato('barato', stock: 5, costo: 1000),
          _dato('caro', stock: 2, costo: 50000),
          _dato('vendido', vendido: 40),
        ],
      );
      expect(r.sinVentas.map((p) => p.dato.productoId), ['caro', 'barato']);
      expect(r.valorSinVentas, 105000);
    });

    test('sin stock no cuenta aunque no se venda', () {
      final r = calcularQuietos(
        dias: 30,
        noches: 12,
        desde: desde,
        datos: [_dato('agotado', stock: 0), _dato('negativo', stock: -2)],
      );
      expect(r.todoRota, isTrue);
    });

    test('se vende poco si el stock alcanza para más de 60 días', () {
      final r = calcularQuietos(
        dias: 30,
        noches: 12,
        desde: desde,
        datos: [
          // 3 vendidas en 30 días y 10 en bodega: alcanza para 100 días.
          _dato('lento', vendido: 3),
          // 10 vendidas en 30 días: alcanza para 30 días.
          _dato('normal', vendido: 10),
        ],
      );
      expect(r.lentos.single.dato.productoId, 'lento');
      expect(r.lentos.single.diasQueAlcanza, 100);
      expect(r.sinVentas, isEmpty);
    });

    test('un producto nuevo todavía no se juzga', () {
      final r = calcularQuietos(
        dias: 30,
        noches: 12,
        desde: desde,
        datos: [_dato('nuevo', creado: DateTime(2026, 11, 1))],
      );
      expect(r.sinVentas, isEmpty);
      expect(r.nuevos, 1);
    });

    test('sin noches cerradas no se puede saber nada', () {
      final r = calcularQuietos(
        dias: 30,
        noches: 0,
        desde: desde,
        datos: [_dato('ron')],
      );
      expect(r.sinCierres, isTrue);
      expect(r.sinVentas, isEmpty);
    });

    test('si los cierres empezaron hace poco, se revisan solo esos días', () {
      final hoy = DateTime(2026, 11, 6);
      expect(
        diasRevisables(pedidos: 30, hoy: hoy, primeraNoche: DateTime(2026, 11, 1)),
        6,
      );
      expect(
        diasRevisables(pedidos: 30, hoy: hoy, primeraNoche: DateTime(2026, 1, 1)),
        30,
      );
      expect(diasRevisables(pedidos: 60, hoy: hoy), 60);
    });

    test('texto de cuánto alcanza', () {
      expect(textoDuracion(75), 'unos 75 días');
      expect(textoDuracion(120), 'unos 4 meses');
      expect(textoDuracion(400), 'más de un año');
    });
  });

  group('copias de cada noche en el Drive', () {
    test('el nombre lleva la fecha de la noche y se puede leer', () {
      final noche = DateTime(2026, 11, 6);
      final nombre = nombreCopiaNoche(noche);
      expect(nombre, '70zo-noche-2026-11-06.70zo');
      expect(nocheDeCopia(nombre), noche);
    });

    test('otros archivos no son copias de noche', () {
      expect(nocheDeCopia('70zo-datos.70zo'), isNull);
      expect(nocheDeCopia('70zo-noche-2026-11-06.70zo (1)'), isNull);
    });

    test('se guardan las últimas 30 noches; sobran las más viejas', () {
      final copias = [
        for (var i = 0; i < 33; i++)
          CopiaNoche(id: 'c$i', noche: DateTime(2026, 10, 1 + i)),
      ]..shuffle();
      final sobran = copiasQueSobran(copias);
      expect(sobran.map((c) => c.id).toSet(), {'c0', 'c1', 'c2'});
      expect(copiasQueSobran(copias.take(30).toList()), isEmpty);
    });
  });
}
