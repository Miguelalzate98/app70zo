import 'package:app70zo/core/database/database.dart';
import 'package:app70zo/features/inicio/resumen_noches.dart';
import 'package:flutter_test/flutter_test.dart';

Cierre _cierre(
  int dia, {
  int ventas = 1000000,
  int costo = 500000,
  int recaudado = 1000000,
  bool anulado = false,
}) {
  final fecha = DateTime(2026, 10, dia + 1, 4);
  return Cierre(
    id: 'c$dia${anulado ? 'a' : ''}',
    creadoEn: fecha,
    actualizadoEn: fecha,
    pendienteSync: true,
    jornada: DateTime(2026, 10, dia),
    fecha: fecha,
    unidadesVendidas: 100,
    ventasEsperadas: ventas,
    costoVendido: costo,
    recaudado: recaudado,
    diferencia: recaudado - ventas,
    anulado: anulado,
  );
}

void main() {
  group('ultimasNoches', () {
    test('ordena de la más reciente a la más vieja y limita', () {
      final noches = ultimasNoches(
        [for (var d = 1; d <= 10; d++) _cierre(d)],
        cantidad: 7,
      );
      expect(noches.length, 7);
      expect(noches.first.jornada, DateTime(2026, 10, 10));
      expect(noches.last.jornada, DateTime(2026, 10, 4));
    });

    test('ignora los cierres anulados', () {
      final noches = ultimasNoches([
        _cierre(5),
        _cierre(6, anulado: true),
      ]);
      expect(noches.length, 1);
      expect(noches.first.jornada, DateTime(2026, 10, 5));
    });
  });

  test('resumirNoches suma ventas, ganancia y solo los faltantes', () {
    final resumen = resumirNoches([
      _cierre(1, ventas: 2000000, costo: 900000, recaudado: 1950000),
      _cierre(2, ventas: 1000000, costo: 400000, recaudado: 1030000),
      _cierre(3, ventas: 1500000, costo: 700000, recaudado: 1500000),
      _cierre(4, ventas: 9000000, anulado: true),
    ]);
    expect(resumen.noches, 3);
    expect(resumen.ventas, 4500000);
    expect(resumen.recaudado, 4480000);
    expect(resumen.ganancia, 2500000);
    expect(resumen.nochesConFaltante, 1);
    expect(resumen.faltanteTotal, 50000);
    expect(resumen.promedioVentas, 1500000);
    expect(resumen.unidades, 300);
  });

  test('sin noches el promedio es cero', () {
    expect(resumirNoches(const []).promedioVentas, 0);
  });
}
