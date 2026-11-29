import 'package:web/web.dart' as web;

/// Todo lo de 70zo va con este prefijo en el almacenamiento del navegador.
String _clave(String nombre) => '70zo/$nombre';

/// El texto guardado con [nombre], o null si no hay nada.
Future<String?> leerTextoGuardado(String nombre) async {
  return web.window.localStorage.getItem(_clave(nombre));
}

/// Guarda [texto] con [nombre] (reemplaza lo que hubiera).
Future<void> guardarTexto(String nombre, String texto) async {
  web.window.localStorage.setItem(_clave(nombre), texto);
}

/// Borra el texto guardado con [nombre] (si no existe, no pasa nada).
Future<void> borrarTexto(String nombre) async {
  web.window.localStorage.removeItem(_clave(nombre));
}
