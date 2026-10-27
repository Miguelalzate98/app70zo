import 'package:app70zo/core/database/database.dart';
import 'package:app70zo/features/inventario/tipo_movimiento.dart';
import 'package:app70zo/features/salidas/salidas_repository.dart';
import 'package:flutter_test/flutter_test.dart';

Salida _salida({
  required int unidades,
  required int costo,
  required int venta,
  bool anulada = false,
}) {
  final ahora = DateTime(2026, 10, 24, 1);
  return Salida(
    id: 'id-$unidades-$costo',
    creadoEn: ahora,
    actualizadoEn: ahora,
    pendienteSync: true,
    tipo: TipoMovimiento.cortesia.codigo,
    motivo: 'Prueba',
    fecha: ahora,
    jornada: DateTime(2026, 10, 23),
    unidades: unidades,
    valorCosto: costo,
    valorVenta: venta,
    anulada: anulada,
  );
}

void main() {
  test('los tipos de salida son los cuatro del módulo 5', () {
    expect(TipoMovimiento.salidas, [
      TipoMovimiento.cortesia,
      TipoMovimiento.rotura,
      TipoMovimiento.consumoPersonal,
      TipoMovimiento.vencido,
    ]);
    expect(TipoMovimiento.rotura.esSalida, isTrue);
    expect(TipoMovimiento.compra.esSalida, isFalse);
    expect(TipoMovimiento.venta.esSalida, isFalse);
  });

  group('TotalesSalidas', () {
    test('suma unidades y valores', () {
      final totales = TotalesSalidas.de([
        _salida(unidades: 2, costo: 100000, venta: 240000),
        _salida(unidades: 1, costo: 3000, venta: 8000),
      ]);
      expect(totales.cantidad, 2);
      expect(totales.unidades, 3);
      expect(totales.valorCosto, 103000);
      expect(totales.valorVenta, 248000);
    });

    test('no cuenta las anuladas', () {
      final totales = TotalesSalidas.de([
        _salida(unidades: 2, costo: 100000, venta: 240000),
        _salida(unidades: 5, costo: 15000, venta: 40000, anulada: true),
      ]);
      expect(totales.cantidad, 1);
      expect(totales.unidades, 2);
      expect(totales.valorCosto, 100000);
    });

    test('sin salidas todo queda en cero', () {
      final totales = TotalesSalidas.de(const []);
      expect(totales.cantidad, 0);
      expect(totales.unidades, 0);
      expect(totales.valorCosto, 0);
    });
  });
}
