import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'bitacora/bitacora.dart';
import 'database/database.dart';

/// Una sola base de datos para toda la app.
final baseDatosProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final bitacoraProvider = Provider<Bitacora>((ref) {
  return Bitacora(ref.watch(baseDatosProvider));
});

final bitacoraRecienteProvider = StreamProvider<List<RegistroBitacora>>((ref) {
  return ref.watch(bitacoraProvider).observarRecientes();
});

/// Hora actual, actualizada cada minuto (para mostrar la jornada en curso).
final ahoraProvider = StreamProvider<DateTime>((ref) async* {
  yield DateTime.now();
  yield* Stream<DateTime>.periodic(
    const Duration(minutes: 1),
    (_) => DateTime.now(),
  );
});
