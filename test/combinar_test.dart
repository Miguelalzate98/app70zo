import 'package:app70zo/features/respaldo/formato_respaldo.dart';
import 'package:app70zo/features/respaldo/servicio_respaldo.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('juntar datos de dos dispositivos', () {
    test('una fila que no existe aquí siempre se agrega', () {
      expect(
        filaMasNueva('2026-11-05T19:00:00.000', null, existe: false),
        isTrue,
      );
      expect(filaMasNueva(null, null, existe: false), isTrue);
    });

    test('gana el cambio más reciente', () {
      expect(
        filaMasNueva('2026-11-05T20:00:00.000', '2026-11-05T19:00:00.000'),
        isTrue,
      );
      expect(
        filaMasNueva('2026-11-05T18:00:00.000', '2026-11-05T19:00:00.000'),
        isFalse,
      );
    });

    test('el mismo cambio no se vuelve a escribir', () {
      expect(
        filaMasNueva('2026-11-05T19:00:00.000', '2026-11-05T19:00:00.000'),
        isFalse,
      );
    });

    test('compara como fecha y no como texto', () {
      // 00:30 UTC del 6 es 7:30 p. m. del 5 en Bogotá: más nuevo que 7:00.
      expect(
        filaMasNueva(
          '2026-11-06T00:30:00.000Z',
          '2026-11-05T19:00:00.000-05:00',
        ),
        isTrue,
      );
    });

    test('una fila sin fecha que llega no reemplaza la de aquí', () {
      expect(filaMasNueva(null, '2026-11-05T19:00:00.000'), isFalse);
    });

    test('si la de aquí no tiene fecha, gana la que llega', () {
      expect(filaMasNueva('2026-11-05T19:00:00.000', null), isTrue);
    });
  });

  group('lo que le falta al Drive', () {
    test('una fila que solo está aquí se debe subir', () {
      expect(
        filasQueFaltanEnDrive(
          {'a': '2026-11-05T19:00:00.000', 'b': '2026-11-05T19:00:00.000'},
          {'a': '2026-11-05T19:00:00.000'},
        ),
        1,
      );
    });

    test('una fila más nueva aquí se debe subir', () {
      expect(
        filasQueFaltanEnDrive(
          {'a': '2026-11-05T21:00:00.000'},
          {'a': '2026-11-05T19:00:00.000'},
        ),
        1,
      );
    });

    test('si el Drive ya tiene todo, no se sube otra vez', () {
      expect(
        filasQueFaltanEnDrive(
          {'a': '2026-11-05T19:00:00.000'},
          {'a': '2026-11-05T19:00:00.000', 'b': '2026-11-05T20:00:00.000'},
        ),
        0,
      );
    });
  });

  group('marca de generación', () {
    test('viaja dentro del archivo', () {
      final bytes = codificarRespaldo(
        Respaldo(
          creado: DateTime(2026, 11, 5, 20),
          esquema: 10,
          discoteca: '70zo',
          tablas: const {},
          generacion: 'abc-123',
        ),
      );
      final leido = decodificarRespaldo(bytes, esquemaApp: 10);
      expect(leido.generacion, 'abc-123');
    });

    test('los archivos de antes (sin marca) se siguen leyendo', () {
      final bytes = codificarRespaldo(
        Respaldo(
          creado: DateTime(2026, 11, 5, 20),
          esquema: 10,
          discoteca: '70zo',
          tablas: const {},
        ),
      );
      final leido = decodificarRespaldo(bytes, esquemaApp: 10);
      expect(leido.generacion, isNull);
    });
  });
}
