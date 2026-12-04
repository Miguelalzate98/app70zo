import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/database.dart';
import '../../core/errores.dart';
import '../../core/theme/tema.dart';
import '../../core/utils/formato.dart';
import '../../core/widgets/campos.dart';
import '../../core/widgets/guardado.dart';
import '../inventario/calculos.dart';
import '../inventario/codigos_barras.dart';
import '../inventario/inventario_providers.dart';
import '../inventario/productos_repository.dart';
import 'compras_providers.dart';
import 'compras_repository.dart';
import 'pantalla_proveedores.dart';
import 'selector_producto.dart';

/// Un producto dentro de la compra que se está armando.
class LineaEditable {
  const LineaEditable({
    required this.item,
    required this.cajas,
    required this.sueltas,
    required this.costo,
    required this.costoEsPorCaja,
  });

  final ProductoConStock item;
  final int cajas;
  final int sueltas;

  /// Lo que se escribió: costo de la caja o de la unidad.
  final int costo;
  final bool costoEsPorCaja;

  int get porCaja => item.producto.unidadesPorCaja;

  int get unidades =>
      totalContado(cajas: cajas, sueltas: sueltas, unidadesPorCaja: porCaja);

  int get costoUnitario => costoEsPorCaja && porCaja > 1
      ? costoUnidadDesdeCaja(costo, porCaja)
      : costo;

  int get subtotal => subtotalLinea(
    cajas: cajas,
    sueltas: sueltas,
    unidadesPorCaja: porCaja,
    costo: costo,
    costoEsPorCaja: costoEsPorCaja,
  );

  LineaEditable copiar({
    int? cajas,
    int? sueltas,
    int? costo,
    bool? costoEsPorCaja,
  }) =>
      LineaEditable(
        item: item,
        cajas: cajas ?? this.cajas,
        sueltas: sueltas ?? this.sueltas,
        costo: costo ?? this.costo,
        costoEsPorCaja: costoEsPorCaja ?? this.costoEsPorCaja,
      );

  LineaNueva aLineaNueva() => LineaNueva(
    productoId: item.producto.id,
    cajas: cajas,
    sueltas: sueltas,
    costoUnitario: costoUnitario,
    subtotal: subtotal,
  );
}

/// Compra precargada desde el pedido sugerido (módulo 9).
class PedidoInicial {
  const PedidoInicial({required this.proveedorId, required this.lineas});

  final String? proveedorId;

  /// Producto y unidades a comprar.
  final List<(ProductoConStock, int)> lineas;
}

/// Cómo se pagó la factura.
enum FormaPago {
  contado(
    'De contado',
    'La pagué completa',
    Icons.payments_rounded,
    Color(0xFF4ADE80),
  ),
  fiado(
    'Fiada',
    'No pagué nada todavía',
    Icons.schedule_rounded,
    Color(0xFFFF8A4C),
  ),
  abono(
    'Abono',
    'Pagué una parte',
    Icons.pie_chart_rounded,
    Color(0xFF60A5FA),
  );

  const FormaPago(this.titulo, this.ayuda, this.icono, this.color);

  final String titulo;
  final String ayuda;
  final IconData icono;
  final Color color;
}

String _nombreProducto(Producto producto) => producto.presentacion.isEmpty
    ? producto.nombre
    : '${producto.nombre} · ${producto.presentacion}';

class PantallaNuevaCompra extends ConsumerStatefulWidget {
  const PantallaNuevaCompra({super.key, required this.tipo, this.inicial});

  final TipoCompra tipo;
  final PedidoInicial? inicial;

  @override
  ConsumerState<PantallaNuevaCompra> createState() =>
      _PantallaNuevaCompraState();
}

class _PantallaNuevaCompraState extends ConsumerState<PantallaNuevaCompra> {
  final _factura = TextEditingController();
  final _nota = TextEditingController();
  final _abono = TextEditingController();
  final _lineas = <LineaEditable>[];
  String? _proveedorId;
  bool _verNota = false;
  bool _guardando = false;
  FormaPago _forma = FormaPago.contado;

