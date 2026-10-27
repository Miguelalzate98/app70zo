import 'package:drift/drift.dart';

import '../../core/bitacora/bitacora.dart';
import '../../core/database/database.dart';
import '../../core/errores.dart';
import 'pin.dart';
import 'rol.dart';

/// Crea, cambia y verifica a las personas que usan la app.
class UsuariosRepository {
  UsuariosRepository(this._db, this._bitacora);

  final AppDatabase _db;
  final Bitacora _bitacora;

  /// Todos los usuarios (activos primero), para la pantalla de gestión.
  Stream<List<Usuario>> observarTodos() {
    final consulta = _db.select(_db.usuarios)
      ..where((t) => t.eliminadoEn.isNull())
      ..orderBy([
        (t) => OrderingTerm.desc(t.activo),
        (t) => OrderingTerm.asc(t.nombre),
      ]);
    return consulta.watch();
  }

  /// Usuarios que pueden ingresar.
  Stream<List<Usuario>> observarActivos() {
    final consulta = _db.select(_db.usuarios)
      ..where((t) => t.eliminadoEn.isNull() & t.activo.equals(true))
      ..orderBy([(t) => OrderingTerm.asc(t.nombre)]);
    return consulta.watch();
  }

  Stream<Usuario?> observarPorId(String id) {
    final consulta = _db.select(_db.usuarios)..where((t) => t.id.equals(id));
    return consulta.watchSingleOrNull();
  }

  /// Se usa una sola vez: cuando la app todavía no tiene usuarios.
  Future<Usuario> crearPrimerAdministrador({
    required String nombre,
    required String pin,
  }) async {
    final limpio = _validarNombre(nombre);
    _exigirPinValido(pin);

    return _db.transaction(() async {
      final existentes = await (_db.select(_db.usuarios)
            ..where((t) => t.eliminadoEn.isNull()))
          .get();
      if (existentes.isNotEmpty) {
        throw const ErrorValidacion(
          'Ya hay usuarios creados. Ingresa con tu PIN.',
        );
      }

      final usuario = await _insertar(limpio, Rol.admin, pin);
      await _bitacora.registrar(
        entidad: 'usuario',
        entidadId: usuario.id,
        accion: 'crear',
        descripcion: 'Creó el primer administrador: "$limpio"',
        usuarioId: usuario.id,
      );
      return usuario;
    });
  }

  Future<Usuario> crear({
    required String nombre,
    required Rol rol,
    required String pin,
  }) async {
    final limpio = _validarNombre(nombre);
    _exigirPinValido(pin);

    return _db.transaction(() async {
      await _verificarNombreLibre(limpio);
      final usuario = await _insertar(limpio, rol, pin);
      await _bitacora.registrar(
        entidad: 'usuario',
        entidadId: usuario.id,
        accion: 'crear',
        descripcion: 'Agregó a "$limpio" como ${rol.etiqueta.toLowerCase()}',
        detalle: {'nombre': limpio, 'rol': rol.codigo},
      );
      return usuario;
    });
  }

