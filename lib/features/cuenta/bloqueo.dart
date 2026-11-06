import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/theme/tema.dart';
import '../../core/widgets/logo.dart';
import '../acceso/acceso_providers.dart';
import 'cuenta_providers.dart';

/// Si la app queda en segundo plano más de este tiempo, al volver pide la
/// huella o el rostro otra vez.
const tiempoParaBloquear = Duration(minutes: 1);

class EstadoBloqueo {
  const EstadoBloqueo({
    this.cargado = false,
    this.disponible = false,
    this.activo = false,
    this.bloqueado = false,
  });

  /// Ya se leyó la preferencia guardada.
  final bool cargado;

  /// El celular tiene huella, rostro o bloqueo de pantalla.
  final bool disponible;

  /// La persona quiere entrar con huella o rostro.
  final bool activo;

  /// La app está tapada esperando la huella o el rostro.
  final bool bloqueado;

  EstadoBloqueo copiar({
    bool? cargado,
    bool? disponible,
    bool? activo,
    bool? bloqueado,
  }) =>
      EstadoBloqueo(
        cargado: cargado ?? this.cargado,
        disponible: disponible ?? this.disponible,
        activo: activo ?? this.activo,
        bloqueado: bloqueado ?? this.bloqueado,
      );
}

class BloqueoNotifier extends Notifier<EstadoBloqueo> {
  final _auth = LocalAuthentication();
  DateTime? _ocultaDesde;
  bool _autenticando = false;

  @override
  EstadoBloqueo build() {
    final ciclo = AppLifecycleListener(
      onHide: _alOcultar,
      onShow: _alMostrar,
    );
    ref.onDispose(ciclo.dispose);

    // Si acaba de entrar con el botón de Google, ya se identificó: no se
    // le pide la huella enseguida.
    ref.listen(cuentaProvider, (anterior, siguiente) {
      final veniaSinCuenta = anterior != null &&
          !anterior.isLoading &&
          anterior.value == null;
      if (veniaSinCuenta && siguiente.value != null) desbloquear();
    });

    Future.microtask(_cargar);
    return const EstadoBloqueo();
  }

  static Future<File> _archivo() async {
    final carpeta = await getApplicationDocumentsDirectory();
    return File('${carpeta.path}/bloqueo.json');
  }

  Future<void> _cargar() async {
    var disponible = false;
    try {
      disponible = await _auth.isDeviceSupported();
    } catch (_) {}

    bool? guardado;
    try {
      final archivo = await _archivo();
      if (await archivo.exists()) {
        final datos = jsonDecode(await archivo.readAsString());
        guardado = datos['activo'] == true;
      }
    } catch (_) {}

    // La primera vez queda activado si el celular lo permite.
    final activo = disponible && (guardado ?? true);
    state = EstadoBloqueo(
      cargado: true,
      disponible: disponible,
      activo: activo,
      bloqueado: activo,
    );
  }

  Future<void> _guardar(bool activo) async {
    try {
      final archivo = await _archivo();
      await archivo.writeAsString(jsonEncode({'activo': activo}), flush: true);
    } catch (_) {}
  }

  void _alOcultar() {
    if (_autenticando) return;
    _ocultaDesde = DateTime.now();
  }

  void _alMostrar() {
    final desde = _ocultaDesde;
    _ocultaDesde = null;
    if (desde == null || !state.activo) return;
    if (DateTime.now().difference(desde) >= tiempoParaBloquear) {
      state = state.copiar(bloqueado: true);
    }
  }

  void desbloquear() {
    if (state.bloqueado) state = state.copiar(bloqueado: false);
  }

  /// Muestra la ventana de huella o rostro del celular. Si falla, deja
  /// usar el PIN o patrón del celular.
  Future<bool> _verificar(String motivo) async {
    if (_autenticando) return false;
    _autenticando = true;
    try {
      return await _auth.authenticate(
        localizedReason: motivo,
        persistAcrossBackgrounding: true,
      );
    } catch (_) {
      return false;
    } finally {
      _autenticando = false;
    }
  }

  Future<bool> intentarDesbloquear() async {
    final ok = await _verificar('Usa tu huella o rostro para entrar a 70zo');
    if (ok) {
      HapticFeedback.lightImpact();
      desbloquear();
    }
    return ok;
  }

  /// Activa o apaga el ingreso con huella o rostro. Para activarlo pide la
  /// huella una vez, así se confirma que funciona.
  Future<bool> cambiar(bool activo) async {
    if (activo) {
      final ok = await _verificar('Confirma tu huella o rostro para activarlo');
      if (!ok) return false;
    }
    await _guardar(activo);
    state = state.copiar(activo: activo, bloqueado: false);
    return true;
  }
}

final bloqueoProvider = NotifierProvider<BloqueoNotifier, EstadoBloqueo>(
  BloqueoNotifier.new,
);

// ---------------------------------------------------------------------------
// Pantalla que tapa la app hasta poner la huella o el rostro
// ---------------------------------------------------------------------------

/// Envuelve toda la app: si está bloqueada, la tapa con la pantalla de
/// huella o rostro.
class ConBloqueo extends ConsumerWidget {
  const ConBloqueo({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bloqueo = ref.watch(bloqueoProvider);
    final conSesion = ref.watch(sesionProvider) != null;
    final tapar =
        conSesion && (!bloqueo.cargado || (bloqueo.activo && bloqueo.bloqueado));

    return Stack(
      children: [
        child,
        if (tapar) const Positioned.fill(child: _PantallaBloqueo()),
      ],
    );
  }
}

class _PantallaBloqueo extends ConsumerStatefulWidget {
  const _PantallaBloqueo();

