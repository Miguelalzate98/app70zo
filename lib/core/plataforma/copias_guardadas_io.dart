import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

import 'copia_guardada.dart';

Future<Directory> _carpeta() async {
  final documentos = await getApplicationDocumentsDirectory();
  final carpeta = Directory('${documentos.path}/respaldos');
  if (!await carpeta.exists()) await carpeta.create(recursive: true);
  return carpeta;
}

Future<File> _archivo(String nombre) async {
  final carpeta = await _carpeta();
  return File('${carpeta.path}/$nombre');
}

/// Todas las copias guardadas (sin orden).
Future<List<CopiaGuardada>> listarCopias() async {
  final carpeta = await _carpeta();
  final lista = <CopiaGuardada>[];
  await for (final entidad in carpeta.list()) {
    if (entidad is! File) continue;
    final estadistica = await entidad.stat();
    lista.add(
      CopiaGuardada(
        nombre: entidad.uri.pathSegments.last,
        fecha: estadistica.modified,
        bytes: estadistica.size,
      ),
    );
  }
  return lista;
}

/// Guarda una copia con [nombre] (reemplaza la que tenga ese nombre).
Future<void> guardarCopia(String nombre, List<int> bytes) async {
  final archivo = await _archivo(nombre);
  await archivo.writeAsBytes(bytes, flush: true);
}

/// El contenido de la copia [nombre].
Future<Uint8List> leerCopia(String nombre) async {
  final archivo = await _archivo(nombre);
  return archivo.readAsBytes();
}

/// Borra la copia [nombre] (si no existe, no pasa nada).
Future<void> borrarCopia(String nombre) async {
  final archivo = await _archivo(nombre);
  if (await archivo.exists()) await archivo.delete();
}

/// Le cambia el nombre a una copia (conserva su fecha).
Future<void> renombrarCopia(String nombre, String nuevoNombre) async {
  final archivo = await _archivo(nombre);
  final carpeta = await _carpeta();
  await archivo.rename('${carpeta.path}/$nuevoNombre');
}
