import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../../core/providers.dart';
import 'rol.dart';
import 'usuarios_repository.dart';

final usuariosRepositoryProvider = Provider<UsuariosRepository>((ref) {
  return UsuariosRepository(
    ref.watch(baseDatosProvider),
    ref.watch(bitacoraProvider),
  );
});

final usuariosActivosProvider = StreamProvider<List<Usuario>>((ref) {
  return ref.watch(usuariosRepositoryProvider).observarActivos();
});

final todosUsuariosProvider = StreamProvider<List<Usuario>>((ref) {
  return ref.watch(usuariosRepositoryProvider).observarTodos();
});

/// Quién tiene la sesión abierta (null = nadie, se muestra el ingreso).
///
/// Mientras hay sesión, se vigila la fila del usuario: si lo desactivan,
/// la sesión se cierra sola; si le cambian el nombre o el rol, se
/// actualiza al instante.
class SesionNotifier extends Notifier<Usuario?> {
  StreamSubscription<Usuario?>? _vigilancia;

  @override
  Usuario? build() {
    ref.onDispose(() => _vigilancia?.cancel());
    return null;
  }

  void iniciar(Usuario usuario) {
    _vigilancia?.cancel();
    state = usuario;
    _vigilancia = ref
        .read(usuariosRepositoryProvider)
        .observarPorId(usuario.id)
        .listen((fila) {
      if (fila == null || !fila.activo || fila.eliminadoEn != null) {
        _terminar();
      } else {
        state = fila;
      }
    });
  }

  /// Cierra la sesión y lo deja en la bitácora.
  Future<void> cerrar({bool automatica = false}) async {
    final usuario = state;
    _terminar();
    if (usuario != null) {
      await ref
          .read(usuariosRepositoryProvider)
          .registrarSalida(usuario, automatica: automatica);
    }
  }

  void _terminar() {
    _vigilancia?.cancel();
    _vigilancia = null;
    state = null;
  }
}

final sesionProvider =
    NotifierProvider<SesionNotifier, Usuario?>(SesionNotifier.new);

final esAdminProvider = Provider<bool>((ref) {
  return ref.watch(sesionProvider)?.esAdmin ?? false;
});
