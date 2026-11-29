import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/formato.dart';
import '../../core/widgets/avisos.dart';
import '../../core/widgets/campos.dart';
import '../../core/widgets/dialogos.dart';
import '../../core/widgets/adaptable.dart';
import '../inventario/calculos.dart';
import 'compras_providers.dart';
import 'compras_repository.dart';

const _verde = Color(0xFF4ADE80);
const _naranja = Color(0xFFFF8A4C);
const _azul = Color(0xFF60A5FA);

class PantallaDetalleCompra extends ConsumerWidget {
  const PantallaDetalleCompra({super.key, required this.compraId});

  final String compraId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detalle = ref.watch(detalleCompraProvider(compraId));

    return detalle.when(
      loading: () =>
      const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, _) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text('No se pudo cargar: $error')),
      ),
      data: (d) {
        if (d == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Esta compra no existe.')),
          );
        }
        return _Contenido(detalle: d);
      },
    );
  }
}

class _Contenido extends ConsumerWidget {
  const _Contenido({required this.detalle});

  final DetalleCompra detalle;

  Future<void> _anular(BuildContext context, WidgetRef ref) async {
    final motivo = await pedirTexto(
      context,
      titulo:
      'Anular ${detalle.tipo == TipoCompra.compra ? 'compra' : 'devolución'}',
      etiqueta: 'Motivo (queda en la bitácora)',
      largoMaximo: 150,
    );
    if (motivo == null || !context.mounted) return;
    await ejecutarConAviso(
      context,
          () => ref.read(comprasRepositoryProvider).anular(detalle.compra, motivo),
      mensajeExito: 'Anulada. El inventario ya no la incluye.',
    );
  }

  Future<void> _abonar(BuildContext context, WidgetRef ref) async {
    final resultado = await showModalBottomSheet<(int, String)>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _HojaAbono(debe: detalle.debe),
    );
    if (resultado == null || !context.mounted) return;
    final (valor, nota) = resultado;
    final quedaPagada = valor >= detalle.debe;
    await ejecutarConAviso(
      context,
          () => ref.read(comprasRepositoryProvider).abonar(
        compraId: detalle.compra.id,
        valor: valor,
        nota: nota,
      ),
      mensajeExito: quedaPagada
          ? '¡Factura pagada completa!'
          : 'Abono de ${formatoPesos(valor)} guardado. '
          'Quedas debiendo ${formatoPesos(detalle.debe - valor)}.',
    );
    HapticFeedback.mediumImpact();
  }

  Future<void> _borrarPago(
      BuildContext context,
      WidgetRef ref,
      PagoConUsuario pago,
      ) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: const Text('¿Borrar este pago?'),
        content: Text(
          'Se borrará el pago de ${formatoPesos(pago.pago.valor)} y la '
              'factura volverá a deber ese valor.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(contexto).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(contexto).pop(true),
            child: const Text('Borrar'),
          ),
        ],
      ),
    );
    if (confirmar != true || !context.mounted) return;
    await ejecutarConAviso(
      context,
          () => ref.read(comprasRepositoryProvider).eliminarPago(pago.pago),
      mensajeExito: 'Pago borrado.',
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final compra = detalle.compra;
    final esCompra = detalle.tipo == TipoCompra.compra;
    final unidades =
    detalle.lineas.fold<int>(0, (s, l) => s + l.linea.unidades);
    final primario = esCompra ? tema.colorScheme.primary : tema.colorScheme.error;

    return Scaffold(
      appBar: AppBar(title: Text(esCompra ? 'Factura de compra' : 'Devolución')),
      body: ListaPorSecciones(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        secciones: [
          Seccion.ancha([
            // Encabezado con el total
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    primario.withValues(alpha: 0.35),
                    primario.withValues(alpha: 0.08),
                  ],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        esCompra ? Icons.storefront_outlined : Icons.undo,
                        color: primario,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          detalle.proveedor.nombre,
                          style: tema.textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formatoFechaHora(compra.fecha),
                    style: TextStyle(color: tema.colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    esCompra ? 'Total de la factura' : 'Total devuelto',
                    style: tema.textTheme.labelLarge?.copyWith(
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    formatoPesos(compra.total),
                    style: tema.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      decoration:
                      compra.anulada ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (compra.numeroFactura != null)
                        _Pildora(
                          icono: Icons.receipt_long_outlined,
                          texto: 'Factura ${compra.numeroFactura}',
                        ),
                      _Pildora(
                        icono: Icons.inventory_2_outlined,
                        texto: '${detalle.lineas.length} productos · '
                            '$unidades und',
                      ),
                      if (detalle.usuario != null)
                        _Pildora(
                          icono: Icons.person_outline,
                          texto: detalle.usuario!,
                        ),
                    ],
                  ),
                ],
              ),
            ),
            if (esCompra && !compra.anulada) ...[
              const SizedBox(height: 16),
              _EstadoPago(
                total: compra.total,
                pagado: detalle.pagado,
                debe: detalle.debe,
                onAbonar: () => _abonar(context, ref),
              ),
            ],
            if (compra.anulada) ...[
              const SizedBox(height: 12),
              Card(
                color: tema.colorScheme.errorContainer,
                child: ListTile(
                  leading: Icon(
                    Icons.block,
                    color: tema.colorScheme.onErrorContainer,
                  ),
                  title: Text(
                    'Anulada',
                    style: TextStyle(color: tema.colorScheme.onErrorContainer),
                  ),
                  subtitle: Text(
                    [
                      compra.motivoAnulacion ?? '',
                      if (detalle.anuladaPor != null) detalle.anuladaPor!,
                      if (compra.anuladaEn != null)
                        formatoFechaHora(compra.anuladaEn!),
                    ].where((t) => t.isNotEmpty).join(' · '),
                    style: TextStyle(color: tema.colorScheme.onErrorContainer),
                  ),
                ),
              ),
            ],
            if (compra.nota != null) ...[
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.notes),
                  title: Text(compra.nota!),
                ),
              ),
            ],
          ]),
          Seccion([
            const SizedBox(height: 24),
            Text(
              esCompra ? 'Lo que se compró' : 'Lo que se devolvió',
              style: tema.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: tema.colorScheme.surfaceContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  for (final linea in detalle.lineas)
                    _FilaProducto(linea: linea, esCompra: esCompra),
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: primario,
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(20),
                      ),
                    ),
                    child: DefaultTextStyle.merge(
                      style: TextStyle(
                        color: esCompra
                            ? tema.colorScheme.onPrimary
                            : tema.colorScheme.onError,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                      child: Row(
                        children: [
                          const Expanded(child: Text('TOTAL')),
                          Text(formatoPesos(compra.total)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ]),
          Seccion([
            if (esCompra && detalle.pagos.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text(
                'Pagos y abonos',
                style: tema.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              for (var i = 0; i < detalle.pagos.length; i++)
                _FilaPago(
                  pago: detalle.pagos[i],
                  ultimo: i == detalle.pagos.length - 1,
                  onBorrar: compra.anulada
                      ? null
                      : () => _borrarPago(context, ref, detalle.pagos[i]),
                ),
            ],
            if (!compra.anulada) ...[
              const SizedBox(height: 24),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: tema.colorScheme.error,
                ),
                onPressed: () => _anular(context, ref),
                icon: const Icon(Icons.block),
                label: Text(esCompra ? 'Anular esta compra' : 'Anular devolución'),
              ),
              const SizedBox(height: 4),
              Text(
                'Anular quita estas unidades del inventario. Úsalo solo si la '
                    'compra se registró por error.',
                textAlign: TextAlign.center,
                style: tema.textTheme.bodySmall
                    ?.copyWith(color: tema.colorScheme.onSurfaceVariant),
              ),
            ],
          ]),
        ],
      ),
    );
  }
}

