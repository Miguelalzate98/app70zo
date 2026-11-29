import 'dart:typed_data';

import 'package:share_plus/share_plus.dart';

Future<void> compartirArchivo({
  required List<int> bytes,
  required String nombre,
  required String tipo,
  String? asunto,
}) async {
  final datos = Uint8List.fromList(bytes);
  await SharePlus.instance.share(
    ShareParams(
      files: [XFile.fromData(datos, name: nombre, mimeType: tipo)],
      fileNameOverrides: [nombre],
      subject: asunto,
      // Si el navegador no sabe compartir archivos (por ejemplo, en el
      // computador), el archivo se descarga.
      downloadFallbackEnabled: true,
    ),
  );
}
