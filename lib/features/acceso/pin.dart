import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Cantidad de números del PIN.
const largoPin = 4;

/// Intentos fallidos seguidos antes de bloquear el ingreso un rato.
const intentosAntesDeBloquear = 5;

/// Tiempo de bloqueo después de [intentosAntesDeBloquear] fallos.
const duracionBloqueo = Duration(seconds: 30);

final _soloNumeros = RegExp(r'^\d+$');
final _todosIguales = RegExp(r'^(\d)\1+$');

/// Devuelve el problema del PIN, o null si es válido.
String? validarPin(String pin) {
  if (pin.length != largoPin || !_soloNumeros.hasMatch(pin)) {
    return 'El PIN debe tener $largoPin números.';
  }
  if (_todosIguales.hasMatch(pin)) {
    return 'El PIN no puede tener todos los números iguales.';
  }
  if ('0123456789'.contains(pin) || '9876543210'.contains(pin)) {
    return 'El PIN no puede ser una secuencia como 1234.';
  }
  return null;
}

/// Valor aleatorio que se mezcla con el PIN antes de calcular su huella.
/// Así dos personas con el mismo PIN tienen huellas distintas.
String generarSal() {
  final aleatorio = Random.secure();
  final bytes = List<int>.generate(16, (_) => aleatorio.nextInt(256));
  return base64UrlEncode(bytes);
}

/// Huella (SHA-256) del PIN con su sal. Es lo único que se guarda.
String hashPin(String pin, String sal) {
  return sha256.convert(utf8.encode('$sal:$pin')).toString();
}

bool verificarPin(String pin, {required String sal, required String hash}) {
  return hashPin(pin, sal) == hash;
}
