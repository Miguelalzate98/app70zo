import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:google_sign_in_platform_interface/google_sign_in_platform_interface.dart';
import 'package:http/http.dart' as http;

import '../../core/database/database.dart';
import '../../core/database/ids.dart';
import '../../core/logo_app.dart';
import '../../core/plataforma/almacen_texto.dart';
import '../../core/providers.dart';
import '../../core/utils/jornada.dart';
import '../acceso/acceso_providers.dart';
import '../acceso/rol.dart';
import '../ajustes/ajustes_en_equipo.dart';
import '../respaldo/formato_respaldo.dart';
import '../respaldo/respaldo_providers.dart';
import '../respaldo/tablas_respaldo.dart';
import 'servicio_drive.dart';

/// ID de cliente "Web" del proyecto 70zo en Google Cloud. No es secreto:
/// solo le dice a Google qué app está pidiendo el ingreso.
const idClienteWeb =
    '1089785951568-8fo8ndev68g2kc7bvoof7quri2srotp5.apps.googleusercontent.com';

/// En la web, además del Drive, se pide ver el correo, el nombre y la foto
/// de la cuenta (en el celular eso lo da la ventana de Google).
const _alcancesWeb = [
  alcanceDrive,
  'https://www.googleapis.com/auth/userinfo.email',
  'https://www.googleapis.com/auth/userinfo.profile',
];

/// En la web, el permiso del Drive se guarda en el navegador para no
/// pedirlo cada vez que se abre la app. Google lo da por una hora; se usa
/// un poco menos para no quedarse con uno vencido.
const _duracionPermisoWeb = Duration(minutes: 55);
const _archivoPermisoWeb = 'permiso_drive.json';

/// La persona eligió no cambiar de cuenta.
class CambioCancelado implements Exception {
  const CambioCancelado();
}

/// Pregunta antes de dejar los datos de una cuenta y pasar a otra.
typedef ConfirmarCambio = Future<bool> Function(String anterior, String nueva);

/// Dos correos son la misma cuenta aunque cambien mayúsculas o espacios.
bool mismoCorreo(String? a, String? b) =>
    a != null && b != null && a.trim().toLowerCase() == b.trim().toLowerCase();

/// Parte del nombre de archivo para las copias de cada cuenta.
String _marcaCorreo(String correo) =>
    correo.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-');

/// ¿Hay datos de verdad en el celular? (productos, cierres o compras).
Future<bool> hayDatos(AppDatabase db) async {
  final fila = await db.customSelect(
    'SELECT (SELECT COUNT(*) FROM productos) + '
    '(SELECT COUNT(*) FROM cierres) + '
    '(SELECT COUNT(*) FROM compras) AS total',
  ).getSingle();
  return fila.read<int>('total') > 0;
}

/// La cuenta de Google con la que se entró.
class CuentaGoogle {
  const CuentaGoogle({required this.correo, this.nombre, this.foto});

  final String correo;
  final String? nombre;
  final String? foto;
}

// ---------------------------------------------------------------------------
// Lo que se recuerda en el celular (archivo cuenta.json)
// ---------------------------------------------------------------------------

class _Recuerdo {
  const _Recuerdo({
    this.correo,
    this.nombre,
    this.foto,
    this.sesionAbierta = false,
    this.ultimaSubida,
    this.cambiosSinSubir = false,
    this.versionDrive,
    this.md5Drive,
    this.generacion,
    this.forzarSubida = false,
  });

  /// Dueño de los datos que hay en el dispositivo.
  final String? correo;
  final String? nombre;
  final String? foto;

  /// true mientras no se toque "Cerrar sesión" (la app abre directo).
  final bool sesionAbierta;
  final DateTime? ultimaSubida;
  final bool cambiosSinSubir;

  /// Versión del archivo del Drive que este dispositivo ya tiene. Si en el
  /// Drive hay otra, es porque otro dispositivo guardó algo.
  final String? versionDrive;

  /// Huella del contenido del archivo del Drive que este dispositivo ya
  /// tiene (ver [ArchivoEnDrive.md5]).
  final String? md5Drive;

  /// Marca de la línea de datos (ver [Respaldo.generacion]).
  final String? generacion;

  /// Se acaba de restaurar un respaldo: lo de este dispositivo reemplaza
  /// lo del Drive en la próxima subida (sin juntar).
  final bool forzarSubida;

  _Recuerdo copiar({
    String? correo,
    String? nombre,
    String? foto,
    bool? sesionAbierta,
    DateTime? ultimaSubida,
    bool? cambiosSinSubir,
    String? versionDrive,
    String? md5Drive,
    String? generacion,
    bool? forzarSubida,
  }) =>
      _Recuerdo(
        correo: correo ?? this.correo,
        nombre: nombre ?? this.nombre,
        foto: foto ?? this.foto,
        sesionAbierta: sesionAbierta ?? this.sesionAbierta,
        ultimaSubida: ultimaSubida ?? this.ultimaSubida,
        cambiosSinSubir: cambiosSinSubir ?? this.cambiosSinSubir,
        versionDrive: versionDrive ?? this.versionDrive,
        md5Drive: md5Drive ?? this.md5Drive,
        generacion: generacion ?? this.generacion,
        forzarSubida: forzarSubida ?? this.forzarSubida,
      );

  /// En el celular es el archivo cuenta.json de siempre; en la web, el
  /// almacenamiento del navegador.
  static const _nombre = 'cuenta.json';

