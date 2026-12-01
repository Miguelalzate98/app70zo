import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;

import '../../core/bitacora/bitacora.dart';
import '../../core/database/database.dart';
import '../../core/database/ids.dart';
import '../../core/logo_app.dart';
import '../../core/plataforma/compartir_archivo.dart';
import '../../core/plataforma/copias_guardadas.dart';
import '../../core/utils/formato.dart';
import '../ajustes/ajustes_en_equipo.dart';
import 'tablas_respaldo.dart';
import 'formato_respaldo.dart';

/// Respaldos automáticos que se guardan en el celular.
const respaldosAutomaticosGuardados = 7;

/// Cada cuánto se hace un respaldo automático (al abrir la app).
const intervaloRespaldoAutomatico = Duration(hours: 20);

/// Copias manuales (y las de antes de restaurar) que se guardan en este
/// dispositivo. Las de Google Drive se cuentan aparte.
const respaldosManualesGuardados = 10;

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

/// Una copia de seguridad guardada en este dispositivo (en el celular, en
/// la carpeta de la app; en la web, en el almacenamiento del navegador).
class ArchivoRespaldo {
  const ArchivoRespaldo({
    required this.nombre,
    required this.fecha,
    required this.bytes,
    required this.automatico,
  });

  final String nombre;
  final DateTime fecha;
  final int bytes;
  final bool automatico;

  /// Se guardó sola antes de restaurar otro respaldo.
  bool get antesDeRestaurar => esRespaldoAntesDeRestaurar(nombre);

  /// Se guardó al cambiar de cuenta de Google.
  bool get deCuenta => nombre.startsWith('cuenta_');
}

class ServicioRespaldo {
  ServicioRespaldo(this._db, this._bitacora);

  final AppDatabase _db;
  final Bitacora _bitacora;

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
      logo: logoParaGuardar(),
    );
  }

  /// Crea un respaldo y lo guarda en este dispositivo. Conserva las
  /// últimas [respaldosManualesGuardados] copias manuales.
  Future<ArchivoRespaldo> crear({
    required bool automatico,
    bool antesDeRestaurar = false,
  }) async {
    final respaldo = await _armar();
    final nombre = nombreArchivoRespaldo(
      respaldo.creado,
      automatico: automatico,
      antesDeRestaurar: antesDeRestaurar,
    );
    final bytes = codificarRespaldo(respaldo);
    await guardarCopia(nombre, bytes);

    if (!automatico) {
      final manuales = (await listar())
          .where((r) => !r.automatico && !r.deCuenta)
          .toList();
      for (final viejo in manuales.skip(respaldosManualesGuardados)) {
        try {
          await borrar(viejo);
        } catch (_) {}
      }
    }

    if (!automatico && !antesDeRestaurar) {
      await _bitacora.registrar(
        entidad: 'respaldo',
        accion: 'crear',
        descripcion: 'Creó un respaldo con ${respaldo.registros} registros',
      );
    }
    return ArchivoRespaldo(
      nombre: nombre,
      fecha: respaldo.creado,
      bytes: bytes.length,
      automatico: automatico,
    );
  }

  /// Respaldos guardados en el celular, el más reciente primero.
  Future<List<ArchivoRespaldo>> listar() async {
    final lista = [
      for (final copia in await listarCopias())
        if (copia.nombre.endsWith('.$extensionRespaldo'))
          ArchivoRespaldo(
            nombre: copia.nombre,
            fecha: copia.fecha,
            bytes: copia.bytes,
            automatico: esRespaldoAutomatico(copia.nombre),
          ),
    ];
    lista.sort((a, b) => b.fecha.compareTo(a.fecha));
    return lista;
  }

  /// El contenido de una copia guardada en este dispositivo.
  Future<Uint8List> leerBytes(ArchivoRespaldo respaldo) =>
      leerCopia(respaldo.nombre);

  /// Borra una copia guardada en este dispositivo.
  Future<void> borrar(ArchivoRespaldo respaldo) =>
      borrarCopia(respaldo.nombre);

  /// Le cambia el nombre a una copia (por ejemplo, para marcarla como de
  /// otra cuenta). Conserva su fecha.
  Future<void> renombrar(ArchivoRespaldo respaldo, String nuevoNombre) =>
      renombrarCopia(respaldo.nombre, nuevoNombre);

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
      await borrar(viejo);
    }
  }

  Future<void> compartir(ArchivoRespaldo respaldo) async {
    await compartirArchivo(
      bytes: await leerBytes(respaldo),
      nombre: respaldo.nombre,
      tipo: 'application/octet-stream',
      asunto: 'Respaldo 70zo ${formatoFechaHora(respaldo.fecha)}',
    );
  }

  Future<Respaldo> leer(List<int> bytes) async {
    return decodificarRespaldo(bytes, esquemaApp: _db.schemaVersion);
  }

  /// Reemplaza todos los datos del celular por los del respaldo. Antes
  /// guarda un respaldo de lo que había, por si acaso.
  ///
  /// [conservarAjustesDelEquipo]: solo cuando se traen los datos del Drive
  /// porque este equipo quedó vacío; ahí el nombre y la hora que se habían
  /// cambiado aquí (y quizá no alcanzaron a subir) siguen valiendo.
  Future<void> restaurar(
    Respaldo respaldo, {
    bool conservarAjustesDelEquipo = false,
  }) async {
    if (!conservarAjustesDelEquipo) await olvidarAjustesDelEquipo();
    await crear(automatico: false, antesDeRestaurar: true);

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

    // El logo del respaldo (si lo tiene) vuelve también.
    await aplicarLogo(respaldo.logo, siempre: true);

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

    // El logo: gana el cambio más reciente.
    if (await aplicarLogo(remoto.logo)) cambiadas++;
    if (logoMasNuevoQue(remoto.logo)) faltan++;
    return ResultadoCombinar(recibidas: cambiadas, faltanEnDrive: faltan);
  }

  Future<List<String>> _columnas(String tabla) async {
    final filas = await _db.customSelect('PRAGMA table_info($tabla)').get();
    return [for (final f in filas) f.read<String>('name')];
  }
}
