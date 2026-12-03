import 'dart:convert';

import 'package:http/http.dart' as http;

/// Permiso que pide la app: solo ve y cambia los archivos que ella misma
/// creó en el Drive (no puede ver el resto de tus archivos).
const alcanceDrive = 'https://www.googleapis.com/auth/drive.file';

/// Carpeta y archivo donde quedan los datos en Google Drive.
const carpetaDrive = '70zo';
const archivoDrive = '70zo-datos.70zo';

/// Google pide volver a dar permiso (por ejemplo, cada 7 días mientras la
/// app está en "Prueba").
class SinPermisoDrive implements Exception {
  const SinPermisoDrive();

  @override
  String toString() => 'Google pide permiso otra vez para usar tu Drive.';
}

/// No hay internet o Google respondió con un error.
class ErrorDrive implements Exception {
  const ErrorDrive(this.mensaje);

  final String mensaje;

  @override
  String toString() => mensaje;
}

class ArchivoEnDrive {
  const ArchivoEnDrive({
    required this.id,
    this.modificado,
    this.version,
    this.md5,
  });

  /// Lee lo que responde Google Drive sobre el archivo.
  static ArchivoEnDrive? desdeJson(Object? json) {
    if (json is! Map<String, dynamic> || json['id'] is! String) return null;
    return ArchivoEnDrive(
      id: json['id'] as String,
      modificado: DateTime.tryParse('${json['modifiedTime']}')?.toLocal(),
      version: json['version'] == null ? null : '${json['version']}',
      md5: json['md5Checksum'] is String ? json['md5Checksum'] as String : null,
    );
  }

  final String id;
  final DateTime? modificado;

  /// Sube en uno cada vez que alguien guarda el archivo. Si cambió desde
  /// la última vez que este dispositivo lo vio, otro dispositivo guardó.
  final String? version;

  /// Huella del contenido. A diferencia de [version] (que Google puede
  /// subir de nuevo justo después de guardar), solo cambia si cambian los
  /// datos: así este dispositivo reconoce el archivo que él mismo subió.
  final String? md5;
}

const _camposArchivo = 'id,modifiedTime,version,md5Checksum';

// ---------------------------------------------------------------------------
// Copias de cada noche
// ---------------------------------------------------------------------------

/// Cuántas noches se guardan en el Drive (las más viejas van a la papelera
/// del Drive, donde Google las deja 30 días más).
const nochesGuardadasEnDrive = 30;

const _prefijoNoche = '70zo-noche-';
final _nombreNoche = RegExp(r'^70zo-noche-(\d{4})-(\d{2})-(\d{2})\.70zo$');

/// "70zo-noche-2026-11-06.70zo": cómo quedaron los datos esa noche.
String nombreCopiaNoche(DateTime noche) {
  String dos(int n) => n.toString().padLeft(2, '0');
  return '$_prefijoNoche${noche.year}-${dos(noche.month)}-${dos(noche.day)}'
      '.70zo';
}

/// La noche de una copia a partir de su nombre, o null si no es una copia.
DateTime? nocheDeCopia(String nombre) {
  final m = _nombreNoche.firstMatch(nombre);
  if (m == null) return null;
  return DateTime(
    int.parse(m.group(1)!),
    int.parse(m.group(2)!),
    int.parse(m.group(3)!),
  );
}

/// Las copias que sobran: todas menos las [conservar] noches más nuevas.
List<CopiaNoche> copiasQueSobran(
  List<CopiaNoche> copias, {
  int conservar = nochesGuardadasEnDrive,
}) {
  final ordenadas = [...copias]..sort((a, b) => b.noche.compareTo(a.noche));
  return ordenadas.length <= conservar
      ? const []
      : ordenadas.sublist(conservar);
}

/// Copia de cómo quedaron todos los datos al final de una noche.
class CopiaNoche {
  const CopiaNoche({
    required this.id,
    required this.noche,
    this.modificado,
    this.bytes,
  });

