import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/theme/tema.dart';
import '../../core/utils/formato.dart';
import '../../core/widgets/adaptable.dart';
import '../../core/widgets/estado_vacio.dart';
import 'compras_providers.dart';
import 'compras_repository.dart';

Color get _verde => Colores70zo.verde;
Color get _naranja => Colores70zo.naranja;
Color get _azul => Colores70zo.azul;

/// Compras realizadas: fechas, proveedor, total y cuánto se debe de cada
/// factura.
class PantallaCompras extends ConsumerStatefulWidget {
  const PantallaCompras({super.key});

  @override
  ConsumerState<PantallaCompras> createState() => _PantallaComprasState();
}

class _PantallaComprasState extends ConsumerState<PantallaCompras> {
  /// Proveedor elegido en los filtros (null = todos).
  String? _proveedor;

  /// Mostrar solo las facturas que se deben.
  bool _soloPorPagar = false;

  @override
  Widget build(BuildContext context) {
    final compras = ref.watch(comprasProvider);

    return Scaffold(
      appBar: AppBar(
        // En el computador "Compras" está en el menú lateral: sin flecha.
        automaticallyImplyLeading:
            context.tamanoPantalla != TamanoPantalla.amplia,
        title: const Text('Compras'),
      ),
      // Sin compras, el botón ya está en el centro de la pantalla.
      floatingActionButton: (compras.value?.isEmpty ?? true)
          ? null
          : FloatingActionButton.extended(
        onPressed: () => context.go('/inventario/compras/nueva'),
        icon: const Icon(Icons.add_shopping_cart),
        label: const Text('Registrar compra'),
      ),
      body: compras.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('No se pudo cargar: $error')),
        data: (lista) {
          if (lista.isEmpty) return const _SinCompras();

          // Resumen del mes (solo compras válidas).
          final ahora = DateTime.now();
          final delMes = lista.where(
                (r) =>
            !r.compra.anulada &&
                r.tipo == TipoCompra.compra &&
                r.compra.fecha.year == ahora.year &&
                r.compra.fecha.month == ahora.month,
          );
          final totalMes = delMes.fold<int>(0, (s, r) => s + r.compra.total);

          // Deudas con proveedores.
          final porPagar = lista.where((r) => r.debe > 0).toList();
          final deudaTotal = porPagar.fold<int>(0, (s, r) => s + r.debe);
          final deudaPorProveedor = <String, int>{};
          for (final r in porPagar) {
            deudaPorProveedor[r.proveedor] =
                (deudaPorProveedor[r.proveedor] ?? 0) + r.debe;
          }
          final deudores = deudaPorProveedor.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value));

          final proveedores = <String>{for (final r in lista) r.proveedor};
          final filtradas = lista
              .where((r) => _proveedor == null || r.proveedor == _proveedor)
              .where((r) => !_soloPorPagar || r.debe > 0)
              .toList();
          final totalFiltro = filtradas
              .where((r) => !r.compra.anulada)
              .fold<int>(
            0,
                (s, r) =>
            s +
                (r.tipo == TipoCompra.compra
                    ? r.compra.total
                    : -r.compra.total),
          );
          final deudaFiltro = filtradas.fold<int>(0, (s, r) => s + r.debe);

