import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show UpdateKind, Variable;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../../core/providers.dart';

/// Lado máximo de la foto guardada (pequeña: viaja en la copia del Drive).
const ladoMaximoFoto = 160;

/// Fotos de los productos: id del producto -> imagen PNG.
///
/// La columna `foto` se maneja con SQL directo (ver
/// AppDatabase._asegurarCodigoBarras), por eso no está en el modelo
/// Producto.
final fotosProductosProvider = StreamProvider<Map<String, Uint8List>>((ref) {
  final db = ref.watch(baseDatosProvider);
  return db
      .customSelect(
        'SELECT id, foto FROM productos '
        "WHERE foto IS NOT NULL AND foto <> ''",
        readsFrom: {db.productos},
      )
      .watch()
      .map((filas) {
        final fotos = <String, Uint8List>{};
        for (final f in filas) {
          try {
            fotos[f.read<String>('id')] = base64Decode(f.read<String>('foto'));
          } on FormatException {
            // Foto dañada: se ignora.
          }
        }
        return fotos;
      });
});

/// Recorta la imagen en cuadrado (centrada) y la deja de máximo
/// [ladoMaximoFoto] de lado, en PNG. Lanza [FormatException] si el archivo
/// no es una imagen.
Future<Uint8List> prepararFotoProducto(Uint8List original) async {
  try {
    final buffer = await ui.ImmutableBuffer.fromUint8List(original);
    final codec = await ui.instantiateImageCodecWithSize(
      buffer,
      getTargetSize: (ancho, alto) {
        // Que el lado más corto quede en ladoMaximoFoto.
        final menor = math.min(ancho, alto);
        if (menor <= ladoMaximoFoto) {
          return ui.TargetImageSize(width: ancho, height: alto);
        }
        final escala = ladoMaximoFoto / menor;
        return ui.TargetImageSize(
          width: math.max(1, (ancho * escala).round()),
          height: math.max(1, (alto * escala).round()),
        );
      },
    );
    final cuadro = await codec.getNextFrame();
    final imagen = cuadro.image;
    final lado = math.min(imagen.width, imagen.height);
    final grabador = ui.PictureRecorder();
    ui.Canvas(grabador).drawImageRect(
      imagen,
      Rect.fromLTWH(
        (imagen.width - lado) / 2,
        (imagen.height - lado) / 2,
        lado.toDouble(),
        lado.toDouble(),
      ),
      Rect.fromLTWH(0, 0, lado.toDouble(), lado.toDouble()),
      Paint()..filterQuality = FilterQuality.medium,
    );
    final recortada = await grabador.endRecording().toImage(lado, lado);
    final datos =
        await recortada.toByteData(format: ui.ImageByteFormat.png);
    imagen.dispose();
    recortada.dispose();
    codec.dispose();
    if (datos == null) throw const FormatException('Imagen vacía');
    return datos.buffer.asUint8List();
  } catch (_) {
    throw const FormatException(
      'Ese archivo no es una imagen. Elige una foto PNG o JPG.',
    );
  }
}

/// Guarda (o borra, con null) la foto de un producto.
Future<void> guardarFotoProducto(
  AppDatabase db,
  String productoId,
  Uint8List? foto,
) async {
  await db.customUpdate(
    'UPDATE productos SET foto = ?, actualizado_en = ?, '
    'pendiente_sync = 1 WHERE id = ?',
    variables: [
      Variable<String>(foto == null ? null : base64Encode(foto)),
      Variable<DateTime>(DateTime.now()),
      Variable<String>(productoId),
    ],
    updates: {db.productos},
    updateKind: UpdateKind.update,
  );
}

/// La foto del producto en un cuadro redondeado; si no tiene, [sinFoto].
class FotoProducto extends ConsumerWidget {
  const FotoProducto({
    super.key,
    required this.productoId,
    required this.lado,
    required this.sinFoto,
  });

  final String productoId;
  final double lado;
  final Widget sinFoto;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final foto = ref.watch(
      fotosProductosProvider.select((f) => f.value?[productoId]),
    );
    if (foto == null) return sinFoto;
    return ClipRRect(
      borderRadius: BorderRadius.circular(lado * 0.28),
      child: Image.memory(
        foto,
        width: lado,
        height: lado,
        fit: BoxFit.cover,
        gaplessPlayback: true,
      ),
    );
  }
}
