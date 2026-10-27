import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/formato.dart';
import '../../core/widgets/avisos.dart';
import '../../core/widgets/dialogos.dart';
import '../acceso/acceso_providers.dart';
import '../inventario/calculos.dart';
import 'salidas_providers.dart';
import 'salidas_repository.dart';
import 'widgets_salidas.dart';

class PantallaDetalleSalida extends ConsumerWidget {
  const PantallaDetalleSalida({super.key, required this.salidaId});

  final String salidaId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detalle = ref.watch(detalleSalidaProvider(salidaId));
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
              body: const Center(child: Text('Esta salida no existe.')),
            )
          : _Contenido(detalle: d, esAdmin: esAdmin),
    );
  }
}

class _Contenido extends ConsumerWidget {
  const _Contenido({required this.detalle, required this.esAdmin});

  final DetalleSalida detalle;
  final bool esAdmin;

  Future<void> _anular(BuildContext context, WidgetRef ref) async {
    final motivo = await pedirTexto(
      context,
      titulo: 'Anular salida',
      etiqueta: 'Motivo (las unidades vuelven al inventario)',
      largoMaximo: 150,
    );
    if (motivo == null || !context.mounted) return;
    await ejecutarConAviso(
      context,
      () => ref.read(salidasRepositoryProvider).anular(detalle.salida, motivo),
      mensajeExito: 'Salida anulada. Las unidades volvieron al inventario.',
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final salida = detalle.salida;

    return Scaffold(
      appBar: AppBar(
        title: Text(detalle.tipo.etiqueta),
        actions: [
          if (esAdmin && !salida.anulada)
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
          if (salida.anulada)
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
                    salida.motivoAnulacion ?? '',
                    if (detalle.anuladaPor != null) detalle.anuladaPor!,
                    if (salida.anuladaEn != null)
                      formatoFechaHora(salida.anuladaEn!),
                  ].where((t) => t.isNotEmpty).join(' · '),
                  style: TextStyle(color: tema.colorScheme.onErrorContainer),
                ),
              ),
            ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              iconoSalida(detalle.tipo),
              size: 32,
              color: tema.colorScheme.primary,
            ),
            title: Text(
              salida.motivo,
              style: tema.textTheme.titleMedium,
            ),
            subtitle: Text(
              [
                if (salida.responsable != null) salida.responsable!,
                formatoFechaHora(salida.fecha),
                if (detalle.usuario != null) 'Registró ${detalle.usuario}',
              ].join(' · '),
            ),
          ),
          const Divider(),
          for (final p in detalle.productos)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                p.producto.presentacion.isEmpty
                    ? p.producto.nombre
                    : '${p.producto.nombre} · ${p.producto.presentacion}',
              ),
              subtitle: Text(
                describirUnidades(p.unidades, p.producto.unidadesPorCaja),
              ),
              trailing: esAdmin
                  ? Text(
                      formatoPesos(
                        p.unidades * (p.movimiento.costoUnitario ?? 0),
                      ),
                    )
                  : null,
            ),
          const Divider(),
          _Total('Unidades', '${salida.unidades}'),
          if (esAdmin) ...[
            _Total('Costo para la discoteca', formatoPesos(salida.valorCosto)),
            _Total(
              'Lo que se habría vendido',
              formatoPesos(salida.valorVenta),
            ),
          ],
        ],
      ),
    );
  }
}

class _Total extends StatelessWidget {
  const _Total(this.etiqueta, this.valor);

  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(etiqueta),
          Text(
            valor,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
