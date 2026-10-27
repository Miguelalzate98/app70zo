import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import 'fila_bitacora.dart';

class PantallaBitacora extends ConsumerWidget {
  const PantallaBitacora({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final registros = ref.watch(bitacoraRecienteProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Bitácora')),
      body: registros.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) =>
            Center(child: Text('No se pudo cargar la bitácora: $error')),
        data: (lista) {
          if (lista.isEmpty) {
            return const Center(child: Text('Todavía no hay actividad.'));
          }
          return ListView.separated(
            itemCount: lista.length,
            separatorBuilder: (context, indice) => const Divider(height: 1),
            itemBuilder: (context, indice) =>
                FilaBitacora(registro: lista[indice]),
          );
        },
      ),
    );
  }
}