  static Future<_Recuerdo> leer() async {
    try {
      final texto = await leerTextoGuardado(_nombre);
      if (texto == null) return const _Recuerdo();
      final m = jsonDecode(texto) as Map<String, dynamic>;
      return _Recuerdo(
        correo: m['correo'] as String?,
        nombre: m['nombre'] as String?,
        foto: m['foto'] as String?,
        sesionAbierta: m['sesionAbierta'] == true,
        ultimaSubida: DateTime.tryParse('${m['ultimaSubida']}'),
        cambiosSinSubir: m['cambiosSinSubir'] == true,
        versionDrive: m['versionDrive'] as String?,
        md5Drive: m['md5Drive'] as String?,
        generacion: m['generacion'] as String?,
        forzarSubida: m['forzarSubida'] == true,
      );
    } catch (_) {
      return const _Recuerdo();
    }
  }

  /// Las escrituras van en fila para que nunca se pisen.
  static Future<void> _cola = Future.value();

  static Future<_Recuerdo> actualizar(
    _Recuerdo Function(_Recuerdo actual) cambio,
  ) {
    final resultado = _cola.then((_) async {
      final nuevo = cambio(await leer());
      await nuevo._guardar();
      return nuevo;
    });
    _cola = resultado.then((_) {}, onError: (_) {});
    return resultado;
  }

  Future<void> _guardar() async {
    await guardarTexto(
      _nombre,
      jsonEncode({
        'correo': correo,
        'nombre': nombre,
        'foto': foto,
        'sesionAbierta': sesionAbierta,
        'ultimaSubida': ultimaSubida?.toIso8601String(),
        'cambiosSinSubir': cambiosSinSubir,
        'versionDrive': versionDrive,
        'md5Drive': md5Drive,
        'generacion': generacion,
        'forzarSubida': forzarSubida,
      }),
    );
  }
}

// ---------------------------------------------------------------------------
// Cuenta: entrar, salir y preparar los datos de esa cuenta
// ---------------------------------------------------------------------------

class CuentaNotifier extends AsyncNotifier<CuentaGoogle?> {
  static Future<void>? _iniciado;

  /// Correo con el que se pide el permiso del Drive.
  String? _correo;

  /// En iPhone/iPad ya se recuperó la sesión de Google guardada.
  bool _recuperada = false;

  AppDatabase get _db => ref.read(baseDatosProvider);

  Future<void> _iniciarGoogle() {
    // En el celular el ID va como "servidor"; en el navegador, Google lo
    // pide como el ID de la página.
    return _iniciado ??= GoogleSignIn.instance.initialize(
      clientId: kIsWeb ? idClienteWeb : null,
      serverClientId: kIsWeb ? null : idClienteWeb,
    );
  }

  @override
  Future<CuentaGoogle?> build() async {
    final recuerdo = await _Recuerdo.leer();
    try {
      if (kIsWeb) {
        // En el navegador, Google se prepara mientras la app abre (no se
        // espera: sin internet la app abre igual).
        unawaited(() async {
          try {
            await _iniciarGoogle();
          } catch (_) {}
        }());
      } else {
        await _iniciarGoogle();
      }
    } catch (_) {}
    if (!recuerdo.sesionAbierta || recuerdo.correo == null) return null;

    // Abre directo con lo que hay en el celular (funciona sin internet).
    // No vuelve a mostrar la ventana de cuentas de Google: el permiso del
    // Drive se pide directo con el correo guardado.
    _correo = recuerdo.correo;
    await _abrirSesion(recuerdo.nombre);
    return CuentaGoogle(
      correo: recuerdo.correo!,
      nombre: recuerdo.nombre,
      foto: recuerdo.foto,
    );
  }

  /// En iPhone/iPad, Google necesita recuperar la sesión guardada antes de
  /// dar permiso para el Drive. Lo hace en silencio, sin mostrar ventanas.
  /// En Android no hace falta (y ahí mostraría la ventana de cuentas).
  Future<void> _recuperarEnApple() async {
    // En el navegador del iPad no aplica: ahí el permiso se guarda aparte.
    if (kIsWeb ||
        _recuperada ||
        defaultTargetPlatform != TargetPlatform.iOS) {
      return;
    }
    _recuperada = true;
    try {
      await GoogleSignIn.instance.attemptLightweightAuthentication();
    } catch (_) {}
  }

  /// Permiso de Google para el Drive (lo usa [ServicioDrive]).
  Future<Map<String, String>?> encabezados({required bool pedir}) async {
    if (kIsWeb) return _encabezadosWeb(pedir: pedir);
    await _iniciarGoogle();
    await _recuperarEnApple();
    final tokens =
        await GoogleSignInPlatform.instance.clientAuthorizationTokensForScopes(
      ClientAuthorizationTokensForScopesParameters(
        request: AuthorizationRequestDetails(
          scopes: const [alcanceDrive],
          userId: null,
          email: _correo ?? state.value?.correo,
          promptIfUnauthorized: pedir,
        ),
      ),
    );
    if (tokens == null) return null;
    return {'Authorization': 'Bearer ${tokens.accessToken}'};
  }

  Future<void> borrarToken(String token) async {
    if (kIsWeb) await borrarTexto(_archivoPermisoWeb);
    await GoogleSignInPlatform.instance.clearAuthorizationToken(
      ClearAuthorizationTokenParams(accessToken: token),
    );
  }