  @override
  ConsumerState<_PantallaBloqueo> createState() => _PantallaBloqueoState();
}

class _PantallaBloqueoState extends ConsumerState<_PantallaBloqueo> {
  bool _fallo = false;

  @override
  void initState() {
    super.initState();
    // Pide la huella sola apenas aparece (y cuando termina de cargar).
    ref.listenManual(
      bloqueoProvider,
      (anterior, siguiente) {
        final listo =
            siguiente.cargado && siguiente.activo && siguiente.bloqueado;
        final antes = anterior != null &&
            anterior.cargado &&
            anterior.activo &&
            anterior.bloqueado;
        if (listo && !antes) {
          WidgetsBinding.instance.addPostFrameCallback((_) => _intentar());
        }
      },
      fireImmediately: true,
    );
  }

  Future<void> _intentar() async {
    if (!mounted) return;
    setState(() => _fallo = false);
    final ok = await ref.read(bloqueoProvider.notifier).intentarDesbloquear();
    if (!ok && mounted) setState(() => _fallo = true);
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final bloqueo = ref.watch(bloqueoProvider);
    final cuenta = ref.watch(cuentaProvider).value;
    final nombre = (cuenta?.nombre ?? '').trim();
    final inicial =
        nombre.isEmpty ? '?' : nombre.characters.first.toUpperCase();

    final primerNombre = nombre.split(' ').first;

    return Material(
      color: Colores70zo.fondo,
      child: SafeArea(
        child: !bloqueo.cargado
            ? const SizedBox.expand()
            : Padding(
                padding: const EdgeInsets.fromLTRB(28, 24, 28, 32),
                child: Column(
                  children: [
                    const Spacer(flex: 2),
                    const Logo70zo(tamano: 150, brillo: true),
                    const SizedBox(height: 32),
                    Text(
                      primerNombre.isEmpty ? 'Hola' : 'Hola, $primerNombre',
                      style: tema.textTheme.headlineSmall,
                    ),
                    if (cuenta != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.fromLTRB(6, 6, 14, 6),
                        decoration: BoxDecoration(
                          color: Colores70zo.superficieMedia,
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: Colores70zo.borde),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _Avatar(url: cuenta.foto, inicial: inicial),
                            const SizedBox(width: 10),
                            Flexible(
                              child: Text(
                                cuenta.correo,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: tema.textTheme.bodyMedium?.copyWith(
                                  color: Colores70zo.textoSecundario,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const Spacer(flex: 3),
                    Material(
                      color: Colores70zo.acento.withValues(alpha: 0.12),
                      shape: const CircleBorder(
                        side: BorderSide(color: Colores70zo.acento, width: 2),
                      ),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: _intentar,
                        child: const Padding(
                          padding: EdgeInsets.all(20),
                          child: Icon(
                            Icons.fingerprint_rounded,
                            size: 56,
                            color: Colores70zo.acento,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _fallo
                          ? 'No se pudo verificar. Toca para intentar de nuevo.'
                          : 'Toca para desbloquear',
                      textAlign: TextAlign.center,
                      style: tema.textTheme.bodyMedium?.copyWith(
                        color: _fallo
                            ? Colores70zo.naranja
                            : Colores70zo.textoSecundario,
                      ),
                    ),
                    const Spacer(),
                  ],
                ),
              ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.url, required this.inicial});

  final String? url;
  final String inicial;

  @override
  Widget build(BuildContext context) {
    final letra = Container(
      width: 32,
      height: 32,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colores70zo.acentoClaro, Colores70zo.acento],
        ),
      ),
      child: Text(
        inicial,
        style: const TextStyle(
          color: Colors.black,
          fontSize: 14,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
    if (url == null) return letra;
    return ClipOval(
      child: Image.network(
        url!,
        width: 32,
        height: 32,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stack) => letra,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Interruptor para la pestaña Más
// ---------------------------------------------------------------------------

class TarjetaBiometria extends ConsumerWidget {
  const TarjetaBiometria({super.key});

  Future<void> _cambiar(
    BuildContext context,
    WidgetRef ref,
    bool activo,
  ) async {
    HapticFeedback.selectionClick();
    final mensajero = ScaffoldMessenger.of(context);
    final ok = await ref.read(bloqueoProvider.notifier).cambiar(activo);
    mensajero.showSnackBar(
      SnackBar(
        content: Text(
          !ok
              ? 'No se activó: no se pudo verificar tu huella o rostro.'
              : activo
                  ? 'Listo: 70zo pedirá tu huella o rostro al entrar.'
                  : 'Listo: 70zo ya no pedirá huella ni rostro.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final bloqueo = ref.watch(bloqueoProvider);
    final color = bloqueo.activo ? Colores70zo.verde : Colores70zo.naranja;

    return Material(
      color: Colores70zo.superficieMedia,
      borderRadius: BorderRadius.circular(Radios70zo.tarjeta),
      child: InkWell(
        borderRadius: BorderRadius.circular(Radios70zo.tarjeta),
        onTap: bloqueo.disponible
            ? () => _cambiar(context, ref, !bloqueo.activo)
            : null,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 10, 14),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.fingerprint_rounded, color: color),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Entrar con huella o rostro',
                      style: tema.textTheme.titleMedium,
                    ),
                    Text(
                      !bloqueo.disponible
                          ? 'Tu dispositivo no tiene huella, rostro ni bloqueo '
                              'de pantalla configurado.'
                          : bloqueo.activo
                              ? 'Se pide al abrir la app y al volver después '
                                  'de 1 minuto.'
                              : 'Apagado: la app abre directo.',
                      style: tema.textTheme.bodySmall?.copyWith(
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: bloqueo.activo,
                onChanged: bloqueo.disponible
                    ? (v) => _cambiar(context, ref, v)
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
