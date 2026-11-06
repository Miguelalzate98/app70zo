import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/database/database.dart';
import '../../core/errores.dart';

/// Tablas que se sincronizan, en orden: primero las que no dependen de
/// otras. Los nombres son los de SQLite y los de Supabase (iguales).
const tablasSincronizadas = [
  'configuraciones',
  'metodos_pago',
  'usuarios',
  'categorias',
  'productos',
  'proveedores',
  'compras',
  'lineas_compra',
  'pagos_compra',
  'salidas',
  'cierres',
  'lineas_cierre',
  'recaudos_cierre',
  'movimientos',
  'registros_bitacora',
];

const _idEstado = 'principal';
const _tamanoLote = 500;
const _tamanoPagina = 1000;

/// Margen al bajar cambios, por si un cambio llegó al servidor con un poco
/// de retraso. Bajar dos veces la misma fila no hace daño.
const _margen = Duration(seconds: 10);

class ResultadoSincronizacion {
  const ResultadoSincronizacion({required this.subidas, required this.bajadas});

  final int subidas;
  final int bajadas;
}

/// Sube los cambios de este celular a Supabase y baja los de los demás.
///
/// Reglas:
/// - Cada fila tiene un id único (UUID), así que los celulares nunca
///   chocan al crear registros.
/// - Lo que se cambia sin internet queda marcado como pendiente y se sube
///   cuando vuelve la conexión.
/// - Si dos celulares cambian la misma fila, gana el cambio más reciente.
/// - El stock es la suma de movimientos: los movimientos de todos los
///   celulares se juntan sin perder ninguno.
class ServicioSincronizacion {
  ServicioSincronizacion(this._db);

  final AppDatabase _db;
  String? _urlInicializada;

  bool get _inicializado => _urlInicializada != null;
  SupabaseClient get _cliente => Supabase.instance.client;

  bool get haySesion =>
      _inicializado && _cliente.auth.currentSession != null;

  String? get correoSesion =>
      _inicializado ? _cliente.auth.currentUser?.email : null;

  Future<EstadoSync> leerEstado() async {
    final actual = await (_db.select(_db.estadosSync)
      ..where((t) => t.id.equals(_idEstado)))
        .getSingleOrNull();
    if (actual != null) return actual;
    await _db.into(_db.estadosSync).insert(
      EstadosSyncCompanion.insert(id: _idEstado),
    );
    return (_db.select(_db.estadosSync)..where((t) => t.id.equals(_idEstado)))
        .getSingle();
  }

  Future<void> _guardarEstado(EstadosSyncCompanion cambios) async {
    await leerEstado();
    await (_db.update(_db.estadosSync)..where((t) => t.id.equals(_idEstado)))
        .write(cambios);
  }

  /// Al abrir la app: conecta con Supabase si este celular ya está
  /// vinculado. Devuelve true si hay sesión.
  Future<bool> iniciar() async {
    final estado = await leerEstado();
    final url = estado.url;
    final clave = estado.claveAnonima;
    if (url == null || clave == null) return false;
    await _conectar(url, clave);
    return haySesion;
  }

  Future<void> _conectar(String url, String clave) async {
    if (_urlInicializada == url) return;
    if (_inicializado) await Supabase.instance.dispose();
    await Supabase.initialize(url: url, anonKey: clave);
    _urlInicializada = url;
  }

  /// Revisa si en Supabase ya hay datos de otra instalación.
  Future<bool> servidorTieneDatos() async {
    final filas = await _cliente.from('configuraciones').select('id').limit(1);
    return filas.isNotEmpty;
  }

