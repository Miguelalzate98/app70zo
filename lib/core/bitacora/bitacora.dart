import 'dart:convert';

import 'package:drift/drift.dart';

import '../database/database.dart';

/// Un registro de la bitácora junto con el nombre de quien lo hizo.
class EntradaBitacora {
  const EntradaBitacora(this.registro, this.nombreUsuario);

  final RegistroBitacora registro;

  /// null cuando la acción la hizo el sistema (por ejemplo, la instalación).
  final String? nombreUsuario;
}

/// Registra cada acción hecha en la app: quién, qué y cuándo.
///
/// Todos los repositorios llaman a [registrar] dentro de la misma
/// transacción del cambio, así nunca queda un cambio sin su registro.
class Bitacora {
  Bitacora(this._db, {String? Function()? usuarioActual})
      : _usuarioActual = usuarioActual ?? _sinUsuario;

  final AppDatabase _db;

  /// Devuelve el id del usuario con la sesión abierta.
  final String? Function() _usuarioActual;

  static String? _sinUsuario() => null;

  /// [usuarioId] solo se pasa cuando todavía no hay sesión abierta
  /// (por ejemplo, al ingresar con el PIN o al crear el primer usuario).
  Future<void> registrar({
    required String entidad,
    required String accion,
    required String descripcion,
    String? entidadId,
    String? usuarioId,
    Map<String, Object?>? detalle,
  }) async {
    await _db.into(_db.registrosBitacora).insert(
          RegistrosBitacoraCompanion.insert(
            entidad: entidad,
            accion: accion,
            descripcion: descripcion,
            entidadId: Value(entidadId),
            usuarioId: Value(usuarioId ?? _usuarioActual()),
            detalle: Value(detalle == null ? null : jsonEncode(detalle)),
          ),
        );
  }

  /// Los registros más recientes primero, con el nombre de quien los hizo.
  Stream<List<EntradaBitacora>> observarRecientes({int limite = 200}) {
    final bitacora = _db.registrosBitacora;
    final usuarios = _db.usuarios;

    final consulta = _db.select(bitacora).join([
      leftOuterJoin(usuarios, usuarios.id.equalsExp(bitacora.usuarioId)),
    ])
      ..orderBy([OrderingTerm.desc(bitacora.fecha)])
      ..limit(limite);

    return consulta.watch().map(
          (filas) => [
            for (final fila in filas)
              EntradaBitacora(
                fila.readTable(bitacora),
                fila.readTableOrNull(usuarios)?.nombre,
              ),
          ],
        );
  }
}