          // Agrupadas por día (cada día es un bloque: en pantallas grandes
          // los días van en columnas).
          final filas = <Widget>[];
          var delDia = <Widget>[];
          void cerrarDia() {
            if (delDia.isEmpty) return;
            filas.add(
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: delDia,
              ),
            );
            delDia = <Widget>[];
          }

          DateTime? dia;
          for (final resumen in filtradas) {
            final f = resumen.compra.fecha;
            final esteDia = DateTime(f.year, f.month, f.day);
            if (esteDia != dia) {
              cerrarDia();
              dia = esteDia;
              delDia.add(_EncabezadoDia(dia: esteDia));
            }
            delDia.add(_TarjetaCompra(resumen: resumen));
          }
          cerrarDia();

          return ListaPorSecciones(
            padding: const EdgeInsets.only(bottom: 100),
            secciones: [
              Seccion([
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: _TarjetaDeuda(
                    deuda: deudaTotal,
                    facturas: porPagar.length,
                    deudores: deudores,
                    activo: _soloPorPagar,
                    onTap: deudaTotal == 0
                        ? null
                        : () {
                      HapticFeedback.selectionClick();
                      context.go('/inventario/compras/deudas');
                    },
                    onProveedor: (nombre) {
                      HapticFeedback.selectionClick();
                      setState(() {
                        _proveedor = nombre;
                        _soloPorPagar = true;
                      });
                    },
                  ),
                ),
              ]),
              Seccion([
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: _TarjetaResumen(
                          titulo: 'Comprado este mes',
                          valor: formatoPesos(totalMes),
                          icono: Icons.payments_outlined,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _TarjetaResumen(
                          titulo: 'Facturas del mes',
                          valor: '${delMes.length}',
                          icono: Icons.receipt_long_outlined,
                        ),
                      ),
                    ],
                  ),
                ),
              ]),
              Seccion.ancha([
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          avatar: Icon(
                            Icons.schedule_rounded,
                            size: 18,
                            color: _soloPorPagar ? null : _naranja,
                          ),
                          label: Text('Por pagar (${porPagar.length})'),
                          selected: _soloPorPagar,
                          showCheckmark: false,
                          onSelected: (v) {
                            HapticFeedback.selectionClick();
                            setState(() => _soloPorPagar = v);
                          },
                        ),
                      ),
                      if (proveedores.length > 1) ...[
                        _chip('Todos', null),
                        for (final p in proveedores) _chip(p, p),
                      ],
                    ],
                  ),
                ),
                if (_proveedor != null || _soloPorPagar)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    child: Text(
                      [
                        if (_proveedor != null)
                          'Con $_proveedor: ${formatoPesos(totalFiltro)}',
                        if (deudaFiltro > 0) 'Debes ${formatoPesos(deudaFiltro)}',
                      ].join(' · '),
                      style: TextStyle(
                        color: deudaFiltro > 0
                            ? _naranja
                            : Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                if (filas.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      children: [
                        Icon(Icons.celebration_outlined,
                            size: 48, color: _verde),
                        const SizedBox(height: 8),
                        Text(
                          _soloPorPagar
                              ? 'No hay facturas pendientes por pagar.'
                              : 'No hay compras con este filtro.',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
              ]),
              Seccion.rejilla([
                ...filas,
              ]),
              Seccion.ancha([
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        context.go('/inventario/compras/nueva?tipo=devolucion'),
                    icon: const Icon(Icons.undo),
                    label: const Text('Registrar devolución al proveedor'),
                  ),
                ),
              ]),
            ],
          );
        },
      ),
    );
  }

  Widget _chip(String texto, String? valor) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(texto),
        selected: _proveedor == valor,
        onSelected: (_) {
          HapticFeedback.selectionClick();
          setState(() => _proveedor = valor);
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Piezas
// ---------------------------------------------------------------------------

/// Cuánto se les debe a los proveedores (o "estás al día").
class _TarjetaDeuda extends StatelessWidget {
  const _TarjetaDeuda({
    required this.deuda,
    required this.facturas,
    required this.deudores,
    required this.activo,
    required this.onTap,
    required this.onProveedor,
  });

  final int deuda;
  final int facturas;
  final List<MapEntry<String, int>> deudores;
  final bool activo;
  final VoidCallback? onTap;
  final ValueChanged<String> onProveedor;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final alDia = deuda == 0;
    final colores = alDia
        ? Colores70zo.nocheCerrada
        : Colores70zo.deuda;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Radios70zo.grande),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colores,
        ),
        border: Border.all(
          color: activo ? Colors.white : Colors.transparent,
          width: 2,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(Radios70zo.grande),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      alDia
                          ? Icons.verified_rounded
                          : Icons.account_balance_wallet_rounded,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        alDia
                            ? 'Estás al día con tus proveedores'
                            : 'Le debes a proveedores',
                        style: tema.textTheme.titleSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (!alDia)
                      Icon(
                        activo
                            ? Icons.filter_alt_rounded
                            : Icons.chevron_right_rounded,
                        color: Colors.white,
                      ),
                  ],
                ),
                if (!alDia) ...[
                  const SizedBox(height: 6),
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: deuda.toDouble()),
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.easeOutCubic,
                    builder: (context, valor, _) => Text(
                      formatoPesos(valor.round()),
                      style: tema.textTheme.headlineMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  Text(
                    '$facturas ${facturas == 1 ? 'factura' : 'facturas'} '
                        'por pagar · toca para ver fechas',
                    style:
                    TextStyle(color: Colors.white.withValues(alpha: 0.85)),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final d in deudores.take(4))
                        Material(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(20),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: () => onProveedor(d.key),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              child: Text(
                                '${d.key}: ${formatoPesos(d.value)}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SinCompras extends StatelessWidget {
  const _SinCompras();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 100),
      child: EstadoVacio(
        icono: Icons.local_shipping_outlined,
        titulo: 'Todavía no hay compras',
        texto: 'Cada vez que llegue mercancía de un proveedor, regístrala '
            'aquí: se suma sola al inventario y queda claro cuánto debes.',
        pasos: const [
          'Elige a quién le compraste.',
          'Agrega los productos que llegaron, con cantidad y precio.',
          'Di si la pagaste, quedó fiada o hiciste un abono.',
        ],
        accion: 'Registrar la primera compra',
        iconoAccion: Icons.add_shopping_cart,
        onAccion: () => context.go('/inventario/compras/nueva'),
      ),
    );
  }
}

