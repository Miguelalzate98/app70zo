import 'package:app70zo/core/utils/formato.dart';
import 'package:app70zo/features/cierre/calculos_cierre.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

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

  group('noches atrasadas', () {
    // Viernes 6 de noviembre de 2026. Última noche cerrada: lunes 2.
    final actual = DateTime(2026, 11, 6);
    final lunes = DateTime(2026, 11, 2);
    const todos = {1, 2, 3, 4, 5, 6, 7};

    test('trae todas las noches sin cerrar, no solo la de ayer', () {
      expect(
        nochesAtrasadas(actual: actual, cerradas: {lunes}, dias: todos),
        [
          DateTime(2026, 11, 3),
          DateTime(2026, 11, 4),
          DateTime(2026, 11, 5),
        ],
      );
    });

    test('no cuenta los días que no abre la discoteca', () {
      // Abre jueves (4), viernes (5) y sábado (6): de esas noches solo
      // falta la del jueves 5.
      expect(
        nochesAtrasadas(actual: actual, cerradas: {lunes}, dias: {4, 5, 6}),
        [DateTime(2026, 11, 5)],
      );
    });

    test('no pide noches de antes del primer cierre', () {
      expect(
        nochesAtrasadas(
          actual: actual,
          cerradas: {DateTime(2026, 11, 5)},
          dias: todos,
        ),
        isEmpty,
      );
      expect(nochesAtrasadas(actual: actual, cerradas: {}), isEmpty);
    });

    test('las noches cerradas no aparecen', () {
      expect(
        nochesAtrasadas(
          actual: actual,
          cerradas: {lunes, DateTime(2026, 11, 4)},
          dias: todos,
        ),
        [DateTime(2026, 11, 3), DateTime(2026, 11, 5)],
      );
    });

    test('lista corta de noches para mostrar', () async {
      await initializeDateFormatting('es');
      expect(listaDeNoches([]), '');
      final martes3 = DateTime(2026, 11, 3);
      final miercoles4 = DateTime(2026, 11, 4);
      expect(listaDeNoches([martes3]), formatoFechaCorta(martes3));
      expect(
        listaDeNoches([martes3, miercoles4]),
        '${formatoFechaCorta(martes3)} y ${formatoFechaCorta(miercoles4)}',
      );
      expect(
        listaDeNoches([for (var d = 1; d <= 6; d++) DateTime(2026, 11, d)]),
        endsWith('y 2 más'),
      );
    });
  });
}
