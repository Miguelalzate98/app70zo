import 'package:flutter/material.dart';

import '../errores.dart';

/// Ejecuta una acción que guarda datos y muestra el resultado en un aviso.
///
/// Los [ErrorValidacion] se muestran tal cual; cualquier otro error se
/// muestra como "No se pudo guardar".
Future<void> ejecutarConAviso(
  BuildContext context,
  Future<void> Function() accion, {
  String? mensajeExito,
}) async {
  final mensajero = ScaffoldMessenger.of(context);
  try {
    await accion();
    if (mensajeExito != null) {
      mensajero.showSnackBar(SnackBar(content: Text(mensajeExito)));
    }
  } on ErrorValidacion catch (error) {
    mensajero.showSnackBar(SnackBar(content: Text(error.mensaje)));
  } catch (error) {
    mensajero.showSnackBar(
      SnackBar(content: Text('No se pudo guardar: $error')),
    );
  }
}
