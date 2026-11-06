import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import 'servicio_respaldo.dart';

final servicioRespaldoProvider = Provider<ServicioRespaldo>((ref) {
  return ServicioRespaldo(
    ref.watch(baseDatosProvider),
    ref.watch(bitacoraProvider),
  );
});

/// Respaldos guardados en el celular. Se recarga con ref.invalidate.
final respaldosLocalesProvider =
    FutureProvider.autoDispose<List<ArchivoRespaldo>>((ref) {
  return ref.watch(servicioRespaldoProvider).listar();
});
