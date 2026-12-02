import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../../core/providers.dart';

/// Códigos de barras de los productos: id del producto -> código.
///
/// La columna `codigo_barras` se maneja con SQL directo (ver
/// AppDatabase._asegurarCodigoBarras), por eso no está en el modelo
/// Producto.
final codigosBarrasProvider = StreamProvider<Map<String, String>>((ref) {
  final db = ref.watch(baseDatosProvider);
  return db
      .customSelect(
        'SELECT id, codigo_barras FROM productos '
        "WHERE codigo_barras IS NOT NULL AND codigo_barras <> ''",
        readsFrom: {db.productos},
      )
      .watch()
      .map(
        (filas) => {
          for (final f in filas)
            f.read<String>('id'): f.read<String>('codigo_barras'),
        },
      );
});

/// Limpia un código leído o escrito (sin espacios).
String normalizarCodigo(String codigo) => codigo.replaceAll(RegExp(r'\s'), '');

/// Busca el producto que tiene ese código (o null).
String? productoConCodigo(Map<String, String> codigos, String codigo) {
  final buscado = normalizarCodigo(codigo);
  if (buscado.isEmpty) return null;
  for (final entrada in codigos.entries) {
    if (entrada.value == buscado) return entrada.key;
  }
  return null;
}

/// Guarda (o borra, si viene vacío) el código de barras de un producto.
Future<void> guardarCodigoBarras(
  AppDatabase db,
  String productoId,
  String codigo,
) async {
  final limpio = normalizarCodigo(codigo);
  await db.customUpdate(
    'UPDATE productos SET codigo_barras = ?, actualizado_en = ?, '
    'pendiente_sync = 1 WHERE id = ?',
    variables: [
      Variable<String>(limpio.isEmpty ? null : limpio),
      Variable<DateTime>(DateTime.now()),
      Variable<String>(productoId),
    ],
    updates: {db.productos},
    updateKind: UpdateKind.update,
  );
}
