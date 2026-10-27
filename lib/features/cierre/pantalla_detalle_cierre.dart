import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/formato.dart';
import '../../core/utils/jornada.dart';
import '../../core/widgets/avisos.dart';
import '../../core/widgets/dialogos.dart';
import '../acceso/acceso_providers.dart';
import '../ajustes/ajustes_providers.dart';
import '../inventario/calculos.dart';
import 'calculos_cierre.dart';
import 'cierre_providers.dart';
import 'cierres_repository.dart';
import 'compartir_cierre.dart';
import 'widgets_cierre.dart';

class PantallaDetalleCierre extends ConsumerWidget {
  const PantallaDetalleCierre({super.key, required this.cierreId});

  final String cierreId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detalle = ref.watch(detalleCierreProvider(cierreId));
    final esAdmin = ref.watch(esAdminProvider);

    return detalle.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, _) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text('No se pudo cargar: $error')),
      ),
      data: (d) => d == null
          ? Scaffold(
              appBar: AppBar(),
              body: const Center(child: Text('Este cierre no existe.')),
            )
          : _Contenido(detalle: d, esAdmin: esAdmin),
    );
  }
}

class _Contenido extends ConsumerWidget {
  const _Contenido({required this.detalle, required this.esAdmin});

  final DetalleCierre detalle;
  final bool esAdmin;

  Future<void> _corregir(BuildContext context, WidgetRef ref) async {
    final motivo = await pedirTexto(
      context,
      titulo: 'Corregir cierre',
      etiqueta: 'Motivo (luego podrás cerrar la noche de nuevo)',
      largoMaximo: 150,
    );
    if (motivo == null || !context.mounted) return;
    await ejecutarConAviso(
      context,
      () => ref.read(cierresRepositoryProvider).anular(detalle.cierre, motivo),
      mensajeExito: 'Cierre anulado. Ya puedes cerrar la noche de nuevo.',
    );
  }

  Future<void> _compartir(
    BuildContext context,
    WidgetRef ref,
    String formato,
  ) async {
    final discoteca =
        ref.read(configuracionProvider).value?.nombreDiscoteca ?? '70zo';
    final mensajero = ScaffoldMessenger.of(context);
    try {
      if (formato == 'pdf') {
        await compartirPdf(detalle, discoteca: discoteca);
      } else {
        await compartirTexto(detalle, discoteca: discoteca);
      }
    } catch (error) {
      mensajero.showSnackBar(
        SnackBar(content: Text('No se pudo compartir: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final cierre = detalle.cierre;
    final estado = detalle.estado;

    return Scaffold(
      appBar: AppBar(
        title: Text(formatoFechaCorta(cierre.jornada)),
        actions: [
          if (esAdmin)
            PopupMenuButton<String>(
              onSelected: (opcion) => opcion == 'corregir'
                  ? _corregir(context, ref)
                  : _compartir(context, ref, opcion),
              itemBuilder: (_) => [
                const PopupMenuItem(
                  value: 'texto',
                  child: ListTile(
                    leading: Icon(Icons.chat_outlined),
                    title: Text('Compartir por WhatsApp'),
                  ),
                ),
                const PopupMenuItem(
                  value: 'pdf',
                  child: ListTile(
                    leading: Icon(Icons.picture_as_pdf_outlined),
                    title: Text('Compartir PDF'),
                  ),
                ),
                if (!cierre.anulado)
                  const PopupMenuItem(
                    value: 'corregir',
                    child: ListTile(
                      leading: Icon(Icons.edit_note),
                      title: Text('Corregir cierre'),
                    ),
                  ),
              ],
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            nombreJornada(cierre.jornada),
            style: tema.textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          Text(
            'Cerró ${detalle.usuario ?? 'sin usuario'} · '
            '${formatoFechaHora(cierre.fecha)}',
            style: TextStyle(color: tema.colorScheme.onSurfaceVariant),
          ),
          if (cierre.anulado) ...[
            const SizedBox(height: 12),
            Card(
              color: tema.colorScheme.errorContainer,
              child: ListTile(
                leading: Icon(
                  Icons.block,
                  color: tema.colorScheme.onErrorContainer,
                ),
                title: Text(
                  'Cierre anulado',
                  style: TextStyle(color: tema.colorScheme.onErrorContainer),
                ),
                subtitle: Text(
                  [
                    cierre.motivoAnulacion ?? '',
                    if (detalle.anuladoPor != null) detalle.anuladoPor!,
                    if (cierre.anuladoEn != null)
                      formatoFechaHora(cierre.anuladoEn!),
                  ].where((t) => t.isNotEmpty).join(' · '),
                  style: TextStyle(color: tema.colorScheme.onErrorContainer),
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  FilaValor('Unidades vendidas', '${cierre.unidadesVendidas}'),
                  if (detalle.unidadesSobrantes > 0)
                    FilaValor(
                      'Unidades de más encontradas',
                      '${detalle.unidadesSobrantes}',
                      color: colorCaja(context, EstadoCaja.sobrante),
                    ),
                  FilaValor('Recaudado', formatoPesos(cierre.recaudado)),
                  if (esAdmin) ...[
                    for (final r in detalle.recaudos)
                      FilaValor(
                        '   ${r.nombreMetodo}',
                        formatoPesos(r.valor),
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                    const Divider(),
                    FilaValor(
                      'Ventas según el conteo',
                      formatoPesos(cierre.ventasEsperadas),
                    ),
                    FilaValor(
                      'Diferencia',
                      textoDiferencia(cierre.diferencia),
                      color: colorCaja(context, estado),
                      destacado: true,
                    ),
                    const Divider(),
                    FilaValor(
                      'Costo de lo vendido',
                      formatoPesos(cierre.costoVendido),
                    ),
                    FilaValor(
                      'Ganancia bruta',
                      formatoPesos(detalle.gananciaBruta),
                      destacado: true,
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (cierre.nota != null) ...[
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: const Icon(Icons.notes),
                title: Text(cierre.nota!),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Text('Por producto', style: tema.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Inicial + entradas - salidas + ajustes - contado = vendido',
            style: tema.textTheme.bodySmall
                ?.copyWith(color: tema.colorScheme.onSurfaceVariant),
          ),
          for (final l in detalle.lineas) _FilaProducto(linea: l, esAdmin: esAdmin),
        ],
      ),
    );
  }
}

class _FilaProducto extends StatelessWidget {
  const _FilaProducto({required this.linea, required this.esAdmin});

  final LineaConProductoCierre linea;
  final bool esAdmin;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final l = linea.linea;
    final producto = linea.producto;
    final partes = [
      'Inicial ${l.stockInicial}',
      if (l.entradas != 0) 'entradas ${l.entradas}',
      if (l.salidas != 0) 'salidas ${l.salidas}',
      if (l.ajustes != 0) 'ajustes ${conSigno(l.ajustes)}',
      'contado ${describirUnidades(l.contado, producto.unidadesPorCaja)}',
    ];

    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        producto.presentacion.isEmpty
            ? producto.nombre
            : '${producto.nombre} · ${producto.presentacion}',
      ),
      subtitle: Text(partes.join(' · ')),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            l.sobrante > 0 ? '+${l.sobrante}' : '${l.vendido}',
            style: tema.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: l.sobrante > 0
                  ? colorCaja(context, EstadoCaja.sobrante)
                  : null,
            ),
          ),
          Text(
            l.sobrante > 0
                ? 'de más'
                : esAdmin
                    ? formatoPesos(l.vendido * l.precioVenta)
                    : 'vendidas',
            style: tema.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
