import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/adaptable.dart';
import '../../core/errores.dart';
import '../../core/utils/formato.dart';
import '../../core/widgets/campos.dart';
import '../acceso/acceso_providers.dart';
import '../ajustes/ajustes_providers.dart';
import '../pedido/calculos_pedido.dart';
import '../pedido/pedido_providers.dart';
import 'calculos.dart';
import 'exportar_productos.dart';
import 'fotos_productos.dart';
import 'inventario_providers.dart';
import 'productos_repository.dart';
import 'widgets_inventario.dart';

enum _Filtro { todos, porAgotarse, agotados }

/// Colores para distinguir las categorías.
const _coloresCategoria = [
  Color(0xFFFFB020),
  Color(0xFF4FC3F7),
  Color(0xFFB388FF),
  Color(0xFF4ADE80),
  Color(0xFFFF8A65),
  Color(0xFFF06292),
  Color(0xFFFFD54F),
  Color(0xFF80CBC4),
];

Color _colorCategoria(ProductoConStock item) =>
    _coloresCategoria[item.categoria.orden.abs() % _coloresCategoria.length];

class PantallaInventario extends ConsumerStatefulWidget {
  const PantallaInventario({super.key});

  @override
  ConsumerState<PantallaInventario> createState() =>
      _PantallaInventarioState();
}

class _PantallaInventarioState extends ConsumerState<PantallaInventario> {
  final _buscador = TextEditingController();
  String _busqueda = '';
  _Filtro _filtro = _Filtro.todos;
  String? _categoriaId;
  bool _verInactivos = false;

  @override
  void dispose() {
    _buscador.dispose();
    super.dispose();
  }

  bool _coincide(ProductoConStock item) {
    if (_categoriaId != null && item.categoria.id != _categoriaId) {
      return false;
    }
    if (_busqueda.isEmpty) return true;
    final texto = '${item.producto.nombre} ${item.producto.presentacion} '
        '${item.categoria.nombre}'
        .toLowerCase();
    return _busqueda
        .toLowerCase()
        .split(' ')
        .where((palabra) => palabra.isNotEmpty)
        .every(texto.contains);
  }

  bool _pasaFiltro(ProductoConStock item) => switch (_filtro) {
    _Filtro.todos => true,
    _Filtro.porAgotarse =>
    !item.sinConteoInicial && item.estado == EstadoStock.bajo,
    _Filtro.agotados =>
    !item.sinConteoInicial && item.estado == EstadoStock.agotado,
  };

  Future<void> _exportarExcel(
    List<ProductoConStock> productos,
    bool esAdmin,
  ) async {
    final mensajero = ScaffoldMessenger.of(context);
    final discoteca =
        ref.read(configuracionProvider).value?.nombreDiscoteca ?? '70zo';
    try {
      await compartirExcelProductos(
        productos,
        discoteca: discoteca,
        esAdmin: esAdmin,
      );
    } catch (error) {
      mensajero.showSnackBar(
        SnackBar(content: Text('No se pudo crear el Excel: $error')),
      );
    }
  }

