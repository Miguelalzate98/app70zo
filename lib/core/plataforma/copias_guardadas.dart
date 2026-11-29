/// Copias de seguridad guardadas en el dispositivo.
///
/// - Celular y tableta: archivos en la carpeta "respaldos" de la app (la
///   misma de siempre).
/// - Navegador (versión web): la base de datos del navegador (IndexedDB),
///   que aguanta archivos grandes.
///
/// Todas las versiones tienen las mismas funciones:
/// `listarCopias`, `guardarCopia`, `leerCopia`, `borrarCopia` y
/// `renombrarCopia`.
library;

export 'copia_guardada.dart';
export 'copias_guardadas_io.dart'
    if (dart.library.js_interop) 'copias_guardadas_web.dart';
