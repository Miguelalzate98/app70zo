/// El logo de la discoteca: el de siempre o uno elegido en Ajustes.
///
/// - Se guarda en este dispositivo (en el celular, un archivo; en el
///   navegador, su almacenamiento) y se lee antes de abrir la app, así que
///   no se ve el logo viejo ni un instante.
/// - Va dentro de los datos del Google Drive y de las copias de seguridad:
///   si se cambia en un dispositivo, llega solo a los demás con la misma
///   cuenta. Gana el cambio más reciente.
library;

import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';

import 'plataforma/almacen_texto.dart';

/// Tamaño máximo (el lado más largo) con el que se guarda el logo. Alcanza
/// para verse nítido en la pantalla de entrada sin pesar mucho.
const ladoMaximoLogo = 512;

const _archivoLogo = 'logo.json';

/// El logo como se guarda en los datos: la imagen PNG en base64 (null =
/// el logo de siempre) y cuándo se cambió.
@immutable
class LogoGuardado {
  const LogoGuardado({required this.imagen, required this.cambiado});

  final String? imagen;
  final DateTime cambiado;

  Uint8List? get bytes => imagen == null ? null : base64Decode(imagen!);

  Map<String, dynamic> aJson() => {
        'imagen': imagen,
        'cambiado': cambiado.toUtc().toIso8601String(),
      };

  /// null si no es un logo válido.
  static LogoGuardado? desdeJson(Object? json) {
    if (json is! Map) return null;
    final cambiado = DateTime.tryParse('${json['cambiado']}');
    if (cambiado == null) return null;
    final imagen = json['imagen'];
    if (imagen != null && (imagen is! String || imagen.isEmpty)) return null;
    return LogoGuardado(imagen: imagen as String?, cambiado: cambiado);
  }
}

/// El logo personalizado; null = el logo de siempre. Todos los logos de la
/// app lo escuchan y cambian al instante.
final logoActual = ValueNotifier<Uint8List?>(null);

/// Sube en uno cada vez que se cambia el logo en ESTE dispositivo, para
/// guardarlo en el Drive.
final cambiosDelLogo = ValueNotifier<int>(0);

DateTime? _cambiado;

/// Lee el logo guardado en este dispositivo (al abrir la app).
Future<void> cargarLogo() async {
  try {
    final texto = await leerTextoGuardado(_archivoLogo);
    if (texto == null) return;
    final guardado = LogoGuardado.desdeJson(jsonDecode(texto));
    if (guardado == null) return;
    _cambiado = guardado.cambiado;
    logoActual.value = guardado.bytes;
  } catch (_) {
    // Si algo falla, queda el logo de siempre.
  }
}

/// El logo para guardar en los datos del Drive y en las copias. null si en
/// este dispositivo nunca se cambió.
LogoGuardado? logoParaGuardar() {
  final cambiado = _cambiado;
  if (cambiado == null) return null;
  final bytes = logoActual.value;
  return LogoGuardado(
    imagen: bytes == null ? null : base64Encode(bytes),
    cambiado: cambiado,
  );
}

/// Pone [bytes] como logo de toda la app (null = vuelve al de siempre).
/// [local] = true si lo cambió la persona en este dispositivo (entonces se
/// sube al Drive).
Future<void> cambiarLogo(
  Uint8List? bytes, {
  DateTime? cambiado,
  bool local = true,
}) async {
  final cuando = (cambiado ?? DateTime.now()).toUtc();
  _cambiado = cuando;
  logoActual.value = bytes;
  try {
    await guardarTexto(
      _archivoLogo,
      jsonEncode(
        LogoGuardado(
          imagen: bytes == null ? null : base64Encode(bytes),
          cambiado: cuando,
        ).aJson(),
      ),
    );
  } catch (_) {
    // Sin espacio para guardarlo: se ve igual mientras la app esté abierta.
  }
  if (local) cambiosDelLogo.value++;
}

/// Usa el logo que llegó del Drive o de una copia de seguridad si es más
/// nuevo que el de aquí. Con [siempre] (al restaurar) se usa de todas
/// formas. Devuelve true si cambió.
Future<bool> aplicarLogo(LogoGuardado? llegado, {bool siempre = false}) async {
  if (llegado == null) return false;
  final local = _cambiado;
  if (local != null &&
      (llegado.cambiado.isAtSameMomentAs(local) ||
          (!siempre && llegado.cambiado.isBefore(local)))) {
    return false;
  }
  await cambiarLogo(llegado.bytes, cambiado: llegado.cambiado, local: false);
  return true;
}

/// El logo de aquí es más nuevo que el que hay en [otro] (hay que subirlo).
bool logoMasNuevoQue(LogoGuardado? otro) {
  final local = _cambiado;
  if (local == null) return false;
  return otro == null || local.isAfter(otro.cambiado);
}

/// Vuelve al logo de siempre sin subir nada (al cambiar de cuenta o al
/// dejar la app como recién instalada).
Future<void> olvidarLogo() async {
  _cambiado = null;
  logoActual.value = null;
  try {
    await borrarTexto(_archivoLogo);
  } catch (_) {}
}

/// Convierte la imagen elegida a PNG de máximo [ladoMaximoLogo] de lado
/// (conserva la forma y la transparencia). Lanza [FormatException] si el
/// archivo no es una imagen.
Future<Uint8List> prepararLogo(Uint8List original) async {
  try {
    final buffer = await ui.ImmutableBuffer.fromUint8List(original);
    final codec = await ui.instantiateImageCodecWithSize(
      buffer,
      getTargetSize: (ancho, alto) {
        final mayor = math.max(ancho, alto);
        if (mayor <= ladoMaximoLogo) {
          return ui.TargetImageSize(width: ancho, height: alto);
        }
        final escala = ladoMaximoLogo / mayor;
        return ui.TargetImageSize(
          width: math.max(1, (ancho * escala).round()),
          height: math.max(1, (alto * escala).round()),
        );
      },
    );
    final cuadro = await codec.getNextFrame();
    final datos =
        await cuadro.image.toByteData(format: ui.ImageByteFormat.png);
    cuadro.image.dispose();
    codec.dispose();
    if (datos == null) throw const FormatException('Imagen vacía');
    return datos.buffer.asUint8List();
  } catch (_) {
    throw const FormatException(
      'Ese archivo no es una imagen. Elige una foto o un PNG o JPG.',
    );
  }
}
