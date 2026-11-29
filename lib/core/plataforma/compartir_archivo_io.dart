import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../utils/compartir.dart';

Future<void> compartirArchivo({
  required List<int> bytes,
  required String nombre,
  required String tipo,
  String? asunto,
}) async {
  final carpeta = await getTemporaryDirectory();
  final archivo = File('${carpeta.path}/$nombre');
  await archivo.writeAsBytes(bytes, flush: true);
  await SharePlus.instance.share(
    ShareParams(
      files: [XFile(archivo.path, mimeType: tipo)],
      subject: asunto,
      sharePositionOrigin: origenCompartir(),
    ),
  );
}
