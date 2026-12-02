import 'package:flutter/material.dart';

import '../../core/widgets/lector_codigo.dart';
import '../inventario/codigos_barras.dart';
import '../inventario/productos_repository.dart';

/// Pantalla completa para buscar y elegir un producto activo.
Future<ProductoConStock?> elegirProducto(
  BuildContext context, {
  required List<ProductoConStock> productos,
  Set<String> excluir = const {},
  Map<String, String> codigos = const {},
}) {
  return showDialog<ProductoConStock>(
    context: context,
    builder: (_) => Dialog.fullscreen(
      child: _Selector(
        productos: productos
            .where((p) => p.producto.activo && !excluir.contains(p.producto.id))
            .toList(),
        codigos: codigos,
      ),
    ),
  );
}

class _Selector extends StatefulWidget {
  const _Selector({required this.productos, required this.codigos});

  final List<ProductoConStock> productos;

  /// Código de barras de cada producto (id -> código).
  final Map<String, String> codigos;

  @override
  State<_Selector> createState() => _SelectorState();
}

class _SelectorState extends State<_Selector> {
  String _busqueda = '';

  void _porCodigo(String codigo) {
    final id = productoConCodigo(widget.codigos, codigo);
    for (final item in widget.productos) {
      if (item.producto.id == id) {
        Navigator.of(context).pop(item);
        return;
      }
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          id == null
              ? 'El código $codigo no es de ningún producto. Agrégalo en '
                  'Editar producto.'
              : 'Ese producto ya está en la compra.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palabras = _busqueda
        .toLowerCase()
        .split(' ')
        .where((p) => p.isNotEmpty)
        .toList();
    final visibles = widget.productos.where((item) {
      final texto = '${item.producto.nombre} ${item.producto.presentacion} '
              '${item.categoria.nombre}'
          .toLowerCase();
      return palabras.every(texto.contains);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Elegir producto'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [BotonLeerCodigo(onCodigo: _porCodigo)],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              autofocus: true,
              decoration: const InputDecoration(
                hintText: 'Buscar producto',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (texto) => setState(() => _busqueda = texto),
            ),
          ),
          Expanded(
            child: visibles.isEmpty
                ? const Center(child: Text('No hay productos con ese nombre.'))
                : ListView.builder(
                    itemCount: visibles.length,
                    itemBuilder: (context, indice) {
                      final item = visibles[indice];
                      final producto = item.producto;
                      return ListTile(
                        title: Text(producto.nombre),
                        subtitle: Text(
                          [
                            if (producto.presentacion.isNotEmpty)
                              producto.presentacion,
                            item.categoria.nombre,
                          ].join(' · '),
                        ),
                        trailing: Text('Stock ${item.stock}'),
                        onTap: () => Navigator.of(context).pop(item),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
