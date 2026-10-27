/// Error de datos que el usuario puede corregir (nombre vacío, repetido...).
/// El mensaje se muestra tal cual en pantalla.
class ErrorValidacion implements Exception {
  const ErrorValidacion(this.mensaje);

  final String mensaje;

  @override
  String toString() => mensaje;
}
