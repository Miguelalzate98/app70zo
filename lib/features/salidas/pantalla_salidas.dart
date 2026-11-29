import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/utils/formato.dart';
import '../../core/widgets/adaptable.dart';
import '../acceso/acceso_providers.dart';
import '../inventario/tipo_movimiento.dart';
import 'salidas_providers.dart';
import 'salidas_repository.dart';
import 'widgets_salidas.dart';

/// Color de cada tipo de salida (los mismos de "Registrar salida").
Color _colorTipo(TipoMovimiento tipo) => switch (tipo) {
  TipoMovimiento.cortesia => const Color(0xFFB388FF),
  TipoMovimiento.rotura => const Color(0xFFFF8A65),
  TipoMovimiento.consumoPersonal => const Color(0xFF4FC3F7),
  TipoMovimiento.vencido => const Color(0xFFFFD54F),
  _ => const Color(0xFFFFB020),
};

/// Salidas registradas (cortesías, roturas...), agrupadas por noche.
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
      appBar: AppBar(title: const Text('Salidas registradas')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/inventario/salidas/nueva'),
        icon: const Icon(Icons.outbox_outlined),
        label: const Text('Registrar salida'),
      ),
      body: salidas.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('No se pudo cargar: $error')),
        data: (lista) {
          // Resumen del mes por tipo (sin anuladas).
          final ahora = DateTime.now();
          final delMes = lista.where(
                (r) =>
            !r.salida.anulada &&
                r.salida.fecha.year == ahora.year &&
                r.salida.fecha.month == ahora.month,
          );
          final unidadesPorTipo = <TipoMovimiento, int>{
            for (final tipo in TipoMovimiento.salidas)
              tipo: delMes
                  .where((r) => r.tipo == tipo)
                  .fold<int>(0, (s, r) => s + r.salida.unidades),
          };
          final costoMes =
          delMes.fold<int>(0, (s, r) => s + r.salida.valorCosto);

          final filtradas = _filtro == null
              ? lista
              : lista.where((s) => s.tipo == _filtro).toList();

          // Agrupar por noche conservando el orden (más reciente primero).
          final grupos = <DateTime, List<SalidaResumen>>{};
          for (final resumen in filtradas) {
            grupos.putIfAbsent(resumen.salida.jornada, () => []).add(resumen);
          }

          return ListaPorSecciones(
            padding: const EdgeInsets.only(bottom: 100),
            secciones: [
              Seccion.ancha([
                // Tarjetas por tipo: tocarlas filtra la lista.
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Row(
                    children: [
                      for (final tipo in TipoMovimiento.salidas)
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: tipo == TipoMovimiento.salidas.last ? 0 : 8,
                            ),
                            child: _TarjetaTipo(
                              tipo: tipo,
                              unidades: unidadesPorTipo[tipo] ?? 0,
                              seleccionado: _filtro == tipo,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                setState(
                                      () => _filtro = _filtro == tipo ? null : tipo,
                                );
                              },
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: Text(
                    [
                      'Unidades de este mes',
                      if (esAdmin) 'costo ${formatoPesos(costoMes)}',
                      if (_filtro != null) 'toca de nuevo para ver todas',
                    ].join(' · '),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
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
              ]),
              Seccion.rejilla([
                for (final grupo in grupos.entries)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _EncabezadoNoche(
                        jornada: grupo.key,
                        totales:
                            TotalesSalidas.de(grupo.value.map((r) => r.salida)),
                        esAdmin: esAdmin,
                      ),
                      for (final resumen in grupo.value)
                        _TarjetaSalida(resumen: resumen, esAdmin: esAdmin),
                    ],
                  ),
              ]),
            ],
          );
        },
      ),
    );
  }
}

class _TarjetaTipo extends StatelessWidget {
  const _TarjetaTipo({
    required this.tipo,
    required this.unidades,
    required this.seleccionado,
    required this.onTap,
  });

  final TipoMovimiento tipo;
  final int unidades;
  final bool seleccionado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final color = _colorTipo(tipo);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: seleccionado
            ? color.withValues(alpha: 0.25)
            : tema.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: seleccionado ? color : Colors.transparent,
          width: 2,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
            child: Column(
              children: [
                Icon(iconoSalida(tipo), color: color),
                const SizedBox(height: 4),
                Text(
                  '$unidades',
                  style: tema.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                Text(
                  tipo.etiqueta,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tema.textTheme.labelSmall,
                ),
              ],
            ),
          ),
        ),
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
      if (esAdmin) formatoPesos(totales.valorCosto),
    ];
    final texto = DateFormat("EEEE d 'de' MMMM", 'es').format(jornada);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Noche del $texto',
              style: tema.textTheme.labelLarge?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            partes.join(' · '),
            style: tema.textTheme.labelMedium?.copyWith(
              color: tema.colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _TarjetaSalida extends StatelessWidget {
  const _TarjetaSalida({required this.resumen, required this.esAdmin});

  final SalidaResumen resumen;
  final bool esAdmin;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final salida = resumen.salida;
    final color =
    salida.anulada ? tema.disabledColor : _colorTipo(resumen.tipo);
    final titulo = salida.responsable == null
        ? resumen.tipo.etiqueta
        : '${resumen.tipo.etiqueta} · ${salida.responsable}';
    final detalle = [
      DateFormat('h:mm a', 'es').format(salida.fecha),
      salida.motivo,
      if (resumen.usuario != null) resumen.usuario!,
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Material(
        color: tema.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => context.go('/inventario/salidas/${salida.id}'),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(iconoSalida(resumen.tipo), color: color),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        titulo,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tema.textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        detalle.join(' · '),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: tema.textTheme.bodySmall?.copyWith(
                          color: tema.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      if (salida.anulada)
                        Text(
                          'ANULADA',
                          style: TextStyle(
                            color: tema.colorScheme.error,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${salida.unidades} und',
                      style: tema.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        decoration:
                        salida.anulada ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    if (esAdmin)
                      Text(
                        formatoPesos(salida.valorCosto),
                        style: tema.textTheme.bodySmall?.copyWith(
                          color: tema.colorScheme.onSurfaceVariant,
                          decoration: salida.anulada
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}