import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../../core/providers.dart';
import 'ajustes_repository.dart';

final configuracionRepositoryProvider = Provider<ConfiguracionRepository>((ref) {
  return ConfiguracionRepository(
    ref.watch(baseDatosProvider),
    ref.watch(bitacoraProvider),
  );
});

final metodosPagoRepositoryProvider = Provider<MetodosPagoRepository>((ref) {
  return MetodosPagoRepository(
    ref.watch(baseDatosProvider),
    ref.watch(bitacoraProvider),
  );
});

final configuracionProvider = StreamProvider<Configuracion>((ref) {
  return ref.watch(configuracionRepositoryProvider).observar();
});

final metodosPagoProvider = StreamProvider<List<MetodoPago>>((ref) {
  return ref.watch(metodosPagoRepositoryProvider).observarTodos();
});