  /// Conecta este celular con la cuenta de la discoteca.
  ///
  /// - Si Supabase está vacío, este celular es el primero: sube todo lo
  ///   que tiene.
  /// - Si Supabase ya tiene datos, los datos de este celular se borran y
  ///   se reemplazan por los de la nube ([reemplazarLocal] debe ser true;
  ///   si no, se lanza un error para pedir confirmación).
  Future<ResultadoSincronizacion> vincular({
    required String url,
    required String claveAnonima,
    required String correo,
    required String clave,
    required bool reemplazarLocal,
  }) async {
    final urlLimpia = url.trim().replaceAll(RegExp(r'/+$'), '');
    if (!urlLimpia.startsWith('https://')) {
      throw const ErrorValidacion(
        'La dirección debe empezar por https:// (la encuentras en Supabase > '
            'Project Settings > API).',
      );
    }
    if (claveAnonima.trim().isEmpty || correo.trim().isEmpty || clave.isEmpty) {
      throw const ErrorValidacion('Completa todos los campos.');
    }

    await _conectar(urlLimpia, claveAnonima.trim());
    try {
      await _cliente.auth.signInWithPassword(
        email: correo.trim(),
        password: clave,
      );
    } on AuthException catch (error) {
      throw ErrorValidacion('No se pudo iniciar sesión: ${error.message}');
    }

    final hayDatos = await servidorTieneDatos();
    if (hayDatos && !reemplazarLocal) {
      throw const ConfirmacionRequerida();
    }

    await _guardarEstado(
      EstadosSyncCompanion(
        url: Value(urlLimpia),
        claveAnonima: Value(claveAnonima.trim()),
        correo: Value(correo.trim()),
        marcas: const Value('{}'),
        ultimoError: const Value(null),
      ),
    );

    if (hayDatos) {
      await _borrarDatosLocales();
    } else {
      for (final tabla in tablasSincronizadas) {
        await _db.customStatement('UPDATE $tabla SET pendiente_sync = 1');
      }
    }
    return sincronizar();
  }

  /// Cierra la sesión de Supabase. Los datos del celular se conservan.
  Future<void> desvincular() async {
    if (_inicializado) await _cliente.auth.signOut();
    await _guardarEstado(
      const EstadosSyncCompanion(
        url: Value(null),
        claveAnonima: Value(null),
        correo: Value(null),
        marcas: Value('{}'),
        ultimaSincronizacion: Value(null),
        ultimoError: Value(null),
      ),
    );
  }

  Future<int> contarPendientes() async {
    var total = 0;
    for (final tabla in tablasSincronizadas) {
      final fila = await _db
          .customSelect(
        'SELECT COUNT(*) AS n FROM $tabla WHERE pendiente_sync = 1',
      )
          .getSingle();
      total += fila.read<int>('n');
    }
    return total;
  }

  /// Sube lo pendiente y baja lo nuevo de todas las tablas.
  Future<ResultadoSincronizacion> sincronizar() async {
    if (!haySesion) {
      throw const ErrorValidacion('Este celular no está vinculado.');
    }
    try {
      var subidas = 0;
      for (final tabla in tablasSincronizadas) {
        subidas += await _subir(tabla);
      }
      final bajadas = await _bajarTodo();
      await _guardarEstado(
        EstadosSyncCompanion(
          ultimaSincronizacion: Value(DateTime.now()),
          ultimoError: const Value(null),
        ),
      );
      return ResultadoSincronizacion(subidas: subidas, bajadas: bajadas);
    } catch (error) {
      await _guardarEstado(
        EstadosSyncCompanion(ultimoError: Value(_mensajeError(error))),
      );
      rethrow;
    }
  }

  String _mensajeError(Object error) {
    final texto = '$error';
    if (texto.contains('SocketException') ||
        texto.contains('Failed host lookup') ||
        texto.contains('ClientException')) {
      return 'Sin conexión a internet. Se reintentará.';
    }
    if (texto.contains('does not exist') || texto.contains('42P01')) {
      return 'Faltan tablas en Supabase. Ejecuta el archivo esquema.sql.';
    }
    return texto;
  }

  // -------------------------------------------------------------------------
  // Subir
  // -------------------------------------------------------------------------

  Future<int> _subir(String tabla) async {
    final filas = await _db
        .customSelect('SELECT * FROM $tabla WHERE pendiente_sync = 1')
        .get();
    if (filas.isEmpty) return 0;

    final datos = [
      for (final fila in filas)
        Map<String, Object?>.from(fila.data)..remove('pendiente_sync'),
    ];

    for (var i = 0; i < datos.length; i += _tamanoLote) {
      final lote = datos.sublist(
        i,
        i + _tamanoLote > datos.length ? datos.length : i + _tamanoLote,
      );
      await _cliente.from(tabla).upsert(lote, onConflict: 'id');

      // Solo se marca como subida si no cambió mientras se subía.
      await _db.transaction(() async {
        for (final fila in lote) {
          await _db.customStatement(
            'UPDATE $tabla SET pendiente_sync = 0 '
                'WHERE id = ? AND actualizado_en IS ?',
            [fila['id'], fila['actualizado_en']],
          );
        }
      });
    }
    return datos.length;
  }

