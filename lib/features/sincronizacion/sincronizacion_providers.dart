import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errores.dart';
import '../../core/providers.dart';
import 'servicio_sincronizacion.dart';

/// Cada cuánto se sincroniza solo mientras la app está abierta.
const intervaloSincronizacion = Duration(minutes: 2);

final servicioSincronizacionProvider = Provider<ServicioSincronizacion>((ref) {
  return ServicioSincronizacion(ref.watch(baseDatosProvider));
});

class EstadoSincronizacion {
  const EstadoSincronizacion({
    this.vinculado = false,
    this.enCurso = false,
    this.correo,
    this.ultima,
    this.error,
    this.pendientes = 0,
  });

  final bool vinculado;
  final bool enCurso;
  final String? correo;
  final DateTime? ultima;
  final String? error;
  final int pendientes;

  EstadoSincronizacion copiar({
    bool? vinculado,
    bool? enCurso,
    String? correo,
    DateTime? ultima,
    String? error,
    bool borrarError = false,
    int? pendientes,
  }) {
    return EstadoSincronizacion(
      vinculado: vinculado ?? this.vinculado,
      enCurso: enCurso ?? this.enCurso,
      correo: correo ?? this.correo,
      ultima: ultima ?? this.ultima,
      error: borrarError ? null : (error ?? this.error),
      pendientes: pendientes ?? this.pendientes,
    );
  }
}

class SincronizacionNotifier extends Notifier<EstadoSincronizacion> {
  Timer? _reloj;

  ServicioSincronizacion get _servicio =>
      ref.read(servicioSincronizacionProvider);

  @override
  EstadoSincronizacion build() {
    ref.onDispose(() => _reloj?.cancel());
    return const EstadoSincronizacion();
  }

  /// Se llama al abrir la app.
  Future<void> iniciar() async {
    try {
      final vinculado = await _servicio.iniciar();
      final estado = await _servicio.leerEstado();
      state = state.copiar(
        vinculado: vinculado,
        correo: estado.correo,
        ultima: estado.ultimaSincronizacion,
        error: estado.ultimoError,
        pendientes: await _servicio.contarPendientes(),
      );
      if (vinculado) {
        _programar();
        unawaited(sincronizar());
      }
    } catch (error) {
      state = state.copiar(error: 'No se pudo conectar: $error');
    }
  }

  void _programar() {
    _reloj?.cancel();
    _reloj = Timer.periodic(intervaloSincronizacion, (_) => sincronizar());
  }

  /// Sincroniza si el celular está vinculado. No lanza errores: los deja
  /// en el estado para mostrarlos.
  Future<void> sincronizar() async {
    if (!state.vinculado || state.enCurso) return;
    state = state.copiar(enCurso: true);
    try {
      await _servicio.sincronizar();
      state = state.copiar(
        enCurso: false,
        ultima: DateTime.now(),
        borrarError: true,
        pendientes: await _servicio.contarPendientes(),
      );
    } catch (_) {
      final estado = await _servicio.leerEstado();
      state = state.copiar(
        enCurso: false,
        error: estado.ultimoError ?? 'No se pudo sincronizar.',
        pendientes: await _servicio.contarPendientes(),
      );
    }
  }

  /// Vincula el celular. Lanza [ConfirmacionRequerida] si Supabase ya tiene
  /// datos y [reemplazarLocal] es false, o [ErrorValidacion].
  Future<ResultadoSincronizacion> vincular({
    required String url,
    required String claveAnonima,
    required String correo,
    required String clave,
    bool reemplazarLocal = false,
  }) async {
    state = state.copiar(enCurso: true, borrarError: true);
    try {
      final resultado = await _servicio.vincular(
        url: url,
        claveAnonima: claveAnonima,
        correo: correo,
        clave: clave,
        reemplazarLocal: reemplazarLocal,
      );
      state = EstadoSincronizacion(
        vinculado: true,
        correo: correo.trim(),
        ultima: DateTime.now(),
        pendientes: await _servicio.contarPendientes(),
      );
      _programar();
      return resultado;
    } on ConfirmacionRequerida {
      state = state.copiar(enCurso: false);
      rethrow;
    } on ErrorValidacion {
      state = state.copiar(enCurso: false);
      rethrow;
    } catch (error) {
      state = state.copiar(enCurso: false, error: '$error');
      rethrow;
    }
  }

  Future<void> desvincular() async {
    _reloj?.cancel();
    await _servicio.desvincular();
    state = EstadoSincronizacion(
      pendientes: await _servicio.contarPendientes(),
    );
  }
}

final sincronizacionProvider =
    NotifierProvider<SincronizacionNotifier, EstadoSincronizacion>(
  SincronizacionNotifier.new,
);
