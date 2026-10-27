import 'package:app70zo/core/database/database.dart';
import 'package:app70zo/features/inventario/tipo_movimiento.dart';
import 'package:app70zo/features/reportes/reporte.dart';
import 'package:flutter_test/flutter_test.dart';

Cierre _cierre(int dia, {int ventas = 1000000, int recaudado = 1000000}) {
  final fecha = DateTime(2026, 10, dia + 1, 4);
  return Cierre(
    id: 'c$dia',
    creadoEn: fecha,
    actualizadoEn: fecha,
    pendienteSync: true,
    jornada: DateTime(2026, 10, dia),
    fecha: fecha,
    unidadesVendidas: 100,
    ventasEsperadas: ventas,
    costoVendido: ventas ~/ 2,
    recaudado: recaudado,
    diferencia: recaudado - ventas,
    anulado: false,
  );
}

void main() {
  group('calcularPeriodo', () {
    // 2026-10-23 es viernes.
    final viernes = DateTime(2026, 10, 23);

    test('esta semana va de lunes a domingo', () {
      final p = calcularPeriodo(TipoPeriodo.estaSemana, viernes);
      expect(p.desde, DateTime(2026, 10, 19));
      expect(p.hasta, DateTime(2026, 10, 25));
    });

    test('semana pasada', () {
      final p = calcularPeriodo(TipoPeriodo.semanaPasada, viernes);
      expect(p.desde, DateTime(2026, 10, 12));
      expect(p.hasta, DateTime(2026, 10, 18));
    });

    test('un lunes es el inicio de su semana', () {
      final p = calcularPeriodo(TipoPeriodo.estaSemana, DateTime(2026, 10, 19));
      expect(p.desde, DateTime(2026, 10, 19));
    });

    test('un domingo pertenece a la semana que empezó el lunes anterior', () {
      final p = calcularPeriodo(TipoPeriodo.estaSemana, DateTime(2026, 10, 25));
      expect(p.desde, DateTime(2026, 10, 19));
    });

    test('este mes y mes pasado', () {
      final mes = calcularPeriodo(TipoPeriodo.esteMes, viernes);
      expect(mes.desde, DateTime(2026, 10, 1));
      expect(mes.hasta, DateTime(2026, 10, 31));
      final pasado = calcularPeriodo(TipoPeriodo.mesPasado, viernes);
      expect(pasado.desde, DateTime(2026, 9, 1));
      expect(pasado.hasta, DateTime(2026, 9, 30));
    });

    test('mes pasado desde enero cae en diciembre del año anterior', () {
      final p = calcularPeriodo(TipoPeriodo.mesPasado, DateTime(2027, 1, 10));
      expect(p.desde, DateTime(2026, 12, 1));
      expect(p.hasta, DateTime(2026, 12, 31));
    });
  });

  test('construirReporte agrupa ventas, recaudo, compras y pérdidas', () {
    final periodo = (desde: DateTime(2026, 10, 19), hasta: DateTime(2026, 10, 25));
    final reporte = construirReporte(
      periodo: periodo,
      cierres: [
        _cierre(24, ventas: 2000000, recaudado: 1950000),
        _cierre(23, ventas: 1000000, recaudado: 1000000),
      ],
      lineas: const [
        LineaVendida(
          productoId: 'cerveza',
          producto: 'Cerveza',
          categoria: 'Cerveza',
          unidades: 40,
          precioVenta: 10000,
          costoUnitario: 4000,
        ),
        LineaVendida(
          productoId: 'cerveza',
          producto: 'Cerveza',
          categoria: 'Cerveza',
          unidades: 30,
          precioVenta: 10000,
          costoUnitario: 4000,
        ),
        LineaVendida(
          productoId: 'aguardiente',
          producto: 'Aguardiente',
          categoria: 'Aguardiente',
          unidades: 10,
          precioVenta: 120000,
          costoUnitario: 55000,
        ),
        LineaVendida(
          productoId: 'agua',
          producto: 'Agua',
          categoria: 'Agua',
          unidades: 0,
          precioVenta: 5000,
          costoUnitario: 1000,
        ),
      ],
      recaudos: const [
        RecaudoCrudo('Efectivo', 900000),
        RecaudoCrudo('Tarjeta', 1500000),
        RecaudoCrudo('Efectivo', 550000),
      ],
      compras: const [
        CompraCruda(proveedor: 'Licorera', esDevolucion: false, total: 800000),
        CompraCruda(proveedor: 'Licorera', esDevolucion: false, total: 200000),
        CompraCruda(proveedor: 'Licorera', esDevolucion: true, total: 50000),
        CompraCruda(proveedor: 'Distribuidora', esDevolucion: false, total: 300000),
      ],
      salidas: const [
        SalidaCruda(tipo: 'cortesia', unidades: 2, costo: 110000, venta: 240000),
        SalidaCruda(tipo: 'rotura', unidades: 1, costo: 4000, venta: 10000),
        SalidaCruda(tipo: 'cortesia', unidades: 1, costo: 55000, venta: 120000),
      ],
      ajustes: const [
        AjusteCrudo(-3, 4000),
        AjusteCrudo(2, 55000),
      ],
    );

    // Noches en orden cronológico.
    expect(reporte.noches.first.jornada, DateTime(2026, 10, 23));
    expect(reporte.resumen.ventas, 3000000);
    expect(reporte.resumen.faltanteTotal, 50000);

    // Productos: la cerveza se suma; el agua sin ventas no aparece.
    expect(reporte.productos.length, 2);
    expect(reporte.productos.first.nombre, 'Cerveza');
    expect(reporte.productos.first.unidades, 70);
    expect(reporte.productos.first.ventas, 700000);
    expect(reporte.productos.first.ganancia, 420000);

    // Categorías ordenadas por ventas.
    expect(reporte.categorias.first.nombre, 'Aguardiente');
    expect(reporte.categorias.first.ventas, 1200000);

    // Recaudo agrupado por método, de mayor a menor.
    expect(reporte.metodos.keys.first, 'Tarjeta');
    expect(reporte.metodos['Efectivo'], 1450000);

    // Compras netas por proveedor.
    expect(reporte.proveedores.first.nombre, 'Licorera');
    expect(reporte.proveedores.first.neto, 950000);
    expect(reporte.proveedores.first.cantidad, 2);
    expect(reporte.totalCompras, 1250000);

    // Pérdidas en el orden de los tipos de salida.
    expect(reporte.perdidas.first.tipo, TipoMovimiento.cortesia);
    expect(reporte.perdidas.first.registros, 2);
    expect(reporte.perdidas.first.unidades, 3);
    expect(reporte.costoPerdidas, 169000);

    // Diferencias de inventario.
    expect(reporte.diferencias.unidadesFaltantes, 3);
    expect(reporte.diferencias.valorFaltante, 12000);
    expect(reporte.diferencias.unidadesSobrantes, 2);
    expect(reporte.diferencias.valorSobrante, 110000);

    expect(reporte.vacio, isFalse);
  });

  test('un periodo sin datos queda vacío', () {
    final reporte = construirReporte(
      periodo: (desde: DateTime(2026, 1, 1), hasta: DateTime(2026, 1, 7)),
      cierres: const [],
      lineas: const [],
      recaudos: const [],
      compras: const [],
      salidas: const [],
      ajustes: const [],
    );
    expect(reporte.vacio, isTrue);
    expect(reporte.margen, isNull);
  });
}