  // -------------------------------------------------------------------------
  // Permiso del Drive en la web
  // -------------------------------------------------------------------------

  /// El permiso guardado en el navegador, si todavía sirve.
  Future<String?> _permisoWebGuardado() async {
    try {
      final texto = await leerTextoGuardado(_archivoPermisoWeb);
      if (texto == null) return null;
      final datos = jsonDecode(texto) as Map<String, dynamic>;
      final vence = DateTime.tryParse('${datos['vence']}');
      final token = datos['token'];
      if (token is! String || vence == null) return null;
      if (!DateTime.now().isBefore(vence)) return null;
      return token;
    } catch (_) {
      return null;
    }
  }

  Future<void> _guardarPermisoWeb(String token) async {
    try {
      await guardarTexto(
        _archivoPermisoWeb,
        jsonEncode({
          'token': token,
          'vence':
              DateTime.now().add(_duracionPermisoWeb).toIso8601String(),
        }),
      );
    } catch (_) {}
  }

  /// En la web Google solo muestra su ventana si la persona acaba de tocar
  /// un botón; por eso, sin [pedir], solo sirve el permiso guardado.
  Future<Map<String, String>?> _encabezadosWeb({required bool pedir}) async {
    final guardado = await _permisoWebGuardado();
    if (guardado != null) return {'Authorization': 'Bearer $guardado'};
    if (!pedir) return null;
    final token = await _pedirPermisoWeb(
      const [alcanceDrive],
      correo: _correo ?? state.value?.correo,
    );
    if (token == null) return null;
    return {'Authorization': 'Bearer $token'};
  }

  /// Muestra la ventana de Google para dar permiso y guarda el permiso.
  /// [correo] hace que Google use directo esa cuenta (sin preguntar cuál).
  Future<String?> _pedirPermisoWeb(
    List<String> alcances, {
    String? correo,
  }) async {
    await _iniciarGoogle();
    final tokens =
        await GoogleSignInPlatform.instance.clientAuthorizationTokensForScopes(
      ClientAuthorizationTokensForScopesParameters(
        request: AuthorizationRequestDetails(
          scopes: alcances,
          userId: null,
          email: correo,
          promptIfUnauthorized: true,
        ),
      ),
    );
    if (tokens == null) return null;
    await _guardarPermisoWeb(tokens.accessToken);
    return tokens.accessToken;
  }

  /// Correo, nombre y foto de la cuenta con la que se dio permiso.
  Future<CuentaGoogle> _leerCuentaWeb(String token) async {
    final http.Response respuesta;
    try {
      respuesta = await http.get(
        Uri.https('www.googleapis.com', '/oauth2/v3/userinfo'),
        headers: {'Authorization': 'Bearer $token'},
      ).timeout(const Duration(seconds: 30));
    } catch (_) {
      throw const ErrorDrive('Sin internet. Revisa tu conexión.');
    }
    if (respuesta.statusCode == 401 || respuesta.statusCode == 403) {
      throw const SinPermisoDrive();
    }
    if (respuesta.statusCode >= 300) {
      throw ErrorDrive('Google respondió ${respuesta.statusCode}.');
    }
    final datos = jsonDecode(respuesta.body) as Map<String, dynamic>;
    final correo = datos['email'];
    if (correo is! String || correo.isEmpty) {
      throw const SinPermisoDrive();
    }
    final nombre = datos['name'];
    final foto = datos['picture'];
    return CuentaGoogle(
      correo: correo,
      nombre: nombre is String && nombre.trim().isNotEmpty ? nombre : correo,
      foto: foto is String ? foto : null,
    );
  }

  /// Botón "Continuar con Google". [avisar] muestra en qué va.
  Future<void> entrar({
    required void Function(String) avisar,
    required ConfirmarCambio confirmarCambio,
  }) async {
    if (kIsWeb) {
      return _entrarWeb(avisar: avisar, confirmarCambio: confirmarCambio);
    }
    await _iniciarGoogle();
    final google = GoogleSignIn.instance;
    final cuenta = await google.authenticate(scopeHint: const [alcanceDrive]);
    _recuperada = true;
    try {
      avisar('Pidiendo permiso para tu Google Drive...');
      await cuenta.authorizationClient.authorizeScopes(const [alcanceDrive]);
      _correo = cuenta.email;

      await _prepararDatos(cuenta.email, avisar, confirmarCambio);

      final recuerdo = await _Recuerdo.actualizar(
        (r) => r.copiar(
          correo: cuenta.email,
          nombre: cuenta.displayName ?? cuenta.email,
          foto: cuenta.photoUrl,
          sesionAbierta: true,
        ),
      );

      await _abrirSesion(recuerdo.nombre);
      state = AsyncData(
        CuentaGoogle(
          correo: cuenta.email,
          nombre: recuerdo.nombre,
          foto: cuenta.photoUrl,
        ),
      );
      unawaited(ref.read(nubeProvider.notifier).subir());
    } catch (_) {
      _correo = null;
      try {
        await google.signOut();
      } catch (_) {}
      rethrow;
    }
  }

