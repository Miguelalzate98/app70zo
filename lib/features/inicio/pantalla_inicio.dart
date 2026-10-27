import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/utils/formato.dart';
import '../../core/utils/jornada.dart';
import '../acceso/acceso_providers.dart';
import '../ajustes/ajustes_providers.dart';
import '../bitacora/fila_bitacora.dart';
import '../inventario/calculos.dart';
import '../inventario/inventario_providers.dart';
import '../inventario/widgets_inventario.dart';
import '../salidas/salidas_providers.dart';
import '../salidas/salidas_repository.dart';
import 'tarjetas_noche.dart';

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
              AccesosRapidos(jornada: jornada, esAdmin: esAdmin),
              const SizedBox(height: 20),
              UltimaNoche(esAdmin: esAdmin),
              if (esAdmin) const SemanaNoches(),
              const SizedBox(height: 8),
              _ResumenInventario(esAdmin: esAdmin),
              const SizedBox(height: 8),
              _SalidasDeLaNoche(jornada: jornada, esAdmin: esAdmin),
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

class _ResumenInventario extends ConsumerWidget {
  const _ResumenInventario({required this.esAdmin});

  final bool esAdmin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final productos = ref.watch(productosConStockProvider);

    return productos.when(
      loading: () => const LinearProgressIndicator(),
      error: (error, _) => Text('No se pudo cargar el inventario: $error'),
      data: (lista) {
        final activos = lista.where((item) => item.producto.activo).toList();

        if (activos.isEmpty) {
          return Card(
            child: ListTile(
              leading: Icon(
                Icons.liquor_outlined,
                color: tema.colorScheme.primary,
              ),
              title: const Text('Todavía no hay productos'),
              subtitle: Text(
                esAdmin
                    ? 'Crea los licores y bebidas en Inventario.'
                    : 'El administrador debe crearlos.',
              ),
              trailing: esAdmin ? const Icon(Icons.chevron_right) : null,
              onTap: esAdmin ? () => context.go('/inventario') : null,
            ),
          );
        }

        final unidades = activos.fold<int>(
          0,
          (total, item) => total + (item.stock > 0 ? item.stock : 0),
        );
        final valor = activos.fold<int>(
          0,
          (total, item) => total + item.valorCosto,
        );
        final alertas = activos
            .where(
              (item) =>
                  !item.sinConteoInicial && item.estado != EstadoStock.normal,
            )
            .toList()
          ..sort((a, b) => a.stock.compareTo(b.stock));
        final sinConteo = activos.where((item) => item.sinConteoInicial).length;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Wrap(
                  spacing: 32,
                  runSpacing: 16,
                  children: [
                    Cifra(
                      valor: '${activos.length}',
                      etiqueta: 'Productos',
                    ),
                    Cifra(
                      valor: separarMiles(unidades),
                      etiqueta: 'Unidades en stock',
                    ),
                    Cifra(
                      valor: '${alertas.length}',
                      etiqueta: 'Por agotarse o agotados',
                      color: alertas.isEmpty
                          ? null
                          : colorEstado(context, EstadoStock.bajo),
                    ),
                    if (esAdmin)
                      Cifra(
                        valor: formatoPesos(valor),
                        etiqueta: 'Valor del inventario (costo)',
                      ),
                  ],
                ),
              ),
            ),
            if (sinConteo > 0)
              Card(
                child: ListTile(
                  leading: Icon(
                    Icons.fact_check_outlined,
                    color: tema.colorScheme.primary,
                  ),
                  title: Text(
                    sinConteo == 1
                        ? '1 producto sin conteo inicial'
                        : '$sinConteo productos sin conteo inicial',
                  ),
                  trailing:
                      esAdmin ? const Icon(Icons.chevron_right) : null,
                  onTap: esAdmin
                      ? () => context.go('/inventario/conteo')
                      : null,
                ),
              ),
            if (alertas.isNotEmpty) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Hay que comprar',
                      style: tema.textTheme.titleMedium,
                    ),
                  ),
                  if (esAdmin)
                    TextButton(
                      onPressed: () => context.go('/inventario/pedido'),
                      child: const Text('Pedido sugerido'),
                    ),
                ],
              ),
              for (final item in alertas.take(6))
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  onTap: () =>
                      context.go('/inventario/producto/${item.producto.id}'),
                  title: Text(item.producto.nombre),
                  subtitle: item.producto.presentacion.isEmpty
                      ? null
                      : Text(item.producto.presentacion),
                  trailing: Text(
                    '${item.stock} / mín ${item.producto.stockMinimo}',
                    style: TextStyle(color: colorEstado(context, item.estado)),
                  ),
                ),
            ],
          ],
        );
      },
    );
  }
}

class _SalidasDeLaNoche extends ConsumerWidget {
  const _SalidasDeLaNoche({required this.jornada, required this.esAdmin});

  final DateTime jornada;
  final bool esAdmin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final salidas = ref.watch(salidasProvider).value ?? const [];
    final totales = TotalesSalidas.de(
      salidas.where((r) => r.salida.jornada == jornada).map((r) => r.salida),
    );

    return Card(
      child: ListTile(
        leading: Icon(Icons.outbox_outlined, color: tema.colorScheme.primary),
        title: Text(
          totales.cantidad == 0
              ? 'Sin salidas esta noche'
              : 'Salidas esta noche: ${totales.unidades} und',
        ),
        subtitle: Text(
          totales.cantidad == 0
              ? 'Cortesías, roturas y consumo del personal'
              : [
                  '${totales.cantidad} registros',
                  if (esAdmin) 'costo ${formatoPesos(totales.valorCosto)}',
                ].join(' · '),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.go('/inventario/salidas'),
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
