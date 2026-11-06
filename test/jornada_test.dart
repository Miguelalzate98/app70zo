import 'package:app70zo/core/utils/jornada.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es');
  });

  group('fechaDeJornada con corte a las 6:00 a. m.', () {
    // 23 de octubre de 2026 es viernes; el 24, sábado.
    test('a las 10:00 p. m. del viernes es la noche del viernes', () {
      expect(
        fechaDeJornada(DateTime(2026, 10, 23, 22), horaCorte: 6),
        DateTime(2026, 10, 23),
      );
    });

    test('a las 2:00 a. m. del sábado sigue siendo la noche del viernes', () {
      expect(
        fechaDeJornada(DateTime(2026, 10, 24, 2), horaCorte: 6),
        DateTime(2026, 10, 23),
      );
    });

    test('un minuto antes del corte sigue la noche anterior', () {
      expect(
        fechaDeJornada(DateTime(2026, 10, 24, 5, 59), horaCorte: 6),
        DateTime(2026, 10, 23),
      );
    });

    test('justo a la hora de corte empieza una jornada nueva', () {
      expect(
        fechaDeJornada(DateTime(2026, 10, 24, 6), horaCorte: 6),
        DateTime(2026, 10, 24),
      );
    });

    test('cruza el cambio de mes', () {
      expect(
        fechaDeJornada(DateTime(2026, 11, 1, 3), horaCorte: 6),
        DateTime(2026, 10, 31),
      );
    });

    test('cruza el cambio de año', () {
      expect(
        fechaDeJornada(DateTime(2027, 1, 1, 4), horaCorte: 6),
        DateTime(2026, 12, 31),
      );
    });
  });

  test('con corte a medianoche usa el día del calendario', () {
    expect(
      fechaDeJornada(DateTime(2026, 10, 24, 2), horaCorte: 0),
      DateTime(2026, 10, 24),
    );
  });

  group('fechaDeJornada con corte a las 4:00 p. m.', () {
    // 27 de octubre de 2026 es martes; el 28, miércoles.
    test('el miércoles a la 1:00 p. m. sigue siendo la noche del martes', () {
      expect(
        fechaDeJornada(DateTime(2026, 10, 28, 13), horaCorte: 16),
        DateTime(2026, 10, 27),
      );
    });

    test('el miércoles a las 4:00 p. m. empieza la noche del miércoles', () {
      expect(
        fechaDeJornada(DateTime(2026, 10, 28, 16), horaCorte: 16),
        DateTime(2026, 10, 28),
      );
    });

    test('el jueves a las 3:00 a. m. es la noche del miércoles', () {
      expect(
        fechaDeJornada(DateTime(2026, 10, 29, 3), horaCorte: 16),
        DateTime(2026, 10, 28),
      );
    });
  });

  test('rechaza horas de corte fuera de rango', () {
    expect(
          () => fechaDeJornada(DateTime(2026, 10, 24), horaCorte: 17),
      throwsRangeError,
    );
    expect(
          () => fechaDeJornada(DateTime(2026, 10, 24), horaCorte: -1),
      throwsRangeError,
    );
  });

  test('nombreJornada describe la noche en español', () {
    expect(
      nombreJornada(DateTime(2026, 10, 23)),
      'Noche del viernes 23 de octubre',
    );
  });

  test('etiquetaHora', () {
    expect(etiquetaHora(6), '6:00 a. m.');
    expect(etiquetaHora(0), '12:00 a. m. (medianoche)');
    expect(etiquetaHora(12), '12:00 p. m. (mediodía)');
    expect(etiquetaHora(16), '4:00 p. m.');
  });
}