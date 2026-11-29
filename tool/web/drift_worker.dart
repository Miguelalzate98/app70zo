// Ayudante de la base de datos en el navegador (versión web).
//
// No es parte de la app del celular: al publicar la web se convierte en
// drift_worker.js (lo hace tool/web/preparar_web.sh), y la base de datos
// lo usa para compartir los datos entre pestañas abiertas.
import 'package:drift/wasm.dart';

void main() => WasmDatabase.workerMainForOpen();