  /// Revisa el PIN. Devuelve el usuario actualizado si es correcto, o
  /// null si no lo es. Los intentos fallidos también quedan en la bitácora.
  Future<Usuario?> ingresar(Usuario usuario, String pin) async {
    return _db.transaction(() async {
      final actual = await (_db.select(_db.usuarios)
            ..where((t) => t.id.equals(usuario.id)))
          .getSingleOrNull();
      if (actual == null || !actual.activo || actual.eliminadoEn != null) {
        throw const ErrorValidacion('Este usuario ya no está activo.');
      }

      final correcto =
          verificarPin(pin, sal: actual.pinSal, hash: actual.pinHash);

      await _bitacora.registrar(
        entidad: 'acceso',
        entidadId: actual.id,
        accion: correcto ? 'ingreso' : 'ingreso_fallido',
        descripcion: correcto
            ? '${actual.nombre} ingresó'
            : 'PIN incorrecto para ${actual.nombre}',
        usuarioId: actual.id,
      );

      if (!correcto) return null;

      final ahora = DateTime.now();
      await (_db.update(_db.usuarios)..where((t) => t.id.equals(actual.id)))
          .write(UsuariosCompanion(ultimoIngreso: Value(ahora)));
      return actual.copyWith(ultimoIngreso: Value(ahora));
    });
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

  Future<void> renombrar(Usuario usuario, String nuevoNombre) async {
    final limpio = _validarNombre(nuevoNombre);
    if (limpio == usuario.nombre) return;

    await _db.transaction(() async {
      await _verificarNombreLibre(limpio, exceptoId: usuario.id);
      await _escribir(usuario.id, UsuariosCompanion(nombre: Value(limpio)));
      await _bitacora.registrar(
        entidad: 'usuario',
        entidadId: usuario.id,
        accion: 'actualizar',
        descripcion: 'Cambió el nombre de "${usuario.nombre}" a "$limpio"',
        detalle: {'antes': usuario.nombre, 'despues': limpio},
      );
    });
  }

  Future<void> cambiarPin(Usuario usuario, String nuevoPin) async {
    _exigirPinValido(nuevoPin);
    final sal = generarSal();

    await _db.transaction(() async {
      await _escribir(
        usuario.id,
        UsuariosCompanion(
          pinHash: Value(hashPin(nuevoPin, sal)),
          pinSal: Value(sal),
        ),
      );
      await _bitacora.registrar(
        entidad: 'usuario',
        entidadId: usuario.id,
        accion: 'cambiar_pin',
        descripcion: 'Cambió el PIN de "${usuario.nombre}"',
      );
    });
  }

  Future<void> cambiarRol(Usuario usuario, Rol nuevoRol) async {
    if (usuario.rolUsuario == nuevoRol) return;

    await _db.transaction(() async {
      if (usuario.esAdmin) await _verificarQuedaOtroAdmin(usuario);
      await _escribir(usuario.id, UsuariosCompanion(rol: Value(nuevoRol.codigo)));
      await _bitacora.registrar(
        entidad: 'usuario',
        entidadId: usuario.id,
        accion: 'cambiar_rol',
        descripcion: 'Cambió a "${usuario.nombre}" de '
            '${usuario.rolUsuario.etiqueta.toLowerCase()} a '
            '${nuevoRol.etiqueta.toLowerCase()}',
        detalle: {'antes': usuario.rol, 'despues': nuevoRol.codigo},
      );
    });
  }

  Future<void> cambiarActivo(Usuario usuario, bool activo) async {
    if (usuario.activo == activo) return;

    await _db.transaction(() async {
      if (!activo && usuario.esAdmin) await _verificarQuedaOtroAdmin(usuario);
      await _escribir(usuario.id, UsuariosCompanion(activo: Value(activo)));
      await _bitacora.registrar(
        entidad: 'usuario',
        entidadId: usuario.id,
        accion: activo ? 'activar' : 'desactivar',
        descripcion:
            '${activo ? 'Activó' : 'Desactivó'} a "${usuario.nombre}"',
      );
    });
  }

  Future<Usuario> _insertar(String nombre, Rol rol, String pin) {
    final sal = generarSal();
    return _db.into(_db.usuarios).insertReturning(
          UsuariosCompanion.insert(
            nombre: nombre,
            rol: rol.codigo,
            pinHash: hashPin(pin, sal),
            pinSal: sal,
          ),
        );
  }

  Future<void> _escribir(String id, UsuariosCompanion cambios) async {
    final actualizacion = _db.update(_db.usuarios)
      ..where((t) => t.id.equals(id));
    await actualizacion.write(
      cambios.copyWith(
        actualizadoEn: Value(DateTime.now()),
        pendienteSync: const Value(true),
      ),
    );
  }

  String _validarNombre(String nombre) {
    final limpio = nombre.trim();
    if (limpio.isEmpty) {
      throw const ErrorValidacion('El nombre no puede quedar vacío.');
    }
    if (limpio.length > 40) {
      throw const ErrorValidacion('El nombre debe tener máximo 40 caracteres.');
    }
    return limpio;
  }

  void _exigirPinValido(String pin) {
    final problema = validarPin(pin);
    if (problema != null) throw ErrorValidacion(problema);
  }

  Future<void> _verificarNombreLibre(String nombre, {String? exceptoId}) async {
    final consulta = _db.select(_db.usuarios)
      ..where(
        (t) =>
            t.eliminadoEn.isNull() &
            t.nombre.lower().equals(nombre.toLowerCase()),
      );
    if (exceptoId != null) {
      consulta.where((t) => t.id.equals(exceptoId).not());
    }
    if ((await consulta.get()).isNotEmpty) {
      throw ErrorValidacion('Ya existe un usuario llamado "$nombre".');
    }
  }

  /// Impide quedarse sin ningún administrador activo.
  Future<void> _verificarQuedaOtroAdmin(Usuario usuario) async {
    final otrosAdmins = await (_db.select(_db.usuarios)
          ..where(
            (t) =>
                t.eliminadoEn.isNull() &
                t.activo.equals(true) &
                t.rol.equals(Rol.admin.codigo) &
                t.id.equals(usuario.id).not(),
          ))
        .get();
    if (otrosAdmins.isEmpty) {
      throw const ErrorValidacion(
        'Debe quedar al menos un administrador activo.',
      );
    }
  }
}
