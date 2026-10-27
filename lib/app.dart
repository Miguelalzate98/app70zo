import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/router.dart';
import 'core/theme/tema.dart';
import 'features/acceso/acceso_providers.dart';
import 'features/sincronizacion/sincronizacion_providers.dart';

/// Si la app queda en segundo plano más de este tiempo, al volver pide
/// el PIN otra vez. Protege el celular que se queda en la barra.
const tiempoBloqueoAutomatico = Duration(minutes: 2);

class App70zo extends ConsumerStatefulWidget {
  const App70zo({super.key});

  @override
  ConsumerState<App70zo> createState() => _App70zoState();
}

class _App70zoState extends ConsumerState<App70zo> {
  late final AppLifecycleListener _ciclo;
  DateTime? _enSegundoPlanDesde;

  @override
  void initState() {
    super.initState();
    _ciclo = AppLifecycleListener(
      onHide: () => _enSegundoPlanDesde = DateTime.now(),
      onShow: _alVolver,
    );
    // Conecta con Supabase si este celular ya está vinculado.
    Future.microtask(
      () => ref.read(sincronizacionProvider.notifier).iniciar(),
    );
  }

  void _alVolver() {
    ref.read(sincronizacionProvider.notifier).sincronizar();
    final desde = _enSegundoPlanDesde;
    _enSegundoPlanDesde = null;
    if (desde == null) return;

    final ausencia = DateTime.now().difference(desde);
    if (ausencia >= tiempoBloqueoAutomatico &&
        ref.read(sesionProvider) != null) {
      ref.read(sesionProvider.notifier).cerrar(automatica: true);
    }
  }

  @override
  void dispose() {
    _ciclo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final tema = construirTema();

    return MaterialApp.router(
      title: '70zo',
      debugShowCheckedModeBanner: false,
      theme: tema,
      darkTheme: tema,
      themeMode: ThemeMode.dark,
      locale: const Locale('es', 'CO'),
      supportedLocales: const [Locale('es', 'CO'), Locale('es')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: router,
    );
  }
}
