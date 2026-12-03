import 'package:drift/drift.dart';

import '../../core/bitacora/bitacora.dart';
import '../../core/database/database.dart';
import '../../core/database/ids.dart';
import '../../core/errores.dart';
import '../../core/utils/jornada.dart';

/// Lee y cambia los ajustes generales de la discoteca.
class ConfiguracionRepository {
  ConfiguracionRepository(this._db, this._bitacora);

  final AppDatabase _db;
  final Bitacora _bitacora;

  Stream<Configuracion> observar() {
    final consulta = _db.select(_db.configuraciones)
      ..where((t) => t.id.equals(idConfiguracion));
    return consulta.watchSingle();
  }

  Future<Configuracion> _leer() {
    final consulta = _db.select(_db.configuraciones)
      ..where((t) => t.id.equals(idConfiguracion));
    return consulta.getSingle();
  }

  /// Los ajustes, o null si todavía no existen.
  Future<Configuracion?> leerSiExiste() {
    final consulta = _db.select(_db.configuraciones)
      ..where((t) => t.id.equals(idConfiguracion));
    return consulta.getSingleOrNull();
  }

  Future<void> cambiarNombre(String nombre) async {
    final limpio = nombre.trim();
    if (limpio.isEmpty) {
      throw const ErrorValidacion('El nombre no puede quedar vacío.');
    }
    if (limpio.length > 60) {
      throw const ErrorValidacion('El nombre debe tener máximo 60 caracteres.');
    }

    await _db.transaction(() async {
      final actual = await _leer();
      if (actual.nombreDiscoteca == limpio) return;

      await _escribir(ConfiguracionesCompanion(nombreDiscoteca: Value(limpio)));
      await _bitacora.registrar(
        entidad: 'configuracion',
        entidadId: idConfiguracion,
        accion: 'actualizar',
        descripcion: 'Cambió el nombre de la discoteca de '
            '"${actual.nombreDiscoteca}" a "$limpio"',
        detalle: {
          'campo': 'nombreDiscoteca',
          'antes': actual.nombreDiscoteca,
          'despues': limpio,
        },
      );
    });
  }

  Future<void> cambiarHoraCorte(int hora) async {
    if (!horasCortePermitidas.contains(hora)) {
      throw const ErrorValidacion(
        'La hora de corte debe estar entre medianoche y mediodía.',
      );
    }

    await _db.transaction(() async {
      final actual = await _leer();
      if (actual.horaCorteJornada == hora) return;

      await _escribir(ConfiguracionesCompanion(horaCorteJornada: Value(hora)));
      await _bitacora.registrar(
        entidad: 'configuracion',
        entidadId: idConfiguracion,
        accion: 'actualizar',
        descripcion: 'Cambió la hora de corte de la jornada de '
            '${etiquetaHora(actual.horaCorteJornada)} a ${etiquetaHora(hora)}',
        detalle: {
          'campo': 'horaCorteJornada',
          'antes': actual.horaCorteJornada,
          'despues': hora,
        },
      );
    });
  }

  /// Vuelve a poner el nombre y la hora que quedaron guardados en este
  /// equipo (ver ajustes_en_equipo.dart), con la fecha en que se cambiaron
  /// de verdad, para que se suban al Drive y ganen en los otros equipos.
  Future<void> reponer({
    required String nombre,
    required int hora,
    required DateTime cambiado,
  }) async {
    final actualizacion = _db.update(_db.configuraciones)
      ..where((t) => t.id.equals(idConfiguracion));
    await actualizacion.write(
      ConfiguracionesCompanion(
        nombreDiscoteca: Value(nombre),
        horaCorteJornada: Value(hora),
        actualizadoEn: Value(cambiado.toLocal()),
        pendienteSync: const Value(true),
      ),
    );
  }

  Future<void> _escribir(ConfiguracionesCompanion cambios) async {
    final actualizacion = _db.update(_db.configuraciones)
      ..where((t) => t.id.equals(idConfiguracion));
    await actualizacion.write(
      cambios.copyWith(
        actualizadoEn: Value(DateTime.now()),
        pendienteSync: const Value(true),
      ),
    );
  }
}