  /// En la web, una sola ventana de Google pide la cuenta y el permiso del
  /// Drive. Después sigue igual que en el celular.
  Future<void> _entrarWeb({
    required void Function(String) avisar,
    required ConfirmarCambio confirmarCambio,
  }) async {
    // La ventana de Google se abre de primero, mientras el navegador
    // todavía cuenta el toque del botón (si no, la bloquea).
    final token = await _pedirPermisoWeb(_alcancesWeb);
    if (token == null) throw const SinPermisoDrive();
    try {
      avisar('Leyendo tu cuenta de Google...');
      final cuenta = await _leerCuentaWeb(token);
      _correo = cuenta.correo;

      await _prepararDatos(cuenta.correo, avisar, confirmarCambio);

      final recuerdo = await _Recuerdo.actualizar(
        (r) => r.copiar(
          correo: cuenta.correo,
          nombre: cuenta.nombre ?? cuenta.correo,
          foto: cuenta.foto,
          sesionAbierta: true,
        ),
      );

      await _abrirSesion(recuerdo.nombre);
      state = AsyncData(
        CuentaGoogle(
          correo: cuenta.correo,
          nombre: recuerdo.nombre,
          foto: cuenta.foto,
        ),
      );
      unawaited(ref.read(nubeProvider.notifier).subir());
    } catch (_) {
      _correo = null;
      await borrarTexto(_archivoPermisoWeb);
      rethrow;
    }
  }

  /// Deja en el celular los datos de esta cuenta, sin perder nunca los
  /// que había:
  /// - Si ya son de esta cuenta, no toca nada.
  /// - Si el dispositivo nunca usó Google: si tiene datos, se quedan (son
  ///   tuyos y se juntan con los del Drive); si está vacío, trae los del
  ///   Drive.
  /// - Si son de otra cuenta: primero pregunta. Guarda una copia de esa
  ///   cuenta en el dispositivo y trae los datos de la cuenta nueva (de su
  ///   Drive o de una copia guardada antes en este dispositivo). Si no tiene
  ///   nada, la app empieza vacía.
  Future<void> _prepararDatos(
    String correo,
    void Function(String) avisar,
    ConfirmarCambio confirmarCambio,
  ) async {
    final recuerdo = await _Recuerdo.leer();
    final anterior = recuerdo.correo;
    if (mismoCorreo(anterior, correo)) return;

    final tieneDatos = await hayDatos(_db);
    if (anterior == null && tieneDatos) {
      // Los datos de siempre: pasan a ser de esta cuenta y se suben.
      await _Recuerdo.actualizar((r) => r.copiar(cambiosSinSubir: true));
      return;
    }
    if (anterior != null &&
        tieneDatos &&
        !await confirmarCambio(anterior, correo)) {
      throw const CambioCancelado();
    }

    // Primero se busca lo de la cuenta nueva (si no hay internet, falla
    // aquí y no se ha tocado nada).
    avisar('Buscando tus datos en Google Drive...');
    final drive = ref.read(servicioDriveProvider);
    final archivo = await drive.buscar(pedir: true);
    List<int>? bytes;
    if (archivo != null) {
      avisar('Trayendo tus datos de Google Drive...');
      bytes = await drive.bajar(archivo, pedir: true);
    }

    final servicio = ref.read(servicioRespaldoProvider);
    if (anterior != null && tieneDatos) {
      avisar('Guardando una copia de $anterior en este dispositivo...');
      final copia = await servicio.crear(automatico: false);
      await servicio.renombrar(
        copia,
        'cuenta_${_marcaCorreo(anterior)}_${copia.nombre}',
      );
    }

    // Si el Drive no tiene nada, quizá hay una copia de esta cuenta
    // guardada antes en este celular.
    if (bytes == null) {
      final marca = 'cuenta_${_marcaCorreo(correo)}_';
      final copias = (await servicio.listar())
          .where((r) => r.nombre.startsWith(marca))
          .toList();
      if (copias.isNotEmpty) {
        avisar('Recuperando tu copia guardada en este dispositivo...');
        bytes = await servicio.leerBytes(copias.first);
      }
    }

    // El logo era de la otra cuenta: se usa el de la cuenta nueva (o el de
    // siempre si no tiene).
    if (anterior != null) await olvidarLogo();

    if (bytes != null) {
      final datos = await servicio.leer(bytes);
      await servicio.restaurar(datos);
      await _Recuerdo.actualizar(
        (_) => _Recuerdo(
          ultimaSubida: archivo?.modificado,
          cambiosSinSubir: archivo == null,
          versionDrive: archivo?.version,
          md5Drive: archivo?.md5,
          generacion: datos.generacion,
        ),
      );
      return;
    }

    // Cuenta nueva sin datos en ningún lado: la app empieza desde cero.
    await _limpiar();
    await _Recuerdo.actualizar((_) => const _Recuerdo(cambiosSinSubir: true));
  }

  /// Deja la app como recién instalada.
  Future<void> _limpiar() async {
    await olvidarLogo();
    await olvidarAjustesDelEquipo();
    await _db.customStatement('PRAGMA foreign_keys = OFF');
    try {
      await _db.transaction(() async {
        for (final tabla in tablasSincronizadas.reversed) {
          await _db.customStatement('DELETE FROM $tabla');
        }
        await _db.into(_db.configuraciones).insert(
              ConfiguracionesCompanion.insert(
                id: const Value(idConfiguracion),
                horaCorteJornada: const Value(16),
              ),
            );
        const metodos = ['Efectivo', 'Tarjeta', 'Nequi', 'Transferencia'];
        for (var i = 0; i < metodos.length; i++) {
          await _db.into(_db.metodosPago).insert(
                MetodosPagoCompanion.insert(
                  nombre: metodos[i],
                  orden: Value(i),
                ),
              );
        }
        for (var i = 0; i < categoriasIniciales.length; i++) {
          await _db.into(_db.categorias).insert(
                CategoriasCompanion.insert(
                  nombre: categoriasIniciales[i],
                  orden: Value(i),
                ),
              );
        }
      });
    } finally {
      await _db.customStatement('PRAGMA foreign_keys = ON');
    }
    _db.markTablesUpdated(_db.allTables);
  }

