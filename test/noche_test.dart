import 'package:app70zo/features/cierre/calculos_cierre.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Miércoles 28 de octubre de 2026. Antes de las 4 p. m. la noche
  // actual es la del martes 27.
  final martes = DateTime(2026, 10, 27);
  final miercoles = DateTime(2026, 10, 28);

  test('de día se cierra la noche actual', () {
    expect(
      nocheParaCerrar(
        ahora: DateTime(2026, 10, 28, 10),
        actual: martes,
        cerradas: {},
      ),
      martes,
    );
  });

  test('a las 5 p. m. se cierra la anterior si quedó pendiente', () {
    expect(
      nocheParaCerrar(
        ahora: DateTime(2026, 10, 28, 17),
        actual: miercoles,
        cerradas: {},
      ),
      martes,
    );
  });

  test('a las 5 p. m. no propone una noche en que no abre', () {
    // El martes (2) no está entre los días que abre.
    expect(
      nocheParaCerrar(
        ahora: DateTime(2026, 10, 28, 17),
        actual: miercoles,
        cerradas: {},
        dias: {3, 4, 5, 6},
      ),
      miercoles,
    );
  });

  test('null si la noche ya está cerrada', () {
    expect(
      nocheParaCerrar(
        ahora: DateTime(2026, 10, 28, 10),
        actual: martes,
        cerradas: {martes},
      ),
      isNull,
    );
  });
}