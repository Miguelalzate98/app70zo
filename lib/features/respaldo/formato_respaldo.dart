/// Formato del archivo de respaldo (sin base de datos, fácil de probar).
///
/// Es un JSON comprimido con gzip:
/// { "app": "70zo", "formato": 1, "esquema": 7, "creado": "...",
///   "discoteca": "...", "tablas": { "productos": [ {...}, ... ], ... } }
library;

import 'dart:convert';

import '../../core/errores.dart';
import '../../core/logo_app.dart';
import '../../core/plataforma/comprimir.dart';

const formatoRespaldo = 1;
const extensionRespaldo = '70zo';

class Respaldo {
  const Respaldo({
    required this.creado,
    required this.esquema,
    required this.discoteca,
    required this.tablas,
    this.generacion,
    this.logo,
  });

  final DateTime creado;

  /// Versión de la base de datos con la que se hizo.
  final int esquema;
  final String discoteca;

  /// Tabla -> filas tal como están en la base de datos del dispositivo.
  final Map<String, List<Map<String, dynamic>>> tablas;

  /// Marca de "esta línea de datos". Cambia cuando se restaura un
  /// respaldo: así los otros dispositivos saben que deben reemplazar sus
  /// datos en vez de juntarlos. Los respaldos viejos no la tienen.
  final String? generacion;

  /// El logo elegido en Ajustes (null si nunca se cambió o si el respaldo
  /// es de antes de poder cambiarlo).
  final LogoGuardado? logo;

  int filas(String tabla) => tablas[tabla]?.length ?? 0;

  int get registros => tablas.values.fold(0, (s, filas) => s + filas.length);
}

List<int> codificarRespaldo(Respaldo respaldo) {
  final json = jsonEncode({
    'app': '70zo',
    'formato': formatoRespaldo,
    'esquema': respaldo.esquema,
    'creado': respaldo.creado.toIso8601String(),
    'discoteca': respaldo.discoteca,
    'tablas': respaldo.tablas,
    if (respaldo.generacion != null) 'generacion': respaldo.generacion,
    if (respaldo.logo != null) 'logo': respaldo.logo!.aJson(),
  });
  return comprimirGzip(utf8.encode(json));
}

/// Lee un archivo de respaldo. Acepta el archivo comprimido o el JSON sin
/// comprimir. Lanza [ErrorValidacion] si no es un respaldo de 70zo o si
/// es de una versión más nueva que la app.
Respaldo decodificarRespaldo(List<int> bytes, {required int esquemaApp}) {
  final Object? datos;
  try {
    final comprimido = bytes.length > 2 && bytes[0] == 0x1f && bytes[1] == 0x8b;
    final texto = utf8.decode(comprimido ? descomprimirGzip(bytes) : bytes);
    datos = jsonDecode(texto);
  } catch (_) {
    throw const ErrorValidacion('El archivo no es un respaldo de 70zo.');
  }

  if (datos is! Map<String, dynamic> || datos['app'] != '70zo') {
    throw const ErrorValidacion('El archivo no es un respaldo de 70zo.');
  }
  final formato = datos['formato'];
  final esquema = datos['esquema'];
  final tablas = datos['tablas'];
  if (formato is! int || esquema is! int || tablas is! Map<String, dynamic>) {
    throw const ErrorValidacion('El respaldo está incompleto o dañado.');
  }
  if (formato > formatoRespaldo || esquema > esquemaApp) {
    throw const ErrorValidacion(
      'Este respaldo es de una versión más nueva de 70zo. Actualiza la app '
      'antes de restaurarlo.',
    );
  }

  return Respaldo(
    creado: DateTime.tryParse('${datos['creado']}') ?? DateTime(2000),
    esquema: esquema,
    discoteca: '${datos['discoteca'] ?? ''}',
    generacion: datos['generacion'] is String
        ? datos['generacion'] as String
        : null,
    logo: LogoGuardado.desdeJson(datos['logo']),
    tablas: {
      for (final entrada in tablas.entries)
        entrada.key: [
          for (final fila in entrada.value as List<dynamic>)
            Map<String, dynamic>.from(fila as Map),
        ],
    },
  );
}

/// "respaldo_2026-10-26_2350.70zo", "..._auto.70zo" si es automático o
/// "..._antes.70zo" si se guardó justo antes de restaurar otro respaldo.
String nombreArchivoRespaldo(
  DateTime fecha, {
  required bool automatico,
  bool antesDeRestaurar = false,
}) {
  String dos(int n) => n.toString().padLeft(2, '0');
  final base = 'respaldo_${fecha.year}-${dos(fecha.month)}-${dos(fecha.day)}_'
      '${dos(fecha.hour)}${dos(fecha.minute)}';
  final marca = automatico
      ? '_auto'
      : antesDeRestaurar
          ? '_antes'
          : '';
  return '$base$marca.$extensionRespaldo';
}

bool esRespaldoAutomatico(String nombre) =>
    nombre.endsWith('_auto.$extensionRespaldo');

/// Copia que se guardó sola antes de restaurar otro respaldo.
bool esRespaldoAntesDeRestaurar(String nombre) =>
    nombre.endsWith('_antes.$extensionRespaldo');
