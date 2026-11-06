/// Modelo del reporte y cálculos sin base de datos (fáciles de probar).
library;

import '../../core/database/database.dart';
import '../inicio/resumen_noches.dart';
import '../inventario/tipo_movimiento.dart';

// ---------------------------------------------------------------------------
// Periodos
// ---------------------------------------------------------------------------

enum TipoPeriodo {
  estaSemana('Esta semana'),
  semanaPasada('Semana pasada'),
  esteMes('Este mes'),
  mesPasado('Mes pasado'),
  personalizado('Fechas');

  const TipoPeriodo(this.etiqueta);

  final String etiqueta;
}

/// Rango de noches (jornadas), con los dos extremos incluidos.
typedef Periodo = ({DateTime desde, DateTime hasta});

/// Calcula el periodo a partir de la noche actual. Las semanas van de
/// lunes a domingo.
Periodo calcularPeriodo(TipoPeriodo tipo, DateTime jornadaActual) {
  final hoy = DateTime(
    jornadaActual.year,
    jornadaActual.month,
    jornadaActual.day,
  );
  final lunes = DateTime(hoy.year, hoy.month, hoy.day - (hoy.weekday - 1));
  switch (tipo) {
    case TipoPeriodo.estaSemana:
    case TipoPeriodo.personalizado:
      return (
      desde: lunes,
      hasta: DateTime(lunes.year, lunes.month, lunes.day + 6),
      );
    case TipoPeriodo.semanaPasada:
      final lunesPasado = DateTime(lunes.year, lunes.month, lunes.day - 7);
      return (
      desde: lunesPasado,
      hasta: DateTime(lunesPasado.year, lunesPasado.month, lunesPasado.day + 6),
      );
    case TipoPeriodo.esteMes:
      return (
      desde: DateTime(hoy.year, hoy.month, 1),
      hasta: DateTime(hoy.year, hoy.month + 1, 0),
      );
    case TipoPeriodo.mesPasado:
      return (
      desde: DateTime(hoy.year, hoy.month - 1, 1),
      hasta: DateTime(hoy.year, hoy.month, 0),
      );
  }
}

// ---------------------------------------------------------------------------
// Datos crudos (lo que sale de la base de datos)
// ---------------------------------------------------------------------------

class LineaVendida {
  const LineaVendida({
    required this.productoId,
    required this.producto,
    required this.categoria,
    required this.unidades,
    required this.precioVenta,
    required this.costoUnitario,
  });

  final String productoId;
  final String producto;
  final String categoria;
  final int unidades;
  final int precioVenta;
  final int costoUnitario;
}

class RecaudoCrudo {
  const RecaudoCrudo(this.metodo, this.valor);

  final String metodo;
  final int valor;
}

class CompraCruda {
  const CompraCruda({
    required this.proveedor,
    required this.esDevolucion,
    required this.total,
    this.pagado = 0,
  });

  final String proveedor;
  final bool esDevolucion;
  final int total;

  /// Lo que se le ha pagado a esta factura (contado + abonos).
  final int pagado;
}

class SalidaCruda {
  const SalidaCruda({
    required this.tipo,
    required this.unidades,
    required this.costo,
    required this.venta,
  });

  final String tipo;
  final int unidades;
  final int costo;
  final int venta;
}

/// Un ajuste de inventario (diferencia encontrada en un conteo).
class AjusteCrudo {
  const AjusteCrudo(this.cantidad, this.costoUnitario);

  final int cantidad;
  final int costoUnitario;
}

// ---------------------------------------------------------------------------
// Resultado
// ---------------------------------------------------------------------------

class VentaProducto {
  VentaProducto(this.nombre, this.categoria);

  final String nombre;
  final String categoria;
  int unidades = 0;
  int ventas = 0;
  int costo = 0;

  int get ganancia => ventas - costo;
}

class VentaCategoria {
  VentaCategoria(this.nombre);

  final String nombre;
  int unidades = 0;
  int ventas = 0;
}

class CompraProveedor {
  CompraProveedor(this.nombre);

  final String nombre;
  int compras = 0;
  int devoluciones = 0;
  int cantidad = 0;

  /// Lo que todavía se le debe por las compras del periodo.
  int debe = 0;

  int get neto => compras - devoluciones;
}

class PerdidaTipo {
  PerdidaTipo(this.tipo);

  final TipoMovimiento tipo;
  int registros = 0;
  int unidades = 0;
  int costo = 0;
  int venta = 0;
}

class DiferenciasInventario {
  const DiferenciasInventario({
    required this.unidadesFaltantes,
    required this.valorFaltante,
    required this.unidadesSobrantes,
    required this.valorSobrante,
  });

  final int unidadesFaltantes;
  final int valorFaltante;
  final int unidadesSobrantes;
  final int valorSobrante;
}

class Reporte {
  const Reporte({
    required this.periodo,
    required this.noches,
    required this.resumen,
    required this.productos,
    required this.categorias,
    required this.metodos,
    required this.proveedores,
    required this.perdidas,
    required this.diferencias,
  });

