import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../../core/providers.dart';
import '../acceso/acceso_providers.dart';
import 'compras_repository.dart';

final proveedoresRepositoryProvider = Provider<ProveedoresRepository>((ref) {
  return ProveedoresRepository(
    ref.watch(baseDatosProvider),
    ref.watch(bitacoraProvider),
  );
});

final comprasRepositoryProvider = Provider<ComprasRepository>((ref) {
  return ComprasRepository(
    ref.watch(baseDatosProvider),
    ref.watch(bitacoraProvider),
    usuarioActual: () => ref.read(sesionProvider)?.id,
  );
});

final proveedoresProvider = StreamProvider<List<Proveedor>>((ref) {
  return ref.watch(proveedoresRepositoryProvider).observarTodos();
});

final comprasProvider = StreamProvider<List<CompraResumen>>((ref) {
  return ref.watch(comprasRepositoryProvider).observarRecientes();
});

final detalleCompraProvider =
    StreamProvider.family<DetalleCompra?, String>((ref, compraId) {
  return ref.watch(comprasRepositoryProvider).observarDetalle(compraId);
});
