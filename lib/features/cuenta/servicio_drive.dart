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
  const ArchivoEnDrive({required this.id, this.modificado});

  final String id;
  final DateTime? modificado;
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
      'fields': 'files(id,modifiedTime)',
      'orderBy': 'modifiedTime desc',
      'spaces': 'drive',
    });
    final r = await _llamar((h) => http.get(uri, headers: h), pedir: pedir);
    final archivos = (jsonDecode(r.body)['files'] as List?) ?? const [];
    if (archivos.isEmpty) return null;
    final a = archivos.first as Map<String, dynamic>;
    return ArchivoEnDrive(
      id: a['id'] as String,
      modificado: DateTime.tryParse('${a['modifiedTime']}')?.toLocal(),
    );
  }

  Future<List<int>> bajar(ArchivoEnDrive archivo, {bool pedir = false}) async {
    final uri = Uri.https(
      _host,
      '/drive/v3/files/${archivo.id}',
      {'alt': 'media'},
    );
    final r = await _llamar((h) => http.get(uri, headers: h), pedir: pedir);
    return r.bodyBytes;
  }

  /// Guarda los datos: reemplaza el archivo si ya existe o lo crea dentro
  /// de la carpeta 70zo. Google guarda las versiones anteriores.
  Future<void> subir(List<int> bytes, {bool pedir = false}) async {
    final existente = await buscar(pedir: pedir);
    if (existente != null) {
      final uri = Uri.https(
        _host,
        '/upload/drive/v3/files/${existente.id}',
        {'uploadType': 'media'},
      );
      await _llamar(
            (h) => http.patch(
          uri,
          headers: {...h, 'Content-Type': 'application/octet-stream'},
          body: bytes,
        ),
        pedir: pedir,
      );
      return;
    }

    final carpeta = await _carpeta(pedir: pedir);
    final limite = '70zo${DateTime.now().microsecondsSinceEpoch}';
    final datos = jsonEncode({
      'name': archivoDrive,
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
      {'uploadType': 'multipart'},
    );
    await _llamar(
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