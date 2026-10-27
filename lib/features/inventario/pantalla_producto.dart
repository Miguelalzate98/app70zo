import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/formato.dart';
import '../../core/widgets/avisos.dart';
import '../acceso/acceso_providers.dart';
import 'calculos.dart';
import 'inventario_providers.dart';
import 'productos_repository.dart';
import 'tipo_movimiento.dart';
import 'widgets_inventario.dart';

/// Ficha de un producto: stock, precios y movimientos.
class PantallaProducto extends ConsumerWidget {
  const PantallaProducto({super.key, required this.productoId});

  final String productoId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productos = ref.watch(productosConStockProvider);
    final esAdmin = ref.watch(esAdminProvider);

    return productos.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, _) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text('No se pudo cargar: $error')),
      ),
      data: (lista) {
        ProductoConStock? item;
        for (final candidato in lista) {
          if (candidato.producto.id == productoId) item = candidato;
        }
        if (item == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Este producto no existe.')),
          );
        }
        return _Ficha(item: item, esAdmin: esAdmin);
      },
    );
  }
}

class _Ficha extends ConsumerWidget {
  const _Ficha({required this.item, required this.esAdmin});

  final ProductoConStock item;
  final bool esAdmin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final producto = item.producto;
    final movimientos = ref.watch(movimientosProductoProvider(producto.id));
    final margenVenta = margen(
      costo: producto.costoUnitario,
      precio: producto.precioVenta,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(producto.nombre),
        actions: [
          if (esAdmin) ...[
            IconButton(
              tooltip: 'Editar',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () =>
                  context.go('/inventario/producto/${producto.id}/editar'),
            ),
            PopupMenuButton<String>(
              onSelected: (_) => ejecutarConAviso(
                context,
                () => ref
                    .read(productosRepositoryProvider)
                    .cambiarActivo(producto, !producto.activo),
                mensajeExito: producto.activo
                    ? 'Producto desactivado'
                    : 'Producto activado',
              ),
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'activo',
                  child: Text(producto.activo ? 'Desactivar' : 'Activar'),
                ),
              ],
            ),
          ],
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            [
              if (producto.presentacion.isNotEmpty) producto.presentacion,
              item.categoria.nombre,
              if (!producto.activo) 'Desactivado',
            ].join(' · '),
            style: tema.textTheme.titleMedium
                ?.copyWith(color: tema.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: item.sinConteoInicial
                  ? const Text(
                      'Este producto todavía no tiene conteo inicial. Hazlo '
                      'en Inventario → menú → Conteo de inventario.',
                    )
                  : Row(
                      children: [
                        Expanded(
                          child: Cifra(
                            valor: '${item.stock}',
                            etiqueta: describirUnidades(
                              item.stock,
                              producto.unidadesPorCaja,
                            ),
                            color: item.estado == EstadoStock.normal
                                ? null
                                : colorEstado(context, item.estado),
                          ),
                        ),
                        InsigniaEstado(estado: item.estado),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 8),
          _Dato('Mínimo antes de comprar', '${producto.stockMinimo} und'),
          _Dato(
            'Unidades por caja',
            producto.unidadesPorCaja == 1
                ? 'Se compra por unidad'
                : '${producto.unidadesPorCaja}',
          ),
          if (esAdmin) ...[
            _Dato('Precio de venta', formatoPesos(producto.precioVenta)),
            _Dato('Costo por unidad', formatoPesos(producto.costoUnitario)),
            if (margenVenta != null)
              _Dato('Margen', formatoPorcentaje(margenVenta)),
            _Dato('Valor en inventario (costo)', formatoPesos(item.valorCosto)),
          ],
          const SizedBox(height: 24),
          Text('Movimientos', style: tema.textTheme.titleMedium),
          const SizedBox(height: 8),
          movimientos.when(
            loading: () => const LinearProgressIndicator(),
            error: (error, _) => Text('No se pudieron cargar: $error'),
            data: (lista) => lista.isEmpty
                ? const Text('Todavía no hay movimientos.')
                : Column(
                    children: [
                      for (final entrada in lista)
                        _FilaMovimiento(entrada: entrada, esAdmin: esAdmin),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato(this.etiqueta, this.valor);

  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      title: Text(etiqueta),
      trailing: Text(valor, style: Theme.of(context).textTheme.titleSmall),
    );
  }
}

class _FilaMovimiento extends StatelessWidget {
  const _FilaMovimiento({required this.entrada, required this.esAdmin});

  final MovimientoConUsuario entrada;
  final bool esAdmin;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final movimiento = entrada.movimiento;
    final cantidad = movimiento.cantidad;
    final color = cantidad > 0
        ? const Color(0xFF4ADE80)
        : cantidad < 0
            ? tema.colorScheme.error
            : tema.colorScheme.onSurfaceVariant;

    final esDeCompra = movimiento.referenciaId != null &&
        (movimiento.tipo == TipoMovimiento.compra.codigo ||
            movimiento.tipo == TipoMovimiento.devolucionProveedor.codigo);
    final esDeSalida = movimiento.referenciaId != null &&
        (TipoMovimiento.desdeCodigo(movimiento.tipo)?.esSalida ?? false);

    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: esAdmin && esDeCompra
          ? () => context.go('/inventario/compras/${movimiento.referenciaId}')
          : esDeSalida
              ? () =>
                  context.go('/inventario/salidas/${movimiento.referenciaId}')
              : null,
      title: Text(TipoMovimiento.etiquetaDe(movimiento.tipo)),
      subtitle: Text(
        '${formatoFechaHora(movimiento.fecha)} · '
        '${entrada.nombreUsuario ?? 'Sistema'}',
      ),
      trailing: Text(
        conSigno(cantidad),
        style: tema.textTheme.titleMedium?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
