import 'package:app70zo/features/cierre/calculos_cierre.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('noches cerradas dos veces', () {
    test('sin repetidas no avisa nada', () {
      expect(
        nochesRepetidas([DateTime(2026, 11, 5), DateTime(2026, 11, 6)]),
        isEmpty,
      );
    });

    test('encuentra la noche cerrada desde dos dispositivos', () {
      expect(
        nochesRepetidas([
          DateTime(2026, 11, 4),
          DateTime(2026, 11, 6),
          DateTime(2026, 11, 5),
          DateTime(2026, 11, 6),
        ]),
        [DateTime(2026, 11, 6)],
      );
    });

    test('varias repetidas: la más reciente primero, sin duplicar', () {
      expect(
        nochesRepetidas([
          DateTime(2026, 11, 1),
          DateTime(2026, 11, 1),
          DateTime(2026, 11, 1),
          DateTime(2026, 11, 3),
          DateTime(2026, 11, 3),
        ]),
        [DateTime(2026, 11, 3), DateTime(2026, 11, 1)],
      );
    });
  });
}
