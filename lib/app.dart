import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/database/database.dart';
import 'core/providers.dart';
import 'core/router/router.dart';
import 'core/theme/modo_claro.dart';
import 'core/theme/tema.dart';
import 'core/utils/jornada.dart';
import 'features/ajustes/ajustes_en_equipo.dart';
import 'features/ajustes/ajustes_providers.dart';
import 'features/avisos/servicio_avisos.dart';
import 'features/cuenta/bloqueo.dart';
import 'features/cuenta/cuenta_providers.dart';
import 'features/respaldo/respaldo_providers.dart';

class App70zo extends ConsumerStatefulWidget {
  const App70zo({super.key});

  @override
  ConsumerState<App70zo> createState() => _App70zoState();
}

class _App70zoState extends ConsumerState<App70zo> {
  late final AppLifecycleListener _ciclo;

  @override
  void initState() {
    super.initState();
    _ciclo = AppLifecycleListener(
      // Al salir de la app, lo que falte se sube a Google Drive.
      onHide: () => ref.read(nubeProvider.notifier).subirSiHayCambios(),
      onShow: _alVolver,
    );
    // Abre la cuenta de Google guardada (si la hay) y trae lo que otro
    // dispositivo haya guardado en el Drive.
    Future.microtask(() => ref.read(cuentaProvider.future));
    Future.delayed(
      const Duration(seconds: 3),
      () => ref.read(nubeProvider.notifier).sincronizar(),
    );
    // Pide permiso para los avisos de "no se ha cerrado la noche".
    Future.delayed(const Duration(seconds: 2), () async {
      try {
        final preferencias = await ref.read(preferenciasAvisosProvider.future);
        if (preferencias.activos) {
          await ref.read(servicioAvisosProvider).pedirPermiso();
        }
      } catch (_) {}
    });
    // Respaldo automático diario en el celular (si falla, no pasa nada).
    Future.delayed(const Duration(seconds: 5), () async {
      try {
        await ref.read(servicioRespaldoProvider).respaldoAutomaticoSiToca();
      } catch (_) {}
    });
  }

  DateTime? _ultimoPermiso;

  /// En el navegador el permiso de Google Drive dura una hora. Si venció y
  /// hay algo por guardar, el siguiente toque en cualquier parte de la app
  /// lo renueva solo (Google solo puede mostrar su ventana justo después de
  /// un toque) y se guarda lo pendiente.
  void _alTocar(PointerDownEvent _) {
    if (!kIsWeb) return;
    final nube = ref.read(nubeProvider);
    if (!nube.sinPermiso || nube.subiendo) return;
    final ahora = DateTime.now();
    final ultimo = _ultimoPermiso;
    if (ultimo != null && ahora.difference(ultimo).inSeconds < 60) return;
    _ultimoPermiso = ahora;
    ref.read(nubeProvider.notifier).subir(pedir: true);
  }

  Future<void> _colaAjustes = Future.value();

  /// Versión web: cada vez que cambian el nombre o la hora de la noche se
  /// guarda una copia al instante en el navegador; si la base de datos
  /// quedó con unos más viejos (no alcanzó a guardarse antes de cerrar o
  /// recargar la app), se vuelven a poner. Ver ajustes_en_equipo.dart.
  void _alCambiarAjustes() {
    if (!kIsWeb) return;
    _colaAjustes = _colaAjustes.then((_) async {
      try {
        await _revisarAjustes();
      } catch (_) {
        // Si algo falla, quedan los ajustes como estén.
      }
    });
  }

  Future<void> _revisarAjustes() async {
    final db = ref.read(baseDatosProvider);
    // Base vacía (recién abierta, antes de traer los datos del Drive): sus
    // ajustes son los de fábrica y no cuentan.
    if (!await hayDatos(db)) return;
    final repositorio = ref.read(configuracionRepositoryProvider);
    final actual = await repositorio.leerSiExiste();
    if (actual == null) return;
    final String? correo;
    try {
      correo = (await ref.read(cuentaProvider.future))?.correo;
    } catch (_) {
      return;
    }
    final guardados = await leerAjustesDelEquipo();
    if (guardados != null &&
        hayQueReponerAjustes(guardados, actual, correo: correo)) {
      await repositorio.reponer(
            nombre: guardados.nombre,
            hora: horasCortePermitidas.contains(guardados.hora)
                ? guardados.hora
                : actual.horaCorteJornada,
            cambiado: guardados.cambiado,
          );
      return;
    }
    await recordarAjustesDelEquipo(actual, correo: correo);
  }

  void _alVolver() {
    // Vuelve a programar los avisos (pudo pasar la noche).
    ref.invalidate(programadorAvisosProvider);
    // Trae lo que otro dispositivo haya guardado y sube lo que falte (por
    // ejemplo, si no había internet).
    ref.read(nubeProvider.notifier).sincronizar();
  }

  /// Celular: siempre vertical. Tableta (iPad o tablet Android): en
  /// cualquier posición, como cualquier app de tableta.
  bool? _esTableta;

  void _ajustarOrientacion(Size tamano) {
    // En el navegador la orientación la maneja el navegador.
    if (kIsWeb || tamano.isEmpty) return;
    final tableta = tamano.shortestSide >= 600;
    if (_esTableta == tableta) return;
    _esTableta = tableta;
    SystemChrome.setPreferredOrientations(
      tableta ? DeviceOrientation.values : const [DeviceOrientation.portraitUp],
    );
  }

  @override
  void dispose() {
    _ciclo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    // Mantiene programados los avisos de cierre de la noche.
    ref.watch(programadorAvisosProvider);
    // Avisa en el celular cuando un producto llega al mínimo.
    ref.watch(vigilanteStockProvider);
    // Mantiene activo el guardado automático en Google Drive.
    ref.listen(nubeProvider, (anterior, siguiente) {});
    // Copia instantánea del nombre y la hora de la noche (versión web).
    ref.listen<AsyncValue<Configuracion>>(configuracionProvider, (_, valor) {
      if (valor.hasValue) _alCambiarAjustes();
    });
    // Modo claro u oscuro (Ajustes): el tema se arma con los colores de
    // ese modo.
    final claro = ref.watch(modoClaroProvider);
    final tema = construirTema();

    return MaterialApp.router(
      title: '70zo',
      debugShowCheckedModeBanner: false,
      theme: tema,
      darkTheme: tema,
      themeMode: claro ? ThemeMode.light : ThemeMode.dark,
      locale: const Locale('es', 'CO'),
      supportedLocales: const [Locale('es', 'CO'), Locale('es')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: router,
      // Letra del celular muy grande o muy pequeña: se limita para que
      // ninguna pantalla se desarme. Encima va la huella o el rostro.
      builder: (context, child) {
        final medidas = MediaQuery.of(context);
        _ajustarOrientacion(medidas.size);
        return MediaQuery(
          data: medidas.copyWith(
            textScaler: medidas.textScaler.clamp(
              minScaleFactor: 0.9,
              maxScaleFactor: 1.2,
            ),
          ),
          child: Listener(
            behavior: HitTestBehavior.translucent,
            onPointerDown: _alTocar,
            child: ConBloqueo(child: child ?? const SizedBox()),
          ),
        );
      },
    );
  }
}
