import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/acceso/acceso_providers.dart';
import 'bitacora/bitacora.dart';
import 'database/database.dart';

/// Una sola base de datos para toda la app.
final baseDatosProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

/// La bitácora anota automáticamente quién tiene la sesión abierta.
final bitacoraProvider = Provider<Bitacora>((ref) {
  return Bitacora(
    ref.watch(baseDatosProvider),
    usuarioActual: () => ref.read(sesionProvider)?.id,
  );
});

final bitacoraRecienteProvider = StreamProvider<List<EntradaBitacora>>((ref) {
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
