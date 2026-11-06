import 'dart:ui';

/// Punto de la pantalla desde donde sale la ventana de "Compartir".
///
/// En iPad, Apple muestra esa ventana como una burbuja que apunta a un
/// lugar de la pantalla; si no se le dice cuál, la app se cierra. Aquí sale
/// desde el centro. En Android y iPhone no cambia nada.
Rect origenCompartir() {
  final vistas = PlatformDispatcher.instance.views;
  if (vistas.isEmpty) return const Rect.fromLTWH(0, 0, 1, 1);
  final vista = vistas.first;
  final tamano = vista.physicalSize / vista.devicePixelRatio;
  if (tamano.isEmpty) return const Rect.fromLTWH(0, 0, 1, 1);
  return Rect.fromCenter(
    center: Offset(tamano.width / 2, tamano.height / 2),
    width: 1,
    height: 1,
  );
}
