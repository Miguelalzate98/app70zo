import 'package:app70zo/features/compras/compras_repository.dart';
import 'package:app70zo/features/inventario/calculos.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('costoPromedio', () {
    test('mezcla el costo de lo que hay con el de lo que llega', () {
      // 10 botellas a $50.000 + 10 a $60.000 = $55.000 cada una.
      expect(
        costoPromedio(
          stockActual: 10,
          costoActual: 50000,
          unidadesCompradas: 10,
          costoCompra: 60000,
        ),
        55000,
      );
    });

    test('pesa más lo que más unidades tiene', () {
      // 30 a $2.000 + 10 a $3.000 = $90.000 / 40 = $2.250.
      expect(
        costoPromedio(
          stockActual: 30,
          costoActual: 2000,
          unidadesCompradas: 10,
          costoCompra: 3000,
        ),
        2250,
      );
    });

    test('sin stock, el costo es el de la compra', () {
      expect(
        costoPromedio(
          stockActual: 0,
          costoActual: 50000,
          unidadesCompradas: 6,
          costoCompra: 62000,
        ),
        62000,
      );
      expect(
        costoPromedio(
          stockActual: -3,
          costoActual: 50000,
          unidadesCompradas: 6,
          costoCompra: 62000,
        ),
        62000,
      );
    });

    test('redondea al peso', () {
      // (1 x 1000 + 2 x 2000) / 3 = 1666,67 -> 1667
      expect(
        costoPromedio(
          stockActual: 1,
          costoActual: 1000,
          unidadesCompradas: 2,
          costoCompra: 2000,
        ),
        1667,
      );
    });
  });

  group('costo por caja', () {
    test('costo de la unidad a partir de la caja', () {
      expect(costoUnidadDesdeCaja(72000, 24), 3000);
      expect(costoUnidadDesdeCaja(50000, 1), 50000);
      expect(costoUnidadDesdeCaja(10000, 3), 3333);
    });

    test('subtotal con costo por caja', () {
      // 3 cajas a $72.000 + 5 sueltas a $3.000.
      expect(
        subtotalLinea(
          cajas: 3,
          sueltas: 5,
          unidadesPorCaja: 24,
          costo: 72000,
          costoEsPorCaja: true,
        ),
        231000,
      );
    });

    test('subtotal con costo por unidad', () {
      expect(
        subtotalLinea(
          cajas: 2,
          sueltas: 4,
          unidadesPorCaja: 6,
          costo: 50000,
          costoEsPorCaja: false,
        ),
        800000,
      );
    });

    test('producto que se compra por unidad', () {
      expect(
        subtotalLinea(
          cajas: 0,
          sueltas: 12,
          unidadesPorCaja: 1,
          costo: 45000,
          costoEsPorCaja: true,
        ),
        540000,
      );
    });
  });

  test('TipoCompra se lee desde la base de datos', () {
    expect(TipoCompra.desdeCodigo('compra'), TipoCompra.compra);
    expect(TipoCompra.desdeCodigo('devolucion'), TipoCompra.devolucion);
    expect(TipoCompra.desdeCodigo('otro'), TipoCompra.compra);
  });
}
