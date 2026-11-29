import 'dart:io';

import 'package:path_provider/path_provider.dart';

Future<File> _archivo(String nombre) async {
  final carpeta = await getApplicationDocumentsDirectory();
  return File('${carpeta.path}/$nombre');
}

/// El texto guardado con [nombre], o null si no hay nada.
Future<String?> leerTextoGuardado(String nombre) async {
  final archivo = await _archivo(nombre);
  if (!await archivo.exists()) return null;
  return archivo.readAsString();
}

/// Guarda [texto] con [nombre] (reemplaza lo que hubiera).
Future<void> guardarTexto(String nombre, String texto) async {
  final archivo = await _archivo(nombre);
  await archivo.writeAsString(texto, flush: true);
}

/// Borra el texto guardado con [nombre] (si no existe, no pasa nada).
Future<void> borrarTexto(String nombre) async {
  final archivo = await _archivo(nombre);
  if (await archivo.exists()) await archivo.delete();
}
