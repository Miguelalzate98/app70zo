import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/bitacora/bitacora.dart';
import '../../core/database/database.dart';
import '../../core/database/ids.dart';
import '../../core/utils/compartir.dart';
import '../../core/utils/formato.dart';
import 'tablas_respaldo.dart';
import 'formato_respaldo.dart';

/// Respaldos automáticos que se guardan en el celular.
const respaldosAutomaticosGuardados = 7;

/// Cada cuánto se hace un respaldo automático (al abrir la app).
const intervaloRespaldoAutomatico = Duration(hours: 20);

/// ¿La fila que llegó de otro dispositivo es más nueva que la de este?
/// Compara la columna "actualizado_en" como fecha (no como texto). Si este
/// dispositivo no tiene la fila, siempre se agrega.
bool filaMasNueva(Object? remota, Object? local, {bool existe = true}) {
  if (!existe) return true;
  final r = DateTime.tryParse('${remota ?? ''}');
  if (r == null) return false;
  final l = DateTime.tryParse('${local ?? ''}');
  if (l == null) return true;
  return r.isAfter(l);
}

/// Cuántas filas de este dispositivo no están en el Drive o están más
/// nuevas aquí. Si hay alguna, hay que volver a subir para que el Drive
/// (y los otros dispositivos) las tengan.
int filasQueFaltanEnDrive(
  Map<Object?, Object?> locales,
  Map<Object?, Object?> remotas,
) {
  var faltan = 0;
  for (final entrada in locales.entries) {
    if (!remotas.containsKey(entrada.key)) {
      faltan++;
    } else if (filaMasNueva(entrada.value, remotas[entrada.key])) {
      faltan++;
    }
  }
  return faltan;
}

/// Lo que pasó al juntar los datos del Drive con los de este dispositivo.
class ResultadoCombinar {
  const ResultadoCombinar({
    required this.recibidas,
    required this.faltanEnDrive,
  });

  /// Filas que llegaron del Drive (nuevas o más recientes).
  final int recibidas;

  /// Filas de aquí que el Drive todavía no tiene.
  final int faltanEnDrive;
}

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
        sharePositionOrigin: origenCompartir(),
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

  /// Junta en este dispositivo los datos que llegaron de otro (por el
  /// Drive) sin borrar nada: lo que no existe aquí se agrega y, si la misma
  /// fila cambió en los dos lados, se queda el cambio más reciente. Como
  /// nada se borra de verdad (solo se marca "eliminado"), los borrados
  /// también pasan de un dispositivo al otro. Devuelve cuántas filas
  /// llegaron y cuántas de aquí le faltan al Drive.
  Future<ResultadoCombinar> combinar(Respaldo remoto) async {
    var cambiadas = 0;
    var faltan = 0;
    await _db.customStatement('PRAGMA foreign_keys = OFF');
    try {
      await _db.transaction(() async {
        for (final tabla in tablasSincronizadas) {
          final filas = remoto.tablas[tabla] ?? const [];
          final columnas = await _columnas(tabla);
          if (!columnas.contains('id')) continue;
          final tieneFecha = columnas.contains('actualizado_en');
          final locales = <Object?, Object?>{
            for (final f in await _db
                .customSelect(
                  tieneFecha
                      ? 'SELECT id, actualizado_en FROM $tabla'
                      : 'SELECT id FROM $tabla',
                )
                .get())
              f.data['id']: f.data['actualizado_en'],
          };
          faltan += filasQueFaltanEnDrive(locales, {
            for (final fila in filas) fila['id']: fila['actualizado_en'],
          });

          for (final fila in filas) {
            final id = fila['id'];
            if (id == null) continue;
            final existe = locales.containsKey(id);
            if (!filaMasNueva(
              fila['actualizado_en'],
              locales[id],
              existe: existe,
            )) {
              continue;
            }
            final presentes = columnas.where(fila.containsKey).toList();
            final cambios = [
              for (final c in presentes)
                if (c != 'id') '$c = excluded.$c',
            ];
            final marcadores = List.filled(presentes.length, '?').join(', ');
            await _db.customStatement(
              'INSERT INTO $tabla (${presentes.join(', ')}) '
              'VALUES ($marcadores) ON CONFLICT(id) DO '
              '${cambios.isEmpty ? 'NOTHING' : 'UPDATE SET ${cambios.join(', ')}'}',
              [for (final c in presentes) fila[c]],
            );
            cambiadas++;
          }
        }
      });
    } finally {
      await _db.customStatement('PRAGMA foreign_keys = ON');
    }
    if (cambiadas > 0) _db.markTablesUpdated(_db.allTables);
    return ResultadoCombinar(recibidas: cambiadas, faltanEnDrive: faltan);
  }

  Future<List<String>> _columnas(String tabla) async {
    final filas = await _db.customSelect('PRAGMA table_info($tabla)').get();
    return [for (final f in filas) f.read<String>('name')];
  }
}