  /// Lo que se pidió (id del producto -> unidades), cuando la compra viene
  /// de "Qué pedir". Sirve para comparar con lo que llegó.
  final _pedido = <String, ({String nombre, int unidades})>{};

  bool get _esCompra => widget.tipo == TipoCompra.compra;

  @override
  void initState() {
    super.initState();
    final inicial = widget.inicial;
    if (inicial == null) return;
    _proveedorId = inicial.proveedorId;
    for (final (item, unidades) in inicial.lineas) {
      _pedido[item.producto.id] = (
        nombre: item.producto.nombre,
        unidades: unidades,
      );
      final porCaja = item.producto.unidadesPorCaja;
      final porCajas = porCaja > 1;
      _lineas.add(
        LineaEditable(
          item: item,
          cajas: porCajas ? unidades ~/ porCaja : 0,
          sueltas: porCajas ? unidades % porCaja : unidades,
          costo: porCajas
              ? item.producto.costoUnitario * porCaja
              : item.producto.costoUnitario,
          costoEsPorCaja: porCajas,
        ),
      );
    }
  }

  @override
  void dispose() {
    _factura.dispose();
    _nota.dispose();
    _abono.dispose();
    super.dispose();
  }

  Future<void> _nuevoProveedor() async {
    final datos = await pedirProveedor(context);
    if (datos == null || !mounted) return;
    final mensajero = ScaffoldMessenger.of(context);
    try {
      final proveedor =
      await ref.read(proveedoresRepositoryProvider).crear(datos);
      if (mounted) setState(() => _proveedorId = proveedor.id);
    } on ErrorValidacion catch (error) {
      mensajero.showSnackBar(SnackBar(content: Text(error.mensaje)));
    }
  }

