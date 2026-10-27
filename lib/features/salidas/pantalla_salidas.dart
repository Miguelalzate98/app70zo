import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/formato.dart';
import '../acceso/acceso_providers.dart';
import '../inventario/tipo_movimiento.dart';
import 'salidas_providers.dart';
import 'salidas_repository.dart';
import 'widgets_salidas.dart';

/// Historial de salidas sin venta, agrupado por noche.
class PantallaSalidas extends ConsumerStatefulWidget {
  const PantallaSalidas({super.key});

  @override
  ConsumerState<PantallaSalidas> createState() => _PantallaSalidasState();
}

class _PantallaSalidasState extends ConsumerState<PantallaSalidas> {
  TipoMovimiento? _filtro;

  @override
  Widget build(BuildContext context) {
    final salidas = ref.watch(salidasProvider);
    final esAdmin = ref.watch(esAdminProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Salidas sin venta')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/inventario/salidas/nueva'),
        icon: const Icon(Icons.outbox_outlined),
        label: const Text('Registrar salida'),
      ),
      body: salidas.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('No se pudo cargar: $error')),
        data: (lista) {
          final filtradas = _filtro == null
              ? lista
              : lista.where((s) => s.tipo == _filtro).toList();

          // Agrupar por noche conservando el orden (más reciente primero).
          final grupos = <DateTime, List<SalidaResumen>>{};
          for (final resumen in filtradas) {
            grupos.putIfAbsent(resumen.salida.jornada, () => []).add(resumen);
          }

          return ListView(
            padding: const EdgeInsets.only(bottom: 96),
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Row(
                  children: [
                    _chip('Todas', null),
                    for (final tipo in TipoMovimiento.salidas)
                      _chip(tipo.etiqueta, tipo),
                  ],
                ),
              ),
              if (filtradas.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Text(
                    'No hay salidas registradas. Cada cortesía, botella rota '
                    'o consumo del personal se registra aquí para que el '
                    'cierre de la noche cuadre.',
                    textAlign: TextAlign.center,
                  ),
                ),
              for (final grupo in grupos.entries) ...[
                _EncabezadoNoche(
                  jornada: grupo.key,
                  totales: TotalesSalidas.de(grupo.value.map((r) => r.salida)),
                  esAdmin: esAdmin,
                ),
                for (final resumen in grupo.value)
                  _FilaSalida(resumen: resumen, esAdmin: esAdmin),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _chip(String texto, TipoMovimiento? tipo) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(texto),
        selected: _filtro == tipo,
        onSelected: (_) => setState(() => _filtro = tipo),
      ),
    );
  }
}

class _EncabezadoNoche extends StatelessWidget {
  const _EncabezadoNoche({
    required this.jornada,
    required this.totales,
    required this.esAdmin,
  });

  final DateTime jornada;
  final TotalesSalidas totales;
  final bool esAdmin;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final partes = [
      '${totales.unidades} und',
      if (esAdmin) 'costo ${formatoPesos(totales.valorCosto)}',
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              formatoFechaCorta(jornada).toUpperCase(),
              style: tema.textTheme.labelLarge?.copyWith(
                color: tema.colorScheme.primary,
                letterSpacing: 1.2,
              ),
            ),
          ),
          Text(
            partes.join(' · '),
            style: tema.textTheme.labelMedium
                ?.copyWith(color: tema.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _FilaSalida extends StatelessWidget {
  const _FilaSalida({required this.resumen, required this.esAdmin});

  final SalidaResumen resumen;
  final bool esAdmin;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final salida = resumen.salida;
    final titulo = salida.responsable == null
        ? resumen.tipo.etiqueta
        : '${resumen.tipo.etiqueta} · ${salida.responsable}';
    final detalle = [
      '${salida.unidades} und',
      salida.motivo,
      if (resumen.usuario != null) resumen.usuario!,
      if (salida.anulada) 'ANULADA',
    ];

    return ListTile(
      onTap: () => context.go('/inventario/salidas/${salida.id}'),
      leading: Icon(
        iconoSalida(resumen.tipo),
        color: salida.anulada ? tema.disabledColor : tema.colorScheme.primary,
      ),
      title: Text(titulo),
      subtitle: Text(
        detalle.join(' · '),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: esAdmin
          ? Text(
              formatoPesos(salida.valorCosto),
              style: TextStyle(
                color: salida.anulada ? tema.disabledColor : null,
                decoration:
                    salida.anulada ? TextDecoration.lineThrough : null,
              ),
            )
          : null,
    );
  }
}
