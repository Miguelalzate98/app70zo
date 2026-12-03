import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'core/logo_app.dart';
import 'core/theme/modo_claro.dart';
import 'core/theme/tema.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // La app se usa siempre vertical, en cualquier celular. (En el navegador
  // eso lo decide el navegador.)
  if (!kIsWeb) {
    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  }
  // Modo claro u oscuro, el que se eligió en este equipo.
  await cargarModoClaro();
  // Barras del sistema iguales al fondo de la app.
  ajustarBarrasDelSistema();
  await initializeDateFormatting('es');
  // El logo elegido en Ajustes (si hay), antes de mostrar cualquier pantalla.
  await cargarLogo();
  runApp(const ProviderScope(child: App70zo()));
}
