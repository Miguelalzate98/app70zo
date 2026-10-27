import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/formato.dart';
import '../inventario/widgets_inventario.dart';
import 'compras_providers.dart';
import 'compras_repository.dart';

/// Historial de compras y devoluciones.
class PantallaCompras extends ConsumerWidget {
  const PantallaCompras({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final compras = ref.watch(comprasProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Compras'),
        actions: [
          IconButton(
            tooltip: 'Proveedores',
            icon: const Icon(Icons.storefront_outlined),
            onPressed: () => context.go('/inventario/proveedores'),
          ),
          PopupMenuButton<String>(
            onSelected: (_) =>
                context.go('/inventario/compras/nueva?tipo=devolucion'),
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'devolucion',
                child: ListTile(
                  leading: Icon(Icons.undo),
                  title: Text('Registrar devolución al proveedor'),
                ),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/inventario/compras/nueva'),
        icon: const Icon(Icons.add_shopping_cart),
        label: const Text('Registrar compra'),
      ),
      body: compras.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('No se pudo cargar: $error')),
        data: (lista) {
          if (lista.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'Todavía no hay compras. Cada vez que llegue mercancía, '
                  'regístrala aquí: suma al inventario y actualiza el costo.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final filas = <Widget>[];
          DateTime? jornadaActual;
          for (final resumen in lista) {
            if (resumen.compra.jornada != jornadaActual) {
              jornadaActual = resumen.compra.jornada;
              filas.add(EncabezadoGrupo(formatoFechaCorta(jornadaActual)));
            }
            filas.add(_FilaCompra(resumen: resumen));
          }
          return ListView(
            padding: const EdgeInsets.only(bottom: 96),
            children: filas,
          );
        },
      ),
    );
  }
}

class _FilaCompra extends StatelessWidget {
  const _FilaCompra({required this.resumen});

  final CompraResumen resumen;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final compra = resumen.compra;
    final esDevolucion = resumen.tipo == TipoCompra.devolucion;

    final detalle = <String>[
      if (esDevolucion) 'Devolución',
      '${resumen.cantidadProductos} '
          '${resumen.cantidadProductos == 1 ? 'producto' : 'productos'}',
      if (compra.numeroFactura != null) 'Factura ${compra.numeroFactura}',
      if (resumen.usuario != null) resumen.usuario!,
      if (compra.anulada) 'ANULADA',
    ];

    final estiloTotal = tema.textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w700,
      color: compra.anulada
          ? tema.disabledColor
          : esDevolucion
              ? tema.colorScheme.error
              : null,
      decoration: compra.anulada ? TextDecoration.lineThrough : null,
    );

    return ListTile(
      onTap: () => context.go('/inventario/compras/${compra.id}'),
      leading: Icon(
        esDevolucion ? Icons.undo : Icons.local_shipping_outlined,
        color: compra.anulada ? tema.disabledColor : tema.colorScheme.primary,
      ),
      title: Text(resumen.proveedor),
      subtitle: Text(detalle.join(' · ')),
      trailing: Text(
        '${esDevolucion ? '-' : ''}${formatoPesos(compra.total)}',
        style: estiloTotal,
      ),
    );
  }
}