  final Periodo periodo;

  /// Cierres vigentes del periodo, de la noche más vieja a la más nueva.
  final List<Cierre> noches;
  final ResumenNoches resumen;

  /// Ordenados de más a menos unidades vendidas.
  final List<VentaProducto> productos;
  final List<VentaCategoria> categorias;
  final Map<String, int> metodos;
  final List<CompraProveedor> proveedores;
  final List<PerdidaTipo> perdidas;
  final DiferenciasInventario diferencias;

  int get totalCompras => proveedores.fold(0, (s, p) => s + p.neto);

  /// Lo que se debe de las compras del periodo.
  int get deudaCompras => proveedores.fold(0, (s, p) => s + p.debe);
  int get costoPerdidas => perdidas.fold(0, (s, p) => s + p.costo);
  int get unidadesPerdidas => perdidas.fold(0, (s, p) => s + p.unidades);

  /// Margen bruto sobre las ventas (0.45 = 45 %). null si no hubo ventas.
  double? get margen =>
      resumen.ventas == 0 ? null : resumen.ganancia / resumen.ventas;

  bool get vacio =>
      noches.isEmpty && proveedores.isEmpty && perdidas.isEmpty;
}

Reporte construirReporte({
  required Periodo periodo,
  required List<Cierre> cierres,
  required List<LineaVendida> lineas,
  required List<RecaudoCrudo> recaudos,
  required List<CompraCruda> compras,
  required List<SalidaCruda> salidas,
  required List<AjusteCrudo> ajustes,
}) {
  final noches = cierres.where((c) => !c.anulado).toList()
    ..sort((a, b) => a.jornada.compareTo(b.jornada));

  final porProducto = <String, VentaProducto>{};
  final porCategoria = <String, VentaCategoria>{};
  for (final l in lineas) {
    if (l.unidades <= 0) continue;
    final p = porProducto.putIfAbsent(
      l.productoId,
          () => VentaProducto(l.producto, l.categoria),
    );
    p.unidades += l.unidades;
    p.ventas += l.unidades * l.precioVenta;
    p.costo += l.unidades * l.costoUnitario;

    final c = porCategoria.putIfAbsent(
      l.categoria,
          () => VentaCategoria(l.categoria),
    );
    c.unidades += l.unidades;
    c.ventas += l.unidades * l.precioVenta;
  }

  final metodos = <String, int>{};
  for (final r in recaudos) {
    metodos[r.metodo] = (metodos[r.metodo] ?? 0) + r.valor;
  }

  final porProveedor = <String, CompraProveedor>{};
  for (final c in compras) {
    final p = porProveedor.putIfAbsent(
      c.proveedor,
          () => CompraProveedor(c.proveedor),
    );
    if (c.esDevolucion) {
      p.devoluciones += c.total;
    } else {
      p.compras += c.total;
      p.cantidad++;
      if (c.total > c.pagado) p.debe += c.total - c.pagado;
    }
  }

  final porTipo = <TipoMovimiento, PerdidaTipo>{};
  for (final s in salidas) {
    final tipo = TipoMovimiento.desdeCodigo(s.tipo);
    if (tipo == null) continue;
    final p = porTipo.putIfAbsent(tipo, () => PerdidaTipo(tipo));
    p.registros++;
    p.unidades += s.unidades;
    p.costo += s.costo;
    p.venta += s.venta;
  }

  var unidadesFaltantes = 0;
  var valorFaltante = 0;
  var unidadesSobrantes = 0;
  var valorSobrante = 0;
  for (final a in ajustes) {
    if (a.cantidad < 0) {
      unidadesFaltantes += -a.cantidad;
      valorFaltante += -a.cantidad * a.costoUnitario;
    } else {
      unidadesSobrantes += a.cantidad;
      valorSobrante += a.cantidad * a.costoUnitario;
    }
  }

  int ordenDesc(int a, int b) => b.compareTo(a);

  return Reporte(
    periodo: periodo,
    noches: noches,
    resumen: resumirNoches(noches),
    productos: porProducto.values.toList()
      ..sort((a, b) => ordenDesc(a.unidades, b.unidades)),
    categorias: porCategoria.values.toList()
      ..sort((a, b) => ordenDesc(a.ventas, b.ventas)),
    metodos: Map.fromEntries(
      metodos.entries.toList()..sort((a, b) => ordenDesc(a.value, b.value)),
    ),
    proveedores: porProveedor.values.toList()
      ..sort((a, b) => ordenDesc(a.neto, b.neto)),
    perdidas: [
      for (final tipo in TipoMovimiento.salidas)
        if (porTipo[tipo] != null) porTipo[tipo]!,
    ],
    diferencias: DiferenciasInventario(
      unidadesFaltantes: unidadesFaltantes,
      valorFaltante: valorFaltante,
      unidadesSobrantes: unidadesSobrantes,
      valorSobrante: valorSobrante,
    ),
  );
}