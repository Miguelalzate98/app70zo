import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/utils/formato.dart';
import '../../core/utils/jornada.dart';
import '../ajustes/ajustes_providers.dart';
import '../cierre/calculos_cierre.dart';
import '../cierre/widgets_cierre.dart';
import '../inventario/calculos.dart';
import '../inventario/widgets_inventario.dart';
import '../salidas/widgets_salidas.dart';
import 'exportar_reporte.dart';
import 'reporte.dart';
import 'reportes_providers.dart';

/// Reportes por periodo. Solo administrador.
class PantallaReportes extends ConsumerStatefulWidget {
  const PantallaReportes({super.key});

  @override
  ConsumerState<PantallaReportes> createState() => _PantallaReportesState();
}

class _PantallaReportesState extends ConsumerState<PantallaReportes> {
  TipoPeriodo _tipo = TipoPeriodo.estaSemana;
  Periodo? _personalizado;
  bool _todosLosProductos = false;

  Periodo _periodo(DateTime jornadaActual) {
    if (_tipo == TipoPeriodo.personalizado && _personalizado != null) {
      return _personalizado!;
    }
    return calcularPeriodo(_tipo, jornadaActual);
  }

  Future<void> _elegirFechas(DateTime jornadaActual) async {
    final inicial = _personalizado ?? calcularPeriodo(_tipo, jornadaActual);
    final rango = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2024),
      lastDate: DateTime(jornadaActual.year + 1, 12, 31),
      initialDateRange: DateTimeRange(start: inicial.desde, end: inicial.hasta),
      helpText: 'Noches del reporte',
    );
    if (rango == null) return;
    setState(() {
      _tipo = TipoPeriodo.personalizado;
      _personalizado = (
        desde: DateTime(rango.start.year, rango.start.month, rango.start.day),
        hasta: DateTime(rango.end.year, rango.end.month, rango.end.day),
      );
    });
  }

  Future<void> _exportar(String formato, Reporte reporte) async {
    final discoteca =
        ref.read(configuracionProvider).value?.nombreDiscoteca ?? '70zo';
    final mensajero = ScaffoldMessenger.of(context);
    try {
      if (formato == 'pdf') {
        await compartirPdfReporte(reporte, discoteca: discoteca);
      } else {
        await compartirExcel(reporte, discoteca: discoteca);
      }
    } catch (error) {
      mensajero.showSnackBar(
        SnackBar(content: Text('No se pudo exportar: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final configuracion = ref.watch(configuracionProvider).value;
    final ahora = ref.watch(ahoraProvider).value ?? DateTime.now();
    final jornadaActual = fechaDeJornada(
      ahora,
      horaCorte: configuracion?.horaCorteJornada ?? 6,
    );
    final periodo = _periodo(jornadaActual);
    final reporte = ref.watch(reporteProvider(periodo));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reportes'),
        actions: [
          if (reporte.value != null)
            PopupMenuButton<String>(
              tooltip: 'Exportar',
              icon: const Icon(Icons.ios_share),
              onSelected: (formato) => _exportar(formato, reporte.value!),
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'pdf',
                  child: ListTile(
                    leading: Icon(Icons.picture_as_pdf_outlined),
                    title: Text('Exportar PDF'),
                  ),
                ),
                PopupMenuItem(
                  value: 'excel',
                  child: ListTile(
                    leading: Icon(Icons.table_chart_outlined),
                    title: Text('Exportar Excel'),
                  ),
                ),
              ],
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(reporteProvider(periodo).future),
        child: ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(
                children: [
                  for (final tipo in TipoPeriodo.values)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(tipo.etiqueta),
                        avatar: tipo == TipoPeriodo.personalizado
                            ? const Icon(Icons.date_range, size: 18)
                            : null,
                        selected: _tipo == tipo,
                        onSelected: (_) {
                          if (tipo == TipoPeriodo.personalizado) {
                            _elegirFechas(jornadaActual);
                          } else {
                            setState(() => _tipo = tipo);
                          }
                        },
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Text(
                'Noches del ${textoPeriodo(periodo)}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            reporte.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(48),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, _) => Padding(
                padding: const EdgeInsets.all(32),
                child: Text('No se pudo generar el reporte: $error'),
              ),
              data: (r) => r.vacio
                  ? const Padding(
                      padding: EdgeInsets.all(32),
                      child: Text(
                        'No hay cierres, compras ni salidas en estas fechas.',
                        textAlign: TextAlign.center,
                      ),
                    )
                  : _Contenido(
                      reporte: r,
                      todosLosProductos: _todosLosProductos,
                      onVerTodos: () => setState(
                        () => _todosLosProductos = !_todosLosProductos,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Contenido extends StatelessWidget {
  const _Contenido({
    required this.reporte,
    required this.todosLosProductos,
    required this.onVerTodos,
  });

  final Reporte reporte;
  final bool todosLosProductos;
  final VoidCallback onVerTodos;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final r = reporte.resumen;
    final diferenciaNeta = r.recaudado - r.ventas;
    final margen = reporte.margen;
    final productos = todosLosProductos
        ? reporte.productos
        : reporte.productos.take(10).toList();
    final totalMetodos =
        reporte.metodos.values.fold<int>(0, (s, v) => s + v);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Wrap(
                spacing: 32,
                runSpacing: 16,
                children: [
                  Cifra(valor: formatoPesos(r.ventas), etiqueta: 'Ventas'),
                  Cifra(
                    valor: formatoPesos(r.recaudado),
                    etiqueta: 'Recaudado',
                  ),
                  Cifra(
                    valor: textoDiferencia(diferenciaNeta),
                    etiqueta: 'Diferencia neta',
                    color: colorCaja(context, estadoCaja(diferenciaNeta)),
                  ),
                  Cifra(
                    valor: formatoPesos(r.ganancia),
                    etiqueta: margen == null
                        ? 'Ganancia bruta'
                        : 'Ganancia bruta (${formatoPorcentaje(margen)})',
                  ),
                  Cifra(
                    valor: separarMiles(r.unidades),
                    etiqueta: 'Unidades en ${r.noches} noches',
                  ),
                  Cifra(
                    valor: formatoPesos(r.faltanteTotal),
                    etiqueta: r.nochesConFaltante == 0
                        ? 'Sin faltantes'
                        : 'Faltantes en ${r.nochesConFaltante} noches',
                    color: r.faltanteTotal > 0
                        ? colorCaja(context, EstadoCaja.faltante)
                        : null,
                  ),
                ],
              ),
            ),
          ),
          if (reporte.noches.isNotEmpty) ...[
            const EncabezadoGrupo('Ventas por noche'),
            for (final c in reporte.noches)
              ListTile(
                contentPadding: EdgeInsets.zero,
                onTap: () => context.go('/cierre/${c.id}'),
                title: Text(formatoFechaCorta(c.jornada)),
                subtitle: Text(
                  '${c.unidadesVendidas} und · '
                  'recaudado ${formatoPesos(c.recaudado)}',
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      formatoPesos(c.ventasEsperadas),
                      style: tema.textTheme.titleSmall,
                    ),
                    InsigniaCaja(diferencia: c.diferencia),
                  ],
                ),
              ),
          ],
          if (reporte.metodos.isNotEmpty) ...[
            const EncabezadoGrupo('Recaudo por método de pago'),
            for (final m in reporte.metodos.entries)
              FilaValor(
                totalMetodos == 0
                    ? m.key
                    : '${m.key} (${formatoPorcentaje(m.value / totalMetodos)})',
                formatoPesos(m.value),
              ),
          ],
          if (reporte.productos.isNotEmpty) ...[
            const EncabezadoGrupo('Productos más vendidos'),
            for (var i = 0; i < productos.length; i++)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  radius: 14,
                  backgroundColor: tema.colorScheme.surfaceContainerHighest,
                  child: Text(
                    '${i + 1}',
                    style: tema.textTheme.labelSmall,
                  ),
                ),
                title: Text(productos[i].nombre),
                subtitle: Text(
                  '${productos[i].unidades} und · '
                  'ganancia ${formatoPesos(productos[i].ganancia)}',
                ),
                trailing: Text(formatoPesos(productos[i].ventas)),
              ),
            if (reporte.productos.length > 10)
              TextButton(
                onPressed: onVerTodos,
                child: Text(
                  todosLosProductos
                      ? 'Ver solo los 10 primeros'
                      : 'Ver los ${reporte.productos.length} productos',
                ),
              ),
            const EncabezadoGrupo('Ventas por categoría'),
            for (final c in reporte.categorias)
              _BarraCategoria(
                categoria: c,
                maximo: reporte.categorias.first.ventas,
              ),
          ],
          if (reporte.proveedores.isNotEmpty) ...[
            const EncabezadoGrupo('Compras por proveedor'),
            for (final p in reporte.proveedores)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(p.nombre),
                subtitle: Text(
                  [
                    '${p.cantidad} ${p.cantidad == 1 ? 'compra' : 'compras'}',
                    if (p.devoluciones > 0)
                      'devoluciones ${formatoPesos(p.devoluciones)}',
                  ].join(' · '),
                ),
                trailing: Text(formatoPesos(p.neto)),
              ),
            FilaValor(
              'Total compras netas',
              formatoPesos(reporte.totalCompras),
              destacado: true,
            ),
          ],
          const EncabezadoGrupo('Pérdidas'),
          if (reporte.perdidas.isEmpty)
            const Text('Sin salidas sin venta en estas fechas.')
          else ...[
            for (final p in reporte.perdidas)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(iconoSalida(p.tipo)),
                title: Text(p.tipo.etiqueta),
                subtitle: Text(
                  '${p.registros} registros · ${p.unidades} und · '
                  'se dejaron de vender ${formatoPesos(p.venta)}',
                ),
                trailing: Text(formatoPesos(p.costo)),
              ),
            FilaValor(
              'Costo total de las salidas',
              formatoPesos(reporte.costoPerdidas),
              destacado: true,
            ),
          ],
          const SizedBox(height: 8),
          FilaValor(
            'Faltantes de inventario en conteos',
            '${reporte.diferencias.unidadesFaltantes} und · '
                '${formatoPesos(reporte.diferencias.valorFaltante)}',
            color: reporte.diferencias.unidadesFaltantes > 0
                ? colorCaja(context, EstadoCaja.faltante)
                : null,
          ),
          FilaValor(
            'Sobrantes de inventario en conteos',
            '${reporte.diferencias.unidadesSobrantes} und · '
                '${formatoPesos(reporte.diferencias.valorSobrante)}',
          ),
          const SizedBox(height: 8),
          Text(
            'Los faltantes de inventario son unidades que no aparecieron en '
            'un conteo de inventario (no en el cierre). Si se repiten, '
            'revisa compras sin registrar o salidas no reportadas.',
            style: tema.textTheme.bodySmall
                ?.copyWith(color: tema.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _BarraCategoria extends StatelessWidget {
  const _BarraCategoria({required this.categoria, required this.maximo});

  final VentaCategoria categoria;
  final int maximo;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final fraccion = maximo == 0 ? 0.0 : categoria.ventas / maximo;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(categoria.nombre)),
              Text(
                '${categoria.unidades} und · ${formatoPesos(categoria.ventas)}',
                style: tema.textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: fraccion,
              minHeight: 8,
              backgroundColor: tema.colorScheme.surfaceContainerHighest,
            ),
          ),
        ],
      ),
    );
  }
}
