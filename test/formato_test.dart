import 'package:app70zo/core/utils/formato.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatoPesos', () {
    test('valores pequeños no llevan separador', () {
      expect(formatoPesos(0), '\$0');
      expect(formatoPesos(999), '\$999');
    });

    test('separa miles con punto', () {
      expect(formatoPesos(1000), '\$1.000');
      expect(formatoPesos(12500), '\$12.500');
      expect(formatoPesos(1234567), '\$1.234.567');
    });

    test('redondea los decimales', () {
      expect(formatoPesos(12500.6), '\$12.501');
      expect(formatoPesos(12500.4), '\$12.500');
    });

    test('muestra el signo en valores negativos', () {
      expect(formatoPesos(-5000), '-\$5.000');
    });
  });
}
