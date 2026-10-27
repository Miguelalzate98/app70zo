import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class PantallaMas extends StatelessWidget {
  const PantallaMas({super.key});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Más')),
      body: ListView(
        children: [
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
          const SizedBox(height: 32),
          Center(
            child: Text(
              '70zo · versión 0.1 · Módulo 1: Núcleo',
              style: tema.textTheme.bodySmall
                  ?.copyWith(color: tema.colorScheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}
