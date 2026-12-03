import 'package:app70zo/core/database/database.dart';
import 'package:app70zo/features/cierre/calculos_cierre.dart';
import 'package:app70zo/features/cierre/cierres_repository.dart';
import 'package:app70zo/features/cierre/compartir_cierre.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es');
  });

  group('calcularVendido', () {
    test('lo que falta en el conteo es lo vendido', () {
      final r = calcularVendido(stockSistema: 48, contado: 30);
      expect(r.vendido, 18);
      expect(r.sobrante, 0);
    });

    test('si cuadra exacto no se vendió nada', () {
      final r = calcularVendido(stockSistema: 12, contado: 12);
      expect(r.vendido, 0);
      expect(r.sobrante, 0);
    });

    test('si hay más de lo esperado es un sobrante, no una venta negativa', () {
      final r = calcularVendido(stockSistema: 10, contado: 13);
      expect(r.vendido, 0);
      expect(r.sobrante, 3);
    });
  });

  test('stock inicial + entradas - salidas + ajustes = sistema', () {
    // Abrió con 20, compraron 24, salieron 2 en cortesías, ajuste -1.
    const sistema = 20 + 24 - 2 - 1;
    final inicial = stockInicial(
      stockSistema: sistema,
      entradas: 24,
      salidas: 2,
      ajustes: -1,
    );
    expect(inicial, 20);
  });

  group('caja', () {
    test('faltante cuando entra menos dinero', () {
      final d = diferenciaCaja(recaudado: 950000, esperado: 1000000);
      expect(d, -50000);
      expect(estadoCaja(d), EstadoCaja.faltante);
    });

    test('sobrante cuando entra más dinero', () {
      final d = diferenciaCaja(recaudado: 1020000, esperado: 1000000);
      expect(estadoCaja(d), EstadoCaja.sobrante);
    });

    test('cuadra exacto', () {
      expect(estadoCaja(0), EstadoCaja.cuadra);
      expect(etiquetaCaja(EstadoCaja.cuadra), 'Cuadra');
    });
  });

  test('jornadaAnterior cruza el cambio de mes', () {
    expect(jornadaAnterior(DateTime(2026, 11, 1)), DateTime(2026, 10, 31));
  });

  test('el texto para WhatsApp trae ventas, recaudo y diferencia', () {
    final fecha = DateTime(2026, 10, 24, 4, 15);
    final jornada = DateTime(2026, 10, 23);
    final cierre = Cierre(
      id: 'c1',
      creadoEn: fecha,
      actualizadoEn: fecha,
      pendienteSync: true,
      jornada: jornada,
      fecha: fecha,
      unidadesVendidas: 18,
      ventasEsperadas: 180000,
      costoVendido: 90000,
      recaudado: 170000,
      diferencia: -10000,
      anulado: false,
    );
    final producto = Producto(
      id: 'p1',
      creadoEn: fecha,
      actualizadoEn: fecha,
      pendienteSync: true,
      nombre: 'Cerveza',
      categoriaId: 'cat',
      presentacion: 'Lata 330 ml',
      unidadesPorCaja: 24,
      costoUnitario: 5000,
      precioVenta: 10000,
      stockMinimo: 24,
      activo: true,
    );
    final linea = LineaCierre(
      id: 'l1',
      creadoEn: fecha,
      actualizadoEn: fecha,
      pendienteSync: true,
      cierreId: 'c1',
      productoId: 'p1',
      stockInicial: 48,
      entradas: 0,
      salidas: 0,
      ajustes: 0,
      stockSistema: 48,
      contado: 30,
      vendido: 18,
      sobrante: 0,
      precioVenta: 10000,
      costoUnitario: 5000,
    );
    final recaudo = RecaudoCierre(
      id: 'r1',
      creadoEn: fecha,
      actualizadoEn: fecha,
      pendienteSync: true,
      cierreId: 'c1',
      metodoPagoId: 'm1',
      nombreMetodo: 'Efectivo',
      valor: 170000,
    );

    final texto = textoCierre(
      DetalleCierre(
        cierre: cierre,
        usuario: 'Ana',
        anuladoPor: null,
        lineas: [LineaConProductoCierre(linea, producto)],
        recaudos: [recaudo],
      ),
      discoteca: 'Mi discoteca',
    );

    expect(texto, contains('Mi discoteca'));
    expect(texto, contains('Noche del viernes 23 de octubre'));
    expect(texto, contains('Unidades vendidas: 18'));
    // El resumen ya no habla de la caja: solo de lo que salió.
    expect(texto, isNot(contains('Efectivo')));
    expect(texto, isNot(contains('Faltante')));
    expect(texto, contains('Salieron 18 unidades'));
    expect(texto, contains(r'Total de venta: $180.000'));
    expect(texto, contains(r'18 x Cerveza Lata 330 ml ($10.000) = $180.000'));
  });
}
