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

/// Ejecuta una acción de borrar y muestra "Se borró · Deshacer". Si la
/// persona toca Deshacer, se ejecuta [deshacer].
Future<void> ejecutarConDeshacer(
  BuildContext context,
  Future<void> Function() accion, {
  required String mensaje,
  required Future<void> Function() deshacer,
}) async {
  final mensajero = ScaffoldMessenger.of(context);
  try {
    await accion();
  } on ErrorValidacion catch (error) {
    mensajero.showSnackBar(SnackBar(content: Text(error.mensaje)));
    return;
  } catch (error) {
    mensajero.showSnackBar(
      SnackBar(content: Text('No se pudo borrar: $error')),
    );
    return;
  }
  mensajero
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(mensaje),
        duration: const Duration(seconds: 6),
        action: SnackBarAction(
          label: 'Deshacer',
          onPressed: () async {
            try {
              await deshacer();
              mensajero.showSnackBar(
                const SnackBar(content: Text('Listo, quedó como estaba.')),
              );
            } catch (error) {
              mensajero.showSnackBar(
                SnackBar(content: Text('No se pudo deshacer: $error')),
              );
            }
          },
        ),
      ),
    );
}
