/// Copia de seguridad instantánea del nombre de la discoteca y de la hora
/// en que empieza la noche, solo en la versión web (navegador o app
/// instalada desde el navegador).
///
/// En el navegador la base de datos se guarda unos instantes después de
/// cada cambio, y en algunos celulares (sobre todo iPhone con la app
/// instalada desde el navegador) puede no alcanzar a guardarse si la app
/// se cierra o se recarga enseguida. Al abrir de nuevo, la app traía los
/// datos del Google Drive, donde todavía estaba el nombre anterior.
///
/// Esta copia se guarda al instante en el almacenamiento del navegador.
/// Si al abrir la app los ajustes son más viejos que esta copia (y son de
/// la misma cuenta), se vuelven a poner y se suben al Drive.
library;

import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../core/database/database.dart';
import '../../core/plataforma/almacen_texto.dart';

const _archivo = 'ajustes_discoteca.json';

/// Los ajustes tal como quedaron la última vez en este equipo.
@immutable
class AjustesDelEquipo {
  const AjustesDelEquipo({
    required this.nombre,
    required this.hora,
    required this.cambiado,
    required this.correo,
  });

  final String nombre;
  final int hora;
  final DateTime cambiado;

  /// La cuenta de Google con la que se hicieron (null = sin cuenta).
  final String? correo;

  Map<String, dynamic> aJson() => {
        'nombre': nombre,
        'hora': hora,
        'cambiado': cambiado.toUtc().toIso8601String(),
        'correo': correo,
      };

  /// null si no es válido.
  static AjustesDelEquipo? desdeJson(Object? json) {
    if (json is! Map) return null;
    final nombre = json['nombre'];
    final hora = json['hora'];
    final cambiado = DateTime.tryParse('${json['cambiado']}');
    final correo = json['correo'];
    if (nombre is! String || nombre.trim().isEmpty) return null;
    if (hora is! int || cambiado == null) return null;
    return AjustesDelEquipo(
      nombre: nombre,
      hora: hora,
      cambiado: cambiado,
      correo: correo is String ? correo : null,
    );
  }
}

/// ¿Hay que volver a poner los ajustes guardados en el equipo? Solo si son
/// de la misma cuenta, más nuevos que los de la base de datos y distintos.
bool hayQueReponerAjustes(
  AjustesDelEquipo? guardados,
  Configuracion actual, {
  required String? correo,
}) {
  if (guardados == null) return false;
  if ((guardados.correo ?? '').toLowerCase() != (correo ?? '').toLowerCase()) {
    return false;
  }
  final distintos = guardados.nombre != actual.nombreDiscoteca ||
      guardados.hora != actual.horaCorteJornada;
  return distintos && guardados.cambiado.isAfter(actual.actualizadoEn);
}

Future<AjustesDelEquipo?> leerAjustesDelEquipo() async {
  if (!kIsWeb) return null;
  try {
    final texto = await leerTextoGuardado(_archivo);
    if (texto == null) return null;
    return AjustesDelEquipo.desdeJson(jsonDecode(texto));
  } catch (_) {
    return null;
  }
}

Future<void> recordarAjustesDelEquipo(
  Configuracion actual, {
  required String? correo,
}) async {
  if (!kIsWeb) return;
  try {
    await guardarTexto(
      _archivo,
      jsonEncode(
        AjustesDelEquipo(
          nombre: actual.nombreDiscoteca,
          hora: actual.horaCorteJornada,
          cambiado: actual.actualizadoEn,
          correo: correo,
        ).aJson(),
      ),
    );
  } catch (_) {}
}

/// Al restaurar una copia a propósito o al cambiar de cuenta: la copia del
/// equipo ya no vale (mandan los datos restaurados).
Future<void> olvidarAjustesDelEquipo() async {
  if (!kIsWeb) return;
  try {
    await borrarTexto(_archivo);
  } catch (_) {}
}