  final String id;
  final DateTime noche;

  /// Última vez que se guardó (la hora en que terminó la noche).
  final DateTime? modificado;
  final int? bytes;
}

// ---------------------------------------------------------------------------
// Copias de seguridad completas (automáticas y manuales)
// ---------------------------------------------------------------------------

/// Copias automáticas que se conservan en el Drive: 2 al día durante 30
/// días. Las más viejas van a la papelera del Drive.
const respaldosAutomaticosEnDrive = 60;

/// Copias hechas a mano que se conservan en el Drive.
const respaldosManualesEnDrive = 30;

const _prefijoRespaldo = '70zo-respaldo-';
final _nombreRespaldo = RegExp(
  r'^70zo-respaldo-(\d{4})-(\d{2})-(\d{2})-(\d{2})(\d{2})-(auto|manual)\.70zo$',
);

/// "70zo-respaldo-2026-11-29-1318-auto.70zo" (o "-manual").
String nombreRespaldoDrive(DateTime fecha, {required bool automatico}) {
  String dos(int n) => n.toString().padLeft(2, '0');
  return '$_prefijoRespaldo${fecha.year}-${dos(fecha.month)}-'
      '${dos(fecha.day)}-${dos(fecha.hour)}${dos(fecha.minute)}-'
      '${automatico ? 'auto' : 'manual'}.70zo';
}

/// La copia automática se hace dos veces al día: una entre las 12:00 a. m.
/// y las 11:59 a. m. y otra entre las 12:00 p. m. y las 11:59 p. m. Esto
/// dice a cuál de los dos turnos pertenece una hora.
DateTime turnoDeRespaldo(DateTime fecha) =>
    DateTime(fecha.year, fecha.month, fecha.day, fecha.hour < 12 ? 0 : 12);

/// Una copia de seguridad completa guardada en el Drive.
class RespaldoEnDrive {
  const RespaldoEnDrive({
    required this.id,
    required this.fecha,
    required this.automatico,
    this.bytes,
  });

  /// Lee el nombre del archivo; null si no es una copia de seguridad.
  static RespaldoEnDrive? desdeNombre(String id, String nombre, {int? bytes}) {
    final m = _nombreRespaldo.firstMatch(nombre);
    if (m == null) return null;
    int n(int i) => int.parse(m.group(i)!);
    return RespaldoEnDrive(
      id: id,
      fecha: DateTime(n(1), n(2), n(3), n(4), n(5)),
      automatico: m.group(6) == 'auto',
      bytes: bytes,
    );
  }

  final String id;

  /// Cuándo se hizo (hora del dispositivo que la guardó).
  final DateTime fecha;
  final bool automatico;
  final int? bytes;
}

/// Las copias que sobran: de cada tipo, todas menos las más nuevas.
List<RespaldoEnDrive> respaldosQueSobran(
  List<RespaldoEnDrive> respaldos, {
  int automaticos = respaldosAutomaticosEnDrive,
  int manuales = respaldosManualesEnDrive,
}) {
  final ordenados = [...respaldos]..sort((a, b) => b.fecha.compareTo(a.fecha));
  return [
    ...ordenados.where((r) => r.automatico).skip(automaticos),
    ...ordenados.where((r) => !r.automatico).skip(manuales),
  ];
}

/// Cómo conseguir el permiso de Google (lo da la cuenta con la que se
/// entró). [pedir] = true solo cuando la persona tocó un botón.
typedef PedirEncabezados = Future<Map<String, String>?> Function({
  required bool pedir,
});

typedef BorrarToken = Future<void> Function(String token);

/// Sube y baja el archivo de datos de 70zo en el Google Drive de la cuenta.
class ServicioDrive {
  ServicioDrive({required this.encabezados, required this.borrarToken});

  final PedirEncabezados encabezados;
  final BorrarToken borrarToken;

  static const _host = 'www.googleapis.com';

