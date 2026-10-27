import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/database.dart';
import '../../core/errores.dart';
import '../../core/utils/formato.dart';
import '../../core/widgets/campos.dart';
import '../inventario/calculos.dart';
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
  final _lineas = <LineaEditable>[];
  String? _proveedorId;
  bool _guardando = false;

  bool get _esCompra => widget.tipo == TipoCompra.compra;

  @override
  void initState() {
    super.initState();
    final inicial = widget.inicial;
    if (inicial == null) return;
    _proveedorId = inicial.proveedorId;
    for (final (item, unidades) in inicial.lineas) {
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

  Future<void> _agregarLinea(List<ProductoConStock> productos) async {
    final item = await elegirProducto(
      context,
      productos: productos,
      excluir: {for (final l in _lineas) l.item.producto.id},
    );
    if (item == null || !mounted) return;
    final linea = await _editarLinea(item: item);
    if (linea != null) setState(() => _lineas.add(linea));
  }

  Future<LineaEditable?> _editarLinea({
    required ProductoConStock item,
    LineaEditable? inicial,
  }) {
    return showDialog<LineaEditable>(
      context: context,
      builder: (_) => _DialogoLinea(
        item: item,
        inicial: inicial,
        esCompra: _esCompra,
      ),
    );
  }

  Future<void> _guardar() async {
    setState(() => _guardando = true);
    final mensajero = ScaffoldMessenger.of(context);
    try {
      await ref.read(comprasRepositoryProvider).registrar(
            tipo: widget.tipo,
            proveedorId: _proveedorId,
            lineas: [for (final l in _lineas) l.aLineaNueva()],
            numeroFactura: _factura.text,
            nota: _nota.text,
          );
      mensajero.showSnackBar(
        SnackBar(
          content: Text(
            _esCompra
                ? 'Compra registrada. El inventario ya la incluye.'
                : 'Devolución registrada.',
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

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final proveedores = ref.watch(proveedoresProvider).value ?? const [];
    final productos = ref.watch(productosConStockProvider).value ?? const [];
    final activos = proveedores
        .where((p) => p.activo || p.id == _proveedorId)
        .toList();
    final total = _lineas.fold<int>(0, (suma, l) => suma + l.subtotal);

    return Scaffold(
      appBar: AppBar(
        title: Text(_esCompra ? 'Registrar compra' : 'Devolución al proveedor'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  key: ValueKey(_proveedorId),
                  initialValue: _proveedorId,
                  decoration: const InputDecoration(labelText: 'Proveedor'),
                  items: [
                    for (final Proveedor p in activos)
                      DropdownMenuItem(value: p.id, child: Text(p.nombre)),
                  ],
                  onChanged: (valor) => setState(() => _proveedorId = valor),
                ),
              ),
              IconButton(
                tooltip: 'Nuevo proveedor',
                icon: const Icon(Icons.add_business_outlined),
                onPressed: _nuevoProveedor,
              ),
            ],
          ),
          if (_esCompra)
            TextFormField(
              controller: _factura,
              decoration: const InputDecoration(
                labelText: 'Número de factura o remisión (opcional)',
              ),
              maxLength: 30,
            ),
          const SizedBox(height: 16),
          Text('Productos', style: tema.textTheme.titleMedium),
          if (_lineas.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                _esCompra
                    ? 'Agrega los productos que llegaron.'
                    : 'Agrega los productos que devuelves.',
                style: TextStyle(color: tema.colorScheme.onSurfaceVariant),
              ),
            ),
          for (var i = 0; i < _lineas.length; i++)
            _FilaLinea(
              linea: _lineas[i],
              esCompra: _esCompra,
              onEditar: () async {
                final editada = await _editarLinea(
                  item: _lineas[i].item,
                  inicial: _lineas[i],
                );
                if (editada != null) setState(() => _lineas[i] = editada);
              },
              onQuitar: () => setState(() => _lineas.removeAt(i)),
            ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: productos.isEmpty ? null : () => _agregarLinea(productos),
            icon: const Icon(Icons.add),
            label: const Text('Agregar producto'),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total', style: tema.textTheme.titleLarge),
              Text(
                formatoPesos(total),
                style: tema.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: tema.colorScheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _nota,
            decoration: InputDecoration(
              labelText: _esCompra ? 'Nota (opcional)' : 'Motivo de la devolución',
            ),
            maxLength: 200,
            maxLines: 2,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _guardando || _lineas.isEmpty || _proveedorId == null
                ? null
                : _guardar,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Text(
                _esCompra ? 'Guardar compra' : 'Guardar devolución',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilaLinea extends StatelessWidget {
  const _FilaLinea({
    required this.linea,
    required this.esCompra,
    required this.onEditar,
    required this.onQuitar,
  });

  final LineaEditable linea;
  final bool esCompra;
  final VoidCallback onEditar;
  final VoidCallback onQuitar;

  @override
  Widget build(BuildContext context) {
    final producto = linea.item.producto;
    final nombre = producto.presentacion.isEmpty
        ? producto.nombre
        : '${producto.nombre} · ${producto.presentacion}';
    return Card(
      child: ListTile(
        onTap: onEditar,
        title: Text(nombre),
        subtitle: Text(
          '${describirUnidades(linea.unidades, linea.porCaja)} · '
          '${formatoPesos(linea.costoUnitario)} c/u',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(formatoPesos(linea.subtotal)),
            IconButton(
              tooltip: 'Quitar',
              icon: const Icon(Icons.close),
              onPressed: onQuitar,
            ),
          ],
        ),
      ),
    );
  }
}

/// Cantidad y costo de un producto de la compra.
class _DialogoLinea extends StatefulWidget {
  const _DialogoLinea({
    required this.item,
    required this.inicial,
    required this.esCompra,
  });

  final ProductoConStock item;
  final LineaEditable? inicial;
  final bool esCompra;

  @override
  State<_DialogoLinea> createState() => _DialogoLineaState();
}

class _DialogoLineaState extends State<_DialogoLinea> {
  late final TextEditingController _cajas;
  late final TextEditingController _sueltas;
  late final TextEditingController _costo;
  late bool _costoEsPorCaja;

  Producto get _producto => widget.item.producto;
  int get _porCaja => _producto.unidadesPorCaja;

  @override
  void initState() {
    super.initState();
    final inicial = widget.inicial;
    _costoEsPorCaja = inicial?.costoEsPorCaja ?? _porCaja > 1;
    _cajas = TextEditingController(
      text: inicial == null || inicial.cajas == 0 ? '' : '${inicial.cajas}',
    );
    _sueltas = TextEditingController(
      text: inicial == null || inicial.sueltas == 0 ? '' : '${inicial.sueltas}',
    );
    final costoSugerido = inicial?.costo ??
        (_costoEsPorCaja
            ? _producto.costoUnitario * _porCaja
            : _producto.costoUnitario);
    _costo = TextEditingController(
      text: costoSugerido == 0 ? '' : separarMiles(costoSugerido),
    );
  }

  @override
  void dispose() {
    _cajas.dispose();
    _sueltas.dispose();
    _costo.dispose();
    super.dispose();
  }

  LineaEditable get _linea => LineaEditable(
        item: widget.item,
        cajas: _porCaja > 1 ? leerEntero(_cajas.text) ?? 0 : 0,
        sueltas: leerEntero(_sueltas.text) ?? 0,
        // En una devolución el valor es el costo actual del producto.
        costo: widget.esCompra
            ? leerEntero(_costo.text) ?? 0
            : _producto.costoUnitario,
        costoEsPorCaja: widget.esCompra && _costoEsPorCaja,
      );

  void _cambiarModoCosto(bool porCaja) {
    final actual = leerEntero(_costo.text) ?? 0;
    final convertido = porCaja ? actual * _porCaja : costoUnidadDesdeCaja(actual, _porCaja);
    setState(() {
      _costoEsPorCaja = porCaja;
      _costo.text = convertido == 0 ? '' : separarMiles(convertido);
    });
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final linea = _linea;
    final stock = widget.item.stock;
    final excedeStock = !widget.esCompra && linea.unidades > stock;
    final valido = linea.unidades > 0 &&
        !excedeStock &&
        (!widget.esCompra || linea.costo > 0);

    final costoNuevo = costoPromedio(
      stockActual: stock,
      costoActual: _producto.costoUnitario,
      unidadesCompradas: linea.unidades,
      costoCompra: linea.costoUnitario,
    );

    void refrescar(String _) => setState(() {});

    return AlertDialog(
      title: Text(
        _producto.presentacion.isEmpty
            ? _producto.nombre
            : '${_producto.nombre} · ${_producto.presentacion}',
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('En inventario: ${describirUnidades(stock, _porCaja)}'),
            const SizedBox(height: 8),
            Row(
              children: [
                if (_porCaja > 1) ...[
                  Expanded(
                    child: CampoEntero(
                      controlador: _cajas,
                      etiqueta: 'Cajas de $_porCaja',
                      onChanged: refrescar,
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: CampoEntero(
                    controlador: _sueltas,
                    etiqueta: _porCaja > 1 ? 'Unidades sueltas' : 'Unidades',
                    onChanged: refrescar,
                  ),
                ),
              ],
            ),
            if (widget.esCompra) ...[
              const SizedBox(height: 16),
              if (_porCaja > 1)
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: true, label: Text('Costo por caja')),
                    ButtonSegment(value: false, label: Text('Por unidad')),
                  ],
                  selected: {_costoEsPorCaja},
                  onSelectionChanged: (s) => _cambiarModoCosto(s.first),
                ),
              const SizedBox(height: 8),
              CampoPesos(
                controlador: _costo,
                etiqueta: _costoEsPorCaja && _porCaja > 1
                    ? 'Costo de la caja'
                    : 'Costo de la unidad',
                onChanged: refrescar,
              ),
            ],
            const SizedBox(height: 16),
            Text(
              '${describirUnidades(linea.unidades, _porCaja)} · '
              'Subtotal ${formatoPesos(linea.subtotal)}',
              style: tema.textTheme.titleSmall,
            ),
            if (widget.esCompra && linea.unidades > 0 && linea.costo > 0)
              Text(
                'Costo por unidad: ${formatoPesos(linea.costoUnitario)}. '
                'Costo promedio queda en ${formatoPesos(costoNuevo)} '
                '(antes ${formatoPesos(_producto.costoUnitario)}).',
                style: TextStyle(color: tema.colorScheme.onSurfaceVariant),
              ),
            if (excedeStock)
              Text(
                'No puedes devolver más de lo que hay ($stock).',
                style: TextStyle(color: tema.colorScheme.error),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: valido ? () => Navigator.of(context).pop(linea) : null,
          child: const Text('Listo'),
        ),
      ],
    );
  }
}
