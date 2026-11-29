import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/avisos.dart';
import '../../core/widgets/dialogos.dart';
import '../../core/widgets/adaptable.dart';
import 'inventario_providers.dart';

class PantallaCategorias extends ConsumerWidget {
  const PantallaCategorias({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categorias = ref.watch(categoriasProvider);
    final repositorio = ref.read(categoriasRepositoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Categorías')),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Categoría'),
        onPressed: () async {
          final nombre = await pedirTexto(
            context,
            titulo: 'Nueva categoría',
            etiqueta: 'Nombre',
            largoMaximo: 40,
          );
          if (nombre == null || !context.mounted) return;
          await ejecutarConAviso(
            context,
            () => repositorio.crear(nombre),
            mensajeExito: 'Categoría agregada',
          );
        },
      ),
      body: categorias.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('No se pudo cargar: $error')),
        data: (lista) => ListaPorSecciones(
          padding: const EdgeInsets.only(bottom: 96),
          secciones: [
            Seccion.ancha([
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Toca una categoría para cambiarle el nombre. Las '
                  'desactivadas no aparecen al crear productos.',
                ),
              ),
            ]),
            Seccion.rejilla([
              for (final categoria in lista)
                ListTile(
                  title: Text(categoria.nombre),
                  subtitle: categoria.activo ? null : const Text('Desactivada'),
                  onTap: () async {
                    final nombre = await pedirTexto(
                      context,
                      titulo: 'Renombrar categoría',
                      inicial: categoria.nombre,
                      etiqueta: 'Nombre',
                      largoMaximo: 40,
                    );
                    if (nombre == null || !context.mounted) return;
                    await ejecutarConAviso(
                      context,
                      () => repositorio.renombrar(categoria, nombre),
                      mensajeExito: 'Categoría actualizada',
                    );
                  },
                  trailing: Switch(
                    value: categoria.activo,
                    onChanged: (activo) => ejecutarConAviso(
                      context,
                      () => repositorio.cambiarActivo(categoria, activo),
                    ),
                  ),
                ),
            ]),
          ],
        ),
      ),
    );
  }
}
