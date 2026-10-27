import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/errores.dart';
import '../../core/utils/formato.dart';
import '../../core/widgets/campos.dart';
import '../acceso/acceso_providers.dart';
import '../compras/selector_producto.dart';
import '../inventario/calculos.dart';
import '../inventario/inventario_providers.dart';
import '../inventario/productos_repository.dart';
import '../inventario/tipo_movimiento.dart';
import 'salidas_providers.dart';
import 'salidas_repository.dart';
import 'widgets_salidas.dart';

class _Linea {
  const _Linea(this.item, this.unidades);

  final ProductoConStock item;
  final int unidades;
}

class PantallaNuevaSalida extends ConsumerStatefulWidget {
  const PantallaNuevaSalida({super.key});

  @override
  ConsumerState<PantallaNuevaSalida> createState() =>
      _PantallaNuevaSalidaState();
}

class _PantallaNuevaSalidaState extends ConsumerState<PantallaNuevaSalida> {
  final _responsable = TextEditingController();
  final _motivo = TextEditingController();
  final _lineas = <_Linea>[];
  TipoMovimiento _tipo = TipoMovimiento.cortesia;
  bool _guardando = false;

  @override
  void dispose() {
    _responsable.dispose();
    _motivo.dispose();
    super.dispose();
  }

  Future<void> _agregar(List<ProductoConStock> productos) async {
    final item = await elegirProducto(
      context,
      productos: productos,
      excluir: {for (final l in _lineas) l.item.producto.id},
    );
    if (item == null || !mounted) return;
    final unidades = await _pedirUnidades(item);
    if (unidades != null) setState(() => _lineas.add(_Linea(item, unidades)));
  }

  Future<int?> _pedirUnidades(ProductoConStock item, {int? inicial}) {
    return showDialog<int>(
      context: context,
      builder: (_) => _DialogoUnidades(item: item, inicial: inicial),
    );
  }

  Future<void> _guardar() async {
    setState(() => _guardando = true);
    final mensajero = ScaffoldMessenger.of(context);
    try {
      await ref.read(salidasRepositoryProvider).registrar(
            tipo: _tipo,
            motivo: _motivo.text,
            responsable: _responsable.text,
            lineas: [
              for (final l in _lineas)
                LineaSalida(productoId: l.item.producto.id, unidades: l.unidades),
            ],
          );
      mensajero.showSnackBar(
        SnackBar(content: Text('${_tipo.etiqueta} registrada.')),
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
    final esAdmin = ref.watch(esAdminProvider);
    final productos = ref.watch(productosConStockProvider).value ?? const [];
    final unidades = _lineas.fold<int>(0, (s, l) => s + l.unidades);
    final costo = _lineas.fold<int>(
      0,
      (s, l) => s + l.unidades * l.item.producto.costoUnitario,
    );
    final venta = _lineas.fold<int>(
      0,
      (s, l) => s + l.unidades * l.item.producto.precioVenta,
    );
    final puedeGuardar =
        !_guardando && _lineas.isNotEmpty && _motivo.text.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('Registrar salida')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text('¿Qué tipo de salida es?', style: tema.textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final tipo in TipoMovimiento.salidas)
                ChoiceChip(
                  avatar: Icon(iconoSalida(tipo), size: 18),
                  label: Text(tipo.etiqueta),
                  selected: _tipo == tipo,
                  onSelected: (_) => setState(() => _tipo = tipo),
                ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _responsable,
            decoration: InputDecoration(
              labelText: _tipo == TipoMovimiento.cortesia
                  ? 'Para quién (opcional)'
                  : 'Responsable (opcional)',
              hintText: ejemploResponsable(_tipo),
            ),
            textCapitalization: TextCapitalization.sentences,
            maxLength: 60,
          ),
          TextField(
            controller: _motivo,
            decoration: InputDecoration(
              labelText: 'Motivo',
              hintText: ejemploMotivo(_tipo),
            ),
            textCapitalization: TextCapitalization.sentences,
            maxLength: 150,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 8),
          Text('Productos', style: tema.textTheme.titleMedium),
          for (var i = 0; i < _lineas.length; i++)
            Card(
              child: ListTile(
                title: Text(_nombre(_lineas[i].item)),
                subtitle: Text(
                  describirUnidades(
                    _lineas[i].unidades,
                    _lineas[i].item.producto.unidadesPorCaja,
                  ),
                ),
                onTap: () async {
                  final nuevas = await _pedirUnidades(
                    _lineas[i].item,
                    inicial: _lineas[i].unidades,
                  );
                  if (nuevas != null) {
                    setState(() => _lineas[i] = _Linea(_lineas[i].item, nuevas));
                  }
                },
                trailing: IconButton(
                  tooltip: 'Quitar',
                  icon: const Icon(Icons.close),
                  onPressed: () => setState(() => _lineas.removeAt(i)),
                ),
              ),
            ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: productos.isEmpty ? null : () => _agregar(productos),
            icon: const Icon(Icons.add),
            label: const Text('Agregar producto'),
          ),
          if (_lineas.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              [
                '$unidades unidades',
                if (esAdmin) 'costo ${formatoPesos(costo)}',
                if (esAdmin) 'se dejan de vender ${formatoPesos(venta)}',
              ].join(' · '),
              style: tema.textTheme.titleSmall,
            ),
          ],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: puedeGuardar ? _guardar : null,
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Text('Guardar salida'),
            ),
          ),
        ],
      ),
    );
  }

  String _nombre(ProductoConStock item) => item.producto.presentacion.isEmpty
      ? item.producto.nombre
      : '${item.producto.nombre} · ${item.producto.presentacion}';
}

class _DialogoUnidades extends StatefulWidget {
  const _DialogoUnidades({required this.item, this.inicial});

  final ProductoConStock item;
  final int? inicial;

  @override
  State<_DialogoUnidades> createState() => _DialogoUnidadesState();
}

class _DialogoUnidadesState extends State<_DialogoUnidades> {
  late final _cajas = TextEditingController();
  late final _sueltas = TextEditingController(
    text: widget.inicial == null ? '' : '${widget.inicial}',
  );

  int get _porCaja => widget.item.producto.unidadesPorCaja;

  int get _unidades => totalContado(
        cajas: _porCaja > 1 ? leerEntero(_cajas.text) ?? 0 : 0,
        sueltas: leerEntero(_sueltas.text) ?? 0,
        unidadesPorCaja: _porCaja,
      );

  @override
  void dispose() {
    _cajas.dispose();
    _sueltas.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final stock = widget.item.stock;
    final unidades = _unidades;
    final excede = unidades > stock;
    void refrescar(String _) => setState(() {});

    return AlertDialog(
      title: Text(widget.item.producto.nombre),
      content: Column(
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
                  etiqueta: 'Unidades',
                  onChanged: refrescar,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (excede)
            Text(
              'No puedes sacar más de lo que hay ($stock).',
              style: TextStyle(color: tema.colorScheme.error),
            )
          else if (unidades > 0)
            Text('Salen ${describirUnidades(unidades, _porCaja)}'),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: unidades > 0 && !excede
              ? () => Navigator.of(context).pop(unidades)
              : null,
          child: const Text('Listo'),
        ),
      ],
    );
  }
}
