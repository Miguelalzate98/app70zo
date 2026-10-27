import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/database.dart';
import '../../core/utils/formato.dart';
import '../cierre/calculos_cierre.dart';
import '../cierre/cierre_providers.dart';
import '../cierre/widgets_cierre.dart';
import '../inventario/widgets_inventario.dart';
import 'resumen_noches.dart';

/// Estado de la noche en curso y botones para lo que más se usa.
class AccesosRapidos extends ConsumerWidget {
  const AccesosRapidos({
    super.key,
    required this.jornada,
    required this.esAdmin,
  });

  final DateTime jornada;
  final bool esAdmin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final cierres = ref.watch(cierresProvider).value ?? const [];
    final cerrada = cierres.any(
      (r) => !r.cierre.anulado && r.cierre.jornada == jornada,
    );

    final acciones = <(IconData, String, String)>[
      (Icons.outbox_outlined, 'Salida', '/inventario/salidas/nueva'),
      if (esAdmin)
        (Icons.add_shopping_cart, 'Compra', '/inventario/compras/nueva'),
      if (esAdmin)
        (Icons.fact_check_outlined, 'Conteo', '/inventario/conteo'),
      if (!cerrada)
        (Icons.nightlife_outlined, 'Cerrar noche', '/cierre/nuevo'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              cerrada ? Icons.lock_outline : Icons.circle,
              size: cerrada ? 18 : 12,
              color: cerrada
                  ? tema.colorScheme.onSurfaceVariant
                  : const Color(0xFF4ADE80),
            ),
            const SizedBox(width: 8),
            Text(
              cerrada ? 'Esta noche ya está cerrada' : 'Noche en curso',
              style: tema.textTheme.labelLarge,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            for (final (icono, texto, ruta) in acciones)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: _BotonAccion(
                    icono: icono,
                    texto: texto,
                    onTap: () => context.go(ruta),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _BotonAccion extends StatelessWidget {
  const _BotonAccion({
    required this.icono,
    required this.texto,
    required this.onTap,
  });

  final IconData icono;
  final String texto;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Material(
      color: tema.colorScheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(
            children: [
              Icon(icono, color: tema.colorScheme.primary),
              const SizedBox(height: 6),
              Text(
                texto,
                textAlign: TextAlign.center,
                style: tema.textTheme.labelMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Resumen de la última noche cerrada.
class UltimaNoche extends ConsumerWidget {
  const UltimaNoche({super.key, required this.esAdmin});

  final bool esAdmin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final cierres = ref.watch(cierresProvider).value ?? const [];
    final ultimas = ultimasNoches(cierres.map((r) => r.cierre), cantidad: 1);

    if (ultimas.isEmpty) {
      return Card(
        child: ListTile(
          leading: Icon(
            Icons.nightlife_outlined,
            color: tema.colorScheme.primary,
          ),
          title: const Text('Todavía no hay noches cerradas'),
          subtitle: const Text(
            'Al cerrar la primera noche verás aquí lo vendido y el cuadre.',
          ),
        ),
      );
    }

    final cierre = ultimas.first;
    final ganancia = cierre.ventasEsperadas - cierre.costoVendido;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.go('/cierre/${cierre.id}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Última noche · ${formatoFechaCorta(cierre.jornada)}',
                      style: tema.textTheme.titleMedium,
                    ),
                  ),
                  if (esAdmin) InsigniaCaja(diferencia: cierre.diferencia),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 32,
                runSpacing: 12,
                children: [
                  Cifra(
                    valor: separarMiles(cierre.unidadesVendidas),
                    etiqueta: 'Unidades vendidas',
                  ),
                  if (esAdmin) ...[
                    Cifra(
                      valor: formatoPesos(cierre.ventasEsperadas),
                      etiqueta: 'Ventas',
                    ),
                    Cifra(
                      valor: formatoPesos(cierre.recaudado),
                      etiqueta: 'Recaudado',
                    ),
                    Cifra(
                      valor: formatoPesos(ganancia),
                      etiqueta: 'Ganancia bruta',
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Últimas 7 noches cerradas: ventas por noche y faltantes. Solo admin.
class SemanaNoches extends ConsumerWidget {
  const SemanaNoches({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final cierres = ref.watch(cierresProvider).value ?? const [];
    final noches = ultimasNoches(cierres.map((r) => r.cierre));
    if (noches.length < 2) return const SizedBox.shrink();

    final resumen = resumirNoches(noches);
    final enOrden = noches.reversed.toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Últimas ${resumen.noches} noches',
                    style: tema.textTheme.titleMedium,
                  ),
                ),
                TextButton(
                  onPressed: () => context.go('/mas/reportes'),
                  child: const Text('Ver reportes'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _Barras(noches: enOrden),
            const SizedBox(height: 16),
            Wrap(
              spacing: 32,
              runSpacing: 12,
              children: [
                Cifra(
                  valor: formatoPesos(resumen.ventas),
                  etiqueta: 'Ventas',
                ),
                Cifra(
                  valor: formatoPesos(resumen.promedioVentas),
                  etiqueta: 'Promedio por noche',
                ),
                Cifra(
                  valor: formatoPesos(resumen.ganancia),
                  etiqueta: 'Ganancia bruta',
                ),
                Cifra(
                  valor: resumen.faltanteTotal == 0
                      ? r'$0'
                      : formatoPesos(resumen.faltanteTotal),
                  etiqueta: resumen.nochesConFaltante == 0
                      ? 'Sin faltantes'
                      : 'Faltantes en ${resumen.nochesConFaltante} '
                          '${resumen.nochesConFaltante == 1 ? 'noche' : 'noches'}',
                  color: resumen.faltanteTotal > 0
                      ? colorCaja(context, EstadoCaja.faltante)
                      : null,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Barras simples con las ventas de cada noche. Un punto rojo marca las
/// noches con faltante.
class _Barras extends StatelessWidget {
  const _Barras({required this.noches});

  final List<Cierre> noches;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final maximo = noches.fold<int>(
      1,
      (m, c) => c.ventasEsperadas > m ? c.ventasEsperadas : m,
    );
    const alto = 120.0;

    return SizedBox(
      height: alto + 40,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final cierre in noches)
            Expanded(
              child: InkWell(
                onTap: () => context.go('/cierre/${cierre.id}'),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      SizedBox(
                        height: 10,
                        child: cierre.diferencia < 0
                            ? Icon(
                                Icons.circle,
                                size: 8,
                                color: colorCaja(context, EstadoCaja.faltante),
                              )
                            : null,
                      ),
                      Container(
                        height: (cierre.ventasEsperadas / maximo * alto)
                            .clamp(2.0, alto),
                        decoration: BoxDecoration(
                          color: tema.colorScheme.primary,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(4),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _diaCorto(cierre.jornada),
                        style: tema.textTheme.labelSmall,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// "vie 23"
  String _diaCorto(DateTime jornada) {
    final texto = formatoFechaCorta(jornada);
    final partes = texto.split(' ');
    return partes.length >= 2 ? '${partes[0]} ${partes[1]}' : texto;
  }
}

