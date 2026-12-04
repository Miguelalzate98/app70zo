import '../../core/bitacora/bitacora.dart';
import '../../core/database/database.dart';

/// Las personas que usan la app. Hoy se entra con la cuenta de Google y
/// la sesión es la del administrador (ver CuentaNotifier._abrirSesion).
class UsuariosRepository {
  UsuariosRepository(this._db, this._bitacora);

  final AppDatabase _db;
  final Bitacora _bitacora;

  Stream<Usuario?> observarPorId(String id) {
    final consulta = _db.select(_db.usuarios)..where((t) => t.id.equals(id));
    return consulta.watchSingleOrNull();
  }

  Future<void> registrarSalida(Usuario usuario, {required bool automatica}) {
    return _bitacora.registrar(
      entidad: 'acceso',
      entidadId: usuario.id,
      accion: automatica ? 'bloqueo_automatico' : 'salida',
      descripcion: automatica
          ? 'La app se bloqueó por inactividad (${usuario.nombre})'
          : '${usuario.nombre} cerró sesión',
      usuarioId: usuario.id,
    );
  }
}
