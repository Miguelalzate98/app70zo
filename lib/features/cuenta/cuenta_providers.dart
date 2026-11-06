import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:google_sign_in_platform_interface/google_sign_in_platform_interface.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/database/database.dart';
import '../../core/database/ids.dart';
import '../../core/providers.dart';
import '../acceso/acceso_providers.dart';
import '../acceso/rol.dart';
import '../respaldo/formato_respaldo.dart';
import '../respaldo/respaldo_providers.dart';
import '../sincronizacion/servicio_sincronizacion.dart';
import 'servicio_drive.dart';

/// ID de cliente "Web" del proyecto 70zo en Google Cloud. No es secreto:
/// solo le dice a Google qué app está pidiendo el ingreso.
const idClienteWeb =
    '1089785951568-8fo8ndev68g2kc7bvoof7quri2srotp5.apps.googleusercontent.com';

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
  });

  /// Dueño de los datos que hay en el celular.
  final String? correo;
  final String? nombre;
  final String? foto;

  /// true mientras no se toque "Cerrar sesión" (la app abre directo).
  final bool sesionAbierta;
  final DateTime? ultimaSubida;
  final bool cambiosSinSubir;

  _Recuerdo copiar({
    String? correo,
    String? nombre,
    String? foto,
    bool? sesionAbierta,
    DateTime? ultimaSubida,
    bool? cambiosSinSubir,
  }) =>
      _Recuerdo(
        correo: correo ?? this.correo,
        nombre: nombre ?? this.nombre,
        foto: foto ?? this.foto,
        sesionAbierta: sesionAbierta ?? this.sesionAbierta,
        ultimaSubida: ultimaSubida ?? this.ultimaSubida,
        cambiosSinSubir: cambiosSinSubir ?? this.cambiosSinSubir,
      );

  static Future<File> _archivo() async {
    final carpeta = await getApplicationDocumentsDirectory();
    return File('${carpeta.path}/cuenta.json');
  }

  static Future<_Recuerdo> leer() async {
    try {
      final archivo = await _archivo();
      if (!await archivo.exists()) return const _Recuerdo();
      final m = jsonDecode(await archivo.readAsString()) as Map<String, dynamic>;
      return _Recuerdo(
        correo: m['correo'] as String?,
        nombre: m['nombre'] as String?,
        foto: m['foto'] as String?,
        sesionAbierta: m['sesionAbierta'] == true,
        ultimaSubida: DateTime.tryParse('${m['ultimaSubida']}'),
        cambiosSinSubir: m['cambiosSinSubir'] == true,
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
    final archivo = await _archivo();
    await archivo.writeAsString(
      jsonEncode({
        'correo': correo,
        'nombre': nombre,
        'foto': foto,
        'sesionAbierta': sesionAbierta,
        'ultimaSubida': ultimaSubida?.toIso8601String(),
        'cambiosSinSubir': cambiosSinSubir,
      }),
      flush: true,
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

  AppDatabase get _db => ref.read(baseDatosProvider);

  Future<void> _iniciarGoogle() {
    return _iniciado ??= GoogleSignIn.instance.initialize(
      serverClientId: idClienteWeb,
    );
  }

  @override
  Future<CuentaGoogle?> build() async {
    final recuerdo = await _Recuerdo.leer();
    try {
      await _iniciarGoogle();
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

  /// Permiso de Google para el Drive (lo usa [ServicioDrive]).
  Future<Map<String, String>?> encabezados({required bool pedir}) async {
    await _iniciarGoogle();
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
    await GoogleSignInPlatform.instance.clearAuthorizationToken(
      ClearAuthorizationTokenParams(accessToken: token),
    );
  }

  /// Botón "Continuar con Google". [avisar] muestra en qué va.
  Future<void> entrar({
    required void Function(String) avisar,
    required ConfirmarCambio confirmarCambio,
  }) async {
    await _iniciarGoogle();
    final google = GoogleSignIn.instance;
    final cuenta = await google.authenticate(scopeHint: const [alcanceDrive]);
    try {
      avisar('Pidiendo permiso para tu Google Drive...');
      await cuenta.authorizationClient.authorizeScopes(const [alcanceDrive]);
      _correo = cuenta.email;

      await _prepararDatos(cuenta, avisar, confirmarCambio);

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

  /// Deja en el celular los datos de esta cuenta, sin perder nunca los
  /// que había:
  /// - Si ya son de esta cuenta, no toca nada.
  /// - Si el celular nunca usó Google: si tiene datos, se quedan (son tuyos);
  ///   si está vacío, trae los del Drive.
  /// - Si son de otra cuenta: primero pregunta. Guarda una copia de esa
  ///   cuenta en el celular y trae los datos de la cuenta nueva (de su
  ///   Drive o de una copia guardada antes en este celular). Si no tiene
  ///   nada, la app empieza vacía.
  Future<void> _prepararDatos(
      GoogleSignInAccount cuenta,
      void Function(String) avisar,
      ConfirmarCambio confirmarCambio,
      ) async {
    final recuerdo = await _Recuerdo.leer();
    final anterior = recuerdo.correo;
    if (mismoCorreo(anterior, cuenta.email)) return;

    final tieneDatos = await hayDatos(_db);
    if (anterior == null && tieneDatos) {
      // Los datos de siempre: pasan a ser de esta cuenta y se suben.
      await _Recuerdo.actualizar((r) => r.copiar(cambiosSinSubir: true));
      return;
    }
    if (anterior != null &&
        tieneDatos &&
        !await confirmarCambio(anterior, cuenta.email)) {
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
      avisar('Guardando una copia de $anterior en el celular...');
      final copia = await servicio.crear(automatico: false);
      await copia.archivo.rename(
        '${copia.archivo.parent.path}/cuenta_${_marcaCorreo(anterior)}_'
            '${copia.nombre}',
      );
    }

    // Si el Drive no tiene nada, quizá hay una copia de esta cuenta
    // guardada antes en este celular.
    if (bytes == null) {
      final marca = 'cuenta_${_marcaCorreo(cuenta.email)}_';
      final copias = (await servicio.listar())
          .where((r) => r.nombre.startsWith(marca))
          .toList();
      if (copias.isNotEmpty) {
        avisar('Recuperando tu copia guardada en el celular...');
        bytes = await copias.first.archivo.readAsBytes();
      }
    }

    if (bytes != null) {
      await servicio.restaurar(await servicio.leer(bytes));
      await _Recuerdo.actualizar(
            (_) => _Recuerdo(
          ultimaSubida: archivo?.modificado,
          cambiosSinSubir: archivo == null,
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
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}
    _correo = null;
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

class NubeNotifier extends Notifier<EstadoNube> {
  Timer? _reloj;
  bool _otraVez = false;

  @override
  EstadoNube build() {
    final db = ref.read(baseDatosProvider);
    final cambios = db.tableUpdates().listen((_) => _huboCambio());
    ref.onDispose(() {
      cambios.cancel();
      _reloj?.cancel();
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

  /// Sube todos los datos al Drive. [pedir] = true cuando la persona tocó
  /// el botón (puede aparecer la ventana de permiso de Google).
  Future<void> subir({bool pedir = false}) async {
    _reloj?.cancel();
    final cuenta = ref.read(cuentaProvider).value;
    if (cuenta == null) return;
    if (state.subiendo) {
      _otraVez = true;
      return;
    }
    state = state.copiar(subiendo: true, borrarError: true);
    _otraVez = false;
    try {
      // Protección: nunca se sube un celular vacío encima de un Drive que
      // ya tiene datos (por ejemplo, después de reinstalar la app).
      final drive = ref.read(servicioDriveProvider);
      if (!await hayDatos(ref.read(baseDatosProvider)) &&
          await drive.buscar(pedir: pedir) != null) {
        state = state.copiar(
          subiendo: false,
          pendiente: false,
          error: 'Tu Drive tiene datos y este celular está vacío. Toca '
              '"Traer datos del Drive".',
        );
        return;
      }
      final bytes = await _armarDatos();
      await drive.subir(bytes, pedir: pedir);
      final ahora = DateTime.now();
      final otraVez = _otraVez;
      await _Recuerdo.actualizar(
            (r) => r.copiar(ultimaSubida: ahora, cambiosSinSubir: otraVez),
      );
      state = EstadoNube(ultimaSubida: ahora, pendiente: _otraVez);
      if (_otraVez) _programar();
    } on SinPermisoDrive {
      state = state.copiar(
        subiendo: false,
        pendiente: true,
        sinPermiso: true,
        error: 'Toca "Guardar ahora" y dale Permitir.',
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

  /// Reemplaza los datos del celular por los que hay en el Drive.
  Future<bool> traer() async {
    final drive = ref.read(servicioDriveProvider);
    final archivo = await drive.buscar(pedir: true);
    if (archivo == null) return false;
    final bytes = await drive.bajar(archivo, pedir: true);
    final servicio = ref.read(servicioRespaldoProvider);
    await servicio.restaurar(await servicio.leer(bytes));
    await ref.read(cuentaProvider.notifier).reabrirSesion();
    // Lo que se acaba de traer ya está en el Drive.
    _reloj?.cancel();
    await _Recuerdo.actualizar(
          (r) => r.copiar(ultimaSubida: archivo.modificado, cambiosSinSubir: false),
    );
    state = EstadoNube(ultimaSubida: archivo.modificado);
    return true;
  }

  /// Todas las tablas, en el mismo formato de los respaldos.
  Future<List<int>> _armarDatos() async {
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
      ),
    );
  }
}

final nubeProvider = NotifierProvider<NubeNotifier, EstadoNube>(
  NubeNotifier.new,
);