class _TarjetaResumen extends StatelessWidget {
  const _TarjetaResumen({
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

class _EncabezadoDia extends StatelessWidget {
  const _EncabezadoDia({required this.dia});

  final DateTime dia;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final hoy = DateTime.now();
    final hoySinHora = DateTime(hoy.year, hoy.month, hoy.day);
    final diferencia = hoySinHora.difference(dia).inDays;
    final texto = switch (diferencia) {
      0 => 'Hoy',
      1 => 'Ayer',
      _ => DateFormat("EEEE d 'de' MMMM", 'es').format(dia),
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 6),
      child: Text(
        texto[0].toUpperCase() + texto.substring(1),
        style: tema.textTheme.labelLarge?.copyWith(
          color: tema.colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Etiqueta del estado de pago: Pagada, Fiada o Abonada.
class EtiquetaPago extends StatelessWidget {
  const EtiquetaPago({super.key, required this.total, required this.debe});

  final int total;
  final int debe;

  @override
  Widget build(BuildContext context) {
    final (texto, color, icono) = debe == 0
        ? ('Pagada', _verde, Icons.check_circle_rounded)
        : debe >= total
        ? ('Fiada · debe ${formatoPesos(debe)}', _naranja,
    Icons.schedule_rounded)
        : ('Debe ${formatoPesos(debe)}', _azul, Icons.pie_chart_rounded);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            texto,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w800,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _TarjetaCompra extends StatelessWidget {
  const _TarjetaCompra({required this.resumen});

  final CompraResumen resumen;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final compra = resumen.compra;
    final esDevolucion = resumen.tipo == TipoCompra.devolucion;
    final color = compra.anulada
        ? tema.disabledColor
        : esDevolucion
        ? tema.colorScheme.error
        : tema.colorScheme.primary;
    final inicial = resumen.proveedor.trim().isEmpty
        ? '?'
        : resumen.proveedor.trim()[0].toUpperCase();
    final mostrarPago = !esDevolucion && !compra.anulada;
    final avance = compra.total == 0
        ? 1.0
        : ((compra.total - resumen.debe) / compra.total).clamp(0.0, 1.0);

    final detalle = <String>[
      DateFormat('h:mm a', 'es').format(compra.fecha),
      '${resumen.cantidadProductos} '
          '${resumen.cantidadProductos == 1 ? 'producto' : 'productos'}',
      if (compra.numeroFactura != null) 'Fact. ${compra.numeroFactura}',
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Material(
        color: tema.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(Radios70zo.tarjeta),
        child: InkWell(
          borderRadius: BorderRadius.circular(Radios70zo.tarjeta),
          onTap: () => context.go('/inventario/compras/${compra.id}'),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: color.withValues(alpha: 0.18),
                      foregroundColor: color,
                      child: esDevolucion
                          ? const Icon(Icons.undo)
                          : Text(
                        inicial,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            resumen.proveedor,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: tema.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            detalle.join(' · '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: tema.textTheme.bodySmall?.copyWith(
                              color: tema.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 4),
                          if (mostrarPago)
                            EtiquetaPago(
                              total: compra.total,
                              debe: resumen.debe,
                            )
                          else
                            Text(
                              compra.anulada ? 'ANULADA' : 'Devolución',
                              style: TextStyle(
                                color: color,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Text(
                      '${esDevolucion ? '-' : ''}${formatoPesos(compra.total)}',
                      style: tema.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: compra.anulada ? tema.disabledColor : null,
                        decoration:
                        compra.anulada ? TextDecoration.lineThrough : null,
                      ),
                    ),
                  ],
                ),
                if (mostrarPago && resumen.debe > 0) ...[
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: avance,
                      minHeight: 6,
                      color: _verde,
                      backgroundColor: _naranja.withValues(alpha: 0.3),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
