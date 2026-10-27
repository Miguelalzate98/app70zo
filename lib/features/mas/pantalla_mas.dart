import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../acceso/acceso_providers.dart';
import '../acceso/rol.dart';
import '../sincronizacion/sincronizacion_providers.dart';

class PantallaMas extends ConsumerWidget {
  const PantallaMas({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final usuario = ref.watch(sesionProvider);
    final esAdmin = ref.watch(esAdminProvider);
    final sync = ref.watch(sincronizacionProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Más')),
      body: ListView(
        children: [
          if (usuario != null)
            ListTile(
              leading: CircleAvatar(
                backgroundColor: tema.colorScheme.primary,
                foregroundColor: tema.colorScheme.onPrimary,
                child: Text(usuario.nombre.characters.first.toUpperCase()),
              ),
              title: Text(usuario.nombre),
              subtitle: Text(usuario.rolUsuario.etiqueta),
            ),
          const Divider(),
          if (esAdmin) ...[
            ListTile(
              leading: const Icon(Icons.bar_chart),
              title: const Text('Reportes'),
              subtitle: const Text('Ventas, ganancia, compras y pérdidas'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.go('/mas/reportes'),
            ),
            ListTile(
              leading: Icon(
                sync.vinculado
                    ? (sync.error == null
                        ? Icons.cloud_done_outlined
                        : Icons.cloud_off)
                    : Icons.cloud_outlined,
              ),
              title: const Text('Sincronización'),
              subtitle: Text(
                !sync.vinculado
                    ? 'Usar los mismos datos en varios celulares'
                    : sync.enCurso
                        ? 'Sincronizando...'
                        : sync.error != null
                            ? 'Con problemas: toca para ver'
                            : sync.pendientes > 0
                                ? '${sync.pendientes} cambios por subir'
                                : 'Al día',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.go('/mas/sincronizacion'),
            ),
            ListTile(
              leading: const Icon(Icons.group_outlined),
              title: const Text('Usuarios'),
              subtitle: const Text('Agregar empleados, cambiar PIN y roles'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.go('/mas/usuarios'),
            ),
            ListTile(
              leading: const Icon(Icons.tune),
              title: const Text('Ajustes'),
              subtitle: const Text('Nombre, hora de corte y métodos de pago'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.go('/mas/ajustes'),
            ),
            ListTile(
              leading: const Icon(Icons.history),
              title: const Text('Bitácora'),
              subtitle: const Text('Todo lo que se ha hecho en la app'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.go('/mas/bitacora'),
            ),
            const Divider(),
          ],
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: const Text('Cerrar sesión'),
            subtitle: const Text('Vuelve a la pantalla del PIN'),
            onTap: () => ref.read(sesionProvider.notifier).cerrar(),
          ),
          const SizedBox(height: 32),
          Center(
            child: Text(
              '70zo · versión 0.10 · Módulo 10: Sincronización',
              style: tema.textTheme.bodySmall
                  ?.copyWith(color: tema.colorScheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}