  /// Quita una línea y deja "Deshacer" por si fue sin querer.
  void _quitarLinea(int indice) {
    HapticFeedback.selectionClick();
    final quitada = _lineas[indice];
    setState(() => _lineas.removeAt(indice));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 5),
          content: Text('Se quitó ${quitada.item.producto.nombre}'),
          action: SnackBarAction(
            label: 'Deshacer',
            onPressed: () {
              if (!mounted) return;
              setState(
                () => _lineas.insert(indice.clamp(0, _lineas.length), quitada),
              );
            },
          ),
        ),
      );
  }

  Future<void> _agregarProducto(List<ProductoConStock> productos) async {
    final item = await elegirProducto(
      context,
      productos: productos,
      excluir: {for (final l in _lineas) l.item.producto.id},
      codigos: ref.read(codigosBarrasProvider).value ?? const {},
    );
    if (item == null || !mounted) return;
    HapticFeedback.selectionClick();
    final porCaja = item.producto.unidadesPorCaja;
    final porCajas = porCaja > 1;
    setState(() {
      _lineas.add(
        LineaEditable(
          item: item,
          cajas: porCajas ? 1 : 0,
          sueltas: porCajas ? 0 : 1,
          costo: porCajas
              ? item.producto.costoUnitario * porCaja
              : item.producto.costoUnitario,
          costoEsPorCaja: porCajas,
        ),
      );
    });
  }

  int get _total => _lineas.fold<int>(0, (suma, l) => suma + l.subtotal);

  /// Lo que se paga hoy, según la forma de pago.
  int get _pagado => switch (_forma) {
    FormaPago.contado => _total,
    FormaPago.fiado => 0,
    FormaPago.abono => leerEntero(_abono.text) ?? 0,
  };

  /// Diferencias entre lo pedido y lo que llegó ("Aguardiente: llegaron 2
  /// menos"). Vacía si la compra no viene de un pedido o llegó todo.
  List<String> _diferenciasConPedido() {
    if (_pedido.isEmpty) return const [];
    final llegaron = <String, int>{
      for (final l in _lineas) l.item.producto.id: l.unidades,
    };
    final textos = <String>[];
    for (final entrada in _pedido.entries) {
      final pedido = entrada.value;
      final llego = llegaron[entrada.key] ?? 0;
      if (llego == pedido.unidades) continue;
      textos.add(
        llego == 0
            ? '${pedido.nombre}: no llegó (se pidieron ${pedido.unidades})'
            : llego < pedido.unidades
                ? '${pedido.nombre}: llegaron ${pedido.unidades - llego} '
                    'menos (${pedido.unidades} pedidas)'
                : '${pedido.nombre}: llegaron ${llego - pedido.unidades} '
                    'más (${pedido.unidades} pedidas)',
      );
    }
    for (final l in _lineas) {
      if (!_pedido.containsKey(l.item.producto.id)) {
        textos.add('${l.item.producto.nombre}: no estaba en el pedido');
      }
    }
    return textos;
  }

  Future<void> _guardar() async {
    setState(() => _guardando = true);
    final mensajero = ScaffoldMessenger.of(context);
    // Lo que no coincidió con el pedido queda anotado en la compra.
    final diferencias = _diferenciasConPedido();
    final nota = [
      if (_nota.text.trim().isNotEmpty) _nota.text.trim(),
      if (diferencias.isNotEmpty) 'Frente al pedido: ${diferencias.join('; ')}',
    ].join('\n');
    try {
      await ref.read(comprasRepositoryProvider).registrar(
        tipo: widget.tipo,
        proveedorId: _proveedorId,
        lineas: [for (final l in _lineas) l.aLineaNueva()],
        numeroFactura: _factura.text,
        nota: nota,
        pagado: _esCompra ? _pagado : 0,
      );
      HapticFeedback.mediumImpact();
      if (mounted) celebrarGuardado(context);
      final debe = _total - _pagado;
      mensajero.showSnackBar(
        SnackBar(
          content: Text(
            !_esCompra
                ? 'Devolución guardada.'
                : debe > 0
                ? 'Compra guardada y sumada al inventario. '
                'Le debes ${formatoPesos(debe)}.'
                : 'Compra pagada y sumada al inventario.',
          ),
        ),
      );
      if (mounted) context.pop();
    } on ErrorValidacion catch (error) {
      mensajero.showSnackBar(SnackBar(content: Text(error.mensaje)));
    } catch (error) {
      mensajero.showSnackBar(
        SnackBar(content: Text('No se pudo guardar: $error')),
      );
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  /// Qué falta para poder guardar (null si ya se puede).
  String? _falta() {
    // Sin empezar todavía: una guía, no un "falta".
    if (_proveedorId == null && _lineas.isEmpty) {
      return 'Sigue los pasos 1, 2 y 3 para guardar';
    }
    if (_proveedorId == null) return 'Elige el proveedor';
    if (_lineas.isEmpty) return 'Agrega al menos un producto';
    if (_lineas.any((l) => l.unidades == 0)) {
      return 'Hay un producto sin cantidad';
    }
    if (_esCompra && _lineas.any((l) => l.costo == 0)) {
      return 'Hay un producto sin precio';
    }
    if (!_esCompra && _lineas.any((l) => l.unidades > l.item.stock)) {
      return 'No puedes devolver más de lo que hay';
    }
    if (_esCompra && _forma == FormaPago.abono) {
      final abono = leerEntero(_abono.text) ?? 0;
      if (abono <= 0) return 'Escribe cuánto abonaste';
      if (abono >= _total) return 'El abono debe ser menor al total';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final proveedores = ref.watch(proveedoresProvider).value ?? const [];
    final productos = ref.watch(productosConStockProvider).value ?? const [];
    final opciones = proveedores
        .where((p) => p.activo || p.id == _proveedorId)
        .toList();
    final total = _total;
    final unidades = _lineas.fold<int>(0, (suma, l) => suma + l.unidades);
    final falta = _falta();

    return Scaffold(
      appBar: AppBar(
        title: Text(_esCompra ? 'Registrar compra' : 'Devolución al proveedor'),
      ),
      bottomNavigationBar: _BarraTotal(
        esCompra: _esCompra,
        total: total,
        productos: _lineas.length,
        unidades: unidades,
        falta: falta,
        guardando: _guardando,
        onGuardar: _guardar,
        forma: _esCompra && _lineas.isNotEmpty ? _forma : null,
        pagado: _pagado,
      ),
      body: LayoutBuilder(
        builder: (context, limites) {
          final paso1 = _Tarjeta(
            numero: 1,
            titulo: _esCompra
                ? '¿A quién le compraste?'
                : '¿A quién le devuelves?',
            children: [
            // 1. Proveedor
            SizedBox(
              height: 92,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final Proveedor p in opciones)
                    _ChipProveedor(
                      nombre: p.nombre,
                      seleccionado: p.id == _proveedorId,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _proveedorId = p.id);
                      },
                    ),
                  _ChipProveedor(
                    nombre: 'Nuevo',
                    nuevo: true,
                    seleccionado: false,
                    onTap: _nuevoProveedor,
                  ),
                ],
              ),
            ),
            if (_esCompra) ...[
              const SizedBox(height: 8),
              TextField(
                controller: _factura,
                maxLength: 30,
                decoration: const InputDecoration(
                  labelText: 'Número de factura (opcional)',
                  prefixIcon: Icon(Icons.receipt_long_outlined),
                ),
              ),
            ],
            const SizedBox(height: 16),
          ],
          );
          final paso2 = _Tarjeta(
            numero: 2,
            titulo: _esCompra ? '¿Qué llegó?' : '¿Qué devuelves?',
            detalle: _lineas.isEmpty
                ? null
                : '${_lineas.length} '
                    '${_lineas.length == 1 ? 'producto' : 'productos'}',
            children: [
            // 2. Productos
            if (_lineas.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: tema.colorScheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.local_shipping_outlined,
                      size: 40,
                      color: tema.colorScheme.primary,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _esCompra
                          ? 'Agrega uno por uno los productos de la factura, '
                          'con su cantidad y su precio.'
                          : 'Agrega los productos que devuelves.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: tema.colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            for (var i = 0; i < _lineas.length; i++)
              _TarjetaLinea(
                key: ValueKey(_lineas[i].item.producto.id),
                linea: _lineas[i],
                esCompra: _esCompra,
                onCambio: (nueva) => setState(() => _lineas[i] = nueva),
                onQuitar: () => _quitarLinea(i),
              ),
            if (_pedido.isNotEmpty)
              _FrenteAlPedido(diferencias: _diferenciasConPedido()),
            const SizedBox(height: 12),
            FilledButton.tonalIcon(
              onPressed:
              productos.isEmpty ? null : () => _agregarProducto(productos),
              icon: const Icon(Icons.add),
              label: const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('Agregar producto'),
              ),
            ),
            const SizedBox(height: 16),
          ],
          );
          final paso3 = _Tarjeta(
            numero: 3,
            titulo: _esCompra ? '¿Cómo la pagaste?' : 'Motivo',
            children: [
            // 3. Pago
            if (_esCompra) ...[
              Row(
                children: [
                  for (final forma in FormaPago.values) ...[
                    if (forma != FormaPago.contado) const SizedBox(width: 10),
                    Expanded(
                      child: _TarjetaPago(
                        forma: forma,
                        seleccionada: _forma == forma,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _forma = forma);
                        },
                      ),
                    ),
                  ],
                ],
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: _forma == FormaPago.abono
                    ? Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: TextField(
                    controller: _abono,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FormateadorMiles()],
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 20,
                    ),
                    decoration: InputDecoration(
                      labelText: '¿Cuánto abonaste?',
                      prefixText: r'$ ',
                      prefixIcon: Icon(
                        FormaPago.abono.icono,
                        color: FormaPago.abono.color,
                      ),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                )
                    : const SizedBox(width: double.infinity),
              ),
              const SizedBox(height: 14),
              _ResumenPago(total: total, pagado: _pagado, forma: _forma),
              const SizedBox(height: 16),
            ],
            // Nota
            if (_verNota || !_esCompra)
              TextField(
                controller: _nota,
                maxLength: 200,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: _esCompra ? 'Nota' : 'Motivo de la devolución',
                  prefixIcon: const Icon(Icons.notes),
                ),
              )
            else
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => setState(() => _verNota = true),
                  icon: const Icon(Icons.notes),
                  label: const Text('Agregar una nota'),
                ),
              ),
          ],
          );

          // Computador: proveedor y productos a la izquierda; el pago a la
          // derecha, siempre a la vista.
          if (limites.maxWidth >= 860) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(24, 8, 12, 32),
                    children: [paso1, paso2],
                  ),
                ),
                SizedBox(
                  width: 420,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(12, 8, 24, 32),
                    children: [paso3],
                  ),
                ),
              ],
            );
          }
          // Celular y tableta: un paso debajo del otro.
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [paso1, paso2, paso3],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Piezas
// ---------------------------------------------------------------------------

