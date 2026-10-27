import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Estructura principal: barra de navegación abajo en el celular y menú
/// lateral en pantallas anchas (tablet o computador).
class EsqueletoApp extends StatelessWidget {
  const EsqueletoApp({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const _destinos = <(IconData, IconData, String)>[
    (Icons.home_outlined, Icons.home, 'Inicio'),
    (Icons.inventory_2_outlined, Icons.inventory_2, 'Inventario'),
    (Icons.nightlife_outlined, Icons.nightlife, 'Cierre'),
    (Icons.more_horiz, Icons.more_horiz, 'Más'),
  ];

  void _ir(int indice) {
    navigationShell.goBranch(
      indice,
      initialLocation: indice == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final esAncha = MediaQuery.sizeOf(context).width >= 800;

    if (esAncha) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: _ir,
              labelType: NavigationRailLabelType.all,
              destinations: [
                for (final (icono, iconoActivo, texto) in _destinos)
                  NavigationRailDestination(
                    icon: Icon(icono),
                    selectedIcon: Icon(iconoActivo),
                    label: Text(texto),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: navigationShell),
          ],
        ),
      );
    }

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _ir,
        destinations: [
          for (final (icono, iconoActivo, texto) in _destinos)
            NavigationDestination(
              icon: Icon(icono),
              selectedIcon: Icon(iconoActivo),
              label: texto,
            ),
        ],
      ),
    );
  }
}
