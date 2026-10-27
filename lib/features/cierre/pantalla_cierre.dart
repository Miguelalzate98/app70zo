import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/utils/formato.dart';
import '../../core/utils/jornada.dart';
import '../acceso/acceso_providers.dart';
import '../ajustes/ajustes_providers.dart';
import 'calculos_cierre.dart';
import 'cierre_providers.dart';
import 'cierres_repository.dart';
import 'widgets_cierre.dart';

/// Pestaña "Cierre": la noche en curso y el historial de cierres.
class PantallaCierre extends ConsumerWidget {
  const PantallaCierre({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final esAdmin = ref.watch(esAdminProvider);
    final configuracion = ref.watch(configuracionProvider).value;
    final ahora = ref.watch(ahoraProvider).value ?? DateTime.now();
    final cierres = ref.watch(cierresProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Cierre de la noche')),
      body: cierres.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('No se pudo cargar: $error')),
        data: (lista) {
          final vigentes = lista.where((r) => !r.cierre.anulado).toList();
          final actual = configuracion == null
              ? null
              : fechaDeJornada(ahora, horaCorte: configuracion.horaCorteJornada);
          final cerradas = {for (final r in vigentes) r.cierre.jornada};
          final pendientes = actual == null
              ? <DateTime>[]
              : [actual, jornadaAnterior(actual)]
                  .where((j) => !cerradas.contains(j))
                  .toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (actual != null)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          nombreJornada(actual),
                          style: tema.textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          cerradas.contains(actual)
                              ? 'Esta noche ya está cerrada.'
                              : 'Al terminar la noche, cuenta lo que quedó y '
                                  'registra el dinero recaudado. La app '
                                  'calcula lo vendido y la diferencia.',
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: pendientes.isEmpty
                                ? null
                                : () => context.go('/cierre/nuevo'),
                            icon: const Icon(Icons.nightlife_outlined),
                            label: const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Text('Cerrar la noche'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 24),
              Text('Cierres anteriores', style: tema.textTheme.titleMedium),
              const SizedBox(height: 8),
              if (lista.isEmpty)
                const Text('Todavía no hay cierres.')
              else
                for (final resumen in lista)
                  _FilaCierre(resumen: resumen, esAdmin: esAdmin),
            ],
          );
        },
      ),
    );
  }
}

class _FilaCierre extends StatelessWidget {
  const _FilaCierre({required this.resumen, required this.esAdmin});

  final CierreResumen resumen;
  final bool esAdmin;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cierre = resumen.cierre;
    final detalle = [
      '${cierre.unidadesVendidas} und vendidas',
      if (esAdmin) formatoPesos(cierre.ventasEsperadas),
      if (resumen.usuario != null) resumen.usuario!,
      if (cierre.anulado) 'ANULADO',
    ];

    return Card(
      child: ListTile(
        onTap: () => context.go('/cierre/${cierre.id}'),
        leading: Icon(
          Icons.nightlife_outlined,
          color: cierre.anulado ? tema.disabledColor : tema.colorScheme.primary,
        ),
        title: Text(
          formatoFechaCorta(cierre.jornada),
          style: cierre.anulado
              ? TextStyle(
                  color: tema.disabledColor,
                  decoration: TextDecoration.lineThrough,
                )
              : null,
        ),
        subtitle: Text(detalle.join(' · ')),
        trailing: esAdmin && !cierre.anulado
            ? InsigniaCaja(diferencia: cierre.diferencia)
            : const Icon(Icons.chevron_right),
      ),
    );
  }
}

