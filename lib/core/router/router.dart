import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/acceso/acceso_providers.dart';
import '../../features/acceso/pantalla_acceso.dart';
import '../../features/acceso/pantalla_usuarios.dart';
import '../../features/acceso/rol.dart';
import '../../features/ajustes/pantalla_ajustes.dart';
import '../../features/bitacora/pantalla_bitacora.dart';
import '../../features/cierre/pantalla_cierre.dart';
import '../../features/cierre/pantalla_detalle_cierre.dart';
import '../../features/cierre/pantalla_nuevo_cierre.dart';
import '../../features/compras/compras_repository.dart';
import '../../features/compras/pantalla_compras.dart';
import '../../features/compras/pantalla_detalle_compra.dart';
import '../../features/compras/pantalla_nueva_compra.dart';
import '../../features/compras/pantalla_proveedores.dart';
import '../../features/inicio/pantalla_inicio.dart';
import '../../features/inventario/pantalla_categorias.dart';
import '../../features/inventario/pantalla_conteo.dart';
import '../../features/inventario/pantalla_formulario_producto.dart';
import '../../features/inventario/pantalla_inventario.dart';
import '../../features/inventario/pantalla_producto.dart';
import '../../features/mas/pantalla_mas.dart';
import '../../features/pedido/pantalla_pedido.dart';
import '../../features/reportes/pantalla_reportes.dart';
import '../../features/sincronizacion/pantalla_sincronizacion.dart';
import '../../features/salidas/pantalla_detalle_salida.dart';
import '../../features/salidas/pantalla_nueva_salida.dart';
import '../../features/salidas/pantalla_salidas.dart';
import 'esqueleto_app.dart';

/// Rutas que solo puede abrir un administrador.
const _rutasSoloAdmin = [
  '/mas/usuarios',
  '/mas/ajustes',
  '/mas/bitacora',
  '/mas/reportes',
  '/mas/sincronizacion',
  '/inventario/nuevo',
  '/inventario/categorias',
  '/inventario/conteo',
  '/inventario/compras',
  '/inventario/proveedores',
  '/inventario/pedido',
];

bool _esSoloAdmin(String ruta) =>
    _rutasSoloAdmin.any(ruta.startsWith) || ruta.endsWith('/editar');

final routerProvider = Provider<GoRouter>((ref) {
  // Cada vez que cambia la sesión, el router revisa a dónde debe ir.
  final cambioSesion = ValueNotifier<int>(0);
  ref.listen(sesionProvider, (anterior, siguiente) => cambioSesion.value++);
  ref.onDispose(cambioSesion.dispose);

  final router = GoRouter(
    initialLocation: '/inicio',
    refreshListenable: cambioSesion,
    redirect: (context, state) {
      final usuario = ref.read(sesionProvider);
      final ruta = state.matchedLocation;
      final enAcceso = ruta == '/acceso';

      if (usuario == null) return enAcceso ? null : '/acceso';
      if (enAcceso) return '/inicio';

      if (_esSoloAdmin(ruta) && !usuario.esAdmin) return '/inicio';
      return null;
    },
    routes: [
      GoRoute(
        path: '/acceso',
        builder: (context, state) => const PantallaAcceso(),
      ),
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
                builder: (context, state) => const PantallaInventario(),
                routes: [
                  GoRoute(
                    path: 'nuevo',
                    builder: (context, state) =>
                        const PantallaFormularioProducto(),
                  ),
                  GoRoute(
                    path: 'categorias',
                    builder: (context, state) => const PantallaCategorias(),
                  ),
                  GoRoute(
                    path: 'conteo',
                    builder: (context, state) => const PantallaConteo(),
                  ),
                  GoRoute(
                    path: 'salidas',
                    builder: (context, state) => const PantallaSalidas(),
                    routes: [
                      GoRoute(
                        path: 'nueva',
                        builder: (context, state) =>
                            const PantallaNuevaSalida(),
                      ),
                      GoRoute(
                        path: ':salidaId',
                        builder: (context, state) => PantallaDetalleSalida(
                          salidaId: state.pathParameters['salidaId']!,
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'pedido',
                    builder: (context, state) => const PantallaPedido(),
                  ),
                  GoRoute(
                    path: 'proveedores',
                    builder: (context, state) => const PantallaProveedores(),
                  ),
                  GoRoute(
                    path: 'compras',
                    builder: (context, state) => const PantallaCompras(),
                    routes: [
                      GoRoute(
                        path: 'nueva',
                        builder: (context, state) => PantallaNuevaCompra(
                          tipo: TipoCompra.desdeCodigo(
                            state.uri.queryParameters['tipo'] ?? 'compra',
                          ),
                          inicial: state.extra is PedidoInicial
                              ? state.extra! as PedidoInicial
                              : null,
                        ),
                      ),
                      GoRoute(
                        path: ':compraId',
                        builder: (context, state) => PantallaDetalleCompra(
                          compraId: state.pathParameters['compraId']!,
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'producto/:id',
                    builder: (context, state) => PantallaProducto(
                      productoId: state.pathParameters['id']!,
                    ),
                    routes: [
                      GoRoute(
                        path: 'editar',
                        builder: (context, state) =>
                            PantallaFormularioProducto(
                          productoId: state.pathParameters['id'],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/cierre',
                builder: (context, state) => const PantallaCierre(),
                routes: [
                  GoRoute(
                    path: 'nuevo',
                    builder: (context, state) => const PantallaNuevoCierre(),
                  ),
                  GoRoute(
                    path: ':cierreId',
                    builder: (context, state) => PantallaDetalleCierre(
                      cierreId: state.pathParameters['cierreId']!,
                    ),
                  ),
                ],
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
                    path: 'sincronizacion',
                    builder: (context, state) =>
                        const PantallaSincronizacion(),
                  ),
                  GoRoute(
                    path: 'reportes',
                    builder: (context, state) => const PantallaReportes(),
                  ),
                  GoRoute(
                    path: 'usuarios',
                    builder: (context, state) => const PantallaUsuarios(),
                  ),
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
