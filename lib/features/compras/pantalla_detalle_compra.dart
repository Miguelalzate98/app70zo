import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/formato.dart';
import '../../core/widgets/avisos.dart';
import '../../core/widgets/dialogos.dart';
import '../inventario/calculos.dart';
import 'compras_providers.dart';
import 'compras_repository.dart';

class PantallaDetalleCompra extends ConsumerWidget {
  const PantallaDetalleCompra({super.key, required this.compraId});

  final String compraId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detalle = ref.watch(detalleCompraProvider(compraId));

    return detalle.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, _) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text('No se pudo cargar: $error')),
      ),
      data: (d) {
        if (d == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Esta compra no existe.')),
          );
        }
        return _Contenido(detalle: d);
      },
    );
  }
}

class _Contenido extends ConsumerWidget {
  const _Contenido({required this.detalle});

  final DetalleCompra detalle;

  Future<void> _anular(BuildContext context, WidgetRef ref) async {
    final motivo = await pedirTexto(
      context,
      titulo: 'Anular ${detalle.tipo == TipoCompra.compra ? 'compra' : 'devolución'}',
      etiqueta: 'Motivo (queda en la bitácora)',
      largoMaximo: 150,
    );
    if (motivo == null || !context.mounted) return;
    await ejecutarConAviso(
      context,
      () => ref.read(comprasRepositoryProvider).anular(detalle.compra, motivo),
      mensajeExito: 'Anulada. El inventario ya no la incluye.',
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final compra = detalle.compra;
    final esCompra = detalle.tipo == TipoCompra.compra;

    return Scaffold(
      appBar: AppBar(
        title: Text(esCompra ? 'Compra' : 'Devolución'),
        actions: [
          if (!compra.anulada)
            TextButton.icon(
              onPressed: () => _anular(context, ref),
              icon: const Icon(Icons.block),
              label: const Text('Anular'),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (compra.anulada)
            Card(
              color: tema.colorScheme.errorContainer,
              child: ListTile(
                leading: Icon(
                  Icons.block,
                  color: tema.colorScheme.onErrorContainer,
                ),
                title: Text(
                  'Anulada',
                  style: TextStyle(color: tema.colorScheme.onErrorContainer),
                ),
                subtitle: Text(
                  [
                    compra.motivoAnulacion ?? '',
                    if (detalle.anuladaPor != null) detalle.anuladaPor!,
                    if (compra.anuladaEn != null)
                      formatoFechaHora(compra.anuladaEn!),
                  ].where((t) => t.isNotEmpty).join(' · '),
                  style: TextStyle(color: tema.colorScheme.onErrorContainer),
                ),
              ),
            ),
          Text(
            detalle.proveedor.nombre,
            style: tema.textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            [
              formatoFechaHora(compra.fecha),
              if (detalle.usuario != null) detalle.usuario!,
              if (compra.numeroFactura != null) 'Factura ${compra.numeroFactura}',
            ].join(' · '),
            style: TextStyle(color: tema.colorScheme.onSurfaceVariant),
          ),
          if (compra.nota != null) ...[
            const SizedBox(height: 8),
            Text(compra.nota!),
          ],
          const SizedBox(height: 16),
          for (final linea in detalle.lineas)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                linea.producto.presentacion.isEmpty
                    ? linea.producto.nombre
                    : '${linea.producto.nombre} · '
                        '${linea.producto.presentacion}',
              ),
              subtitle: Text(
                '${describirUnidades(linea.linea.unidades, linea.producto.unidadesPorCaja)}'
                ' · ${formatoPesos(linea.linea.costoUnitario)} c/u'
                '${esCompra && linea.linea.costoAnterior != linea.linea.costoResultante ? ' · costo ${formatoPesos(linea.linea.costoAnterior)} → ${formatoPesos(linea.linea.costoResultante)}' : ''}',
              ),
              trailing: Text(formatoPesos(linea.linea.subtotal)),
            ),
          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total', style: tema.textTheme.titleLarge),
              Text(
                formatoPesos(compra.total),
                style: tema.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  decoration:
                      compra.anulada ? TextDecoration.lineThrough : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