  /// Hace una llamada con el permiso de Google. Si el permiso venció,
  /// lo renueva una vez y repite.
  Future<http.Response> _llamar(
    Future<http.Response> Function(Map<String, String> h) hacer, {
    required bool pedir,
  }) async {
    for (var intento = 0; intento < 2; intento++) {
      final h = await encabezados(pedir: pedir);
      if (h == null) throw const SinPermisoDrive();
      final http.Response r;
      try {
        r = await hacer(h).timeout(const Duration(seconds: 60));
      } catch (_) {
        throw const ErrorDrive('Sin internet. Se guardará cuando vuelva.');
      }
      if (r.statusCode == 401 && intento == 0) {
        final token = h['Authorization']?.replaceFirst('Bearer ', '');
        if (token != null) await borrarToken(token);
        continue;
      }
      if (r.statusCode == 401 || r.statusCode == 403) {
        throw const SinPermisoDrive();
      }
      if (r.statusCode >= 300) {
        throw ErrorDrive('Google Drive respondió ${r.statusCode}.');
      }
      return r;
    }
    throw const SinPermisoDrive();
  }

  /// El archivo de datos, o null si esta cuenta todavía no tiene.
  Future<ArchivoEnDrive?> buscar({bool pedir = false}) async {
    final uri = Uri.https(_host, '/drive/v3/files', {
      'q': "name = '$archivoDrive' and trashed = false",
      'fields': 'files($_camposArchivo)',
      'orderBy': 'modifiedTime desc',
      'spaces': 'drive',
    });
    final r = await _llamar((h) => http.get(uri, headers: h), pedir: pedir);
    final archivos = (jsonDecode(r.body)['files'] as List?) ?? const [];
    if (archivos.isEmpty) return null;
    return ArchivoEnDrive.desdeJson(archivos.first);
  }

  Future<List<int>> bajar(ArchivoEnDrive archivo, {bool pedir = false}) =>
      bajarPorId(archivo.id, pedir: pedir);

  Future<List<int>> bajarPorId(String id, {bool pedir = false}) async {
    final uri = Uri.https(_host, '/drive/v3/files/$id', {'alt': 'media'});
    final r = await _llamar((h) => http.get(uri, headers: h), pedir: pedir);
    return r.bodyBytes;
  }

  /// Guarda los datos: reemplaza el archivo si ya existe o lo crea dentro
  /// de la carpeta 70zo. Google guarda las versiones anteriores. Devuelve
  /// cómo quedó el archivo (con su versión nueva).
  Future<ArchivoEnDrive?> subir(List<int> bytes, {bool pedir = false}) async {
    final existente = await buscar(pedir: pedir);
    if (existente != null) {
      final r = await _reemplazar(existente.id, bytes, pedir: pedir);
      return _leer(r) ?? existente;
    }
    return _leer(await _crear(archivoDrive, bytes, pedir: pedir));
  }

  /// Reemplaza el contenido de un archivo que ya existe.
  Future<http.Response> _reemplazar(
    String id,
    List<int> bytes, {
    required bool pedir,
  }) {
    final uri = Uri.https(
      _host,
      '/upload/drive/v3/files/$id',
      {'uploadType': 'media', 'fields': _camposArchivo},
    );
    return _llamar(
      (h) => http.patch(
        uri,
        headers: {...h, 'Content-Type': 'application/octet-stream'},
        body: bytes,
      ),
      pedir: pedir,
    );
  }