  void _abrirProducto(ProductoConStock item, bool esAdmin) {
    HapticFeedback.selectionClick();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _HojaProducto(item: item, esAdmin: esAdmin),
    );
  }

  @override
  Widget build(BuildContext context) {
    final productos = ref.watch(productosConStockProvider);
    final esAdmin = ref.watch(esAdminProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Productos'),
        actions: [
          if (esAdmin && (productos.value?.isNotEmpty ?? false))
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: context.esCompacta
                  ? IconButton.filledTonal(
                      tooltip: 'Nuevo producto',
                      onPressed: () => context.go('/inventario/nuevo'),
                      icon: const Icon(Icons.add),
                    )
                  : FilledButton.tonalIcon(
                      onPressed: () => context.go('/inventario/nuevo'),
                      icon: const Icon(Icons.add),
                      label: const Text('Nuevo producto'),
                    ),
            ),
          // Lo demás del inventario: contar, cortesías y pérdidas, etc.
          PopupMenuButton<String>(
            tooltip: 'Más opciones',
            icon: const Icon(Icons.more_vert),
            onSelected: (ruta) => ruta == 'excel'
                ? _exportarExcel(productos.value ?? const [], esAdmin)
                : context.go(ruta),
            itemBuilder: (_) => [
              if (productos.value?.isNotEmpty ?? false)
                const PopupMenuItem(
                  value: 'excel',
                  child: ListTile(
                    leading: Icon(Icons.table_chart_outlined),
                    title: Text('Descargar en Excel'),
                  ),
                ),
              if (esAdmin)
                const PopupMenuItem(
                  value: '/inventario/conteo',
                  child: ListTile(
                    leading: Icon(Icons.fact_check_outlined),
                    title: Text('Contar inventario'),
                  ),
                ),
              const PopupMenuItem(
                value: '/inventario/salidas',
                child: ListTile(
                  leading: Icon(Icons.outbox_outlined),
                  title: Text('Cortesías y pérdidas'),
                ),
              ),
              if (esAdmin) ...const [
                PopupMenuItem(
                  value: '/inventario/categorias',
                  child: ListTile(
                    leading: Icon(Icons.category_outlined),
                    title: Text('Categorías'),
                  ),
                ),
                PopupMenuItem(
                  value: '/inventario/proveedores',
                  child: ListTile(
                    leading: Icon(Icons.storefront_outlined),
                    title: Text('Proveedores'),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: _lista(productos, esAdmin),
    );
  }

  Widget _lista(
      AsyncValue<List<ProductoConStock>> productos,
      bool esAdmin,
      ) {
    return productos.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) =>
          Center(child: Text('No se pudo cargar el inventario: $error')),
      data: (lista) {
        if (lista.isEmpty) return _SinProductos(esAdmin: esAdmin);

        final activos = lista.where((i) => i.producto.activo).toList();
        final inactivos = lista.length - activos.length;
        final visibles =
        lista.where((i) => i.producto.activo || _verInactivos).toList();
        final filtrados =
        visibles.where(_coincide).where(_pasaFiltro).toList();

        int contar(bool Function(ProductoConStock) prueba) =>
            activos.where(prueba).length;
        final porAgotarse = contar(
              (i) => !i.sinConteoInicial && i.estado == EstadoStock.bajo,
        );
        final agotados = contar(
              (i) => !i.sinConteoInicial && i.estado == EstadoStock.agotado,
        );
        // Plata en bodega (a costo), lo que entraría si se vende todo y la
        // ganancia que eso deja. La ganancia solo cuenta los productos que
        // tienen precio de venta.
        final conStock = activos.where((i) => i.stock > 0).toList();
        final valor = conStock.fold<int>(0, (s, i) => s + i.valorCosto);
        final venta = conStock.fold<int>(0, (s, i) => s + i.valorVenta);
        final conPrecio = conStock.where((i) => i.producto.precioVenta > 0);
        final ganancia = conPrecio.fold<int>(
          0,
          (s, i) => s + i.valorVenta - i.valorCosto,
        );
        final sinPrecio = conStock.length - conPrecio.length;

        // Categorías que tienen productos visibles, en su orden.
        final categorias = <String, String>{};
        for (final item in visibles) {
          categorias[item.categoria.id] = item.categoria.nombre;
        }

        return ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: LayoutBuilder(
                builder: (context, medidas) {
                  final tarjetas = <Widget>[
                    // Lo que importa del conteo: cuántos hay que comprar.
                    _TarjetaResumen(
                      titulo: 'Por agotarse',
                      valor: '${porAgotarse + agotados}',
                      icono: Icons.warning_amber_rounded,
                      detalle: agotados > 0
                          ? '$agotados agotados · de ${activos.length}'
                          : activos.length == 1
                              ? 'De 1 producto'
                              : 'De ${activos.length} productos',
                    ),
                    if (esAdmin) ...[
                      _TarjetaResumen(
                        titulo: 'Plata en bodega',
                        valor: formatoPesos(valor),
                        icono: Icons.savings_outlined,
                        detalle: 'Lo que te costó lo que tienes',
                      ),
                      _TarjetaResumen(
                        titulo: 'Si vendes todo',
                        valor: formatoPesos(venta),
                        icono: Icons.point_of_sale_outlined,
                        detalle: sinPrecio == 0
                            ? 'A tu precio de venta'
                            : sinPrecio == 1
                                ? '1 producto sin precio de venta'
                                : '$sinPrecio productos sin precio de venta',
                      ),
                      _TarjetaResumen(
                        titulo: 'Ganancia esperada',
                        valor: formatoPesos(ganancia),
                        icono: Icons.trending_up_rounded,
                        detalle: 'Venta menos costo',
                      ),
                    ],
                  ];
                  // Celular: una sola fila que se desliza de lado, para que
                  // la lista de productos se vea sin bajar tanto.
                  if (medidas.maxWidth < 600 && tarjetas.length > 2) {
                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      clipBehavior: Clip.none,
                      child: IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (var i = 0; i < tarjetas.length; i++) ...[
                              if (i > 0) const SizedBox(width: 10),
                              SizedBox(width: 168, child: tarjetas[i]),
                            ],
                          ],
                        ),
                      ),
                    );
                  }
                  // Una fila en pantallas anchas; de a dos en la tableta.
                  final porFila = medidas.maxWidth >= 760 ? 4 : 2;
                  return Column(
                    children: [
                      for (var i = 0; i < tarjetas.length; i += porFila) ...[
                        if (i > 0) const SizedBox(height: 12),
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (var j = i; j < i + porFila; j++) ...[
                                if (j > i) const SizedBox(width: 12),
                                Expanded(
                                  child: j < tarjetas.length
                                      ? tarjetas[j]
                                      : const SizedBox.shrink(),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
            // Buscar y filtrar: en el computador, en una sola barra.
            LayoutBuilder(
              builder: (context, medidas) {
                final buscador = TextField(
                controller: _buscador,
                decoration: InputDecoration(
                  hintText: 'Buscar producto',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  suffixIcon: _busqueda.isEmpty
                      ? null
                      : IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      _buscador.clear();
                      setState(() => _busqueda = '');
                    },
                  ),
                ),
                onChanged: (texto) => setState(() => _busqueda = texto),
              );
                final chips = <Widget>[
                _chipFiltro('Todas', _Filtro.todos, null),
                _chipFiltro(
                  'Por agotarse',
                  _Filtro.porAgotarse,
                  porAgotarse,
                  color: colorEstado(context, EstadoStock.bajo),
                ),
                _chipFiltro(
                  'Agotados',
                  _Filtro.agotados,
                  agotados,
                  color: colorEstado(context, EstadoStock.agotado),
                ),
                if (esAdmin && inactivos > 0)
                  FilterChip(
                    avatar: const Icon(Icons.visibility_off_outlined, size: 18),
                    label: Text('Desactivados ($inactivos)'),
                    selected: _verInactivos,
                    onSelected: (valor) {
                      HapticFeedback.selectionClick();
                      setState(() => _verInactivos = valor);
                    },
                  ),
              ];
                if (medidas.maxWidth >= 900) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                    child: Row(
                      children: [
                        Expanded(child: buscador),
                        const SizedBox(width: 16),
                        for (final chip in chips)
                          Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: chip,
                          ),
                      ],
                    ),
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                      child: buscador,
                    ),
                    _FilaChips(children: chips),
                  ],
                );
              },
            ),
            if (categorias.length > 1)
              _FilaChips(
                arriba: 0,
                children: [
                  _chipCategoria('Todas las categorías', null),
                  for (final c in categorias.entries)
                    _chipCategoria(c.value, c.key),
                ],
              ),
            const SizedBox(height: 8),
            if (filtrados.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: Text('No hay productos con ese filtro.')),
              ),
            // Computador: una tabla ordenada, fácil de recorrer con la
            // vista. Celular y tableta: tarjetas.
            if (filtrados.isNotEmpty)
              LayoutBuilder(
                builder: (context, medidas) {
                  if (medidas.maxWidth >= 900) {
                    return _TablaProductos(
                      items: filtrados,
                      esAdmin: esAdmin,
                      onTap: (item) => _abrirProducto(item, esAdmin),
                    );
                  }
                  return RejillaAdaptable(
                    anchoMinimo: 380,
                    maxColumnas: 2,
                    espacio: 0,
                    espacioVertical: 0,
                    children: [
                      for (final item in filtrados)
                        _TarjetaProducto(
                          item: item,
                          esAdmin: esAdmin,
                          onTap: () => _abrirProducto(item, esAdmin),
                        ),
                    ],
                  );
                },
              ),
          ],
        );
      },
    );
  }

  Widget _chipFiltro(
      String texto,
      _Filtro filtro,
      int? cantidad, {
        Color? color,
      }) {
    final seleccionado = _filtro == filtro;
    return ChoiceChip(
      avatar: cantidad == null || cantidad == 0 || color == null
          ? null
          : Icon(Icons.circle, size: 10, color: color),
      label: Text(cantidad == null ? texto : '$texto ($cantidad)'),
      selected: seleccionado,
      onSelected: (_) {
        HapticFeedback.selectionClick();
        setState(() => _filtro = filtro);
      },
    );
  }

  Widget _chipCategoria(String texto, String? categoriaId) {
    return ChoiceChip(
      label: Text(texto),
      selected: _categoriaId == categoriaId,
      onSelected: (_) {
        HapticFeedback.selectionClick();
        setState(() => _categoriaId = categoriaId);
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Piezas de la pantalla
// ---------------------------------------------------------------------------

class _FilaChips extends StatelessWidget {
  const _FilaChips({required this.children, this.arriba = 12});

  final List<Widget> children;
  final double arriba;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.fromLTRB(16, arriba, 16, 4),
      child: Row(
        children: [
          for (final chip in children)
            Padding(padding: const EdgeInsets.only(right: 8), child: chip),
        ],
      ),
    );
  }
}

class _TarjetaResumen extends StatelessWidget {
  const _TarjetaResumen({
    required this.titulo,
    required this.valor,
    required this.icono,
    this.detalle,
  });

  final String titulo;
  final String valor;
  final IconData icono;

  /// Línea pequeña que explica de dónde sale el número.
  final String? detalle;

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
          if (detalle != null) ...[
            const SizedBox(height: 2),
            Text(
              detalle!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: tema.textTheme.bodySmall?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Etiqueta "24 disponibles" con el color del estado.
class _PildoraStock extends StatelessWidget {
  const _PildoraStock({required this.item});

  final ProductoConStock item;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final String texto;
    final Color color;
    if (item.sinConteoInicial) {
      texto = 'Sin conteo';
      color = tema.colorScheme.onSurfaceVariant;
    } else {
      texto = item.stock == 1 ? '1 disponible' : '${item.stock} disponibles';
      color = colorEstado(context, item.estado);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        texto,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
      ),
    );
  }
}

class _TarjetaProducto extends StatelessWidget {
  const _TarjetaProducto({
    required this.item,
    required this.esAdmin,
    required this.onTap,
  });

  final ProductoConStock item;
  final bool esAdmin;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final producto = item.producto;
    final colorCategoria = _colorCategoria(item);
    final alerta = !item.sinConteoInicial && item.estado != EstadoStock.normal;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
      child: Material(
        color: tema.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: alerta
                    ? colorEstado(context, item.estado).withValues(alpha: 0.5)
                    : tema.colorScheme.outlineVariant.withValues(alpha: 0.4),
              ),
            ),
            child: Row(
              children: [
                FotoProducto(
                  productoId: producto.id,
                  lado: 64,
                  sinFoto: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: colorCategoria.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      iconoCategoria(item.categoria.nombre),
                      color: colorCategoria,
                      size: 32,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              producto.nombre,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: tema.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: producto.activo
                                    ? null
                                    : tema.disabledColor,
                              ),
                            ),
                          ),
                          if (alerta)
                            Icon(
                              Icons.error_outline,
                              size: 18,
                              color: colorEstado(context, item.estado),
                            ),
                        ],
                      ),
                      Text(
                        [
                          if (producto.presentacion.isNotEmpty)
                            producto.presentacion,
                          item.categoria.nombre,
                          if (!producto.activo) 'Desactivado',
                        ].join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tema.textTheme.bodySmall?.copyWith(
                          color: tema.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _PildoraStock(item: item),
                          const Spacer(),
                          // Lo que cuesta y a cómo se vende cada unidad.
                          if (esAdmin &&
                              (producto.costoUnitario > 0 ||
                                  producto.precioVenta > 0))
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                if (producto.precioVenta > 0)
                                  Text(
                                    'Venta c/u ${formatoPesos(producto.precioVenta)}',
                                    style: tema.textTheme.titleSmall
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                if (producto.costoUnitario > 0)
                                  Text(
                                    'Costo c/u ${formatoPesos(producto.costoUnitario)}',
                                    style: tema.textTheme.bodySmall?.copyWith(
                                      color: tema.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                              ],
                            ),
                        ],
                      ),
                    ],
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

