import 'package:drift/drift.dart';

import 'ids.dart';

/// Columnas que llevan todas las tablas de 70zo.
///
/// Dejan la base de datos lista para sincronizar más adelante:
/// - [id]: UUID, nunca un número consecutivo.
/// - [creadoEn] y [actualizadoEn]: para saber qué cambió y cuándo.
/// - [eliminadoEn]: borrado lógico; los registros no se borran de verdad.
/// - [pendienteSync]: marca lo que aún no se ha subido a la nube.
mixin ColumnasSync on Table {
  TextColumn get id => text().clientDefault(nuevoId)();
  DateTimeColumn get creadoEn => dateTime().clientDefault(DateTime.now)();
  DateTimeColumn get actualizadoEn => dateTime().clientDefault(DateTime.now)();
  DateTimeColumn get eliminadoEn => dateTime().nullable()();
  BoolColumn get pendienteSync => boolean().withDefault(const Constant(true))();
}

/// Ajustes generales de la discoteca. Siempre hay una sola fila.
@DataClassName('Configuracion')
class Configuraciones extends Table with ColumnasSync {
  TextColumn get nombreDiscoteca =>
      text().withDefault(const Constant('Mi discoteca'))();

  /// Hora (0 a 12) en que termina una jornada. Con 6, lo que ocurra
  /// antes de las 6:00 a. m. cuenta para la noche anterior.
  IntColumn get horaCorteJornada =>
      integer().withDefault(const Constant(6))();

  TextColumn get moneda => text().withDefault(const Constant('COP'))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Formas en que se recauda el dinero de la noche (efectivo, tarjeta...).
@DataClassName('MetodoPago')
class MetodosPago extends Table with ColumnasSync {
  TextColumn get nombre => text()();
  BoolColumn get activo => boolean().withDefault(const Constant(true))();
  IntColumn get orden => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Personas que usan la app. Cada una entra con su propio PIN.
@DataClassName('Usuario')
class Usuarios extends Table with ColumnasSync {
  TextColumn get nombre => text()();

  /// 'admin' o 'empleado' (ver Rol en features/acceso/rol.dart).
  TextColumn get rol => text()();

  /// El PIN nunca se guarda tal cual: solo su huella (hash) con una sal.
  TextColumn get pinHash => text()();
  TextColumn get pinSal => text()();

  BoolColumn get activo => boolean().withDefault(const Constant(true))();
  DateTimeColumn get ultimoIngreso => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Bitácora: registro de cada acción hecha en la app.
@DataClassName('RegistroBitacora')
class RegistrosBitacora extends Table with ColumnasSync {
  DateTimeColumn get fecha => dateTime().clientDefault(DateTime.now)();

  /// Quién hizo la acción. Se llena desde el módulo 2 (Acceso).
  TextColumn get usuarioId => text().nullable()();

  /// Qué tipo de cosa se tocó: 'configuracion', 'metodo_pago', 'sistema'...
  TextColumn get entidad => text()();
  TextColumn get entidadId => text().nullable()();

  /// 'crear', 'actualizar', 'activar', 'desactivar'...
  TextColumn get accion => text()();

  /// Frase legible para mostrar en pantalla.
  TextColumn get descripcion => text()();

  /// Datos del cambio en JSON (valor anterior y nuevo, por ejemplo).
  TextColumn get detalle => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