  // -------------------------------------------------------------------------
  // Bajar
  // -------------------------------------------------------------------------

  Future<int> _bajarTodo() async {
    final estado = await leerEstado();
    final marcas = Map<String, String>.from(
      jsonDecode(estado.marcas) as Map<String, dynamic>,
    );

    var total = 0;
    final cambiadas = <String>{};
    // Las filas pueden llegar antes que las filas de las que dependen; las
    // llaves foráneas se revisan otra vez al terminar.
    await _db.customStatement('PRAGMA foreign_keys = OFF');
    try {
      for (final tabla in tablasSincronizadas) {
        final columnas = await _columnasLocales(tabla);
        var desde = marcas[tabla];
        var primeraPagina = true;
        while (true) {
          var consulta = _cliente.from(tabla).select();
          if (desde != null) {
            final limite = primeraPagina
                ? DateTime.parse(desde).subtract(_margen).toUtc()
                : DateTime.parse(desde).toUtc();
            consulta = consulta.gt('servidor_en', limite.toIso8601String());
          }
          final filas = await consulta
              .order('servidor_en', ascending: true)
              .limit(_tamanoPagina);
          if (filas.isEmpty) break;

          await _db.transaction(() async {
            for (final fila in filas) {
              await _guardarLocal(tabla, columnas, fila);
            }
          });
          total += filas.length;
          cambiadas.add(tabla);
          desde = filas.last['servidor_en'] as String;
          marcas[tabla] = desde;
          primeraPagina = false;
          if (filas.length < _tamanoPagina) break;
        }
      }
    } finally {
      await _db.customStatement('PRAGMA foreign_keys = ON');
    }

    await _guardarEstado(EstadosSyncCompanion(marcas: Value(jsonEncode(marcas))));
    if (cambiadas.isNotEmpty) {
      // Avisa a las pantallas para que se actualicen.
      _db.markTablesUpdated(_db.allTables);
    }
    return total;
  }

  Future<List<String>> _columnasLocales(String tabla) async {
    final filas = await _db.customSelect('PRAGMA table_info($tabla)').get();
    return [
      for (final f in filas)
        if (f.read<String>('name') != 'pendiente_sync') f.read<String>('name'),
    ];
  }

  /// Inserta o actualiza una fila que vino del servidor. Si este celular
  /// tiene un cambio pendiente más reciente, se conserva el local.
  Future<void> _guardarLocal(
      String tabla,
      List<String> columnas,
      Map<String, dynamic> fila,
      ) async {
    final presentes = columnas.where(fila.containsKey).toList();
    final valores = [for (final c in presentes) _valorLocal(fila[c])];
    final listaColumnas = presentes.join(', ');
    final marcadores = List.filled(presentes.length, '?').join(', ');
    final actualizaciones = presentes
        .where((c) => c != 'id')
        .map((c) => '$c = excluded.$c')
        .join(', ');

    await _db.customStatement(
      'INSERT INTO $tabla ($listaColumnas, pendiente_sync) '
          'VALUES ($marcadores, 0) '
          'ON CONFLICT(id) DO UPDATE SET $actualizaciones, pendiente_sync = 0 '
          'WHERE $tabla.pendiente_sync = 0 '
          'OR excluded.actualizado_en > $tabla.actualizado_en',
      valores,
    );
  }

  Object? _valorLocal(Object? valor) {
    if (valor is bool) return valor ? 1 : 0;
    return valor;
  }

  Future<void> _borrarDatosLocales() async {
    await _db.customStatement('PRAGMA foreign_keys = OFF');
    try {
      await _db.transaction(() async {
        for (final tabla in tablasSincronizadas.reversed) {
          await _db.customStatement('DELETE FROM $tabla');
        }
      });
    } finally {
      await _db.customStatement('PRAGMA foreign_keys = ON');
    }
  }
}

/// Supabase ya tiene datos: hay que confirmar antes de reemplazar los del
/// celular.
class ConfirmacionRequerida implements Exception {
  const ConfirmacionRequerida();
}