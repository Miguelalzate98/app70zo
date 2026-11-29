import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../core/errores.dart';
import '../../core/theme/tema.dart';
import '../../core/widgets/logo.dart';
import '../cuenta/cuenta_providers.dart';
import '../cuenta/servicio_drive.dart';
import 'acceso_providers.dart';

/// Entrada a la app con la cuenta de Google.
class PantallaAcceso extends ConsumerStatefulWidget {
  const PantallaAcceso({super.key});

  @override
  ConsumerState<PantallaAcceso> createState() => _PantallaAccesoState();
}

class _PantallaAccesoState extends ConsumerState<PantallaAcceso> {
  bool _entrando = false;
  String? _paso;
  String? _error;
  bool _reabriendo = false;

  /// Antes de dejar los datos de una cuenta y pasar a otra, pregunta.
  Future<bool> _confirmarCambio(String anterior, String nueva) async {
    if (!mounted) return false;
    final seguir = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.swap_horiz_rounded),
        title: const Text('¿Cambiar de cuenta?'),
        content: Text(
          'Este dispositivo tiene los datos de $anterior.\n\n'
          'Si entras con $nueva verás los datos de esa cuenta, o la app '
          'empezará vacía si es nueva.\n\n'
          'Los datos de $anterior no se borran: quedan en su Google Drive '
          'y en una copia en este dispositivo. Vuelven cuando entres otra vez '
          'con esa cuenta.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Cambiar de cuenta'),
          ),
        ],
      ),
    );
    return seguir ?? false;
  }

  Future<void> _entrar() async {
    HapticFeedback.mediumImpact();
    setState(() {
      _entrando = true;
      _error = null;
      _paso = null;
    });
    try {
      await ref.read(cuentaProvider.notifier).entrar(
            avisar: (texto) {
              if (mounted) setState(() => _paso = texto);
            },
            confirmarCambio: _confirmarCambio,
          );
    } on CambioCancelado {
      // Eligió no cambiar de cuenta: no pasa nada.
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.uiUnavailable) {
        // En el navegador: se bloqueó la ventana de Google.
        _error = 'El navegador no dejó abrir la ventana de Google. Permite '
            'las ventanas emergentes para esta página e intenta de nuevo.';
      } else if (e.code != GoogleSignInExceptionCode.canceled) {
        _error = e.code == GoogleSignInExceptionCode.clientConfigurationError ||
                e.code == GoogleSignInExceptionCode.providerConfigurationError
            ? 'Google no reconoce esta cuenta para 70zo. Si es un correo '
                'nuevo, primero hay que autorizarlo.'
            : 'No se pudo entrar con Google. Revisa tu conexión e intenta '
                'de nuevo.';
      }
    } on SinPermisoDrive {
      _error = '70zo necesita permiso para guardar tus datos en Google '
          'Drive. Intenta de nuevo y elige "Permitir".';
    } on ErrorDrive {
      _error = 'Necesitas conexión a internet para entrar por primera vez.';
    } on ErrorValidacion catch (e) {
      _error = e.mensaje;
    } catch (e) {
      _error = 'No se pudo entrar. Intenta de nuevo.';
    } finally {
      if (mounted) {
        setState(() {
          _entrando = false;
          _paso = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cuenta = ref.watch(cuentaProvider);

    // Ya hay cuenta pero se cerró la sesión de la app (por ejemplo, al
    // traer datos del Drive): se vuelve a abrir sola.
    if (cuenta.value != null &&
        ref.watch(sesionProvider) == null &&
        !_reabriendo) {
      _reabriendo = true;
      Future.microtask(() async {
        try {
          await ref.read(cuentaProvider.notifier).reabrirSesion();
        } finally {
          _reabriendo = false;
        }
      });
    }

    final cargando = cuenta.isLoading || cuenta.value != null;

    return Scaffold(
      backgroundColor: Colores70zo.fondo,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, limites) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: limites.maxHeight),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(28, 32, 28, 24),
                    child: Column(
                      children: [
                        const SizedBox(height: 24),
                        const Logo70zo(tamano: 176, brillo: true),
                        const SizedBox(height: 32),
                        Text(
                          'Bienvenido',
                          style: tema.textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Inventario, cierres y compras de la discoteca, '
                          'siempre al día.',
                          textAlign: TextAlign.center,
                          style: tema.textTheme.bodyLarge?.copyWith(
                            color: Colores70zo.textoSecundario,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 48),
                        if (cargando)
                          const Padding(
                            padding: EdgeInsets.all(16),
                            child: CircularProgressIndicator(),
                          )
                        else ...[
                          _BotonGoogle(
                            ocupado: _entrando,
                            onPressed: _entrando ? null : _entrar,
                          ),
                          AnimatedSize(
                            duration: const Duration(milliseconds: 200),
                            child: _paso == null
                                ? const SizedBox(width: double.infinity)
                                : Padding(
                                    padding: const EdgeInsets.only(top: 16),
                                    child: Text(
                                      _paso!,
                                      textAlign: TextAlign.center,
                                      style: tema.textTheme.bodyMedium?.copyWith(
                                        color: Colores70zo.textoSecundario,
                                      ),
                                    ),
                                  ),
                          ),
                          if (_error != null) _Error(texto: _error!),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.lock_outline_rounded,
                                size: 14,
                                color: Colores70zo.textoSecundario,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  'Tus datos se guardan en tu Google Drive.',
                                  textAlign: TextAlign.center,
                                  style: tema.textTheme.bodySmall?.copyWith(
                                    color: Colores70zo.textoSecundario,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Error extends StatelessWidget {
  const _Error({required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colores70zo.naranja.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(Radios70zo.pequeno),
        border: Border.all(color: Colores70zo.naranja.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline_rounded, color: Colores70zo.naranja),
          const SizedBox(width: 10),
          Expanded(child: Text(texto)),
        ],
      ),
    );
  }
}

class _BotonGoogle extends StatelessWidget {
  const _BotonGoogle({required this.ocupado, required this.onPressed});

  final bool ocupado;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: Colores70zo.acento,
          foregroundColor: Colors.black,
          disabledBackgroundColor: Colores70zo.acento.withValues(alpha: 0.6),
          disabledForegroundColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Radios70zo.pequeno),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        onPressed: onPressed,
        child: ocupado
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.black,
                ),
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.account_circle_rounded, size: 24),
                  SizedBox(width: 10),
                  Text('Continuar con Google'),
                ],
              ),
      ),
    );
  }
}
