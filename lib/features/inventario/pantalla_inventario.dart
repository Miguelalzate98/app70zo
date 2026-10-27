import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/formato.dart';
import '../acceso/acceso_providers.dart';
import 'calculos.dart';
import 'inventario_providers.dart';
import 'productos_repository.dart';
import 'widgets_inventario.dart';

enum _Filtro { todos, porAgotarse, agotados, sinConteo }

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
  bool _verInactivos = false;

  @override
  void dispose() {
    _buscador.dispose();
    super.dispose();
  }

  bool _coincide(ProductoConStock item) {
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
        _Filtro.porAgotarse => item.estado == EstadoStock.bajo,
        _Filtro.agotados => item.estado == EstadoStock.agotado,
        _Filtro.sinConteo => item.sinConteoInicial,
      };

  @override
  Widget build(BuildContext context) {
    final productos = ref.watch(productosConStockProvider);
    final esAdmin = ref.watch(esAdminProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventario'),
        actions: [
          IconButton(
            tooltip: 'Salidas sin venta',
            icon: const Icon(Icons.outbox_outlined),
            onPressed: () => context.go('/inventario/salidas'),
          ),
          if (esAdmin)
            IconButton(
              tooltip: 'Registrar compra',
              icon: const Icon(Icons.add_shopping_cart),
              onPressed: () => context.go('/inventario/compras/nueva'),
            ),
          if (esAdmin)
            PopupMenuButton<String>(
              onSelected: (opcion) {
                switch (opcion) {
                  case 'pedido':
                    context.go('/inventario/pedido');
                  case 'compras':
                    context.go('/inventario/compras');
                  case 'proveedores':
                    context.go('/inventario/proveedores');
                  case 'conteo':
                    context.go('/inventario/conteo');
                  case 'categorias':
                    context.go('/inventario/categorias');
                  case 'inactivos':
                    setState(() => _verInactivos = !_verInactivos);
                }
              },
              itemBuilder: (_) => [
                const PopupMenuItem(
                  value: 'pedido',
                  child: ListTile(
                    leading: Icon(Icons.playlist_add_check),
                    title: Text('Pedido sugerido'),
                  ),
                ),
                const PopupMenuItem(
                  value: 'compras',
                  child: ListTile(
                    leading: Icon(Icons.local_shipping_outlined),
                    title: Text('Compras'),
                  ),
                ),
                const PopupMenuItem(
                  value: 'proveedores',
                  child: ListTile(
                    leading: Icon(Icons.storefront_outlined),
                    title: Text('Proveedores'),
                  ),
                ),
                const PopupMenuItem(
                  value: 'conteo',
                  child: ListTile(
                    leading: Icon(Icons.fact_check_outlined),
                    title: Text('Conteo de inventario'),
                  ),
                ),
                const PopupMenuItem(
                  value: 'categorias',
                  child: ListTile(
                    leading: Icon(Icons.category_outlined),
                    title: Text('Categorías'),
                  ),
                ),
                PopupMenuItem(
                  value: 'inactivos',
                  child: ListTile(
                    leading: Icon(
                      _verInactivos ? Icons.visibility_off : Icons.visibility,
                    ),
                    title: Text(
                      _verInactivos
                          ? 'Ocultar desactivados'
                          : 'Mostrar desactivados',
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
      floatingActionButton: esAdmin
          ? FloatingActionButton.extended(
              onPressed: () => context.go('/inventario/nuevo'),
              icon: const Icon(Icons.add),
              label: const Text('Producto'),
            )
          : null,
      body: productos.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) =>
            Center(child: Text('No se pudo cargar el inventario: $error')),
        data: (lista) {
          if (lista.isEmpty) return _SinProductos(esAdmin: esAdmin);

          final visibles = lista
              .where((item) => item.producto.activo || _verInactivos)
              .toList();
          final activos = lista.where((item) => item.producto.activo).toList();
          final filtrados =
              visibles.where(_coincide).where(_pasaFiltro).toList();

          int contar(bool Function(ProductoConStock) prueba) =>
              activos.where(prueba).length;
          final porAgotarse =
              contar((item) => item.estado == EstadoStock.bajo);
          final agotados =
              contar((item) => item.estado == EstadoStock.agotado);
          final sinConteo = contar((item) => item.sinConteoInicial);

          return ListView(
            padding: const EdgeInsets.only(bottom: 96),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: TextField(
                  controller: _buscador,
                  decoration: InputDecoration(
                    hintText: 'Buscar producto',
                    prefixIcon: const Icon(Icons.search),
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
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Row(
                  children: [
                    _chip('Todos', _Filtro.todos),
                    _chip('Por agotarse ($porAgotarse)', _Filtro.porAgotarse),
                    _chip('Agotados ($agotados)', _Filtro.agotados),
                    if (sinConteo > 0)
                      _chip('Sin conteo ($sinConteo)', _Filtro.sinConteo),
                  ],
                ),
              ),
              if (esAdmin && sinConteo > 0)
                _AvisoConteo(cantidad: sinConteo),
              if (filtrados.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: Text('No hay productos con ese filtro.')),
                ),
              ..._agrupados(filtrados, esAdmin),
            ],
          );
        },
      ),
    );
  }

  Widget _chip(String texto, _Filtro filtro) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(texto),
        selected: _filtro == filtro,
        onSelected: (_) => setState(() => _filtro = filtro),
      ),
    );
  }

  List<Widget> _agrupados(List<ProductoConStock> items, bool esAdmin) {
    final widgets = <Widget>[];
    String? categoriaActual;
    for (final item in items) {
      if (item.categoria.id != categoriaActual) {
        categoriaActual = item.categoria.id;
        widgets.add(EncabezadoGrupo(item.categoria.nombre));
      }
      widgets.add(_FilaProducto(item: item, esAdmin: esAdmin));
    }
    return widgets;
  }
}