class _Titulo extends StatelessWidget {
  const _Titulo({required this.numero, required this.texto, this.detalle});

  final int numero;
  final String texto;
  final String? detalle;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 13,
            backgroundColor: tema.colorScheme.primary,
            foregroundColor: tema.colorScheme.onPrimary,
            child: Text(
              '$numero',
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              texto,
              style: tema.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          if (detalle != null)
            Text(
              detalle!,
              style: TextStyle(
                color: tema.colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
        ],
      ),
    );
  }
}

class _ChipProveedor extends StatelessWidget {
  const _ChipProveedor({
    required this.nombre,
    required this.seleccionado,
    required this.onTap,
    this.nuevo = false,
  });

  final String nombre;
  final bool seleccionado;
  final bool nuevo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final color = tema.colorScheme.primary;
    final inicial = nombre.trim().isEmpty ? '?' : nombre.trim()[0].toUpperCase();

    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 92,
        decoration: BoxDecoration(
          color: seleccionado
              ? color.withValues(alpha: 0.18)
              : tema.colorScheme.surfaceContainer,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: seleccionado ? color : Colors.transparent,
            width: 2,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: nuevo
                        ? tema.colorScheme.surfaceContainerHighest
                        : color.withValues(alpha: seleccionado ? 1 : 0.25),
                    foregroundColor: seleccionado
                        ? tema.colorScheme.onPrimary
                        : tema.colorScheme.onSurface,
                    child: nuevo
                        ? const Icon(Icons.add, size: 20)
                        : Text(
                      inicial,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    nombre,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: tema.textTheme.labelMedium?.copyWith(
                      fontWeight:
                      seleccionado ? FontWeight.w800 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Un producto de la compra: cantidad y precio se editan aquí mismo.
class _TarjetaLinea extends StatefulWidget {
  const _TarjetaLinea({
    super.key,
    required this.linea,
    required this.esCompra,
    required this.onCambio,
    required this.onQuitar,
  });

  final LineaEditable linea;
  final bool esCompra;
  final ValueChanged<LineaEditable> onCambio;
  final VoidCallback onQuitar;

  @override
  State<_TarjetaLinea> createState() => _TarjetaLineaState();
}

class _TarjetaLineaState extends State<_TarjetaLinea> {
  late final TextEditingController _costo;

  LineaEditable get _l => widget.linea;

  @override
  void initState() {
    super.initState();
    _costo = TextEditingController(
      text: _l.costo == 0 ? '' : separarMiles(_l.costo),
    );
  }

  @override
  void dispose() {
    _costo.dispose();
    super.dispose();
  }

  void _cambiarModo(bool porCaja) {
    if (porCaja == _l.costoEsPorCaja) return;
    HapticFeedback.selectionClick();
    final convertido = porCaja
        ? _l.costo * _l.porCaja
        : costoUnidadDesdeCaja(_l.costo, _l.porCaja);
    _costo.text = convertido == 0 ? '' : separarMiles(convertido);
    widget.onCambio(_l.copiar(costo: convertido, costoEsPorCaja: porCaja));
  }

  Future<void> _escribir({
    required String titulo,
    required int actual,
    required ValueChanged<int> onListo,
  }) async {
    final control = TextEditingController(text: actual == 0 ? '' : '$actual');
    final valor = await showDialog<int>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: Text(titulo),
        content: CampoEntero(controlador: control, etiqueta: 'Cantidad'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(contexto).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(contexto).pop(leerEntero(control.text) ?? 0),
            child: const Text('Listo'),
          ),
        ],
      ),
    );
    if (valor != null) onListo(valor);
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final l = _l;
    final producto = l.item.producto;
    final porCajas = l.porCaja > 1;
    final sinPrecio = widget.esCompra && l.costo == 0;
    final excede = !widget.esCompra && l.unidades > l.item.stock;
    final cambioCosto = widget.esCompra &&
        l.costo > 0 &&
        producto.costoUnitario > 0 &&
        l.costoUnitario != producto.costoUnitario;
    final alerta = sinPrecio || excede || l.unidades == 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 14),
      decoration: BoxDecoration(
        color: tema.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: alerta
              ? tema.colorScheme.error.withValues(alpha: 0.6)
              : Colors.transparent,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _nombreProducto(producto),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: tema.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(
                tooltip: 'Quitar',
                onPressed: widget.onQuitar,
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          Text(
            'Hay ${describirUnidades(l.item.stock, l.porCaja)} en inventario',
            style: tema.textTheme.bodySmall
                ?.copyWith(color: tema.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 12),

          // Cantidad
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              if (porCajas)
                _Paso(
                  etiqueta: 'Cajas de ${l.porCaja}',
                  valor: l.cajas,
                  onCambio: (v) => widget.onCambio(l.copiar(cajas: v)),
                  onEscribir: () => _escribir(
                    titulo: 'Cajas de ${l.porCaja}',
                    actual: l.cajas,
                    onListo: (v) => widget.onCambio(l.copiar(cajas: v)),
                  ),
                ),
              _Paso(
                etiqueta: porCajas ? 'Unidades sueltas' : 'Unidades',
                valor: l.sueltas,
                onCambio: (v) => widget.onCambio(l.copiar(sueltas: v)),
                onEscribir: () => _escribir(
                  titulo: porCajas ? 'Unidades sueltas' : 'Unidades',
                  actual: l.sueltas,
                  onListo: (v) => widget.onCambio(l.copiar(sueltas: v)),
                ),
              ),
            ],
          ),

          // Precio
          if (widget.esCompra) ...[
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    controller: _costo,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FormateadorMiles()],
                    style: const TextStyle(fontWeight: FontWeight.w700),
                    decoration: InputDecoration(
                      labelText: l.costoEsPorCaja && porCajas
                          ? 'Precio de la caja'
                          : 'Precio de la unidad',
                      prefixText: r'$ ',
                      isDense: true,
                      errorText: sinPrecio ? 'Falta el precio' : null,
                    ),
                    onChanged: (texto) =>
                        widget.onCambio(l.copiar(costo: leerEntero(texto) ?? 0)),
                  ),
                ),
                if (porCajas) ...[
                  const SizedBox(width: 8),
                  SegmentedButton<bool>(
                    showSelectedIcon: false,
                    style: const ButtonStyle(
                      visualDensity: VisualDensity.compact,
                    ),
                    segments: const [
                      ButtonSegment(value: true, label: Text('Caja')),
                      ButtonSegment(value: false, label: Text('Und')),
                    ],
                    selected: {l.costoEsPorCaja},
                    onSelectionChanged: (s) => _cambiarModo(s.first),
                  ),
                ],
              ],
            ),
          ],
          if (excede)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Solo hay ${l.item.stock} para devolver.',
                style: TextStyle(color: tema.colorScheme.error),
              ),
            ),
          const SizedBox(height: 12),

          // Resumen de la línea
          Row(
            children: [
              Expanded(
                child: Text(
                  [
                    describirUnidades(l.unidades, l.porCaja),
                    if (l.costoUnitario > 0)
                      '${formatoPesos(l.costoUnitario)} c/u',
                    if (cambioCosto)
                      'antes ${formatoPesos(producto.costoUnitario)}',
                  ].join(' · '),
                  style: tema.textTheme.bodySmall
                      ?.copyWith(color: tema.colorScheme.onSurfaceVariant),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Text(
                  formatoPesos(l.subtotal),
                  style: tema.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: tema.colorScheme.primary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// − número + (tocar el número deja escribirlo).
/// Compara lo que llegó con lo que se pidió en "Qué pedir".
class _FrenteAlPedido extends StatelessWidget {
  const _FrenteAlPedido({required this.diferencias});

  final List<String> diferencias;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cuadra = diferencias.isEmpty;
    final color = cuadra ? Colores70zo.verde : Colores70zo.naranja;
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(Radios70zo.pequeno),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            cuadra ? Icons.check_circle_rounded : Icons.compare_arrows_rounded,
            color: color,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  cuadra
                      ? 'Llegó lo mismo que pediste'
                      : 'No coincide con lo que pediste',
                  style: TextStyle(color: color, fontWeight: FontWeight.w800),
                ),
                for (final texto in diferencias)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(texto, style: tema.textTheme.bodySmall),
                  ),
                if (!cuadra)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      'Corrige las cantidades a lo que llegó. La diferencia '
                      'queda anotada en la compra.',
                      style: tema.textTheme.bodySmall?.copyWith(
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Paso extends StatelessWidget {
  const _Paso({
    required this.etiqueta,
    required this.valor,
    required this.onCambio,
    required this.onEscribir,
  });

  final String etiqueta;
  final int valor;
  final ValueChanged<int> onCambio;
  final VoidCallback onEscribir;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(etiqueta, style: tema.textTheme.labelMedium),
        const SizedBox(height: 4),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: tema.colorScheme.outlineVariant),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: valor > 0
                    ? () {
                  HapticFeedback.selectionClick();
                  onCambio(valor - 1);
                }
                    : null,
                icon: const Icon(Icons.remove),
              ),
              InkWell(
                onTap: onEscribir,
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 44,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 150),
                    transitionBuilder: (hijo, animacion) =>
                        ScaleTransition(scale: animacion, child: hijo),
                    child: Text(
                      '$valor',
                      key: ValueKey(valor),
                      textAlign: TextAlign.center,
                      style: tema.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: tema.colorScheme.primary,
                      ),
                    ),
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: () {
                  HapticFeedback.selectionClick();
                  onCambio(valor + 1);
                },
                icon: const Icon(Icons.add),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Una de las tres formas de pago: contado, fiada o abono.
class _TarjetaPago extends StatelessWidget {
  const _TarjetaPago({
    required this.forma,
    required this.seleccionada,
    required this.onTap,
  });

  final FormaPago forma;
  final bool seleccionada;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final color = forma.color;
    return AnimatedScale(
      scale: seleccionada ? 1 : 0.96,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutBack,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        height: 128,
        decoration: BoxDecoration(
          color: seleccionada
              ? color.withValues(alpha: 0.18)
              : tema.colorScheme.surfaceContainer,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: seleccionada ? color : Colors.transparent,
            width: 2,
          ),
          boxShadow: seleccionada
              ? [
            BoxShadow(
              color: color.withValues(alpha: 0.25),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ]
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: seleccionada
                          ? color
                          : color.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      forma.icono,
                      size: 22,
                      color: seleccionada ? Colors.black : color,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    forma.titulo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tema.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: seleccionada ? color : null,
                    ),
                  ),
                  Text(
                    forma.ayuda,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: tema.textTheme.bodySmall?.copyWith(
                      fontSize: 11,
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Cuánto se paga hoy y cuánto queda debiendo, con una barra de avance.
class _ResumenPago extends StatelessWidget {
  const _ResumenPago({
    required this.total,
    required this.pagado,
    required this.forma,
  });

  final int total;
  final int pagado;
  final FormaPago forma;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final debe = pagado >= total ? 0 : total - pagado;
    final avance = total == 0 ? 0.0 : (pagado / total).clamp(0.0, 1.0);
    final pagadaCompleta = total > 0 && debe == 0;
    final color = pagadaCompleta ? FormaPago.contado.color : forma.color;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _Monto(
                  titulo: 'Pagas hoy',
                  valor: pagado,
                  color: FormaPago.contado.color,
                ),
              ),
              Container(
                width: 1,
                height: 36,
                color: tema.colorScheme.outlineVariant,
              ),
              Expanded(
                child: _Monto(
                  titulo: 'Quedas debiendo',
                  valor: debe,
                  color: debe > 0
                      ? FormaPago.fiado.color
                      : tema.colorScheme.onSurfaceVariant,
                  alFinal: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: avance),
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOutCubic,
              builder: (context, valor, _) => LinearProgressIndicator(
                value: valor,
                minHeight: 10,
                color: FormaPago.contado.color,
                backgroundColor: FormaPago.fiado.color.withValues(alpha: 0.35),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                pagadaCompleta
                    ? Icons.check_circle_rounded
                    : Icons.info_outline_rounded,
                size: 16,
                color: color,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  total == 0
                      ? 'Agrega productos para ver el total.'
                      : pagadaCompleta
                      ? 'Factura pagada completa.'
                      : 'Podrás abonar después desde Compras.',
                  style: tema.textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Monto extends StatelessWidget {
  const _Monto({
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
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: FittedBox(
            key: ValueKey(valor),
            fit: BoxFit.scaleDown,
            child: Text(
              formatoPesos(valor),
              style: tema.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Barra fija abajo con el total de la factura y el botón de guardar.
class _BarraTotal extends StatelessWidget {
  const _BarraTotal({
    required this.esCompra,
    required this.total,
    required this.productos,
    required this.unidades,
    required this.falta,
    required this.guardando,
    required this.onGuardar,
    required this.forma,
    required this.pagado,
  });

  final FormaPago? forma;
  final int pagado;
  final bool esCompra;
  final int total;
  final int productos;
  final int unidades;
  final String? falta;
  final bool guardando;
  final VoidCallback onGuardar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Material(
      color: tema.colorScheme.surfaceContainer,
      elevation: 8,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          esCompra ? 'Total de la factura' : 'Total devuelto',
                          style: tema.textTheme.labelLarge?.copyWith(
                            color: tema.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          '$productos '
                              '${productos == 1 ? 'producto' : 'productos'} · '
                              '$unidades und',
                          style: tema.textTheme.bodySmall?.copyWith(
                            color: tema.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Text(
                      formatoPesos(total),
                      key: ValueKey(total),
                      style: tema.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: tema.colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
              if (forma != null && falta == null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Row(
                    children: [
                      Icon(forma!.icono, size: 16, color: forma!.color),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          switch (forma!) {
                            FormaPago.contado => 'De contado',
                            FormaPago.fiado =>
                            'Fiada · debes ${formatoPesos(total)}',
                            FormaPago.abono =>
                            'Abonas ${formatoPesos(pagado)} · debes '
                                '${formatoPesos(total - pagado)}',
                          },
                          style: TextStyle(
                            color: forma!.color,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              if (falta != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    // Es una guía de lo que falta, no un error: sin rojo.
                    falta!,
                    style: TextStyle(
                      color: tema.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: falta == null && !guardando ? onGuardar : null,
                  icon: guardando
                      ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                      : const Icon(Icons.check),
                  label: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Text(
                      esCompra ? 'Guardar compra' : 'Guardar devolución',
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Un paso de la compra, en su propia tarjeta.
class _Tarjeta extends StatelessWidget {
  const _Tarjeta({
    required this.numero,
    required this.titulo,
    required this.children,
    this.detalle,
  });

  final int numero;
  final String titulo;
  final String? detalle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
      decoration: BoxDecoration(
        color: tema.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: tema.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Titulo(numero: numero, texto: titulo, detalle: detalle),
          ...children,
        ],
      ),
    );
  }
}
