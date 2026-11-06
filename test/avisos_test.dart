import 'package:app70zo/features/avisos/servicio_avisos.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const todos = {1, 2, 3, 4, 5, 6, 7};

  test('avisa a las 4 a. m. y a las 10 a. m. si la noche no se cerró', () {
    // Martes 27 de octubre de 2026, 11:00 p. m.: la noche del martes sigue.
    final avisos = avisosPendientes(
      ahora: DateTime(2026, 10, 27, 23),
      nocheActual: DateTime(2026, 10, 27),
      cerradas: {},
      dias: todos,
      noches: 1,
    );
    expect(avisos.map((a) => a.hora), [
      DateTime(2026, 10, 28, 4),
      DateTime(2026, 10, 28, 10),
    ]);
    expect(avisos.first.noche, DateTime(2026, 10, 27));
  });

  test('no avisa de una noche ya cerrada', () {
    final avisos = avisosPendientes(
      ahora: DateTime(2026, 10, 27, 23),
      nocheActual: DateTime(2026, 10, 27),
      cerradas: {DateTime(2026, 10, 27)},
      dias: todos,
      noches: 1,
    );
    expect(avisos, isEmpty);
  });

  test('a las 6 a. m. sin cerrar queda solo el aviso de las 10', () {
    final avisos = avisosPendientes(
      ahora: DateTime(2026, 10, 28, 6),
      nocheActual: DateTime(2026, 10, 27),
      cerradas: {},
      dias: todos,
      noches: 1,
    );
    expect(avisos.map((a) => a.hora), [DateTime(2026, 10, 28, 10)]);
  });

  test('no avisa de los días que no abre la discoteca', () {
    // El martes (2) no está marcado.
    final avisos = avisosPendientes(
      ahora: DateTime(2026, 10, 27, 23),
      nocheActual: DateTime(2026, 10, 27),
      cerradas: {},
      dias: {5, 6},
      noches: 1,
    );
    expect(avisos, isEmpty);
  });

  test('preferencias se guardan y se leen', () {
    const preferencias = PreferenciasAvisos(activos: false, dias: {5, 6});
    final leidas = PreferenciasAvisos.desdeJson(
      Map<String, dynamic>.from(preferencias.aJson()),
    );
    expect(leidas.activos, isFalse);
    expect(leidas.dias, {5, 6});
  });
}