  /// La app tiene un solo usuario: el dueño de la cuenta. Los empleados que
  /// existían quedan inactivos (su historial se conserva).
  Future<void> _abrirSesion(String? nombre) async {
    final ahora = DateTime.now();
    await (_db.update(_db.usuarios)
          ..where(
            (t) =>
                t.rol.equals(Rol.empleado.codigo) & t.activo.equals(true),
          ))
        .write(
      UsuariosCompanion(
        activo: const Value(false),
        actualizadoEn: Value(ahora),
        pendienteSync: const Value(true),
      ),
    );

    final admins = await (_db.select(_db.usuarios)
          ..where(
            (t) =>
                t.rol.equals(Rol.admin.codigo) &
                t.activo.equals(true) &
                t.eliminadoEn.isNull(),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.creadoEn)]))
        .get();

    final Usuario dueno;
    if (admins.isEmpty) {
      dueno = await _db.into(_db.usuarios).insertReturning(
            UsuariosCompanion.insert(
              nombre: (nombre == null || nombre.trim().isEmpty)
                  ? 'Administrador'
                  : nombre.trim(),
              rol: Rol.admin.codigo,
              pinHash: '',
              pinSal: '',
            ),
          );
    } else {
      dueno = admins.first;
    }
    await (_db.update(_db.usuarios)..where((t) => t.id.equals(dueno.id)))
        .write(UsuariosCompanion(ultimoIngreso: Value(ahora)));
    ref
        .read(sesionProvider.notifier)
        .iniciar(dueno.copyWith(ultimoIngreso: Value(ahora)));
  }

  /// Vuelve a abrir la sesión después de cambiar los datos (por ejemplo,
  /// al traerlos del Drive o restaurar un respaldo).
  Future<void> reabrirSesion() async {
    final cuenta = state.value;
    if (cuenta == null) return;
    await _abrirSesion(cuenta.nombre);
  }

  /// "Cerrar sesión": sube lo pendiente y sale de Google. Los datos se
  /// quedan en el celular y en el Drive.
  Future<void> salir() async {
    // Solo sube si quedó algo sin guardar, y espera máximo 8 segundos
    // (si no hay internet, se sube la próxima vez que entres).
    try {
      await ref
          .read(nubeProvider.notifier)
          .subirSiHayCambios()
          .timeout(const Duration(seconds: 8));
    } catch (_) {}
    await _Recuerdo.actualizar((r) => r.copiar(sesionAbierta: false));
    if (kIsWeb) {
      try {
        await borrarTexto(_archivoPermisoWeb);
      } catch (_) {}
    }
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}
    _correo = null;
    _recuperada = false;
    state = const AsyncData(null);
    await ref.read(sesionProvider.notifier).cerrar();
  }
}

final cuentaProvider =
    AsyncNotifierProvider<CuentaNotifier, CuentaGoogle?>(CuentaNotifier.new);

final servicioDriveProvider = Provider<ServicioDrive>((ref) {
  final cuenta = ref.read(cuentaProvider.notifier);
  return ServicioDrive(
    encabezados: cuenta.encabezados,
    borrarToken: cuenta.borrarToken,
  );
});

// ---------------------------------------------------------------------------
// Nube: guardado automático en Google Drive
// ---------------------------------------------------------------------------

class EstadoNube {
  const EstadoNube({
    this.ultimaSubida,
    this.subiendo = false,
    this.pendiente = false,
    this.error,
    this.sinPermiso = false,
  });

  final DateTime? ultimaSubida;
  final bool subiendo;

  /// Hay cambios que todavía no están en el Drive.
  final bool pendiente;
  final String? error;

  /// Google pide volver a dar permiso (hay que tocar "Guardar ahora").
  final bool sinPermiso;

  EstadoNube copiar({
    DateTime? ultimaSubida,
    bool? subiendo,
    bool? pendiente,
    String? error,
    bool borrarError = false,
    bool? sinPermiso,
  }) =>
      EstadoNube(
        ultimaSubida: ultimaSubida ?? this.ultimaSubida,
        subiendo: subiendo ?? this.subiendo,
        pendiente: pendiente ?? this.pendiente,
        error: borrarError ? null : (error ?? this.error),
        sinPermiso: sinPermiso ?? this.sinPermiso,
      );
}

/// Espera este tiempo después del último cambio antes de subir, para no
/// subir el archivo en cada toque.
const _esperaAntesDeSubir = Duration(seconds: 20);

/// Cada cuánto se mira si otro dispositivo (por ejemplo, el iPad) guardó
/// algo en el Drive mientras la app está abierta.
const _cadaCuantoRevisar = Duration(minutes: 2);

class NubeNotifier extends Notifier<EstadoNube> {
  Timer? _reloj;
  Timer? _revision;
  bool _otraVez = false;
  bool _revisando = false;

  /// Copia de la noche en curso en el Drive (para no buscarla cada vez).
  String? _idCopiaNoche;
  DateTime? _nocheDeLaCopia;
  bool _copiasLimpias = false;
  Future<void> _colaCopias = Future.value();

