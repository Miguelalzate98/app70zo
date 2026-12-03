import 'package:app70zo/features/pedido/calculos_pedido.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('semanasConDatos', () {
    final desde = DateTime(2026, 9, 28);
    final hasta = DateTime(2026, 10, 25);

    test('con datos en toda la ventana son 4 semanas', () {
      expect(
        semanasConDatos(desde: desde, hasta: hasta, primerDato: desde),
        4,
      );
    });

    test('si la app lleva poco en uso, cuenta solo desde el primer dato', () {
      // Del 12 al 25 de octubre son 14 días = 2 semanas.
      expect(
        semanasConDatos(
          desde: desde,
          hasta: hasta,
          primerDato: DateTime(2026, 10, 12),
        ),
        2,
      );
    });

    test('nunca menos de una semana', () {
      expect(
        semanasConDatos(
          desde: desde,
          hasta: hasta,
          primerDato: DateTime(2026, 10, 24),
        ),
        1,
      );
    });
  });

  group('sugerir', () {
    test('cubre el consumo de la semana más el mínimo', () {
      // 40 por semana + mínimo 10 = 50; hay 15 -> faltan 35.
      final s = sugerir(
        stock: 15,
        minimo: 10,
        consumo: 160,
        semanasHistorial: 4,
        semanasCobertura: 1,
        unidadesPorCaja: 1,
      );
      expect(s.promedioSemanal, 40);
      expect(s.objetivo, 50);
      expect(s.unidades, 35);
    });

    test('redondea hacia arriba a cajas completas', () {
      // Faltan 35 latas, cajas de 24 -> 2 cajas = 48.
      final s = sugerir(
        stock: 15,
        minimo: 10,
        consumo: 160,
        semanasHistorial: 4,
        semanasCobertura: 1,
        unidadesPorCaja: 24,
      );
      expect(s.unidades, 48);
    });

    test('dos semanas de cobertura piden el doble de consumo', () {
      final s = sugerir(
        stock: 0,
        minimo: 0,
        consumo: 40,
        semanasHistorial: 4,
        semanasCobertura: 2,
        unidadesPorCaja: 1,
      );
      expect(s.unidades, 20);
    });

    test('si el stock alcanza no sugiere comprar', () {
      final s = sugerir(
        stock: 100,
        minimo: 10,
        consumo: 80,
        semanasHistorial: 4,
        semanasCobertura: 1,
        unidadesPorCaja: 6,
      );
      expect(s.unidades, 0);
    });

    test('un stock negativo se trata como cero', () {
      final s = sugerir(
        stock: -3,
        minimo: 5,
        consumo: 0,
        semanasHistorial: 4,
        semanasCobertura: 1,
        unidadesPorCaja: 1,
      );
      expect(s.unidades, 5);
    });

    test('redondea el consumo esperado hacia arriba', () {
      // 10 en 4 semanas = 2,5 por semana -> se esperan 3.
      final s = sugerir(
        stock: 0,
        minimo: 0,
        consumo: 10,
        semanasHistorial: 4,
        semanasCobertura: 1,
        unidadesPorCaja: 1,
      );
      expect(s.unidades, 3);
    });
  });

  test('formatoPromedio', () {
    expect(formatoPromedio(40), '40');
    expect(formatoPromedio(2.5), '2,5');
    expect(formatoPromedio(2.46), '2,5');
  });

  group('textoAlcance', () {
    test('sin ventas no se calcula', () {
      expect(textoAlcance(stock: 10, promedioSemanal: 0), isNull);
    });
    test('14 unidades vendiendo 7 por semana alcanzan ~14 días', () {
      expect(
        textoAlcance(stock: 14, promedioSemanal: 7),
        'alcanza para ~14 días',
      );
    });
    test('agotado', () {
      expect(textoAlcance(stock: 0, promedioSemanal: 7), 'ya no queda');
    });
    test('menos de un día', () {
      expect(
        textoAlcance(stock: 1, promedioSemanal: 70),
        'no alcanza ni para 1 día',
      );
    });
  });
}
