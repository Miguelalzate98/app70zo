import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/acceso/acceso_providers.dart';
import '../../features/ajustes/ajustes_providers.dart';
import '../../features/avisos/servicio_avisos.dart';
import '../../features/cierre/calculos_cierre.dart';
import '../../features/cierre/cierre_providers.dart';
import '../../features/cuenta/cuenta_providers.dart';
import '../../features/inventario/calculos.dart';
import '../../features/inventario/inventario_providers.dart';
import '../providers.dart';
import '../theme/tema.dart';
import '../utils/jornada.dart';

/// Estructura principal de la app.
///
/// Celular: barra inferior con un botón central "+" para registrar rápido.
/// Tablet o computador: menú lateral con el mismo botón arriba.
class EsqueletoApp extends ConsumerWidget {
  const EsqueletoApp({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _ir(int rama) {
    HapticFeedback.selectionClick();
    navigationShell.goBranch(
      rama,
      initialLocation: rama == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final esAdmin = ref.watch(esAdminProvider);

    // Productos por agotarse o agotados (número rojo en Inventario).
    final alertas = ref
            .watch(productosConStockProvider)
            .value
            ?.where(
              (item) =>
                  item.producto.activo &&
                  !item.sinConteoInicial &&
                  item.estado != EstadoStock.normal,
            )
            .length ??
        0;

    // ¿La noche actual ya se cerró? (punto en Cierre si sigue abierta).
    final configuracion = ref.watch(configuracionProvider).value;
    final ahora = ref.watch(ahoraProvider).value ?? DateTime.now();
    final cierres = ref.watch(cierresProvider).value ?? const [];
    final jornada = configuracion == null
        ? null
        : fechaDeJornada(ahora, horaCorte: configuracion.horaCorteJornada);
    final cerradas = {
      for (final r in cierres)
        if (!r.cierre.anulado) r.cierre.jornada,
    };
    final dias = ref.watch(preferenciasAvisosProvider).value?.dias;
    final nocheCerrada = jornada != null &&
        nocheParaCerrar(
              ahora: ahora,
              actual: jornada,
              cerradas: cerradas,
              dias: dias,
            ) ==
            null;
    // Noches anteriores que quedaron sin cerrar (también ponen el punto).
    final hayAtrasadas = jornada != null &&
        nochesAtrasadas(actual: jornada, cerradas: cerradas, dias: dias)
            .isNotEmpty;
    // Una noche quedó cerrada dos veces (desde dos dispositivos).
    final hayRepetidas = nochesRepetidas([
      for (final r in cierres)
        if (!r.cierre.anulado) r.cierre.jornada,
    ]).isNotEmpty;

    // Algo no se pudo guardar en Google Drive (punto en Más).
    final alertaMas = ref.watch(nubeProvider).error != null;

    final destinos = [
      const _Destino(Icons.home_outlined, Icons.home_rounded, 'Inicio'),
      _Destino(
        Icons.inventory_2_outlined,
        Icons.inventory_2_rounded,
        'Inventario',
        insignia: alertas > 0 ? '$alertas' : null,
      ),
      _Destino(
        Icons.nightlife_outlined,
        Icons.nightlife,
        'Cierre',
        punto: !nocheCerrada || hayAtrasadas || hayRepetidas,
      ),
      _Destino(Icons.more_horiz, Icons.more_horiz, 'Más', punto: alertaMas),
    ];

    void abrirAcciones() {
      HapticFeedback.mediumImpact();
      mostrarAccionesRapidas(
        context,
        esAdmin: esAdmin,
        nocheCerrada: nocheCerrada && !hayAtrasadas,
      );
    }

    final esAncha = MediaQuery.sizeOf(context).width >= 800;
    if (esAncha) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: _ir,
              labelType: NavigationRailLabelType.all,
              leading: Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: FloatingActionButton(
                  onPressed: abrirAcciones,
                  tooltip: 'Registrar',
                  child: const Icon(Icons.add),
                ),
              ),
              destinations: [
                for (final d in destinos)
                  NavigationRailDestination(
                    icon: d.icono(seleccionado: false),
                    selectedIcon: d.icono(seleccionado: true),
                    label: Text(d.texto),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            // En tableta el contenido queda centrado y con un ancho cómodo
            // de leer, en vez de estirarse de lado a lado.
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 860),
                  child: SizedBox.expand(child: navigationShell),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: _BarraInferior(
        destinos: destinos,
        seleccionado: navigationShell.currentIndex,
        onDestino: _ir,
        onCentral: abrirAcciones,
      ),
    );
  }
}

class _Destino {
  const _Destino(
    this.iconoNormal,
    this.iconoActivo,
    this.texto, {
    this.insignia,
    this.punto = false,
  });

  final IconData iconoNormal;
  final IconData iconoActivo;
  final String texto;

  /// Número rojo sobre el ícono (por ejemplo, productos por agotarse).
  final String? insignia;

  /// Punto pequeño sobre el ícono (algo pendiente).
  final bool punto;

  Widget icono({required bool seleccionado}) {
    final base = Icon(seleccionado ? iconoActivo : iconoNormal);
    if (insignia != null) {
      return Badge(label: Text(insignia!), child: base);
    }
    if (punto) return Badge(smallSize: 8, child: base);
    return base;
  }
}

// ---------------------------------------------------------------------------
// Barra inferior
// ---------------------------------------------------------------------------

class _BarraInferior extends StatelessWidget {
  const _BarraInferior({
    required this.destinos,
    required this.seleccionado,
    required this.onDestino,
    required this.onCentral,
  });

  final List<_Destino> destinos;
  final int seleccionado;
  final ValueChanged<int> onDestino;
  final VoidCallback onCentral;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    Widget item(int rama) => Expanded(
          child: _ItemBarra(
            destino: destinos[rama],
            seleccionado: seleccionado == rama,
            onTap: () => onDestino(rama),
          ),
        );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: tema.colorScheme.surfaceContainer,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(Radios70zo.grande),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 72,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              item(0),
              item(1),
              Expanded(child: _BotonCentral(onTap: onCentral)),
              item(2),
              item(3),
            ],
          ),
        ),
      ),
    );
  }
}