  /// Turno (mañana o tarde) cuya copia automática ya está en el Drive.
  DateTime? _turnoListo;
  bool _haciendoCopiaTurno = false;

  @override
  EstadoNube build() {
    final db = ref.read(baseDatosProvider);
    final cambios = db.tableUpdates().listen((_) => _huboCambio());
    // Cambiar el logo en Ajustes también se guarda en el Drive.
    cambiosDelLogo.addListener(_huboCambio);
    _revision = Timer.periodic(_cadaCuantoRevisar, (_) => sincronizar());
    ref.onDispose(() {
      cambiosDelLogo.removeListener(_huboCambio);
      cambios.cancel();
      _reloj?.cancel();
      _revision?.cancel();
    });
    Future.microtask(_cargar);
    return const EstadoNube();
  }

  Future<void> _cargar() async {
    final recuerdo = await _Recuerdo.leer();
    state = state.copiar(
      ultimaSubida: recuerdo.ultimaSubida,
      pendiente: recuerdo.cambiosSinSubir,
    );
    if (recuerdo.cambiosSinSubir) _programar();
  }

  void _huboCambio() {
    if (state.subiendo) {
      _otraVez = true;
      return;
    }
    if (!state.pendiente) {
      state = state.copiar(pendiente: true);
      unawaited(
        _Recuerdo.actualizar((r) => r.copiar(cambiosSinSubir: true)),
      );
    }
    _programar();
  }

  void _programar() {
    _reloj?.cancel();
    _reloj = Timer(_esperaAntesDeSubir, () => subir());
  }

  /// Al salir de la app: sube ya si hay cambios.
  Future<void> subirSiHayCambios() async {
    if (state.pendiente) await subir();
  }

  /// Al abrir la app, al volver a ella y cada 2 minutos: trae lo que otro
  /// dispositivo haya guardado en el Drive y sube lo que falte de este.
  /// Sin internet no hace nada (lo intenta la próxima vez).
  Future<void> sincronizar() async {
    final CuentaGoogle? cuenta;
    try {
      cuenta = await ref.read(cuentaProvider.future);
    } catch (_) {
      return;
    }
    if (cuenta == null || state.subiendo || _revisando) return;
    if (state.pendiente) {
      await subir();
      return;
    }
    _revisando = true;
    try {
      await _juntarConDrive(pedir: false);
    } catch (_) {
      // Sin internet o sin permiso: se intenta otra vez más tarde.
    } finally {
      _revisando = false;
    }
    await copiaDelTurnoSiToca();
  }

  /// Copia automática en el Drive dos veces al día: una en la mañana
  /// (12:00 a. m. a 11:59 a. m.) y otra en la tarde o noche (12:00 p. m. a
  /// 11:59 p. m.). Se revisa al abrir la app, al volver a ella, cada 2
  /// minutos y después de cada guardado. Si otro dispositivo con la misma
  /// cuenta ya la hizo en este turno, no se repite.
  Future<void> copiaDelTurnoSiToca() async {
    final turno = turnoDeRespaldo(DateTime.now());
    if (_turnoListo == turno || _haciendoCopiaTurno) return;
    final cuenta = ref.read(cuentaProvider).value;
    if (cuenta == null) return;
    _haciendoCopiaTurno = true;
    try {
      // Un dispositivo vacío (recién instalado) no guarda copias vacías.
      if (!await hayDatos(ref.read(baseDatosProvider))) return;
      final drive = ref.read(servicioDriveProvider);
      final hechas = await drive.respaldos();
      final yaEsta = hechas.any(
        (r) => r.automatico && turnoDeRespaldo(r.fecha) == turno,
      );
      if (!yaEsta) {
        await drive.guardarRespaldo(
          await _armarDatos(null),
          DateTime.now(),
          automatico: true,
        );
        ref.invalidate(respaldosDriveProvider);
        try {
          await drive.limpiarRespaldos();
        } catch (_) {}
      }
      _turnoListo = turno;
    } on SinPermisoDrive {
      // En el navegador el permiso de Google dura una hora: hay que tocar
      // "Guardar ahora" para seguir guardando.
      if (!state.subiendo) {
        state = state.copiar(
          sinPermiso: true,
          error: 'Toca "Guardar ahora" y dale Permitir.',
        );
      }
    } catch (_) {
      // Sin internet: se intenta otra vez en la próxima revisión.
    } finally {
      _haciendoCopiaTurno = false;
    }
  }

  /// Botón "Guardar copia en Google Drive": guarda ya una copia completa
  /// de todo (además de la del día). Puede mostrar la ventana de permiso
  /// de Google.
  Future<RespaldoEnDrive> guardarCopiaManual() async {
    final drive = ref.read(servicioDriveProvider);
    final copia = await drive.guardarRespaldo(
      await _armarDatos(null),
      DateTime.now(),
      automatico: false,
      pedir: true,
    );
    ref.invalidate(respaldosDriveProvider);
    // Con el permiso recién dado, también se guarda lo pendiente.
    if (state.pendiente || state.sinPermiso) unawaited(subir());
    unawaited(() async {
      try {
        await drive.limpiarRespaldos();
      } catch (_) {}
    }());
    unawaited(copiaDelTurnoSiToca());
    return copia;
  }

