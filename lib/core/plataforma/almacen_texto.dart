/// Textos pequeños que la app guarda en el dispositivo (la cuenta, la
/// huella, los avisos...).
///
/// - Celular y tableta: un archivo en la carpeta de documentos de la app
///   (los mismos archivos de siempre: cuenta.json, bloqueo.json...).
/// - Navegador (versión web): el almacenamiento del navegador.
library;

export 'almacen_texto_io.dart'
    if (dart.library.js_interop) 'almacen_texto_web.dart';
