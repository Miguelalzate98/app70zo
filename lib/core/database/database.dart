import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

// El código generado (database.g.dart) usa nuevoId() de este archivo.
import 'ids.dart';
import 'tablas.dart';

part 'database.g.dart';

/// Base de datos local de 70zo. Funciona sin internet.
///
/// El archivo database.g.dart se genera con:
///   dart run build_runner build --delete-conflicting-outputs
@DriftDatabase(
  tables: [Configuraciones, MetodosPago, Usuarios, RegistrosBitacora],
)
class AppDatabase extends _$AppDatabase {
  /// Sin parámetros abre la base de datos del dispositivo. En pruebas se
  /// puede pasar una base de datos en memoria.
  AppDatabase([QueryExecutor? ejecutor])
      : super(ejecutor ?? _abrirConexion());

  static QueryExecutor _abrirConexion() => driftDatabase(name: 'db_70zo');

  @override
  /// Historial de versiones:
  /// 1 - Módulo 1 (Núcleo): configuración, métodos de pago y bitácora.
  /// 2 - Módulo 2 (Acceso): usuarios.
  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (migrador) async {
          await migrador.createAll();
          await _sembrarDatosIniciales();
        },
        onUpgrade: (migrador, desde, hasta) async {
          if (desde < 2) {
            await migrador.createTable(usuarios);
          }
        },
        beforeOpen: (detalles) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  /// Datos con los que arranca la app la primera vez.
  Future<void> _sembrarDatosIniciales() async {
    await into(configuraciones).insert(
      ConfiguracionesCompanion.insert(id: const Value(idConfiguracion)),
    );

    const metodos = ['Efectivo', 'Tarjeta', 'Nequi', 'Transferencia'];
    for (var i = 0; i < metodos.length; i++) {
      await into(metodosPago).insert(
        MetodosPagoCompanion.insert(nombre: metodos[i], orden: Value(i)),
      );
    }

    await into(registrosBitacora).insert(
      RegistrosBitacoraCompanion.insert(
        entidad: 'sistema',
        accion: 'crear',
        descripcion: 'Se creó la base de datos de 70zo con los ajustes iniciales',
      ),
    );
  }
}
