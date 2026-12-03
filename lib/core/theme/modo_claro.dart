import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../plataforma/almacen_texto.dart';
import 'tema.dart';

/// Archivo (o dato del navegador) donde este equipo recuerda el modo.
const _archivo = 'tema.txt';

/// Lee el modo guardado en este equipo. Se llama antes de abrir la app
/// para que arranque ya con los colores elegidos.
Future<void> cargarModoClaro() async {
  try {
    Colores70zo.claro = (await leerTextoGuardado(_archivo))?.trim() == 'claro';
  } catch (_) {
    Colores70zo.claro = false;
  }
}

/// true = modo claro. Es de cada equipo: no se sincroniza con el Drive.
final modoClaroProvider = NotifierProvider<ModoClaro, bool>(ModoClaro.new);

class ModoClaro extends Notifier<bool> {
  @override
  bool build() => Colores70zo.claro;

  Future<void> cambiar(bool claro) async {
    if (claro == state) return;
    Colores70zo.claro = claro;
    state = claro;
    ajustarBarrasDelSistema();
    // Después de cambiar el tema, se redibuja todo con los colores nuevos.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => reconstruirTodaLaApp(),
    );
    try {
      await guardarTexto(_archivo, claro ? 'claro' : 'oscuro');
    } catch (_) {
      // Si no se pudo guardar, el cambio dura hasta cerrar la app.
    }
  }
}
