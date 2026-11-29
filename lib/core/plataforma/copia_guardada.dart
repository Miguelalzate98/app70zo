/// Una copia guardada en el dispositivo (sin su contenido).
class CopiaGuardada {
  const CopiaGuardada({
    required this.nombre,
    required this.fecha,
    required this.bytes,
  });

  /// Nombre de la copia, por ejemplo "respaldo_2026-10-26_2350.70zo".
  final String nombre;

  /// Cuándo se guardó.
  final DateTime fecha;

  /// Tamaño en bytes.
  final int bytes;
}
