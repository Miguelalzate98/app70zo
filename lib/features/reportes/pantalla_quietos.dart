import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/theme/tema.dart';
import '../../core/utils/formato.dart';
import '../../core/utils/jornada.dart';
import '../../core/widgets/estado_vacio.dart';
import '../ajustes/ajustes_providers.dart';
import 'quietos.dart';
import 'reportes_providers.dart';

const _opcionesDias = [30, 60, 90];

/// Productos que casi no se venden: lo que tienes en bodega y no rota.
/// Solo administrador.
class PantallaQuietos extends ConsumerStatefulWidget {
  const PantallaQuietos({super.key});

  @override
  ConsumerState<PantallaQuietos> createState() => _PantallaQuietosState();
}

class _PantallaQuietosState extends ConsumerState<PantallaQuietos> {
  int _dias = 30;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final configuracion = ref.watch(configuracionProvider).value;
    final ahora = ref.watch(ahoraProvider).value ?? DateTime.now();
    final hoy = fechaDeJornada(
      ahora,
      horaCorte: configuracion?.horaCorteJornada ?? 16,
    );
    final pedido = (dias: _dias, hoy: hoy);
    final reporte = ref.watch(quietosProvider(pedido));

    return Scaffold(
      appBar: AppBar(title: const Text('Casi no se venden')),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(quietosProvider(pedido).future),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
          children: [
            Row(
              children: [
                for (final dias in _opcionesDias)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text('$dias días'),
                      selected: _dias == dias,
                      onSelected: (_) {
                        HapticFeedback.selectionClick();
                        setState(() => _dias = dias);
                      },
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            reporte.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(48),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, _) => Padding(
                padding: const EdgeInsets.all(24),
                child: Text('No se pudo revisar: $error'),
              ),
              data: (r) {
                if (r.sinCierres) {
                  return const EstadoVacio(
                    icono: Icons.hourglass_empty_rounded,
                    titulo: 'Todavía no hay noches cerradas',
                    texto: 'Cuando cierres noches, aquí verás qué productos '
                        'casi no se venden, para no seguir comprándolos y '
                        'no tener plata quieta en la bodega.',
                    color: Colores70zo.naranja,
                  );
                }
                final mensajeTodoBien = r.todoRota
                    ? const _Mensaje(
                        icono: Icons.celebration_rounded,
                        texto: '¡Todo se está vendiendo bien! No hay '
                            'productos quietos.',
                      )
                    : null;
                final listas = <Widget>[
                  if (r.sinVentas.isNotEmpty) ...[
                    _Titulo(
                      'Sin ventas en ${r.dias} días',
                      Icons.block_rounded,
                      Colores70zo.peligro,
                    ),
                    for (final p in r.sinVentas)
                      _Fila(
                        producto: p,
                        detalle: p.dato.ultimaVenta == null
                            ? 'Nunca se ha vendido'
                            : 'Última venta: '
                                '${formatoFechaCorta(p.dato.ultimaVenta!)}',
                        color: Colores70zo.peligro,
                      ),
                  ],
                  if (r.lentos.isNotEmpty) ...[
                    _Titulo(
                      'Se venden poco',
                      Icons.hourglass_bottom_rounded,
                      Colores70zo.naranja,
                    ),
                    for (final p in r.lentos)
                      _Fila(
                        producto: p,
                        detalle: 'Vendiste ${separarMiles(p.dato.vendido)} '
                            'en ${r.dias} días · alcanza para '
                            '${textoDuracion(p.diasQueAlcanza!)}',
                        color: Colores70zo.naranja,
                      ),
                  ],
                ];
                final notaNuevos = r.nuevos > 0
                    ? Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: Text(
                          r.nuevos == 1
                              ? '1 producto nuevo todavía no se cuenta: '
                                  'lleva menos de ${r.dias} días.'
                              : '${r.nuevos} productos nuevos todavía no se '
                                  'cuentan: llevan menos de ${r.dias} días.',
                          style: tema.textTheme.bodySmall?.copyWith(
                            color: tema.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      )
                    : null;

                return LayoutBuilder(
                  builder: (context, medidas) {
                    // Celular: todo en una columna, como siempre.
                    if (medidas.maxWidth < 760) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _Resumen(reporte: r),
                          if (mensajeTodoBien != null) mensajeTodoBien,
                          ...listas,
                          if (!r.todoRota) const _Ideas(),
                          if (notaNuevos != null) notaNuevos,
                        ],
                      );
                    }
                    // Computador o tableta: el resumen y las ideas a la
                    // izquierda; las listas de productos a la derecha.
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _Resumen(reporte: r),
                              if (!r.todoRota) const _Ideas(),
                              if (notaNuevos != null) notaNuevos,
                            ],
                          ),
                        ),
                        const SizedBox(width: 32),
                        Expanded(
                          flex: 3,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (mensajeTodoBien != null) mensajeTodoBien,
                              ...listas,
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Tarjeta de arriba: cuánto dinero está quieto en la bodega.
class _Resumen extends StatelessWidget {
  const _Resumen({required this.reporte});

  final ReporteQuietos reporte;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final r = reporte;
    final blanco = Colors.white.withValues(alpha: 0.85);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Radios70zo.grande),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: Colores70zo.deuda,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.inventory_2_outlined, color: Colors.white),
              const SizedBox(width: 8),
              Text(
                'Dinero quieto en bodega',
                style: tema.textTheme.titleSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatoPesos(r.valorQuieto),
              style: tema.textTheme.displaySmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          Text(
            '${r.sinVentas.length} sin ventas · '
            '${r.lentos.length} se venden poco',
            style: TextStyle(color: blanco, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            'A precio de costo. Según ${r.noches} '
            '${r.noches == 1 ? 'noche cerrada' : 'noches cerradas'} en los '
            'últimos ${r.dias} días.',
            style: TextStyle(color: blanco, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _Titulo extends StatelessWidget {
  const _Titulo(this.texto, this.icono, this.color);

  final String texto;
  final IconData icono;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 24, 4, 10),
      child: Row(
        children: [
          Icon(icono, size: 20, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              texto,
              style: tema.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

class _Fila extends StatelessWidget {
  const _Fila({
    required this.producto,
    required this.detalle,
    required this.color,
  });

  final ProductoQuieto producto;
  final String detalle;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final d = producto.dato;
    final gris = tema.colorScheme.onSurfaceVariant;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colores70zo.superficieMedia,
        borderRadius: BorderRadius.circular(Radios70zo.pequeno),
        border: Border(left: BorderSide(color: color, width: 4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(d.nombre, style: tema.textTheme.titleSmall),
                Text(
                  d.categoria,
                  style: tema.textTheme.bodySmall?.copyWith(color: gris),
                ),
                const SizedBox(height: 4),
                Text(
                  detalle,
                  style: tema.textTheme.bodySmall?.copyWith(color: color),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatoPesos(producto.valorCosto),
                style: tema.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              Text(
                '${separarMiles(d.stock)} und',
                style: tema.textTheme.bodySmall?.copyWith(color: gris),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Qué hacer con lo que no se vende.
class _Ideas extends StatelessWidget {
  const _Ideas();

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final gris = tema.colorScheme.onSurfaceVariant;
    const ideas = [
      'No lo incluyas en el próximo pedido.',
      'Ofrécelo en promoción o en combo con lo que más se vende.',
      'Pregúntale al proveedor si te lo cambia o te lo recibe de vuelta.',
    ];
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colores70zo.acento.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(Radios70zo.tarjeta),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.lightbulb_outline_rounded,
                color: Colores70zo.acento,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text('Ideas', style: tema.textTheme.titleSmall),
            ],
          ),
          const SizedBox(height: 8),
          for (final idea in ideas)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text('•  $idea', style: TextStyle(color: gris)),
            ),
        ],
      ),
    );
  }
}

class _Mensaje extends StatelessWidget {
  const _Mensaje({required this.icono, required this.texto});

  final IconData icono;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Icon(icono, size: 52, color: tema.disabledColor),
          const SizedBox(height: 12),
          Text(texto, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
