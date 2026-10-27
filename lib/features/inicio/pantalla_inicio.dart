import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/utils/jornada.dart';
import '../acceso/acceso_providers.dart';
import '../ajustes/ajustes_providers.dart';
import '../bitacora/fila_bitacora.dart';

class PantallaInicio extends ConsumerWidget {
  const PantallaInicio({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final configuracion = ref.watch(configuracionProvider);
    final ahora = ref.watch(ahoraProvider).value ?? DateTime.now();
    final usuario = ref.watch(sesionProvider);
    final esAdmin = ref.watch(esAdminProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('70zo')),
      body: configuracion.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) =>
            Center(child: Text('No se pudieron cargar los ajustes: $error')),
        data: (c) {
          final jornada = fechaDeJornada(ahora, horaCorte: c.horaCorteJornada);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (usuario != null)
                Text(
                  'Hola, ${usuario.nombre}',
                  style: tema.textTheme.titleMedium?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
              Text(
                c.nombreDiscoteca,
                style: tema.textTheme.headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                nombreJornada(jornada),
                style: tema.textTheme.titleMedium
                    ?.copyWith(color: tema.colorScheme.primary),
              ),
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(
                        Icons.inventory_2_outlined,
                        size: 32,
                        color: tema.colorScheme.primary,
                      ),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Text(
                          'Aquí verás el stock, los productos por agotarse y '
                          'el valor del inventario cuando crees tus '
                          'productos (módulo 3).',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (esAdmin) ...[
                const SizedBox(height: 24),
                Text('Actividad reciente', style: tema.textTheme.titleMedium),
                const SizedBox(height: 8),
                const _ActividadReciente(),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _ActividadReciente extends ConsumerWidget {
  const _ActividadReciente();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actividad = ref.watch(bitacoraRecienteProvider);
    return actividad.when(
      loading: () => const LinearProgressIndicator(),
      error: (error, _) => Text('No se pudo cargar: $error'),
      data: (entradas) => entradas.isEmpty
          ? const Text('Todavía no hay actividad.')
          : Column(
              children: [
                for (final entrada in entradas.take(5))
                  FilaBitacora(entrada: entrada),
              ],
            ),
    );
  }
}
