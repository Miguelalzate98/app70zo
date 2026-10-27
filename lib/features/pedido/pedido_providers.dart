import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import 'pedido_repository.dart';

final pedidoRepositoryProvider = Provider<PedidoRepository>((ref) {
  return PedidoRepository(ref.watch(baseDatosProvider));
});

/// Datos de consumo para la noche actual y una ventana de semanas.
final datosPedidoProvider = FutureProvider.autoDispose
    .family<DatosPedido, ({DateTime hasta, int semanas})>((ref, parametros) {
  return ref
      .watch(pedidoRepositoryProvider)
      .consultar(hasta: parametros.hasta, semanas: parametros.semanas);
});
