import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/database.dart';
import '../../core/providers.dart';
import '../../core/theme/tema.dart';
import '../../core/utils/formato.dart';
import '../../core/utils/jornada.dart';
import '../../core/widgets/adaptable.dart';
import '../acceso/acceso_providers.dart';
import '../ajustes/ajustes_providers.dart';
import '../avisos/servicio_avisos.dart';
import 'calculos_cierre.dart';
import 'cierre_providers.dart';
import 'cierres_repository.dart';
import 'widgets_cierre.dart';

const _verde = Colores70zo.verde;
const _rojo = Colores70zo.rojo;

/// Pestaña "Cierre": horario, la noche en curso y los cierres anteriores.
class PantallaCierre extends ConsumerWidget {
  const PantallaCierre({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final esAdmin = ref.watch(esAdminProvider);
    final configuracion = ref.watch(configuracionProvider).value;
    final ahora = ref.watch(ahoraProvider).value ?? DateTime.now();
    final cierres = ref.watch(cierresProvider);
    final dias = ref.watch(preferenciasAvisosProvider).value?.dias;

    return Scaffold(
      appBar: AppBar(title: const Text('Ventas de la noche')),
      body: cierres.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('No se pudo cargar: $error')),
        data: (lista) {
          final vigentes = lista.where((r) => !r.cierre.anulado).toList();
          final actual = configuracion == null
              ? null
              : fechaDeJornada(ahora, horaCorte: configuracion.horaCorteJornada);
          final cerradas = {for (final r in vigentes) r.cierre.jornada};
          final repetidas =
              nochesRepetidas(vigentes.map((r) => r.cierre.jornada));
          final pendientes = actual == null
              ? <DateTime>[]
              : [actual, jornadaAnterior(actual)]
              .where((j) => !cerradas.contains(j))
              .toList();
          final porCerrar = actual == null
              ? null
              : nocheParaCerrar(
            ahora: ahora,
            actual: actual,
            cerradas: cerradas,
            dias: dias,
          );

          // Ventas de este mes (cierres vigentes).
          final delMes = vigentes.where(
                (r) =>
            r.cierre.jornada.year == ahora.year &&
                r.cierre.jornada.month == ahora.month,
          );
          final ventaMes =
          delMes.fold<int>(0, (s, r) => s + r.cierre.ventasEsperadas);

          final horario = IndicadorHorario(ahora: ahora);
          final avisos = [
            for (final noche in repetidas)
              _AvisoRepetida(
                noche: noche,
                cierres: [
                  for (final r in vigentes)
                    if (r.cierre.jornada == noche) r.cierre,
                ],
              ),
          ];
          final hoy = actual == null
              ? null
              : _TarjetaHoy(
                  jornada: porCerrar ?? actual,
                  cerrada: porCerrar == null,
                  // Falta cerrar una noche que ya terminó (por ejemplo, la
                  // de ayer): la tarjeta lo dice claro.
                  pendiente: porCerrar != null && porCerrar != actual,
                  puedeCerrar: pendientes.isNotEmpty,
                );
          final cifras = Row(
            children: [
              Expanded(
                child: _Cifra(
                  titulo: 'Venta del mes',
                  valor: formatoPesos(ventaMes),
                  icono: Icons.payments_outlined,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _Cifra(
                  titulo: 'Noches cerradas',
                  valor: '${delMes.length}',
                  icono: Icons.nightlife_outlined,
                ),
              ),
            ],
          );

          return LayoutBuilder(
            builder: (context, limites) {
              // Celular: todo en una columna, como siempre.
              if (limites.maxWidth < 760) {
                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  children: [
                    // Lo que hay que hacer va primero; el horario, debajo.
                    ...avisos,
                    if (hoy != null) hoy,
                    const SizedBox(height: 12),
                    horario,
                    const SizedBox(height: 12),
                    cifras,
                    const SizedBox(height: 24),
                    Text(
                      'Noches anteriores',
                      style: tema.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    if (lista.isEmpty)
                      const _SinCierres()
                    else
                      for (final resumen in lista)
                        _FilaCierre(resumen: resumen, esAdmin: esAdmin),
                  ],
                );
              }

              // Computador: arriba la noche (grande) junto al horario y las
              // cifras del mes; abajo, los cierres en dos columnas.
              return ListView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
                children: [
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          flex: 3,
                          child: hoy ?? const SizedBox(),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              horario,
                              const SizedBox(height: 16),
                              cifras,
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  ...avisos,
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                    decoration: BoxDecoration(
                      color: tema.colorScheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(Radios70zo.grande),
                      border: Border.all(color: Colores70zo.borde),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.history_rounded,
                              color: tema.colorScheme.primary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Noches anteriores',
                                style: tema.textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                            ),
                            if (lista.isNotEmpty)
                              Text(
                                lista.length == 1
                                    ? '1 cierre'
                                    : '${lista.length} cierres',
                                style: tema.textTheme.bodySmall?.copyWith(
                                  color: tema.colorScheme.onSurfaceVariant,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        if (lista.isEmpty)
                          const _SinCierres()
                        else
                          RejillaAdaptable(
                            anchoMinimo: 380,
                            maxColumnas: 2,
                            espacio: 12,
                            espacioVertical: 0,
                            children: [
                              for (final resumen in lista)
                                _FilaCierre(resumen: resumen, esAdmin: esAdmin),
                            ],
                          ),
                      ],
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

/// Todavía no se ha cerrado ninguna noche.
class _SinCierres extends StatelessWidget {
  const _SinCierres();

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: tema.colorScheme.primary.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.nightlife_outlined,
              size: 30,
              color: tema.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Todavía no hay cierres',
            style: tema.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            'Cuando cierres la primera noche, aquí verás cada cierre con lo '
            'vendido y el cuadre de caja.',
            textAlign: TextAlign.center,
            style: tema.textTheme.bodyMedium?.copyWith(
              color: tema.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Una noche quedó cerrada dos veces (desde dos dispositivos casi al mismo
/// tiempo): las ventas y el inventario se cuentan doble hasta que se anule
/// uno de los dos cierres.
class _AvisoRepetida extends StatelessWidget {
  const _AvisoRepetida({required this.noche, required this.cierres});

  final DateTime noche;
  final List<Cierre> cierres;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    // El más reciente es el que se puede anular.
    final masReciente = [...cierres]
      ..sort((a, b) => b.fecha.compareTo(a.fecha));
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _rojo.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(Radios70zo.tarjeta),
          border: Border.all(color: _rojo.withValues(alpha: 0.6)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.warning_amber_rounded, color: _rojo),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Noche cerrada ${cierres.length} veces',
                    style: tema.textTheme.titleMedium?.copyWith(color: _rojo),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'La ${nombreJornada(noche).toLowerCase()} se cerró desde dos '
              'dispositivos casi al mismo tiempo, así que las ventas y el '
              'inventario se están contando doble. Abre el cierre más '
              'reciente y anúlalo (deja el que esté bien).',
            ),
            const SizedBox(height: 10),
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: _rojo),
              onPressed: () {
                HapticFeedback.selectionClick();
                context.go('/cierre/${masReciente.first.id}');
              },
              icon: const Icon(Icons.open_in_new_rounded),
              label: const Text('Ver el cierre más reciente'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Verde si la discoteca está abierta (4 p. m. a 4 a. m.), rojo si no.
class IndicadorHorario extends StatefulWidget {
  const IndicadorHorario({super.key, required this.ahora});

  final DateTime ahora;

  @override
  State<IndicadorHorario> createState() => _IndicadorHorarioState();
}

class _IndicadorHorarioState extends State<IndicadorHorario>
    with SingleTickerProviderStateMixin {
  late final AnimationController _latido = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _latido.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final abierta = discotecaAbierta(widget.ahora);
    final color = abierta ? _verde : _rojo;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: [
          FadeTransition(
            opacity: Tween<double>(begin: 0.35, end: 1).animate(_latido),
            child: Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: color.withValues(alpha: 0.6), blurRadius: 10),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  abierta ? 'ABIERTA AHORA' : 'CERRADA AHORA',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                    fontSize: 16,
                  ),
                ),
                Text(
                  'Horario: 4:00 p. m. a 4:00 a. m. · '
                      '${textoProximoCambio(widget.ahora)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TarjetaHoy extends StatelessWidget {
  const _TarjetaHoy({
    required this.jornada,
    required this.cerrada,
    required this.puedeCerrar,
    this.pendiente = false,
  });

  final DateTime jornada;
  final bool cerrada;
  final bool puedeCerrar;

  /// Es una noche que ya terminó y no se ha cerrado.
  final bool pendiente;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final colores = cerrada
        ? Colores70zo.nocheCerrada
        : Colores70zo.nocheAbierta;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Radios70zo.grande),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colores,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (pendiente) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'FALTA CERRARLA',
                style: TextStyle(
                  color: Colores70zo.naranja,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
          Row(
            children: [
              Icon(
                cerrada ? Icons.check_circle_outline : Icons.nightlife,
                color: Colors.white,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  nombreJornada(jornada),
                  style: tema.textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            cerrada
                ? 'Esta noche ya está cerrada.'
                : pendiente
                ? 'Esta noche ya terminó. Anota cuánto se vendió de cada '
                'artículo y el inventario se actualiza solo.'
                : 'Al terminar la noche, anota cuánto se vendió de cada '
                'artículo. La app calcula el total y descuenta el '
                'inventario.',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.85)),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
              ),
              onPressed: puedeCerrar
                  ? () {
                HapticFeedback.mediumImpact();
                context.go('/cierre/nuevo');
              }
                  : null,
              icon: const Icon(Icons.nightlife),
              label: const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('Cerrar la noche'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Cifra extends StatelessWidget {
  const _Cifra({
    required this.titulo,
    required this.valor,
    required this.icono,
  });

  final String titulo;
  final String valor;
  final IconData icono;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tema.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icono, size: 18, color: tema.colorScheme.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  titulo,
                  style: tema.textTheme.labelLarge?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              valor,
              style: tema.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilaCierre extends StatelessWidget {
  const _FilaCierre({required this.resumen, required this.esAdmin});

  final CierreResumen resumen;
  final bool esAdmin;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cierre = resumen.cierre;
    final detalle = [
      '${cierre.unidadesVendidas} vendidas',
      if (resumen.usuario != null) resumen.usuario!,
      if (cierre.anulado) 'ANULADO',
    ];

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: tema.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(Radios70zo.tarjeta),
        child: InkWell(
          borderRadius: BorderRadius.circular(Radios70zo.tarjeta),
          onTap: () => context.go('/cierre/${cierre.id}'),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: (cierre.anulado ? tema.disabledColor : _verde)
                        .withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(Radios70zo.pequeno),
                  ),
                  child: Icon(
                    Icons.nightlife_outlined,
                    color: cierre.anulado ? tema.disabledColor : _verde,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        formatoFechaCorta(cierre.jornada),
                        style: tema.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: cierre.anulado ? tema.disabledColor : null,
                          decoration: cierre.anulado
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      Text(
                        detalle.join(' · '),
                        style: tema.textTheme.bodySmall?.copyWith(
                          color: tema.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      if (esAdmin &&
                          !cierre.anulado &&
                          cierre.recaudado > 0) ...[
                        const SizedBox(height: 4),
                        InsigniaCaja(diferencia: cierre.diferencia),
                      ],
                    ],
                  ),
                ),
                Text(
                  formatoPesos(cierre.ventasEsperadas),
                  style: tema.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: cierre.anulado ? tema.disabledColor : _verde,
                    decoration:
                    cierre.anulado ? TextDecoration.lineThrough : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