class _ItemBarra extends StatelessWidget {
  const _ItemBarra({
    required this.destino,
    required this.seleccionado,
    required this.onTap,
  });

  final _Destino destino;
  final bool seleccionado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final color = seleccionado
        ? tema.colorScheme.primary
        : tema.colorScheme.onSurfaceVariant;

    return InkResponse(
      onTap: onTap,
      radius: 40,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              padding: EdgeInsets.symmetric(
                horizontal: seleccionado ? 18 : 10,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: seleccionado
                    ? tema.colorScheme.primary.withValues(alpha: 0.18)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: IconTheme(
                data: IconThemeData(color: color, size: 24),
                child: destino.icono(seleccionado: seleccionado),
              ),
            ),
            const SizedBox(height: 4),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: tema.textTheme.labelSmall!.copyWith(
                color: color,
                fontWeight: seleccionado ? FontWeight.w700 : FontWeight.w500,
              ),
              child: Text(destino.texto),
            ),
          ],
        ),
      ),
    );
  }
}

/// Botón redondo que sobresale de la barra.
class _BotonCentral extends StatelessWidget {
  const _BotonCentral({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: Transform.translate(
        offset: const Offset(0, -18),
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          elevation: 8,
          shadowColor: Colores70zo.acento.withValues(alpha: 0.6),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: Ink(
              width: 62,
              height: 62,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Colores70zo.acentoClaro, Colores70zo.acento],
                ),
              ),
              child: const Icon(Icons.add, size: 32, color: Colors.black),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Panel de acciones rápidas (botón central)
// ---------------------------------------------------------------------------

class _Accion {
  const _Accion(this.icono, this.titulo, this.detalle, this.ruta, this.color);

  final IconData icono;
  final String titulo;
  final String detalle;
  final String ruta;
  final Color color;
}

Future<void> mostrarAccionesRapidas(
  BuildContext context, {
  required bool esAdmin,
  required bool nocheCerrada,
}) {
  final acciones = [
    if (esAdmin) ...const [
      _Accion(
        Icons.add_shopping_cart,
        'Compra',
        'Llegó mercancía',
        '/inventario/compras/nueva',
        Colores70zo.verde,
      ),
      _Accion(
        Icons.liquor_outlined,
        'Producto',
        'Crear uno nuevo',
        '/inventario/nuevo',
        Colores70zo.acento,
      ),
      _Accion(
        Icons.playlist_add_check,
        'Pedido',
        'Qué comprar',
        '/inventario/pedido',
        Colores70zo.azul,
      ),
    ],
  ];

  final consultas = [
    if (esAdmin) ...const [
      _Accion(
        Icons.insights_rounded,
        'Reportes',
        '',
        '/mas/reportes',
        Colores70zo.acento,
      ),
      _Accion(
        Icons.receipt_long_outlined,
        'Compras realizadas',
        '',
        '/inventario/compras',
        Colores70zo.verde,
      ),
      _Accion(
        Icons.storefront_outlined,
        'Proveedores',
        '',
        '/inventario/proveedores',
        Colores70zo.azul,
      ),
      _Accion(
        Icons.category_outlined,
        'Categorías',
        '',
        '/inventario/categorias',
        Colores70zo.morado,
      ),
    ],
  ];

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (hoja) {
      final tema = Theme.of(hoja);

      void ir(String ruta) {
        HapticFeedback.selectionClick();
        Navigator.of(hoja).pop();
        context.go(ruta);
      }

      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Aparecer(
                orden: 0,
                child: Text(
                  '¿Qué quieres hacer?',
                  style: tema.textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(height: 16),

              // Acción principal: la noche.
              _Aparecer(
                orden: 1,
                child: _TarjetaNoche(
                  cerrada: nocheCerrada,
                  onTap: () => ir(nocheCerrada ? '/cierre' : '/cierre/nuevo'),
                ),
              ),

              if (acciones.isNotEmpty) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    for (var i = 0; i < acciones.length; i++) ...[
                      if (i > 0) const SizedBox(width: 12),
                      Expanded(
                        child: _Aparecer(
                          orden: 2 + i,
                          child: _TarjetaAccion(
                            accion: acciones[i],
                            onTap: () => ir(acciones[i].ruta),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],

              if (consultas.isNotEmpty) ...[
                const SizedBox(height: 24),
                _Aparecer(
                  orden: 5,
                  child: Text(
                    'CONSULTAR',
                    style: tema.textTheme.labelMedium?.copyWith(
                      color: tema.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                for (var i = 0; i < consultas.length; i++)
                  _Aparecer(
                    orden: 6 + i,
                    child: _FilaConsulta(
                      accion: consultas[i],
                      onTap: () => ir(consultas[i].ruta),
                    ),
                  ),
              ],
            ],
          ),
        ),
      );
    },
  );
}

/// Entrada animada: cada pieza aparece un poquito después de la anterior.
class _Aparecer extends StatelessWidget {
  const _Aparecer({required this.orden, required this.child});

  final int orden;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 250 + orden * 60),
      curve: Curves.easeOutCubic,
      child: child,
      builder: (context, valor, hijo) => Opacity(
        opacity: valor,
        child: Transform.translate(
          offset: Offset(0, 24 * (1 - valor)),
          child: hijo,
        ),
      ),
    );
  }
}

/// Se encoge un poco al tocarlo, para que se sienta el toque.
class _Presionable extends StatefulWidget {
  const _Presionable({required this.onTap, required this.child});

  final VoidCallback onTap;
  final Widget child;

  @override
  State<_Presionable> createState() => _PresionableState();
}

class _PresionableState extends State<_Presionable> {
  bool _abajo = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _abajo = true),
      onTapCancel: () => setState(() => _abajo = false),
      onTapUp: (_) => setState(() => _abajo = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _abajo ? 0.95 : 1,
        duration: const Duration(milliseconds: 120),
        child: widget.child,
      ),
    );
  }
}