class _Pildora extends StatelessWidget {
  const _Pildora({required this.icono, required this.texto});

  final IconData icono;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: tema.colorScheme.surface.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 16),
          const SizedBox(width: 6),
          Text(texto, style: tema.textTheme.labelMedium),
        ],
      ),
    );
  }
}

class _FilaProducto extends StatelessWidget {
  const _FilaProducto({required this.linea, required this.esCompra});

  final LineaConProducto linea;
  final bool esCompra;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final producto = linea.producto;
    final l = linea.linea;
    final cambioCosto = esCompra && l.costoAnterior != l.costoResultante;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        children: [
          Container(
            constraints: const BoxConstraints(minWidth: 40),
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: tema.colorScheme.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${l.unidades}',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: tema.colorScheme.primary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  producto.presentacion.isEmpty
                      ? producto.nombre
                      : '${producto.nombre} · ${producto.presentacion}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  '${describirUnidades(l.unidades, producto.unidadesPorCaja)}'
                      ' · ${formatoPesos(l.costoUnitario)} c/u',
                  style: tema.textTheme.bodySmall?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
                if (cambioCosto)
                  Text(
                    'Costo ${formatoPesos(l.costoAnterior)} → '
                        '${formatoPesos(l.costoResultante)}',
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: tema.colorScheme.primary,
                    ),
                  ),
              ],
            ),
          ),
          Text(
            formatoPesos(l.subtotal),
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

/// Tarjeta con el estado del pago: pagada, fiada o con abonos.
class _EstadoPago extends StatelessWidget {
  const _EstadoPago({
    required this.total,
    required this.pagado,
    required this.debe,
    required this.onAbonar,
  });

  final int total;
  final int pagado;
  final int debe;
  final VoidCallback onAbonar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final pagada = debe == 0;
    final (titulo, color, icono) = pagada
        ? ('Pagada', _verde, Icons.check_circle_rounded)
        : pagado == 0
        ? ('Fiada', _naranja, Icons.schedule_rounded)
        : ('Con abonos', _azul, Icons.pie_chart_rounded);
    final avance = total == 0 ? 1.0 : (pagado / total).clamp(0.0, 1.0);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                child: Icon(icono, color: Colors.black, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  titulo,
                  style: tema.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: color,
                  ),
                ),
              ),
              Text(
                '${(avance * 100).round()} %',
                style: tema.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: avance),
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutCubic,
              builder: (context, valor, _) => LinearProgressIndicator(
                value: valor,
                minHeight: 12,
                color: _verde,
                backgroundColor: _naranja.withValues(alpha: 0.3),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _Cifra(
                  titulo: 'Pagado',
                  valor: pagado,
                  color: _verde,
                ),
              ),
              Expanded(
                child: _Cifra(
                  titulo: 'Debes',
                  valor: debe,
                  color: debe > 0 ? _naranja : tema.colorScheme.onSurfaceVariant,
                  alFinal: true,
                ),
              ),
            ],
          ),
          if (!pagada) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: _verde,
                  foregroundColor: Colors.black,
                ),
                onPressed: () {
                  HapticFeedback.selectionClick();
                  onAbonar();
                },
                icon: const Icon(Icons.add_card_rounded),
                label: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'Registrar abono',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Cifra extends StatelessWidget {
  const _Cifra({
    required this.titulo,
    required this.valor,
    required this.color,
    this.alFinal = false,
  });

  final String titulo;
  final int valor;
  final Color color;
  final bool alFinal;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Column(
      crossAxisAlignment:
      alFinal ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: tema.textTheme.labelMedium
              ?.copyWith(color: tema.colorScheme.onSurfaceVariant),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            formatoPesos(valor),
            style: tema.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}

/// Un pago en el historial, con una línea de tiempo a la izquierda.
class _FilaPago extends StatelessWidget {
  const _FilaPago({
    required this.pago,
    required this.ultimo,
    required this.onBorrar,
  });

  final PagoConUsuario pago;
  final bool ultimo;
  final VoidCallback? onBorrar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final p = pago.pago;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                const SizedBox(height: 16),
                Container(
                  width: 14,
                  height: 14,
                  decoration: const BoxDecoration(
                    color: _verde,
                    shape: BoxShape.circle,
                  ),
                ),
                if (!ultimo)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: _verde.withValues(alpha: 0.35),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
              decoration: BoxDecoration(
                color: tema.colorScheme.surfaceContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.nota ?? 'Pago',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          [
                            formatoFechaHora(p.fecha),
                            if (pago.usuario != null) pago.usuario!,
                          ].join(' · '),
                          style: tema.textTheme.bodySmall?.copyWith(
                            color: tema.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    formatoPesos(p.valor),
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      color: _verde,
                    ),
                  ),
                  if (onBorrar != null)
                    IconButton(
                      tooltip: 'Borrar pago',
                      visualDensity: VisualDensity.compact,
                      onPressed: onBorrar,
                      icon: Icon(
                        Icons.delete_outline,
                        size: 20,
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Hoja para escribir un abono: valor, atajos rápidos y nota.
class _HojaAbono extends StatefulWidget {
  const _HojaAbono({required this.debe});

  final int debe;

  @override
  State<_HojaAbono> createState() => _HojaAbonoState();
}

class _HojaAbonoState extends State<_HojaAbono> {
  final _valor = TextEditingController();
  final _nota = TextEditingController();

  int get _monto => leerEntero(_valor.text) ?? 0;

  @override
  void dispose() {
    _valor.dispose();
    _nota.dispose();
    super.dispose();
  }

  void _poner(int valor) {
    HapticFeedback.selectionClick();
    setState(() => _valor.text = separarMiles(valor));
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final monto = _monto;
    final excede = monto > widget.debe;
    final queda = excede ? 0 : widget.debe - monto;
    final valido = monto > 0 && !excede;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Registrar abono',
            style: tema.textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          Text(
            'Debes ${formatoPesos(widget.debe)}',
            style: const TextStyle(color: _naranja, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _valor,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: [FormateadorMiles()],
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
            decoration: InputDecoration(
              labelText: '¿Cuánto abonas?',
              prefixText: r'$ ',
              errorText: excede ? 'Es más de lo que debes' : null,
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              ActionChip(
                avatar: const Icon(Icons.done_all, size: 18, color: _verde),
                label: Text('Todo (${formatoPesos(widget.debe)})'),
                onPressed: () => _poner(widget.debe),
              ),
              if (widget.debe >= 2)
                ActionChip(
                  label: const Text('La mitad'),
                  onPressed: () => _poner(widget.debe ~/ 2),
                ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _nota,
            maxLength: 80,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Nota (opcional): Nequi, efectivo...',
              prefixIcon: Icon(Icons.notes),
            ),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Text(
              monto == 0
                  ? ''
                  : queda == 0
                  ? '¡Con este abono la factura queda pagada!'
                  : 'Después de este abono debes ${formatoPesos(queda)}',
              key: ValueKey('$monto'),
              style: TextStyle(
                color: queda == 0 ? _verde : _azul,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: _verde,
                foregroundColor: Colors.black,
              ),
              onPressed: valido
                  ? () => Navigator.of(context).pop((monto, _nota.text))
                  : null,
              icon: const Icon(Icons.check),
              label: const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Text(
                  'Guardar abono',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}