class _SinProductos extends StatelessWidget {
  const _SinProductos({required this.esAdmin});

  final bool esAdmin;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.liquor_outlined,
              size: 56,
              color: tema.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              esAdmin
                  ? 'Todavía no hay productos. Crea los licores y bebidas que '
                  'vende la discoteca y anota cuántas tienes de cada uno.'
                  : 'Todavía no hay productos. El administrador debe crearlos.',
              textAlign: TextAlign.center,
            ),
            if (esAdmin) ...[
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => context.go('/inventario/nuevo'),
                icon: const Icon(Icons.add),
                label: const Text('Crear el primer producto'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Hoja del producto (al tocar una tarjeta)
// ---------------------------------------------------------------------------

class _HojaProducto extends ConsumerStatefulWidget {
  const _HojaProducto({required this.item, required this.esAdmin});

  final ProductoConStock item;
  final bool esAdmin;

  @override
  ConsumerState<_HojaProducto> createState() => _HojaProductoState();
}

class _HojaProductoState extends ConsumerState<_HojaProducto> {
  late int _cantidad =
  widget.item.sinConteoInicial ? 0 : widget.item.stock.clamp(0, 999999);
  bool _guardando = false;

  int get _original =>
      widget.item.sinConteoInicial ? -1 : widget.item.stock.clamp(0, 999999);

  bool get _cambio => _cantidad != _original;

  void _sumar(int delta) {
    final nuevo = _cantidad + delta;
    if (nuevo < 0) return;
    HapticFeedback.selectionClick();
    setState(() => _cantidad = nuevo);
  }

  Future<void> _escribirCantidad() async {
    final control = TextEditingController(text: '$_cantidad');
    final valor = await showDialog<int>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: const Text('Cantidad que hay'),
        content: CampoEntero(controlador: control, etiqueta: 'Unidades'),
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
    if (valor != null) setState(() => _cantidad = valor);
  }

  Future<void> _actualizar() async {
    final item = widget.item;
    final diferencia = item.sinConteoInicial ? null : _cantidad - item.stock;
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: Text(
          item.sinConteoInicial ? 'Guardar conteo inicial' : 'Ajustar unidades',
        ),
        content: Text(
          item.sinConteoInicial
              ? 'Se registrará el inventario inicial de '
              '"${item.producto.nombre}" con $_cantidad unidades.'
              : 'La app dice ${item.stock} y contaste $_cantidad '
              '(diferencia ${conSigno(diferencia!)}).\n\n'
              'Se registrará como ajuste por conteo con tu nombre en la '
              'bitácora.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(contexto).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(contexto).pop(true),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
    if (confirmar != true || !mounted) return;

    setState(() => _guardando = true);
    final mensajero = ScaffoldMessenger.of(context);
    final navegador = Navigator.of(context);
    try {
      await ref
          .read(inventarioRepositoryProvider)
          .registrarConteo({item.producto.id: _cantidad});
      navegador.pop();
      mensajero.showSnackBar(
        SnackBar(content: Text('${item.producto.nombre}: $_cantidad unidades')),
      );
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

  void _ir(String ruta) {
    final enrutador = GoRouter.of(context);
    Navigator.of(context).pop();
    enrutador.go(ruta);
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final item = widget.item;
    final producto = item.producto;
    final colorEstadoActual = item.sinConteoInicial
        ? tema.colorScheme.onSurfaceVariant
        : colorEstado(context, item.estado);
    final porSemana = ref.watch(consumoSemanalProvider)?[producto.id];
    final alcance = porSemana == null || item.sinConteoInicial
        ? null
        : textoAlcance(stock: item.stock, promedioSemanal: porSemana);
    final textoVentas = porSemana == null || porSemana <= 0
        ? null
        : 'Se venden ~${formatoPromedio(porSemana)} por semana'
            '${alcance == null ? '' : ' · $alcance'}';

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              producto.nombre,
              style: tema.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            Text(
              [
                if (producto.presentacion.isNotEmpty) producto.presentacion,
                if (widget.esAdmin && producto.costoUnitario > 0)
                  'costo c/u ${formatoPesos(producto.costoUnitario)}',
                if (widget.esAdmin && producto.precioVenta > 0)
                  'venta c/u ${formatoPesos(producto.precioVenta)}',
              ].join(' · '),
              style: tema.textTheme.titleMedium
                  ?.copyWith(color: tema.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: tema.colorScheme.outlineVariant),
              ),
              child: Row(
                children: [
                  Icon(Icons.inventory_2_outlined, color: colorEstadoActual),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.sinConteoInicial
                              ? 'Sin conteo inicial'
                              : 'Cantidad disponible',
                          style: tema.textTheme.titleSmall?.copyWith(
                            color: colorEstadoActual,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (!item.sinConteoInicial &&
                            producto.unidadesPorCaja > 1)
                          Text(
                            describirUnidades(
                              item.stock,
                              producto.unidadesPorCaja,
                            ),
                            style: tema.textTheme.bodySmall,
                          ),
                        if (textoVentas != null)
                          Text(
                            textoVentas,
                            style: tema.textTheme.bodySmall?.copyWith(
                              color: tema.colorScheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (widget.esAdmin)
                    _Contador(
                      cantidad: _cantidad,
                      onMenos: () => _sumar(-1),
                      onMas: () => _sumar(1),
                      onTocar: _escribirCantidad,
                    )
                  else
                    Text(
                      item.sinConteoInicial ? '-' : '${item.stock}',
                      style: tema.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colorEstadoActual,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (widget.esAdmin) ...[
              FilledButton(
                onPressed: _cambio && !_guardando ? _actualizar : null,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Text(
                    item.sinConteoInicial
                        ? 'Guardar conteo inicial'
                        : 'Actualizar unidades',
                  ),
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () =>
                    _ir('/inventario/editar/${producto.id}'),
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Text('Editar producto'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Botones − y + con la cantidad en el medio (tocarla deja escribirla).
class _Contador extends StatelessWidget {
  const _Contador({
    required this.cantidad,
    required this.onMenos,
    required this.onMas,
    required this.onTocar,
  });

  final int cantidad;
  final VoidCallback onMenos;
  final VoidCallback onMas;
  final VoidCallback onTocar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: tema.colorScheme.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: cantidad > 0 ? onMenos : null,
            icon: const Icon(Icons.remove_circle_outline),
          ),
          InkWell(
            onTap: onTocar,
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: 48,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 150),
                transitionBuilder: (hijo, animacion) =>
                    ScaleTransition(scale: animacion, child: hijo),
                child: Text(
                  '$cantidad',
                  key: ValueKey(cantidad),
                  textAlign: TextAlign.center,
                  style: tema.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: tema.colorScheme.primary,
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            onPressed: onMas,
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
    );
  }
}

/// Computador: los productos en una tabla, con lo que cuesta, a cómo se
/// vende y cuánto se gana de cada uno.
class _TablaProductos extends StatefulWidget {
  const _TablaProductos({
    required this.items,
    required this.esAdmin,
    required this.onTap,
  });

  final List<ProductoConStock> items;
  final bool esAdmin;
  final ValueChanged<ProductoConStock> onTap;

  @override
  State<_TablaProductos> createState() => _TablaProductosState();
}

/// Por qué columna se ordena la tabla.
enum _Columna { producto, categoria, hay, costo, venta, ganas }

class _TablaProductosState extends State<_TablaProductos> {
  /// null = el orden de siempre (por categoría).
  _Columna? _orden;
  bool _ascendente = true;

  void _ordenarPor(_Columna columna) {
    HapticFeedback.selectionClick();
    setState(() {
      if (_orden != columna) {
        _orden = columna;
        // Texto de la A a la Z; números del más grande al más pequeño.
        _ascendente =
            columna == _Columna.producto || columna == _Columna.categoria;
      } else if (_ascendente ==
          (columna == _Columna.producto || columna == _Columna.categoria)) {
        _ascendente = !_ascendente;
      } else {
        // Tercer toque: vuelve al orden de siempre.
        _orden = null;
      }
    });
  }

  List<ProductoConStock> get _ordenados {
    final orden = _orden;
    if (orden == null) return widget.items;
    int comparar(ProductoConStock a, ProductoConStock b) => switch (orden) {
          _Columna.producto => a.producto.nombre
              .toLowerCase()
              .compareTo(b.producto.nombre.toLowerCase()),
          _Columna.categoria => a.categoria.nombre
              .toLowerCase()
              .compareTo(b.categoria.nombre.toLowerCase()),
          _Columna.hay => a.stock.compareTo(b.stock),
          _Columna.costo =>
            a.producto.costoUnitario.compareTo(b.producto.costoUnitario),
          _Columna.venta =>
            a.producto.precioVenta.compareTo(b.producto.precioVenta),
          _Columna.ganas => (a.producto.precioVenta -
                  a.producto.costoUnitario)
              .compareTo(b.producto.precioVenta - b.producto.costoUnitario),
        };
    final lista = [...widget.items]
      ..sort((a, b) => _ascendente ? comparar(a, b) : comparar(b, a));
    return lista;
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final esAdmin = widget.esAdmin;
    final items = _ordenados;
    final estiloTitulo = tema.textTheme.labelMedium?.copyWith(
      color: tema.colorScheme.onSurfaceVariant,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.4,
    );
    Widget celda(int flex, Widget hijo, {bool derecha = false}) => Expanded(
          flex: flex,
          child: Align(
            alignment: derecha ? Alignment.centerRight : Alignment.centerLeft,
            child: hijo,
          ),
        );
    Widget titulo(
      int flex,
      String texto,
      _Columna columna, {
      bool derecha = false,
    }) {
      final activa = _orden == columna;
      final color =
          activa ? tema.colorScheme.primary : estiloTitulo?.color;
      return celda(
        flex,
        derecha: derecha,
        Tooltip(
          message: 'Ordenar por ${texto.toLowerCase()}',
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => _ordenarPor(columna),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(texto, style: estiloTitulo?.copyWith(color: color)),
                  const SizedBox(width: 2),
                  Icon(
                    activa
                        ? (_ascendente
                            ? Icons.arrow_upward_rounded
                            : Icons.arrow_downward_rounded)
                        : Icons.unfold_more_rounded,
                    size: 14,
                    color: activa ? color : color?.withValues(alpha: 0.5),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      decoration: BoxDecoration(
        color: tema.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: tema.colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            color: tema.colorScheme.surfaceContainer,
            padding: const EdgeInsets.fromLTRB(16, 10, 20, 10),
            child: Row(
              children: [
                titulo(5, 'PRODUCTO', _Columna.producto),
                titulo(3, 'CATEGORÍA', _Columna.categoria),
                titulo(3, 'HAY', _Columna.hay),
                if (esAdmin) ...[
                  titulo(2, 'COSTO C/U', _Columna.costo, derecha: true),
                  titulo(2, 'VENTA C/U', _Columna.venta, derecha: true),
                  titulo(2, 'GANAS C/U', _Columna.ganas, derecha: true),
                ],
                const SizedBox(width: 32),
              ],
            ),
          ),
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0)
              Divider(height: 1, color: tema.colorScheme.outlineVariant),
            _FilaTabla(
              item: items[i],
              esAdmin: esAdmin,
              celda: celda,
              onTap: () => widget.onTap(items[i]),
            ),
          ],
        ],
      ),
    );
  }
}

class _FilaTabla extends StatelessWidget {
  const _FilaTabla({
    required this.item,
    required this.esAdmin,
    required this.celda,
    required this.onTap,
  });

  final ProductoConStock item;
  final bool esAdmin;
  final Widget Function(int flex, Widget hijo, {bool derecha}) celda;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final producto = item.producto;
    final color = _colorCategoria(item);
    final ganancia = producto.precioVenta - producto.costoUnitario;
    final conGanancia =
        producto.precioVenta > 0 && producto.costoUnitario > 0;
    const verde = Color(0xFF4ADE80);
    final apagado = tema.colorScheme.onSurfaceVariant;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
        child: Row(
          children: [
            celda(
              5,
              Row(
                children: [
                  FotoProducto(
                    productoId: producto.id,
                    lado: 40,
                    sinFoto: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        iconoCategoria(item.categoria.nombre),
                        color: color,
                        size: 22,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          producto.nombre,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: producto.activo ? null : tema.disabledColor,
                          ),
                        ),
                        Text(
                          [
                            if (producto.presentacion.isNotEmpty)
                              producto.presentacion,
                            if (producto.unidadesPorCaja > 1)
                              'caja x${producto.unidadesPorCaja}',
                            if (!producto.activo) 'Desactivado',
                          ].join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: tema.textTheme.bodySmall
                              ?.copyWith(color: apagado),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            celda(
              3,
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.circle, size: 9, color: color),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      item.categoria.nombre,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            celda(3, _PildoraStock(item: item)),
            if (esAdmin) ...[
              celda(
                2,
                Text(
                  producto.costoUnitario == 0
                      ? '—'
                      : formatoPesos(producto.costoUnitario),
                  style: TextStyle(color: apagado),
                ),
                derecha: true,
              ),
              celda(
                2,
                Text(
                  producto.precioVenta == 0
                      ? 'Sin precio'
                      : formatoPesos(producto.precioVenta),
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: producto.precioVenta == 0
                        ? tema.colorScheme.error
                        : null,
                  ),
                ),
                derecha: true,
              ),
              celda(
                2,
                Text(
                  conGanancia
                      ? '${formatoPesos(ganancia)} · '
                          '${(ganancia * 100 / producto.precioVenta).round()} %'
                      : '—',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: !conGanancia
                        ? apagado
                        : ganancia < 0
                            ? tema.colorScheme.error
                            : verde,
                  ),
                ),
                derecha: true,
              ),
            ],
            SizedBox(
              width: 32,
              child: Icon(Icons.chevron_right, color: apagado),
            ),
          ],
        ),
      ),
    );
  }
}