/// Tarjeta grande: cerrar la noche o ver el cierre.
class _TarjetaNoche extends StatelessWidget {
  const _TarjetaNoche({required this.cerrada, required this.onTap});

  final bool cerrada;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final colores = cerrada
        ? Colores70zo.nocheCerrada
        : Colores70zo.nocheAbierta;

    return _Presionable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Radios70zo.grande),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colores,
          ),
          boxShadow: [
            BoxShadow(
              color: colores.first.withValues(alpha: 0.4),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(Radios70zo.pequeno),
              ),
              child: Icon(
                cerrada ? Icons.check_circle_outline : Icons.nightlife,
                color: Colors.white,
                size: 30,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    cerrada ? 'La noche ya está cerrada' : 'Cerrar la noche',
                    style: tema.textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    cerrada
                        ? 'Toca para ver el cierre y lo vendido'
                        : 'Cuenta lo que quedó y la app calcula lo vendido',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 18),
          ],
        ),
      ),
    );
  }
}

/// Tarjeta cuadrada de color (Compra, Producto, Pedido).
class _TarjetaAccion extends StatelessWidget {
  const _TarjetaAccion({required this.accion, required this.onTap});

  final _Accion accion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return _Presionable(
      onTap: onTap,
      child: Container(
        height: 128,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: accion.color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: accion.color.withValues(alpha: 0.45)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: accion.color.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(Radios70zo.pequeno),
              ),
              child: Icon(accion.icono, color: accion.color),
            ),
            const Spacer(),
            Text(
              accion.titulo,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tema.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            Text(
              accion.detalle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tema.textTheme.bodySmall
                  ?.copyWith(color: tema.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

/// Fila para consultar (Compras realizadas, Proveedores, Categorías).
class _FilaConsulta extends StatelessWidget {
  const _FilaConsulta({required this.accion, required this.onTap});

  final _Accion accion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: _Presionable(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: tema.colorScheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Icon(accion.icono, color: accion.color),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  accion.titulo,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