  /// Antes de cerrar una noche: trae ya lo que haya guardado otro
  /// dispositivo (por ejemplo, un cierre hecho en el iPad), para no cerrar
  /// la misma noche dos veces. Espera máximo [espera]; sin internet sigue
  /// sin traer nada (el cierre se puede hacer igual).
  Future<void> revisarAntesDeCerrar({
    Duration espera = const Duration(seconds: 10),
  }) async {
    final limite = DateTime.now().add(espera);
    try {
      final cuenta = await ref.read(cuentaProvider.future);
      if (cuenta == null) return;
      // Si ya está guardando o revisando, espera a que termine.
      while ((state.subiendo || _revisando) &&
          DateTime.now().isBefore(limite)) {
        await Future<void>.delayed(const Duration(milliseconds: 300));
      }
      if (state.subiendo || _revisando) return;
      _revisando = true;
      final trabajo = _juntarConDrive(pedir: false)
          .whenComplete(() => _revisando = false);
      await trabajo.timeout(limite.difference(DateTime.now()));
    } catch (_) {
      // Sin internet, sin permiso o tardó mucho: se sigue con lo que hay.
    }
  }

  /// Si otro dispositivo guardó algo en el Drive desde la última vez, lo
  /// trae y lo junta con lo de este dispositivo, sin borrar nada:
  /// - Si este dispositivo está vacío, se queda con lo del Drive.
  /// - Si en el otro dispositivo se restauró un respaldo, se usan esos
  ///   datos (antes se guarda una copia de lo que había aquí).
  /// - Si no, se juntan fila por fila y gana el cambio más reciente.
  Future<void> _juntarConDrive({required bool pedir}) async {
    final drive = ref.read(servicioDriveProvider);
    final db = ref.read(baseDatosProvider);
    final recuerdo = await _Recuerdo.leer();
    final archivo = await drive.buscar(pedir: pedir);
    if (archivo == null) return;
    if (recuerdo.forzarSubida && await hayDatos(db)) return;
    // Nada nuevo: es el mismo archivo que este dispositivo ya tiene (o el
    // que él mismo acaba de subir).
    if (archivo.md5 != null && archivo.md5 == recuerdo.md5Drive) return;
    if (archivo.version != null && archivo.version == recuerdo.versionDrive) {
      return;
    }

    final bytes = await drive.bajar(archivo, pedir: pedir);
    final servicio = ref.read(servicioRespaldoProvider);
    final remoto = await servicio.leer(bytes);
    final otraLinea = remoto.generacion != null &&
        recuerdo.generacion != null &&
        remoto.generacion != recuerdo.generacion;

    var faltanEnDrive = 0;
    if (!await hayDatos(db) || otraLinea) {
      await servicio.restaurar(remoto, conservarAjustesDelEquipo: !otraLinea);
      await ref.read(cuentaProvider.notifier).reabrirSesion();
    } else {
      faltanEnDrive = (await servicio.combinar(remoto)).faltanEnDrive;
    }
    await _Recuerdo.actualizar(
      (r) => r.copiar(
        versionDrive: archivo.version,
        md5Drive: archivo.md5,
        generacion: remoto.generacion,
        forzarSubida: false,
      ),
    );
    // Si el Drive no tiene algo de lo de aquí (por ejemplo, dos dispositivos
    // guardaron casi al mismo tiempo), se vuelve a subir para que nada se
    // quede solo en este dispositivo.
    if (faltanEnDrive > 0 && !state.subiendo) _huboCambio();
  }

  /// Sube todos los datos al Drive. Antes junta lo que haya guardado otro
  /// dispositivo, para no pisarlo. [pedir] = true cuando la persona tocó
  /// el botón (puede aparecer la ventana de permiso de Google).
  Future<void> subir({bool pedir = false}) async {
    _reloj?.cancel();
    final cuenta = ref.read(cuentaProvider).value;
    if (cuenta == null) return;
    if (state.subiendo) {
      _otraVez = true;
      return;
    }
    if (_revisando) {
      _programar();
      return;
    }
    state = state.copiar(subiendo: true, borrarError: true);
    _otraVez = false;
    try {
      await _conLimite(_juntarConDrive(pedir: pedir), pedir: pedir);
      // Lo que se acaba de juntar ya va incluido en lo que se sube.
      await Future<void>.delayed(const Duration(milliseconds: 100));
      _otraVez = false;

      var recuerdo = await _Recuerdo.leer();
      if (recuerdo.generacion == null) {
        recuerdo = await _Recuerdo.actualizar(
          (r) => r.copiar(generacion: nuevoId()),
        );
      }
      final bytes = await _armarDatos(recuerdo.generacion);
      final subido = await _conLimite(
        ref.read(servicioDriveProvider).subir(bytes, pedir: pedir),
        pedir: pedir,
      );
      final ahora = DateTime.now();
      final otraVez = _otraVez;
      await _Recuerdo.actualizar(
        (r) => r.copiar(
          ultimaSubida: ahora,
          cambiosSinSubir: otraVez,
          versionDrive: subido?.version,
          md5Drive: subido?.md5,
          forzarSubida: false,
        ),
      );
      state = EstadoNube(ultimaSubida: ahora, pendiente: otraVez);
      if (otraVez) _programar();
      _guardarCopiaDeLaNoche(bytes);
      unawaited(copiaDelTurnoSiToca());
    } on SinPermisoDrive {
      state = state.copiar(
        subiendo: false,
        pendiente: true,
        sinPermiso: true,
        error: 'Toca "Guardar ahora" y dale Permitir.',
      );
    } on TimeoutException {
      state = state.copiar(
        subiendo: false,
        pendiente: true,
        sinPermiso: false,
        error: 'Google Drive no respondió. Se intenta otra vez solo.',
      );
    } catch (error) {
      state = state.copiar(
        subiendo: false,
        pendiente: true,
        sinPermiso: false,
        error: '$error',
      );
    }
  }

