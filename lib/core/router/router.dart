import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/ajustes/pantalla_ajustes.dart';
import '../../features/bitacora/pantalla_bitacora.dart';
import '../../features/inicio/pantalla_inicio.dart';
import '../../features/mas/pantalla_mas.dart';
import '../widgets/pantalla_proxima.dart';
import 'esqueleto_app.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/inicio',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            EsqueletoApp(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/inicio',
                builder: (context, state) => const PantallaInicio(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/inventario',
                builder: (context, state) => const PantallaProxima(
                  titulo: 'Inventario',
                  icono: Icons.inventory_2_outlined,
                  mensaje: 'Aquí estarán los productos, las compras y las '
                      'salidas sin venta (módulos 3, 4 y 5).',
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/cierre',
                builder: (context, state) => const PantallaProxima(
                  titulo: 'Cierre de la noche',
                  icono: Icons.nightlife_outlined,
                  mensaje: 'Aquí se hará el conteo al cerrar, el cálculo de '
                      'lo vendido y el cuadre de caja (módulo 6).',
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/mas',
                builder: (context, state) => const PantallaMas(),
                routes: [
                  GoRoute(
                    path: 'ajustes',
                    builder: (context, state) => const PantallaAjustes(),
                  ),
                  GoRoute(
                    path: 'bitacora',
                    builder: (context, state) => const PantallaBitacora(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