class _FilaProducto extends StatelessWidget {
  const _FilaProducto({required this.item, required this.esAdmin});

  final ProductoConStock item;
  final bool esAdmin;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final producto = item.producto;
    final detalle = <String>[
      if (producto.presentacion.isNotEmpty) producto.presentacion,
      if (esAdmin && producto.precioVenta > 0)
        formatoPesos(producto.precioVenta),
      if (!producto.activo) 'Desactivado',
    ];

    return ListTile(
      onTap: () => context.go('/inventario/producto/${producto.id}'),
      title: Text(
        producto.nombre,
        style: producto.activo ? null : TextStyle(color: tema.disabledColor),
      ),
      subtitle: detalle.isEmpty ? null : Text(detalle.join(' · ')),
      trailing: item.sinConteoInicial
          ? Text(
              'Sin conteo',
              style: TextStyle(color: tema.colorScheme.onSurfaceVariant),
            )
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${item.stock}',
                  style: tema.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: item.estado == EstadoStock.normal
                        ? null
                        : colorEstado(context, item.estado),
                  ),
                ),
                if (item.estado != EstadoStock.normal)
                  Text(
                    etiquetaEstado(item.estado),
                    style: TextStyle(
                      fontSize: 11,
                      color: colorEstado(context, item.estado),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _AvisoConteo extends StatelessWidget {
  const _AvisoConteo({required this.cantidad});

  final int cantidad;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: ListTile(
        leading: Icon(Icons.fact_check_outlined, color: tema.colorScheme.primary),
        title: Text(
          cantidad == 1
              ? '1 producto no tiene conteo inicial'
              : '$cantidad productos no tienen conteo inicial',
        ),
        subtitle: const Text('Cuenta lo que hay hoy para empezar a controlar.'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.go('/inventario/conteo'),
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
                      'vende la discoteca y luego haz el conteo inicial.'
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
