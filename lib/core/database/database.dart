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
    PagosCompra,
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

  /// En el celular es el archivo db_70zo.sqlite de siempre. En el
  /// navegador, la misma base de datos SQLite corre dentro de la página
  /// (sqlite3.wasm) y se guarda en el almacenamiento del navegador;
  /// drift_worker.js la comparte entre pestañas abiertas.
  static QueryExecutor _abrirConexion() => driftDatabase(
        name: 'db_70zo',
        web: DriftWebOptions(
          sqlite3Wasm: Uri.parse('sqlite3.wasm'),
          driftWorker: Uri.parse('drift_worker.js'),
        ),
      );

  /// Historial de versiones:
  /// 1 - Módulo 1 (Núcleo): configuración, métodos de pago y bitácora.
  /// 2 - Módulo 2 (Acceso): usuarios.
  /// 3 - Módulo 3 (Productos): categorías, productos y movimientos.
  /// 4 - Módulo 4 (Compras): proveedores, compras y sus líneas.
  /// 5 - Módulo 5 (Salidas): cortesías, roturas, consumo y vencidos.
  /// 6 - Módulo 6 (Cierre): cierres de la noche, sus líneas y recaudos.
  /// 7 - Módulo 10 (Sincronización): estado de sincronización del celular.
  /// 8 - Pagos de las compras: contado, fiado y abonos.
  /// 9 - La noche va de 4:00 p. m. a 4:00 p. m. (hora de corte 16).
  /// 10 - Mueve a la noche correcta lo registrado con el corte viejo.
  @override
  int get schemaVersion => 10;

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
      if (desde < 8) {
        await migrador.createTable(pagosCompra);
      }
      await ajustarDatos(desde);
    },
    beforeOpen: (detalles) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await _asegurarCodigoBarras();
    },
  );

  /// Columnas del código de barras y de la foto de cada producto. Se
  /// agregan aquí (y no con una versión nueva del esquema) para que los
  /// equipos con la app anterior sigan sincronizando: para ellos esas
  /// columnas no existen y las ignoran.
  Future<void> _asegurarCodigoBarras() async {
    final columnas =
        await customSelect('PRAGMA table_info(productos)').get();
    if (columnas.isEmpty) return;
    bool tiene(String nombre) => columnas.any((c) => c.data['name'] == nombre);
    if (!tiene('codigo_barras')) {
      await customStatement(
        'ALTER TABLE productos ADD COLUMN codigo_barras TEXT',
      );
    }
    // Foto pequeña del producto (PNG en base64), opcional.
    if (!tiene('foto')) {
      await customStatement('ALTER TABLE productos ADD COLUMN foto TEXT');
    }
    // Metas de venta por noche y por mes (en pesos), opcionales.
    final deConfiguracion =
        await customSelect('PRAGMA table_info(configuraciones)').get();
    if (deConfiguracion.isEmpty) return;
    bool configuracionTiene(String nombre) =>
        deConfiguracion.any((c) => c.data['name'] == nombre);
    for (final meta in ['meta_noche', 'meta_mes']) {
      if (!configuracionTiene(meta)) {
        await customStatement(
          'ALTER TABLE configuraciones ADD COLUMN $meta INTEGER',
        );
      }
    }
  }

  /// Arreglos de datos al pasar de una versión vieja a la actual. Se usa
  /// al actualizar la app y al restaurar un respaldo viejo. Se puede
  /// ejecutar más de una vez sin dañar nada.
  Future<void> ajustarDatos(int desde) async {
    if (desde < 8) {
      // Las compras que ya existían se dan por pagadas.
      await customStatement(
        "INSERT INTO pagos_compra (id, creado_en, actualizado_en, "
            "pendiente_sync, compra_id, valor, fecha, usuario_id, nota) "
            "SELECT 'pago-' || c.id, c.creado_en, c.creado_en, 1, c.id, c.total, "
            "c.fecha, c.usuario_id, 'Pagada antes de registrar pagos' "
            "FROM compras c WHERE c.tipo = 'compra' AND c.eliminado_en IS NULL "
            "AND NOT EXISTS (SELECT 1 FROM pagos_compra p "
            "WHERE p.compra_id = c.id)",
      );
    }
    if (desde < 10) {
      // La noche empieza cuando abre la discoteca (4:00 p. m.).
      await customStatement(
        'UPDATE configuraciones SET hora_corte_jornada = 16, '
            'pendiente_sync = 1',
      );
      await _corregirNochesViejas();
    }
  }

  /// Con el corte viejo (6:00 a. m.), lo registrado entre las 6:00 a. m. y
  /// las 4:00 p. m. quedaba en la noche de ese mismo día. Con el corte de
  /// las 4:00 p. m. pertenece a la noche anterior. Solo se mueve lo que
  /// quedó así; lo que ya está bien no se toca.
  Future<void> _corregirNochesViejas() async {
    DateTime? nochePorCorregir(DateTime fecha, DateTime jornada) {
      if (fecha.hour < 6 || fecha.hour >= 16) return null;
      final dia = DateTime(fecha.year, fecha.month, fecha.day);
      if (jornada != dia) return null;
      return DateTime(dia.year, dia.month, dia.day - 1);
    }

    final ahora = DateTime.now();

    // Cierres: nunca dos cierres vigentes de la misma noche.
    final todosCierres = await select(cierres).get();
    final idsCierres = {for (final c in todosCierres) c.id};
    final ocupadas = {
      for (final c in todosCierres)
        if (!c.anulado && c.eliminadoEn == null) c.jornada,
    };
    final cierresMovidos = <String, DateTime>{};
    for (final c in todosCierres) {
      final nueva = nochePorCorregir(c.fecha, c.jornada);
      if (nueva == null) continue;
      final vigente = !c.anulado && c.eliminadoEn == null;
      if (vigente) {
        if (ocupadas.contains(nueva)) continue;
        ocupadas
          ..remove(c.jornada)
          ..add(nueva);
      }
      await (update(cierres)..where((t) => t.id.equals(c.id))).write(
        CierresCompanion(
          jornada: Value(nueva),
          actualizadoEn: Value(ahora),
          pendienteSync: const Value(true),
        ),
      );
      cierresMovidos[c.id] = nueva;
    }

    // Movimientos: los de un cierre siguen a su cierre.
    for (final m in await select(movimientos).get()) {
      final referencia = m.referenciaId;
      final DateTime? nueva;
      if (referencia != null && idsCierres.contains(referencia)) {
        nueva = cierresMovidos[referencia];
      } else {
        nueva = nochePorCorregir(m.fecha, m.jornada);
      }
      if (nueva == null || nueva == m.jornada) continue;
      await (update(movimientos)..where((t) => t.id.equals(m.id))).write(
        MovimientosCompanion(
          jornada: Value(nueva),
          actualizadoEn: Value(ahora),
          pendienteSync: const Value(true),
        ),
      );
    }

    for (final c in await select(compras).get()) {
      final nueva = nochePorCorregir(c.fecha, c.jornada);
      if (nueva == null) continue;
      await (update(compras)..where((t) => t.id.equals(c.id))).write(
        ComprasCompanion(
          jornada: Value(nueva),
          actualizadoEn: Value(ahora),
          pendienteSync: const Value(true),
        ),
      );
    }

    for (final s in await select(salidas).get()) {
      final nueva = nochePorCorregir(s.fecha, s.jornada);
      if (nueva == null) continue;
      await (update(salidas)..where((t) => t.id.equals(s.id))).write(
        SalidasCompanion(
          jornada: Value(nueva),
          actualizadoEn: Value(ahora),
          pendienteSync: const Value(true),
        ),
      );
    }
  }

  /// Datos con los que arranca la app la primera vez.
  Future<void> _sembrarDatosIniciales() async {
    await into(configuraciones).insert(
      ConfiguracionesCompanion.insert(
        id: const Value(idConfiguracion),
        horaCorteJornada: const Value(16),
      ),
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