  /// Sin la ventana de permiso de por medio, ninguna subida puede quedarse
  /// colgada: si Google no responde en 3 minutos se deja para la próxima.
  Future<T> _conLimite<T>(Future<T> trabajo, {required bool pedir}) =>
      pedir ? trabajo : trabajo.timeout(const Duration(minutes: 3));

  /// Además del archivo principal, guarda en el Drive cómo van quedando
  /// los datos de esta noche ("70zo-noche-2026-11-06.70zo"). Así se puede
  /// volver a cualquiera de las últimas 30 noches. Si falla, no pasa nada:
  /// se intenta en la próxima subida.
  void _guardarCopiaDeLaNoche(List<int> bytes) {
    _colaCopias = _colaCopias.then((_) async {
      try {
        final db = ref.read(baseDatosProvider);
        final configuracion = await (db.select(db.configuraciones)
              ..where((t) => t.id.equals(idConfiguracion)))
            .getSingleOrNull();
        final noche = fechaDeJornada(
          DateTime.now(),
          horaCorte: configuracion?.horaCorteJornada ?? 16,
        );
        if (_nocheDeLaCopia != noche) {
          _nocheDeLaCopia = noche;
          _idCopiaNoche = null;
        }
        final drive = ref.read(servicioDriveProvider);
        _idCopiaNoche =
            await drive.guardarCopiaNoche(bytes, noche, id: _idCopiaNoche);
        if (!_copiasLimpias) {
          _copiasLimpias = true;
          await drive.limpiarCopiasDeNoches();
        }
      } catch (_) {
        _idCopiaNoche = null;
      }
    });
  }

  /// Reemplaza los datos de este dispositivo por los que hay en el Drive.
  Future<bool> traer() async {
    final drive = ref.read(servicioDriveProvider);
    final archivo = await drive.buscar(pedir: true);
    if (archivo == null) return false;
    final bytes = await drive.bajar(archivo, pedir: true);
    final servicio = ref.read(servicioRespaldoProvider);
    final remoto = await servicio.leer(bytes);
    await servicio.restaurar(remoto);
    await ref.read(cuentaProvider.notifier).reabrirSesion();
    // Lo que se acaba de traer ya está en el Drive: no hay que subirlo.
    await Future<void>.delayed(const Duration(milliseconds: 100));
    _reloj?.cancel();
    await _Recuerdo.actualizar(
      (r) => r.copiar(
        ultimaSubida: archivo.modificado,
        cambiosSinSubir: false,
        versionDrive: archivo.version,
        md5Drive: archivo.md5,
        generacion: remoto.generacion,
        forzarSubida: false,
      ),
    );
    state = EstadoNube(ultimaSubida: archivo.modificado);
    return true;
  }

  /// Después de restaurar un respaldo en este dispositivo: esos datos
  /// reemplazan lo del Drive y los otros dispositivos los reciben igual.
  Future<void> despuesDeRestaurar() async {
    await _Recuerdo.actualizar(
      (r) => r.copiar(
        generacion: nuevoId(),
        forzarSubida: true,
        cambiosSinSubir: true,
      ),
    );
    _huboCambio();
  }

  /// Todas las tablas, en el mismo formato de los respaldos.
  Future<List<int>> _armarDatos(String? generacion) async {
    final db = ref.read(baseDatosProvider);
    final tablas = <String, List<Map<String, dynamic>>>{};
    for (final tabla in tablasSincronizadas) {
      final filas = await db.customSelect('SELECT * FROM $tabla').get();
      tablas[tabla] = [for (final f in filas) Map<String, dynamic>.from(f.data)];
    }
    final configuracion = await (db.select(db.configuraciones)
          ..where((t) => t.id.equals(idConfiguracion)))
        .getSingleOrNull();
    return codificarRespaldo(
      Respaldo(
        creado: DateTime.now(),
        esquema: db.schemaVersion,
        discoteca: configuracion?.nombreDiscoteca ?? '',
        tablas: tablas,
        generacion: generacion,
        logo: logoParaGuardar(),
      ),
    );
  }
}

final nubeProvider = NotifierProvider<NubeNotifier, EstadoNube>(
  NubeNotifier.new,
);

/// Copias de seguridad completas guardadas en el Drive (automáticas y
/// manuales), la más nueva primero. Vacía si no se ha entrado con Google.
final respaldosDriveProvider =
    FutureProvider.autoDispose<List<RespaldoEnDrive>>((ref) async {
  final cuenta = await ref.watch(cuentaProvider.future);
  if (cuenta == null) return const [];
  return ref.read(servicioDriveProvider).respaldos();
});

/// Copias de las últimas noches guardadas en el Drive, la más nueva
/// primero. Vacía si no se ha entrado con Google. Se recarga con
/// ref.invalidate.
final copiasNochesProvider =
    FutureProvider.autoDispose<List<CopiaNoche>>((ref) async {
  final cuenta = await ref.watch(cuentaProvider.future);
  if (cuenta == null) return const [];
  return ref.read(servicioDriveProvider).copiasDeNoches();
});
