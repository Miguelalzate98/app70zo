import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/formato.dart';
import '../../core/widgets/avisos.dart';
import '../../core/widgets/dialogos.dart';
import '../../core/widgets/adaptable.dart';
import '../acceso/acceso_providers.dart';
import '../inventario/calculos.dart';
import '../inventario/tipo_movimiento.dart';
import 'salidas_providers.dart';
import 'salidas_repository.dart';
import 'widgets_salidas.dart';

/// Color de cada tipo de salida (los mismos de "Registrar salida").
Color _colorTipo(TipoMovimiento tipo) => switch (tipo) {
  TipoMovimiento.cortesia => const Color(0xFFB388FF),
  TipoMovimiento.rotura => const Color(0xFFFF8A65),
  TipoMovimiento.consumoPersonal => const Color(0xFF4FC3F7),
  TipoMovimiento.vencido => const Color(0xFFFFD54F),
  _ => const Color(0xFFFFB020),
};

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
    final color = _colorTipo(detalle.tipo);

    return Scaffold(
      appBar: AppBar(title: const Text('Detalle de la salida')),
      body: ListaPorSecciones(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        secciones: [
          Seccion.ancha([
            // Encabezado
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    color.withValues(alpha: 0.35),
                    color.withValues(alpha: 0.08),
                  ],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(iconoSalida(detalle.tipo), color: color),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              detalle.tipo.etiqueta,
                              style: tema.textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            Text(
                              formatoFechaHora(salida.fecha),
                              style: TextStyle(
                                color: tema.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _Dato(icono: Icons.notes, texto: salida.motivo),
                  if (salida.responsable != null)
                    _Dato(
                      icono: Icons.person_outline,
                      texto: detalle.tipo == TipoMovimiento.cortesia
                          ? 'Para: ${salida.responsable}'
                          : 'Responsable: ${salida.responsable}',
                    ),
                  if (detalle.usuario != null)
                    _Dato(
                      icono: Icons.edit_note,
                      texto: 'La registró ${detalle.usuario}',
                    ),
                ],
              ),
            ),
            if (salida.anulada) ...[
              const SizedBox(height: 12),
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
            ],
          ]),
          Seccion([
            const SizedBox(height: 24),
            Text(
              'Lo que salió',
              style: tema.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: tema.colorScheme.surfaceContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  for (final p in detalle.productos)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                      child: Row(
                        children: [
                          Container(
                            constraints: const BoxConstraints(minWidth: 40),
                            height: 40,
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${p.unidades}',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: color,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  p.producto.presentacion.isEmpty
                                      ? p.producto.nombre
                                      : '${p.producto.nombre} · '
                                      '${p.producto.presentacion}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  [
                                    describirUnidades(
                                      p.unidades,
                                      p.producto.unidadesPorCaja,
                                    ),
                                    if (esAdmin)
                                      '${formatoPesos(p.movimiento.costoUnitario ?? 0)} c/u',
                                  ].join(' · '),
                                  style: tema.textTheme.bodySmall?.copyWith(
                                    color: tema.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (esAdmin)
                            Text(
                              formatoPesos(
                                p.unidades * (p.movimiento.costoUnitario ?? 0),
                              ),
                              style: const TextStyle(fontWeight: FontWeight.w800),
                            ),
                        ],
                      ),
                    ),
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(20),
                      ),
                    ),
                    child: DefaultTextStyle.merge(
                      style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                      child: Row(
                        children: [
                          const Expanded(child: Text('TOTAL')),
                          Text('${salida.unidades} und'),
                          if (esAdmin) ...[
                            const SizedBox(width: 16),
                            Text(formatoPesos(salida.valorCosto)),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ]),
          Seccion([
            if (esAdmin)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'El total es lo que le costó a la discoteca (precio de compra).',
                  textAlign: TextAlign.center,
                  style: tema.textTheme.bodySmall
                      ?.copyWith(color: tema.colorScheme.onSurfaceVariant),
                ),
              ),
            if (esAdmin && !salida.anulada) ...[
              const SizedBox(height: 24),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: tema.colorScheme.error,
                ),
                onPressed: () => _anular(context, ref),
                icon: const Icon(Icons.block),
                label: const Text('Anular esta salida'),
              ),
              const SizedBox(height: 4),
              Text(
                'Al anularla, las unidades vuelven al inventario.',
                textAlign: TextAlign.center,
                style: tema.textTheme.bodySmall
                    ?.copyWith(color: tema.colorScheme.onSurfaceVariant),
              ),
            ],
          ]),
        ],
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato({required this.icono, required this.texto});

  final IconData icono;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(texto)),
        ],
      ),
    );
  }
}