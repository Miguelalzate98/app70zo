import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// Genera un identificador único (UUID v4).
///
/// Se usa en lugar de números consecutivos para que varios dispositivos
/// puedan crear registros sin chocar cuando llegue la sincronización
/// (módulo 12).
String nuevoId() => _uuid.v4();

/// Identificador fijo de la única fila de configuración de la discoteca.
const idConfiguracion = 'principal';
