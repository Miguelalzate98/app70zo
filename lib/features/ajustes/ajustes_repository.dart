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

/// Métodos de pago con los que se recauda el dinero de la noche.
class MetodosPagoRepository {
  MetodosPagoRepository(this._db, this._bitacora);

  final AppDatabase _db;
  final Bitacora _bitacora;

  Stream<List<MetodoPago>> observarTodos() {
    final consulta = _db.select(_db.metodosPago)
      ..where((t) => t.eliminadoEn.isNull())
      ..orderBy([
        (t) => OrderingTerm.asc(t.orden),
        (t) => OrderingTerm.asc(t.nombre),
      ]);
    return consulta.watch();
  }

  Future<void> crear(String nombre) async {
    final limpio = _validarNombre(nombre);

    await _db.transaction(() async {
      await _verificarNoRepetido(limpio);

      final ordenMaximo = _db.metodosPago.orden.max();
      final fila = await (_db.selectOnly(_db.metodosPago)
            ..addColumns([ordenMaximo]))
          .getSingle();
      final orden = (fila.read(ordenMaximo) ?? -1) + 1;

      final id = nuevoId();
      await _db.into(_db.metodosPago).insert(
            MetodosPagoCompanion.insert(
              id: Value(id),
              nombre: limpio,
              orden: Value(orden),
            ),
          );
      await _bitacora.registrar(
        entidad: 'metodo_pago',
        entidadId: id,
        accion: 'crear',
        descripcion: 'Agregó el método de pago "$limpio"',
        detalle: {'nombre': limpio},
      );
    });
  }

  Future<void> renombrar(MetodoPago metodo, String nuevoNombre) async {
    final limpio = _validarNombre(nuevoNombre);
    if (limpio == metodo.nombre) return;

    await _db.transaction(() async {
      await _verificarNoRepetido(limpio, exceptoId: metodo.id);
      await _escribir(metodo.id, MetodosPagoCompanion(nombre: Value(limpio)));
      await _bitacora.registrar(
        entidad: 'metodo_pago',
        entidadId: metodo.id,
        accion: 'actualizar',
        descripcion:
            'Renombró el método de pago "${metodo.nombre}" a "$limpio"',
        detalle: {'antes': metodo.nombre, 'despues': limpio},
      );
    });
  }

  Future<void> cambiarActivo(MetodoPago metodo, bool activo) async {
    if (metodo.activo == activo) return;

    await _db.transaction(() async {
      if (!activo) {
        final activos = await (_db.select(_db.metodosPago)
              ..where((t) => t.eliminadoEn.isNull() & t.activo.equals(true)))
            .get();
        if (activos.length <= 1) {
          throw const ErrorValidacion(
            'Debe quedar al menos un método de pago activo.',
          );
        }
      }

      await _escribir(metodo.id, MetodosPagoCompanion(activo: Value(activo)));
      await _bitacora.registrar(
        entidad: 'metodo_pago',
        entidadId: metodo.id,
        accion: activo ? 'activar' : 'desactivar',
        descripcion: '${activo ? 'Activó' : 'Desactivó'} el método de pago '
            '"${metodo.nombre}"',
      );
    });
  }

  String _validarNombre(String nombre) {
    final limpio = nombre.trim();
    if (limpio.isEmpty) {
      throw const ErrorValidacion('El nombre no puede quedar vacío.');
    }
    if (limpio.length > 30) {
      throw const ErrorValidacion('El nombre debe tener máximo 30 caracteres.');
    }
    return limpio;
  }

  Future<void> _verificarNoRepetido(String nombre, {String? exceptoId}) async {
    final consulta = _db.select(_db.metodosPago)
      ..where(
        (t) =>
            t.eliminadoEn.isNull() &
            t.nombre.lower().equals(nombre.toLowerCase()),
      );
    if (exceptoId != null) {
      consulta.where((t) => t.id.equals(exceptoId).not());
    }
    final existentes = await consulta.get();
    if (existentes.isNotEmpty) {
      throw ErrorValidacion('Ya existe un método de pago llamado "$nombre".');
    }
  }

  Future<void> _escribir(String id, MetodosPagoCompanion cambios) async {
    final actualizacion = _db.update(_db.metodosPago)
      ..where((t) => t.id.equals(id));
    await actualizacion.write(
      cambios.copyWith(
        actualizadoEn: Value(DateTime.now()),
        pendienteSync: const Value(true),
      ),
    );
  }
}
