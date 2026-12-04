import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../../core/providers.dart';
import '../acceso/acceso_providers.dart';
import 'productos_repository.dart';

final categoriasRepositoryProvider = Provider<CategoriasRepository>((ref) {
  return CategoriasRepository(
    ref.watch(baseDatosProvider),
    ref.watch(bitacoraProvider),
  );
});

final productosRepositoryProvider = Provider<ProductosRepository>((ref) {
  return ProductosRepository(
    ref.watch(baseDatosProvider),
    ref.watch(bitacoraProvider),
  );
});

final inventarioRepositoryProvider = Provider<InventarioRepository>((ref) {
  return InventarioRepository(
    ref.watch(baseDatosProvider),
    ref.watch(bitacoraProvider),
    usuarioActual: () => ref.read(sesionProvider)?.id,
  );
});

final categoriasProvider = StreamProvider<List<Categoria>>((ref) {
  return ref.watch(categoriasRepositoryProvider).observarTodas();
});

final productosConStockProvider =
    StreamProvider<List<ProductoConStock>>((ref) {
  return ref.watch(productosRepositoryProvider).observarConStock();
});

/// Últimos movimientos de un producto ([limite] = cuántos traer).
final movimientosProductoProvider = StreamProvider.family<
    List<MovimientoConUsuario>, ({String productoId, int limite})>(
  (ref, p) {
    return ref
        .watch(inventarioRepositoryProvider)
        .observarDeProducto(p.productoId, limite: p.limite);
  },
);
