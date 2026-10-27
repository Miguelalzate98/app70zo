import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../acceso/acceso_providers.dart';
import 'salidas_repository.dart';

final salidasRepositoryProvider = Provider<SalidasRepository>((ref) {
  return SalidasRepository(
    ref.watch(baseDatosProvider),
    ref.watch(bitacoraProvider),
    usuarioActual: () => ref.read(sesionProvider)?.id,
  );
});

final salidasProvider = StreamProvider<List<SalidaResumen>>((ref) {
  return ref.watch(salidasRepositoryProvider).observarRecientes();
});

final detalleSalidaProvider =
    StreamProvider.family<DetalleSalida?, String>((ref, salidaId) {
  return ref.watch(salidasRepositoryProvider).observarDetalle(salidaId);
});
