import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../acceso/acceso_providers.dart';
import 'cierres_repository.dart';

final cierresRepositoryProvider = Provider<CierresRepository>((ref) {
  return CierresRepository(
    ref.watch(baseDatosProvider),
    ref.watch(bitacoraProvider),
    usuarioActual: () => ref.read(sesionProvider)?.id,
  );
});

final cierresProvider = StreamProvider<List<CierreResumen>>((ref) {
  return ref.watch(cierresRepositoryProvider).observarTodos();
});

final detalleCierreProvider =
    StreamProvider.family<DetalleCierre?, String>((ref, cierreId) {
  return ref.watch(cierresRepositoryProvider).observarDetalle(cierreId);
});
