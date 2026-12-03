import 'package:app70zo/features/inventario/pantalla_historial_producto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('saldos: el más nuevo deja el stock actual', () {
    // Hoy hay 10. Lo más nuevo: vendieron 6; antes compraron 12; antes
    // había 4 del conteo inicial.
    expect(saldosDelHistorial(10, [-6, 12, 4]), [10, 16, 4]);
  });

  test('sin movimientos no hay saldos', () {
    expect(saldosDelHistorial(0, const []), isEmpty);
  });

  test('resumen separa entradas, ventas, pérdidas y conteos', () {
    final r = resumirHistorial(const [
      (tipo: 'compra', cantidad: 24),
      (tipo: 'inicial', cantidad: 6),
      (tipo: 'venta', cantidad: -10),
      (tipo: 'rotura', cantidad: -1),
      (tipo: 'cortesia', cantidad: -2),
      (tipo: 'ajuste', cantidad: -3),
      (tipo: 'ajuste', cantidad: 1),
    ]);
    expect(r.entraron, 30);
    expect(r.vendidas, 10);
    expect(r.perdidas, 3);
    expect(r.ajustes, -2);
  });
}