  /// Crea un archivo nuevo dentro de la carpeta 70zo.
  Future<http.Response> _crear(
    String nombre,
    List<int> bytes, {
    required bool pedir,
  }) async {
    final carpeta = await _carpeta(pedir: pedir);
    final limite = '70zo${DateTime.now().microsecondsSinceEpoch}';
    final datos = jsonEncode({
      'name': nombre,
      'parents': [carpeta],
    });
    final cuerpo = <int>[
      ...utf8.encode(
        '--$limite\r\n'
        'Content-Type: application/json; charset=UTF-8\r\n\r\n'
        '$datos\r\n'
        '--$limite\r\n'
        'Content-Type: application/octet-stream\r\n\r\n',
      ),
      ...bytes,
      ...utf8.encode('\r\n--$limite--'),
    ];
    final uri = Uri.https(
      _host,
      '/upload/drive/v3/files',
      {'uploadType': 'multipart', 'fields': _camposArchivo},
    );
    return _llamar(
      (h) => http.post(
        uri,
        headers: {
          ...h,
          'Content-Type': 'multipart/related; boundary=$limite',
        },
        body: cuerpo,
      ),
      pedir: pedir,
    );
  }

  // -------------------------------------------------------------------------
  // Copias de cada noche
  // -------------------------------------------------------------------------

  /// Copias de las noches guardadas en el Drive, la más nueva primero.
  Future<List<CopiaNoche>> copiasDeNoches({bool pedir = false}) async {
    final uri = Uri.https(_host, '/drive/v3/files', {
      'q': "name contains '70zo-noche' and trashed = false",
      'fields': 'files(id,name,modifiedTime,size)',
      'pageSize': '200',
      'spaces': 'drive',
    });
    final r = await _llamar((h) => http.get(uri, headers: h), pedir: pedir);
    final archivos = (jsonDecode(r.body)['files'] as List?) ?? const [];
    final copias = <CopiaNoche>[];
    for (final a in archivos) {
      if (a is! Map<String, dynamic> || a['id'] is! String) continue;
      final noche = nocheDeCopia('${a['name']}');
      if (noche == null) continue;
      copias.add(
        CopiaNoche(
          id: a['id'] as String,
          noche: noche,
          modificado: DateTime.tryParse('${a['modifiedTime']}')?.toLocal(),
          bytes: int.tryParse('${a['size']}'),
        ),
      );
    }
    copias.sort((a, b) => b.noche.compareTo(a.noche));
    return copias;
  }

  /// Guarda la copia de [noche] (la crea o la reemplaza). [id] es la copia
  /// de esa noche si ya se conoce. Devuelve su id.
  Future<String?> guardarCopiaNoche(
    List<int> bytes,
    DateTime noche, {
    String? id,
    bool pedir = false,
  }) async {
    if (id != null) {
      try {
        await _reemplazar(id, bytes, pedir: pedir);
        return id;
      } on ErrorDrive {
        // La copia ya no existe (por ejemplo, la borraron del Drive).
      }
    }
    final nombre = nombreCopiaNoche(noche);
    final uri = Uri.https(_host, '/drive/v3/files', {
      'q': "name = '$nombre' and trashed = false",
      'fields': 'files(id)',
      'spaces': 'drive',
    });
    final r = await _llamar((h) => http.get(uri, headers: h), pedir: pedir);
    final archivos = (jsonDecode(r.body)['files'] as List?) ?? const [];
    if (archivos.isNotEmpty) {
      final existente =
          (archivos.first as Map<String, dynamic>)['id'] as String;
      await _reemplazar(existente, bytes, pedir: pedir);
      return existente;
    }
    return _leer(await _crear(nombre, bytes, pedir: pedir))?.id;
  }

  /// Deja solo las [conservar] noches más nuevas. Las demás van a la
  /// papelera del Drive (no se borran de una vez).
  Future<void> limpiarCopiasDeNoches({
    int conservar = nochesGuardadasEnDrive,
  }) async {
    final copias = await copiasDeNoches();
    for (final copia in copiasQueSobran(copias, conservar: conservar)) {
      await mandarAPapelera(copia.id);
    }
  }

