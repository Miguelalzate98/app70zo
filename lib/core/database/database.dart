import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

// El código generado (database.g.dart) usa nuevoId() de este archivo.
import 'ids.dart';
import 'tablas.dart';

part 'database.g.dart';

/// Categorías con las que arranca la app. Se pueden cambiar después.
const categoriasIniciales = [
  'Aguardiente',
  'Ron',
  'Whisky',
  'Tequila',
  'Vodka',
  'Ginebra',
  'Cerveza',
  'Vino y espumosos',
  'Gaseosas y mezcladores',
  'Agua',
  'Energizantes',
  'Otros',
];

/// Base de datos local de 70zo. Funciona sin internet.
///
/// El archivo database.g.dart se genera con:
///   dart run build_runner build --delete-conflicting-outputs
@DriftDatabase(
  tables: [
    Configuraciones,
    MetodosPago,
    Usuarios,
    Categorias,
    Productos,
    Movimientos,
    Proveedores,
    Compras,
    LineasCompra,
    Salidas,
    Cierres,
    LineasCierre,
    RecaudosCierre,
    RegistrosBitacora,
    EstadosSync,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Sin parámetros abre la base de datos del dispositivo. En pruebas se
  /// puede pasar una base de datos en memoria.
  AppDatabase([QueryExecutor? ejecutor])
      : super(ejecutor ?? _abrirConexion());

  static QueryExecutor _abrirConexion() => driftDatabase(name: 'db_70zo');

  /// Historial de versiones:
  /// 1 - Módulo 1 (Núcleo): configuración, métodos de pago y bitácora.
  /// 2 - Módulo 2 (Acceso): usuarios.
  /// 3 - Módulo 3 (Productos): categorías, productos y movimientos.
  /// 4 - Módulo 4 (Compras): proveedores, compras y sus líneas.
  /// 5 - Módulo 5 (Salidas): cortesías, roturas, consumo y vencidos.
  /// 6 - Módulo 6 (Cierre): cierres de la noche, sus líneas y recaudos.
  /// 7 - Módulo 10 (Sincronización): estado de sincronización del celular.
  @override
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (migrador) async {
          await migrador.createAll();
          await _sembrarDatosIniciales();
          await _sembrarCategorias();
        },
        onUpgrade: (migrador, desde, hasta) async {
          if (desde < 2) {
            await migrador.createTable(usuarios);
          }
          if (desde < 3) {
            await migrador.createTable(categorias);
            await migrador.createTable(productos);
            await migrador.createTable(movimientos);
            await _sembrarCategorias();
          }
          if (desde < 4) {
            await migrador.createTable(proveedores);
            await migrador.createTable(compras);
            await migrador.createTable(lineasCompra);
          }
          if (desde < 5) {
            await migrador.createTable(salidas);
          }
          if (desde < 6) {
            await migrador.createTable(cierres);
            await migrador.createTable(lineasCierre);
            await migrador.createTable(recaudosCierre);
          }
          if (desde < 7) {
            await migrador.createTable(estadosSync);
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

  Future<void> _sembrarCategorias() async {
    for (var i = 0; i < categoriasIniciales.length; i++) {
      await into(categorias).insert(
        CategoriasCompanion.insert(
          nombre: categoriasIniciales[i],
          orden: Value(i),
        ),
      );
    }
  }
}
