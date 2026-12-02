import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Flutter guarda en cada paso del historial un número que empieza en 0 al
/// abrir la app. Si es mayor que 0, hay una pantalla de la app atrás.
bool hayPantallaAnterior() {
  try {
    final estado = web.window.history.state?.dartify();
    if (estado is Map) {
      final n = estado['serialCount'];
      if (n is num) return n > 0;
    }
  } catch (_) {}
  return false;
}

void volverAPantallaAnterior() => web.window.history.back();
