/// Abre el menú de "Compartir" con un archivo hecho por la app (un PDF,
/// un Excel o un respaldo).
///
/// - Celular y tableta: se guarda en la carpeta temporal y se comparte,
///   como siempre.
/// - Navegador: se comparte si el navegador lo permite (celular, iPad) y,
///   si no, se descarga (computador).
library;

export 'compartir_archivo_io.dart'
    if (dart.library.js_interop) 'compartir_archivo_web.dart';
