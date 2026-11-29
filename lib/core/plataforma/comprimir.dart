/// Comprime y descomprime con gzip (el formato de los respaldos .70zo).
///
/// - Celular y tableta: el gzip del sistema (rápido).
/// - Navegador: el paquete archive (el navegador no tiene el del sistema).
///
/// Los dos producen y leen el mismo formato: un respaldo hecho en el
/// celular se abre en la web y al revés.
library;

export 'comprimir_io.dart' if (dart.library.js_interop) 'comprimir_web.dart';
