import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/tema.dart';
import '../../core/utils/formato.dart';
import '../inventario/calculos.dart';
import 'pedido_providers.dart';

/// Tarjeta de Inicio: avisa cuando hay productos que pedir (agotados, por
/// agotarse o que no alcanzan para lo que se vende). Si no falta nada, no
/// se muestra.
class TarjetaPedidoInicio extends ConsumerWidget {
  const TarjetaPedidoInicio({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(pedidoSugeridoProvider).value ?? const [];
    if (items.isEmpty) return const SizedBox.shrink();

    final tema = Theme.of(context);
    final costo = items.fold<int>(
      0,
          (s, p) => s + p.unidades * p.item.producto.costoUnitario,
    );
    final agotados =
        items.where((p) => p.motivo == MotivoPedido.agotado).length;
    final urgente = agotados > 0;
    // Naranja: pendiente. Rojo: ya hay productos agotados.
    final color = urgente ? Colores70zo.rojo : Colores70zo.naranja;
    final visibles = items.take(3).toList();
    final restantes = items.length - visibles.length;

    return Material(
      color: color.withValues(alpha: 0.10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radios70zo.tarjeta),
        side: BorderSide(color: color.withValues(alpha: 0.35)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          context.go('/inventario/pedido');
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.shopping_basket_rounded,
                      color: color,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          urgente
                              ? (agotados == 1
                              ? 'Se acabó 1 producto'
                              : 'Se acabaron $agotados productos')
                              : 'Hay que pedir',
                          style: tema.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          '${items.length} '
                              '${items.length == 1 ? 'producto' : 'productos'} '
                              'por pedir · ${formatoPesos(costo)}',
                          style: tema.textTheme.bodySmall?.copyWith(
                            color: tema.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              for (final p in visibles)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      _PuntoMotivo(motivo: p.motivo),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          p.item.producto.presentacion.isEmpty
                              ? p.item.producto.nombre
                              : '${p.item.producto.nombre} · '
                              '${p.item.producto.presentacion}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        describirUnidades(
                          p.unidades,
                          p.item.producto.unidadesPorCaja,
                        ),
                        style: const TextStyle(
                          color: Colores70zo.acento,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      restantes > 0
                          ? 'Y $restantes más · ver pedido completo'
                          : 'Ver qué pedir',
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Icon(Icons.arrow_forward_rounded, color: color, size: 20),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PuntoMotivo extends StatelessWidget {
  const _PuntoMotivo({required this.motivo});

  final MotivoPedido motivo;

  @override
  Widget build(BuildContext context) {
    final color = switch (motivo) {
      MotivoPedido.agotado => Colores70zo.rojo,
      MotivoPedido.bajo => Colores70zo.naranja,
      MotivoPedido.noAlcanza => Colores70zo.azul,
    };
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
