import 'dart:convert';

import 'package:drift/drift.dart';

import '../database/database.dart';

/// Registra cada acción hecha en la app: quién, qué y cuándo.
///
/// Todos los repositorios llaman a [registrar] dentro de la misma
/// transacción del cambio, así nunca queda un cambio sin su registro.
class Bitacora {
  Bitacora(this._db, {String? Function()? usuarioActual})
      : _usuarioActual = usuarioActual ?? _sinUsuario;

  final AppDatabase _db;

  /// Devuelve el usuario que tiene la sesión abierta. Hasta el módulo 2
  /// (Acceso) no hay usuarios, así que devuelve null.
  final String? Function() _usuarioActual;

  static String? _sinUsuario() => null;

  Future<void> registrar({
    required String entidad,
    required String accion,
    required String descripcion,
    String? entidadId,
    Map<String, Object?>? detalle,
  }) async {
    await _db.into(_db.registrosBitacora).insert(
          RegistrosBitacoraCompanion.insert(
            entidad: entidad,
            accion: accion,
            descripcion: descripcion,
            entidadId: Value(entidadId),
            usuarioId: Value(_usuarioActual()),
            detalle: Value(detalle == null ? null : jsonEncode(detalle)),
          ),
        );
  }

  /// Los registros más recientes primero.
  Stream<List<RegistroBitacora>> observarRecientes({int limite = 200}) {
    final consulta = _db.select(_db.registrosBitacora)
      ..orderBy([(t) => OrderingTerm.desc(t.fecha)])
      ..limit(limite);
    return consulta.watch();
  }
}
