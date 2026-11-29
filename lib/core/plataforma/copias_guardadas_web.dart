import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import 'copia_guardada.dart';

/// Base de datos del navegador donde quedan las copias de seguridad.
/// Tiene dos partes: "info" (fecha y tamaño de cada copia, para listarlas
/// rápido) y "datos" (el contenido de cada copia).
const _baseDeDatos = '70zo_copias';
const _info = 'info';
const _datos = 'datos';

Future<web.IDBDatabase>? _abierta;

Future<web.IDBDatabase> _abrir() {
  return _abierta ??= () {
    final completer = Completer<web.IDBDatabase>();
    final pedido = web.window.indexedDB.open(_baseDeDatos, 1);
    pedido.onupgradeneeded = ((web.Event _) {
      final db = pedido.result as web.IDBDatabase;
      if (!db.objectStoreNames.contains(_info)) db.createObjectStore(_info);
      if (!db.objectStoreNames.contains(_datos)) db.createObjectStore(_datos);
    }).toJS;
    pedido.onsuccess = ((web.Event _) {
      completer.complete(pedido.result as web.IDBDatabase);
    }).toJS;
    pedido.onerror = ((web.Event _) {
      _abierta = null;
      completer.completeError(
        StateError('No se pudo abrir el almacenamiento del navegador: '
            '${pedido.error?.message}'),
      );
    }).toJS;
    return completer.future;
  }();
}

/// Espera la respuesta de un pedido a la base de datos.
Future<JSAny?> _respuesta(web.IDBRequest pedido) {
  final completer = Completer<JSAny?>();
  pedido.onsuccess = ((web.Event _) {
    completer.complete(pedido.result);
  }).toJS;
  pedido.onerror = ((web.Event _) {
    completer.completeError(
      StateError('Error del almacenamiento del navegador: '
          '${pedido.error?.message}'),
    );
  }).toJS;
  return completer.future;
}

/// Espera a que una transacción quede guardada del todo.
Future<void> _terminada(web.IDBTransaction transaccion) {
  final completer = Completer<void>();
  transaccion.oncomplete = ((web.Event _) {
    completer.complete();
  }).toJS;
  transaccion.onerror = ((web.Event _) {
    if (!completer.isCompleted) {
      completer.completeError(
        StateError('No se pudo guardar en el navegador: '
            '${transaccion.error?.message}'),
      );
    }
  }).toJS;
  transaccion.onabort = ((web.Event _) {
    if (!completer.isCompleted) {
      completer.completeError(
        StateError('El navegador canceló el guardado: '
            '${transaccion.error?.message}'),
      );
    }
  }).toJS;
  return completer.future;
}

JSObject _infoJs(DateTime fecha, int bytes) {
  final info = JSObject();
  info['fecha'] = fecha.millisecondsSinceEpoch.toJS;
  info['bytes'] = bytes.toJS;
  return info;
}

/// Todas las copias guardadas (sin orden).
Future<List<CopiaGuardada>> listarCopias() async {
  final db = await _abrir();
  final almacen = db.transaction(_info.toJS, 'readonly').objectStore(_info);
  // Se piden las dos cosas a la vez; llegan en el mismo orden (por nombre).
  final pedidoNombres = almacen.getAllKeys();
  final pedidoInfos = almacen.getAll();
  final nombres = (await _respuesta(pedidoNombres) as JSArray<JSAny?>).toDart;
  final infos = (await _respuesta(pedidoInfos) as JSArray<JSAny?>).toDart;
  final lista = <CopiaGuardada>[];
  for (var i = 0; i < nombres.length && i < infos.length; i++) {
    final nombre = nombres[i];
    final info = infos[i];
    if (nombre == null || info == null) continue;
    final datos = info as JSObject;
    final fecha = datos['fecha'];
    final bytes = datos['bytes'];
    lista.add(
      CopiaGuardada(
        nombre: (nombre as JSString).toDart,
        fecha: DateTime.fromMillisecondsSinceEpoch(
          fecha == null ? 0 : (fecha as JSNumber).toDartInt,
        ),
        bytes: bytes == null ? 0 : (bytes as JSNumber).toDartInt,
      ),
    );
  }
  return lista;
}

/// Guarda una copia con [nombre] (reemplaza la que tenga ese nombre).
Future<void> guardarCopia(String nombre, List<int> bytes) async {
  final db = await _abrir();
  final contenido = Uint8List.fromList(bytes);
  final transaccion = db.transaction(
    [_info.toJS, _datos.toJS].toJS,
    'readwrite',
  );
  transaccion
      .objectStore(_datos)
      .put(contenido.toJS, nombre.toJS);
  transaccion
      .objectStore(_info)
      .put(_infoJs(DateTime.now(), contenido.length), nombre.toJS);
  await _terminada(transaccion);
}

/// El contenido de la copia [nombre].
Future<Uint8List> leerCopia(String nombre) async {
  final db = await _abrir();
  final almacen = db.transaction(_datos.toJS, 'readonly').objectStore(_datos);
  final resultado = await _respuesta(almacen.get(nombre.toJS));
  if (resultado == null) {
    throw StateError('La copia "$nombre" ya no está en este navegador.');
  }
  return (resultado as JSUint8Array).toDart;
}

/// Borra la copia [nombre] (si no existe, no pasa nada).
Future<void> borrarCopia(String nombre) async {
  final db = await _abrir();
  final transaccion = db.transaction(
    [_info.toJS, _datos.toJS].toJS,
    'readwrite',
  );
  transaccion.objectStore(_datos).delete(nombre.toJS);
  transaccion.objectStore(_info).delete(nombre.toJS);
  await _terminada(transaccion);
}

/// Le cambia el nombre a una copia (conserva su fecha).
Future<void> renombrarCopia(String nombre, String nuevoNombre) async {
  final db = await _abrir();
  final lectura = db.transaction(
    [_info.toJS, _datos.toJS].toJS,
    'readonly',
  );
  final pedidoInfo = lectura.objectStore(_info).get(nombre.toJS);
  final pedidoDatos = lectura.objectStore(_datos).get(nombre.toJS);
  final info = await _respuesta(pedidoInfo);
  final datos = await _respuesta(pedidoDatos);
  if (info == null || datos == null) {
    throw StateError('La copia "$nombre" ya no está en este navegador.');
  }

  final escritura = db.transaction(
    [_info.toJS, _datos.toJS].toJS,
    'readwrite',
  );
  final almacenDatos = escritura.objectStore(_datos);
  final almacenInfo = escritura.objectStore(_info);
  almacenDatos.put(datos, nuevoNombre.toJS);
  almacenInfo.put(info, nuevoNombre.toJS);
  almacenDatos.delete(nombre.toJS);
  almacenInfo.delete(nombre.toJS);
  await _terminada(escritura);
}