  /// Manda un archivo de la app a la papelera del Drive (Google lo deja ahí
  /// 30 días más, por si acaso).
  Future<void> mandarAPapelera(String id, {bool pedir = false}) async {
    final uri = Uri.https(_host, '/drive/v3/files/$id');
    await _llamar(
      (h) => http.patch(
        uri,
        headers: {...h, 'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode({'trashed': true}),
      ),
      pedir: pedir,
    );
  }

  // -------------------------------------------------------------------------
  // Copias de seguridad completas
  // -------------------------------------------------------------------------

  /// Copias de seguridad guardadas en el Drive, la más nueva primero.
  Future<List<RespaldoEnDrive>> respaldos({bool pedir = false}) async {
    final lista = <RespaldoEnDrive>[];
    String? pagina;
    do {
      final uri = Uri.https(_host, '/drive/v3/files', {
        'q': "name contains '$_prefijoRespaldo' and trashed = false",
        'fields': 'nextPageToken,files(id,name,size)',
        'pageSize': '200',
        'spaces': 'drive',
        if (pagina != null) 'pageToken': pagina,
      });
      final r = await _llamar((h) => http.get(uri, headers: h), pedir: pedir);
      final datos = jsonDecode(r.body) as Map<String, dynamic>;
      for (final a in (datos['files'] as List?) ?? const []) {
        if (a is! Map<String, dynamic> || a['id'] is! String) continue;
        final respaldo = RespaldoEnDrive.desdeNombre(
          a['id'] as String,
          '${a['name']}',
          bytes: int.tryParse('${a['size']}'),
        );
        if (respaldo != null) lista.add(respaldo);
      }
      final siguiente = datos['nextPageToken'];
      pagina = siguiente is String && siguiente.isNotEmpty ? siguiente : null;
    } while (pagina != null);
    lista.sort((a, b) => b.fecha.compareTo(a.fecha));
    return lista;
  }

  /// Guarda una copia de seguridad nueva en la carpeta 70zo del Drive.
  Future<RespaldoEnDrive> guardarRespaldo(
    List<int> bytes,
    DateTime fecha, {
    required bool automatico,
    bool pedir = false,
  }) async {
    final nombre = nombreRespaldoDrive(fecha, automatico: automatico);
    final creado = _leer(await _crear(nombre, bytes, pedir: pedir));
    if (creado == null) {
      throw const ErrorDrive('Google Drive no confirmó la copia.');
    }
    return RespaldoEnDrive(
      id: creado.id,
      fecha: DateTime(
        fecha.year,
        fecha.month,
        fecha.day,
        fecha.hour,
        fecha.minute,
      ),
      automatico: automatico,
      bytes: bytes.length,
    );
  }

  /// Deja solo las copias más nuevas de cada tipo (las demás van a la
  /// papelera del Drive).
  Future<void> limpiarRespaldos() async {
    for (final viejo in respaldosQueSobran(await respaldos())) {
      await mandarAPapelera(viejo.id);
    }
  }

  ArchivoEnDrive? _leer(http.Response r) {
    try {
      return ArchivoEnDrive.desdeJson(jsonDecode(r.body));
    } catch (_) {
      return null;
    }
  }

  /// La carpeta "70zo" del Drive (la crea si no existe).
  Future<String> _carpeta({required bool pedir}) async {
    final buscar = Uri.https(_host, '/drive/v3/files', {
      'q': "name = '$carpetaDrive' and "
          "mimeType = 'application/vnd.google-apps.folder' and "
          'trashed = false',
      'fields': 'files(id)',
      'spaces': 'drive',
    });
    final r = await _llamar((h) => http.get(buscar, headers: h), pedir: pedir);
    final carpetas = (jsonDecode(r.body)['files'] as List?) ?? const [];
    if (carpetas.isNotEmpty) {
      return (carpetas.first as Map<String, dynamic>)['id'] as String;
    }

    final crear = Uri.https(_host, '/drive/v3/files', {'fields': 'id'});
    final nueva = await _llamar(
      (h) => http.post(
        crear,
        headers: {...h, 'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode({
          'name': carpetaDrive,
          'mimeType': 'application/vnd.google-apps.folder',
        }),
      ),
      pedir: pedir,
    );
    return jsonDecode(nueva.body)['id'] as String;
  }
}
