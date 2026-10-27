import 'package:app70zo/core/utils/formato.dart';
import 'package:app70zo/core/widgets/campos.dart';
import 'package:app70zo/features/inventario/calculos.dart';
import 'package:app70zo/features/inventario/tipo_movimiento.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('estadoStock', () {
    test('sin unidades está agotado', () {
      expect(estadoStock(0, 5), EstadoStock.agotado);
      expect(estadoStock(-2, 5), EstadoStock.agotado);
    });

    test('igual o por debajo del mínimo está bajo', () {
      expect(estadoStock(5, 5), EstadoStock.bajo);
      expect(estadoStock(3, 5), EstadoStock.bajo);
    });

    test('por encima del mínimo es normal', () {
      expect(estadoStock(6, 5), EstadoStock.normal);
      expect(estadoStock(1, 0), EstadoStock.normal);
    });
  });

  test('totalContado suma cajas y unidades sueltas', () {
    expect(totalContado(cajas: 3, sueltas: 5, unidadesPorCaja: 24), 77);
    expect(totalContado(cajas: 0, sueltas: 12, unidadesPorCaja: 1), 12);
    expect(totalContado(cajas: 2, sueltas: 0, unidadesPorCaja: 6), 12);
  });

  group('describirUnidades', () {
    test('productos por unidad', () {
      expect(describirUnidades(41, 1), '41 und');
    });

    test('productos en caja', () {
      expect(describirUnidades(77, 24), '3 cajas + 5 und');
      expect(describirUnidades(48, 24), '2 cajas');
      expect(describirUnidades(24, 24), '1 caja');
      expect(describirUnidades(10, 24), '10 und');
    });
  });

  group('margen', () {
    test('calcula sobre el precio de venta', () {
      expect(margen(costo: 60000, precio: 100000), closeTo(0.4, 0.0001));
      expect(formatoPorcentaje(0.4), '40 %');
    });

    test('sin precio no hay margen', () {
      expect(margen(costo: 1000, precio: 0), isNull);
    });

    test('vender por debajo del costo da margen negativo', () {
      expect(margen(costo: 12000, precio: 10000)! < 0, isTrue);
    });
  });

  group('números', () {
    test('separarMiles', () {
      expect(separarMiles(0), '0');
      expect(separarMiles(1500), '1.500');
      expect(separarMiles(1234567), '1.234.567');
      expect(separarMiles(-2500), '-2.500');
    });

    test('conSigno', () {
      expect(conSigno(5), '+5');
      expect(conSigno(-3), '-3');
      expect(conSigno(0), '0');
    });

    test('leerEntero ignora los puntos de miles', () {
      expect(leerEntero('12.500'), 12500);
      expect(leerEntero(''), isNull);
    });

    test('FormateadorMiles pone los puntos mientras se escribe', () {
      final resultado = FormateadorMiles().formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(text: '125000'),
      );
      expect(resultado.text, '125.000');
    });
  });

  test('cada tipo de movimiento tiene su código', () {
    expect(TipoMovimiento.desdeCodigo('inicial'), TipoMovimiento.inicial);
    expect(TipoMovimiento.etiquetaDe('ajuste'), 'Ajuste por conteo');
    expect(TipoMovimiento.etiquetaDe('desconocido'), 'desconocido');
    final codigos = TipoMovimiento.values.map((t) => t.codigo).toSet();
    expect(codigos.length, TipoMovimiento.values.length);
  });
}
