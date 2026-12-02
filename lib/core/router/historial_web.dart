/// ¿Hay una pantalla anterior de la app en el historial del navegador?
/// (En el celular y el computador sin navegador no aplica.)
library;

export 'historial_web_io.dart'
    if (dart.library.js_interop) 'historial_web_navegador.dart';
