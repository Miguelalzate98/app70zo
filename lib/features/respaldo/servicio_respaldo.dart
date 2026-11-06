import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/bitacora/bitacora.dart';
import '../../core/database/database.dart';
import '../../core/database/ids.dart';
import '../../core/utils/formato.dart';
import '../sincronizacion/servicio_sincronizacion.dart';
import 'formato_respaldo.dart';

/// Respaldos automáticos que se guardan en el celular.
const respaldosAutomaticosGuardados = 7;

/// Cada cuánto se hace un respaldo automático (al abrir la app).
const intervaloRespaldoAutomatico = Duration(hours: 20);

class ArchivoRespaldo {
  const ArchivoRespaldo({
    required this.archivo,
    required this.nombre,
    required this.fecha,
    required this.bytes,
    required this.automatico,
  });

  final File archivo;
  final String nombre;
  final DateTime fecha;
  final int bytes;
  final bool automatico;
}

class ServicioRespaldo {
  ServicioRespaldo(this._db, this._bitacora);

  final AppDatabase _db;
  final Bitacora _bitacora;

  Future<Directory> _carpeta() async {
    final documentos = await getApplicationDocumentsDirectory();
    final carpeta = Directory('${documentos.path}/respaldos');
    if (!await carpeta.exists()) await carpeta.create(recursive: true);
    return carpeta;
  }

  /// Lee todas las tablas de la app tal como están guardadas.
  Future<Respaldo> _armar() async {
    final tablas = <String, List<Map<String, dynamic>>>{};
    for (final tabla in tablasSincronizadas) {
      final filas = await _db.customSelect('SELECT * FROM $tabla').get();
      tablas[tabla] = [for (final f in filas) Map<String, dynamic>.from(f.data)];
    }
    final configuracion = await (_db.select(_db.configuraciones)
      ..where((t) => t.id.equals(idConfiguracion)))
        .getSingleOrNull();
    return Respaldo(
      creado: DateTime.now(),
      esquema: _db.schemaVersion,
      discoteca: configuracion?.nombreDiscoteca ?? '',
      tablas: tablas,
    );
  }

  /// Crea un respaldo y lo guarda en el celular.
  Future<ArchivoRespaldo> crear({required bool automatico}) async {
    final respaldo = await _armar();
    final carpeta = await _carpeta();
    final nombre =
    nombreArchivoRespaldo(respaldo.creado, automatico: automatico);
    final archivo = File('${carpeta.path}/$nombre');
    final bytes = codificarRespaldo(respaldo);
    await archivo.writeAsBytes(bytes, flush: true);

    if (!automatico) {
      await _bitacora.registrar(
        entidad: 'respaldo',
        accion: 'crear',
        descripcion: 'Creó un respaldo con ${respaldo.registros} registros',
      );
    }
    return ArchivoRespaldo(
      archivo: archivo,
      nombre: nombre,
      fecha: respaldo.creado,
      bytes: bytes.length,
      automatico: automatico,
    );
  }

  /// Respaldos guardados en el celular, el más reciente primero.
  Future<List<ArchivoRespaldo>> listar() async {
    final carpeta = await _carpeta();
    final lista = <ArchivoRespaldo>[];
    await for (final entidad in carpeta.list()) {
      if (entidad is! File || !entidad.path.endsWith('.$extensionRespaldo')) {
        continue;
      }
      final estadistica = await entidad.stat();
      final nombre = entidad.uri.pathSegments.last;
      lista.add(
        ArchivoRespaldo(
          archivo: entidad,
          nombre: nombre,
          fecha: estadistica.modified,
          bytes: estadistica.size,
          automatico: esRespaldoAutomatico(nombre),
        ),
      );
    }
    lista.sort((a, b) => b.fecha.compareTo(a.fecha));
    return lista;
  }

  /// Al abrir la app: si el último respaldo automático tiene más de 20
  /// horas, hace uno nuevo y borra los más viejos (deja 7).
  Future<void> respaldoAutomaticoSiToca() async {
    final automaticos =
    (await listar()).where((r) => r.automatico).toList();
    final ultimo = automaticos.isEmpty ? null : automaticos.first.fecha;
    if (ultimo != null &&
        DateTime.now().difference(ultimo) < intervaloRespaldoAutomatico) {
      return;
    }
    await crear(automatico: true);
    final todos = (await listar()).where((r) => r.automatico).toList();
    for (final viejo in todos.skip(respaldosAutomaticosGuardados)) {
      await viejo.archivo.delete();
    }
  }

  Future<void> compartir(ArchivoRespaldo respaldo) {
    return SharePlus.instance.share(
      ShareParams(
        files: [
          XFile(respaldo.archivo.path, mimeType: 'application/octet-stream'),
        ],
        subject: 'Respaldo 70zo ${formatoFechaHora(respaldo.fecha)}',
      ),
    );
  }

  Future<Respaldo> leer(List<int> bytes) async {
    return decodificarRespaldo(bytes, esquemaApp: _db.schemaVersion);
  }

  /// Reemplaza todos los datos del celular por los del respaldo. Antes
  /// guarda un respaldo de lo que había, por si acaso.
  Future<void> restaurar(Respaldo respaldo) async {
    await crear(automatico: false);

    await _db.customStatement('PRAGMA foreign_keys = OFF');
    try {
      await _db.transaction(() async {
        for (final tabla in tablasSincronizadas.reversed) {
          await _db.customStatement('DELETE FROM $tabla');
        }
        for (final tabla in tablasSincronizadas) {
          final filas = respaldo.tablas[tabla] ?? const [];
          if (filas.isEmpty) continue;
          final columnas = await _columnas(tabla);
          for (final fila in filas) {
            final presentes = columnas.where(fila.containsKey).toList();
            final marcadores = List.filled(presentes.length, '?').join(', ');
            final listaColumnas = presentes.join(', ');
            await _db.customStatement(
              'INSERT INTO $tabla ($listaColumnas) VALUES ($marcadores)',
              [for (final c in presentes) fila[c]],
            );
          }
        }
      });
    } finally {
      await _db.customStatement('PRAGMA foreign_keys = ON');
    }

    // La configuración siempre debe existir.
    final configuracion = await (_db.select(_db.configuraciones)
      ..where((t) => t.id.equals(idConfiguracion)))
        .getSingleOrNull();
    if (configuracion == null) {
      await _db.into(_db.configuraciones).insert(
        ConfiguracionesCompanion.insert(
          id: const Value(idConfiguracion),
          horaCorteJornada: const Value(16),
        ),
      );
    }

    // Un respaldo de una versión vieja se pone al día (pagos de compras,
    // noches con el corte de las 4:00 p. m.).
    if (respaldo.esquema < _db.schemaVersion) {
      await _db.ajustarDatos(respaldo.esquema);
    }

    await _bitacora.registrar(
      entidad: 'respaldo',
      accion: 'restaurar',
      descripcion: 'Restauró el respaldo del '
          '${formatoFechaHora(respaldo.creado)} '
          '(${respaldo.registros} registros)',
    );
    _db.markTablesUpdated(_db.allTables);
  }

  Future<List<String>> _columnas(String tabla) async {
    final filas = await _db.customSelect('PRAGMA table_info($tabla)').get();
    return [for (final f in filas) f.read<String>('name')];
  }
}