// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $ConfiguracionesTable extends Configuraciones
    with TableInfo<$ConfiguracionesTable, Configuracion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConfiguracionesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nuevoId,
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> creadoEn = GeneratedColumn<DateTime>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta(
    'actualizadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> actualizadoEn =
      GeneratedColumn<DateTime>(
        'actualizado_en',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
        clientDefault: DateTime.now,
      );
  static const VerificationMeta _eliminadoEnMeta = const VerificationMeta(
    'eliminadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> eliminadoEn = GeneratedColumn<DateTime>(
    'eliminado_en',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pendienteSyncMeta = const VerificationMeta(
    'pendienteSync',
  );
  @override
  late final GeneratedColumn<bool> pendienteSync = GeneratedColumn<bool>(
    'pendiente_sync',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pendiente_sync" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _nombreDiscotecaMeta = const VerificationMeta(
    'nombreDiscoteca',
  );
  @override
  late final GeneratedColumn<String> nombreDiscoteca = GeneratedColumn<String>(
    'nombre_discoteca',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Mi discoteca'),
  );
  static const VerificationMeta _horaCorteJornadaMeta = const VerificationMeta(
    'horaCorteJornada',
  );
  @override
  late final GeneratedColumn<int> horaCorteJornada = GeneratedColumn<int>(
    'hora_corte_jornada',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(6),
  );
  static const VerificationMeta _monedaMeta = const VerificationMeta('moneda');
  @override
  late final GeneratedColumn<String> moneda = GeneratedColumn<String>(
    'moneda',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('COP'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    pendienteSync,
    nombreDiscoteca,
    horaCorteJornada,
    moneda,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'configuraciones';
  @override
  VerificationContext validateIntegrity(
    Insertable<Configuracion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(
          data['actualizado_en']!,
          _actualizadoEnMeta,
        ),
      );
    }
    if (data.containsKey('eliminado_en')) {
      context.handle(
        _eliminadoEnMeta,
        eliminadoEn.isAcceptableOrUnknown(
          data['eliminado_en']!,
          _eliminadoEnMeta,
        ),
      );
    }
    if (data.containsKey('pendiente_sync')) {
      context.handle(
        _pendienteSyncMeta,
        pendienteSync.isAcceptableOrUnknown(
          data['pendiente_sync']!,
          _pendienteSyncMeta,
        ),
      );
    }
    if (data.containsKey('nombre_discoteca')) {
      context.handle(
        _nombreDiscotecaMeta,
        nombreDiscoteca.isAcceptableOrUnknown(
          data['nombre_discoteca']!,
          _nombreDiscotecaMeta,
        ),
      );
    }
    if (data.containsKey('hora_corte_jornada')) {
      context.handle(
        _horaCorteJornadaMeta,
        horaCorteJornada.isAcceptableOrUnknown(
          data['hora_corte_jornada']!,
          _horaCorteJornadaMeta,
        ),
      );
    }
    if (data.containsKey('moneda')) {
      context.handle(
        _monedaMeta,
        moneda.isAcceptableOrUnknown(data['moneda']!, _monedaMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Configuracion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Configuracion(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado_en'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}actualizado_en'],
      )!,
      eliminadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}eliminado_en'],
      ),
      pendienteSync: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pendiente_sync'],
      )!,
      nombreDiscoteca: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre_discoteca'],
      )!,
      horaCorteJornada: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hora_corte_jornada'],
      )!,
      moneda: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}moneda'],
      )!,
    );
  }

  @override
  $ConfiguracionesTable createAlias(String alias) {
    return $ConfiguracionesTable(attachedDatabase, alias);
  }
}

class Configuracion extends DataClass implements Insertable<Configuracion> {
  final String id;
  final DateTime creadoEn;
  final DateTime actualizadoEn;
  final DateTime? eliminadoEn;
  final bool pendienteSync;
  final String nombreDiscoteca;

  /// Hora (0 a 12) en que termina una jornada. Con 6, lo que ocurra
  /// antes de las 6:00 a. m. cuenta para la noche anterior.
  final int horaCorteJornada;
  final String moneda;
  const Configuracion({
    required this.id,
    required this.creadoEn,
    required this.actualizadoEn,
    this.eliminadoEn,
    required this.pendienteSync,
    required this.nombreDiscoteca,
    required this.horaCorteJornada,
    required this.moneda,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['creado_en'] = Variable<DateTime>(creadoEn);
    map['actualizado_en'] = Variable<DateTime>(actualizadoEn);
    if (!nullToAbsent || eliminadoEn != null) {
      map['eliminado_en'] = Variable<DateTime>(eliminadoEn);
    }
    map['pendiente_sync'] = Variable<bool>(pendienteSync);
    map['nombre_discoteca'] = Variable<String>(nombreDiscoteca);
    map['hora_corte_jornada'] = Variable<int>(horaCorteJornada);
    map['moneda'] = Variable<String>(moneda);
    return map;
  }

  ConfiguracionesCompanion toCompanion(bool nullToAbsent) {
    return ConfiguracionesCompanion(
      id: Value(id),
      creadoEn: Value(creadoEn),
      actualizadoEn: Value(actualizadoEn),
      eliminadoEn: eliminadoEn == null && nullToAbsent
          ? const Value.absent()
          : Value(eliminadoEn),
      pendienteSync: Value(pendienteSync),
      nombreDiscoteca: Value(nombreDiscoteca),
      horaCorteJornada: Value(horaCorteJornada),
      moneda: Value(moneda),
    );
  }

  factory Configuracion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Configuracion(
      id: serializer.fromJson<String>(json['id']),
      creadoEn: serializer.fromJson<DateTime>(json['creadoEn']),
      actualizadoEn: serializer.fromJson<DateTime>(json['actualizadoEn']),
      eliminadoEn: serializer.fromJson<DateTime?>(json['eliminadoEn']),
      pendienteSync: serializer.fromJson<bool>(json['pendienteSync']),
      nombreDiscoteca: serializer.fromJson<String>(json['nombreDiscoteca']),
      horaCorteJornada: serializer.fromJson<int>(json['horaCorteJornada']),
      moneda: serializer.fromJson<String>(json['moneda']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'creadoEn': serializer.toJson<DateTime>(creadoEn),
      'actualizadoEn': serializer.toJson<DateTime>(actualizadoEn),
      'eliminadoEn': serializer.toJson<DateTime?>(eliminadoEn),
      'pendienteSync': serializer.toJson<bool>(pendienteSync),
      'nombreDiscoteca': serializer.toJson<String>(nombreDiscoteca),
      'horaCorteJornada': serializer.toJson<int>(horaCorteJornada),
      'moneda': serializer.toJson<String>(moneda),
    };
  }

  Configuracion copyWith({
    String? id,
    DateTime? creadoEn,
    DateTime? actualizadoEn,
    Value<DateTime?> eliminadoEn = const Value.absent(),
    bool? pendienteSync,
    String? nombreDiscoteca,
    int? horaCorteJornada,
    String? moneda,
  }) => Configuracion(
    id: id ?? this.id,
    creadoEn: creadoEn ?? this.creadoEn,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
    eliminadoEn: eliminadoEn.present ? eliminadoEn.value : this.eliminadoEn,
    pendienteSync: pendienteSync ?? this.pendienteSync,
    nombreDiscoteca: nombreDiscoteca ?? this.nombreDiscoteca,
    horaCorteJornada: horaCorteJornada ?? this.horaCorteJornada,
    moneda: moneda ?? this.moneda,
  );
  Configuracion copyWithCompanion(ConfiguracionesCompanion data) {
    return Configuracion(
      id: data.id.present ? data.id.value : this.id,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      actualizadoEn: data.actualizadoEn.present
          ? data.actualizadoEn.value
          : this.actualizadoEn,
      eliminadoEn: data.eliminadoEn.present
          ? data.eliminadoEn.value
          : this.eliminadoEn,
      pendienteSync: data.pendienteSync.present
          ? data.pendienteSync.value
          : this.pendienteSync,
      nombreDiscoteca: data.nombreDiscoteca.present
          ? data.nombreDiscoteca.value
          : this.nombreDiscoteca,
      horaCorteJornada: data.horaCorteJornada.present
          ? data.horaCorteJornada.value
          : this.horaCorteJornada,
      moneda: data.moneda.present ? data.moneda.value : this.moneda,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Configuracion(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('pendienteSync: $pendienteSync, ')
          ..write('nombreDiscoteca: $nombreDiscoteca, ')
          ..write('horaCorteJornada: $horaCorteJornada, ')
          ..write('moneda: $moneda')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    pendienteSync,
    nombreDiscoteca,
    horaCorteJornada,
    moneda,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Configuracion &&
          other.id == this.id &&
          other.creadoEn == this.creadoEn &&
          other.actualizadoEn == this.actualizadoEn &&
          other.eliminadoEn == this.eliminadoEn &&
          other.pendienteSync == this.pendienteSync &&
          other.nombreDiscoteca == this.nombreDiscoteca &&
          other.horaCorteJornada == this.horaCorteJornada &&
          other.moneda == this.moneda);
}

class ConfiguracionesCompanion extends UpdateCompanion<Configuracion> {
  final Value<String> id;
  final Value<DateTime> creadoEn;
  final Value<DateTime> actualizadoEn;
  final Value<DateTime?> eliminadoEn;
  final Value<bool> pendienteSync;
  final Value<String> nombreDiscoteca;
  final Value<int> horaCorteJornada;
  final Value<String> moneda;
  final Value<int> rowid;
  const ConfiguracionesCompanion({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.pendienteSync = const Value.absent(),
    this.nombreDiscoteca = const Value.absent(),
    this.horaCorteJornada = const Value.absent(),
    this.moneda = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ConfiguracionesCompanion.insert({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.pendienteSync = const Value.absent(),
    this.nombreDiscoteca = const Value.absent(),
    this.horaCorteJornada = const Value.absent(),
    this.moneda = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  static Insertable<Configuracion> custom({
    Expression<String>? id,
    Expression<DateTime>? creadoEn,
    Expression<DateTime>? actualizadoEn,
    Expression<DateTime>? eliminadoEn,
    Expression<bool>? pendienteSync,
    Expression<String>? nombreDiscoteca,
    Expression<int>? horaCorteJornada,
    Expression<String>? moneda,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (eliminadoEn != null) 'eliminado_en': eliminadoEn,
      if (pendienteSync != null) 'pendiente_sync': pendienteSync,
      if (nombreDiscoteca != null) 'nombre_discoteca': nombreDiscoteca,
      if (horaCorteJornada != null) 'hora_corte_jornada': horaCorteJornada,
      if (moneda != null) 'moneda': moneda,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ConfiguracionesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? creadoEn,
    Value<DateTime>? actualizadoEn,
    Value<DateTime?>? eliminadoEn,
    Value<bool>? pendienteSync,
    Value<String>? nombreDiscoteca,
    Value<int>? horaCorteJornada,
    Value<String>? moneda,
    Value<int>? rowid,
  }) {
    return ConfiguracionesCompanion(
      id: id ?? this.id,
      creadoEn: creadoEn ?? this.creadoEn,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      eliminadoEn: eliminadoEn ?? this.eliminadoEn,
      pendienteSync: pendienteSync ?? this.pendienteSync,
      nombreDiscoteca: nombreDiscoteca ?? this.nombreDiscoteca,
      horaCorteJornada: horaCorteJornada ?? this.horaCorteJornada,
      moneda: moneda ?? this.moneda,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<DateTime>(creadoEn.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<DateTime>(actualizadoEn.value);
    }
    if (eliminadoEn.present) {
      map['eliminado_en'] = Variable<DateTime>(eliminadoEn.value);
    }
    if (pendienteSync.present) {
      map['pendiente_sync'] = Variable<bool>(pendienteSync.value);
    }
    if (nombreDiscoteca.present) {
      map['nombre_discoteca'] = Variable<String>(nombreDiscoteca.value);
    }
    if (horaCorteJornada.present) {
      map['hora_corte_jornada'] = Variable<int>(horaCorteJornada.value);
    }
    if (moneda.present) {
      map['moneda'] = Variable<String>(moneda.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConfiguracionesCompanion(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('pendienteSync: $pendienteSync, ')
          ..write('nombreDiscoteca: $nombreDiscoteca, ')
          ..write('horaCorteJornada: $horaCorteJornada, ')
          ..write('moneda: $moneda, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MetodosPagoTable extends MetodosPago
    with TableInfo<$MetodosPagoTable, MetodoPago> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MetodosPagoTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nuevoId,
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> creadoEn = GeneratedColumn<DateTime>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta(
    'actualizadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> actualizadoEn =
      GeneratedColumn<DateTime>(
        'actualizado_en',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
        clientDefault: DateTime.now,
      );
  static const VerificationMeta _eliminadoEnMeta = const VerificationMeta(
    'eliminadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> eliminadoEn = GeneratedColumn<DateTime>(
    'eliminado_en',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pendienteSyncMeta = const VerificationMeta(
    'pendienteSync',
  );
  @override
  late final GeneratedColumn<bool> pendienteSync = GeneratedColumn<bool>(
    'pendiente_sync',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pendiente_sync" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activoMeta = const VerificationMeta('activo');
  @override
  late final GeneratedColumn<bool> activo = GeneratedColumn<bool>(
    'activo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("activo" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _ordenMeta = const VerificationMeta('orden');
  @override
  late final GeneratedColumn<int> orden = GeneratedColumn<int>(
    'orden',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    pendienteSync,
    nombre,
    activo,
    orden,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'metodos_pago';
  @override
  VerificationContext validateIntegrity(
    Insertable<MetodoPago> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(
          data['actualizado_en']!,
          _actualizadoEnMeta,
        ),
      );
    }
    if (data.containsKey('eliminado_en')) {
      context.handle(
        _eliminadoEnMeta,
        eliminadoEn.isAcceptableOrUnknown(
          data['eliminado_en']!,
          _eliminadoEnMeta,
        ),
      );
    }
    if (data.containsKey('pendiente_sync')) {
      context.handle(
        _pendienteSyncMeta,
        pendienteSync.isAcceptableOrUnknown(
          data['pendiente_sync']!,
          _pendienteSyncMeta,
        ),
      );
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('activo')) {
      context.handle(
        _activoMeta,
        activo.isAcceptableOrUnknown(data['activo']!, _activoMeta),
      );
    }
    if (data.containsKey('orden')) {
      context.handle(
        _ordenMeta,
        orden.isAcceptableOrUnknown(data['orden']!, _ordenMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MetodoPago map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MetodoPago(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado_en'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}actualizado_en'],
      )!,
      eliminadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}eliminado_en'],
      ),
      pendienteSync: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pendiente_sync'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      activo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}activo'],
      )!,
      orden: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}orden'],
      )!,
    );
  }

  @override
  $MetodosPagoTable createAlias(String alias) {
    return $MetodosPagoTable(attachedDatabase, alias);
  }
}

class MetodoPago extends DataClass implements Insertable<MetodoPago> {
  final String id;
  final DateTime creadoEn;
  final DateTime actualizadoEn;
  final DateTime? eliminadoEn;
  final bool pendienteSync;
  final String nombre;
  final bool activo;
  final int orden;
  const MetodoPago({
    required this.id,
    required this.creadoEn,
    required this.actualizadoEn,
    this.eliminadoEn,
    required this.pendienteSync,
    required this.nombre,
    required this.activo,
    required this.orden,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['creado_en'] = Variable<DateTime>(creadoEn);
    map['actualizado_en'] = Variable<DateTime>(actualizadoEn);
    if (!nullToAbsent || eliminadoEn != null) {
      map['eliminado_en'] = Variable<DateTime>(eliminadoEn);
    }
    map['pendiente_sync'] = Variable<bool>(pendienteSync);
    map['nombre'] = Variable<String>(nombre);
    map['activo'] = Variable<bool>(activo);
    map['orden'] = Variable<int>(orden);
    return map;
  }

  MetodosPagoCompanion toCompanion(bool nullToAbsent) {
    return MetodosPagoCompanion(
      id: Value(id),
      creadoEn: Value(creadoEn),
      actualizadoEn: Value(actualizadoEn),
      eliminadoEn: eliminadoEn == null && nullToAbsent
          ? const Value.absent()
          : Value(eliminadoEn),
      pendienteSync: Value(pendienteSync),
      nombre: Value(nombre),
      activo: Value(activo),
      orden: Value(orden),
    );
  }

  factory MetodoPago.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MetodoPago(
      id: serializer.fromJson<String>(json['id']),
      creadoEn: serializer.fromJson<DateTime>(json['creadoEn']),
      actualizadoEn: serializer.fromJson<DateTime>(json['actualizadoEn']),
      eliminadoEn: serializer.fromJson<DateTime?>(json['eliminadoEn']),
      pendienteSync: serializer.fromJson<bool>(json['pendienteSync']),
      nombre: serializer.fromJson<String>(json['nombre']),
      activo: serializer.fromJson<bool>(json['activo']),
      orden: serializer.fromJson<int>(json['orden']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'creadoEn': serializer.toJson<DateTime>(creadoEn),
      'actualizadoEn': serializer.toJson<DateTime>(actualizadoEn),
      'eliminadoEn': serializer.toJson<DateTime?>(eliminadoEn),
      'pendienteSync': serializer.toJson<bool>(pendienteSync),
      'nombre': serializer.toJson<String>(nombre),
      'activo': serializer.toJson<bool>(activo),
      'orden': serializer.toJson<int>(orden),
    };
  }

  MetodoPago copyWith({
    String? id,
    DateTime? creadoEn,
    DateTime? actualizadoEn,
    Value<DateTime?> eliminadoEn = const Value.absent(),
    bool? pendienteSync,
    String? nombre,
    bool? activo,
    int? orden,
  }) => MetodoPago(
    id: id ?? this.id,
    creadoEn: creadoEn ?? this.creadoEn,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
    eliminadoEn: eliminadoEn.present ? eliminadoEn.value : this.eliminadoEn,
    pendienteSync: pendienteSync ?? this.pendienteSync,
    nombre: nombre ?? this.nombre,
    activo: activo ?? this.activo,
    orden: orden ?? this.orden,
  );
  MetodoPago copyWithCompanion(MetodosPagoCompanion data) {
    return MetodoPago(
      id: data.id.present ? data.id.value : this.id,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      actualizadoEn: data.actualizadoEn.present
          ? data.actualizadoEn.value
          : this.actualizadoEn,
      eliminadoEn: data.eliminadoEn.present
          ? data.eliminadoEn.value
          : this.eliminadoEn,
      pendienteSync: data.pendienteSync.present
          ? data.pendienteSync.value
          : this.pendienteSync,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      activo: data.activo.present ? data.activo.value : this.activo,
      orden: data.orden.present ? data.orden.value : this.orden,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MetodoPago(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('pendienteSync: $pendienteSync, ')
          ..write('nombre: $nombre, ')
          ..write('activo: $activo, ')
          ..write('orden: $orden')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    pendienteSync,
    nombre,
    activo,
    orden,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MetodoPago &&
          other.id == this.id &&
          other.creadoEn == this.creadoEn &&
          other.actualizadoEn == this.actualizadoEn &&
          other.eliminadoEn == this.eliminadoEn &&
          other.pendienteSync == this.pendienteSync &&
          other.nombre == this.nombre &&
          other.activo == this.activo &&
          other.orden == this.orden);
}

class MetodosPagoCompanion extends UpdateCompanion<MetodoPago> {
  final Value<String> id;
  final Value<DateTime> creadoEn;
  final Value<DateTime> actualizadoEn;
  final Value<DateTime?> eliminadoEn;
  final Value<bool> pendienteSync;
  final Value<String> nombre;
  final Value<bool> activo;
  final Value<int> orden;
  final Value<int> rowid;
  const MetodosPagoCompanion({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.pendienteSync = const Value.absent(),
    this.nombre = const Value.absent(),
    this.activo = const Value.absent(),
    this.orden = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MetodosPagoCompanion.insert({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.pendienteSync = const Value.absent(),
    required String nombre,
    this.activo = const Value.absent(),
    this.orden = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : nombre = Value(nombre);
  static Insertable<MetodoPago> custom({
    Expression<String>? id,
    Expression<DateTime>? creadoEn,
    Expression<DateTime>? actualizadoEn,
    Expression<DateTime>? eliminadoEn,
    Expression<bool>? pendienteSync,
    Expression<String>? nombre,
    Expression<bool>? activo,
    Expression<int>? orden,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (eliminadoEn != null) 'eliminado_en': eliminadoEn,
      if (pendienteSync != null) 'pendiente_sync': pendienteSync,
      if (nombre != null) 'nombre': nombre,
      if (activo != null) 'activo': activo,
      if (orden != null) 'orden': orden,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MetodosPagoCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? creadoEn,
    Value<DateTime>? actualizadoEn,
    Value<DateTime?>? eliminadoEn,
    Value<bool>? pendienteSync,
    Value<String>? nombre,
    Value<bool>? activo,
    Value<int>? orden,
    Value<int>? rowid,
  }) {
    return MetodosPagoCompanion(
      id: id ?? this.id,
      creadoEn: creadoEn ?? this.creadoEn,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      eliminadoEn: eliminadoEn ?? this.eliminadoEn,
      pendienteSync: pendienteSync ?? this.pendienteSync,
      nombre: nombre ?? this.nombre,
      activo: activo ?? this.activo,
      orden: orden ?? this.orden,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<DateTime>(creadoEn.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<DateTime>(actualizadoEn.value);
    }
    if (eliminadoEn.present) {
      map['eliminado_en'] = Variable<DateTime>(eliminadoEn.value);
    }
    if (pendienteSync.present) {
      map['pendiente_sync'] = Variable<bool>(pendienteSync.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (activo.present) {
      map['activo'] = Variable<bool>(activo.value);
    }
    if (orden.present) {
      map['orden'] = Variable<int>(orden.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MetodosPagoCompanion(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('pendienteSync: $pendienteSync, ')
          ..write('nombre: $nombre, ')
          ..write('activo: $activo, ')
          ..write('orden: $orden, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UsuariosTable extends Usuarios with TableInfo<$UsuariosTable, Usuario> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsuariosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nuevoId,
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> creadoEn = GeneratedColumn<DateTime>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta(
    'actualizadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> actualizadoEn =
      GeneratedColumn<DateTime>(
        'actualizado_en',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
        clientDefault: DateTime.now,
      );
  static const VerificationMeta _eliminadoEnMeta = const VerificationMeta(
    'eliminadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> eliminadoEn = GeneratedColumn<DateTime>(
    'eliminado_en',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pendienteSyncMeta = const VerificationMeta(
    'pendienteSync',
  );
  @override
  late final GeneratedColumn<bool> pendienteSync = GeneratedColumn<bool>(
    'pendiente_sync',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pendiente_sync" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rolMeta = const VerificationMeta('rol');
  @override
  late final GeneratedColumn<String> rol = GeneratedColumn<String>(
    'rol',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pinHashMeta = const VerificationMeta(
    'pinHash',
  );
  @override
  late final GeneratedColumn<String> pinHash = GeneratedColumn<String>(
    'pin_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pinSalMeta = const VerificationMeta('pinSal');
  @override
  late final GeneratedColumn<String> pinSal = GeneratedColumn<String>(
    'pin_sal',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activoMeta = const VerificationMeta('activo');
  @override
  late final GeneratedColumn<bool> activo = GeneratedColumn<bool>(
    'activo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("activo" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _ultimoIngresoMeta = const VerificationMeta(
    'ultimoIngreso',
  );
  @override
  late final GeneratedColumn<DateTime> ultimoIngreso =
      GeneratedColumn<DateTime>(
        'ultimo_ingreso',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    pendienteSync,
    nombre,
    rol,
    pinHash,
    pinSal,
    activo,
    ultimoIngreso,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'usuarios';
  @override
  VerificationContext validateIntegrity(
    Insertable<Usuario> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(
          data['actualizado_en']!,
          _actualizadoEnMeta,
        ),
      );
    }
    if (data.containsKey('eliminado_en')) {
      context.handle(
        _eliminadoEnMeta,
        eliminadoEn.isAcceptableOrUnknown(
          data['eliminado_en']!,
          _eliminadoEnMeta,
        ),
      );
    }
    if (data.containsKey('pendiente_sync')) {
      context.handle(
        _pendienteSyncMeta,
        pendienteSync.isAcceptableOrUnknown(
          data['pendiente_sync']!,
          _pendienteSyncMeta,
        ),
      );
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('rol')) {
      context.handle(
        _rolMeta,
        rol.isAcceptableOrUnknown(data['rol']!, _rolMeta),
      );
    } else if (isInserting) {
      context.missing(_rolMeta);
    }
    if (data.containsKey('pin_hash')) {
      context.handle(
        _pinHashMeta,
        pinHash.isAcceptableOrUnknown(data['pin_hash']!, _pinHashMeta),
      );
    } else if (isInserting) {
      context.missing(_pinHashMeta);
    }
    if (data.containsKey('pin_sal')) {
      context.handle(
        _pinSalMeta,
        pinSal.isAcceptableOrUnknown(data['pin_sal']!, _pinSalMeta),
      );
    } else if (isInserting) {
      context.missing(_pinSalMeta);
    }
    if (data.containsKey('activo')) {
      context.handle(
        _activoMeta,
        activo.isAcceptableOrUnknown(data['activo']!, _activoMeta),
      );
    }
    if (data.containsKey('ultimo_ingreso')) {
      context.handle(
        _ultimoIngresoMeta,
        ultimoIngreso.isAcceptableOrUnknown(
          data['ultimo_ingreso']!,
          _ultimoIngresoMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Usuario map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Usuario(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado_en'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}actualizado_en'],
      )!,
      eliminadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}eliminado_en'],
      ),
      pendienteSync: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pendiente_sync'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      rol: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rol'],
      )!,
      pinHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pin_hash'],
      )!,
      pinSal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pin_sal'],
      )!,
      activo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}activo'],
      )!,
      ultimoIngreso: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ultimo_ingreso'],
      ),
    );
  }

  @override
  $UsuariosTable createAlias(String alias) {
    return $UsuariosTable(attachedDatabase, alias);
  }
}

class Usuario extends DataClass implements Insertable<Usuario> {
  final String id;
  final DateTime creadoEn;
  final DateTime actualizadoEn;
  final DateTime? eliminadoEn;
  final bool pendienteSync;
  final String nombre;

  /// 'admin' o 'empleado' (ver Rol en features/acceso/rol.dart).
  final String rol;

  /// El PIN nunca se guarda tal cual: solo su huella (hash) con una sal.
  final String pinHash;
  final String pinSal;
  final bool activo;
  final DateTime? ultimoIngreso;
  const Usuario({
    required this.id,
    required this.creadoEn,
    required this.actualizadoEn,
    this.eliminadoEn,
    required this.pendienteSync,
    required this.nombre,
    required this.rol,
    required this.pinHash,
    required this.pinSal,
    required this.activo,
    this.ultimoIngreso,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['creado_en'] = Variable<DateTime>(creadoEn);
    map['actualizado_en'] = Variable<DateTime>(actualizadoEn);
    if (!nullToAbsent || eliminadoEn != null) {
      map['eliminado_en'] = Variable<DateTime>(eliminadoEn);
    }
    map['pendiente_sync'] = Variable<bool>(pendienteSync);
    map['nombre'] = Variable<String>(nombre);
    map['rol'] = Variable<String>(rol);
    map['pin_hash'] = Variable<String>(pinHash);
    map['pin_sal'] = Variable<String>(pinSal);
    map['activo'] = Variable<bool>(activo);
    if (!nullToAbsent || ultimoIngreso != null) {
      map['ultimo_ingreso'] = Variable<DateTime>(ultimoIngreso);
    }
    return map;
  }

  UsuariosCompanion toCompanion(bool nullToAbsent) {
    return UsuariosCompanion(
      id: Value(id),
      creadoEn: Value(creadoEn),
      actualizadoEn: Value(actualizadoEn),
      eliminadoEn: eliminadoEn == null && nullToAbsent
          ? const Value.absent()
          : Value(eliminadoEn),
      pendienteSync: Value(pendienteSync),
      nombre: Value(nombre),
      rol: Value(rol),
      pinHash: Value(pinHash),
      pinSal: Value(pinSal),
      activo: Value(activo),
      ultimoIngreso: ultimoIngreso == null && nullToAbsent
          ? const Value.absent()
          : Value(ultimoIngreso),
    );
  }

  factory Usuario.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Usuario(
      id: serializer.fromJson<String>(json['id']),
      creadoEn: serializer.fromJson<DateTime>(json['creadoEn']),
      actualizadoEn: serializer.fromJson<DateTime>(json['actualizadoEn']),
      eliminadoEn: serializer.fromJson<DateTime?>(json['eliminadoEn']),
      pendienteSync: serializer.fromJson<bool>(json['pendienteSync']),
      nombre: serializer.fromJson<String>(json['nombre']),
      rol: serializer.fromJson<String>(json['rol']),
      pinHash: serializer.fromJson<String>(json['pinHash']),
      pinSal: serializer.fromJson<String>(json['pinSal']),
      activo: serializer.fromJson<bool>(json['activo']),
      ultimoIngreso: serializer.fromJson<DateTime?>(json['ultimoIngreso']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'creadoEn': serializer.toJson<DateTime>(creadoEn),
      'actualizadoEn': serializer.toJson<DateTime>(actualizadoEn),
      'eliminadoEn': serializer.toJson<DateTime?>(eliminadoEn),
      'pendienteSync': serializer.toJson<bool>(pendienteSync),
      'nombre': serializer.toJson<String>(nombre),
      'rol': serializer.toJson<String>(rol),
      'pinHash': serializer.toJson<String>(pinHash),
      'pinSal': serializer.toJson<String>(pinSal),
      'activo': serializer.toJson<bool>(activo),
      'ultimoIngreso': serializer.toJson<DateTime?>(ultimoIngreso),
    };
  }

  Usuario copyWith({
    String? id,
    DateTime? creadoEn,
    DateTime? actualizadoEn,
    Value<DateTime?> eliminadoEn = const Value.absent(),
    bool? pendienteSync,
    String? nombre,
    String? rol,
    String? pinHash,
    String? pinSal,
    bool? activo,
    Value<DateTime?> ultimoIngreso = const Value.absent(),
  }) => Usuario(
    id: id ?? this.id,
    creadoEn: creadoEn ?? this.creadoEn,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
    eliminadoEn: eliminadoEn.present ? eliminadoEn.value : this.eliminadoEn,
    pendienteSync: pendienteSync ?? this.pendienteSync,
    nombre: nombre ?? this.nombre,
    rol: rol ?? this.rol,
    pinHash: pinHash ?? this.pinHash,
    pinSal: pinSal ?? this.pinSal,
    activo: activo ?? this.activo,
    ultimoIngreso: ultimoIngreso.present
        ? ultimoIngreso.value
        : this.ultimoIngreso,
  );
  Usuario copyWithCompanion(UsuariosCompanion data) {
    return Usuario(
      id: data.id.present ? data.id.value : this.id,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      actualizadoEn: data.actualizadoEn.present
          ? data.actualizadoEn.value
          : this.actualizadoEn,
      eliminadoEn: data.eliminadoEn.present
          ? data.eliminadoEn.value
          : this.eliminadoEn,
      pendienteSync: data.pendienteSync.present
          ? data.pendienteSync.value
          : this.pendienteSync,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      rol: data.rol.present ? data.rol.value : this.rol,
      pinHash: data.pinHash.present ? data.pinHash.value : this.pinHash,
      pinSal: data.pinSal.present ? data.pinSal.value : this.pinSal,
      activo: data.activo.present ? data.activo.value : this.activo,
      ultimoIngreso: data.ultimoIngreso.present
          ? data.ultimoIngreso.value
          : this.ultimoIngreso,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Usuario(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('pendienteSync: $pendienteSync, ')
          ..write('nombre: $nombre, ')
          ..write('rol: $rol, ')
          ..write('pinHash: $pinHash, ')
          ..write('pinSal: $pinSal, ')
          ..write('activo: $activo, ')
          ..write('ultimoIngreso: $ultimoIngreso')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    pendienteSync,
    nombre,
    rol,
    pinHash,
    pinSal,
    activo,
    ultimoIngreso,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Usuario &&
          other.id == this.id &&
          other.creadoEn == this.creadoEn &&
          other.actualizadoEn == this.actualizadoEn &&
          other.eliminadoEn == this.eliminadoEn &&
          other.pendienteSync == this.pendienteSync &&
          other.nombre == this.nombre &&
          other.rol == this.rol &&
          other.pinHash == this.pinHash &&
          other.pinSal == this.pinSal &&
          other.activo == this.activo &&
          other.ultimoIngreso == this.ultimoIngreso);
}

class UsuariosCompanion extends UpdateCompanion<Usuario> {
  final Value<String> id;
  final Value<DateTime> creadoEn;
  final Value<DateTime> actualizadoEn;
  final Value<DateTime?> eliminadoEn;
  final Value<bool> pendienteSync;
  final Value<String> nombre;
  final Value<String> rol;
  final Value<String> pinHash;
  final Value<String> pinSal;
  final Value<bool> activo;
  final Value<DateTime?> ultimoIngreso;
  final Value<int> rowid;
  const UsuariosCompanion({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.pendienteSync = const Value.absent(),
    this.nombre = const Value.absent(),
    this.rol = const Value.absent(),
    this.pinHash = const Value.absent(),
    this.pinSal = const Value.absent(),
    this.activo = const Value.absent(),
    this.ultimoIngreso = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UsuariosCompanion.insert({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.pendienteSync = const Value.absent(),
    required String nombre,
    required String rol,
    required String pinHash,
    required String pinSal,
    this.activo = const Value.absent(),
    this.ultimoIngreso = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : nombre = Value(nombre),
       rol = Value(rol),
       pinHash = Value(pinHash),
       pinSal = Value(pinSal);
  static Insertable<Usuario> custom({
    Expression<String>? id,
    Expression<DateTime>? creadoEn,
    Expression<DateTime>? actualizadoEn,
    Expression<DateTime>? eliminadoEn,
    Expression<bool>? pendienteSync,
    Expression<String>? nombre,
    Expression<String>? rol,
    Expression<String>? pinHash,
    Expression<String>? pinSal,
    Expression<bool>? activo,
    Expression<DateTime>? ultimoIngreso,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (eliminadoEn != null) 'eliminado_en': eliminadoEn,
      if (pendienteSync != null) 'pendiente_sync': pendienteSync,
      if (nombre != null) 'nombre': nombre,
      if (rol != null) 'rol': rol,
      if (pinHash != null) 'pin_hash': pinHash,
      if (pinSal != null) 'pin_sal': pinSal,
      if (activo != null) 'activo': activo,
      if (ultimoIngreso != null) 'ultimo_ingreso': ultimoIngreso,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UsuariosCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? creadoEn,
    Value<DateTime>? actualizadoEn,
    Value<DateTime?>? eliminadoEn,
    Value<bool>? pendienteSync,
    Value<String>? nombre,
    Value<String>? rol,
    Value<String>? pinHash,
    Value<String>? pinSal,
    Value<bool>? activo,
    Value<DateTime?>? ultimoIngreso,
    Value<int>? rowid,
  }) {
    return UsuariosCompanion(
      id: id ?? this.id,
      creadoEn: creadoEn ?? this.creadoEn,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      eliminadoEn: eliminadoEn ?? this.eliminadoEn,
      pendienteSync: pendienteSync ?? this.pendienteSync,
      nombre: nombre ?? this.nombre,
      rol: rol ?? this.rol,
      pinHash: pinHash ?? this.pinHash,
      pinSal: pinSal ?? this.pinSal,
      activo: activo ?? this.activo,
      ultimoIngreso: ultimoIngreso ?? this.ultimoIngreso,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<DateTime>(creadoEn.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<DateTime>(actualizadoEn.value);
    }
    if (eliminadoEn.present) {
      map['eliminado_en'] = Variable<DateTime>(eliminadoEn.value);
    }
    if (pendienteSync.present) {
      map['pendiente_sync'] = Variable<bool>(pendienteSync.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (rol.present) {
      map['rol'] = Variable<String>(rol.value);
    }
    if (pinHash.present) {
      map['pin_hash'] = Variable<String>(pinHash.value);
    }
    if (pinSal.present) {
      map['pin_sal'] = Variable<String>(pinSal.value);
    }
    if (activo.present) {
      map['activo'] = Variable<bool>(activo.value);
    }
    if (ultimoIngreso.present) {
      map['ultimo_ingreso'] = Variable<DateTime>(ultimoIngreso.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsuariosCompanion(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('pendienteSync: $pendienteSync, ')
          ..write('nombre: $nombre, ')
          ..write('rol: $rol, ')
          ..write('pinHash: $pinHash, ')
          ..write('pinSal: $pinSal, ')
          ..write('activo: $activo, ')
          ..write('ultimoIngreso: $ultimoIngreso, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CategoriasTable extends Categorias
    with TableInfo<$CategoriasTable, Categoria> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nuevoId,
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> creadoEn = GeneratedColumn<DateTime>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta(
    'actualizadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> actualizadoEn =
      GeneratedColumn<DateTime>(
        'actualizado_en',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
        clientDefault: DateTime.now,
      );
  static const VerificationMeta _eliminadoEnMeta = const VerificationMeta(
    'eliminadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> eliminadoEn = GeneratedColumn<DateTime>(
    'eliminado_en',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pendienteSyncMeta = const VerificationMeta(
    'pendienteSync',
  );
  @override
  late final GeneratedColumn<bool> pendienteSync = GeneratedColumn<bool>(
    'pendiente_sync',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pendiente_sync" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ordenMeta = const VerificationMeta('orden');
  @override
  late final GeneratedColumn<int> orden = GeneratedColumn<int>(
    'orden',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _activoMeta = const VerificationMeta('activo');
  @override
  late final GeneratedColumn<bool> activo = GeneratedColumn<bool>(
    'activo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("activo" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    pendienteSync,
    nombre,
    orden,
    activo,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categorias';
  @override
  VerificationContext validateIntegrity(
    Insertable<Categoria> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(
          data['actualizado_en']!,
          _actualizadoEnMeta,
        ),
      );
    }
    if (data.containsKey('eliminado_en')) {
      context.handle(
        _eliminadoEnMeta,
        eliminadoEn.isAcceptableOrUnknown(
          data['eliminado_en']!,
          _eliminadoEnMeta,
        ),
      );
    }
    if (data.containsKey('pendiente_sync')) {
      context.handle(
        _pendienteSyncMeta,
        pendienteSync.isAcceptableOrUnknown(
          data['pendiente_sync']!,
          _pendienteSyncMeta,
        ),
      );
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('orden')) {
      context.handle(
        _ordenMeta,
        orden.isAcceptableOrUnknown(data['orden']!, _ordenMeta),
      );
    }
    if (data.containsKey('activo')) {
      context.handle(
        _activoMeta,
        activo.isAcceptableOrUnknown(data['activo']!, _activoMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Categoria map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Categoria(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado_en'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}actualizado_en'],
      )!,
      eliminadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}eliminado_en'],
      ),
      pendienteSync: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pendiente_sync'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      orden: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}orden'],
      )!,
      activo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}activo'],
      )!,
    );
  }

  @override
  $CategoriasTable createAlias(String alias) {
    return $CategoriasTable(attachedDatabase, alias);
  }
}

class Categoria extends DataClass implements Insertable<Categoria> {
  final String id;
  final DateTime creadoEn;
  final DateTime actualizadoEn;
  final DateTime? eliminadoEn;
  final bool pendienteSync;
  final String nombre;
  final int orden;
  final bool activo;
  const Categoria({
    required this.id,
    required this.creadoEn,
    required this.actualizadoEn,
    this.eliminadoEn,
    required this.pendienteSync,
    required this.nombre,
    required this.orden,
    required this.activo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['creado_en'] = Variable<DateTime>(creadoEn);
    map['actualizado_en'] = Variable<DateTime>(actualizadoEn);
    if (!nullToAbsent || eliminadoEn != null) {
      map['eliminado_en'] = Variable<DateTime>(eliminadoEn);
    }
    map['pendiente_sync'] = Variable<bool>(pendienteSync);
    map['nombre'] = Variable<String>(nombre);
    map['orden'] = Variable<int>(orden);
    map['activo'] = Variable<bool>(activo);
    return map;
  }

  CategoriasCompanion toCompanion(bool nullToAbsent) {
    return CategoriasCompanion(
      id: Value(id),
      creadoEn: Value(creadoEn),
      actualizadoEn: Value(actualizadoEn),
      eliminadoEn: eliminadoEn == null && nullToAbsent
          ? const Value.absent()
          : Value(eliminadoEn),
      pendienteSync: Value(pendienteSync),
      nombre: Value(nombre),
      orden: Value(orden),
      activo: Value(activo),
    );
  }

  factory Categoria.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Categoria(
      id: serializer.fromJson<String>(json['id']),
      creadoEn: serializer.fromJson<DateTime>(json['creadoEn']),
      actualizadoEn: serializer.fromJson<DateTime>(json['actualizadoEn']),
      eliminadoEn: serializer.fromJson<DateTime?>(json['eliminadoEn']),
      pendienteSync: serializer.fromJson<bool>(json['pendienteSync']),
      nombre: serializer.fromJson<String>(json['nombre']),
      orden: serializer.fromJson<int>(json['orden']),
      activo: serializer.fromJson<bool>(json['activo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'creadoEn': serializer.toJson<DateTime>(creadoEn),
      'actualizadoEn': serializer.toJson<DateTime>(actualizadoEn),
      'eliminadoEn': serializer.toJson<DateTime?>(eliminadoEn),
      'pendienteSync': serializer.toJson<bool>(pendienteSync),
      'nombre': serializer.toJson<String>(nombre),
      'orden': serializer.toJson<int>(orden),
      'activo': serializer.toJson<bool>(activo),
    };
  }

  Categoria copyWith({
    String? id,
    DateTime? creadoEn,
    DateTime? actualizadoEn,
    Value<DateTime?> eliminadoEn = const Value.absent(),
    bool? pendienteSync,
    String? nombre,
    int? orden,
    bool? activo,
  }) => Categoria(
    id: id ?? this.id,
    creadoEn: creadoEn ?? this.creadoEn,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
    eliminadoEn: eliminadoEn.present ? eliminadoEn.value : this.eliminadoEn,
    pendienteSync: pendienteSync ?? this.pendienteSync,
    nombre: nombre ?? this.nombre,
    orden: orden ?? this.orden,
    activo: activo ?? this.activo,
  );
  Categoria copyWithCompanion(CategoriasCompanion data) {
    return Categoria(
      id: data.id.present ? data.id.value : this.id,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      actualizadoEn: data.actualizadoEn.present
          ? data.actualizadoEn.value
          : this.actualizadoEn,
      eliminadoEn: data.eliminadoEn.present
          ? data.eliminadoEn.value
          : this.eliminadoEn,
      pendienteSync: data.pendienteSync.present
          ? data.pendienteSync.value
          : this.pendienteSync,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      orden: data.orden.present ? data.orden.value : this.orden,
      activo: data.activo.present ? data.activo.value : this.activo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Categoria(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('pendienteSync: $pendienteSync, ')
          ..write('nombre: $nombre, ')
          ..write('orden: $orden, ')
          ..write('activo: $activo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    pendienteSync,
    nombre,
    orden,
    activo,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Categoria &&
          other.id == this.id &&
          other.creadoEn == this.creadoEn &&
          other.actualizadoEn == this.actualizadoEn &&
          other.eliminadoEn == this.eliminadoEn &&
          other.pendienteSync == this.pendienteSync &&
          other.nombre == this.nombre &&
          other.orden == this.orden &&
          other.activo == this.activo);
}

class CategoriasCompanion extends UpdateCompanion<Categoria> {
  final Value<String> id;
  final Value<DateTime> creadoEn;
  final Value<DateTime> actualizadoEn;
  final Value<DateTime?> eliminadoEn;
  final Value<bool> pendienteSync;
  final Value<String> nombre;
  final Value<int> orden;
  final Value<bool> activo;
  final Value<int> rowid;
  const CategoriasCompanion({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.pendienteSync = const Value.absent(),
    this.nombre = const Value.absent(),
    this.orden = const Value.absent(),
    this.activo = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriasCompanion.insert({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.pendienteSync = const Value.absent(),
    required String nombre,
    this.orden = const Value.absent(),
    this.activo = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : nombre = Value(nombre);
  static Insertable<Categoria> custom({
    Expression<String>? id,
    Expression<DateTime>? creadoEn,
    Expression<DateTime>? actualizadoEn,
    Expression<DateTime>? eliminadoEn,
    Expression<bool>? pendienteSync,
    Expression<String>? nombre,
    Expression<int>? orden,
    Expression<bool>? activo,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (eliminadoEn != null) 'eliminado_en': eliminadoEn,
      if (pendienteSync != null) 'pendiente_sync': pendienteSync,
      if (nombre != null) 'nombre': nombre,
      if (orden != null) 'orden': orden,
      if (activo != null) 'activo': activo,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriasCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? creadoEn,
    Value<DateTime>? actualizadoEn,
    Value<DateTime?>? eliminadoEn,
    Value<bool>? pendienteSync,
    Value<String>? nombre,
    Value<int>? orden,
    Value<bool>? activo,
    Value<int>? rowid,
  }) {
    return CategoriasCompanion(
      id: id ?? this.id,
      creadoEn: creadoEn ?? this.creadoEn,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      eliminadoEn: eliminadoEn ?? this.eliminadoEn,
      pendienteSync: pendienteSync ?? this.pendienteSync,
      nombre: nombre ?? this.nombre,
      orden: orden ?? this.orden,
      activo: activo ?? this.activo,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<DateTime>(creadoEn.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<DateTime>(actualizadoEn.value);
    }
    if (eliminadoEn.present) {
      map['eliminado_en'] = Variable<DateTime>(eliminadoEn.value);
    }
    if (pendienteSync.present) {
      map['pendiente_sync'] = Variable<bool>(pendienteSync.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (orden.present) {
      map['orden'] = Variable<int>(orden.value);
    }
    if (activo.present) {
      map['activo'] = Variable<bool>(activo.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriasCompanion(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('pendienteSync: $pendienteSync, ')
          ..write('nombre: $nombre, ')
          ..write('orden: $orden, ')
          ..write('activo: $activo, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProductosTable extends Productos
    with TableInfo<$ProductosTable, Producto> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nuevoId,
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> creadoEn = GeneratedColumn<DateTime>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta(
    'actualizadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> actualizadoEn =
      GeneratedColumn<DateTime>(
        'actualizado_en',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
        clientDefault: DateTime.now,
      );
  static const VerificationMeta _eliminadoEnMeta = const VerificationMeta(
    'eliminadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> eliminadoEn = GeneratedColumn<DateTime>(
    'eliminado_en',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pendienteSyncMeta = const VerificationMeta(
    'pendienteSync',
  );
  @override
  late final GeneratedColumn<bool> pendienteSync = GeneratedColumn<bool>(
    'pendiente_sync',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pendiente_sync" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoriaIdMeta = const VerificationMeta(
    'categoriaId',
  );
  @override
  late final GeneratedColumn<String> categoriaId = GeneratedColumn<String>(
    'categoria_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categorias (id)',
    ),
  );
  static const VerificationMeta _presentacionMeta = const VerificationMeta(
    'presentacion',
  );
  @override
  late final GeneratedColumn<String> presentacion = GeneratedColumn<String>(
    'presentacion',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _unidadesPorCajaMeta = const VerificationMeta(
    'unidadesPorCaja',
  );
  @override
  late final GeneratedColumn<int> unidadesPorCaja = GeneratedColumn<int>(
    'unidades_por_caja',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _costoUnitarioMeta = const VerificationMeta(
    'costoUnitario',
  );
  @override
  late final GeneratedColumn<int> costoUnitario = GeneratedColumn<int>(
    'costo_unitario',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _precioVentaMeta = const VerificationMeta(
    'precioVenta',
  );
  @override
  late final GeneratedColumn<int> precioVenta = GeneratedColumn<int>(
    'precio_venta',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _stockMinimoMeta = const VerificationMeta(
    'stockMinimo',
  );
  @override
  late final GeneratedColumn<int> stockMinimo = GeneratedColumn<int>(
    'stock_minimo',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _activoMeta = const VerificationMeta('activo');
  @override
  late final GeneratedColumn<bool> activo = GeneratedColumn<bool>(
    'activo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("activo" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    pendienteSync,
    nombre,
    categoriaId,
    presentacion,
    unidadesPorCaja,
    costoUnitario,
    precioVenta,
    stockMinimo,
    activo,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'productos';
  @override
  VerificationContext validateIntegrity(
    Insertable<Producto> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(
          data['actualizado_en']!,
          _actualizadoEnMeta,
        ),
      );
    }
    if (data.containsKey('eliminado_en')) {
      context.handle(
        _eliminadoEnMeta,
        eliminadoEn.isAcceptableOrUnknown(
          data['eliminado_en']!,
          _eliminadoEnMeta,
        ),
      );
    }
    if (data.containsKey('pendiente_sync')) {
      context.handle(
        _pendienteSyncMeta,
        pendienteSync.isAcceptableOrUnknown(
          data['pendiente_sync']!,
          _pendienteSyncMeta,
        ),
      );
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('categoria_id')) {
      context.handle(
        _categoriaIdMeta,
        categoriaId.isAcceptableOrUnknown(
          data['categoria_id']!,
          _categoriaIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_categoriaIdMeta);
    }
    if (data.containsKey('presentacion')) {
      context.handle(
        _presentacionMeta,
        presentacion.isAcceptableOrUnknown(
          data['presentacion']!,
          _presentacionMeta,
        ),
      );
    }
    if (data.containsKey('unidades_por_caja')) {
      context.handle(
        _unidadesPorCajaMeta,
        unidadesPorCaja.isAcceptableOrUnknown(
          data['unidades_por_caja']!,
          _unidadesPorCajaMeta,
        ),
      );
    }
    if (data.containsKey('costo_unitario')) {
      context.handle(
        _costoUnitarioMeta,
        costoUnitario.isAcceptableOrUnknown(
          data['costo_unitario']!,
          _costoUnitarioMeta,
        ),
      );
    }
    if (data.containsKey('precio_venta')) {
      context.handle(
        _precioVentaMeta,
        precioVenta.isAcceptableOrUnknown(
          data['precio_venta']!,
          _precioVentaMeta,
        ),
      );
    }
    if (data.containsKey('stock_minimo')) {
      context.handle(
        _stockMinimoMeta,
        stockMinimo.isAcceptableOrUnknown(
          data['stock_minimo']!,
          _stockMinimoMeta,
        ),
      );
    }
    if (data.containsKey('activo')) {
      context.handle(
        _activoMeta,
        activo.isAcceptableOrUnknown(data['activo']!, _activoMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Producto map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Producto(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado_en'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}actualizado_en'],
      )!,
      eliminadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}eliminado_en'],
      ),
      pendienteSync: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pendiente_sync'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      categoriaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}categoria_id'],
      )!,
      presentacion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}presentacion'],
      )!,
      unidadesPorCaja: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unidades_por_caja'],
      )!,
      costoUnitario: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}costo_unitario'],
      )!,
      precioVenta: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}precio_venta'],
      )!,
      stockMinimo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stock_minimo'],
      )!,
      activo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}activo'],
      )!,
    );
  }

  @override
  $ProductosTable createAlias(String alias) {
    return $ProductosTable(attachedDatabase, alias);
  }
}

class Producto extends DataClass implements Insertable<Producto> {
  final String id;
  final DateTime creadoEn;
  final DateTime actualizadoEn;
  final DateTime? eliminadoEn;
  final bool pendienteSync;
  final String nombre;
  final String categoriaId;

  /// Tamaño o envase: "750 ml", "Lata 330 ml", "Botella 375 ml".
  final String presentacion;

  /// Cuántas unidades trae una caja o paca (1 si se compra por unidad).
  final int unidadesPorCaja;

  /// Costo de una unidad. Desde el módulo 4 se actualiza con el costo
  /// promedio de las compras.
  final int costoUnitario;

  /// Precio al que se vende una unidad en la discoteca.
  final int precioVenta;

  /// Por debajo de esta cantidad, el producto aparece "por agotarse".
  final int stockMinimo;
  final bool activo;
  const Producto({
    required this.id,
    required this.creadoEn,
    required this.actualizadoEn,
    this.eliminadoEn,
    required this.pendienteSync,
    required this.nombre,
    required this.categoriaId,
    required this.presentacion,
    required this.unidadesPorCaja,
    required this.costoUnitario,
    required this.precioVenta,
    required this.stockMinimo,
    required this.activo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['creado_en'] = Variable<DateTime>(creadoEn);
    map['actualizado_en'] = Variable<DateTime>(actualizadoEn);
    if (!nullToAbsent || eliminadoEn != null) {
      map['eliminado_en'] = Variable<DateTime>(eliminadoEn);
    }
    map['pendiente_sync'] = Variable<bool>(pendienteSync);
    map['nombre'] = Variable<String>(nombre);
    map['categoria_id'] = Variable<String>(categoriaId);
    map['presentacion'] = Variable<String>(presentacion);
    map['unidades_por_caja'] = Variable<int>(unidadesPorCaja);
    map['costo_unitario'] = Variable<int>(costoUnitario);
    map['precio_venta'] = Variable<int>(precioVenta);
    map['stock_minimo'] = Variable<int>(stockMinimo);
    map['activo'] = Variable<bool>(activo);
    return map;
  }

  ProductosCompanion toCompanion(bool nullToAbsent) {
    return ProductosCompanion(
      id: Value(id),
      creadoEn: Value(creadoEn),
      actualizadoEn: Value(actualizadoEn),
      eliminadoEn: eliminadoEn == null && nullToAbsent
          ? const Value.absent()
          : Value(eliminadoEn),
      pendienteSync: Value(pendienteSync),
      nombre: Value(nombre),
      categoriaId: Value(categoriaId),
      presentacion: Value(presentacion),
      unidadesPorCaja: Value(unidadesPorCaja),
      costoUnitario: Value(costoUnitario),
      precioVenta: Value(precioVenta),
      stockMinimo: Value(stockMinimo),
      activo: Value(activo),
    );
  }

  factory Producto.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Producto(
      id: serializer.fromJson<String>(json['id']),
      creadoEn: serializer.fromJson<DateTime>(json['creadoEn']),
      actualizadoEn: serializer.fromJson<DateTime>(json['actualizadoEn']),
      eliminadoEn: serializer.fromJson<DateTime?>(json['eliminadoEn']),
      pendienteSync: serializer.fromJson<bool>(json['pendienteSync']),
      nombre: serializer.fromJson<String>(json['nombre']),
      categoriaId: serializer.fromJson<String>(json['categoriaId']),
      presentacion: serializer.fromJson<String>(json['presentacion']),
      unidadesPorCaja: serializer.fromJson<int>(json['unidadesPorCaja']),
      costoUnitario: serializer.fromJson<int>(json['costoUnitario']),
      precioVenta: serializer.fromJson<int>(json['precioVenta']),
      stockMinimo: serializer.fromJson<int>(json['stockMinimo']),
      activo: serializer.fromJson<bool>(json['activo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'creadoEn': serializer.toJson<DateTime>(creadoEn),
      'actualizadoEn': serializer.toJson<DateTime>(actualizadoEn),
      'eliminadoEn': serializer.toJson<DateTime?>(eliminadoEn),
      'pendienteSync': serializer.toJson<bool>(pendienteSync),
      'nombre': serializer.toJson<String>(nombre),
      'categoriaId': serializer.toJson<String>(categoriaId),
      'presentacion': serializer.toJson<String>(presentacion),
      'unidadesPorCaja': serializer.toJson<int>(unidadesPorCaja),
      'costoUnitario': serializer.toJson<int>(costoUnitario),
      'precioVenta': serializer.toJson<int>(precioVenta),
      'stockMinimo': serializer.toJson<int>(stockMinimo),
      'activo': serializer.toJson<bool>(activo),
    };
  }

  Producto copyWith({
    String? id,
    DateTime? creadoEn,
    DateTime? actualizadoEn,
    Value<DateTime?> eliminadoEn = const Value.absent(),
    bool? pendienteSync,
    String? nombre,
    String? categoriaId,
    String? presentacion,
    int? unidadesPorCaja,
    int? costoUnitario,
    int? precioVenta,
    int? stockMinimo,
    bool? activo,
  }) => Producto(
    id: id ?? this.id,
    creadoEn: creadoEn ?? this.creadoEn,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
    eliminadoEn: eliminadoEn.present ? eliminadoEn.value : this.eliminadoEn,
    pendienteSync: pendienteSync ?? this.pendienteSync,
    nombre: nombre ?? this.nombre,
    categoriaId: categoriaId ?? this.categoriaId,
    presentacion: presentacion ?? this.presentacion,
    unidadesPorCaja: unidadesPorCaja ?? this.unidadesPorCaja,
    costoUnitario: costoUnitario ?? this.costoUnitario,
    precioVenta: precioVenta ?? this.precioVenta,
    stockMinimo: stockMinimo ?? this.stockMinimo,
    activo: activo ?? this.activo,
  );
  Producto copyWithCompanion(ProductosCompanion data) {
    return Producto(
      id: data.id.present ? data.id.value : this.id,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      actualizadoEn: data.actualizadoEn.present
          ? data.actualizadoEn.value
          : this.actualizadoEn,
      eliminadoEn: data.eliminadoEn.present
          ? data.eliminadoEn.value
          : this.eliminadoEn,
      pendienteSync: data.pendienteSync.present
          ? data.pendienteSync.value
          : this.pendienteSync,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      categoriaId: data.categoriaId.present
          ? data.categoriaId.value
          : this.categoriaId,
      presentacion: data.presentacion.present
          ? data.presentacion.value
          : this.presentacion,
      unidadesPorCaja: data.unidadesPorCaja.present
          ? data.unidadesPorCaja.value
          : this.unidadesPorCaja,
      costoUnitario: data.costoUnitario.present
          ? data.costoUnitario.value
          : this.costoUnitario,
      precioVenta: data.precioVenta.present
          ? data.precioVenta.value
          : this.precioVenta,
      stockMinimo: data.stockMinimo.present
          ? data.stockMinimo.value
          : this.stockMinimo,
      activo: data.activo.present ? data.activo.value : this.activo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Producto(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('pendienteSync: $pendienteSync, ')
          ..write('nombre: $nombre, ')
          ..write('categoriaId: $categoriaId, ')
          ..write('presentacion: $presentacion, ')
          ..write('unidadesPorCaja: $unidadesPorCaja, ')
          ..write('costoUnitario: $costoUnitario, ')
          ..write('precioVenta: $precioVenta, ')
          ..write('stockMinimo: $stockMinimo, ')
          ..write('activo: $activo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    pendienteSync,
    nombre,
    categoriaId,
    presentacion,
    unidadesPorCaja,
    costoUnitario,
    precioVenta,
    stockMinimo,
    activo,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Producto &&
          other.id == this.id &&
          other.creadoEn == this.creadoEn &&
          other.actualizadoEn == this.actualizadoEn &&
          other.eliminadoEn == this.eliminadoEn &&
          other.pendienteSync == this.pendienteSync &&
          other.nombre == this.nombre &&
          other.categoriaId == this.categoriaId &&
          other.presentacion == this.presentacion &&
          other.unidadesPorCaja == this.unidadesPorCaja &&
          other.costoUnitario == this.costoUnitario &&
          other.precioVenta == this.precioVenta &&
          other.stockMinimo == this.stockMinimo &&
          other.activo == this.activo);
}

class ProductosCompanion extends UpdateCompanion<Producto> {
  final Value<String> id;
  final Value<DateTime> creadoEn;
  final Value<DateTime> actualizadoEn;
  final Value<DateTime?> eliminadoEn;
  final Value<bool> pendienteSync;
  final Value<String> nombre;
  final Value<String> categoriaId;
  final Value<String> presentacion;
  final Value<int> unidadesPorCaja;
  final Value<int> costoUnitario;
  final Value<int> precioVenta;
  final Value<int> stockMinimo;
  final Value<bool> activo;
  final Value<int> rowid;
  const ProductosCompanion({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.pendienteSync = const Value.absent(),
    this.nombre = const Value.absent(),
    this.categoriaId = const Value.absent(),
    this.presentacion = const Value.absent(),
    this.unidadesPorCaja = const Value.absent(),
    this.costoUnitario = const Value.absent(),
    this.precioVenta = const Value.absent(),
    this.stockMinimo = const Value.absent(),
    this.activo = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductosCompanion.insert({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.pendienteSync = const Value.absent(),
    required String nombre,
    required String categoriaId,
    this.presentacion = const Value.absent(),
    this.unidadesPorCaja = const Value.absent(),
    this.costoUnitario = const Value.absent(),
    this.precioVenta = const Value.absent(),
    this.stockMinimo = const Value.absent(),
    this.activo = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : nombre = Value(nombre),
       categoriaId = Value(categoriaId);
  static Insertable<Producto> custom({
    Expression<String>? id,
    Expression<DateTime>? creadoEn,
    Expression<DateTime>? actualizadoEn,
    Expression<DateTime>? eliminadoEn,
    Expression<bool>? pendienteSync,
    Expression<String>? nombre,
    Expression<String>? categoriaId,
    Expression<String>? presentacion,
    Expression<int>? unidadesPorCaja,
    Expression<int>? costoUnitario,
    Expression<int>? precioVenta,
    Expression<int>? stockMinimo,
    Expression<bool>? activo,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (eliminadoEn != null) 'eliminado_en': eliminadoEn,
      if (pendienteSync != null) 'pendiente_sync': pendienteSync,
      if (nombre != null) 'nombre': nombre,
      if (categoriaId != null) 'categoria_id': categoriaId,
      if (presentacion != null) 'presentacion': presentacion,
      if (unidadesPorCaja != null) 'unidades_por_caja': unidadesPorCaja,
      if (costoUnitario != null) 'costo_unitario': costoUnitario,
      if (precioVenta != null) 'precio_venta': precioVenta,
      if (stockMinimo != null) 'stock_minimo': stockMinimo,
      if (activo != null) 'activo': activo,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductosCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? creadoEn,
    Value<DateTime>? actualizadoEn,
    Value<DateTime?>? eliminadoEn,
    Value<bool>? pendienteSync,
    Value<String>? nombre,
    Value<String>? categoriaId,
    Value<String>? presentacion,
    Value<int>? unidadesPorCaja,
    Value<int>? costoUnitario,
    Value<int>? precioVenta,
    Value<int>? stockMinimo,
    Value<bool>? activo,
    Value<int>? rowid,
  }) {
    return ProductosCompanion(
      id: id ?? this.id,
      creadoEn: creadoEn ?? this.creadoEn,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      eliminadoEn: eliminadoEn ?? this.eliminadoEn,
      pendienteSync: pendienteSync ?? this.pendienteSync,
      nombre: nombre ?? this.nombre,
      categoriaId: categoriaId ?? this.categoriaId,
      presentacion: presentacion ?? this.presentacion,
      unidadesPorCaja: unidadesPorCaja ?? this.unidadesPorCaja,
      costoUnitario: costoUnitario ?? this.costoUnitario,
      precioVenta: precioVenta ?? this.precioVenta,
      stockMinimo: stockMinimo ?? this.stockMinimo,
      activo: activo ?? this.activo,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<DateTime>(creadoEn.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<DateTime>(actualizadoEn.value);
    }
    if (eliminadoEn.present) {
      map['eliminado_en'] = Variable<DateTime>(eliminadoEn.value);
    }
    if (pendienteSync.present) {
      map['pendiente_sync'] = Variable<bool>(pendienteSync.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (categoriaId.present) {
      map['categoria_id'] = Variable<String>(categoriaId.value);
    }
    if (presentacion.present) {
      map['presentacion'] = Variable<String>(presentacion.value);
    }
    if (unidadesPorCaja.present) {
      map['unidades_por_caja'] = Variable<int>(unidadesPorCaja.value);
    }
    if (costoUnitario.present) {
      map['costo_unitario'] = Variable<int>(costoUnitario.value);
    }
    if (precioVenta.present) {
      map['precio_venta'] = Variable<int>(precioVenta.value);
    }
    if (stockMinimo.present) {
      map['stock_minimo'] = Variable<int>(stockMinimo.value);
    }
    if (activo.present) {
      map['activo'] = Variable<bool>(activo.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductosCompanion(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('pendienteSync: $pendienteSync, ')
          ..write('nombre: $nombre, ')
          ..write('categoriaId: $categoriaId, ')
          ..write('presentacion: $presentacion, ')
          ..write('unidadesPorCaja: $unidadesPorCaja, ')
          ..write('costoUnitario: $costoUnitario, ')
          ..write('precioVenta: $precioVenta, ')
          ..write('stockMinimo: $stockMinimo, ')
          ..write('activo: $activo, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MovimientosTable extends Movimientos
    with TableInfo<$MovimientosTable, Movimiento> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MovimientosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nuevoId,
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> creadoEn = GeneratedColumn<DateTime>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta(
    'actualizadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> actualizadoEn =
      GeneratedColumn<DateTime>(
        'actualizado_en',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
        clientDefault: DateTime.now,
      );
  static const VerificationMeta _eliminadoEnMeta = const VerificationMeta(
    'eliminadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> eliminadoEn = GeneratedColumn<DateTime>(
    'eliminado_en',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pendienteSyncMeta = const VerificationMeta(
    'pendienteSync',
  );
  @override
  late final GeneratedColumn<bool> pendienteSync = GeneratedColumn<bool>(
    'pendiente_sync',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pendiente_sync" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _productoIdMeta = const VerificationMeta(
    'productoId',
  );
  @override
  late final GeneratedColumn<String> productoId = GeneratedColumn<String>(
    'producto_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES productos (id)',
    ),
  );
  static const VerificationMeta _tipoMeta = const VerificationMeta('tipo');
  @override
  late final GeneratedColumn<String> tipo = GeneratedColumn<String>(
    'tipo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cantidadMeta = const VerificationMeta(
    'cantidad',
  );
  @override
  late final GeneratedColumn<int> cantidad = GeneratedColumn<int>(
    'cantidad',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  @override
  late final GeneratedColumn<DateTime> fecha = GeneratedColumn<DateTime>(
    'fecha',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _jornadaMeta = const VerificationMeta(
    'jornada',
  );
  @override
  late final GeneratedColumn<DateTime> jornada = GeneratedColumn<DateTime>(
    'jornada',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usuarioIdMeta = const VerificationMeta(
    'usuarioId',
  );
  @override
  late final GeneratedColumn<String> usuarioId = GeneratedColumn<String>(
    'usuario_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _costoUnitarioMeta = const VerificationMeta(
    'costoUnitario',
  );
  @override
  late final GeneratedColumn<int> costoUnitario = GeneratedColumn<int>(
    'costo_unitario',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notaMeta = const VerificationMeta('nota');
  @override
  late final GeneratedColumn<String> nota = GeneratedColumn<String>(
    'nota',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _referenciaIdMeta = const VerificationMeta(
    'referenciaId',
  );
  @override
  late final GeneratedColumn<String> referenciaId = GeneratedColumn<String>(
    'referencia_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    pendienteSync,
    productoId,
    tipo,
    cantidad,
    fecha,
    jornada,
    usuarioId,
    costoUnitario,
    nota,
    referenciaId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'movimientos';
  @override
  VerificationContext validateIntegrity(
    Insertable<Movimiento> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(
          data['actualizado_en']!,
          _actualizadoEnMeta,
        ),
      );
    }
    if (data.containsKey('eliminado_en')) {
      context.handle(
        _eliminadoEnMeta,
        eliminadoEn.isAcceptableOrUnknown(
          data['eliminado_en']!,
          _eliminadoEnMeta,
        ),
      );
    }
    if (data.containsKey('pendiente_sync')) {
      context.handle(
        _pendienteSyncMeta,
        pendienteSync.isAcceptableOrUnknown(
          data['pendiente_sync']!,
          _pendienteSyncMeta,
        ),
      );
    }
    if (data.containsKey('producto_id')) {
      context.handle(
        _productoIdMeta,
        productoId.isAcceptableOrUnknown(data['producto_id']!, _productoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productoIdMeta);
    }
    if (data.containsKey('tipo')) {
      context.handle(
        _tipoMeta,
        tipo.isAcceptableOrUnknown(data['tipo']!, _tipoMeta),
      );
    } else if (isInserting) {
      context.missing(_tipoMeta);
    }
    if (data.containsKey('cantidad')) {
      context.handle(
        _cantidadMeta,
        cantidad.isAcceptableOrUnknown(data['cantidad']!, _cantidadMeta),
      );
    } else if (isInserting) {
      context.missing(_cantidadMeta);
    }
    if (data.containsKey('fecha')) {
      context.handle(
        _fechaMeta,
        fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta),
      );
    }
    if (data.containsKey('jornada')) {
      context.handle(
        _jornadaMeta,
        jornada.isAcceptableOrUnknown(data['jornada']!, _jornadaMeta),
      );
    } else if (isInserting) {
      context.missing(_jornadaMeta);
    }
    if (data.containsKey('usuario_id')) {
      context.handle(
        _usuarioIdMeta,
        usuarioId.isAcceptableOrUnknown(data['usuario_id']!, _usuarioIdMeta),
      );
    }
    if (data.containsKey('costo_unitario')) {
      context.handle(
        _costoUnitarioMeta,
        costoUnitario.isAcceptableOrUnknown(
          data['costo_unitario']!,
          _costoUnitarioMeta,
        ),
      );
    }
    if (data.containsKey('nota')) {
      context.handle(
        _notaMeta,
        nota.isAcceptableOrUnknown(data['nota']!, _notaMeta),
      );
    }
    if (data.containsKey('referencia_id')) {
      context.handle(
        _referenciaIdMeta,
        referenciaId.isAcceptableOrUnknown(
          data['referencia_id']!,
          _referenciaIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Movimiento map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Movimiento(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado_en'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}actualizado_en'],
      )!,
      eliminadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}eliminado_en'],
      ),
      pendienteSync: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pendiente_sync'],
      )!,
      productoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}producto_id'],
      )!,
      tipo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo'],
      )!,
      cantidad: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cantidad'],
      )!,
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha'],
      )!,
      jornada: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}jornada'],
      )!,
      usuarioId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usuario_id'],
      ),
      costoUnitario: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}costo_unitario'],
      ),
      nota: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nota'],
      ),
      referenciaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}referencia_id'],
      ),
    );
  }

  @override
  $MovimientosTable createAlias(String alias) {
    return $MovimientosTable(attachedDatabase, alias);
  }
}

class Movimiento extends DataClass implements Insertable<Movimiento> {
  final String id;
  final DateTime creadoEn;
  final DateTime actualizadoEn;
  final DateTime? eliminadoEn;
  final bool pendienteSync;
  final String productoId;

  /// Ver TipoMovimiento en features/inventario/tipo_movimiento.dart.
  final String tipo;

  /// Positiva si entran unidades, negativa si salen.
  final int cantidad;
  final DateTime fecha;

  /// La noche a la que pertenece (según la hora de corte).
  final DateTime jornada;
  final String? usuarioId;

  /// Costo de una unidad en el momento del movimiento.
  final int? costoUnitario;
  final String? nota;

  /// Compra, salida o cierre del que viene este movimiento (módulos 4 a 6).
  final String? referenciaId;
  const Movimiento({
    required this.id,
    required this.creadoEn,
    required this.actualizadoEn,
    this.eliminadoEn,
    required this.pendienteSync,
    required this.productoId,
    required this.tipo,
    required this.cantidad,
    required this.fecha,
    required this.jornada,
    this.usuarioId,
    this.costoUnitario,
    this.nota,
    this.referenciaId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['creado_en'] = Variable<DateTime>(creadoEn);
    map['actualizado_en'] = Variable<DateTime>(actualizadoEn);
    if (!nullToAbsent || eliminadoEn != null) {
      map['eliminado_en'] = Variable<DateTime>(eliminadoEn);
    }
    map['pendiente_sync'] = Variable<bool>(pendienteSync);
    map['producto_id'] = Variable<String>(productoId);
    map['tipo'] = Variable<String>(tipo);
    map['cantidad'] = Variable<int>(cantidad);
    map['fecha'] = Variable<DateTime>(fecha);
    map['jornada'] = Variable<DateTime>(jornada);
    if (!nullToAbsent || usuarioId != null) {
      map['usuario_id'] = Variable<String>(usuarioId);
    }
    if (!nullToAbsent || costoUnitario != null) {
      map['costo_unitario'] = Variable<int>(costoUnitario);
    }
    if (!nullToAbsent || nota != null) {
      map['nota'] = Variable<String>(nota);
    }
    if (!nullToAbsent || referenciaId != null) {
      map['referencia_id'] = Variable<String>(referenciaId);
    }
    return map;
  }

  MovimientosCompanion toCompanion(bool nullToAbsent) {
    return MovimientosCompanion(
      id: Value(id),
      creadoEn: Value(creadoEn),
      actualizadoEn: Value(actualizadoEn),
      eliminadoEn: eliminadoEn == null && nullToAbsent
          ? const Value.absent()
          : Value(eliminadoEn),
      pendienteSync: Value(pendienteSync),
      productoId: Value(productoId),
      tipo: Value(tipo),
      cantidad: Value(cantidad),
      fecha: Value(fecha),
      jornada: Value(jornada),
      usuarioId: usuarioId == null && nullToAbsent
          ? const Value.absent()
          : Value(usuarioId),
      costoUnitario: costoUnitario == null && nullToAbsent
          ? const Value.absent()
          : Value(costoUnitario),
      nota: nota == null && nullToAbsent ? const Value.absent() : Value(nota),
      referenciaId: referenciaId == null && nullToAbsent
          ? const Value.absent()
          : Value(referenciaId),
    );
  }

  factory Movimiento.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Movimiento(
      id: serializer.fromJson<String>(json['id']),
      creadoEn: serializer.fromJson<DateTime>(json['creadoEn']),
      actualizadoEn: serializer.fromJson<DateTime>(json['actualizadoEn']),
      eliminadoEn: serializer.fromJson<DateTime?>(json['eliminadoEn']),
      pendienteSync: serializer.fromJson<bool>(json['pendienteSync']),
      productoId: serializer.fromJson<String>(json['productoId']),
      tipo: serializer.fromJson<String>(json['tipo']),
      cantidad: serializer.fromJson<int>(json['cantidad']),
      fecha: serializer.fromJson<DateTime>(json['fecha']),
      jornada: serializer.fromJson<DateTime>(json['jornada']),
      usuarioId: serializer.fromJson<String?>(json['usuarioId']),
      costoUnitario: serializer.fromJson<int?>(json['costoUnitario']),
      nota: serializer.fromJson<String?>(json['nota']),
      referenciaId: serializer.fromJson<String?>(json['referenciaId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'creadoEn': serializer.toJson<DateTime>(creadoEn),
      'actualizadoEn': serializer.toJson<DateTime>(actualizadoEn),
      'eliminadoEn': serializer.toJson<DateTime?>(eliminadoEn),
      'pendienteSync': serializer.toJson<bool>(pendienteSync),
      'productoId': serializer.toJson<String>(productoId),
      'tipo': serializer.toJson<String>(tipo),
      'cantidad': serializer.toJson<int>(cantidad),
      'fecha': serializer.toJson<DateTime>(fecha),
      'jornada': serializer.toJson<DateTime>(jornada),
      'usuarioId': serializer.toJson<String?>(usuarioId),
      'costoUnitario': serializer.toJson<int?>(costoUnitario),
      'nota': serializer.toJson<String?>(nota),
      'referenciaId': serializer.toJson<String?>(referenciaId),
    };
  }

  Movimiento copyWith({
    String? id,
    DateTime? creadoEn,
    DateTime? actualizadoEn,
    Value<DateTime?> eliminadoEn = const Value.absent(),
    bool? pendienteSync,
    String? productoId,
    String? tipo,
    int? cantidad,
    DateTime? fecha,
    DateTime? jornada,
    Value<String?> usuarioId = const Value.absent(),
    Value<int?> costoUnitario = const Value.absent(),
    Value<String?> nota = const Value.absent(),
    Value<String?> referenciaId = const Value.absent(),
  }) => Movimiento(
    id: id ?? this.id,
    creadoEn: creadoEn ?? this.creadoEn,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
    eliminadoEn: eliminadoEn.present ? eliminadoEn.value : this.eliminadoEn,
    pendienteSync: pendienteSync ?? this.pendienteSync,
    productoId: productoId ?? this.productoId,
    tipo: tipo ?? this.tipo,
    cantidad: cantidad ?? this.cantidad,
    fecha: fecha ?? this.fecha,
    jornada: jornada ?? this.jornada,
    usuarioId: usuarioId.present ? usuarioId.value : this.usuarioId,
    costoUnitario: costoUnitario.present
        ? costoUnitario.value
        : this.costoUnitario,
    nota: nota.present ? nota.value : this.nota,
    referenciaId: referenciaId.present ? referenciaId.value : this.referenciaId,
  );
  Movimiento copyWithCompanion(MovimientosCompanion data) {
    return Movimiento(
      id: data.id.present ? data.id.value : this.id,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      actualizadoEn: data.actualizadoEn.present
          ? data.actualizadoEn.value
          : this.actualizadoEn,
      eliminadoEn: data.eliminadoEn.present
          ? data.eliminadoEn.value
          : this.eliminadoEn,
      pendienteSync: data.pendienteSync.present
          ? data.pendienteSync.value
          : this.pendienteSync,
      productoId: data.productoId.present
          ? data.productoId.value
          : this.productoId,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      cantidad: data.cantidad.present ? data.cantidad.value : this.cantidad,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
      jornada: data.jornada.present ? data.jornada.value : this.jornada,
      usuarioId: data.usuarioId.present ? data.usuarioId.value : this.usuarioId,
      costoUnitario: data.costoUnitario.present
          ? data.costoUnitario.value
          : this.costoUnitario,
      nota: data.nota.present ? data.nota.value : this.nota,
      referenciaId: data.referenciaId.present
          ? data.referenciaId.value
          : this.referenciaId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Movimiento(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('pendienteSync: $pendienteSync, ')
          ..write('productoId: $productoId, ')
          ..write('tipo: $tipo, ')
          ..write('cantidad: $cantidad, ')
          ..write('fecha: $fecha, ')
          ..write('jornada: $jornada, ')
          ..write('usuarioId: $usuarioId, ')
          ..write('costoUnitario: $costoUnitario, ')
          ..write('nota: $nota, ')
          ..write('referenciaId: $referenciaId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    pendienteSync,
    productoId,
    tipo,
    cantidad,
    fecha,
    jornada,
    usuarioId,
    costoUnitario,
    nota,
    referenciaId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Movimiento &&
          other.id == this.id &&
          other.creadoEn == this.creadoEn &&
          other.actualizadoEn == this.actualizadoEn &&
          other.eliminadoEn == this.eliminadoEn &&
          other.pendienteSync == this.pendienteSync &&
          other.productoId == this.productoId &&
          other.tipo == this.tipo &&
          other.cantidad == this.cantidad &&
          other.fecha == this.fecha &&
          other.jornada == this.jornada &&
          other.usuarioId == this.usuarioId &&
          other.costoUnitario == this.costoUnitario &&
          other.nota == this.nota &&
          other.referenciaId == this.referenciaId);
}

class MovimientosCompanion extends UpdateCompanion<Movimiento> {
  final Value<String> id;
  final Value<DateTime> creadoEn;
  final Value<DateTime> actualizadoEn;
  final Value<DateTime?> eliminadoEn;
  final Value<bool> pendienteSync;
  final Value<String> productoId;
  final Value<String> tipo;
  final Value<int> cantidad;
  final Value<DateTime> fecha;
  final Value<DateTime> jornada;
  final Value<String?> usuarioId;
  final Value<int?> costoUnitario;
  final Value<String?> nota;
  final Value<String?> referenciaId;
  final Value<int> rowid;
  const MovimientosCompanion({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.pendienteSync = const Value.absent(),
    this.productoId = const Value.absent(),
    this.tipo = const Value.absent(),
    this.cantidad = const Value.absent(),
    this.fecha = const Value.absent(),
    this.jornada = const Value.absent(),
    this.usuarioId = const Value.absent(),
    this.costoUnitario = const Value.absent(),
    this.nota = const Value.absent(),
    this.referenciaId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MovimientosCompanion.insert({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.pendienteSync = const Value.absent(),
    required String productoId,
    required String tipo,
    required int cantidad,
    this.fecha = const Value.absent(),
    required DateTime jornada,
    this.usuarioId = const Value.absent(),
    this.costoUnitario = const Value.absent(),
    this.nota = const Value.absent(),
    this.referenciaId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : productoId = Value(productoId),
       tipo = Value(tipo),
       cantidad = Value(cantidad),
       jornada = Value(jornada);
  static Insertable<Movimiento> custom({
    Expression<String>? id,
    Expression<DateTime>? creadoEn,
    Expression<DateTime>? actualizadoEn,
    Expression<DateTime>? eliminadoEn,
    Expression<bool>? pendienteSync,
    Expression<String>? productoId,
    Expression<String>? tipo,
    Expression<int>? cantidad,
    Expression<DateTime>? fecha,
    Expression<DateTime>? jornada,
    Expression<String>? usuarioId,
    Expression<int>? costoUnitario,
    Expression<String>? nota,
    Expression<String>? referenciaId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (eliminadoEn != null) 'eliminado_en': eliminadoEn,
      if (pendienteSync != null) 'pendiente_sync': pendienteSync,
      if (productoId != null) 'producto_id': productoId,
      if (tipo != null) 'tipo': tipo,
      if (cantidad != null) 'cantidad': cantidad,
      if (fecha != null) 'fecha': fecha,
      if (jornada != null) 'jornada': jornada,
      if (usuarioId != null) 'usuario_id': usuarioId,
      if (costoUnitario != null) 'costo_unitario': costoUnitario,
      if (nota != null) 'nota': nota,
      if (referenciaId != null) 'referencia_id': referenciaId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MovimientosCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? creadoEn,
    Value<DateTime>? actualizadoEn,
    Value<DateTime?>? eliminadoEn,
    Value<bool>? pendienteSync,
    Value<String>? productoId,
    Value<String>? tipo,
    Value<int>? cantidad,
    Value<DateTime>? fecha,
    Value<DateTime>? jornada,
    Value<String?>? usuarioId,
    Value<int?>? costoUnitario,
    Value<String?>? nota,
    Value<String?>? referenciaId,
    Value<int>? rowid,
  }) {
    return MovimientosCompanion(
      id: id ?? this.id,
      creadoEn: creadoEn ?? this.creadoEn,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      eliminadoEn: eliminadoEn ?? this.eliminadoEn,
      pendienteSync: pendienteSync ?? this.pendienteSync,
      productoId: productoId ?? this.productoId,
      tipo: tipo ?? this.tipo,
      cantidad: cantidad ?? this.cantidad,
      fecha: fecha ?? this.fecha,
      jornada: jornada ?? this.jornada,
      usuarioId: usuarioId ?? this.usuarioId,
      costoUnitario: costoUnitario ?? this.costoUnitario,
      nota: nota ?? this.nota,
      referenciaId: referenciaId ?? this.referenciaId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<DateTime>(creadoEn.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<DateTime>(actualizadoEn.value);
    }
    if (eliminadoEn.present) {
      map['eliminado_en'] = Variable<DateTime>(eliminadoEn.value);
    }
    if (pendienteSync.present) {
      map['pendiente_sync'] = Variable<bool>(pendienteSync.value);
    }
    if (productoId.present) {
      map['producto_id'] = Variable<String>(productoId.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(tipo.value);
    }
    if (cantidad.present) {
      map['cantidad'] = Variable<int>(cantidad.value);
    }
    if (fecha.present) {
      map['fecha'] = Variable<DateTime>(fecha.value);
    }
    if (jornada.present) {
      map['jornada'] = Variable<DateTime>(jornada.value);
    }
    if (usuarioId.present) {
      map['usuario_id'] = Variable<String>(usuarioId.value);
    }
    if (costoUnitario.present) {
      map['costo_unitario'] = Variable<int>(costoUnitario.value);
    }
    if (nota.present) {
      map['nota'] = Variable<String>(nota.value);
    }
    if (referenciaId.present) {
      map['referencia_id'] = Variable<String>(referenciaId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MovimientosCompanion(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('pendienteSync: $pendienteSync, ')
          ..write('productoId: $productoId, ')
          ..write('tipo: $tipo, ')
          ..write('cantidad: $cantidad, ')
          ..write('fecha: $fecha, ')
          ..write('jornada: $jornada, ')
          ..write('usuarioId: $usuarioId, ')
          ..write('costoUnitario: $costoUnitario, ')
          ..write('nota: $nota, ')
          ..write('referenciaId: $referenciaId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProveedoresTable extends Proveedores
    with TableInfo<$ProveedoresTable, Proveedor> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProveedoresTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nuevoId,
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> creadoEn = GeneratedColumn<DateTime>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta(
    'actualizadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> actualizadoEn =
      GeneratedColumn<DateTime>(
        'actualizado_en',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
        clientDefault: DateTime.now,
      );
  static const VerificationMeta _eliminadoEnMeta = const VerificationMeta(
    'eliminadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> eliminadoEn = GeneratedColumn<DateTime>(
    'eliminado_en',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pendienteSyncMeta = const VerificationMeta(
    'pendienteSync',
  );
  @override
  late final GeneratedColumn<bool> pendienteSync = GeneratedColumn<bool>(
    'pendiente_sync',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pendiente_sync" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _telefonoMeta = const VerificationMeta(
    'telefono',
  );
  @override
  late final GeneratedColumn<String> telefono = GeneratedColumn<String>(
    'telefono',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nitMeta = const VerificationMeta('nit');
  @override
  late final GeneratedColumn<String> nit = GeneratedColumn<String>(
    'nit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notasMeta = const VerificationMeta('notas');
  @override
  late final GeneratedColumn<String> notas = GeneratedColumn<String>(
    'notas',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activoMeta = const VerificationMeta('activo');
  @override
  late final GeneratedColumn<bool> activo = GeneratedColumn<bool>(
    'activo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("activo" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    pendienteSync,
    nombre,
    telefono,
    nit,
    notas,
    activo,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'proveedores';
  @override
  VerificationContext validateIntegrity(
    Insertable<Proveedor> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(
          data['actualizado_en']!,
          _actualizadoEnMeta,
        ),
      );
    }
    if (data.containsKey('eliminado_en')) {
      context.handle(
        _eliminadoEnMeta,
        eliminadoEn.isAcceptableOrUnknown(
          data['eliminado_en']!,
          _eliminadoEnMeta,
        ),
      );
    }
    if (data.containsKey('pendiente_sync')) {
      context.handle(
        _pendienteSyncMeta,
        pendienteSync.isAcceptableOrUnknown(
          data['pendiente_sync']!,
          _pendienteSyncMeta,
        ),
      );
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('telefono')) {
      context.handle(
        _telefonoMeta,
        telefono.isAcceptableOrUnknown(data['telefono']!, _telefonoMeta),
      );
    }
    if (data.containsKey('nit')) {
      context.handle(
        _nitMeta,
        nit.isAcceptableOrUnknown(data['nit']!, _nitMeta),
      );
    }
    if (data.containsKey('notas')) {
      context.handle(
        _notasMeta,
        notas.isAcceptableOrUnknown(data['notas']!, _notasMeta),
      );
    }
    if (data.containsKey('activo')) {
      context.handle(
        _activoMeta,
        activo.isAcceptableOrUnknown(data['activo']!, _activoMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Proveedor map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Proveedor(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado_en'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}actualizado_en'],
      )!,
      eliminadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}eliminado_en'],
      ),
      pendienteSync: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pendiente_sync'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      telefono: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}telefono'],
      ),
      nit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nit'],
      ),
      notas: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notas'],
      ),
      activo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}activo'],
      )!,
    );
  }

  @override
  $ProveedoresTable createAlias(String alias) {
    return $ProveedoresTable(attachedDatabase, alias);
  }
}

class Proveedor extends DataClass implements Insertable<Proveedor> {
  final String id;
  final DateTime creadoEn;
  final DateTime actualizadoEn;
  final DateTime? eliminadoEn;
  final bool pendienteSync;
  final String nombre;
  final String? telefono;
  final String? nit;
  final String? notas;
  final bool activo;
  const Proveedor({
    required this.id,
    required this.creadoEn,
    required this.actualizadoEn,
    this.eliminadoEn,
    required this.pendienteSync,
    required this.nombre,
    this.telefono,
    this.nit,
    this.notas,
    required this.activo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['creado_en'] = Variable<DateTime>(creadoEn);
    map['actualizado_en'] = Variable<DateTime>(actualizadoEn);
    if (!nullToAbsent || eliminadoEn != null) {
      map['eliminado_en'] = Variable<DateTime>(eliminadoEn);
    }
    map['pendiente_sync'] = Variable<bool>(pendienteSync);
    map['nombre'] = Variable<String>(nombre);
    if (!nullToAbsent || telefono != null) {
      map['telefono'] = Variable<String>(telefono);
    }
    if (!nullToAbsent || nit != null) {
      map['nit'] = Variable<String>(nit);
    }
    if (!nullToAbsent || notas != null) {
      map['notas'] = Variable<String>(notas);
    }
    map['activo'] = Variable<bool>(activo);
    return map;
  }

  ProveedoresCompanion toCompanion(bool nullToAbsent) {
    return ProveedoresCompanion(
      id: Value(id),
      creadoEn: Value(creadoEn),
      actualizadoEn: Value(actualizadoEn),
      eliminadoEn: eliminadoEn == null && nullToAbsent
          ? const Value.absent()
          : Value(eliminadoEn),
      pendienteSync: Value(pendienteSync),
      nombre: Value(nombre),
      telefono: telefono == null && nullToAbsent
          ? const Value.absent()
          : Value(telefono),
      nit: nit == null && nullToAbsent ? const Value.absent() : Value(nit),
      notas: notas == null && nullToAbsent
          ? const Value.absent()
          : Value(notas),
      activo: Value(activo),
    );
  }

  factory Proveedor.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Proveedor(
      id: serializer.fromJson<String>(json['id']),
      creadoEn: serializer.fromJson<DateTime>(json['creadoEn']),
      actualizadoEn: serializer.fromJson<DateTime>(json['actualizadoEn']),
      eliminadoEn: serializer.fromJson<DateTime?>(json['eliminadoEn']),
      pendienteSync: serializer.fromJson<bool>(json['pendienteSync']),
      nombre: serializer.fromJson<String>(json['nombre']),
      telefono: serializer.fromJson<String?>(json['telefono']),
      nit: serializer.fromJson<String?>(json['nit']),
      notas: serializer.fromJson<String?>(json['notas']),
      activo: serializer.fromJson<bool>(json['activo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'creadoEn': serializer.toJson<DateTime>(creadoEn),
      'actualizadoEn': serializer.toJson<DateTime>(actualizadoEn),
      'eliminadoEn': serializer.toJson<DateTime?>(eliminadoEn),
      'pendienteSync': serializer.toJson<bool>(pendienteSync),
      'nombre': serializer.toJson<String>(nombre),
      'telefono': serializer.toJson<String?>(telefono),
      'nit': serializer.toJson<String?>(nit),
      'notas': serializer.toJson<String?>(notas),
      'activo': serializer.toJson<bool>(activo),
    };
  }

  Proveedor copyWith({
    String? id,
    DateTime? creadoEn,
    DateTime? actualizadoEn,
    Value<DateTime?> eliminadoEn = const Value.absent(),
    bool? pendienteSync,
    String? nombre,
    Value<String?> telefono = const Value.absent(),
    Value<String?> nit = const Value.absent(),
    Value<String?> notas = const Value.absent(),
    bool? activo,
  }) => Proveedor(
    id: id ?? this.id,
    creadoEn: creadoEn ?? this.creadoEn,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
    eliminadoEn: eliminadoEn.present ? eliminadoEn.value : this.eliminadoEn,
    pendienteSync: pendienteSync ?? this.pendienteSync,
    nombre: nombre ?? this.nombre,
    telefono: telefono.present ? telefono.value : this.telefono,
    nit: nit.present ? nit.value : this.nit,
    notas: notas.present ? notas.value : this.notas,
    activo: activo ?? this.activo,
  );
  Proveedor copyWithCompanion(ProveedoresCompanion data) {
    return Proveedor(
      id: data.id.present ? data.id.value : this.id,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      actualizadoEn: data.actualizadoEn.present
          ? data.actualizadoEn.value
          : this.actualizadoEn,
      eliminadoEn: data.eliminadoEn.present
          ? data.eliminadoEn.value
          : this.eliminadoEn,
      pendienteSync: data.pendienteSync.present
          ? data.pendienteSync.value
          : this.pendienteSync,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      telefono: data.telefono.present ? data.telefono.value : this.telefono,
      nit: data.nit.present ? data.nit.value : this.nit,
      notas: data.notas.present ? data.notas.value : this.notas,
      activo: data.activo.present ? data.activo.value : this.activo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Proveedor(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('pendienteSync: $pendienteSync, ')
          ..write('nombre: $nombre, ')
          ..write('telefono: $telefono, ')
          ..write('nit: $nit, ')
          ..write('notas: $notas, ')
          ..write('activo: $activo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    pendienteSync,
    nombre,
    telefono,
    nit,
    notas,
    activo,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Proveedor &&
          other.id == this.id &&
          other.creadoEn == this.creadoEn &&
          other.actualizadoEn == this.actualizadoEn &&
          other.eliminadoEn == this.eliminadoEn &&
          other.pendienteSync == this.pendienteSync &&
          other.nombre == this.nombre &&
          other.telefono == this.telefono &&
          other.nit == this.nit &&
          other.notas == this.notas &&
          other.activo == this.activo);
}

class ProveedoresCompanion extends UpdateCompanion<Proveedor> {
  final Value<String> id;
  final Value<DateTime> creadoEn;
  final Value<DateTime> actualizadoEn;
  final Value<DateTime?> eliminadoEn;
  final Value<bool> pendienteSync;
  final Value<String> nombre;
  final Value<String?> telefono;
  final Value<String?> nit;
  final Value<String?> notas;
  final Value<bool> activo;
  final Value<int> rowid;
  const ProveedoresCompanion({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.pendienteSync = const Value.absent(),
    this.nombre = const Value.absent(),
    this.telefono = const Value.absent(),
    this.nit = const Value.absent(),
    this.notas = const Value.absent(),
    this.activo = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProveedoresCompanion.insert({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.pendienteSync = const Value.absent(),
    required String nombre,
    this.telefono = const Value.absent(),
    this.nit = const Value.absent(),
    this.notas = const Value.absent(),
    this.activo = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : nombre = Value(nombre);
  static Insertable<Proveedor> custom({
    Expression<String>? id,
    Expression<DateTime>? creadoEn,
    Expression<DateTime>? actualizadoEn,
    Expression<DateTime>? eliminadoEn,
    Expression<bool>? pendienteSync,
    Expression<String>? nombre,
    Expression<String>? telefono,
    Expression<String>? nit,
    Expression<String>? notas,
    Expression<bool>? activo,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (eliminadoEn != null) 'eliminado_en': eliminadoEn,
      if (pendienteSync != null) 'pendiente_sync': pendienteSync,
      if (nombre != null) 'nombre': nombre,
      if (telefono != null) 'telefono': telefono,
      if (nit != null) 'nit': nit,
      if (notas != null) 'notas': notas,
      if (activo != null) 'activo': activo,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProveedoresCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? creadoEn,
    Value<DateTime>? actualizadoEn,
    Value<DateTime?>? eliminadoEn,
    Value<bool>? pendienteSync,
    Value<String>? nombre,
    Value<String?>? telefono,
    Value<String?>? nit,
    Value<String?>? notas,
    Value<bool>? activo,
    Value<int>? rowid,
  }) {
    return ProveedoresCompanion(
      id: id ?? this.id,
      creadoEn: creadoEn ?? this.creadoEn,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      eliminadoEn: eliminadoEn ?? this.eliminadoEn,
      pendienteSync: pendienteSync ?? this.pendienteSync,
      nombre: nombre ?? this.nombre,
      telefono: telefono ?? this.telefono,
      nit: nit ?? this.nit,
      notas: notas ?? this.notas,
      activo: activo ?? this.activo,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<DateTime>(creadoEn.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<DateTime>(actualizadoEn.value);
    }
    if (eliminadoEn.present) {
      map['eliminado_en'] = Variable<DateTime>(eliminadoEn.value);
    }
    if (pendienteSync.present) {
      map['pendiente_sync'] = Variable<bool>(pendienteSync.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (telefono.present) {
      map['telefono'] = Variable<String>(telefono.value);
    }
    if (nit.present) {
      map['nit'] = Variable<String>(nit.value);
    }
    if (notas.present) {
      map['notas'] = Variable<String>(notas.value);
    }
    if (activo.present) {
      map['activo'] = Variable<bool>(activo.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProveedoresCompanion(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('pendienteSync: $pendienteSync, ')
          ..write('nombre: $nombre, ')
          ..write('telefono: $telefono, ')
          ..write('nit: $nit, ')
          ..write('notas: $notas, ')
          ..write('activo: $activo, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ComprasTable extends Compras with TableInfo<$ComprasTable, Compra> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ComprasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nuevoId,
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> creadoEn = GeneratedColumn<DateTime>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta(
    'actualizadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> actualizadoEn =
      GeneratedColumn<DateTime>(
        'actualizado_en',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
        clientDefault: DateTime.now,
      );
  static const VerificationMeta _eliminadoEnMeta = const VerificationMeta(
    'eliminadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> eliminadoEn = GeneratedColumn<DateTime>(
    'eliminado_en',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pendienteSyncMeta = const VerificationMeta(
    'pendienteSync',
  );
  @override
  late final GeneratedColumn<bool> pendienteSync = GeneratedColumn<bool>(
    'pendiente_sync',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pendiente_sync" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _tipoMeta = const VerificationMeta('tipo');
  @override
  late final GeneratedColumn<String> tipo = GeneratedColumn<String>(
    'tipo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _proveedorIdMeta = const VerificationMeta(
    'proveedorId',
  );
  @override
  late final GeneratedColumn<String> proveedorId = GeneratedColumn<String>(
    'proveedor_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES proveedores (id)',
    ),
  );
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  @override
  late final GeneratedColumn<DateTime> fecha = GeneratedColumn<DateTime>(
    'fecha',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _jornadaMeta = const VerificationMeta(
    'jornada',
  );
  @override
  late final GeneratedColumn<DateTime> jornada = GeneratedColumn<DateTime>(
    'jornada',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _numeroFacturaMeta = const VerificationMeta(
    'numeroFactura',
  );
  @override
  late final GeneratedColumn<String> numeroFactura = GeneratedColumn<String>(
    'numero_factura',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalMeta = const VerificationMeta('total');
  @override
  late final GeneratedColumn<int> total = GeneratedColumn<int>(
    'total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usuarioIdMeta = const VerificationMeta(
    'usuarioId',
  );
  @override
  late final GeneratedColumn<String> usuarioId = GeneratedColumn<String>(
    'usuario_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notaMeta = const VerificationMeta('nota');
  @override
  late final GeneratedColumn<String> nota = GeneratedColumn<String>(
    'nota',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _anuladaMeta = const VerificationMeta(
    'anulada',
  );
  @override
  late final GeneratedColumn<bool> anulada = GeneratedColumn<bool>(
    'anulada',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("anulada" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _motivoAnulacionMeta = const VerificationMeta(
    'motivoAnulacion',
  );
  @override
  late final GeneratedColumn<String> motivoAnulacion = GeneratedColumn<String>(
    'motivo_anulacion',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _anuladaPorMeta = const VerificationMeta(
    'anuladaPor',
  );
  @override
  late final GeneratedColumn<String> anuladaPor = GeneratedColumn<String>(
    'anulada_por',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _anuladaEnMeta = const VerificationMeta(
    'anuladaEn',
  );
  @override
  late final GeneratedColumn<DateTime> anuladaEn = GeneratedColumn<DateTime>(
    'anulada_en',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    pendienteSync,
    tipo,
    proveedorId,
    fecha,
    jornada,
    numeroFactura,
    total,
    usuarioId,
    nota,
    anulada,
    motivoAnulacion,
    anuladaPor,
    anuladaEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'compras';
  @override
  VerificationContext validateIntegrity(
    Insertable<Compra> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(
          data['actualizado_en']!,
          _actualizadoEnMeta,
        ),
      );
    }
    if (data.containsKey('eliminado_en')) {
      context.handle(
        _eliminadoEnMeta,
        eliminadoEn.isAcceptableOrUnknown(
          data['eliminado_en']!,
          _eliminadoEnMeta,
        ),
      );
    }
    if (data.containsKey('pendiente_sync')) {
      context.handle(
        _pendienteSyncMeta,
        pendienteSync.isAcceptableOrUnknown(
          data['pendiente_sync']!,
          _pendienteSyncMeta,
        ),
      );
    }
    if (data.containsKey('tipo')) {
      context.handle(
        _tipoMeta,
        tipo.isAcceptableOrUnknown(data['tipo']!, _tipoMeta),
      );
    } else if (isInserting) {
      context.missing(_tipoMeta);
    }
    if (data.containsKey('proveedor_id')) {
      context.handle(
        _proveedorIdMeta,
        proveedorId.isAcceptableOrUnknown(
          data['proveedor_id']!,
          _proveedorIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_proveedorIdMeta);
    }
    if (data.containsKey('fecha')) {
      context.handle(
        _fechaMeta,
        fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta),
      );
    }
    if (data.containsKey('jornada')) {
      context.handle(
        _jornadaMeta,
        jornada.isAcceptableOrUnknown(data['jornada']!, _jornadaMeta),
      );
    } else if (isInserting) {
      context.missing(_jornadaMeta);
    }
    if (data.containsKey('numero_factura')) {
      context.handle(
        _numeroFacturaMeta,
        numeroFactura.isAcceptableOrUnknown(
          data['numero_factura']!,
          _numeroFacturaMeta,
        ),
      );
    }
    if (data.containsKey('total')) {
      context.handle(
        _totalMeta,
        total.isAcceptableOrUnknown(data['total']!, _totalMeta),
      );
    } else if (isInserting) {
      context.missing(_totalMeta);
    }
    if (data.containsKey('usuario_id')) {
      context.handle(
        _usuarioIdMeta,
        usuarioId.isAcceptableOrUnknown(data['usuario_id']!, _usuarioIdMeta),
      );
    }
    if (data.containsKey('nota')) {
      context.handle(
        _notaMeta,
        nota.isAcceptableOrUnknown(data['nota']!, _notaMeta),
      );
    }
    if (data.containsKey('anulada')) {
      context.handle(
        _anuladaMeta,
        anulada.isAcceptableOrUnknown(data['anulada']!, _anuladaMeta),
      );
    }
    if (data.containsKey('motivo_anulacion')) {
      context.handle(
        _motivoAnulacionMeta,
        motivoAnulacion.isAcceptableOrUnknown(
          data['motivo_anulacion']!,
          _motivoAnulacionMeta,
        ),
      );
    }
    if (data.containsKey('anulada_por')) {
      context.handle(
        _anuladaPorMeta,
        anuladaPor.isAcceptableOrUnknown(data['anulada_por']!, _anuladaPorMeta),
      );
    }
    if (data.containsKey('anulada_en')) {
      context.handle(
        _anuladaEnMeta,
        anuladaEn.isAcceptableOrUnknown(data['anulada_en']!, _anuladaEnMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Compra map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Compra(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado_en'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}actualizado_en'],
      )!,
      eliminadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}eliminado_en'],
      ),
      pendienteSync: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pendiente_sync'],
      )!,
      tipo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo'],
      )!,
      proveedorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}proveedor_id'],
      )!,
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha'],
      )!,
      jornada: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}jornada'],
      )!,
      numeroFactura: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}numero_factura'],
      ),
      total: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total'],
      )!,
      usuarioId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usuario_id'],
      ),
      nota: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nota'],
      ),
      anulada: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}anulada'],
      )!,
      motivoAnulacion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}motivo_anulacion'],
      ),
      anuladaPor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}anulada_por'],
      ),
      anuladaEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}anulada_en'],
      ),
    );
  }

  @override
  $ComprasTable createAlias(String alias) {
    return $ComprasTable(attachedDatabase, alias);
  }
}

class Compra extends DataClass implements Insertable<Compra> {
  final String id;
  final DateTime creadoEn;
  final DateTime actualizadoEn;
  final DateTime? eliminadoEn;
  final bool pendienteSync;

  /// 'compra' o 'devolucion'.
  final String tipo;
  final String proveedorId;
  final DateTime fecha;
  final DateTime jornada;
  final String? numeroFactura;
  final int total;
  final String? usuarioId;
  final String? nota;

  /// Una compra anulada deja de contar: sus movimientos se retiran.
  final bool anulada;
  final String? motivoAnulacion;
  final String? anuladaPor;
  final DateTime? anuladaEn;
  const Compra({
    required this.id,
    required this.creadoEn,
    required this.actualizadoEn,
    this.eliminadoEn,
    required this.pendienteSync,
    required this.tipo,
    required this.proveedorId,
    required this.fecha,
    required this.jornada,
    this.numeroFactura,
    required this.total,
    this.usuarioId,
    this.nota,
    required this.anulada,
    this.motivoAnulacion,
    this.anuladaPor,
    this.anuladaEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['creado_en'] = Variable<DateTime>(creadoEn);
    map['actualizado_en'] = Variable<DateTime>(actualizadoEn);
    if (!nullToAbsent || eliminadoEn != null) {
      map['eliminado_en'] = Variable<DateTime>(eliminadoEn);
    }
    map['pendiente_sync'] = Variable<bool>(pendienteSync);
    map['tipo'] = Variable<String>(tipo);
    map['proveedor_id'] = Variable<String>(proveedorId);
    map['fecha'] = Variable<DateTime>(fecha);
    map['jornada'] = Variable<DateTime>(jornada);
    if (!nullToAbsent || numeroFactura != null) {
      map['numero_factura'] = Variable<String>(numeroFactura);
    }
    map['total'] = Variable<int>(total);
    if (!nullToAbsent || usuarioId != null) {
      map['usuario_id'] = Variable<String>(usuarioId);
    }
    if (!nullToAbsent || nota != null) {
      map['nota'] = Variable<String>(nota);
    }
    map['anulada'] = Variable<bool>(anulada);
    if (!nullToAbsent || motivoAnulacion != null) {
      map['motivo_anulacion'] = Variable<String>(motivoAnulacion);
    }
    if (!nullToAbsent || anuladaPor != null) {
      map['anulada_por'] = Variable<String>(anuladaPor);
    }
    if (!nullToAbsent || anuladaEn != null) {
      map['anulada_en'] = Variable<DateTime>(anuladaEn);
    }
    return map;
  }

  ComprasCompanion toCompanion(bool nullToAbsent) {
    return ComprasCompanion(
      id: Value(id),
      creadoEn: Value(creadoEn),
      actualizadoEn: Value(actualizadoEn),
      eliminadoEn: eliminadoEn == null && nullToAbsent
          ? const Value.absent()
          : Value(eliminadoEn),
      pendienteSync: Value(pendienteSync),
      tipo: Value(tipo),
      proveedorId: Value(proveedorId),
      fecha: Value(fecha),
      jornada: Value(jornada),
      numeroFactura: numeroFactura == null && nullToAbsent
          ? const Value.absent()
          : Value(numeroFactura),
      total: Value(total),
      usuarioId: usuarioId == null && nullToAbsent
          ? const Value.absent()
          : Value(usuarioId),
      nota: nota == null && nullToAbsent ? const Value.absent() : Value(nota),
      anulada: Value(anulada),
      motivoAnulacion: motivoAnulacion == null && nullToAbsent
          ? const Value.absent()
          : Value(motivoAnulacion),
      anuladaPor: anuladaPor == null && nullToAbsent
          ? const Value.absent()
          : Value(anuladaPor),
      anuladaEn: anuladaEn == null && nullToAbsent
          ? const Value.absent()
          : Value(anuladaEn),
    );
  }

  factory Compra.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Compra(
      id: serializer.fromJson<String>(json['id']),
      creadoEn: serializer.fromJson<DateTime>(json['creadoEn']),
      actualizadoEn: serializer.fromJson<DateTime>(json['actualizadoEn']),
      eliminadoEn: serializer.fromJson<DateTime?>(json['eliminadoEn']),
      pendienteSync: serializer.fromJson<bool>(json['pendienteSync']),
      tipo: serializer.fromJson<String>(json['tipo']),
      proveedorId: serializer.fromJson<String>(json['proveedorId']),
      fecha: serializer.fromJson<DateTime>(json['fecha']),
      jornada: serializer.fromJson<DateTime>(json['jornada']),
      numeroFactura: serializer.fromJson<String?>(json['numeroFactura']),
      total: serializer.fromJson<int>(json['total']),
      usuarioId: serializer.fromJson<String?>(json['usuarioId']),
      nota: serializer.fromJson<String?>(json['nota']),
      anulada: serializer.fromJson<bool>(json['anulada']),
      motivoAnulacion: serializer.fromJson<String?>(json['motivoAnulacion']),
      anuladaPor: serializer.fromJson<String?>(json['anuladaPor']),
      anuladaEn: serializer.fromJson<DateTime?>(json['anuladaEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'creadoEn': serializer.toJson<DateTime>(creadoEn),
      'actualizadoEn': serializer.toJson<DateTime>(actualizadoEn),
      'eliminadoEn': serializer.toJson<DateTime?>(eliminadoEn),
      'pendienteSync': serializer.toJson<bool>(pendienteSync),
      'tipo': serializer.toJson<String>(tipo),
      'proveedorId': serializer.toJson<String>(proveedorId),
      'fecha': serializer.toJson<DateTime>(fecha),
      'jornada': serializer.toJson<DateTime>(jornada),
      'numeroFactura': serializer.toJson<String?>(numeroFactura),
      'total': serializer.toJson<int>(total),
      'usuarioId': serializer.toJson<String?>(usuarioId),
      'nota': serializer.toJson<String?>(nota),
      'anulada': serializer.toJson<bool>(anulada),
      'motivoAnulacion': serializer.toJson<String?>(motivoAnulacion),
      'anuladaPor': serializer.toJson<String?>(anuladaPor),
      'anuladaEn': serializer.toJson<DateTime?>(anuladaEn),
    };
  }

  Compra copyWith({
    String? id,
    DateTime? creadoEn,
    DateTime? actualizadoEn,
    Value<DateTime?> eliminadoEn = const Value.absent(),
    bool? pendienteSync,
    String? tipo,
    String? proveedorId,
    DateTime? fecha,
    DateTime? jornada,
    Value<String?> numeroFactura = const Value.absent(),
    int? total,
    Value<String?> usuarioId = const Value.absent(),
    Value<String?> nota = const Value.absent(),
    bool? anulada,
    Value<String?> motivoAnulacion = const Value.absent(),
    Value<String?> anuladaPor = const Value.absent(),
    Value<DateTime?> anuladaEn = const Value.absent(),
  }) => Compra(
    id: id ?? this.id,
    creadoEn: creadoEn ?? this.creadoEn,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
    eliminadoEn: eliminadoEn.present ? eliminadoEn.value : this.eliminadoEn,
    pendienteSync: pendienteSync ?? this.pendienteSync,
    tipo: tipo ?? this.tipo,
    proveedorId: proveedorId ?? this.proveedorId,
    fecha: fecha ?? this.fecha,
    jornada: jornada ?? this.jornada,
    numeroFactura: numeroFactura.present
        ? numeroFactura.value
        : this.numeroFactura,
    total: total ?? this.total,
    usuarioId: usuarioId.present ? usuarioId.value : this.usuarioId,
    nota: nota.present ? nota.value : this.nota,
    anulada: anulada ?? this.anulada,
    motivoAnulacion: motivoAnulacion.present
        ? motivoAnulacion.value
        : this.motivoAnulacion,
    anuladaPor: anuladaPor.present ? anuladaPor.value : this.anuladaPor,
    anuladaEn: anuladaEn.present ? anuladaEn.value : this.anuladaEn,
  );
  Compra copyWithCompanion(ComprasCompanion data) {
    return Compra(
      id: data.id.present ? data.id.value : this.id,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      actualizadoEn: data.actualizadoEn.present
          ? data.actualizadoEn.value
          : this.actualizadoEn,
      eliminadoEn: data.eliminadoEn.present
          ? data.eliminadoEn.value
          : this.eliminadoEn,
      pendienteSync: data.pendienteSync.present
          ? data.pendienteSync.value
          : this.pendienteSync,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      proveedorId: data.proveedorId.present
          ? data.proveedorId.value
          : this.proveedorId,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
      jornada: data.jornada.present ? data.jornada.value : this.jornada,
      numeroFactura: data.numeroFactura.present
          ? data.numeroFactura.value
          : this.numeroFactura,
      total: data.total.present ? data.total.value : this.total,
      usuarioId: data.usuarioId.present ? data.usuarioId.value : this.usuarioId,
      nota: data.nota.present ? data.nota.value : this.nota,
      anulada: data.anulada.present ? data.anulada.value : this.anulada,
      motivoAnulacion: data.motivoAnulacion.present
          ? data.motivoAnulacion.value
          : this.motivoAnulacion,
      anuladaPor: data.anuladaPor.present
          ? data.anuladaPor.value
          : this.anuladaPor,
      anuladaEn: data.anuladaEn.present ? data.anuladaEn.value : this.anuladaEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Compra(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('pendienteSync: $pendienteSync, ')
          ..write('tipo: $tipo, ')
          ..write('proveedorId: $proveedorId, ')
          ..write('fecha: $fecha, ')
          ..write('jornada: $jornada, ')
          ..write('numeroFactura: $numeroFactura, ')
          ..write('total: $total, ')
          ..write('usuarioId: $usuarioId, ')
          ..write('nota: $nota, ')
          ..write('anulada: $anulada, ')
          ..write('motivoAnulacion: $motivoAnulacion, ')
          ..write('anuladaPor: $anuladaPor, ')
          ..write('anuladaEn: $anuladaEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    pendienteSync,
    tipo,
    proveedorId,
    fecha,
    jornada,
    numeroFactura,
    total,
    usuarioId,
    nota,
    anulada,
    motivoAnulacion,
    anuladaPor,
    anuladaEn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Compra &&
          other.id == this.id &&
          other.creadoEn == this.creadoEn &&
          other.actualizadoEn == this.actualizadoEn &&
          other.eliminadoEn == this.eliminadoEn &&
          other.pendienteSync == this.pendienteSync &&
          other.tipo == this.tipo &&
          other.proveedorId == this.proveedorId &&
          other.fecha == this.fecha &&
          other.jornada == this.jornada &&
          other.numeroFactura == this.numeroFactura &&
          other.total == this.total &&
          other.usuarioId == this.usuarioId &&
          other.nota == this.nota &&
          other.anulada == this.anulada &&
          other.motivoAnulacion == this.motivoAnulacion &&
          other.anuladaPor == this.anuladaPor &&
          other.anuladaEn == this.anuladaEn);
}

class ComprasCompanion extends UpdateCompanion<Compra> {
  final Value<String> id;
  final Value<DateTime> creadoEn;
  final Value<DateTime> actualizadoEn;
  final Value<DateTime?> eliminadoEn;
  final Value<bool> pendienteSync;
  final Value<String> tipo;
  final Value<String> proveedorId;
  final Value<DateTime> fecha;
  final Value<DateTime> jornada;
  final Value<String?> numeroFactura;
  final Value<int> total;
  final Value<String?> usuarioId;
  final Value<String?> nota;
  final Value<bool> anulada;
  final Value<String?> motivoAnulacion;
  final Value<String?> anuladaPor;
  final Value<DateTime?> anuladaEn;
  final Value<int> rowid;
  const ComprasCompanion({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.pendienteSync = const Value.absent(),
    this.tipo = const Value.absent(),
    this.proveedorId = const Value.absent(),
    this.fecha = const Value.absent(),
    this.jornada = const Value.absent(),
    this.numeroFactura = const Value.absent(),
    this.total = const Value.absent(),
    this.usuarioId = const Value.absent(),
    this.nota = const Value.absent(),
    this.anulada = const Value.absent(),
    this.motivoAnulacion = const Value.absent(),
    this.anuladaPor = const Value.absent(),
    this.anuladaEn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ComprasCompanion.insert({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.pendienteSync = const Value.absent(),
    required String tipo,
    required String proveedorId,
    this.fecha = const Value.absent(),
    required DateTime jornada,
    this.numeroFactura = const Value.absent(),
    required int total,
    this.usuarioId = const Value.absent(),
    this.nota = const Value.absent(),
    this.anulada = const Value.absent(),
    this.motivoAnulacion = const Value.absent(),
    this.anuladaPor = const Value.absent(),
    this.anuladaEn = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : tipo = Value(tipo),
       proveedorId = Value(proveedorId),
       jornada = Value(jornada),
       total = Value(total);
  static Insertable<Compra> custom({
    Expression<String>? id,
    Expression<DateTime>? creadoEn,
    Expression<DateTime>? actualizadoEn,
    Expression<DateTime>? eliminadoEn,
    Expression<bool>? pendienteSync,
    Expression<String>? tipo,
    Expression<String>? proveedorId,
    Expression<DateTime>? fecha,
    Expression<DateTime>? jornada,
    Expression<String>? numeroFactura,
    Expression<int>? total,
    Expression<String>? usuarioId,
    Expression<String>? nota,
    Expression<bool>? anulada,
    Expression<String>? motivoAnulacion,
    Expression<String>? anuladaPor,
    Expression<DateTime>? anuladaEn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (eliminadoEn != null) 'eliminado_en': eliminadoEn,
      if (pendienteSync != null) 'pendiente_sync': pendienteSync,
      if (tipo != null) 'tipo': tipo,
      if (proveedorId != null) 'proveedor_id': proveedorId,
      if (fecha != null) 'fecha': fecha,
      if (jornada != null) 'jornada': jornada,
      if (numeroFactura != null) 'numero_factura': numeroFactura,
      if (total != null) 'total': total,
      if (usuarioId != null) 'usuario_id': usuarioId,
      if (nota != null) 'nota': nota,
      if (anulada != null) 'anulada': anulada,
      if (motivoAnulacion != null) 'motivo_anulacion': motivoAnulacion,
      if (anuladaPor != null) 'anulada_por': anuladaPor,
      if (anuladaEn != null) 'anulada_en': anuladaEn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ComprasCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? creadoEn,
    Value<DateTime>? actualizadoEn,
    Value<DateTime?>? eliminadoEn,
    Value<bool>? pendienteSync,
    Value<String>? tipo,
    Value<String>? proveedorId,
    Value<DateTime>? fecha,
    Value<DateTime>? jornada,
    Value<String?>? numeroFactura,
    Value<int>? total,
    Value<String?>? usuarioId,
    Value<String?>? nota,
    Value<bool>? anulada,
    Value<String?>? motivoAnulacion,
    Value<String?>? anuladaPor,
    Value<DateTime?>? anuladaEn,
    Value<int>? rowid,
  }) {
    return ComprasCompanion(
      id: id ?? this.id,
      creadoEn: creadoEn ?? this.creadoEn,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      eliminadoEn: eliminadoEn ?? this.eliminadoEn,
      pendienteSync: pendienteSync ?? this.pendienteSync,
      tipo: tipo ?? this.tipo,
      proveedorId: proveedorId ?? this.proveedorId,
      fecha: fecha ?? this.fecha,
      jornada: jornada ?? this.jornada,
      numeroFactura: numeroFactura ?? this.numeroFactura,
      total: total ?? this.total,
      usuarioId: usuarioId ?? this.usuarioId,
      nota: nota ?? this.nota,
      anulada: anulada ?? this.anulada,
      motivoAnulacion: motivoAnulacion ?? this.motivoAnulacion,
      anuladaPor: anuladaPor ?? this.anuladaPor,
      anuladaEn: anuladaEn ?? this.anuladaEn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<DateTime>(creadoEn.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<DateTime>(actualizadoEn.value);
    }
    if (eliminadoEn.present) {
      map['eliminado_en'] = Variable<DateTime>(eliminadoEn.value);
    }
    if (pendienteSync.present) {
      map['pendiente_sync'] = Variable<bool>(pendienteSync.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(tipo.value);
    }
    if (proveedorId.present) {
      map['proveedor_id'] = Variable<String>(proveedorId.value);
    }
    if (fecha.present) {
      map['fecha'] = Variable<DateTime>(fecha.value);
    }
    if (jornada.present) {
      map['jornada'] = Variable<DateTime>(jornada.value);
    }
    if (numeroFactura.present) {
      map['numero_factura'] = Variable<String>(numeroFactura.value);
    }
    if (total.present) {
      map['total'] = Variable<int>(total.value);
    }
    if (usuarioId.present) {
      map['usuario_id'] = Variable<String>(usuarioId.value);
    }
    if (nota.present) {
      map['nota'] = Variable<String>(nota.value);
    }
    if (anulada.present) {
      map['anulada'] = Variable<bool>(anulada.value);
    }
    if (motivoAnulacion.present) {
      map['motivo_anulacion'] = Variable<String>(motivoAnulacion.value);
    }
    if (anuladaPor.present) {
      map['anulada_por'] = Variable<String>(anuladaPor.value);
    }
    if (anuladaEn.present) {
      map['anulada_en'] = Variable<DateTime>(anuladaEn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ComprasCompanion(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('pendienteSync: $pendienteSync, ')
          ..write('tipo: $tipo, ')
          ..write('proveedorId: $proveedorId, ')
          ..write('fecha: $fecha, ')
          ..write('jornada: $jornada, ')
          ..write('numeroFactura: $numeroFactura, ')
          ..write('total: $total, ')
          ..write('usuarioId: $usuarioId, ')
          ..write('nota: $nota, ')
          ..write('anulada: $anulada, ')
          ..write('motivoAnulacion: $motivoAnulacion, ')
          ..write('anuladaPor: $anuladaPor, ')
          ..write('anuladaEn: $anuladaEn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LineasCompraTable extends LineasCompra
    with TableInfo<$LineasCompraTable, LineaCompra> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LineasCompraTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nuevoId,
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> creadoEn = GeneratedColumn<DateTime>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta(
    'actualizadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> actualizadoEn =
      GeneratedColumn<DateTime>(
        'actualizado_en',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
        clientDefault: DateTime.now,
      );
  static const VerificationMeta _eliminadoEnMeta = const VerificationMeta(
    'eliminadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> eliminadoEn = GeneratedColumn<DateTime>(
    'eliminado_en',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pendienteSyncMeta = const VerificationMeta(
    'pendienteSync',
  );
  @override
  late final GeneratedColumn<bool> pendienteSync = GeneratedColumn<bool>(
    'pendiente_sync',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pendiente_sync" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _compraIdMeta = const VerificationMeta(
    'compraId',
  );
  @override
  late final GeneratedColumn<String> compraId = GeneratedColumn<String>(
    'compra_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES compras (id)',
    ),
  );
  static const VerificationMeta _productoIdMeta = const VerificationMeta(
    'productoId',
  );
  @override
  late final GeneratedColumn<String> productoId = GeneratedColumn<String>(
    'producto_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES productos (id)',
    ),
  );
  static const VerificationMeta _cajasMeta = const VerificationMeta('cajas');
  @override
  late final GeneratedColumn<int> cajas = GeneratedColumn<int>(
    'cajas',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sueltasMeta = const VerificationMeta(
    'sueltas',
  );
  @override
  late final GeneratedColumn<int> sueltas = GeneratedColumn<int>(
    'sueltas',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unidadesMeta = const VerificationMeta(
    'unidades',
  );
  @override
  late final GeneratedColumn<int> unidades = GeneratedColumn<int>(
    'unidades',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _costoUnitarioMeta = const VerificationMeta(
    'costoUnitario',
  );
  @override
  late final GeneratedColumn<int> costoUnitario = GeneratedColumn<int>(
    'costo_unitario',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subtotalMeta = const VerificationMeta(
    'subtotal',
  );
  @override
  late final GeneratedColumn<int> subtotal = GeneratedColumn<int>(
    'subtotal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _costoAnteriorMeta = const VerificationMeta(
    'costoAnterior',
  );
  @override
  late final GeneratedColumn<int> costoAnterior = GeneratedColumn<int>(
    'costo_anterior',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _costoResultanteMeta = const VerificationMeta(
    'costoResultante',
  );
  @override
  late final GeneratedColumn<int> costoResultante = GeneratedColumn<int>(
    'costo_resultante',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    pendienteSync,
    compraId,
    productoId,
    cajas,
    sueltas,
    unidades,
    costoUnitario,
    subtotal,
    costoAnterior,
    costoResultante,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lineas_compra';
  @override
  VerificationContext validateIntegrity(
    Insertable<LineaCompra> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(
          data['actualizado_en']!,
          _actualizadoEnMeta,
        ),
      );
    }
    if (data.containsKey('eliminado_en')) {
      context.handle(
        _eliminadoEnMeta,
        eliminadoEn.isAcceptableOrUnknown(
          data['eliminado_en']!,
          _eliminadoEnMeta,
        ),
      );
    }
    if (data.containsKey('pendiente_sync')) {
      context.handle(
        _pendienteSyncMeta,
        pendienteSync.isAcceptableOrUnknown(
          data['pendiente_sync']!,
          _pendienteSyncMeta,
        ),
      );
    }
    if (data.containsKey('compra_id')) {
      context.handle(
        _compraIdMeta,
        compraId.isAcceptableOrUnknown(data['compra_id']!, _compraIdMeta),
      );
    } else if (isInserting) {
      context.missing(_compraIdMeta);
    }
    if (data.containsKey('producto_id')) {
      context.handle(
        _productoIdMeta,
        productoId.isAcceptableOrUnknown(data['producto_id']!, _productoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productoIdMeta);
    }
    if (data.containsKey('cajas')) {
      context.handle(
        _cajasMeta,
        cajas.isAcceptableOrUnknown(data['cajas']!, _cajasMeta),
      );
    } else if (isInserting) {
      context.missing(_cajasMeta);
    }
    if (data.containsKey('sueltas')) {
      context.handle(
        _sueltasMeta,
        sueltas.isAcceptableOrUnknown(data['sueltas']!, _sueltasMeta),
      );
    } else if (isInserting) {
      context.missing(_sueltasMeta);
    }
    if (data.containsKey('unidades')) {
      context.handle(
        _unidadesMeta,
        unidades.isAcceptableOrUnknown(data['unidades']!, _unidadesMeta),
      );
    } else if (isInserting) {
      context.missing(_unidadesMeta);
    }
    if (data.containsKey('costo_unitario')) {
      context.handle(
        _costoUnitarioMeta,
        costoUnitario.isAcceptableOrUnknown(
          data['costo_unitario']!,
          _costoUnitarioMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_costoUnitarioMeta);
    }
    if (data.containsKey('subtotal')) {
      context.handle(
        _subtotalMeta,
        subtotal.isAcceptableOrUnknown(data['subtotal']!, _subtotalMeta),
      );
    } else if (isInserting) {
      context.missing(_subtotalMeta);
    }
    if (data.containsKey('costo_anterior')) {
      context.handle(
        _costoAnteriorMeta,
        costoAnterior.isAcceptableOrUnknown(
          data['costo_anterior']!,
          _costoAnteriorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_costoAnteriorMeta);
    }
    if (data.containsKey('costo_resultante')) {
      context.handle(
        _costoResultanteMeta,
        costoResultante.isAcceptableOrUnknown(
          data['costo_resultante']!,
          _costoResultanteMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_costoResultanteMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LineaCompra map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LineaCompra(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado_en'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}actualizado_en'],
      )!,
      eliminadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}eliminado_en'],
      ),
      pendienteSync: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pendiente_sync'],
      )!,
      compraId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}compra_id'],
      )!,
      productoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}producto_id'],
      )!,
      cajas: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cajas'],
      )!,
      sueltas: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sueltas'],
      )!,
      unidades: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unidades'],
      )!,
      costoUnitario: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}costo_unitario'],
      )!,
      subtotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}subtotal'],
      )!,
      costoAnterior: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}costo_anterior'],
      )!,
      costoResultante: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}costo_resultante'],
      )!,
    );
  }

  @override
  $LineasCompraTable createAlias(String alias) {
    return $LineasCompraTable(attachedDatabase, alias);
  }
}

class LineaCompra extends DataClass implements Insertable<LineaCompra> {
  final String id;
  final DateTime creadoEn;
  final DateTime actualizadoEn;
  final DateTime? eliminadoEn;
  final bool pendienteSync;
  final String compraId;
  final String productoId;
  final int cajas;
  final int sueltas;

  /// Total de unidades: cajas por unidades por caja, más sueltas.
  final int unidades;

  /// Costo de una unidad en esta compra.
  final int costoUnitario;
  final int subtotal;

  /// Costo del producto antes y después de esta compra (costo promedio).
  /// Sirve para devolver el costo si la compra se anula.
  final int costoAnterior;
  final int costoResultante;
  const LineaCompra({
    required this.id,
    required this.creadoEn,
    required this.actualizadoEn,
    this.eliminadoEn,
    required this.pendienteSync,
    required this.compraId,
    required this.productoId,
    required this.cajas,
    required this.sueltas,
    required this.unidades,
    required this.costoUnitario,
    required this.subtotal,
    required this.costoAnterior,
    required this.costoResultante,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['creado_en'] = Variable<DateTime>(creadoEn);
    map['actualizado_en'] = Variable<DateTime>(actualizadoEn);
    if (!nullToAbsent || eliminadoEn != null) {
      map['eliminado_en'] = Variable<DateTime>(eliminadoEn);
    }
    map['pendiente_sync'] = Variable<bool>(pendienteSync);
    map['compra_id'] = Variable<String>(compraId);
    map['producto_id'] = Variable<String>(productoId);
    map['cajas'] = Variable<int>(cajas);
    map['sueltas'] = Variable<int>(sueltas);
    map['unidades'] = Variable<int>(unidades);
    map['costo_unitario'] = Variable<int>(costoUnitario);
    map['subtotal'] = Variable<int>(subtotal);
    map['costo_anterior'] = Variable<int>(costoAnterior);
    map['costo_resultante'] = Variable<int>(costoResultante);
    return map;
  }

  LineasCompraCompanion toCompanion(bool nullToAbsent) {
    return LineasCompraCompanion(
      id: Value(id),
      creadoEn: Value(creadoEn),
      actualizadoEn: Value(actualizadoEn),
      eliminadoEn: eliminadoEn == null && nullToAbsent
          ? const Value.absent()
          : Value(eliminadoEn),
      pendienteSync: Value(pendienteSync),
      compraId: Value(compraId),
      productoId: Value(productoId),
      cajas: Value(cajas),
      sueltas: Value(sueltas),
      unidades: Value(unidades),
      costoUnitario: Value(costoUnitario),
      subtotal: Value(subtotal),
      costoAnterior: Value(costoAnterior),
      costoResultante: Value(costoResultante),
    );
  }

  factory LineaCompra.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LineaCompra(
      id: serializer.fromJson<String>(json['id']),
      creadoEn: serializer.fromJson<DateTime>(json['creadoEn']),
      actualizadoEn: serializer.fromJson<DateTime>(json['actualizadoEn']),
      eliminadoEn: serializer.fromJson<DateTime?>(json['eliminadoEn']),
      pendienteSync: serializer.fromJson<bool>(json['pendienteSync']),
      compraId: serializer.fromJson<String>(json['compraId']),
      productoId: serializer.fromJson<String>(json['productoId']),
      cajas: serializer.fromJson<int>(json['cajas']),
      sueltas: serializer.fromJson<int>(json['sueltas']),
      unidades: serializer.fromJson<int>(json['unidades']),
      costoUnitario: serializer.fromJson<int>(json['costoUnitario']),
      subtotal: serializer.fromJson<int>(json['subtotal']),
      costoAnterior: serializer.fromJson<int>(json['costoAnterior']),
      costoResultante: serializer.fromJson<int>(json['costoResultante']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'creadoEn': serializer.toJson<DateTime>(creadoEn),
      'actualizadoEn': serializer.toJson<DateTime>(actualizadoEn),
      'eliminadoEn': serializer.toJson<DateTime?>(eliminadoEn),
      'pendienteSync': serializer.toJson<bool>(pendienteSync),
      'compraId': serializer.toJson<String>(compraId),
      'productoId': serializer.toJson<String>(productoId),
      'cajas': serializer.toJson<int>(cajas),
      'sueltas': serializer.toJson<int>(sueltas),
      'unidades': serializer.toJson<int>(unidades),
      'costoUnitario': serializer.toJson<int>(costoUnitario),
      'subtotal': serializer.toJson<int>(subtotal),
      'costoAnterior': serializer.toJson<int>(costoAnterior),
      'costoResultante': serializer.toJson<int>(costoResultante),
    };
  }

  LineaCompra copyWith({
    String? id,
    DateTime? creadoEn,
    DateTime? actualizadoEn,
    Value<DateTime?> eliminadoEn = const Value.absent(),
    bool? pendienteSync,
    String? compraId,
    String? productoId,
    int? cajas,
    int? sueltas,
    int? unidades,
    int? costoUnitario,
    int? subtotal,
    int? costoAnterior,
    int? costoResultante,
  }) => LineaCompra(
    id: id ?? this.id,
    creadoEn: creadoEn ?? this.creadoEn,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
    eliminadoEn: eliminadoEn.present ? eliminadoEn.value : this.eliminadoEn,
    pendienteSync: pendienteSync ?? this.pendienteSync,
    compraId: compraId ?? this.compraId,
    productoId: productoId ?? this.productoId,
    cajas: cajas ?? this.cajas,
    sueltas: sueltas ?? this.sueltas,
    unidades: unidades ?? this.unidades,
    costoUnitario: costoUnitario ?? this.costoUnitario,
    subtotal: subtotal ?? this.subtotal,
    costoAnterior: costoAnterior ?? this.costoAnterior,
    costoResultante: costoResultante ?? this.costoResultante,
  );
  LineaCompra copyWithCompanion(LineasCompraCompanion data) {
    return LineaCompra(
      id: data.id.present ? data.id.value : this.id,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      actualizadoEn: data.actualizadoEn.present
          ? data.actualizadoEn.value
          : this.actualizadoEn,
      eliminadoEn: data.eliminadoEn.present
          ? data.eliminadoEn.value
          : this.eliminadoEn,
      pendienteSync: data.pendienteSync.present
          ? data.pendienteSync.value
          : this.pendienteSync,
      compraId: data.compraId.present ? data.compraId.value : this.compraId,
      productoId: data.productoId.present
          ? data.productoId.value
          : this.productoId,
      cajas: data.cajas.present ? data.cajas.value : this.cajas,
      sueltas: data.sueltas.present ? data.sueltas.value : this.sueltas,
      unidades: data.unidades.present ? data.unidades.value : this.unidades,
      costoUnitario: data.costoUnitario.present
          ? data.costoUnitario.value
          : this.costoUnitario,
      subtotal: data.subtotal.present ? data.subtotal.value : this.subtotal,
      costoAnterior: data.costoAnterior.present
          ? data.costoAnterior.value
          : this.costoAnterior,
      costoResultante: data.costoResultante.present
          ? data.costoResultante.value
          : this.costoResultante,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LineaCompra(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('pendienteSync: $pendienteSync, ')
          ..write('compraId: $compraId, ')
          ..write('productoId: $productoId, ')
          ..write('cajas: $cajas, ')
          ..write('sueltas: $sueltas, ')
          ..write('unidades: $unidades, ')
          ..write('costoUnitario: $costoUnitario, ')
          ..write('subtotal: $subtotal, ')
          ..write('costoAnterior: $costoAnterior, ')
          ..write('costoResultante: $costoResultante')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    pendienteSync,
    compraId,
    productoId,
    cajas,
    sueltas,
    unidades,
    costoUnitario,
    subtotal,
    costoAnterior,
    costoResultante,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LineaCompra &&
          other.id == this.id &&
          other.creadoEn == this.creadoEn &&
          other.actualizadoEn == this.actualizadoEn &&
          other.eliminadoEn == this.eliminadoEn &&
          other.pendienteSync == this.pendienteSync &&
          other.compraId == this.compraId &&
          other.productoId == this.productoId &&
          other.cajas == this.cajas &&
          other.sueltas == this.sueltas &&
          other.unidades == this.unidades &&
          other.costoUnitario == this.costoUnitario &&
          other.subtotal == this.subtotal &&
          other.costoAnterior == this.costoAnterior &&
          other.costoResultante == this.costoResultante);
}

class LineasCompraCompanion extends UpdateCompanion<LineaCompra> {
  final Value<String> id;
  final Value<DateTime> creadoEn;
  final Value<DateTime> actualizadoEn;
  final Value<DateTime?> eliminadoEn;
  final Value<bool> pendienteSync;
  final Value<String> compraId;
  final Value<String> productoId;
  final Value<int> cajas;
  final Value<int> sueltas;
  final Value<int> unidades;
  final Value<int> costoUnitario;
  final Value<int> subtotal;
  final Value<int> costoAnterior;
  final Value<int> costoResultante;
  final Value<int> rowid;
  const LineasCompraCompanion({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.pendienteSync = const Value.absent(),
    this.compraId = const Value.absent(),
    this.productoId = const Value.absent(),
    this.cajas = const Value.absent(),
    this.sueltas = const Value.absent(),
    this.unidades = const Value.absent(),
    this.costoUnitario = const Value.absent(),
    this.subtotal = const Value.absent(),
    this.costoAnterior = const Value.absent(),
    this.costoResultante = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LineasCompraCompanion.insert({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.pendienteSync = const Value.absent(),
    required String compraId,
    required String productoId,
    required int cajas,
    required int sueltas,
    required int unidades,
    required int costoUnitario,
    required int subtotal,
    required int costoAnterior,
    required int costoResultante,
    this.rowid = const Value.absent(),
  }) : compraId = Value(compraId),
       productoId = Value(productoId),
       cajas = Value(cajas),
       sueltas = Value(sueltas),
       unidades = Value(unidades),
       costoUnitario = Value(costoUnitario),
       subtotal = Value(subtotal),
       costoAnterior = Value(costoAnterior),
       costoResultante = Value(costoResultante);
  static Insertable<LineaCompra> custom({
    Expression<String>? id,
    Expression<DateTime>? creadoEn,
    Expression<DateTime>? actualizadoEn,
    Expression<DateTime>? eliminadoEn,
    Expression<bool>? pendienteSync,
    Expression<String>? compraId,
    Expression<String>? productoId,
    Expression<int>? cajas,
    Expression<int>? sueltas,
    Expression<int>? unidades,
    Expression<int>? costoUnitario,
    Expression<int>? subtotal,
    Expression<int>? costoAnterior,
    Expression<int>? costoResultante,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (eliminadoEn != null) 'eliminado_en': eliminadoEn,
      if (pendienteSync != null) 'pendiente_sync': pendienteSync,
      if (compraId != null) 'compra_id': compraId,
      if (productoId != null) 'producto_id': productoId,
      if (cajas != null) 'cajas': cajas,
      if (sueltas != null) 'sueltas': sueltas,
      if (unidades != null) 'unidades': unidades,
      if (costoUnitario != null) 'costo_unitario': costoUnitario,
      if (subtotal != null) 'subtotal': subtotal,
      if (costoAnterior != null) 'costo_anterior': costoAnterior,
      if (costoResultante != null) 'costo_resultante': costoResultante,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LineasCompraCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? creadoEn,
    Value<DateTime>? actualizadoEn,
    Value<DateTime?>? eliminadoEn,
    Value<bool>? pendienteSync,
    Value<String>? compraId,
    Value<String>? productoId,
    Value<int>? cajas,
    Value<int>? sueltas,
    Value<int>? unidades,
    Value<int>? costoUnitario,
    Value<int>? subtotal,
    Value<int>? costoAnterior,
    Value<int>? costoResultante,
    Value<int>? rowid,
  }) {
    return LineasCompraCompanion(
      id: id ?? this.id,
      creadoEn: creadoEn ?? this.creadoEn,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      eliminadoEn: eliminadoEn ?? this.eliminadoEn,
      pendienteSync: pendienteSync ?? this.pendienteSync,
      compraId: compraId ?? this.compraId,
      productoId: productoId ?? this.productoId,
      cajas: cajas ?? this.cajas,
      sueltas: sueltas ?? this.sueltas,
      unidades: unidades ?? this.unidades,
      costoUnitario: costoUnitario ?? this.costoUnitario,
      subtotal: subtotal ?? this.subtotal,
      costoAnterior: costoAnterior ?? this.costoAnterior,
      costoResultante: costoResultante ?? this.costoResultante,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<DateTime>(creadoEn.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<DateTime>(actualizadoEn.value);
    }
    if (eliminadoEn.present) {
      map['eliminado_en'] = Variable<DateTime>(eliminadoEn.value);
    }
    if (pendienteSync.present) {
      map['pendiente_sync'] = Variable<bool>(pendienteSync.value);
    }
    if (compraId.present) {
      map['compra_id'] = Variable<String>(compraId.value);
    }
    if (productoId.present) {
      map['producto_id'] = Variable<String>(productoId.value);
    }
    if (cajas.present) {
      map['cajas'] = Variable<int>(cajas.value);
    }
    if (sueltas.present) {
      map['sueltas'] = Variable<int>(sueltas.value);
    }
    if (unidades.present) {
      map['unidades'] = Variable<int>(unidades.value);
    }
    if (costoUnitario.present) {
      map['costo_unitario'] = Variable<int>(costoUnitario.value);
    }
    if (subtotal.present) {
      map['subtotal'] = Variable<int>(subtotal.value);
    }
    if (costoAnterior.present) {
      map['costo_anterior'] = Variable<int>(costoAnterior.value);
    }
    if (costoResultante.present) {
      map['costo_resultante'] = Variable<int>(costoResultante.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LineasCompraCompanion(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('pendienteSync: $pendienteSync, ')
          ..write('compraId: $compraId, ')
          ..write('productoId: $productoId, ')
          ..write('cajas: $cajas, ')
          ..write('sueltas: $sueltas, ')
          ..write('unidades: $unidades, ')
          ..write('costoUnitario: $costoUnitario, ')
          ..write('subtotal: $subtotal, ')
          ..write('costoAnterior: $costoAnterior, ')
          ..write('costoResultante: $costoResultante, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PagosCompraTable extends PagosCompra
    with TableInfo<$PagosCompraTable, PagoCompra> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PagosCompraTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nuevoId,
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> creadoEn = GeneratedColumn<DateTime>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta(
    'actualizadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> actualizadoEn =
      GeneratedColumn<DateTime>(
        'actualizado_en',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
        clientDefault: DateTime.now,
      );
  static const VerificationMeta _eliminadoEnMeta = const VerificationMeta(
    'eliminadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> eliminadoEn = GeneratedColumn<DateTime>(
    'eliminado_en',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pendienteSyncMeta = const VerificationMeta(
    'pendienteSync',
  );
  @override
  late final GeneratedColumn<bool> pendienteSync = GeneratedColumn<bool>(
    'pendiente_sync',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pendiente_sync" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _compraIdMeta = const VerificationMeta(
    'compraId',
  );
  @override
  late final GeneratedColumn<String> compraId = GeneratedColumn<String>(
    'compra_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES compras (id)',
    ),
  );
  static const VerificationMeta _valorMeta = const VerificationMeta('valor');
  @override
  late final GeneratedColumn<int> valor = GeneratedColumn<int>(
    'valor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  @override
  late final GeneratedColumn<DateTime> fecha = GeneratedColumn<DateTime>(
    'fecha',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _usuarioIdMeta = const VerificationMeta(
    'usuarioId',
  );
  @override
  late final GeneratedColumn<String> usuarioId = GeneratedColumn<String>(
    'usuario_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notaMeta = const VerificationMeta('nota');
  @override
  late final GeneratedColumn<String> nota = GeneratedColumn<String>(
    'nota',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    pendienteSync,
    compraId,
    valor,
    fecha,
    usuarioId,
    nota,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pagos_compra';
  @override
  VerificationContext validateIntegrity(
    Insertable<PagoCompra> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(
          data['actualizado_en']!,
          _actualizadoEnMeta,
        ),
      );
    }
    if (data.containsKey('eliminado_en')) {
      context.handle(
        _eliminadoEnMeta,
        eliminadoEn.isAcceptableOrUnknown(
          data['eliminado_en']!,
          _eliminadoEnMeta,
        ),
      );
    }
    if (data.containsKey('pendiente_sync')) {
      context.handle(
        _pendienteSyncMeta,
        pendienteSync.isAcceptableOrUnknown(
          data['pendiente_sync']!,
          _pendienteSyncMeta,
        ),
      );
    }
    if (data.containsKey('compra_id')) {
      context.handle(
        _compraIdMeta,
        compraId.isAcceptableOrUnknown(data['compra_id']!, _compraIdMeta),
      );
    } else if (isInserting) {
      context.missing(_compraIdMeta);
    }
    if (data.containsKey('valor')) {
      context.handle(
        _valorMeta,
        valor.isAcceptableOrUnknown(data['valor']!, _valorMeta),
      );
    } else if (isInserting) {
      context.missing(_valorMeta);
    }
    if (data.containsKey('fecha')) {
      context.handle(
        _fechaMeta,
        fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta),
      );
    }
    if (data.containsKey('usuario_id')) {
      context.handle(
        _usuarioIdMeta,
        usuarioId.isAcceptableOrUnknown(data['usuario_id']!, _usuarioIdMeta),
      );
    }
    if (data.containsKey('nota')) {
      context.handle(
        _notaMeta,
        nota.isAcceptableOrUnknown(data['nota']!, _notaMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PagoCompra map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PagoCompra(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado_en'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}actualizado_en'],
      )!,
      eliminadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}eliminado_en'],
      ),
      pendienteSync: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pendiente_sync'],
      )!,
      compraId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}compra_id'],
      )!,
      valor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}valor'],
      )!,
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha'],
      )!,
      usuarioId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usuario_id'],
      ),
      nota: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nota'],
      ),
    );
  }

  @override
  $PagosCompraTable createAlias(String alias) {
    return $PagosCompraTable(attachedDatabase, alias);
  }
}

class PagoCompra extends DataClass implements Insertable<PagoCompra> {
  final String id;
  final DateTime creadoEn;
  final DateTime actualizadoEn;
  final DateTime? eliminadoEn;
  final bool pendienteSync;
  final String compraId;
  final int valor;
  final DateTime fecha;
  final String? usuarioId;
  final String? nota;
  const PagoCompra({
    required this.id,
    required this.creadoEn,
    required this.actualizadoEn,
    this.eliminadoEn,
    required this.pendienteSync,
    required this.compraId,
    required this.valor,
    required this.fecha,
    this.usuarioId,
    this.nota,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['creado_en'] = Variable<DateTime>(creadoEn);
    map['actualizado_en'] = Variable<DateTime>(actualizadoEn);
    if (!nullToAbsent || eliminadoEn != null) {
      map['eliminado_en'] = Variable<DateTime>(eliminadoEn);
    }
    map['pendiente_sync'] = Variable<bool>(pendienteSync);
    map['compra_id'] = Variable<String>(compraId);
    map['valor'] = Variable<int>(valor);
    map['fecha'] = Variable<DateTime>(fecha);
    if (!nullToAbsent || usuarioId != null) {
      map['usuario_id'] = Variable<String>(usuarioId);
    }
    if (!nullToAbsent || nota != null) {
      map['nota'] = Variable<String>(nota);
    }
    return map;
  }

  PagosCompraCompanion toCompanion(bool nullToAbsent) {
    return PagosCompraCompanion(
      id: Value(id),
      creadoEn: Value(creadoEn),
      actualizadoEn: Value(actualizadoEn),
      eliminadoEn: eliminadoEn == null && nullToAbsent
          ? const Value.absent()
          : Value(eliminadoEn),
      pendienteSync: Value(pendienteSync),
      compraId: Value(compraId),
      valor: Value(valor),
      fecha: Value(fecha),
      usuarioId: usuarioId == null && nullToAbsent
          ? const Value.absent()
          : Value(usuarioId),
      nota: nota == null && nullToAbsent ? const Value.absent() : Value(nota),
    );
  }

  factory PagoCompra.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PagoCompra(
      id: serializer.fromJson<String>(json['id']),
      creadoEn: serializer.fromJson<DateTime>(json['creadoEn']),
      actualizadoEn: serializer.fromJson<DateTime>(json['actualizadoEn']),
      eliminadoEn: serializer.fromJson<DateTime?>(json['eliminadoEn']),
      pendienteSync: serializer.fromJson<bool>(json['pendienteSync']),
      compraId: serializer.fromJson<String>(json['compraId']),
      valor: serializer.fromJson<int>(json['valor']),
      fecha: serializer.fromJson<DateTime>(json['fecha']),
      usuarioId: serializer.fromJson<String?>(json['usuarioId']),
      nota: serializer.fromJson<String?>(json['nota']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'creadoEn': serializer.toJson<DateTime>(creadoEn),
      'actualizadoEn': serializer.toJson<DateTime>(actualizadoEn),
      'eliminadoEn': serializer.toJson<DateTime?>(eliminadoEn),
      'pendienteSync': serializer.toJson<bool>(pendienteSync),
      'compraId': serializer.toJson<String>(compraId),
      'valor': serializer.toJson<int>(valor),
      'fecha': serializer.toJson<DateTime>(fecha),
      'usuarioId': serializer.toJson<String?>(usuarioId),
      'nota': serializer.toJson<String?>(nota),
    };
  }

  PagoCompra copyWith({
    String? id,
    DateTime? creadoEn,
    DateTime? actualizadoEn,
    Value<DateTime?> eliminadoEn = const Value.absent(),
    bool? pendienteSync,
    String? compraId,
    int? valor,
    DateTime? fecha,
    Value<String?> usuarioId = const Value.absent(),
    Value<String?> nota = const Value.absent(),
  }) => PagoCompra(
    id: id ?? this.id,
    creadoEn: creadoEn ?? this.creadoEn,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
    eliminadoEn: eliminadoEn.present ? eliminadoEn.value : this.eliminadoEn,
    pendienteSync: pendienteSync ?? this.pendienteSync,
    compraId: compraId ?? this.compraId,
    valor: valor ?? this.valor,
    fecha: fecha ?? this.fecha,
    usuarioId: usuarioId.present ? usuarioId.value : this.usuarioId,
    nota: nota.present ? nota.value : this.nota,
  );
  PagoCompra copyWithCompanion(PagosCompraCompanion data) {
    return PagoCompra(
      id: data.id.present ? data.id.value : this.id,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      actualizadoEn: data.actualizadoEn.present
          ? data.actualizadoEn.value
          : this.actualizadoEn,
      eliminadoEn: data.eliminadoEn.present
          ? data.eliminadoEn.value
          : this.eliminadoEn,
      pendienteSync: data.pendienteSync.present
          ? data.pendienteSync.value
          : this.pendienteSync,
      compraId: data.compraId.present ? data.compraId.value : this.compraId,
      valor: data.valor.present ? data.valor.value : this.valor,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
      usuarioId: data.usuarioId.present ? data.usuarioId.value : this.usuarioId,
      nota: data.nota.present ? data.nota.value : this.nota,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PagoCompra(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('pendienteSync: $pendienteSync, ')
          ..write('compraId: $compraId, ')
          ..write('valor: $valor, ')
          ..write('fecha: $fecha, ')
          ..write('usuarioId: $usuarioId, ')
          ..write('nota: $nota')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    pendienteSync,
    compraId,
    valor,
    fecha,
    usuarioId,
    nota,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PagoCompra &&
          other.id == this.id &&
          other.creadoEn == this.creadoEn &&
          other.actualizadoEn == this.actualizadoEn &&
          other.eliminadoEn == this.eliminadoEn &&
          other.pendienteSync == this.pendienteSync &&
          other.compraId == this.compraId &&
          other.valor == this.valor &&
          other.fecha == this.fecha &&
          other.usuarioId == this.usuarioId &&
          other.nota == this.nota);
}

class PagosCompraCompanion extends UpdateCompanion<PagoCompra> {
  final Value<String> id;
  final Value<DateTime> creadoEn;
  final Value<DateTime> actualizadoEn;
  final Value<DateTime?> eliminadoEn;
  final Value<bool> pendienteSync;
  final Value<String> compraId;
  final Value<int> valor;
  final Value<DateTime> fecha;
  final Value<String?> usuarioId;
  final Value<String?> nota;
  final Value<int> rowid;
  const PagosCompraCompanion({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.pendienteSync = const Value.absent(),
    this.compraId = const Value.absent(),
    this.valor = const Value.absent(),
    this.fecha = const Value.absent(),
    this.usuarioId = const Value.absent(),
    this.nota = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PagosCompraCompanion.insert({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.pendienteSync = const Value.absent(),
    required String compraId,
    required int valor,
    this.fecha = const Value.absent(),
    this.usuarioId = const Value.absent(),
    this.nota = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : compraId = Value(compraId),
       valor = Value(valor);
  static Insertable<PagoCompra> custom({
    Expression<String>? id,
    Expression<DateTime>? creadoEn,
    Expression<DateTime>? actualizadoEn,
    Expression<DateTime>? eliminadoEn,
    Expression<bool>? pendienteSync,
    Expression<String>? compraId,
    Expression<int>? valor,
    Expression<DateTime>? fecha,
    Expression<String>? usuarioId,
    Expression<String>? nota,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (eliminadoEn != null) 'eliminado_en': eliminadoEn,
      if (pendienteSync != null) 'pendiente_sync': pendienteSync,
      if (compraId != null) 'compra_id': compraId,
      if (valor != null) 'valor': valor,
      if (fecha != null) 'fecha': fecha,
      if (usuarioId != null) 'usuario_id': usuarioId,
      if (nota != null) 'nota': nota,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PagosCompraCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? creadoEn,
    Value<DateTime>? actualizadoEn,
    Value<DateTime?>? eliminadoEn,
    Value<bool>? pendienteSync,
    Value<String>? compraId,
    Value<int>? valor,
    Value<DateTime>? fecha,
    Value<String?>? usuarioId,
    Value<String?>? nota,
    Value<int>? rowid,
  }) {
    return PagosCompraCompanion(
      id: id ?? this.id,
      creadoEn: creadoEn ?? this.creadoEn,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      eliminadoEn: eliminadoEn ?? this.eliminadoEn,
      pendienteSync: pendienteSync ?? this.pendienteSync,
      compraId: compraId ?? this.compraId,
      valor: valor ?? this.valor,
      fecha: fecha ?? this.fecha,
      usuarioId: usuarioId ?? this.usuarioId,
      nota: nota ?? this.nota,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<DateTime>(creadoEn.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<DateTime>(actualizadoEn.value);
    }
    if (eliminadoEn.present) {
      map['eliminado_en'] = Variable<DateTime>(eliminadoEn.value);
    }
    if (pendienteSync.present) {
      map['pendiente_sync'] = Variable<bool>(pendienteSync.value);
    }
    if (compraId.present) {
      map['compra_id'] = Variable<String>(compraId.value);
    }
    if (valor.present) {
      map['valor'] = Variable<int>(valor.value);
    }
    if (fecha.present) {
      map['fecha'] = Variable<DateTime>(fecha.value);
    }
    if (usuarioId.present) {
      map['usuario_id'] = Variable<String>(usuarioId.value);
    }
    if (nota.present) {
      map['nota'] = Variable<String>(nota.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PagosCompraCompanion(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('pendienteSync: $pendienteSync, ')
          ..write('compraId: $compraId, ')
          ..write('valor: $valor, ')
          ..write('fecha: $fecha, ')
          ..write('usuarioId: $usuarioId, ')
          ..write('nota: $nota, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SalidasTable extends Salidas with TableInfo<$SalidasTable, Salida> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SalidasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nuevoId,
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> creadoEn = GeneratedColumn<DateTime>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta(
    'actualizadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> actualizadoEn =
      GeneratedColumn<DateTime>(
        'actualizado_en',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
        clientDefault: DateTime.now,
      );
  static const VerificationMeta _eliminadoEnMeta = const VerificationMeta(
    'eliminadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> eliminadoEn = GeneratedColumn<DateTime>(
    'eliminado_en',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pendienteSyncMeta = const VerificationMeta(
    'pendienteSync',
  );
  @override
  late final GeneratedColumn<bool> pendienteSync = GeneratedColumn<bool>(
    'pendiente_sync',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pendiente_sync" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _tipoMeta = const VerificationMeta('tipo');
  @override
  late final GeneratedColumn<String> tipo = GeneratedColumn<String>(
    'tipo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _motivoMeta = const VerificationMeta('motivo');
  @override
  late final GeneratedColumn<String> motivo = GeneratedColumn<String>(
    'motivo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _responsableMeta = const VerificationMeta(
    'responsable',
  );
  @override
  late final GeneratedColumn<String> responsable = GeneratedColumn<String>(
    'responsable',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  @override
  late final GeneratedColumn<DateTime> fecha = GeneratedColumn<DateTime>(
    'fecha',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _jornadaMeta = const VerificationMeta(
    'jornada',
  );
  @override
  late final GeneratedColumn<DateTime> jornada = GeneratedColumn<DateTime>(
    'jornada',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usuarioIdMeta = const VerificationMeta(
    'usuarioId',
  );
  @override
  late final GeneratedColumn<String> usuarioId = GeneratedColumn<String>(
    'usuario_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _unidadesMeta = const VerificationMeta(
    'unidades',
  );
  @override
  late final GeneratedColumn<int> unidades = GeneratedColumn<int>(
    'unidades',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valorCostoMeta = const VerificationMeta(
    'valorCosto',
  );
  @override
  late final GeneratedColumn<int> valorCosto = GeneratedColumn<int>(
    'valor_costo',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valorVentaMeta = const VerificationMeta(
    'valorVenta',
  );
  @override
  late final GeneratedColumn<int> valorVenta = GeneratedColumn<int>(
    'valor_venta',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _anuladaMeta = const VerificationMeta(
    'anulada',
  );
  @override
  late final GeneratedColumn<bool> anulada = GeneratedColumn<bool>(
    'anulada',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("anulada" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _motivoAnulacionMeta = const VerificationMeta(
    'motivoAnulacion',
  );
  @override
  late final GeneratedColumn<String> motivoAnulacion = GeneratedColumn<String>(
    'motivo_anulacion',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _anuladaPorMeta = const VerificationMeta(
    'anuladaPor',
  );
  @override
  late final GeneratedColumn<String> anuladaPor = GeneratedColumn<String>(
    'anulada_por',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _anuladaEnMeta = const VerificationMeta(
    'anuladaEn',
  );
  @override
  late final GeneratedColumn<DateTime> anuladaEn = GeneratedColumn<DateTime>(
    'anulada_en',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    pendienteSync,
    tipo,
    motivo,
    responsable,
    fecha,
    jornada,
    usuarioId,
    unidades,
    valorCosto,
    valorVenta,
    anulada,
    motivoAnulacion,
    anuladaPor,
    anuladaEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'salidas';
  @override
  VerificationContext validateIntegrity(
    Insertable<Salida> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(
          data['actualizado_en']!,
          _actualizadoEnMeta,
        ),
      );
    }
    if (data.containsKey('eliminado_en')) {
      context.handle(
        _eliminadoEnMeta,
        eliminadoEn.isAcceptableOrUnknown(
          data['eliminado_en']!,
          _eliminadoEnMeta,
        ),
      );
    }
    if (data.containsKey('pendiente_sync')) {
      context.handle(
        _pendienteSyncMeta,
        pendienteSync.isAcceptableOrUnknown(
          data['pendiente_sync']!,
          _pendienteSyncMeta,
        ),
      );
    }
    if (data.containsKey('tipo')) {
      context.handle(
        _tipoMeta,
        tipo.isAcceptableOrUnknown(data['tipo']!, _tipoMeta),
      );
    } else if (isInserting) {
      context.missing(_tipoMeta);
    }
    if (data.containsKey('motivo')) {
      context.handle(
        _motivoMeta,
        motivo.isAcceptableOrUnknown(data['motivo']!, _motivoMeta),
      );
    } else if (isInserting) {
      context.missing(_motivoMeta);
    }
    if (data.containsKey('responsable')) {
      context.handle(
        _responsableMeta,
        responsable.isAcceptableOrUnknown(
          data['responsable']!,
          _responsableMeta,
        ),
      );
    }
    if (data.containsKey('fecha')) {
      context.handle(
        _fechaMeta,
        fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta),
      );
    }
    if (data.containsKey('jornada')) {
      context.handle(
        _jornadaMeta,
        jornada.isAcceptableOrUnknown(data['jornada']!, _jornadaMeta),
      );
    } else if (isInserting) {
      context.missing(_jornadaMeta);
    }
    if (data.containsKey('usuario_id')) {
      context.handle(
        _usuarioIdMeta,
        usuarioId.isAcceptableOrUnknown(data['usuario_id']!, _usuarioIdMeta),
      );
    }
    if (data.containsKey('unidades')) {
      context.handle(
        _unidadesMeta,
        unidades.isAcceptableOrUnknown(data['unidades']!, _unidadesMeta),
      );
    } else if (isInserting) {
      context.missing(_unidadesMeta);
    }
    if (data.containsKey('valor_costo')) {
      context.handle(
        _valorCostoMeta,
        valorCosto.isAcceptableOrUnknown(data['valor_costo']!, _valorCostoMeta),
      );
    } else if (isInserting) {
      context.missing(_valorCostoMeta);
    }
    if (data.containsKey('valor_venta')) {
      context.handle(
        _valorVentaMeta,
        valorVenta.isAcceptableOrUnknown(data['valor_venta']!, _valorVentaMeta),
      );
    } else if (isInserting) {
      context.missing(_valorVentaMeta);
    }
    if (data.containsKey('anulada')) {
      context.handle(
        _anuladaMeta,
        anulada.isAcceptableOrUnknown(data['anulada']!, _anuladaMeta),
      );
    }
    if (data.containsKey('motivo_anulacion')) {
      context.handle(
        _motivoAnulacionMeta,
        motivoAnulacion.isAcceptableOrUnknown(
          data['motivo_anulacion']!,
          _motivoAnulacionMeta,
        ),
      );
    }
    if (data.containsKey('anulada_por')) {
      context.handle(
        _anuladaPorMeta,
        anuladaPor.isAcceptableOrUnknown(data['anulada_por']!, _anuladaPorMeta),
      );
    }
    if (data.containsKey('anulada_en')) {
      context.handle(
        _anuladaEnMeta,
        anuladaEn.isAcceptableOrUnknown(data['anulada_en']!, _anuladaEnMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Salida map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Salida(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado_en'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}actualizado_en'],
      )!,
      eliminadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}eliminado_en'],
      ),
      pendienteSync: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pendiente_sync'],
      )!,
      tipo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo'],
      )!,
      motivo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}motivo'],
      )!,
      responsable: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}responsable'],
      ),
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha'],
      )!,
      jornada: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}jornada'],
      )!,
      usuarioId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usuario_id'],
      ),
      unidades: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unidades'],
      )!,
      valorCosto: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}valor_costo'],
      )!,
      valorVenta: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}valor_venta'],
      )!,
      anulada: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}anulada'],
      )!,
      motivoAnulacion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}motivo_anulacion'],
      ),
      anuladaPor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}anulada_por'],
      ),
      anuladaEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}anulada_en'],
      ),
    );
  }

  @override
  $SalidasTable createAlias(String alias) {
    return $SalidasTable(attachedDatabase, alias);
  }
}

class Salida extends DataClass implements Insertable<Salida> {
  final String id;
  final DateTime creadoEn;
  final DateTime actualizadoEn;
  final DateTime? eliminadoEn;
  final bool pendienteSync;

  /// Código de TipoMovimiento: cortesia, rotura, consumo_personal, vencido.
  final String tipo;

  /// Por qué salió: "Botella para la mesa del cumpleañero", "Se cayó"...
  final String motivo;

  /// A quién se le dio o quién la causó: "Mesa VIP 3", "DJ", "Juan".
  final String? responsable;
  final DateTime fecha;
  final DateTime jornada;
  final String? usuarioId;
  final int unidades;

  /// Lo que costaron las unidades y lo que se habrían vendido.
  final int valorCosto;
  final int valorVenta;
  final bool anulada;
  final String? motivoAnulacion;
  final String? anuladaPor;
  final DateTime? anuladaEn;
  const Salida({
    required this.id,
    required this.creadoEn,
    required this.actualizadoEn,
    this.eliminadoEn,
    required this.pendienteSync,
    required this.tipo,
    required this.motivo,
    this.responsable,
    required this.fecha,
    required this.jornada,
    this.usuarioId,
    required this.unidades,
    required this.valorCosto,
    required this.valorVenta,
    required this.anulada,
    this.motivoAnulacion,
    this.anuladaPor,
    this.anuladaEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['creado_en'] = Variable<DateTime>(creadoEn);
    map['actualizado_en'] = Variable<DateTime>(actualizadoEn);
    if (!nullToAbsent || eliminadoEn != null) {
      map['eliminado_en'] = Variable<DateTime>(eliminadoEn);
    }
    map['pendiente_sync'] = Variable<bool>(pendienteSync);
    map['tipo'] = Variable<String>(tipo);
    map['motivo'] = Variable<String>(motivo);
    if (!nullToAbsent || responsable != null) {
      map['responsable'] = Variable<String>(responsable);
    }
    map['fecha'] = Variable<DateTime>(fecha);
    map['jornada'] = Variable<DateTime>(jornada);
    if (!nullToAbsent || usuarioId != null) {
      map['usuario_id'] = Variable<String>(usuarioId);
    }
    map['unidades'] = Variable<int>(unidades);
    map['valor_costo'] = Variable<int>(valorCosto);
    map['valor_venta'] = Variable<int>(valorVenta);
    map['anulada'] = Variable<bool>(anulada);
    if (!nullToAbsent || motivoAnulacion != null) {
      map['motivo_anulacion'] = Variable<String>(motivoAnulacion);
    }
    if (!nullToAbsent || anuladaPor != null) {
      map['anulada_por'] = Variable<String>(anuladaPor);
    }
    if (!nullToAbsent || anuladaEn != null) {
      map['anulada_en'] = Variable<DateTime>(anuladaEn);
    }
    return map;
  }

  SalidasCompanion toCompanion(bool nullToAbsent) {
    return SalidasCompanion(
      id: Value(id),
      creadoEn: Value(creadoEn),
      actualizadoEn: Value(actualizadoEn),
      eliminadoEn: eliminadoEn == null && nullToAbsent
          ? const Value.absent()
          : Value(eliminadoEn),
      pendienteSync: Value(pendienteSync),
      tipo: Value(tipo),
      motivo: Value(motivo),
      responsable: responsable == null && nullToAbsent
          ? const Value.absent()
          : Value(responsable),
      fecha: Value(fecha),
      jornada: Value(jornada),
      usuarioId: usuarioId == null && nullToAbsent
          ? const Value.absent()
          : Value(usuarioId),
      unidades: Value(unidades),
      valorCosto: Value(valorCosto),
      valorVenta: Value(valorVenta),
      anulada: Value(anulada),
      motivoAnulacion: motivoAnulacion == null && nullToAbsent
          ? const Value.absent()
          : Value(motivoAnulacion),
      anuladaPor: anuladaPor == null && nullToAbsent
          ? const Value.absent()
          : Value(anuladaPor),
      anuladaEn: anuladaEn == null && nullToAbsent
          ? const Value.absent()
          : Value(anuladaEn),
    );
  }

  factory Salida.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Salida(
      id: serializer.fromJson<String>(json['id']),
      creadoEn: serializer.fromJson<DateTime>(json['creadoEn']),
      actualizadoEn: serializer.fromJson<DateTime>(json['actualizadoEn']),
      eliminadoEn: serializer.fromJson<DateTime?>(json['eliminadoEn']),
      pendienteSync: serializer.fromJson<bool>(json['pendienteSync']),
      tipo: serializer.fromJson<String>(json['tipo']),
      motivo: serializer.fromJson<String>(json['motivo']),
      responsable: serializer.fromJson<String?>(json['responsable']),
      fecha: serializer.fromJson<DateTime>(json['fecha']),
      jornada: serializer.fromJson<DateTime>(json['jornada']),
      usuarioId: serializer.fromJson<String?>(json['usuarioId']),
      unidades: serializer.fromJson<int>(json['unidades']),
      valorCosto: serializer.fromJson<int>(json['valorCosto']),
      valorVenta: serializer.fromJson<int>(json['valorVenta']),
      anulada: serializer.fromJson<bool>(json['anulada']),
      motivoAnulacion: serializer.fromJson<String?>(json['motivoAnulacion']),
      anuladaPor: serializer.fromJson<String?>(json['anuladaPor']),
      anuladaEn: serializer.fromJson<DateTime?>(json['anuladaEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'creadoEn': serializer.toJson<DateTime>(creadoEn),
      'actualizadoEn': serializer.toJson<DateTime>(actualizadoEn),
      'eliminadoEn': serializer.toJson<DateTime?>(eliminadoEn),
      'pendienteSync': serializer.toJson<bool>(pendienteSync),
      'tipo': serializer.toJson<String>(tipo),
      'motivo': serializer.toJson<String>(motivo),
      'responsable': serializer.toJson<String?>(responsable),
      'fecha': serializer.toJson<DateTime>(fecha),
      'jornada': serializer.toJson<DateTime>(jornada),
      'usuarioId': serializer.toJson<String?>(usuarioId),
      'unidades': serializer.toJson<int>(unidades),
      'valorCosto': serializer.toJson<int>(valorCosto),
      'valorVenta': serializer.toJson<int>(valorVenta),
      'anulada': serializer.toJson<bool>(anulada),
      'motivoAnulacion': serializer.toJson<String?>(motivoAnulacion),
      'anuladaPor': serializer.toJson<String?>(anuladaPor),
      'anuladaEn': serializer.toJson<DateTime?>(anuladaEn),
    };
  }

  Salida copyWith({
    String? id,
    DateTime? creadoEn,
    DateTime? actualizadoEn,
    Value<DateTime?> eliminadoEn = const Value.absent(),
    bool? pendienteSync,
    String? tipo,
    String? motivo,
    Value<String?> responsable = const Value.absent(),
    DateTime? fecha,
    DateTime? jornada,
    Value<String?> usuarioId = const Value.absent(),
    int? unidades,
    int? valorCosto,
    int? valorVenta,
    bool? anulada,
    Value<String?> motivoAnulacion = const Value.absent(),
    Value<String?> anuladaPor = const Value.absent(),
    Value<DateTime?> anuladaEn = const Value.absent(),
  }) => Salida(
    id: id ?? this.id,
    creadoEn: creadoEn ?? this.creadoEn,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
    eliminadoEn: eliminadoEn.present ? eliminadoEn.value : this.eliminadoEn,
    pendienteSync: pendienteSync ?? this.pendienteSync,
    tipo: tipo ?? this.tipo,
    motivo: motivo ?? this.motivo,
    responsable: responsable.present ? responsable.value : this.responsable,
    fecha: fecha ?? this.fecha,
    jornada: jornada ?? this.jornada,
    usuarioId: usuarioId.present ? usuarioId.value : this.usuarioId,
    unidades: unidades ?? this.unidades,
    valorCosto: valorCosto ?? this.valorCosto,
    valorVenta: valorVenta ?? this.valorVenta,
    anulada: anulada ?? this.anulada,
    motivoAnulacion: motivoAnulacion.present
        ? motivoAnulacion.value
        : this.motivoAnulacion,
    anuladaPor: anuladaPor.present ? anuladaPor.value : this.anuladaPor,
    anuladaEn: anuladaEn.present ? anuladaEn.value : this.anuladaEn,
  );
  Salida copyWithCompanion(SalidasCompanion data) {
    return Salida(
      id: data.id.present ? data.id.value : this.id,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      actualizadoEn: data.actualizadoEn.present
          ? data.actualizadoEn.value
          : this.actualizadoEn,
      eliminadoEn: data.eliminadoEn.present
          ? data.eliminadoEn.value
          : this.eliminadoEn,
      pendienteSync: data.pendienteSync.present
          ? data.pendienteSync.value
          : this.pendienteSync,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      motivo: data.motivo.present ? data.motivo.value : this.motivo,
      responsable: data.responsable.present
          ? data.responsable.value
          : this.responsable,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
      jornada: data.jornada.present ? data.jornada.value : this.jornada,
      usuarioId: data.usuarioId.present ? data.usuarioId.value : this.usuarioId,
      unidades: data.unidades.present ? data.unidades.value : this.unidades,
      valorCosto: data.valorCosto.present
          ? data.valorCosto.value
          : this.valorCosto,
      valorVenta: data.valorVenta.present
          ? data.valorVenta.value
          : this.valorVenta,
      anulada: data.anulada.present ? data.anulada.value : this.anulada,
      motivoAnulacion: data.motivoAnulacion.present
          ? data.motivoAnulacion.value
          : this.motivoAnulacion,
      anuladaPor: data.anuladaPor.present
          ? data.anuladaPor.value
          : this.anuladaPor,
      anuladaEn: data.anuladaEn.present ? data.anuladaEn.value : this.anuladaEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Salida(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('pendienteSync: $pendienteSync, ')
          ..write('tipo: $tipo, ')
          ..write('motivo: $motivo, ')
          ..write('responsable: $responsable, ')
          ..write('fecha: $fecha, ')
          ..write('jornada: $jornada, ')
          ..write('usuarioId: $usuarioId, ')
          ..write('unidades: $unidades, ')
          ..write('valorCosto: $valorCosto, ')
          ..write('valorVenta: $valorVenta, ')
          ..write('anulada: $anulada, ')
          ..write('motivoAnulacion: $motivoAnulacion, ')
          ..write('anuladaPor: $anuladaPor, ')
          ..write('anuladaEn: $anuladaEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    pendienteSync,
    tipo,
    motivo,
    responsable,
    fecha,
    jornada,
    usuarioId,
    unidades,
    valorCosto,
    valorVenta,
    anulada,
    motivoAnulacion,
    anuladaPor,
    anuladaEn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Salida &&
          other.id == this.id &&
          other.creadoEn == this.creadoEn &&
          other.actualizadoEn == this.actualizadoEn &&
          other.eliminadoEn == this.eliminadoEn &&
          other.pendienteSync == this.pendienteSync &&
          other.tipo == this.tipo &&
          other.motivo == this.motivo &&
          other.responsable == this.responsable &&
          other.fecha == this.fecha &&
          other.jornada == this.jornada &&
          other.usuarioId == this.usuarioId &&
          other.unidades == this.unidades &&
          other.valorCosto == this.valorCosto &&
          other.valorVenta == this.valorVenta &&
          other.anulada == this.anulada &&
          other.motivoAnulacion == this.motivoAnulacion &&
          other.anuladaPor == this.anuladaPor &&
          other.anuladaEn == this.anuladaEn);
}

class SalidasCompanion extends UpdateCompanion<Salida> {
  final Value<String> id;
  final Value<DateTime> creadoEn;
  final Value<DateTime> actualizadoEn;
  final Value<DateTime?> eliminadoEn;
  final Value<bool> pendienteSync;
  final Value<String> tipo;
  final Value<String> motivo;
  final Value<String?> responsable;
  final Value<DateTime> fecha;
  final Value<DateTime> jornada;
  final Value<String?> usuarioId;
  final Value<int> unidades;
  final Value<int> valorCosto;
  final Value<int> valorVenta;
  final Value<bool> anulada;
  final Value<String?> motivoAnulacion;
  final Value<String?> anuladaPor;
  final Value<DateTime?> anuladaEn;
  final Value<int> rowid;
  const SalidasCompanion({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.pendienteSync = const Value.absent(),
    this.tipo = const Value.absent(),
    this.motivo = const Value.absent(),
    this.responsable = const Value.absent(),
    this.fecha = const Value.absent(),
    this.jornada = const Value.absent(),
    this.usuarioId = const Value.absent(),
    this.unidades = const Value.absent(),
    this.valorCosto = const Value.absent(),
    this.valorVenta = const Value.absent(),
    this.anulada = const Value.absent(),
    this.motivoAnulacion = const Value.absent(),
    this.anuladaPor = const Value.absent(),
    this.anuladaEn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SalidasCompanion.insert({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.pendienteSync = const Value.absent(),
    required String tipo,
    required String motivo,
    this.responsable = const Value.absent(),
    this.fecha = const Value.absent(),
    required DateTime jornada,
    this.usuarioId = const Value.absent(),
    required int unidades,
    required int valorCosto,
    required int valorVenta,
    this.anulada = const Value.absent(),
    this.motivoAnulacion = const Value.absent(),
    this.anuladaPor = const Value.absent(),
    this.anuladaEn = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : tipo = Value(tipo),
       motivo = Value(motivo),
       jornada = Value(jornada),
       unidades = Value(unidades),
       valorCosto = Value(valorCosto),
       valorVenta = Value(valorVenta);
  static Insertable<Salida> custom({
    Expression<String>? id,
    Expression<DateTime>? creadoEn,
    Expression<DateTime>? actualizadoEn,
    Expression<DateTime>? eliminadoEn,
    Expression<bool>? pendienteSync,
    Expression<String>? tipo,
    Expression<String>? motivo,
    Expression<String>? responsable,
    Expression<DateTime>? fecha,
    Expression<DateTime>? jornada,
    Expression<String>? usuarioId,
    Expression<int>? unidades,
    Expression<int>? valorCosto,
    Expression<int>? valorVenta,
    Expression<bool>? anulada,
    Expression<String>? motivoAnulacion,
    Expression<String>? anuladaPor,
    Expression<DateTime>? anuladaEn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (eliminadoEn != null) 'eliminado_en': eliminadoEn,
      if (pendienteSync != null) 'pendiente_sync': pendienteSync,
      if (tipo != null) 'tipo': tipo,
      if (motivo != null) 'motivo': motivo,
      if (responsable != null) 'responsable': responsable,
      if (fecha != null) 'fecha': fecha,
      if (jornada != null) 'jornada': jornada,
      if (usuarioId != null) 'usuario_id': usuarioId,
      if (unidades != null) 'unidades': unidades,
      if (valorCosto != null) 'valor_costo': valorCosto,
      if (valorVenta != null) 'valor_venta': valorVenta,
      if (anulada != null) 'anulada': anulada,
      if (motivoAnulacion != null) 'motivo_anulacion': motivoAnulacion,
      if (anuladaPor != null) 'anulada_por': anuladaPor,
      if (anuladaEn != null) 'anulada_en': anuladaEn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SalidasCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? creadoEn,
    Value<DateTime>? actualizadoEn,
    Value<DateTime?>? eliminadoEn,
    Value<bool>? pendienteSync,
    Value<String>? tipo,
    Value<String>? motivo,
    Value<String?>? responsable,
    Value<DateTime>? fecha,
    Value<DateTime>? jornada,
    Value<String?>? usuarioId,
    Value<int>? unidades,
    Value<int>? valorCosto,
    Value<int>? valorVenta,
    Value<bool>? anulada,
    Value<String?>? motivoAnulacion,
    Value<String?>? anuladaPor,
    Value<DateTime?>? anuladaEn,
    Value<int>? rowid,
  }) {
    return SalidasCompanion(
      id: id ?? this.id,
      creadoEn: creadoEn ?? this.creadoEn,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      eliminadoEn: eliminadoEn ?? this.eliminadoEn,
      pendienteSync: pendienteSync ?? this.pendienteSync,
      tipo: tipo ?? this.tipo,
      motivo: motivo ?? this.motivo,
      responsable: responsable ?? this.responsable,
      fecha: fecha ?? this.fecha,
      jornada: jornada ?? this.jornada,
      usuarioId: usuarioId ?? this.usuarioId,
      unidades: unidades ?? this.unidades,
      valorCosto: valorCosto ?? this.valorCosto,
      valorVenta: valorVenta ?? this.valorVenta,
      anulada: anulada ?? this.anulada,
      motivoAnulacion: motivoAnulacion ?? this.motivoAnulacion,
      anuladaPor: anuladaPor ?? this.anuladaPor,
      anuladaEn: anuladaEn ?? this.anuladaEn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<DateTime>(creadoEn.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<DateTime>(actualizadoEn.value);
    }
    if (eliminadoEn.present) {
      map['eliminado_en'] = Variable<DateTime>(eliminadoEn.value);
    }
    if (pendienteSync.present) {
      map['pendiente_sync'] = Variable<bool>(pendienteSync.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(tipo.value);
    }
    if (motivo.present) {
      map['motivo'] = Variable<String>(motivo.value);
    }
    if (responsable.present) {
      map['responsable'] = Variable<String>(responsable.value);
    }
    if (fecha.present) {
      map['fecha'] = Variable<DateTime>(fecha.value);
    }
    if (jornada.present) {
      map['jornada'] = Variable<DateTime>(jornada.value);
    }
    if (usuarioId.present) {
      map['usuario_id'] = Variable<String>(usuarioId.value);
    }
    if (unidades.present) {
      map['unidades'] = Variable<int>(unidades.value);
    }
    if (valorCosto.present) {
      map['valor_costo'] = Variable<int>(valorCosto.value);
    }
    if (valorVenta.present) {
      map['valor_venta'] = Variable<int>(valorVenta.value);
    }
    if (anulada.present) {
      map['anulada'] = Variable<bool>(anulada.value);
    }
    if (motivoAnulacion.present) {
      map['motivo_anulacion'] = Variable<String>(motivoAnulacion.value);
    }
    if (anuladaPor.present) {
      map['anulada_por'] = Variable<String>(anuladaPor.value);
    }
    if (anuladaEn.present) {
      map['anulada_en'] = Variable<DateTime>(anuladaEn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SalidasCompanion(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('pendienteSync: $pendienteSync, ')
          ..write('tipo: $tipo, ')
          ..write('motivo: $motivo, ')
          ..write('responsable: $responsable, ')
          ..write('fecha: $fecha, ')
          ..write('jornada: $jornada, ')
          ..write('usuarioId: $usuarioId, ')
          ..write('unidades: $unidades, ')
          ..write('valorCosto: $valorCosto, ')
          ..write('valorVenta: $valorVenta, ')
          ..write('anulada: $anulada, ')
          ..write('motivoAnulacion: $motivoAnulacion, ')
          ..write('anuladaPor: $anuladaPor, ')
          ..write('anuladaEn: $anuladaEn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CierresTable extends Cierres with TableInfo<$CierresTable, Cierre> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CierresTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nuevoId,
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> creadoEn = GeneratedColumn<DateTime>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta(
    'actualizadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> actualizadoEn =
      GeneratedColumn<DateTime>(
        'actualizado_en',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
        clientDefault: DateTime.now,
      );
  static const VerificationMeta _eliminadoEnMeta = const VerificationMeta(
    'eliminadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> eliminadoEn = GeneratedColumn<DateTime>(
    'eliminado_en',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pendienteSyncMeta = const VerificationMeta(
    'pendienteSync',
  );
  @override
  late final GeneratedColumn<bool> pendienteSync = GeneratedColumn<bool>(
    'pendiente_sync',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pendiente_sync" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _jornadaMeta = const VerificationMeta(
    'jornada',
  );
  @override
  late final GeneratedColumn<DateTime> jornada = GeneratedColumn<DateTime>(
    'jornada',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  @override
  late final GeneratedColumn<DateTime> fecha = GeneratedColumn<DateTime>(
    'fecha',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _usuarioIdMeta = const VerificationMeta(
    'usuarioId',
  );
  @override
  late final GeneratedColumn<String> usuarioId = GeneratedColumn<String>(
    'usuario_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _unidadesVendidasMeta = const VerificationMeta(
    'unidadesVendidas',
  );
  @override
  late final GeneratedColumn<int> unidadesVendidas = GeneratedColumn<int>(
    'unidades_vendidas',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ventasEsperadasMeta = const VerificationMeta(
    'ventasEsperadas',
  );
  @override
  late final GeneratedColumn<int> ventasEsperadas = GeneratedColumn<int>(
    'ventas_esperadas',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _costoVendidoMeta = const VerificationMeta(
    'costoVendido',
  );
  @override
  late final GeneratedColumn<int> costoVendido = GeneratedColumn<int>(
    'costo_vendido',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recaudadoMeta = const VerificationMeta(
    'recaudado',
  );
  @override
  late final GeneratedColumn<int> recaudado = GeneratedColumn<int>(
    'recaudado',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _diferenciaMeta = const VerificationMeta(
    'diferencia',
  );
  @override
  late final GeneratedColumn<int> diferencia = GeneratedColumn<int>(
    'diferencia',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notaMeta = const VerificationMeta('nota');
  @override
  late final GeneratedColumn<String> nota = GeneratedColumn<String>(
    'nota',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _anuladoMeta = const VerificationMeta(
    'anulado',
  );
  @override
  late final GeneratedColumn<bool> anulado = GeneratedColumn<bool>(
    'anulado',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("anulado" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _motivoAnulacionMeta = const VerificationMeta(
    'motivoAnulacion',
  );
  @override
  late final GeneratedColumn<String> motivoAnulacion = GeneratedColumn<String>(
    'motivo_anulacion',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _anuladoPorMeta = const VerificationMeta(
    'anuladoPor',
  );
  @override
  late final GeneratedColumn<String> anuladoPor = GeneratedColumn<String>(
    'anulado_por',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _anuladoEnMeta = const VerificationMeta(
    'anuladoEn',
  );
  @override
  late final GeneratedColumn<DateTime> anuladoEn = GeneratedColumn<DateTime>(
    'anulado_en',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    pendienteSync,
    jornada,
    fecha,
    usuarioId,
    unidadesVendidas,
    ventasEsperadas,
    costoVendido,
    recaudado,
    diferencia,
    nota,
    anulado,
    motivoAnulacion,
    anuladoPor,
    anuladoEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cierres';
  @override
  VerificationContext validateIntegrity(
    Insertable<Cierre> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(
          data['actualizado_en']!,
          _actualizadoEnMeta,
        ),
      );
    }
    if (data.containsKey('eliminado_en')) {
      context.handle(
        _eliminadoEnMeta,
        eliminadoEn.isAcceptableOrUnknown(
          data['eliminado_en']!,
          _eliminadoEnMeta,
        ),
      );
    }
    if (data.containsKey('pendiente_sync')) {
      context.handle(
        _pendienteSyncMeta,
        pendienteSync.isAcceptableOrUnknown(
          data['pendiente_sync']!,
          _pendienteSyncMeta,
        ),
      );
    }
    if (data.containsKey('jornada')) {
      context.handle(
        _jornadaMeta,
        jornada.isAcceptableOrUnknown(data['jornada']!, _jornadaMeta),
      );
    } else if (isInserting) {
      context.missing(_jornadaMeta);
    }
    if (data.containsKey('fecha')) {
      context.handle(
        _fechaMeta,
        fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta),
      );
    }
    if (data.containsKey('usuario_id')) {
      context.handle(
        _usuarioIdMeta,
        usuarioId.isAcceptableOrUnknown(data['usuario_id']!, _usuarioIdMeta),
      );
    }
    if (data.containsKey('unidades_vendidas')) {
      context.handle(
        _unidadesVendidasMeta,
        unidadesVendidas.isAcceptableOrUnknown(
          data['unidades_vendidas']!,
          _unidadesVendidasMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_unidadesVendidasMeta);
    }
    if (data.containsKey('ventas_esperadas')) {
      context.handle(
        _ventasEsperadasMeta,
        ventasEsperadas.isAcceptableOrUnknown(
          data['ventas_esperadas']!,
          _ventasEsperadasMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ventasEsperadasMeta);
    }
    if (data.containsKey('costo_vendido')) {
      context.handle(
        _costoVendidoMeta,
        costoVendido.isAcceptableOrUnknown(
          data['costo_vendido']!,
          _costoVendidoMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_costoVendidoMeta);
    }
    if (data.containsKey('recaudado')) {
      context.handle(
        _recaudadoMeta,
        recaudado.isAcceptableOrUnknown(data['recaudado']!, _recaudadoMeta),
      );
    } else if (isInserting) {
      context.missing(_recaudadoMeta);
    }
    if (data.containsKey('diferencia')) {
      context.handle(
        _diferenciaMeta,
        diferencia.isAcceptableOrUnknown(data['diferencia']!, _diferenciaMeta),
      );
    } else if (isInserting) {
      context.missing(_diferenciaMeta);
    }
    if (data.containsKey('nota')) {
      context.handle(
        _notaMeta,
        nota.isAcceptableOrUnknown(data['nota']!, _notaMeta),
      );
    }
    if (data.containsKey('anulado')) {
      context.handle(
        _anuladoMeta,
        anulado.isAcceptableOrUnknown(data['anulado']!, _anuladoMeta),
      );
    }
    if (data.containsKey('motivo_anulacion')) {
      context.handle(
        _motivoAnulacionMeta,
        motivoAnulacion.isAcceptableOrUnknown(
          data['motivo_anulacion']!,
          _motivoAnulacionMeta,
        ),
      );
    }
    if (data.containsKey('anulado_por')) {
      context.handle(
        _anuladoPorMeta,
        anuladoPor.isAcceptableOrUnknown(data['anulado_por']!, _anuladoPorMeta),
      );
    }
    if (data.containsKey('anulado_en')) {
      context.handle(
        _anuladoEnMeta,
        anuladoEn.isAcceptableOrUnknown(data['anulado_en']!, _anuladoEnMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Cierre map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Cierre(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado_en'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}actualizado_en'],
      )!,
      eliminadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}eliminado_en'],
      ),
      pendienteSync: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pendiente_sync'],
      )!,
      jornada: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}jornada'],
      )!,
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha'],
      )!,
      usuarioId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usuario_id'],
      ),
      unidadesVendidas: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unidades_vendidas'],
      )!,
      ventasEsperadas: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ventas_esperadas'],
      )!,
      costoVendido: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}costo_vendido'],
      )!,
      recaudado: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recaudado'],
      )!,
      diferencia: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}diferencia'],
      )!,
      nota: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nota'],
      ),
      anulado: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}anulado'],
      )!,
      motivoAnulacion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}motivo_anulacion'],
      ),
      anuladoPor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}anulado_por'],
      ),
      anuladoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}anulado_en'],
      ),
    );
  }

  @override
  $CierresTable createAlias(String alias) {
    return $CierresTable(attachedDatabase, alias);
  }
}

class Cierre extends DataClass implements Insertable<Cierre> {
  final String id;
  final DateTime creadoEn;
  final DateTime actualizadoEn;
  final DateTime? eliminadoEn;
  final bool pendienteSync;

  /// La noche que se cierra (según la hora de corte).
  final DateTime jornada;
  final DateTime fecha;
  final String? usuarioId;
  final int unidadesVendidas;

  /// Lo vendido por el precio de venta de cada producto en ese momento.
  final int ventasEsperadas;

  /// Lo vendido por el costo de cada producto en ese momento.
  final int costoVendido;

  /// Dinero que entró, sumando todos los métodos de pago.
  final int recaudado;

  /// Recaudado menos ventas esperadas: negativo = faltante.
  final int diferencia;
  final String? nota;

  /// Un cierre anulado se puede volver a hacer (corrección).
  final bool anulado;
  final String? motivoAnulacion;
  final String? anuladoPor;
  final DateTime? anuladoEn;
  const Cierre({
    required this.id,
    required this.creadoEn,
    required this.actualizadoEn,
    this.eliminadoEn,
    required this.pendienteSync,
    required this.jornada,
    required this.fecha,
    this.usuarioId,
    required this.unidadesVendidas,
    required this.ventasEsperadas,
    required this.costoVendido,
    required this.recaudado,
    required this.diferencia,
    this.nota,
    required this.anulado,
    this.motivoAnulacion,
    this.anuladoPor,
    this.anuladoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['creado_en'] = Variable<DateTime>(creadoEn);
    map['actualizado_en'] = Variable<DateTime>(actualizadoEn);
    if (!nullToAbsent || eliminadoEn != null) {
      map['eliminado_en'] = Variable<DateTime>(eliminadoEn);
    }
    map['pendiente_sync'] = Variable<bool>(pendienteSync);
    map['jornada'] = Variable<DateTime>(jornada);
    map['fecha'] = Variable<DateTime>(fecha);
    if (!nullToAbsent || usuarioId != null) {
      map['usuario_id'] = Variable<String>(usuarioId);
    }
    map['unidades_vendidas'] = Variable<int>(unidadesVendidas);
    map['ventas_esperadas'] = Variable<int>(ventasEsperadas);
    map['costo_vendido'] = Variable<int>(costoVendido);
    map['recaudado'] = Variable<int>(recaudado);
    map['diferencia'] = Variable<int>(diferencia);
    if (!nullToAbsent || nota != null) {
      map['nota'] = Variable<String>(nota);
    }
    map['anulado'] = Variable<bool>(anulado);
    if (!nullToAbsent || motivoAnulacion != null) {
      map['motivo_anulacion'] = Variable<String>(motivoAnulacion);
    }
    if (!nullToAbsent || anuladoPor != null) {
      map['anulado_por'] = Variable<String>(anuladoPor);
    }
    if (!nullToAbsent || anuladoEn != null) {
      map['anulado_en'] = Variable<DateTime>(anuladoEn);
    }
    return map;
  }

  CierresCompanion toCompanion(bool nullToAbsent) {
    return CierresCompanion(
      id: Value(id),
      creadoEn: Value(creadoEn),
      actualizadoEn: Value(actualizadoEn),
      eliminadoEn: eliminadoEn == null && nullToAbsent
          ? const Value.absent()
          : Value(eliminadoEn),
      pendienteSync: Value(pendienteSync),
      jornada: Value(jornada),
      fecha: Value(fecha),
      usuarioId: usuarioId == null && nullToAbsent
          ? const Value.absent()
          : Value(usuarioId),
      unidadesVendidas: Value(unidadesVendidas),
      ventasEsperadas: Value(ventasEsperadas),
      costoVendido: Value(costoVendido),
      recaudado: Value(recaudado),
      diferencia: Value(diferencia),
      nota: nota == null && nullToAbsent ? const Value.absent() : Value(nota),
      anulado: Value(anulado),
      motivoAnulacion: motivoAnulacion == null && nullToAbsent
          ? const Value.absent()
          : Value(motivoAnulacion),
      anuladoPor: anuladoPor == null && nullToAbsent
          ? const Value.absent()
          : Value(anuladoPor),
      anuladoEn: anuladoEn == null && nullToAbsent
          ? const Value.absent()
          : Value(anuladoEn),
    );
  }

  factory Cierre.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Cierre(
      id: serializer.fromJson<String>(json['id']),
      creadoEn: serializer.fromJson<DateTime>(json['creadoEn']),
      actualizadoEn: serializer.fromJson<DateTime>(json['actualizadoEn']),
      eliminadoEn: serializer.fromJson<DateTime?>(json['eliminadoEn']),
      pendienteSync: serializer.fromJson<bool>(json['pendienteSync']),
      jornada: serializer.fromJson<DateTime>(json['jornada']),
      fecha: serializer.fromJson<DateTime>(json['fecha']),
      usuarioId: serializer.fromJson<String?>(json['usuarioId']),
      unidadesVendidas: serializer.fromJson<int>(json['unidadesVendidas']),
      ventasEsperadas: serializer.fromJson<int>(json['ventasEsperadas']),
      costoVendido: serializer.fromJson<int>(json['costoVendido']),
      recaudado: serializer.fromJson<int>(json['recaudado']),
      diferencia: serializer.fromJson<int>(json['diferencia']),
      nota: serializer.fromJson<String?>(json['nota']),
      anulado: serializer.fromJson<bool>(json['anulado']),
      motivoAnulacion: serializer.fromJson<String?>(json['motivoAnulacion']),
      anuladoPor: serializer.fromJson<String?>(json['anuladoPor']),
      anuladoEn: serializer.fromJson<DateTime?>(json['anuladoEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'creadoEn': serializer.toJson<DateTime>(creadoEn),
      'actualizadoEn': serializer.toJson<DateTime>(actualizadoEn),
      'eliminadoEn': serializer.toJson<DateTime?>(eliminadoEn),
      'pendienteSync': serializer.toJson<bool>(pendienteSync),
      'jornada': serializer.toJson<DateTime>(jornada),
      'fecha': serializer.toJson<DateTime>(fecha),
      'usuarioId': serializer.toJson<String?>(usuarioId),
      'unidadesVendidas': serializer.toJson<int>(unidadesVendidas),
      'ventasEsperadas': serializer.toJson<int>(ventasEsperadas),
      'costoVendido': serializer.toJson<int>(costoVendido),
      'recaudado': serializer.toJson<int>(recaudado),
      'diferencia': serializer.toJson<int>(diferencia),
      'nota': serializer.toJson<String?>(nota),
      'anulado': serializer.toJson<bool>(anulado),
      'motivoAnulacion': serializer.toJson<String?>(motivoAnulacion),
      'anuladoPor': serializer.toJson<String?>(anuladoPor),
      'anuladoEn': serializer.toJson<DateTime?>(anuladoEn),
    };
  }

  Cierre copyWith({
    String? id,
    DateTime? creadoEn,
    DateTime? actualizadoEn,
    Value<DateTime?> eliminadoEn = const Value.absent(),
    bool? pendienteSync,
    DateTime? jornada,
    DateTime? fecha,
    Value<String?> usuarioId = const Value.absent(),
    int? unidadesVendidas,
    int? ventasEsperadas,
    int? costoVendido,
    int? recaudado,
    int? diferencia,
    Value<String?> nota = const Value.absent(),
    bool? anulado,
    Value<String?> motivoAnulacion = const Value.absent(),
    Value<String?> anuladoPor = const Value.absent(),
    Value<DateTime?> anuladoEn = const Value.absent(),
  }) => Cierre(
    id: id ?? this.id,
    creadoEn: creadoEn ?? this.creadoEn,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
    eliminadoEn: eliminadoEn.present ? eliminadoEn.value : this.eliminadoEn,
    pendienteSync: pendienteSync ?? this.pendienteSync,
    jornada: jornada ?? this.jornada,
    fecha: fecha ?? this.fecha,
    usuarioId: usuarioId.present ? usuarioId.value : this.usuarioId,
    unidadesVendidas: unidadesVendidas ?? this.unidadesVendidas,
    ventasEsperadas: ventasEsperadas ?? this.ventasEsperadas,
    costoVendido: costoVendido ?? this.costoVendido,
    recaudado: recaudado ?? this.recaudado,
    diferencia: diferencia ?? this.diferencia,
    nota: nota.present ? nota.value : this.nota,
    anulado: anulado ?? this.anulado,
    motivoAnulacion: motivoAnulacion.present
        ? motivoAnulacion.value
        : this.motivoAnulacion,
    anuladoPor: anuladoPor.present ? anuladoPor.value : this.anuladoPor,
    anuladoEn: anuladoEn.present ? anuladoEn.value : this.anuladoEn,
  );
  Cierre copyWithCompanion(CierresCompanion data) {
    return Cierre(
      id: data.id.present ? data.id.value : this.id,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      actualizadoEn: data.actualizadoEn.present
          ? data.actualizadoEn.value
          : this.actualizadoEn,
      eliminadoEn: data.eliminadoEn.present
          ? data.eliminadoEn.value
          : this.eliminadoEn,
      pendienteSync: data.pendienteSync.present
          ? data.pendienteSync.value
          : this.pendienteSync,
      jornada: data.jornada.present ? data.jornada.value : this.jornada,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
      usuarioId: data.usuarioId.present ? data.usuarioId.value : this.usuarioId,
      unidadesVendidas: data.unidadesVendidas.present
          ? data.unidadesVendidas.value
          : this.unidadesVendidas,
      ventasEsperadas: data.ventasEsperadas.present
          ? data.ventasEsperadas.value
          : this.ventasEsperadas,
      costoVendido: data.costoVendido.present
          ? data.costoVendido.value
          : this.costoVendido,
      recaudado: data.recaudado.present ? data.recaudado.value : this.recaudado,
      diferencia: data.diferencia.present
          ? data.diferencia.value
          : this.diferencia,
      nota: data.nota.present ? data.nota.value : this.nota,
      anulado: data.anulado.present ? data.anulado.value : this.anulado,
      motivoAnulacion: data.motivoAnulacion.present
          ? data.motivoAnulacion.value
          : this.motivoAnulacion,
      anuladoPor: data.anuladoPor.present
          ? data.anuladoPor.value
          : this.anuladoPor,
      anuladoEn: data.anuladoEn.present ? data.anuladoEn.value : this.anuladoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Cierre(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('pendienteSync: $pendienteSync, ')
          ..write('jornada: $jornada, ')
          ..write('fecha: $fecha, ')
          ..write('usuarioId: $usuarioId, ')
          ..write('unidadesVendidas: $unidadesVendidas, ')
          ..write('ventasEsperadas: $ventasEsperadas, ')
          ..write('costoVendido: $costoVendido, ')
          ..write('recaudado: $recaudado, ')
          ..write('diferencia: $diferencia, ')
          ..write('nota: $nota, ')
          ..write('anulado: $anulado, ')
          ..write('motivoAnulacion: $motivoAnulacion, ')
          ..write('anuladoPor: $anuladoPor, ')
          ..write('anuladoEn: $anuladoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    pendienteSync,
    jornada,
    fecha,
    usuarioId,
    unidadesVendidas,
    ventasEsperadas,
    costoVendido,
    recaudado,
    diferencia,
    nota,
    anulado,
    motivoAnulacion,
    anuladoPor,
    anuladoEn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Cierre &&
          other.id == this.id &&
          other.creadoEn == this.creadoEn &&
          other.actualizadoEn == this.actualizadoEn &&
          other.eliminadoEn == this.eliminadoEn &&
          other.pendienteSync == this.pendienteSync &&
          other.jornada == this.jornada &&
          other.fecha == this.fecha &&
          other.usuarioId == this.usuarioId &&
          other.unidadesVendidas == this.unidadesVendidas &&
          other.ventasEsperadas == this.ventasEsperadas &&
          other.costoVendido == this.costoVendido &&
          other.recaudado == this.recaudado &&
          other.diferencia == this.diferencia &&
          other.nota == this.nota &&
          other.anulado == this.anulado &&
          other.motivoAnulacion == this.motivoAnulacion &&
          other.anuladoPor == this.anuladoPor &&
          other.anuladoEn == this.anuladoEn);
}

class CierresCompanion extends UpdateCompanion<Cierre> {
  final Value<String> id;
  final Value<DateTime> creadoEn;
  final Value<DateTime> actualizadoEn;
  final Value<DateTime?> eliminadoEn;
  final Value<bool> pendienteSync;
  final Value<DateTime> jornada;
  final Value<DateTime> fecha;
  final Value<String?> usuarioId;
  final Value<int> unidadesVendidas;
  final Value<int> ventasEsperadas;
  final Value<int> costoVendido;
  final Value<int> recaudado;
  final Value<int> diferencia;
  final Value<String?> nota;
  final Value<bool> anulado;
  final Value<String?> motivoAnulacion;
  final Value<String?> anuladoPor;
  final Value<DateTime?> anuladoEn;
  final Value<int> rowid;
  const CierresCompanion({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.pendienteSync = const Value.absent(),
    this.jornada = const Value.absent(),
    this.fecha = const Value.absent(),
    this.usuarioId = const Value.absent(),
    this.unidadesVendidas = const Value.absent(),
    this.ventasEsperadas = const Value.absent(),
    this.costoVendido = const Value.absent(),
    this.recaudado = const Value.absent(),
    this.diferencia = const Value.absent(),
    this.nota = const Value.absent(),
    this.anulado = const Value.absent(),
    this.motivoAnulacion = const Value.absent(),
    this.anuladoPor = const Value.absent(),
    this.anuladoEn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CierresCompanion.insert({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.pendienteSync = const Value.absent(),
    required DateTime jornada,
    this.fecha = const Value.absent(),
    this.usuarioId = const Value.absent(),
    required int unidadesVendidas,
    required int ventasEsperadas,
    required int costoVendido,
    required int recaudado,
    required int diferencia,
    this.nota = const Value.absent(),
    this.anulado = const Value.absent(),
    this.motivoAnulacion = const Value.absent(),
    this.anuladoPor = const Value.absent(),
    this.anuladoEn = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : jornada = Value(jornada),
       unidadesVendidas = Value(unidadesVendidas),
       ventasEsperadas = Value(ventasEsperadas),
       costoVendido = Value(costoVendido),
       recaudado = Value(recaudado),
       diferencia = Value(diferencia);
  static Insertable<Cierre> custom({
    Expression<String>? id,
    Expression<DateTime>? creadoEn,
    Expression<DateTime>? actualizadoEn,
    Expression<DateTime>? eliminadoEn,
    Expression<bool>? pendienteSync,
    Expression<DateTime>? jornada,
    Expression<DateTime>? fecha,
    Expression<String>? usuarioId,
    Expression<int>? unidadesVendidas,
    Expression<int>? ventasEsperadas,
    Expression<int>? costoVendido,
    Expression<int>? recaudado,
    Expression<int>? diferencia,
    Expression<String>? nota,
    Expression<bool>? anulado,
    Expression<String>? motivoAnulacion,
    Expression<String>? anuladoPor,
    Expression<DateTime>? anuladoEn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (eliminadoEn != null) 'eliminado_en': eliminadoEn,
      if (pendienteSync != null) 'pendiente_sync': pendienteSync,
      if (jornada != null) 'jornada': jornada,
      if (fecha != null) 'fecha': fecha,
      if (usuarioId != null) 'usuario_id': usuarioId,
      if (unidadesVendidas != null) 'unidades_vendidas': unidadesVendidas,
      if (ventasEsperadas != null) 'ventas_esperadas': ventasEsperadas,
      if (costoVendido != null) 'costo_vendido': costoVendido,
      if (recaudado != null) 'recaudado': recaudado,
      if (diferencia != null) 'diferencia': diferencia,
      if (nota != null) 'nota': nota,
      if (anulado != null) 'anulado': anulado,
      if (motivoAnulacion != null) 'motivo_anulacion': motivoAnulacion,
      if (anuladoPor != null) 'anulado_por': anuladoPor,
      if (anuladoEn != null) 'anulado_en': anuladoEn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CierresCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? creadoEn,
    Value<DateTime>? actualizadoEn,
    Value<DateTime?>? eliminadoEn,
    Value<bool>? pendienteSync,
    Value<DateTime>? jornada,
    Value<DateTime>? fecha,
    Value<String?>? usuarioId,
    Value<int>? unidadesVendidas,
    Value<int>? ventasEsperadas,
    Value<int>? costoVendido,
    Value<int>? recaudado,
    Value<int>? diferencia,
    Value<String?>? nota,
    Value<bool>? anulado,
    Value<String?>? motivoAnulacion,
    Value<String?>? anuladoPor,
    Value<DateTime?>? anuladoEn,
    Value<int>? rowid,
  }) {
    return CierresCompanion(
      id: id ?? this.id,
      creadoEn: creadoEn ?? this.creadoEn,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      eliminadoEn: eliminadoEn ?? this.eliminadoEn,
      pendienteSync: pendienteSync ?? this.pendienteSync,
      jornada: jornada ?? this.jornada,
      fecha: fecha ?? this.fecha,
      usuarioId: usuarioId ?? this.usuarioId,
      unidadesVendidas: unidadesVendidas ?? this.unidadesVendidas,
      ventasEsperadas: ventasEsperadas ?? this.ventasEsperadas,
      costoVendido: costoVendido ?? this.costoVendido,
      recaudado: recaudado ?? this.recaudado,
      diferencia: diferencia ?? this.diferencia,
      nota: nota ?? this.nota,
      anulado: anulado ?? this.anulado,
      motivoAnulacion: motivoAnulacion ?? this.motivoAnulacion,
      anuladoPor: anuladoPor ?? this.anuladoPor,
      anuladoEn: anuladoEn ?? this.anuladoEn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<DateTime>(creadoEn.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<DateTime>(actualizadoEn.value);
    }
    if (eliminadoEn.present) {
      map['eliminado_en'] = Variable<DateTime>(eliminadoEn.value);
    }
    if (pendienteSync.present) {
      map['pendiente_sync'] = Variable<bool>(pendienteSync.value);
    }
    if (jornada.present) {
      map['jornada'] = Variable<DateTime>(jornada.value);
    }
    if (fecha.present) {
      map['fecha'] = Variable<DateTime>(fecha.value);
    }
    if (usuarioId.present) {
      map['usuario_id'] = Variable<String>(usuarioId.value);
    }
    if (unidadesVendidas.present) {
      map['unidades_vendidas'] = Variable<int>(unidadesVendidas.value);
    }
    if (ventasEsperadas.present) {
      map['ventas_esperadas'] = Variable<int>(ventasEsperadas.value);
    }
    if (costoVendido.present) {
      map['costo_vendido'] = Variable<int>(costoVendido.value);
    }
    if (recaudado.present) {
      map['recaudado'] = Variable<int>(recaudado.value);
    }
    if (diferencia.present) {
      map['diferencia'] = Variable<int>(diferencia.value);
    }
    if (nota.present) {
      map['nota'] = Variable<String>(nota.value);
    }
    if (anulado.present) {
      map['anulado'] = Variable<bool>(anulado.value);
    }
    if (motivoAnulacion.present) {
      map['motivo_anulacion'] = Variable<String>(motivoAnulacion.value);
    }
    if (anuladoPor.present) {
      map['anulado_por'] = Variable<String>(anuladoPor.value);
    }
    if (anuladoEn.present) {
      map['anulado_en'] = Variable<DateTime>(anuladoEn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CierresCompanion(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('pendienteSync: $pendienteSync, ')
          ..write('jornada: $jornada, ')
          ..write('fecha: $fecha, ')
          ..write('usuarioId: $usuarioId, ')
          ..write('unidadesVendidas: $unidadesVendidas, ')
          ..write('ventasEsperadas: $ventasEsperadas, ')
          ..write('costoVendido: $costoVendido, ')
          ..write('recaudado: $recaudado, ')
          ..write('diferencia: $diferencia, ')
          ..write('nota: $nota, ')
          ..write('anulado: $anulado, ')
          ..write('motivoAnulacion: $motivoAnulacion, ')
          ..write('anuladoPor: $anuladoPor, ')
          ..write('anuladoEn: $anuladoEn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LineasCierreTable extends LineasCierre
    with TableInfo<$LineasCierreTable, LineaCierre> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LineasCierreTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nuevoId,
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> creadoEn = GeneratedColumn<DateTime>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta(
    'actualizadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> actualizadoEn =
      GeneratedColumn<DateTime>(
        'actualizado_en',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
        clientDefault: DateTime.now,
      );
  static const VerificationMeta _eliminadoEnMeta = const VerificationMeta(
    'eliminadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> eliminadoEn = GeneratedColumn<DateTime>(
    'eliminado_en',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pendienteSyncMeta = const VerificationMeta(
    'pendienteSync',
  );
  @override
  late final GeneratedColumn<bool> pendienteSync = GeneratedColumn<bool>(
    'pendiente_sync',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pendiente_sync" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _cierreIdMeta = const VerificationMeta(
    'cierreId',
  );
  @override
  late final GeneratedColumn<String> cierreId = GeneratedColumn<String>(
    'cierre_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cierres (id)',
    ),
  );
  static const VerificationMeta _productoIdMeta = const VerificationMeta(
    'productoId',
  );
  @override
  late final GeneratedColumn<String> productoId = GeneratedColumn<String>(
    'producto_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES productos (id)',
    ),
  );
  static const VerificationMeta _stockInicialMeta = const VerificationMeta(
    'stockInicial',
  );
  @override
  late final GeneratedColumn<int> stockInicial = GeneratedColumn<int>(
    'stock_inicial',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entradasMeta = const VerificationMeta(
    'entradas',
  );
  @override
  late final GeneratedColumn<int> entradas = GeneratedColumn<int>(
    'entradas',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _salidasMeta = const VerificationMeta(
    'salidas',
  );
  @override
  late final GeneratedColumn<int> salidas = GeneratedColumn<int>(
    'salidas',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ajustesMeta = const VerificationMeta(
    'ajustes',
  );
  @override
  late final GeneratedColumn<int> ajustes = GeneratedColumn<int>(
    'ajustes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stockSistemaMeta = const VerificationMeta(
    'stockSistema',
  );
  @override
  late final GeneratedColumn<int> stockSistema = GeneratedColumn<int>(
    'stock_sistema',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contadoMeta = const VerificationMeta(
    'contado',
  );
  @override
  late final GeneratedColumn<int> contado = GeneratedColumn<int>(
    'contado',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _vendidoMeta = const VerificationMeta(
    'vendido',
  );
  @override
  late final GeneratedColumn<int> vendido = GeneratedColumn<int>(
    'vendido',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sobranteMeta = const VerificationMeta(
    'sobrante',
  );
  @override
  late final GeneratedColumn<int> sobrante = GeneratedColumn<int>(
    'sobrante',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _precioVentaMeta = const VerificationMeta(
    'precioVenta',
  );
  @override
  late final GeneratedColumn<int> precioVenta = GeneratedColumn<int>(
    'precio_venta',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _costoUnitarioMeta = const VerificationMeta(
    'costoUnitario',
  );
  @override
  late final GeneratedColumn<int> costoUnitario = GeneratedColumn<int>(
    'costo_unitario',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    pendienteSync,
    cierreId,
    productoId,
    stockInicial,
    entradas,
    salidas,
    ajustes,
    stockSistema,
    contado,
    vendido,
    sobrante,
    precioVenta,
    costoUnitario,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lineas_cierre';
  @override
  VerificationContext validateIntegrity(
    Insertable<LineaCierre> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(
          data['actualizado_en']!,
          _actualizadoEnMeta,
        ),
      );
    }
    if (data.containsKey('eliminado_en')) {
      context.handle(
        _eliminadoEnMeta,
        eliminadoEn.isAcceptableOrUnknown(
          data['eliminado_en']!,
          _eliminadoEnMeta,
        ),
      );
    }
    if (data.containsKey('pendiente_sync')) {
      context.handle(
        _pendienteSyncMeta,
        pendienteSync.isAcceptableOrUnknown(
          data['pendiente_sync']!,
          _pendienteSyncMeta,
        ),
      );
    }
    if (data.containsKey('cierre_id')) {
      context.handle(
        _cierreIdMeta,
        cierreId.isAcceptableOrUnknown(data['cierre_id']!, _cierreIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cierreIdMeta);
    }
    if (data.containsKey('producto_id')) {
      context.handle(
        _productoIdMeta,
        productoId.isAcceptableOrUnknown(data['producto_id']!, _productoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productoIdMeta);
    }
    if (data.containsKey('stock_inicial')) {
      context.handle(
        _stockInicialMeta,
        stockInicial.isAcceptableOrUnknown(
          data['stock_inicial']!,
          _stockInicialMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_stockInicialMeta);
    }
    if (data.containsKey('entradas')) {
      context.handle(
        _entradasMeta,
        entradas.isAcceptableOrUnknown(data['entradas']!, _entradasMeta),
      );
    } else if (isInserting) {
      context.missing(_entradasMeta);
    }
    if (data.containsKey('salidas')) {
      context.handle(
        _salidasMeta,
        salidas.isAcceptableOrUnknown(data['salidas']!, _salidasMeta),
      );
    } else if (isInserting) {
      context.missing(_salidasMeta);
    }
    if (data.containsKey('ajustes')) {
      context.handle(
        _ajustesMeta,
        ajustes.isAcceptableOrUnknown(data['ajustes']!, _ajustesMeta),
      );
    } else if (isInserting) {
      context.missing(_ajustesMeta);
    }
    if (data.containsKey('stock_sistema')) {
      context.handle(
        _stockSistemaMeta,
        stockSistema.isAcceptableOrUnknown(
          data['stock_sistema']!,
          _stockSistemaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_stockSistemaMeta);
    }
    if (data.containsKey('contado')) {
      context.handle(
        _contadoMeta,
        contado.isAcceptableOrUnknown(data['contado']!, _contadoMeta),
      );
    } else if (isInserting) {
      context.missing(_contadoMeta);
    }
    if (data.containsKey('vendido')) {
      context.handle(
        _vendidoMeta,
        vendido.isAcceptableOrUnknown(data['vendido']!, _vendidoMeta),
      );
    } else if (isInserting) {
      context.missing(_vendidoMeta);
    }
    if (data.containsKey('sobrante')) {
      context.handle(
        _sobranteMeta,
        sobrante.isAcceptableOrUnknown(data['sobrante']!, _sobranteMeta),
      );
    } else if (isInserting) {
      context.missing(_sobranteMeta);
    }
    if (data.containsKey('precio_venta')) {
      context.handle(
        _precioVentaMeta,
        precioVenta.isAcceptableOrUnknown(
          data['precio_venta']!,
          _precioVentaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_precioVentaMeta);
    }
    if (data.containsKey('costo_unitario')) {
      context.handle(
        _costoUnitarioMeta,
        costoUnitario.isAcceptableOrUnknown(
          data['costo_unitario']!,
          _costoUnitarioMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_costoUnitarioMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LineaCierre map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LineaCierre(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado_en'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}actualizado_en'],
      )!,
      eliminadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}eliminado_en'],
      ),
      pendienteSync: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pendiente_sync'],
      )!,
      cierreId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cierre_id'],
      )!,
      productoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}producto_id'],
      )!,
      stockInicial: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stock_inicial'],
      )!,
      entradas: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}entradas'],
      )!,
      salidas: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}salidas'],
      )!,
      ajustes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ajustes'],
      )!,
      stockSistema: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stock_sistema'],
      )!,
      contado: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}contado'],
      )!,
      vendido: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}vendido'],
      )!,
      sobrante: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sobrante'],
      )!,
      precioVenta: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}precio_venta'],
      )!,
      costoUnitario: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}costo_unitario'],
      )!,
    );
  }

  @override
  $LineasCierreTable createAlias(String alias) {
    return $LineasCierreTable(attachedDatabase, alias);
  }
}

class LineaCierre extends DataClass implements Insertable<LineaCierre> {
  final String id;
  final DateTime creadoEn;
  final DateTime actualizadoEn;
  final DateTime? eliminadoEn;
  final bool pendienteSync;
  final String cierreId;
  final String productoId;

  /// Inicial + entradas - salidas + ajustes = sistema.
  final int stockInicial;
  final int entradas;
  final int salidas;
  final int ajustes;
  final int stockSistema;
  final int contado;

  /// Sistema - contado (si es positivo).
  final int vendido;

  /// Contado - sistema (si hubo más de lo esperado).
  final int sobrante;
  final int precioVenta;
  final int costoUnitario;
  const LineaCierre({
    required this.id,
    required this.creadoEn,
    required this.actualizadoEn,
    this.eliminadoEn,
    required this.pendienteSync,
    required this.cierreId,
    required this.productoId,
    required this.stockInicial,
    required this.entradas,
    required this.salidas,
    required this.ajustes,
    required this.stockSistema,
    required this.contado,
    required this.vendido,
    required this.sobrante,
    required this.precioVenta,
    required this.costoUnitario,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['creado_en'] = Variable<DateTime>(creadoEn);
    map['actualizado_en'] = Variable<DateTime>(actualizadoEn);
    if (!nullToAbsent || eliminadoEn != null) {
      map['eliminado_en'] = Variable<DateTime>(eliminadoEn);
    }
    map['pendiente_sync'] = Variable<bool>(pendienteSync);
    map['cierre_id'] = Variable<String>(cierreId);
    map['producto_id'] = Variable<String>(productoId);
    map['stock_inicial'] = Variable<int>(stockInicial);
    map['entradas'] = Variable<int>(entradas);
    map['salidas'] = Variable<int>(salidas);
    map['ajustes'] = Variable<int>(ajustes);
    map['stock_sistema'] = Variable<int>(stockSistema);
    map['contado'] = Variable<int>(contado);
    map['vendido'] = Variable<int>(vendido);
    map['sobrante'] = Variable<int>(sobrante);
    map['precio_venta'] = Variable<int>(precioVenta);
    map['costo_unitario'] = Variable<int>(costoUnitario);
    return map;
  }

  LineasCierreCompanion toCompanion(bool nullToAbsent) {
    return LineasCierreCompanion(
      id: Value(id),
      creadoEn: Value(creadoEn),
      actualizadoEn: Value(actualizadoEn),
      eliminadoEn: eliminadoEn == null && nullToAbsent
          ? const Value.absent()
          : Value(eliminadoEn),
      pendienteSync: Value(pendienteSync),
      cierreId: Value(cierreId),
      productoId: Value(productoId),
      stockInicial: Value(stockInicial),
      entradas: Value(entradas),
      salidas: Value(salidas),
      ajustes: Value(ajustes),
      stockSistema: Value(stockSistema),
      contado: Value(contado),
      vendido: Value(vendido),
      sobrante: Value(sobrante),
      precioVenta: Value(precioVenta),
      costoUnitario: Value(costoUnitario),
    );
  }

  factory LineaCierre.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LineaCierre(
      id: serializer.fromJson<String>(json['id']),
      creadoEn: serializer.fromJson<DateTime>(json['creadoEn']),
      actualizadoEn: serializer.fromJson<DateTime>(json['actualizadoEn']),
      eliminadoEn: serializer.fromJson<DateTime?>(json['eliminadoEn']),
      pendienteSync: serializer.fromJson<bool>(json['pendienteSync']),
      cierreId: serializer.fromJson<String>(json['cierreId']),
      productoId: serializer.fromJson<String>(json['productoId']),
      stockInicial: serializer.fromJson<int>(json['stockInicial']),
      entradas: serializer.fromJson<int>(json['entradas']),
      salidas: serializer.fromJson<int>(json['salidas']),
      ajustes: serializer.fromJson<int>(json['ajustes']),
      stockSistema: serializer.fromJson<int>(json['stockSistema']),
      contado: serializer.fromJson<int>(json['contado']),
      vendido: serializer.fromJson<int>(json['vendido']),
      sobrante: serializer.fromJson<int>(json['sobrante']),
      precioVenta: serializer.fromJson<int>(json['precioVenta']),
      costoUnitario: serializer.fromJson<int>(json['costoUnitario']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'creadoEn': serializer.toJson<DateTime>(creadoEn),
      'actualizadoEn': serializer.toJson<DateTime>(actualizadoEn),
      'eliminadoEn': serializer.toJson<DateTime?>(eliminadoEn),
      'pendienteSync': serializer.toJson<bool>(pendienteSync),
      'cierreId': serializer.toJson<String>(cierreId),
      'productoId': serializer.toJson<String>(productoId),
      'stockInicial': serializer.toJson<int>(stockInicial),
      'entradas': serializer.toJson<int>(entradas),
      'salidas': serializer.toJson<int>(salidas),
      'ajustes': serializer.toJson<int>(ajustes),
      'stockSistema': serializer.toJson<int>(stockSistema),
      'contado': serializer.toJson<int>(contado),
      'vendido': serializer.toJson<int>(vendido),
      'sobrante': serializer.toJson<int>(sobrante),
      'precioVenta': serializer.toJson<int>(precioVenta),
      'costoUnitario': serializer.toJson<int>(costoUnitario),
    };
  }

  LineaCierre copyWith({
    String? id,
    DateTime? creadoEn,
    DateTime? actualizadoEn,
    Value<DateTime?> eliminadoEn = const Value.absent(),
    bool? pendienteSync,
    String? cierreId,
    String? productoId,
    int? stockInicial,
    int? entradas,
    int? salidas,
    int? ajustes,
    int? stockSistema,
    int? contado,
    int? vendido,
    int? sobrante,
    int? precioVenta,
    int? costoUnitario,
  }) => LineaCierre(
    id: id ?? this.id,
    creadoEn: creadoEn ?? this.creadoEn,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
    eliminadoEn: eliminadoEn.present ? eliminadoEn.value : this.eliminadoEn,
    pendienteSync: pendienteSync ?? this.pendienteSync,
    cierreId: cierreId ?? this.cierreId,
    productoId: productoId ?? this.productoId,
    stockInicial: stockInicial ?? this.stockInicial,
    entradas: entradas ?? this.entradas,
    salidas: salidas ?? this.salidas,
    ajustes: ajustes ?? this.ajustes,
    stockSistema: stockSistema ?? this.stockSistema,
    contado: contado ?? this.contado,
    vendido: vendido ?? this.vendido,
    sobrante: sobrante ?? this.sobrante,
    precioVenta: precioVenta ?? this.precioVenta,
    costoUnitario: costoUnitario ?? this.costoUnitario,
  );
  LineaCierre copyWithCompanion(LineasCierreCompanion data) {
    return LineaCierre(
      id: data.id.present ? data.id.value : this.id,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      actualizadoEn: data.actualizadoEn.present
          ? data.actualizadoEn.value
          : this.actualizadoEn,
      eliminadoEn: data.eliminadoEn.present
          ? data.eliminadoEn.value
          : this.eliminadoEn,
      pendienteSync: data.pendienteSync.present
          ? data.pendienteSync.value
          : this.pendienteSync,
      cierreId: data.cierreId.present ? data.cierreId.value : this.cierreId,
      productoId: data.productoId.present
          ? data.productoId.value
          : this.productoId,
      stockInicial: data.stockInicial.present
          ? data.stockInicial.value
          : this.stockInicial,
      entradas: data.entradas.present ? data.entradas.value : this.entradas,
      salidas: data.salidas.present ? data.salidas.value : this.salidas,
      ajustes: data.ajustes.present ? data.ajustes.value : this.ajustes,
      stockSistema: data.stockSistema.present
          ? data.stockSistema.value
          : this.stockSistema,
      contado: data.contado.present ? data.contado.value : this.contado,
      vendido: data.vendido.present ? data.vendido.value : this.vendido,
      sobrante: data.sobrante.present ? data.sobrante.value : this.sobrante,
      precioVenta: data.precioVenta.present
          ? data.precioVenta.value
          : this.precioVenta,
      costoUnitario: data.costoUnitario.present
          ? data.costoUnitario.value
          : this.costoUnitario,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LineaCierre(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('pendienteSync: $pendienteSync, ')
          ..write('cierreId: $cierreId, ')
          ..write('productoId: $productoId, ')
          ..write('stockInicial: $stockInicial, ')
          ..write('entradas: $entradas, ')
          ..write('salidas: $salidas, ')
          ..write('ajustes: $ajustes, ')
          ..write('stockSistema: $stockSistema, ')
          ..write('contado: $contado, ')
          ..write('vendido: $vendido, ')
          ..write('sobrante: $sobrante, ')
          ..write('precioVenta: $precioVenta, ')
          ..write('costoUnitario: $costoUnitario')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    pendienteSync,
    cierreId,
    productoId,
    stockInicial,
    entradas,
    salidas,
    ajustes,
    stockSistema,
    contado,
    vendido,
    sobrante,
    precioVenta,
    costoUnitario,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LineaCierre &&
          other.id == this.id &&
          other.creadoEn == this.creadoEn &&
          other.actualizadoEn == this.actualizadoEn &&
          other.eliminadoEn == this.eliminadoEn &&
          other.pendienteSync == this.pendienteSync &&
          other.cierreId == this.cierreId &&
          other.productoId == this.productoId &&
          other.stockInicial == this.stockInicial &&
          other.entradas == this.entradas &&
          other.salidas == this.salidas &&
          other.ajustes == this.ajustes &&
          other.stockSistema == this.stockSistema &&
          other.contado == this.contado &&
          other.vendido == this.vendido &&
          other.sobrante == this.sobrante &&
          other.precioVenta == this.precioVenta &&
          other.costoUnitario == this.costoUnitario);
}

class LineasCierreCompanion extends UpdateCompanion<LineaCierre> {
  final Value<String> id;
  final Value<DateTime> creadoEn;
  final Value<DateTime> actualizadoEn;
  final Value<DateTime?> eliminadoEn;
  final Value<bool> pendienteSync;
  final Value<String> cierreId;
  final Value<String> productoId;
  final Value<int> stockInicial;
  final Value<int> entradas;
  final Value<int> salidas;
  final Value<int> ajustes;
  final Value<int> stockSistema;
  final Value<int> contado;
  final Value<int> vendido;
  final Value<int> sobrante;
  final Value<int> precioVenta;
  final Value<int> costoUnitario;
  final Value<int> rowid;
  const LineasCierreCompanion({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.pendienteSync = const Value.absent(),
    this.cierreId = const Value.absent(),
    this.productoId = const Value.absent(),
    this.stockInicial = const Value.absent(),
    this.entradas = const Value.absent(),
    this.salidas = const Value.absent(),
    this.ajustes = const Value.absent(),
    this.stockSistema = const Value.absent(),
    this.contado = const Value.absent(),
    this.vendido = const Value.absent(),
    this.sobrante = const Value.absent(),
    this.precioVenta = const Value.absent(),
    this.costoUnitario = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LineasCierreCompanion.insert({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.pendienteSync = const Value.absent(),
    required String cierreId,
    required String productoId,
    required int stockInicial,
    required int entradas,
    required int salidas,
    required int ajustes,
    required int stockSistema,
    required int contado,
    required int vendido,
    required int sobrante,
    required int precioVenta,
    required int costoUnitario,
    this.rowid = const Value.absent(),
  }) : cierreId = Value(cierreId),
       productoId = Value(productoId),
       stockInicial = Value(stockInicial),
       entradas = Value(entradas),
       salidas = Value(salidas),
       ajustes = Value(ajustes),
       stockSistema = Value(stockSistema),
       contado = Value(contado),
       vendido = Value(vendido),
       sobrante = Value(sobrante),
       precioVenta = Value(precioVenta),
       costoUnitario = Value(costoUnitario);
  static Insertable<LineaCierre> custom({
    Expression<String>? id,
    Expression<DateTime>? creadoEn,
    Expression<DateTime>? actualizadoEn,
    Expression<DateTime>? eliminadoEn,
    Expression<bool>? pendienteSync,
    Expression<String>? cierreId,
    Expression<String>? productoId,
    Expression<int>? stockInicial,
    Expression<int>? entradas,
    Expression<int>? salidas,
    Expression<int>? ajustes,
    Expression<int>? stockSistema,
    Expression<int>? contado,
    Expression<int>? vendido,
    Expression<int>? sobrante,
    Expression<int>? precioVenta,
    Expression<int>? costoUnitario,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (eliminadoEn != null) 'eliminado_en': eliminadoEn,
      if (pendienteSync != null) 'pendiente_sync': pendienteSync,
      if (cierreId != null) 'cierre_id': cierreId,
      if (productoId != null) 'producto_id': productoId,
      if (stockInicial != null) 'stock_inicial': stockInicial,
      if (entradas != null) 'entradas': entradas,
      if (salidas != null) 'salidas': salidas,
      if (ajustes != null) 'ajustes': ajustes,
      if (stockSistema != null) 'stock_sistema': stockSistema,
      if (contado != null) 'contado': contado,
      if (vendido != null) 'vendido': vendido,
      if (sobrante != null) 'sobrante': sobrante,
      if (precioVenta != null) 'precio_venta': precioVenta,
      if (costoUnitario != null) 'costo_unitario': costoUnitario,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LineasCierreCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? creadoEn,
    Value<DateTime>? actualizadoEn,
    Value<DateTime?>? eliminadoEn,
    Value<bool>? pendienteSync,
    Value<String>? cierreId,
    Value<String>? productoId,
    Value<int>? stockInicial,
    Value<int>? entradas,
    Value<int>? salidas,
    Value<int>? ajustes,
    Value<int>? stockSistema,
    Value<int>? contado,
    Value<int>? vendido,
    Value<int>? sobrante,
    Value<int>? precioVenta,
    Value<int>? costoUnitario,
    Value<int>? rowid,
  }) {
    return LineasCierreCompanion(
      id: id ?? this.id,
      creadoEn: creadoEn ?? this.creadoEn,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      eliminadoEn: eliminadoEn ?? this.eliminadoEn,
      pendienteSync: pendienteSync ?? this.pendienteSync,
      cierreId: cierreId ?? this.cierreId,
      productoId: productoId ?? this.productoId,
      stockInicial: stockInicial ?? this.stockInicial,
      entradas: entradas ?? this.entradas,
      salidas: salidas ?? this.salidas,
      ajustes: ajustes ?? this.ajustes,
      stockSistema: stockSistema ?? this.stockSistema,
      contado: contado ?? this.contado,
      vendido: vendido ?? this.vendido,
      sobrante: sobrante ?? this.sobrante,
      precioVenta: precioVenta ?? this.precioVenta,
      costoUnitario: costoUnitario ?? this.costoUnitario,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<DateTime>(creadoEn.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<DateTime>(actualizadoEn.value);
    }
    if (eliminadoEn.present) {
      map['eliminado_en'] = Variable<DateTime>(eliminadoEn.value);
    }
    if (pendienteSync.present) {
      map['pendiente_sync'] = Variable<bool>(pendienteSync.value);
    }
    if (cierreId.present) {
      map['cierre_id'] = Variable<String>(cierreId.value);
    }
    if (productoId.present) {
      map['producto_id'] = Variable<String>(productoId.value);
    }
    if (stockInicial.present) {
      map['stock_inicial'] = Variable<int>(stockInicial.value);
    }
    if (entradas.present) {
      map['entradas'] = Variable<int>(entradas.value);
    }
    if (salidas.present) {
      map['salidas'] = Variable<int>(salidas.value);
    }
    if (ajustes.present) {
      map['ajustes'] = Variable<int>(ajustes.value);
    }
    if (stockSistema.present) {
      map['stock_sistema'] = Variable<int>(stockSistema.value);
    }
    if (contado.present) {
      map['contado'] = Variable<int>(contado.value);
    }
    if (vendido.present) {
      map['vendido'] = Variable<int>(vendido.value);
    }
    if (sobrante.present) {
      map['sobrante'] = Variable<int>(sobrante.value);
    }
    if (precioVenta.present) {
      map['precio_venta'] = Variable<int>(precioVenta.value);
    }
    if (costoUnitario.present) {
      map['costo_unitario'] = Variable<int>(costoUnitario.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LineasCierreCompanion(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('pendienteSync: $pendienteSync, ')
          ..write('cierreId: $cierreId, ')
          ..write('productoId: $productoId, ')
          ..write('stockInicial: $stockInicial, ')
          ..write('entradas: $entradas, ')
          ..write('salidas: $salidas, ')
          ..write('ajustes: $ajustes, ')
          ..write('stockSistema: $stockSistema, ')
          ..write('contado: $contado, ')
          ..write('vendido: $vendido, ')
          ..write('sobrante: $sobrante, ')
          ..write('precioVenta: $precioVenta, ')
          ..write('costoUnitario: $costoUnitario, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecaudosCierreTable extends RecaudosCierre
    with TableInfo<$RecaudosCierreTable, RecaudoCierre> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecaudosCierreTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nuevoId,
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> creadoEn = GeneratedColumn<DateTime>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta(
    'actualizadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> actualizadoEn =
      GeneratedColumn<DateTime>(
        'actualizado_en',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
        clientDefault: DateTime.now,
      );
  static const VerificationMeta _eliminadoEnMeta = const VerificationMeta(
    'eliminadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> eliminadoEn = GeneratedColumn<DateTime>(
    'eliminado_en',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pendienteSyncMeta = const VerificationMeta(
    'pendienteSync',
  );
  @override
  late final GeneratedColumn<bool> pendienteSync = GeneratedColumn<bool>(
    'pendiente_sync',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pendiente_sync" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _cierreIdMeta = const VerificationMeta(
    'cierreId',
  );
  @override
  late final GeneratedColumn<String> cierreId = GeneratedColumn<String>(
    'cierre_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cierres (id)',
    ),
  );
  static const VerificationMeta _metodoPagoIdMeta = const VerificationMeta(
    'metodoPagoId',
  );
  @override
  late final GeneratedColumn<String> metodoPagoId = GeneratedColumn<String>(
    'metodo_pago_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES metodos_pago (id)',
    ),
  );
  static const VerificationMeta _nombreMetodoMeta = const VerificationMeta(
    'nombreMetodo',
  );
  @override
  late final GeneratedColumn<String> nombreMetodo = GeneratedColumn<String>(
    'nombre_metodo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valorMeta = const VerificationMeta('valor');
  @override
  late final GeneratedColumn<int> valor = GeneratedColumn<int>(
    'valor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    pendienteSync,
    cierreId,
    metodoPagoId,
    nombreMetodo,
    valor,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recaudos_cierre';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecaudoCierre> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(
          data['actualizado_en']!,
          _actualizadoEnMeta,
        ),
      );
    }
    if (data.containsKey('eliminado_en')) {
      context.handle(
        _eliminadoEnMeta,
        eliminadoEn.isAcceptableOrUnknown(
          data['eliminado_en']!,
          _eliminadoEnMeta,
        ),
      );
    }
    if (data.containsKey('pendiente_sync')) {
      context.handle(
        _pendienteSyncMeta,
        pendienteSync.isAcceptableOrUnknown(
          data['pendiente_sync']!,
          _pendienteSyncMeta,
        ),
      );
    }
    if (data.containsKey('cierre_id')) {
      context.handle(
        _cierreIdMeta,
        cierreId.isAcceptableOrUnknown(data['cierre_id']!, _cierreIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cierreIdMeta);
    }
    if (data.containsKey('metodo_pago_id')) {
      context.handle(
        _metodoPagoIdMeta,
        metodoPagoId.isAcceptableOrUnknown(
          data['metodo_pago_id']!,
          _metodoPagoIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_metodoPagoIdMeta);
    }
    if (data.containsKey('nombre_metodo')) {
      context.handle(
        _nombreMetodoMeta,
        nombreMetodo.isAcceptableOrUnknown(
          data['nombre_metodo']!,
          _nombreMetodoMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nombreMetodoMeta);
    }
    if (data.containsKey('valor')) {
      context.handle(
        _valorMeta,
        valor.isAcceptableOrUnknown(data['valor']!, _valorMeta),
      );
    } else if (isInserting) {
      context.missing(_valorMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RecaudoCierre map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecaudoCierre(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado_en'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}actualizado_en'],
      )!,
      eliminadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}eliminado_en'],
      ),
      pendienteSync: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pendiente_sync'],
      )!,
      cierreId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cierre_id'],
      )!,
      metodoPagoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}metodo_pago_id'],
      )!,
      nombreMetodo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre_metodo'],
      )!,
      valor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}valor'],
      )!,
    );
  }

  @override
  $RecaudosCierreTable createAlias(String alias) {
    return $RecaudosCierreTable(attachedDatabase, alias);
  }
}

class RecaudoCierre extends DataClass implements Insertable<RecaudoCierre> {
  final String id;
  final DateTime creadoEn;
  final DateTime actualizadoEn;
  final DateTime? eliminadoEn;
  final bool pendienteSync;
  final String cierreId;
  final String metodoPagoId;

  /// Nombre del método en ese momento (por si después lo renombran).
  final String nombreMetodo;
  final int valor;
  const RecaudoCierre({
    required this.id,
    required this.creadoEn,
    required this.actualizadoEn,
    this.eliminadoEn,
    required this.pendienteSync,
    required this.cierreId,
    required this.metodoPagoId,
    required this.nombreMetodo,
    required this.valor,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['creado_en'] = Variable<DateTime>(creadoEn);
    map['actualizado_en'] = Variable<DateTime>(actualizadoEn);
    if (!nullToAbsent || eliminadoEn != null) {
      map['eliminado_en'] = Variable<DateTime>(eliminadoEn);
    }
    map['pendiente_sync'] = Variable<bool>(pendienteSync);
    map['cierre_id'] = Variable<String>(cierreId);
    map['metodo_pago_id'] = Variable<String>(metodoPagoId);
    map['nombre_metodo'] = Variable<String>(nombreMetodo);
    map['valor'] = Variable<int>(valor);
    return map;
  }

  RecaudosCierreCompanion toCompanion(bool nullToAbsent) {
    return RecaudosCierreCompanion(
      id: Value(id),
      creadoEn: Value(creadoEn),
      actualizadoEn: Value(actualizadoEn),
      eliminadoEn: eliminadoEn == null && nullToAbsent
          ? const Value.absent()
          : Value(eliminadoEn),
      pendienteSync: Value(pendienteSync),
      cierreId: Value(cierreId),
      metodoPagoId: Value(metodoPagoId),
      nombreMetodo: Value(nombreMetodo),
      valor: Value(valor),
    );
  }

  factory RecaudoCierre.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecaudoCierre(
      id: serializer.fromJson<String>(json['id']),
      creadoEn: serializer.fromJson<DateTime>(json['creadoEn']),
      actualizadoEn: serializer.fromJson<DateTime>(json['actualizadoEn']),
      eliminadoEn: serializer.fromJson<DateTime?>(json['eliminadoEn']),
      pendienteSync: serializer.fromJson<bool>(json['pendienteSync']),
      cierreId: serializer.fromJson<String>(json['cierreId']),
      metodoPagoId: serializer.fromJson<String>(json['metodoPagoId']),
      nombreMetodo: serializer.fromJson<String>(json['nombreMetodo']),
      valor: serializer.fromJson<int>(json['valor']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'creadoEn': serializer.toJson<DateTime>(creadoEn),
      'actualizadoEn': serializer.toJson<DateTime>(actualizadoEn),
      'eliminadoEn': serializer.toJson<DateTime?>(eliminadoEn),
      'pendienteSync': serializer.toJson<bool>(pendienteSync),
      'cierreId': serializer.toJson<String>(cierreId),
      'metodoPagoId': serializer.toJson<String>(metodoPagoId),
      'nombreMetodo': serializer.toJson<String>(nombreMetodo),
      'valor': serializer.toJson<int>(valor),
    };
  }

  RecaudoCierre copyWith({
    String? id,
    DateTime? creadoEn,
    DateTime? actualizadoEn,
    Value<DateTime?> eliminadoEn = const Value.absent(),
    bool? pendienteSync,
    String? cierreId,
    String? metodoPagoId,
    String? nombreMetodo,
    int? valor,
  }) => RecaudoCierre(
    id: id ?? this.id,
    creadoEn: creadoEn ?? this.creadoEn,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
    eliminadoEn: eliminadoEn.present ? eliminadoEn.value : this.eliminadoEn,
    pendienteSync: pendienteSync ?? this.pendienteSync,
    cierreId: cierreId ?? this.cierreId,
    metodoPagoId: metodoPagoId ?? this.metodoPagoId,
    nombreMetodo: nombreMetodo ?? this.nombreMetodo,
    valor: valor ?? this.valor,
  );
  RecaudoCierre copyWithCompanion(RecaudosCierreCompanion data) {
    return RecaudoCierre(
      id: data.id.present ? data.id.value : this.id,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      actualizadoEn: data.actualizadoEn.present
          ? data.actualizadoEn.value
          : this.actualizadoEn,
      eliminadoEn: data.eliminadoEn.present
          ? data.eliminadoEn.value
          : this.eliminadoEn,
      pendienteSync: data.pendienteSync.present
          ? data.pendienteSync.value
          : this.pendienteSync,
      cierreId: data.cierreId.present ? data.cierreId.value : this.cierreId,
      metodoPagoId: data.metodoPagoId.present
          ? data.metodoPagoId.value
          : this.metodoPagoId,
      nombreMetodo: data.nombreMetodo.present
          ? data.nombreMetodo.value
          : this.nombreMetodo,
      valor: data.valor.present ? data.valor.value : this.valor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecaudoCierre(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('pendienteSync: $pendienteSync, ')
          ..write('cierreId: $cierreId, ')
          ..write('metodoPagoId: $metodoPagoId, ')
          ..write('nombreMetodo: $nombreMetodo, ')
          ..write('valor: $valor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    pendienteSync,
    cierreId,
    metodoPagoId,
    nombreMetodo,
    valor,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecaudoCierre &&
          other.id == this.id &&
          other.creadoEn == this.creadoEn &&
          other.actualizadoEn == this.actualizadoEn &&
          other.eliminadoEn == this.eliminadoEn &&
          other.pendienteSync == this.pendienteSync &&
          other.cierreId == this.cierreId &&
          other.metodoPagoId == this.metodoPagoId &&
          other.nombreMetodo == this.nombreMetodo &&
          other.valor == this.valor);
}

class RecaudosCierreCompanion extends UpdateCompanion<RecaudoCierre> {
  final Value<String> id;
  final Value<DateTime> creadoEn;
  final Value<DateTime> actualizadoEn;
  final Value<DateTime?> eliminadoEn;
  final Value<bool> pendienteSync;
  final Value<String> cierreId;
  final Value<String> metodoPagoId;
  final Value<String> nombreMetodo;
  final Value<int> valor;
  final Value<int> rowid;
  const RecaudosCierreCompanion({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.pendienteSync = const Value.absent(),
    this.cierreId = const Value.absent(),
    this.metodoPagoId = const Value.absent(),
    this.nombreMetodo = const Value.absent(),
    this.valor = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecaudosCierreCompanion.insert({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.pendienteSync = const Value.absent(),
    required String cierreId,
    required String metodoPagoId,
    required String nombreMetodo,
    required int valor,
    this.rowid = const Value.absent(),
  }) : cierreId = Value(cierreId),
       metodoPagoId = Value(metodoPagoId),
       nombreMetodo = Value(nombreMetodo),
       valor = Value(valor);
  static Insertable<RecaudoCierre> custom({
    Expression<String>? id,
    Expression<DateTime>? creadoEn,
    Expression<DateTime>? actualizadoEn,
    Expression<DateTime>? eliminadoEn,
    Expression<bool>? pendienteSync,
    Expression<String>? cierreId,
    Expression<String>? metodoPagoId,
    Expression<String>? nombreMetodo,
    Expression<int>? valor,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (eliminadoEn != null) 'eliminado_en': eliminadoEn,
      if (pendienteSync != null) 'pendiente_sync': pendienteSync,
      if (cierreId != null) 'cierre_id': cierreId,
      if (metodoPagoId != null) 'metodo_pago_id': metodoPagoId,
      if (nombreMetodo != null) 'nombre_metodo': nombreMetodo,
      if (valor != null) 'valor': valor,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecaudosCierreCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? creadoEn,
    Value<DateTime>? actualizadoEn,
    Value<DateTime?>? eliminadoEn,
    Value<bool>? pendienteSync,
    Value<String>? cierreId,
    Value<String>? metodoPagoId,
    Value<String>? nombreMetodo,
    Value<int>? valor,
    Value<int>? rowid,
  }) {
    return RecaudosCierreCompanion(
      id: id ?? this.id,
      creadoEn: creadoEn ?? this.creadoEn,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      eliminadoEn: eliminadoEn ?? this.eliminadoEn,
      pendienteSync: pendienteSync ?? this.pendienteSync,
      cierreId: cierreId ?? this.cierreId,
      metodoPagoId: metodoPagoId ?? this.metodoPagoId,
      nombreMetodo: nombreMetodo ?? this.nombreMetodo,
      valor: valor ?? this.valor,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<DateTime>(creadoEn.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<DateTime>(actualizadoEn.value);
    }
    if (eliminadoEn.present) {
      map['eliminado_en'] = Variable<DateTime>(eliminadoEn.value);
    }
    if (pendienteSync.present) {
      map['pendiente_sync'] = Variable<bool>(pendienteSync.value);
    }
    if (cierreId.present) {
      map['cierre_id'] = Variable<String>(cierreId.value);
    }
    if (metodoPagoId.present) {
      map['metodo_pago_id'] = Variable<String>(metodoPagoId.value);
    }
    if (nombreMetodo.present) {
      map['nombre_metodo'] = Variable<String>(nombreMetodo.value);
    }
    if (valor.present) {
      map['valor'] = Variable<int>(valor.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecaudosCierreCompanion(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('pendienteSync: $pendienteSync, ')
          ..write('cierreId: $cierreId, ')
          ..write('metodoPagoId: $metodoPagoId, ')
          ..write('nombreMetodo: $nombreMetodo, ')
          ..write('valor: $valor, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RegistrosBitacoraTable extends RegistrosBitacora
    with TableInfo<$RegistrosBitacoraTable, RegistroBitacora> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RegistrosBitacoraTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nuevoId,
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> creadoEn = GeneratedColumn<DateTime>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta(
    'actualizadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> actualizadoEn =
      GeneratedColumn<DateTime>(
        'actualizado_en',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
        clientDefault: DateTime.now,
      );
  static const VerificationMeta _eliminadoEnMeta = const VerificationMeta(
    'eliminadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> eliminadoEn = GeneratedColumn<DateTime>(
    'eliminado_en',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pendienteSyncMeta = const VerificationMeta(
    'pendienteSync',
  );
  @override
  late final GeneratedColumn<bool> pendienteSync = GeneratedColumn<bool>(
    'pendiente_sync',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pendiente_sync" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  @override
  late final GeneratedColumn<DateTime> fecha = GeneratedColumn<DateTime>(
    'fecha',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _usuarioIdMeta = const VerificationMeta(
    'usuarioId',
  );
  @override
  late final GeneratedColumn<String> usuarioId = GeneratedColumn<String>(
    'usuario_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _entidadMeta = const VerificationMeta(
    'entidad',
  );
  @override
  late final GeneratedColumn<String> entidad = GeneratedColumn<String>(
    'entidad',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entidadIdMeta = const VerificationMeta(
    'entidadId',
  );
  @override
  late final GeneratedColumn<String> entidadId = GeneratedColumn<String>(
    'entidad_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _accionMeta = const VerificationMeta('accion');
  @override
  late final GeneratedColumn<String> accion = GeneratedColumn<String>(
    'accion',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descripcionMeta = const VerificationMeta(
    'descripcion',
  );
  @override
  late final GeneratedColumn<String> descripcion = GeneratedColumn<String>(
    'descripcion',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _detalleMeta = const VerificationMeta(
    'detalle',
  );
  @override
  late final GeneratedColumn<String> detalle = GeneratedColumn<String>(
    'detalle',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    pendienteSync,
    fecha,
    usuarioId,
    entidad,
    entidadId,
    accion,
    descripcion,
    detalle,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'registros_bitacora';
  @override
  VerificationContext validateIntegrity(
    Insertable<RegistroBitacora> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(
          data['actualizado_en']!,
          _actualizadoEnMeta,
        ),
      );
    }
    if (data.containsKey('eliminado_en')) {
      context.handle(
        _eliminadoEnMeta,
        eliminadoEn.isAcceptableOrUnknown(
          data['eliminado_en']!,
          _eliminadoEnMeta,
        ),
      );
    }
    if (data.containsKey('pendiente_sync')) {
      context.handle(
        _pendienteSyncMeta,
        pendienteSync.isAcceptableOrUnknown(
          data['pendiente_sync']!,
          _pendienteSyncMeta,
        ),
      );
    }
    if (data.containsKey('fecha')) {
      context.handle(
        _fechaMeta,
        fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta),
      );
    }
    if (data.containsKey('usuario_id')) {
      context.handle(
        _usuarioIdMeta,
        usuarioId.isAcceptableOrUnknown(data['usuario_id']!, _usuarioIdMeta),
      );
    }
    if (data.containsKey('entidad')) {
      context.handle(
        _entidadMeta,
        entidad.isAcceptableOrUnknown(data['entidad']!, _entidadMeta),
      );
    } else if (isInserting) {
      context.missing(_entidadMeta);
    }
    if (data.containsKey('entidad_id')) {
      context.handle(
        _entidadIdMeta,
        entidadId.isAcceptableOrUnknown(data['entidad_id']!, _entidadIdMeta),
      );
    }
    if (data.containsKey('accion')) {
      context.handle(
        _accionMeta,
        accion.isAcceptableOrUnknown(data['accion']!, _accionMeta),
      );
    } else if (isInserting) {
      context.missing(_accionMeta);
    }
    if (data.containsKey('descripcion')) {
      context.handle(
        _descripcionMeta,
        descripcion.isAcceptableOrUnknown(
          data['descripcion']!,
          _descripcionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descripcionMeta);
    }
    if (data.containsKey('detalle')) {
      context.handle(
        _detalleMeta,
        detalle.isAcceptableOrUnknown(data['detalle']!, _detalleMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RegistroBitacora map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RegistroBitacora(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado_en'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}actualizado_en'],
      )!,
      eliminadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}eliminado_en'],
      ),
      pendienteSync: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pendiente_sync'],
      )!,
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha'],
      )!,
      usuarioId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usuario_id'],
      ),
      entidad: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entidad'],
      )!,
      entidadId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entidad_id'],
      ),
      accion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}accion'],
      )!,
      descripcion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}descripcion'],
      )!,
      detalle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detalle'],
      ),
    );
  }

  @override
  $RegistrosBitacoraTable createAlias(String alias) {
    return $RegistrosBitacoraTable(attachedDatabase, alias);
  }
}

class RegistroBitacora extends DataClass
    implements Insertable<RegistroBitacora> {
  final String id;
  final DateTime creadoEn;
  final DateTime actualizadoEn;
  final DateTime? eliminadoEn;
  final bool pendienteSync;
  final DateTime fecha;

  /// Quién hizo la acción. Se llena desde el módulo 2 (Acceso).
  final String? usuarioId;

  /// Qué tipo de cosa se tocó: 'configuracion', 'metodo_pago', 'sistema'...
  final String entidad;
  final String? entidadId;

  /// 'crear', 'actualizar', 'activar', 'desactivar'...
  final String accion;

  /// Frase legible para mostrar en pantalla.
  final String descripcion;

  /// Datos del cambio en JSON (valor anterior y nuevo, por ejemplo).
  final String? detalle;
  const RegistroBitacora({
    required this.id,
    required this.creadoEn,
    required this.actualizadoEn,
    this.eliminadoEn,
    required this.pendienteSync,
    required this.fecha,
    this.usuarioId,
    required this.entidad,
    this.entidadId,
    required this.accion,
    required this.descripcion,
    this.detalle,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['creado_en'] = Variable<DateTime>(creadoEn);
    map['actualizado_en'] = Variable<DateTime>(actualizadoEn);
    if (!nullToAbsent || eliminadoEn != null) {
      map['eliminado_en'] = Variable<DateTime>(eliminadoEn);
    }
    map['pendiente_sync'] = Variable<bool>(pendienteSync);
    map['fecha'] = Variable<DateTime>(fecha);
    if (!nullToAbsent || usuarioId != null) {
      map['usuario_id'] = Variable<String>(usuarioId);
    }
    map['entidad'] = Variable<String>(entidad);
    if (!nullToAbsent || entidadId != null) {
      map['entidad_id'] = Variable<String>(entidadId);
    }
    map['accion'] = Variable<String>(accion);
    map['descripcion'] = Variable<String>(descripcion);
    if (!nullToAbsent || detalle != null) {
      map['detalle'] = Variable<String>(detalle);
    }
    return map;
  }

  RegistrosBitacoraCompanion toCompanion(bool nullToAbsent) {
    return RegistrosBitacoraCompanion(
      id: Value(id),
      creadoEn: Value(creadoEn),
      actualizadoEn: Value(actualizadoEn),
      eliminadoEn: eliminadoEn == null && nullToAbsent
          ? const Value.absent()
          : Value(eliminadoEn),
      pendienteSync: Value(pendienteSync),
      fecha: Value(fecha),
      usuarioId: usuarioId == null && nullToAbsent
          ? const Value.absent()
          : Value(usuarioId),
      entidad: Value(entidad),
      entidadId: entidadId == null && nullToAbsent
          ? const Value.absent()
          : Value(entidadId),
      accion: Value(accion),
      descripcion: Value(descripcion),
      detalle: detalle == null && nullToAbsent
          ? const Value.absent()
          : Value(detalle),
    );
  }

  factory RegistroBitacora.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RegistroBitacora(
      id: serializer.fromJson<String>(json['id']),
      creadoEn: serializer.fromJson<DateTime>(json['creadoEn']),
      actualizadoEn: serializer.fromJson<DateTime>(json['actualizadoEn']),
      eliminadoEn: serializer.fromJson<DateTime?>(json['eliminadoEn']),
      pendienteSync: serializer.fromJson<bool>(json['pendienteSync']),
      fecha: serializer.fromJson<DateTime>(json['fecha']),
      usuarioId: serializer.fromJson<String?>(json['usuarioId']),
      entidad: serializer.fromJson<String>(json['entidad']),
      entidadId: serializer.fromJson<String?>(json['entidadId']),
      accion: serializer.fromJson<String>(json['accion']),
      descripcion: serializer.fromJson<String>(json['descripcion']),
      detalle: serializer.fromJson<String?>(json['detalle']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'creadoEn': serializer.toJson<DateTime>(creadoEn),
      'actualizadoEn': serializer.toJson<DateTime>(actualizadoEn),
      'eliminadoEn': serializer.toJson<DateTime?>(eliminadoEn),
      'pendienteSync': serializer.toJson<bool>(pendienteSync),
      'fecha': serializer.toJson<DateTime>(fecha),
      'usuarioId': serializer.toJson<String?>(usuarioId),
      'entidad': serializer.toJson<String>(entidad),
      'entidadId': serializer.toJson<String?>(entidadId),
      'accion': serializer.toJson<String>(accion),
      'descripcion': serializer.toJson<String>(descripcion),
      'detalle': serializer.toJson<String?>(detalle),
    };
  }

  RegistroBitacora copyWith({
    String? id,
    DateTime? creadoEn,
    DateTime? actualizadoEn,
    Value<DateTime?> eliminadoEn = const Value.absent(),
    bool? pendienteSync,
    DateTime? fecha,
    Value<String?> usuarioId = const Value.absent(),
    String? entidad,
    Value<String?> entidadId = const Value.absent(),
    String? accion,
    String? descripcion,
    Value<String?> detalle = const Value.absent(),
  }) => RegistroBitacora(
    id: id ?? this.id,
    creadoEn: creadoEn ?? this.creadoEn,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
    eliminadoEn: eliminadoEn.present ? eliminadoEn.value : this.eliminadoEn,
    pendienteSync: pendienteSync ?? this.pendienteSync,
    fecha: fecha ?? this.fecha,
    usuarioId: usuarioId.present ? usuarioId.value : this.usuarioId,
    entidad: entidad ?? this.entidad,
    entidadId: entidadId.present ? entidadId.value : this.entidadId,
    accion: accion ?? this.accion,
    descripcion: descripcion ?? this.descripcion,
    detalle: detalle.present ? detalle.value : this.detalle,
  );
  RegistroBitacora copyWithCompanion(RegistrosBitacoraCompanion data) {
    return RegistroBitacora(
      id: data.id.present ? data.id.value : this.id,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      actualizadoEn: data.actualizadoEn.present
          ? data.actualizadoEn.value
          : this.actualizadoEn,
      eliminadoEn: data.eliminadoEn.present
          ? data.eliminadoEn.value
          : this.eliminadoEn,
      pendienteSync: data.pendienteSync.present
          ? data.pendienteSync.value
          : this.pendienteSync,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
      usuarioId: data.usuarioId.present ? data.usuarioId.value : this.usuarioId,
      entidad: data.entidad.present ? data.entidad.value : this.entidad,
      entidadId: data.entidadId.present ? data.entidadId.value : this.entidadId,
      accion: data.accion.present ? data.accion.value : this.accion,
      descripcion: data.descripcion.present
          ? data.descripcion.value
          : this.descripcion,
      detalle: data.detalle.present ? data.detalle.value : this.detalle,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RegistroBitacora(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('pendienteSync: $pendienteSync, ')
          ..write('fecha: $fecha, ')
          ..write('usuarioId: $usuarioId, ')
          ..write('entidad: $entidad, ')
          ..write('entidadId: $entidadId, ')
          ..write('accion: $accion, ')
          ..write('descripcion: $descripcion, ')
          ..write('detalle: $detalle')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    pendienteSync,
    fecha,
    usuarioId,
    entidad,
    entidadId,
    accion,
    descripcion,
    detalle,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RegistroBitacora &&
          other.id == this.id &&
          other.creadoEn == this.creadoEn &&
          other.actualizadoEn == this.actualizadoEn &&
          other.eliminadoEn == this.eliminadoEn &&
          other.pendienteSync == this.pendienteSync &&
          other.fecha == this.fecha &&
          other.usuarioId == this.usuarioId &&
          other.entidad == this.entidad &&
          other.entidadId == this.entidadId &&
          other.accion == this.accion &&
          other.descripcion == this.descripcion &&
          other.detalle == this.detalle);
}

class RegistrosBitacoraCompanion extends UpdateCompanion<RegistroBitacora> {
  final Value<String> id;
  final Value<DateTime> creadoEn;
  final Value<DateTime> actualizadoEn;
  final Value<DateTime?> eliminadoEn;
  final Value<bool> pendienteSync;
  final Value<DateTime> fecha;
  final Value<String?> usuarioId;
  final Value<String> entidad;
  final Value<String?> entidadId;
  final Value<String> accion;
  final Value<String> descripcion;
  final Value<String?> detalle;
  final Value<int> rowid;
  const RegistrosBitacoraCompanion({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.pendienteSync = const Value.absent(),
    this.fecha = const Value.absent(),
    this.usuarioId = const Value.absent(),
    this.entidad = const Value.absent(),
    this.entidadId = const Value.absent(),
    this.accion = const Value.absent(),
    this.descripcion = const Value.absent(),
    this.detalle = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RegistrosBitacoraCompanion.insert({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.pendienteSync = const Value.absent(),
    this.fecha = const Value.absent(),
    this.usuarioId = const Value.absent(),
    required String entidad,
    this.entidadId = const Value.absent(),
    required String accion,
    required String descripcion,
    this.detalle = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : entidad = Value(entidad),
       accion = Value(accion),
       descripcion = Value(descripcion);
  static Insertable<RegistroBitacora> custom({
    Expression<String>? id,
    Expression<DateTime>? creadoEn,
    Expression<DateTime>? actualizadoEn,
    Expression<DateTime>? eliminadoEn,
    Expression<bool>? pendienteSync,
    Expression<DateTime>? fecha,
    Expression<String>? usuarioId,
    Expression<String>? entidad,
    Expression<String>? entidadId,
    Expression<String>? accion,
    Expression<String>? descripcion,
    Expression<String>? detalle,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (eliminadoEn != null) 'eliminado_en': eliminadoEn,
      if (pendienteSync != null) 'pendiente_sync': pendienteSync,
      if (fecha != null) 'fecha': fecha,
      if (usuarioId != null) 'usuario_id': usuarioId,
      if (entidad != null) 'entidad': entidad,
      if (entidadId != null) 'entidad_id': entidadId,
      if (accion != null) 'accion': accion,
      if (descripcion != null) 'descripcion': descripcion,
      if (detalle != null) 'detalle': detalle,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RegistrosBitacoraCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? creadoEn,
    Value<DateTime>? actualizadoEn,
    Value<DateTime?>? eliminadoEn,
    Value<bool>? pendienteSync,
    Value<DateTime>? fecha,
    Value<String?>? usuarioId,
    Value<String>? entidad,
    Value<String?>? entidadId,
    Value<String>? accion,
    Value<String>? descripcion,
    Value<String?>? detalle,
    Value<int>? rowid,
  }) {
    return RegistrosBitacoraCompanion(
      id: id ?? this.id,
      creadoEn: creadoEn ?? this.creadoEn,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      eliminadoEn: eliminadoEn ?? this.eliminadoEn,
      pendienteSync: pendienteSync ?? this.pendienteSync,
      fecha: fecha ?? this.fecha,
      usuarioId: usuarioId ?? this.usuarioId,
      entidad: entidad ?? this.entidad,
      entidadId: entidadId ?? this.entidadId,
      accion: accion ?? this.accion,
      descripcion: descripcion ?? this.descripcion,
      detalle: detalle ?? this.detalle,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<DateTime>(creadoEn.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<DateTime>(actualizadoEn.value);
    }
    if (eliminadoEn.present) {
      map['eliminado_en'] = Variable<DateTime>(eliminadoEn.value);
    }
    if (pendienteSync.present) {
      map['pendiente_sync'] = Variable<bool>(pendienteSync.value);
    }
    if (fecha.present) {
      map['fecha'] = Variable<DateTime>(fecha.value);
    }
    if (usuarioId.present) {
      map['usuario_id'] = Variable<String>(usuarioId.value);
    }
    if (entidad.present) {
      map['entidad'] = Variable<String>(entidad.value);
    }
    if (entidadId.present) {
      map['entidad_id'] = Variable<String>(entidadId.value);
    }
    if (accion.present) {
      map['accion'] = Variable<String>(accion.value);
    }
    if (descripcion.present) {
      map['descripcion'] = Variable<String>(descripcion.value);
    }
    if (detalle.present) {
      map['detalle'] = Variable<String>(detalle.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RegistrosBitacoraCompanion(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('pendienteSync: $pendienteSync, ')
          ..write('fecha: $fecha, ')
          ..write('usuarioId: $usuarioId, ')
          ..write('entidad: $entidad, ')
          ..write('entidadId: $entidadId, ')
          ..write('accion: $accion, ')
          ..write('descripcion: $descripcion, ')
          ..write('detalle: $detalle, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EstadosSyncTable extends EstadosSync
    with TableInfo<$EstadosSyncTable, EstadoSync> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EstadosSyncTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _claveAnonimaMeta = const VerificationMeta(
    'claveAnonima',
  );
  @override
  late final GeneratedColumn<String> claveAnonima = GeneratedColumn<String>(
    'clave_anonima',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _correoMeta = const VerificationMeta('correo');
  @override
  late final GeneratedColumn<String> correo = GeneratedColumn<String>(
    'correo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _marcasMeta = const VerificationMeta('marcas');
  @override
  late final GeneratedColumn<String> marcas = GeneratedColumn<String>(
    'marcas',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _ultimaSincronizacionMeta =
      const VerificationMeta('ultimaSincronizacion');
  @override
  late final GeneratedColumn<DateTime> ultimaSincronizacion =
      GeneratedColumn<DateTime>(
        'ultima_sincronizacion',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _ultimoErrorMeta = const VerificationMeta(
    'ultimoError',
  );
  @override
  late final GeneratedColumn<String> ultimoError = GeneratedColumn<String>(
    'ultimo_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    url,
    claveAnonima,
    correo,
    marcas,
    ultimaSincronizacion,
    ultimoError,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'estados_sync';
  @override
  VerificationContext validateIntegrity(
    Insertable<EstadoSync> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    }
    if (data.containsKey('clave_anonima')) {
      context.handle(
        _claveAnonimaMeta,
        claveAnonima.isAcceptableOrUnknown(
          data['clave_anonima']!,
          _claveAnonimaMeta,
        ),
      );
    }
    if (data.containsKey('correo')) {
      context.handle(
        _correoMeta,
        correo.isAcceptableOrUnknown(data['correo']!, _correoMeta),
      );
    }
    if (data.containsKey('marcas')) {
      context.handle(
        _marcasMeta,
        marcas.isAcceptableOrUnknown(data['marcas']!, _marcasMeta),
      );
    }
    if (data.containsKey('ultima_sincronizacion')) {
      context.handle(
        _ultimaSincronizacionMeta,
        ultimaSincronizacion.isAcceptableOrUnknown(
          data['ultima_sincronizacion']!,
          _ultimaSincronizacionMeta,
        ),
      );
    }
    if (data.containsKey('ultimo_error')) {
      context.handle(
        _ultimoErrorMeta,
        ultimoError.isAcceptableOrUnknown(
          data['ultimo_error']!,
          _ultimoErrorMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EstadoSync map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EstadoSync(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      ),
      claveAnonima: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}clave_anonima'],
      ),
      correo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}correo'],
      ),
      marcas: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}marcas'],
      )!,
      ultimaSincronizacion: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ultima_sincronizacion'],
      ),
      ultimoError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ultimo_error'],
      ),
    );
  }

  @override
  $EstadosSyncTable createAlias(String alias) {
    return $EstadosSyncTable(attachedDatabase, alias);
  }
}

class EstadoSync extends DataClass implements Insertable<EstadoSync> {
  final String id;

  /// Dirección del proyecto de Supabase y su clave pública (anon key).
  final String? url;
  final String? claveAnonima;
  final String? correo;

  /// Hasta dónde se bajó cada tabla (JSON: tabla -> fecha del servidor).
  final String marcas;
  final DateTime? ultimaSincronizacion;
  final String? ultimoError;
  const EstadoSync({
    required this.id,
    this.url,
    this.claveAnonima,
    this.correo,
    required this.marcas,
    this.ultimaSincronizacion,
    this.ultimoError,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || url != null) {
      map['url'] = Variable<String>(url);
    }
    if (!nullToAbsent || claveAnonima != null) {
      map['clave_anonima'] = Variable<String>(claveAnonima);
    }
    if (!nullToAbsent || correo != null) {
      map['correo'] = Variable<String>(correo);
    }
    map['marcas'] = Variable<String>(marcas);
    if (!nullToAbsent || ultimaSincronizacion != null) {
      map['ultima_sincronizacion'] = Variable<DateTime>(ultimaSincronizacion);
    }
    if (!nullToAbsent || ultimoError != null) {
      map['ultimo_error'] = Variable<String>(ultimoError);
    }
    return map;
  }

  EstadosSyncCompanion toCompanion(bool nullToAbsent) {
    return EstadosSyncCompanion(
      id: Value(id),
      url: url == null && nullToAbsent ? const Value.absent() : Value(url),
      claveAnonima: claveAnonima == null && nullToAbsent
          ? const Value.absent()
          : Value(claveAnonima),
      correo: correo == null && nullToAbsent
          ? const Value.absent()
          : Value(correo),
      marcas: Value(marcas),
      ultimaSincronizacion: ultimaSincronizacion == null && nullToAbsent
          ? const Value.absent()
          : Value(ultimaSincronizacion),
      ultimoError: ultimoError == null && nullToAbsent
          ? const Value.absent()
          : Value(ultimoError),
    );
  }

  factory EstadoSync.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EstadoSync(
      id: serializer.fromJson<String>(json['id']),
      url: serializer.fromJson<String?>(json['url']),
      claveAnonima: serializer.fromJson<String?>(json['claveAnonima']),
      correo: serializer.fromJson<String?>(json['correo']),
      marcas: serializer.fromJson<String>(json['marcas']),
      ultimaSincronizacion: serializer.fromJson<DateTime?>(
        json['ultimaSincronizacion'],
      ),
      ultimoError: serializer.fromJson<String?>(json['ultimoError']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'url': serializer.toJson<String?>(url),
      'claveAnonima': serializer.toJson<String?>(claveAnonima),
      'correo': serializer.toJson<String?>(correo),
      'marcas': serializer.toJson<String>(marcas),
      'ultimaSincronizacion': serializer.toJson<DateTime?>(
        ultimaSincronizacion,
      ),
      'ultimoError': serializer.toJson<String?>(ultimoError),
    };
  }

  EstadoSync copyWith({
    String? id,
    Value<String?> url = const Value.absent(),
    Value<String?> claveAnonima = const Value.absent(),
    Value<String?> correo = const Value.absent(),
    String? marcas,
    Value<DateTime?> ultimaSincronizacion = const Value.absent(),
    Value<String?> ultimoError = const Value.absent(),
  }) => EstadoSync(
    id: id ?? this.id,
    url: url.present ? url.value : this.url,
    claveAnonima: claveAnonima.present ? claveAnonima.value : this.claveAnonima,
    correo: correo.present ? correo.value : this.correo,
    marcas: marcas ?? this.marcas,
    ultimaSincronizacion: ultimaSincronizacion.present
        ? ultimaSincronizacion.value
        : this.ultimaSincronizacion,
    ultimoError: ultimoError.present ? ultimoError.value : this.ultimoError,
  );
  EstadoSync copyWithCompanion(EstadosSyncCompanion data) {
    return EstadoSync(
      id: data.id.present ? data.id.value : this.id,
      url: data.url.present ? data.url.value : this.url,
      claveAnonima: data.claveAnonima.present
          ? data.claveAnonima.value
          : this.claveAnonima,
      correo: data.correo.present ? data.correo.value : this.correo,
      marcas: data.marcas.present ? data.marcas.value : this.marcas,
      ultimaSincronizacion: data.ultimaSincronizacion.present
          ? data.ultimaSincronizacion.value
          : this.ultimaSincronizacion,
      ultimoError: data.ultimoError.present
          ? data.ultimoError.value
          : this.ultimoError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EstadoSync(')
          ..write('id: $id, ')
          ..write('url: $url, ')
          ..write('claveAnonima: $claveAnonima, ')
          ..write('correo: $correo, ')
          ..write('marcas: $marcas, ')
          ..write('ultimaSincronizacion: $ultimaSincronizacion, ')
          ..write('ultimoError: $ultimoError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    url,
    claveAnonima,
    correo,
    marcas,
    ultimaSincronizacion,
    ultimoError,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EstadoSync &&
          other.id == this.id &&
          other.url == this.url &&
          other.claveAnonima == this.claveAnonima &&
          other.correo == this.correo &&
          other.marcas == this.marcas &&
          other.ultimaSincronizacion == this.ultimaSincronizacion &&
          other.ultimoError == this.ultimoError);
}

class EstadosSyncCompanion extends UpdateCompanion<EstadoSync> {
  final Value<String> id;
  final Value<String?> url;
  final Value<String?> claveAnonima;
  final Value<String?> correo;
  final Value<String> marcas;
  final Value<DateTime?> ultimaSincronizacion;
  final Value<String?> ultimoError;
  final Value<int> rowid;
  const EstadosSyncCompanion({
    this.id = const Value.absent(),
    this.url = const Value.absent(),
    this.claveAnonima = const Value.absent(),
    this.correo = const Value.absent(),
    this.marcas = const Value.absent(),
    this.ultimaSincronizacion = const Value.absent(),
    this.ultimoError = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EstadosSyncCompanion.insert({
    required String id,
    this.url = const Value.absent(),
    this.claveAnonima = const Value.absent(),
    this.correo = const Value.absent(),
    this.marcas = const Value.absent(),
    this.ultimaSincronizacion = const Value.absent(),
    this.ultimoError = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<EstadoSync> custom({
    Expression<String>? id,
    Expression<String>? url,
    Expression<String>? claveAnonima,
    Expression<String>? correo,
    Expression<String>? marcas,
    Expression<DateTime>? ultimaSincronizacion,
    Expression<String>? ultimoError,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (url != null) 'url': url,
      if (claveAnonima != null) 'clave_anonima': claveAnonima,
      if (correo != null) 'correo': correo,
      if (marcas != null) 'marcas': marcas,
      if (ultimaSincronizacion != null)
        'ultima_sincronizacion': ultimaSincronizacion,
      if (ultimoError != null) 'ultimo_error': ultimoError,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EstadosSyncCompanion copyWith({
    Value<String>? id,
    Value<String?>? url,
    Value<String?>? claveAnonima,
    Value<String?>? correo,
    Value<String>? marcas,
    Value<DateTime?>? ultimaSincronizacion,
    Value<String?>? ultimoError,
    Value<int>? rowid,
  }) {
    return EstadosSyncCompanion(
      id: id ?? this.id,
      url: url ?? this.url,
      claveAnonima: claveAnonima ?? this.claveAnonima,
      correo: correo ?? this.correo,
      marcas: marcas ?? this.marcas,
      ultimaSincronizacion: ultimaSincronizacion ?? this.ultimaSincronizacion,
      ultimoError: ultimoError ?? this.ultimoError,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (claveAnonima.present) {
      map['clave_anonima'] = Variable<String>(claveAnonima.value);
    }
    if (correo.present) {
      map['correo'] = Variable<String>(correo.value);
    }
    if (marcas.present) {
      map['marcas'] = Variable<String>(marcas.value);
    }
    if (ultimaSincronizacion.present) {
      map['ultima_sincronizacion'] = Variable<DateTime>(
        ultimaSincronizacion.value,
      );
    }
    if (ultimoError.present) {
      map['ultimo_error'] = Variable<String>(ultimoError.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EstadosSyncCompanion(')
          ..write('id: $id, ')
          ..write('url: $url, ')
          ..write('claveAnonima: $claveAnonima, ')
          ..write('correo: $correo, ')
          ..write('marcas: $marcas, ')
          ..write('ultimaSincronizacion: $ultimaSincronizacion, ')
          ..write('ultimoError: $ultimoError, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ConfiguracionesTable configuraciones = $ConfiguracionesTable(
    this,
  );
  late final $MetodosPagoTable metodosPago = $MetodosPagoTable(this);
  late final $UsuariosTable usuarios = $UsuariosTable(this);
  late final $CategoriasTable categorias = $CategoriasTable(this);
  late final $ProductosTable productos = $ProductosTable(this);
  late final $MovimientosTable movimientos = $MovimientosTable(this);
  late final $ProveedoresTable proveedores = $ProveedoresTable(this);
  late final $ComprasTable compras = $ComprasTable(this);
  late final $LineasCompraTable lineasCompra = $LineasCompraTable(this);
  late final $PagosCompraTable pagosCompra = $PagosCompraTable(this);
  late final $SalidasTable salidas = $SalidasTable(this);
  late final $CierresTable cierres = $CierresTable(this);
  late final $LineasCierreTable lineasCierre = $LineasCierreTable(this);
  late final $RecaudosCierreTable recaudosCierre = $RecaudosCierreTable(this);
  late final $RegistrosBitacoraTable registrosBitacora =
      $RegistrosBitacoraTable(this);
  late final $EstadosSyncTable estadosSync = $EstadosSyncTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    configuraciones,
    metodosPago,
    usuarios,
    categorias,
    productos,
    movimientos,
    proveedores,
    compras,
    lineasCompra,
    pagosCompra,
    salidas,
    cierres,
    lineasCierre,
    recaudosCierre,
    registrosBitacora,
    estadosSync,
  ];
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$ConfiguracionesTableCreateCompanionBuilder =
    ConfiguracionesCompanion Function({
      Value<String> id,
      Value<DateTime> creadoEn,
      Value<DateTime> actualizadoEn,
      Value<DateTime?> eliminadoEn,
      Value<bool> pendienteSync,
      Value<String> nombreDiscoteca,
      Value<int> horaCorteJornada,
      Value<String> moneda,
      Value<int> rowid,
    });
typedef $$ConfiguracionesTableUpdateCompanionBuilder =
    ConfiguracionesCompanion Function({
      Value<String> id,
      Value<DateTime> creadoEn,
      Value<DateTime> actualizadoEn,
      Value<DateTime?> eliminadoEn,
      Value<bool> pendienteSync,
      Value<String> nombreDiscoteca,
      Value<int> horaCorteJornada,
      Value<String> moneda,
      Value<int> rowid,
    });

class $$ConfiguracionesTableFilterComposer
    extends Composer<_$AppDatabase, $ConfiguracionesTable> {
  $$ConfiguracionesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get eliminadoEn => $composableBuilder(
    column: $table.eliminadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pendienteSync => $composableBuilder(
    column: $table.pendienteSync,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombreDiscoteca => $composableBuilder(
    column: $table.nombreDiscoteca,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get horaCorteJornada => $composableBuilder(
    column: $table.horaCorteJornada,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get moneda => $composableBuilder(
    column: $table.moneda,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ConfiguracionesTableOrderingComposer
    extends Composer<_$AppDatabase, $ConfiguracionesTable> {
  $$ConfiguracionesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get eliminadoEn => $composableBuilder(
    column: $table.eliminadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pendienteSync => $composableBuilder(
    column: $table.pendienteSync,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombreDiscoteca => $composableBuilder(
    column: $table.nombreDiscoteca,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get horaCorteJornada => $composableBuilder(
    column: $table.horaCorteJornada,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get moneda => $composableBuilder(
    column: $table.moneda,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ConfiguracionesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ConfiguracionesTable> {
  $$ConfiguracionesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get eliminadoEn => $composableBuilder(
    column: $table.eliminadoEn,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get pendienteSync => $composableBuilder(
    column: $table.pendienteSync,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nombreDiscoteca => $composableBuilder(
    column: $table.nombreDiscoteca,
    builder: (column) => column,
  );

  GeneratedColumn<int> get horaCorteJornada => $composableBuilder(
    column: $table.horaCorteJornada,
    builder: (column) => column,
  );

  GeneratedColumn<String> get moneda =>
      $composableBuilder(column: $table.moneda, builder: (column) => column);
}

class $$ConfiguracionesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ConfiguracionesTable,
          Configuracion,
          $$ConfiguracionesTableFilterComposer,
          $$ConfiguracionesTableOrderingComposer,
          $$ConfiguracionesTableAnnotationComposer,
          $$ConfiguracionesTableCreateCompanionBuilder,
          $$ConfiguracionesTableUpdateCompanionBuilder,
          (
            Configuracion,
            BaseReferences<_$AppDatabase, $ConfiguracionesTable, Configuracion>,
          ),
          Configuracion,
          PrefetchHooks Function()
        > {
  $$ConfiguracionesTableTableManager(
    _$AppDatabase db,
    $ConfiguracionesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConfiguracionesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConfiguracionesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ConfiguracionesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
                Value<DateTime> actualizadoEn = const Value.absent(),
                Value<DateTime?> eliminadoEn = const Value.absent(),
                Value<bool> pendienteSync = const Value.absent(),
                Value<String> nombreDiscoteca = const Value.absent(),
                Value<int> horaCorteJornada = const Value.absent(),
                Value<String> moneda = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConfiguracionesCompanion(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                pendienteSync: pendienteSync,
                nombreDiscoteca: nombreDiscoteca,
                horaCorteJornada: horaCorteJornada,
                moneda: moneda,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
                Value<DateTime> actualizadoEn = const Value.absent(),
                Value<DateTime?> eliminadoEn = const Value.absent(),
                Value<bool> pendienteSync = const Value.absent(),
                Value<String> nombreDiscoteca = const Value.absent(),
                Value<int> horaCorteJornada = const Value.absent(),
                Value<String> moneda = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConfiguracionesCompanion.insert(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                pendienteSync: pendienteSync,
                nombreDiscoteca: nombreDiscoteca,
                horaCorteJornada: horaCorteJornada,
                moneda: moneda,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ConfiguracionesTable, Configuracion>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ConfiguracionesTable,
                    Configuracion
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ConfiguracionesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ConfiguracionesTable,
      Configuracion,
      $$ConfiguracionesTableFilterComposer,
      $$ConfiguracionesTableOrderingComposer,
      $$ConfiguracionesTableAnnotationComposer,
      $$ConfiguracionesTableCreateCompanionBuilder,
      $$ConfiguracionesTableUpdateCompanionBuilder,
      (
        Configuracion,
        BaseReferences<_$AppDatabase, $ConfiguracionesTable, Configuracion>,
      ),
      Configuracion,
      PrefetchHooks Function()
    >;
typedef $$MetodosPagoTableCreateCompanionBuilder =
    MetodosPagoCompanion Function({
      Value<String> id,
      Value<DateTime> creadoEn,
      Value<DateTime> actualizadoEn,
      Value<DateTime?> eliminadoEn,
      Value<bool> pendienteSync,
      required String nombre,
      Value<bool> activo,
      Value<int> orden,
      Value<int> rowid,
    });
typedef $$MetodosPagoTableUpdateCompanionBuilder =
    MetodosPagoCompanion Function({
      Value<String> id,
      Value<DateTime> creadoEn,
      Value<DateTime> actualizadoEn,
      Value<DateTime?> eliminadoEn,
      Value<bool> pendienteSync,
      Value<String> nombre,
      Value<bool> activo,
      Value<int> orden,
      Value<int> rowid,
    });

final class $$MetodosPagoTableReferences
    extends BaseReferences<_$AppDatabase, $MetodosPagoTable, MetodoPago> {
  $$MetodosPagoTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$RecaudosCierreTable, List<RecaudoCierre>>
  _recaudosCierreRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.recaudosCierre,
    aliasName: 'metodos_pago__id__recaudos_cierre__metodo_pago_id',
  );

  $$RecaudosCierreTableProcessedTableManager get recaudosCierreRefs {
    final manager = $$RecaudosCierreTableTableManager(
      $_db,
      $_db.recaudosCierre,
    ).filter((f) => f.metodoPagoId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_recaudosCierreRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MetodosPagoTableFilterComposer
    extends Composer<_$AppDatabase, $MetodosPagoTable> {
  $$MetodosPagoTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get eliminadoEn => $composableBuilder(
    column: $table.eliminadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pendienteSync => $composableBuilder(
    column: $table.pendienteSync,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get activo => $composableBuilder(
    column: $table.activo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orden => $composableBuilder(
    column: $table.orden,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> recaudosCierreRefs(
    Expression<bool> Function($$RecaudosCierreTableFilterComposer f) f,
  ) {
    final $$RecaudosCierreTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recaudosCierre,
      getReferencedColumn: (t) => t.metodoPagoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecaudosCierreTableFilterComposer(
            $db: $db,
            $table: $db.recaudosCierre,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MetodosPagoTableOrderingComposer
    extends Composer<_$AppDatabase, $MetodosPagoTable> {
  $$MetodosPagoTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get eliminadoEn => $composableBuilder(
    column: $table.eliminadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pendienteSync => $composableBuilder(
    column: $table.pendienteSync,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get activo => $composableBuilder(
    column: $table.activo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orden => $composableBuilder(
    column: $table.orden,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MetodosPagoTableAnnotationComposer
    extends Composer<_$AppDatabase, $MetodosPagoTable> {
  $$MetodosPagoTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get eliminadoEn => $composableBuilder(
    column: $table.eliminadoEn,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get pendienteSync => $composableBuilder(
    column: $table.pendienteSync,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<bool> get activo =>
      $composableBuilder(column: $table.activo, builder: (column) => column);

  GeneratedColumn<int> get orden =>
      $composableBuilder(column: $table.orden, builder: (column) => column);

  Expression<T> recaudosCierreRefs<T extends Object>(
    Expression<T> Function($$RecaudosCierreTableAnnotationComposer a) f,
  ) {
    final $$RecaudosCierreTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recaudosCierre,
      getReferencedColumn: (t) => t.metodoPagoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecaudosCierreTableAnnotationComposer(
            $db: $db,
            $table: $db.recaudosCierre,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MetodosPagoTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MetodosPagoTable,
          MetodoPago,
          $$MetodosPagoTableFilterComposer,
          $$MetodosPagoTableOrderingComposer,
          $$MetodosPagoTableAnnotationComposer,
          $$MetodosPagoTableCreateCompanionBuilder,
          $$MetodosPagoTableUpdateCompanionBuilder,
          (MetodoPago, $$MetodosPagoTableReferences),
          MetodoPago,
          PrefetchHooks Function({bool recaudosCierreRefs})
        > {
  $$MetodosPagoTableTableManager(_$AppDatabase db, $MetodosPagoTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MetodosPagoTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MetodosPagoTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MetodosPagoTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
                Value<DateTime> actualizadoEn = const Value.absent(),
                Value<DateTime?> eliminadoEn = const Value.absent(),
                Value<bool> pendienteSync = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<bool> activo = const Value.absent(),
                Value<int> orden = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MetodosPagoCompanion(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                pendienteSync: pendienteSync,
                nombre: nombre,
                activo: activo,
                orden: orden,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
                Value<DateTime> actualizadoEn = const Value.absent(),
                Value<DateTime?> eliminadoEn = const Value.absent(),
                Value<bool> pendienteSync = const Value.absent(),
                required String nombre,
                Value<bool> activo = const Value.absent(),
                Value<int> orden = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MetodosPagoCompanion.insert(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                pendienteSync: pendienteSync,
                nombre: nombre,
                activo: activo,
                orden: orden,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MetodosPagoTable, MetodoPago>(table),
                  $$MetodosPagoTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({recaudosCierreRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (recaudosCierreRefs) db.recaudosCierre,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (recaudosCierreRefs)
                    await $_getPrefetchedDataByColumns<
                      MetodoPago,
                      $MetodosPagoTable,
                      RecaudoCierre,
                      $RecaudosCierreTable
                    >(
                      currentTable: table,
                      referencedTable: $$MetodosPagoTableReferences
                          ._recaudosCierreRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$MetodosPagoTableReferences(
                            db,
                            table,
                            p0,
                          ).recaudosCierreRefs,
                      currentColumn: 'id',
                      referencedColumn: 'metodo_pago_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$MetodosPagoTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MetodosPagoTable,
      MetodoPago,
      $$MetodosPagoTableFilterComposer,
      $$MetodosPagoTableOrderingComposer,
      $$MetodosPagoTableAnnotationComposer,
      $$MetodosPagoTableCreateCompanionBuilder,
      $$MetodosPagoTableUpdateCompanionBuilder,
      (MetodoPago, $$MetodosPagoTableReferences),
      MetodoPago,
      PrefetchHooks Function({bool recaudosCierreRefs})
    >;
typedef $$UsuariosTableCreateCompanionBuilder = UsuariosCompanion Function({
  Value<String> id,
  Value<DateTime> creadoEn,
  Value<DateTime> actualizadoEn,
  Value<DateTime?> eliminadoEn,
  Value<bool> pendienteSync,
  required String nombre,
  required String rol,
  required String pinHash,
  required String pinSal,
  Value<bool> activo,
  Value<DateTime?> ultimoIngreso,
  Value<int> rowid,
});
typedef $$UsuariosTableUpdateCompanionBuilder = UsuariosCompanion Function({
  Value<String> id,
  Value<DateTime> creadoEn,
  Value<DateTime> actualizadoEn,
  Value<DateTime?> eliminadoEn,
  Value<bool> pendienteSync,
  Value<String> nombre,
  Value<String> rol,
  Value<String> pinHash,
  Value<String> pinSal,
  Value<bool> activo,
  Value<DateTime?> ultimoIngreso,
  Value<int> rowid,
});

class $$UsuariosTableFilterComposer
    extends Composer<_$AppDatabase, $UsuariosTable> {
  $$UsuariosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get eliminadoEn => $composableBuilder(
    column: $table.eliminadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pendienteSync => $composableBuilder(
    column: $table.pendienteSync,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rol => $composableBuilder(
    column: $table.rol,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pinHash => $composableBuilder(
    column: $table.pinHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pinSal => $composableBuilder(
    column: $table.pinSal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get activo => $composableBuilder(
    column: $table.activo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get ultimoIngreso => $composableBuilder(
    column: $table.ultimoIngreso,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UsuariosTableOrderingComposer
    extends Composer<_$AppDatabase, $UsuariosTable> {
  $$UsuariosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get eliminadoEn => $composableBuilder(
    column: $table.eliminadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pendienteSync => $composableBuilder(
    column: $table.pendienteSync,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rol => $composableBuilder(
    column: $table.rol,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pinHash => $composableBuilder(
    column: $table.pinHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pinSal => $composableBuilder(
    column: $table.pinSal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get activo => $composableBuilder(
    column: $table.activo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get ultimoIngreso => $composableBuilder(
    column: $table.ultimoIngreso,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UsuariosTableAnnotationComposer
    extends Composer<_$AppDatabase, $UsuariosTable> {
  $$UsuariosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get eliminadoEn => $composableBuilder(
    column: $table.eliminadoEn,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get pendienteSync => $composableBuilder(
    column: $table.pendienteSync,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get rol =>
      $composableBuilder(column: $table.rol, builder: (column) => column);

  GeneratedColumn<String> get pinHash =>
      $composableBuilder(column: $table.pinHash, builder: (column) => column);

  GeneratedColumn<String> get pinSal =>
      $composableBuilder(column: $table.pinSal, builder: (column) => column);

  GeneratedColumn<bool> get activo =>
      $composableBuilder(column: $table.activo, builder: (column) => column);

  GeneratedColumn<DateTime> get ultimoIngreso => $composableBuilder(
    column: $table.ultimoIngreso,
    builder: (column) => column,
  );
}

class $$UsuariosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UsuariosTable,
          Usuario,
          $$UsuariosTableFilterComposer,
          $$UsuariosTableOrderingComposer,
          $$UsuariosTableAnnotationComposer,
          $$UsuariosTableCreateCompanionBuilder,
          $$UsuariosTableUpdateCompanionBuilder,
          (Usuario, BaseReferences<_$AppDatabase, $UsuariosTable, Usuario>),
          Usuario,
          PrefetchHooks Function()
        > {
  $$UsuariosTableTableManager(_$AppDatabase db, $UsuariosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsuariosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsuariosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsuariosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
                Value<DateTime> actualizadoEn = const Value.absent(),
                Value<DateTime?> eliminadoEn = const Value.absent(),
                Value<bool> pendienteSync = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<String> rol = const Value.absent(),
                Value<String> pinHash = const Value.absent(),
                Value<String> pinSal = const Value.absent(),
                Value<bool> activo = const Value.absent(),
                Value<DateTime?> ultimoIngreso = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UsuariosCompanion(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                pendienteSync: pendienteSync,
                nombre: nombre,
                rol: rol,
                pinHash: pinHash,
                pinSal: pinSal,
                activo: activo,
                ultimoIngreso: ultimoIngreso,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
                Value<DateTime> actualizadoEn = const Value.absent(),
                Value<DateTime?> eliminadoEn = const Value.absent(),
                Value<bool> pendienteSync = const Value.absent(),
                required String nombre,
                required String rol,
                required String pinHash,
                required String pinSal,
                Value<bool> activo = const Value.absent(),
                Value<DateTime?> ultimoIngreso = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UsuariosCompanion.insert(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                pendienteSync: pendienteSync,
                nombre: nombre,
                rol: rol,
                pinHash: pinHash,
                pinSal: pinSal,
                activo: activo,
                ultimoIngreso: ultimoIngreso,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UsuariosTable, Usuario>(table),
                  BaseReferences<_$AppDatabase, $UsuariosTable, Usuario>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UsuariosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UsuariosTable,
      Usuario,
      $$UsuariosTableFilterComposer,
      $$UsuariosTableOrderingComposer,
      $$UsuariosTableAnnotationComposer,
      $$UsuariosTableCreateCompanionBuilder,
      $$UsuariosTableUpdateCompanionBuilder,
      (Usuario, BaseReferences<_$AppDatabase, $UsuariosTable, Usuario>),
      Usuario,
      PrefetchHooks Function()
    >;
typedef $$CategoriasTableCreateCompanionBuilder = CategoriasCompanion Function({
  Value<String> id,
  Value<DateTime> creadoEn,
  Value<DateTime> actualizadoEn,
  Value<DateTime?> eliminadoEn,
  Value<bool> pendienteSync,
  required String nombre,
  Value<int> orden,
  Value<bool> activo,
  Value<int> rowid,
});
typedef $$CategoriasTableUpdateCompanionBuilder = CategoriasCompanion Function({
  Value<String> id,
  Value<DateTime> creadoEn,
  Value<DateTime> actualizadoEn,
  Value<DateTime?> eliminadoEn,
  Value<bool> pendienteSync,
  Value<String> nombre,
  Value<int> orden,
  Value<bool> activo,
  Value<int> rowid,
});

final class $$CategoriasTableReferences
    extends BaseReferences<_$AppDatabase, $CategoriasTable, Categoria> {
  $$CategoriasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ProductosTable, List<Producto>>
  _productosRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.productos,
    aliasName: 'categorias__id__productos__categoria_id',
  );

  $$ProductosTableProcessedTableManager get productosRefs {
    final manager = $$ProductosTableTableManager(
      $_db,
      $_db.productos,
    ).filter((f) => f.categoriaId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_productosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CategoriasTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriasTable> {
  $$CategoriasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get eliminadoEn => $composableBuilder(
    column: $table.eliminadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pendienteSync => $composableBuilder(
    column: $table.pendienteSync,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orden => $composableBuilder(
    column: $table.orden,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get activo => $composableBuilder(
    column: $table.activo,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> productosRefs(
    Expression<bool> Function($$ProductosTableFilterComposer f) f,
  ) {
    final $$ProductosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.productos,
      getReferencedColumn: (t) => t.categoriaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductosTableFilterComposer(
            $db: $db,
            $table: $db.productos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriasTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriasTable> {
  $$CategoriasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get eliminadoEn => $composableBuilder(
    column: $table.eliminadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pendienteSync => $composableBuilder(
    column: $table.pendienteSync,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orden => $composableBuilder(
    column: $table.orden,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get activo => $composableBuilder(
    column: $table.activo,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoriasTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriasTable> {
  $$CategoriasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get eliminadoEn => $composableBuilder(
    column: $table.eliminadoEn,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get pendienteSync => $composableBuilder(
    column: $table.pendienteSync,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<int> get orden =>
      $composableBuilder(column: $table.orden, builder: (column) => column);

  GeneratedColumn<bool> get activo =>
      $composableBuilder(column: $table.activo, builder: (column) => column);

  Expression<T> productosRefs<T extends Object>(
    Expression<T> Function($$ProductosTableAnnotationComposer a) f,
  ) {
    final $$ProductosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.productos,
      getReferencedColumn: (t) => t.categoriaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductosTableAnnotationComposer(
            $db: $db,
            $table: $db.productos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoriasTable,
          Categoria,
          $$CategoriasTableFilterComposer,
          $$CategoriasTableOrderingComposer,
          $$CategoriasTableAnnotationComposer,
          $$CategoriasTableCreateCompanionBuilder,
          $$CategoriasTableUpdateCompanionBuilder,
          (Categoria, $$CategoriasTableReferences),
          Categoria,
          PrefetchHooks Function({bool productosRefs})
        > {
  $$CategoriasTableTableManager(_$AppDatabase db, $CategoriasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
                Value<DateTime> actualizadoEn = const Value.absent(),
                Value<DateTime?> eliminadoEn = const Value.absent(),
                Value<bool> pendienteSync = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<int> orden = const Value.absent(),
                Value<bool> activo = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriasCompanion(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                pendienteSync: pendienteSync,
                nombre: nombre,
                orden: orden,
                activo: activo,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
                Value<DateTime> actualizadoEn = const Value.absent(),
                Value<DateTime?> eliminadoEn = const Value.absent(),
                Value<bool> pendienteSync = const Value.absent(),
                required String nombre,
                Value<int> orden = const Value.absent(),
                Value<bool> activo = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriasCompanion.insert(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                pendienteSync: pendienteSync,
                nombre: nombre,
                orden: orden,
                activo: activo,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoriasTable, Categoria>(table),
                  $$CategoriasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({productosRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (productosRefs) db.productos],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (productosRefs)
                    await $_getPrefetchedDataByColumns<
                      Categoria,
                      $CategoriasTable,
                      Producto,
                      $ProductosTable
                    >(
                      currentTable: table,
                      referencedTable: $$CategoriasTableReferences
                          ._productosRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$CategoriasTableReferences(
                            db,
                            table,
                            p0,
                          ).productosRefs,
                      currentColumn: 'id',
                      referencedColumn: 'categoria_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CategoriasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoriasTable,
      Categoria,
      $$CategoriasTableFilterComposer,
      $$CategoriasTableOrderingComposer,
      $$CategoriasTableAnnotationComposer,
      $$CategoriasTableCreateCompanionBuilder,
      $$CategoriasTableUpdateCompanionBuilder,
      (Categoria, $$CategoriasTableReferences),
      Categoria,
      PrefetchHooks Function({bool productosRefs})
    >;
typedef $$ProductosTableCreateCompanionBuilder = ProductosCompanion Function({
  Value<String> id,
  Value<DateTime> creadoEn,
  Value<DateTime> actualizadoEn,
  Value<DateTime?> eliminadoEn,
  Value<bool> pendienteSync,
  required String nombre,
  required String categoriaId,
  Value<String> presentacion,
  Value<int> unidadesPorCaja,
  Value<int> costoUnitario,
  Value<int> precioVenta,
  Value<int> stockMinimo,
  Value<bool> activo,
  Value<int> rowid,
});
typedef $$ProductosTableUpdateCompanionBuilder = ProductosCompanion Function({
  Value<String> id,
  Value<DateTime> creadoEn,
  Value<DateTime> actualizadoEn,
  Value<DateTime?> eliminadoEn,
  Value<bool> pendienteSync,
  Value<String> nombre,
  Value<String> categoriaId,
  Value<String> presentacion,
  Value<int> unidadesPorCaja,
  Value<int> costoUnitario,
  Value<int> precioVenta,
  Value<int> stockMinimo,
  Value<bool> activo,
  Value<int> rowid,
});

final class $$ProductosTableReferences
    extends BaseReferences<_$AppDatabase, $ProductosTable, Producto> {
  $$ProductosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CategoriasTable _categoriaIdTable(_$AppDatabase db) =>
      db.categorias.createAlias('productos__categoria_id__categorias__id');

  $$CategoriasTableProcessedTableManager get categoriaId {
    final $_column = $_itemColumn<String>('categoria_id')!;

    final manager = $$CategoriasTableTableManager(
      $_db,
      $_db.categorias,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoriaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$MovimientosTable, List<Movimiento>>
  _movimientosRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.movimientos,
    aliasName: 'productos__id__movimientos__producto_id',
  );

  $$MovimientosTableProcessedTableManager get movimientosRefs {
    final manager = $$MovimientosTableTableManager(
      $_db,
      $_db.movimientos,
    ).filter((f) => f.productoId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_movimientosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LineasCompraTable, List<LineaCompra>>
  _lineasCompraRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.lineasCompra,
    aliasName: 'productos__id__lineas_compra__producto_id',
  );

  $$LineasCompraTableProcessedTableManager get lineasCompraRefs {
    final manager = $$LineasCompraTableTableManager(
      $_db,
      $_db.lineasCompra,
    ).filter((f) => f.productoId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_lineasCompraRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LineasCierreTable, List<LineaCierre>>
  _lineasCierreRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.lineasCierre,
    aliasName: 'productos__id__lineas_cierre__producto_id',
  );

  $$LineasCierreTableProcessedTableManager get lineasCierreRefs {
    final manager = $$LineasCierreTableTableManager(
      $_db,
      $_db.lineasCierre,
    ).filter((f) => f.productoId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_lineasCierreRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ProductosTableFilterComposer
    extends Composer<_$AppDatabase, $ProductosTable> {
  $$ProductosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get eliminadoEn => $composableBuilder(
    column: $table.eliminadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pendienteSync => $composableBuilder(
    column: $table.pendienteSync,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get presentacion => $composableBuilder(
    column: $table.presentacion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unidadesPorCaja => $composableBuilder(
    column: $table.unidadesPorCaja,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get costoUnitario => $composableBuilder(
    column: $table.costoUnitario,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get precioVenta => $composableBuilder(
    column: $table.precioVenta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stockMinimo => $composableBuilder(
    column: $table.stockMinimo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get activo => $composableBuilder(
    column: $table.activo,
    builder: (column) => ColumnFilters(column),
  );

  $$CategoriasTableFilterComposer get categoriaId {
    final $$CategoriasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriasTableFilterComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> movimientosRefs(
    Expression<bool> Function($$MovimientosTableFilterComposer f) f,
  ) {
    final $$MovimientosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movimientos,
      getReferencedColumn: (t) => t.productoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MovimientosTableFilterComposer(
            $db: $db,
            $table: $db.movimientos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> lineasCompraRefs(
    Expression<bool> Function($$LineasCompraTableFilterComposer f) f,
  ) {
    final $$LineasCompraTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lineasCompra,
      getReferencedColumn: (t) => t.productoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LineasCompraTableFilterComposer(
            $db: $db,
            $table: $db.lineasCompra,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> lineasCierreRefs(
    Expression<bool> Function($$LineasCierreTableFilterComposer f) f,
  ) {
    final $$LineasCierreTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lineasCierre,
      getReferencedColumn: (t) => t.productoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LineasCierreTableFilterComposer(
            $db: $db,
            $table: $db.lineasCierre,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProductosTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductosTable> {
  $$ProductosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get eliminadoEn => $composableBuilder(
    column: $table.eliminadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pendienteSync => $composableBuilder(
    column: $table.pendienteSync,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get presentacion => $composableBuilder(
    column: $table.presentacion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unidadesPorCaja => $composableBuilder(
    column: $table.unidadesPorCaja,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get costoUnitario => $composableBuilder(
    column: $table.costoUnitario,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get precioVenta => $composableBuilder(
    column: $table.precioVenta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stockMinimo => $composableBuilder(
    column: $table.stockMinimo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get activo => $composableBuilder(
    column: $table.activo,
    builder: (column) => ColumnOrderings(column),
  );

  $$CategoriasTableOrderingComposer get categoriaId {
    final $$CategoriasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriasTableOrderingComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProductosTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductosTable> {
  $$ProductosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get eliminadoEn => $composableBuilder(
    column: $table.eliminadoEn,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get pendienteSync => $composableBuilder(
    column: $table.pendienteSync,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get presentacion => $composableBuilder(
    column: $table.presentacion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get unidadesPorCaja => $composableBuilder(
    column: $table.unidadesPorCaja,
    builder: (column) => column,
  );

  GeneratedColumn<int> get costoUnitario => $composableBuilder(
    column: $table.costoUnitario,
    builder: (column) => column,
  );

  GeneratedColumn<int> get precioVenta => $composableBuilder(
    column: $table.precioVenta,
    builder: (column) => column,
  );

  GeneratedColumn<int> get stockMinimo => $composableBuilder(
    column: $table.stockMinimo,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get activo =>
      $composableBuilder(column: $table.activo, builder: (column) => column);

  $$CategoriasTableAnnotationComposer get categoriaId {
    final $$CategoriasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriasTableAnnotationComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> movimientosRefs<T extends Object>(
    Expression<T> Function($$MovimientosTableAnnotationComposer a) f,
  ) {
    final $$MovimientosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movimientos,
      getReferencedColumn: (t) => t.productoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MovimientosTableAnnotationComposer(
            $db: $db,
            $table: $db.movimientos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> lineasCompraRefs<T extends Object>(
    Expression<T> Function($$LineasCompraTableAnnotationComposer a) f,
  ) {
    final $$LineasCompraTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lineasCompra,
      getReferencedColumn: (t) => t.productoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LineasCompraTableAnnotationComposer(
            $db: $db,
            $table: $db.lineasCompra,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> lineasCierreRefs<T extends Object>(
    Expression<T> Function($$LineasCierreTableAnnotationComposer a) f,
  ) {
    final $$LineasCierreTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lineasCierre,
      getReferencedColumn: (t) => t.productoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LineasCierreTableAnnotationComposer(
            $db: $db,
            $table: $db.lineasCierre,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProductosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductosTable,
          Producto,
          $$ProductosTableFilterComposer,
          $$ProductosTableOrderingComposer,
          $$ProductosTableAnnotationComposer,
          $$ProductosTableCreateCompanionBuilder,
          $$ProductosTableUpdateCompanionBuilder,
          (Producto, $$ProductosTableReferences),
          Producto,
          PrefetchHooks Function({
            bool categoriaId,
            bool movimientosRefs,
            bool lineasCompraRefs,
            bool lineasCierreRefs,
          })
        > {
  $$ProductosTableTableManager(_$AppDatabase db, $ProductosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
                Value<DateTime> actualizadoEn = const Value.absent(),
                Value<DateTime?> eliminadoEn = const Value.absent(),
                Value<bool> pendienteSync = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<String> categoriaId = const Value.absent(),
                Value<String> presentacion = const Value.absent(),
                Value<int> unidadesPorCaja = const Value.absent(),
                Value<int> costoUnitario = const Value.absent(),
                Value<int> precioVenta = const Value.absent(),
                Value<int> stockMinimo = const Value.absent(),
                Value<bool> activo = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductosCompanion(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                pendienteSync: pendienteSync,
                nombre: nombre,
                categoriaId: categoriaId,
                presentacion: presentacion,
                unidadesPorCaja: unidadesPorCaja,
                costoUnitario: costoUnitario,
                precioVenta: precioVenta,
                stockMinimo: stockMinimo,
                activo: activo,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
                Value<DateTime> actualizadoEn = const Value.absent(),
                Value<DateTime?> eliminadoEn = const Value.absent(),
                Value<bool> pendienteSync = const Value.absent(),
                required String nombre,
                required String categoriaId,
                Value<String> presentacion = const Value.absent(),
                Value<int> unidadesPorCaja = const Value.absent(),
                Value<int> costoUnitario = const Value.absent(),
                Value<int> precioVenta = const Value.absent(),
                Value<int> stockMinimo = const Value.absent(),
                Value<bool> activo = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductosCompanion.insert(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                pendienteSync: pendienteSync,
                nombre: nombre,
                categoriaId: categoriaId,
                presentacion: presentacion,
                unidadesPorCaja: unidadesPorCaja,
                costoUnitario: costoUnitario,
                precioVenta: precioVenta,
                stockMinimo: stockMinimo,
                activo: activo,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProductosTable, Producto>(table),
                  $$ProductosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                categoriaId = false,
                movimientosRefs = false,
                lineasCompraRefs = false,
                lineasCierreRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (movimientosRefs) db.movimientos,
                    if (lineasCompraRefs) db.lineasCompra,
                    if (lineasCierreRefs) db.lineasCierre,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (categoriaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.categoriaId,
                            referencedTable: $$ProductosTableReferences
                                ._categoriaIdTable(db),
                            referencedColumn: $$ProductosTableReferences
                                ._categoriaIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (movimientosRefs)
                        await $_getPrefetchedDataByColumns<
                          Producto,
                          $ProductosTable,
                          Movimiento,
                          $MovimientosTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProductosTableReferences
                              ._movimientosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProductosTableReferences(
                                db,
                                table,
                                p0,
                              ).movimientosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'producto_id',
                          typedResults: items,
                        ),
                      if (lineasCompraRefs)
                        await $_getPrefetchedDataByColumns<
                          Producto,
                          $ProductosTable,
                          LineaCompra,
                          $LineasCompraTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProductosTableReferences
                              ._lineasCompraRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProductosTableReferences(
                                db,
                                table,
                                p0,
                              ).lineasCompraRefs,
                          currentColumn: 'id',
                          referencedColumn: 'producto_id',
                          typedResults: items,
                        ),
                      if (lineasCierreRefs)
                        await $_getPrefetchedDataByColumns<
                          Producto,
                          $ProductosTable,
                          LineaCierre,
                          $LineasCierreTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProductosTableReferences
                              ._lineasCierreRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProductosTableReferences(
                                db,
                                table,
                                p0,
                              ).lineasCierreRefs,
                          currentColumn: 'id',
                          referencedColumn: 'producto_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ProductosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductosTable,
      Producto,
      $$ProductosTableFilterComposer,
      $$ProductosTableOrderingComposer,
      $$ProductosTableAnnotationComposer,
      $$ProductosTableCreateCompanionBuilder,
      $$ProductosTableUpdateCompanionBuilder,
      (Producto, $$ProductosTableReferences),
      Producto,
      PrefetchHooks Function({
        bool categoriaId,
        bool movimientosRefs,
        bool lineasCompraRefs,
        bool lineasCierreRefs,
      })
    >;
typedef $$MovimientosTableCreateCompanionBuilder =
    MovimientosCompanion Function({
      Value<String> id,
      Value<DateTime> creadoEn,
      Value<DateTime> actualizadoEn,
      Value<DateTime?> eliminadoEn,
      Value<bool> pendienteSync,
      required String productoId,
      required String tipo,
      required int cantidad,
      Value<DateTime> fecha,
      required DateTime jornada,
      Value<String?> usuarioId,
      Value<int?> costoUnitario,
      Value<String?> nota,
      Value<String?> referenciaId,
      Value<int> rowid,
    });
typedef $$MovimientosTableUpdateCompanionBuilder =
    MovimientosCompanion Function({
      Value<String> id,
      Value<DateTime> creadoEn,
      Value<DateTime> actualizadoEn,
      Value<DateTime?> eliminadoEn,
      Value<bool> pendienteSync,
      Value<String> productoId,
      Value<String> tipo,
      Value<int> cantidad,
      Value<DateTime> fecha,
      Value<DateTime> jornada,
      Value<String?> usuarioId,
      Value<int?> costoUnitario,
      Value<String?> nota,
      Value<String?> referenciaId,
      Value<int> rowid,
    });

final class $$MovimientosTableReferences
    extends BaseReferences<_$AppDatabase, $MovimientosTable, Movimiento> {
  $$MovimientosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProductosTable _productoIdTable(_$AppDatabase db) =>
      db.productos.createAlias('movimientos__producto_id__productos__id');

  $$ProductosTableProcessedTableManager get productoId {
    final $_column = $_itemColumn<String>('producto_id')!;

    final manager = $$ProductosTableTableManager(
      $_db,
      $_db.productos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MovimientosTableFilterComposer
    extends Composer<_$AppDatabase, $MovimientosTable> {
  $$MovimientosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get eliminadoEn => $composableBuilder(
    column: $table.eliminadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pendienteSync => $composableBuilder(
    column: $table.pendienteSync,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cantidad => $composableBuilder(
    column: $table.cantidad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get jornada => $composableBuilder(
    column: $table.jornada,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get usuarioId => $composableBuilder(
    column: $table.usuarioId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get costoUnitario => $composableBuilder(
    column: $table.costoUnitario,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referenciaId => $composableBuilder(
    column: $table.referenciaId,
    builder: (column) => ColumnFilters(column),
  );

  $$ProductosTableFilterComposer get productoId {
    final $$ProductosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productoId,
      referencedTable: $db.productos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductosTableFilterComposer(
            $db: $db,
            $table: $db.productos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MovimientosTableOrderingComposer
    extends Composer<_$AppDatabase, $MovimientosTable> {
  $$MovimientosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get eliminadoEn => $composableBuilder(
    column: $table.eliminadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pendienteSync => $composableBuilder(
    column: $table.pendienteSync,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cantidad => $composableBuilder(
    column: $table.cantidad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get jornada => $composableBuilder(
    column: $table.jornada,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get usuarioId => $composableBuilder(
    column: $table.usuarioId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get costoUnitario => $composableBuilder(
    column: $table.costoUnitario,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referenciaId => $composableBuilder(
    column: $table.referenciaId,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProductosTableOrderingComposer get productoId {
    final $$ProductosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productoId,
      referencedTable: $db.productos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductosTableOrderingComposer(
            $db: $db,
            $table: $db.productos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MovimientosTableAnnotationComposer
    extends Composer<_$AppDatabase, $MovimientosTable> {
  $$MovimientosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get eliminadoEn => $composableBuilder(
    column: $table.eliminadoEn,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get pendienteSync => $composableBuilder(
    column: $table.pendienteSync,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<int> get cantidad =>
      $composableBuilder(column: $table.cantidad, builder: (column) => column);

  GeneratedColumn<DateTime> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  GeneratedColumn<DateTime> get jornada =>
      $composableBuilder(column: $table.jornada, builder: (column) => column);

  GeneratedColumn<String> get usuarioId =>
      $composableBuilder(column: $table.usuarioId, builder: (column) => column);

  GeneratedColumn<int> get costoUnitario => $composableBuilder(
    column: $table.costoUnitario,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nota =>
      $composableBuilder(column: $table.nota, builder: (column) => column);

  GeneratedColumn<String> get referenciaId => $composableBuilder(
    column: $table.referenciaId,
    builder: (column) => column,
  );

  $$ProductosTableAnnotationComposer get productoId {
    final $$ProductosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productoId,
      referencedTable: $db.productos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductosTableAnnotationComposer(
            $db: $db,
            $table: $db.productos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MovimientosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MovimientosTable,
          Movimiento,
          $$MovimientosTableFilterComposer,
          $$MovimientosTableOrderingComposer,
          $$MovimientosTableAnnotationComposer,
          $$MovimientosTableCreateCompanionBuilder,
          $$MovimientosTableUpdateCompanionBuilder,
          (Movimiento, $$MovimientosTableReferences),
          Movimiento,
          PrefetchHooks Function({bool productoId})
        > {
  $$MovimientosTableTableManager(_$AppDatabase db, $MovimientosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MovimientosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MovimientosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MovimientosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
                Value<DateTime> actualizadoEn = const Value.absent(),
                Value<DateTime?> eliminadoEn = const Value.absent(),
                Value<bool> pendienteSync = const Value.absent(),
                Value<String> productoId = const Value.absent(),
                Value<String> tipo = const Value.absent(),
                Value<int> cantidad = const Value.absent(),
                Value<DateTime> fecha = const Value.absent(),
                Value<DateTime> jornada = const Value.absent(),
                Value<String?> usuarioId = const Value.absent(),
                Value<int?> costoUnitario = const Value.absent(),
                Value<String?> nota = const Value.absent(),
                Value<String?> referenciaId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MovimientosCompanion(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                pendienteSync: pendienteSync,
                productoId: productoId,
                tipo: tipo,
                cantidad: cantidad,
                fecha: fecha,
                jornada: jornada,
                usuarioId: usuarioId,
                costoUnitario: costoUnitario,
                nota: nota,
                referenciaId: referenciaId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
                Value<DateTime> actualizadoEn = const Value.absent(),
                Value<DateTime?> eliminadoEn = const Value.absent(),
                Value<bool> pendienteSync = const Value.absent(),
                required String productoId,
                required String tipo,
                required int cantidad,
                Value<DateTime> fecha = const Value.absent(),
                required DateTime jornada,
                Value<String?> usuarioId = const Value.absent(),
                Value<int?> costoUnitario = const Value.absent(),
                Value<String?> nota = const Value.absent(),
                Value<String?> referenciaId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MovimientosCompanion.insert(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                pendienteSync: pendienteSync,
                productoId: productoId,
                tipo: tipo,
                cantidad: cantidad,
                fecha: fecha,
                jornada: jornada,
                usuarioId: usuarioId,
                costoUnitario: costoUnitario,
                nota: nota,
                referenciaId: referenciaId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MovimientosTable, Movimiento>(table),
                  $$MovimientosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({productoId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (productoId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.productoId,
                        referencedTable: $$MovimientosTableReferences
                            ._productoIdTable(db),
                        referencedColumn: $$MovimientosTableReferences
                            ._productoIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MovimientosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MovimientosTable,
      Movimiento,
      $$MovimientosTableFilterComposer,
      $$MovimientosTableOrderingComposer,
      $$MovimientosTableAnnotationComposer,
      $$MovimientosTableCreateCompanionBuilder,
      $$MovimientosTableUpdateCompanionBuilder,
      (Movimiento, $$MovimientosTableReferences),
      Movimiento,
      PrefetchHooks Function({bool productoId})
    >;
typedef $$ProveedoresTableCreateCompanionBuilder =
    ProveedoresCompanion Function({
      Value<String> id,
      Value<DateTime> creadoEn,
      Value<DateTime> actualizadoEn,
      Value<DateTime?> eliminadoEn,
      Value<bool> pendienteSync,
      required String nombre,
      Value<String?> telefono,
      Value<String?> nit,
      Value<String?> notas,
      Value<bool> activo,
      Value<int> rowid,
    });
typedef $$ProveedoresTableUpdateCompanionBuilder =
    ProveedoresCompanion Function({
      Value<String> id,
      Value<DateTime> creadoEn,
      Value<DateTime> actualizadoEn,
      Value<DateTime?> eliminadoEn,
      Value<bool> pendienteSync,
      Value<String> nombre,
      Value<String?> telefono,
      Value<String?> nit,
      Value<String?> notas,
      Value<bool> activo,
      Value<int> rowid,
    });

final class $$ProveedoresTableReferences
    extends BaseReferences<_$AppDatabase, $ProveedoresTable, Proveedor> {
  $$ProveedoresTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ComprasTable, List<Compra>> _comprasRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.compras,
    aliasName: 'proveedores__id__compras__proveedor_id',
  );

  $$ComprasTableProcessedTableManager get comprasRefs {
    final manager = $$ComprasTableTableManager(
      $_db,
      $_db.compras,
    ).filter((f) => f.proveedorId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_comprasRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ProveedoresTableFilterComposer
    extends Composer<_$AppDatabase, $ProveedoresTable> {
  $$ProveedoresTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get eliminadoEn => $composableBuilder(
    column: $table.eliminadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pendienteSync => $composableBuilder(
    column: $table.pendienteSync,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get telefono => $composableBuilder(
    column: $table.telefono,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nit => $composableBuilder(
    column: $table.nit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notas => $composableBuilder(
    column: $table.notas,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get activo => $composableBuilder(
    column: $table.activo,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> comprasRefs(
    Expression<bool> Function($$ComprasTableFilterComposer f) f,
  ) {
    final $$ComprasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.compras,
      getReferencedColumn: (t) => t.proveedorId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComprasTableFilterComposer(
            $db: $db,
            $table: $db.compras,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProveedoresTableOrderingComposer
    extends Composer<_$AppDatabase, $ProveedoresTable> {
  $$ProveedoresTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get eliminadoEn => $composableBuilder(
    column: $table.eliminadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pendienteSync => $composableBuilder(
    column: $table.pendienteSync,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get telefono => $composableBuilder(
    column: $table.telefono,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nit => $composableBuilder(
    column: $table.nit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notas => $composableBuilder(
    column: $table.notas,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get activo => $composableBuilder(
    column: $table.activo,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProveedoresTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProveedoresTable> {
  $$ProveedoresTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get eliminadoEn => $composableBuilder(
    column: $table.eliminadoEn,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get pendienteSync => $composableBuilder(
    column: $table.pendienteSync,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get telefono =>
      $composableBuilder(column: $table.telefono, builder: (column) => column);

  GeneratedColumn<String> get nit =>
      $composableBuilder(column: $table.nit, builder: (column) => column);

  GeneratedColumn<String> get notas =>
      $composableBuilder(column: $table.notas, builder: (column) => column);

  GeneratedColumn<bool> get activo =>
      $composableBuilder(column: $table.activo, builder: (column) => column);

  Expression<T> comprasRefs<T extends Object>(
    Expression<T> Function($$ComprasTableAnnotationComposer a) f,
  ) {
    final $$ComprasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.compras,
      getReferencedColumn: (t) => t.proveedorId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComprasTableAnnotationComposer(
            $db: $db,
            $table: $db.compras,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProveedoresTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProveedoresTable,
          Proveedor,
          $$ProveedoresTableFilterComposer,
          $$ProveedoresTableOrderingComposer,
          $$ProveedoresTableAnnotationComposer,
          $$ProveedoresTableCreateCompanionBuilder,
          $$ProveedoresTableUpdateCompanionBuilder,
          (Proveedor, $$ProveedoresTableReferences),
          Proveedor,
          PrefetchHooks Function({bool comprasRefs})
        > {
  $$ProveedoresTableTableManager(_$AppDatabase db, $ProveedoresTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProveedoresTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProveedoresTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProveedoresTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
                Value<DateTime> actualizadoEn = const Value.absent(),
                Value<DateTime?> eliminadoEn = const Value.absent(),
                Value<bool> pendienteSync = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<String?> telefono = const Value.absent(),
                Value<String?> nit = const Value.absent(),
                Value<String?> notas = const Value.absent(),
                Value<bool> activo = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProveedoresCompanion(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                pendienteSync: pendienteSync,
                nombre: nombre,
                telefono: telefono,
                nit: nit,
                notas: notas,
                activo: activo,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
                Value<DateTime> actualizadoEn = const Value.absent(),
                Value<DateTime?> eliminadoEn = const Value.absent(),
                Value<bool> pendienteSync = const Value.absent(),
                required String nombre,
                Value<String?> telefono = const Value.absent(),
                Value<String?> nit = const Value.absent(),
                Value<String?> notas = const Value.absent(),
                Value<bool> activo = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProveedoresCompanion.insert(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                pendienteSync: pendienteSync,
                nombre: nombre,
                telefono: telefono,
                nit: nit,
                notas: notas,
                activo: activo,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProveedoresTable, Proveedor>(table),
                  $$ProveedoresTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({comprasRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (comprasRefs) db.compras],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (comprasRefs)
                    await $_getPrefetchedDataByColumns<
                      Proveedor,
                      $ProveedoresTable,
                      Compra,
                      $ComprasTable
                    >(
                      currentTable: table,
                      referencedTable: $$ProveedoresTableReferences
                          ._comprasRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ProveedoresTableReferences(
                            db,
                            table,
                            p0,
                          ).comprasRefs,
                      currentColumn: 'id',
                      referencedColumn: 'proveedor_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ProveedoresTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProveedoresTable,
      Proveedor,
      $$ProveedoresTableFilterComposer,
      $$ProveedoresTableOrderingComposer,
      $$ProveedoresTableAnnotationComposer,
      $$ProveedoresTableCreateCompanionBuilder,
      $$ProveedoresTableUpdateCompanionBuilder,
      (Proveedor, $$ProveedoresTableReferences),
      Proveedor,
      PrefetchHooks Function({bool comprasRefs})
    >;
typedef $$ComprasTableCreateCompanionBuilder = ComprasCompanion Function({
  Value<String> id,
  Value<DateTime> creadoEn,
  Value<DateTime> actualizadoEn,
  Value<DateTime?> eliminadoEn,
  Value<bool> pendienteSync,
  required String tipo,
  required String proveedorId,
  Value<DateTime> fecha,
  required DateTime jornada,
  Value<String?> numeroFactura,
  required int total,
  Value<String?> usuarioId,
  Value<String?> nota,
  Value<bool> anulada,
  Value<String?> motivoAnulacion,
  Value<String?> anuladaPor,
  Value<DateTime?> anuladaEn,
  Value<int> rowid,
});
typedef $$ComprasTableUpdateCompanionBuilder = ComprasCompanion Function({
  Value<String> id,
  Value<DateTime> creadoEn,
  Value<DateTime> actualizadoEn,
  Value<DateTime?> eliminadoEn,
  Value<bool> pendienteSync,
  Value<String> tipo,
  Value<String> proveedorId,
  Value<DateTime> fecha,
  Value<DateTime> jornada,
  Value<String?> numeroFactura,
  Value<int> total,
  Value<String?> usuarioId,
  Value<String?> nota,
  Value<bool> anulada,
  Value<String?> motivoAnulacion,
  Value<String?> anuladaPor,
  Value<DateTime?> anuladaEn,
  Value<int> rowid,
});

final class $$ComprasTableReferences
    extends BaseReferences<_$AppDatabase, $ComprasTable, Compra> {
  $$ComprasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProveedoresTable _proveedorIdTable(_$AppDatabase db) =>
      db.proveedores.createAlias('compras__proveedor_id__proveedores__id');

  $$ProveedoresTableProcessedTableManager get proveedorId {
    final $_column = $_itemColumn<String>('proveedor_id')!;

    final manager = $$ProveedoresTableTableManager(
      $_db,
      $_db.proveedores,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_proveedorIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$LineasCompraTable, List<LineaCompra>>
  _lineasCompraRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.lineasCompra,
    aliasName: 'compras__id__lineas_compra__compra_id',
  );

  $$LineasCompraTableProcessedTableManager get lineasCompraRefs {
    final manager = $$LineasCompraTableTableManager(
      $_db,
      $_db.lineasCompra,
    ).filter((f) => f.compraId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_lineasCompraRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PagosCompraTable, List<PagoCompra>>
  _pagosCompraRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.pagosCompra,
    aliasName: 'compras__id__pagos_compra__compra_id',
  );

  $$PagosCompraTableProcessedTableManager get pagosCompraRefs {
    final manager = $$PagosCompraTableTableManager(
      $_db,
      $_db.pagosCompra,
    ).filter((f) => f.compraId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_pagosCompraRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ComprasTableFilterComposer
    extends Composer<_$AppDatabase, $ComprasTable> {
  $$ComprasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get eliminadoEn => $composableBuilder(
    column: $table.eliminadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pendienteSync => $composableBuilder(
    column: $table.pendienteSync,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get jornada => $composableBuilder(
    column: $table.jornada,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get numeroFactura => $composableBuilder(
    column: $table.numeroFactura,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get usuarioId => $composableBuilder(
    column: $table.usuarioId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get anulada => $composableBuilder(
    column: $table.anulada,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get motivoAnulacion => $composableBuilder(
    column: $table.motivoAnulacion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get anuladaPor => $composableBuilder(
    column: $table.anuladaPor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get anuladaEn => $composableBuilder(
    column: $table.anuladaEn,
    builder: (column) => ColumnFilters(column),
  );

  $$ProveedoresTableFilterComposer get proveedorId {
    final $$ProveedoresTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.proveedorId,
      referencedTable: $db.proveedores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProveedoresTableFilterComposer(
            $db: $db,
            $table: $db.proveedores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> lineasCompraRefs(
    Expression<bool> Function($$LineasCompraTableFilterComposer f) f,
  ) {
    final $$LineasCompraTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lineasCompra,
      getReferencedColumn: (t) => t.compraId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LineasCompraTableFilterComposer(
            $db: $db,
            $table: $db.lineasCompra,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> pagosCompraRefs(
    Expression<bool> Function($$PagosCompraTableFilterComposer f) f,
  ) {
    final $$PagosCompraTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pagosCompra,
      getReferencedColumn: (t) => t.compraId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PagosCompraTableFilterComposer(
            $db: $db,
            $table: $db.pagosCompra,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ComprasTableOrderingComposer
    extends Composer<_$AppDatabase, $ComprasTable> {
  $$ComprasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get eliminadoEn => $composableBuilder(
    column: $table.eliminadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pendienteSync => $composableBuilder(
    column: $table.pendienteSync,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get jornada => $composableBuilder(
    column: $table.jornada,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get numeroFactura => $composableBuilder(
    column: $table.numeroFactura,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get usuarioId => $composableBuilder(
    column: $table.usuarioId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get anulada => $composableBuilder(
    column: $table.anulada,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get motivoAnulacion => $composableBuilder(
    column: $table.motivoAnulacion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get anuladaPor => $composableBuilder(
    column: $table.anuladaPor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get anuladaEn => $composableBuilder(
    column: $table.anuladaEn,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProveedoresTableOrderingComposer get proveedorId {
    final $$ProveedoresTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.proveedorId,
      referencedTable: $db.proveedores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProveedoresTableOrderingComposer(
            $db: $db,
            $table: $db.proveedores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ComprasTableAnnotationComposer
    extends Composer<_$AppDatabase, $ComprasTable> {
  $$ComprasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get eliminadoEn => $composableBuilder(
    column: $table.eliminadoEn,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get pendienteSync => $composableBuilder(
    column: $table.pendienteSync,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<DateTime> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  GeneratedColumn<DateTime> get jornada =>
      $composableBuilder(column: $table.jornada, builder: (column) => column);

  GeneratedColumn<String> get numeroFactura => $composableBuilder(
    column: $table.numeroFactura,
    builder: (column) => column,
  );

  GeneratedColumn<int> get total =>
      $composableBuilder(column: $table.total, builder: (column) => column);

  GeneratedColumn<String> get usuarioId =>
      $composableBuilder(column: $table.usuarioId, builder: (column) => column);

  GeneratedColumn<String> get nota =>
      $composableBuilder(column: $table.nota, builder: (column) => column);

  GeneratedColumn<bool> get anulada =>
      $composableBuilder(column: $table.anulada, builder: (column) => column);

  GeneratedColumn<String> get motivoAnulacion => $composableBuilder(
    column: $table.motivoAnulacion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get anuladaPor => $composableBuilder(
    column: $table.anuladaPor,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get anuladaEn =>
      $composableBuilder(column: $table.anuladaEn, builder: (column) => column);

  $$ProveedoresTableAnnotationComposer get proveedorId {
    final $$ProveedoresTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.proveedorId,
      referencedTable: $db.proveedores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProveedoresTableAnnotationComposer(
            $db: $db,
            $table: $db.proveedores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> lineasCompraRefs<T extends Object>(
    Expression<T> Function($$LineasCompraTableAnnotationComposer a) f,
  ) {
    final $$LineasCompraTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lineasCompra,
      getReferencedColumn: (t) => t.compraId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LineasCompraTableAnnotationComposer(
            $db: $db,
            $table: $db.lineasCompra,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> pagosCompraRefs<T extends Object>(
    Expression<T> Function($$PagosCompraTableAnnotationComposer a) f,
  ) {
    final $$PagosCompraTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pagosCompra,
      getReferencedColumn: (t) => t.compraId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PagosCompraTableAnnotationComposer(
            $db: $db,
            $table: $db.pagosCompra,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ComprasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ComprasTable,
          Compra,
          $$ComprasTableFilterComposer,
          $$ComprasTableOrderingComposer,
          $$ComprasTableAnnotationComposer,
          $$ComprasTableCreateCompanionBuilder,
          $$ComprasTableUpdateCompanionBuilder,
          (Compra, $$ComprasTableReferences),
          Compra,
          PrefetchHooks Function({
            bool proveedorId,
            bool lineasCompraRefs,
            bool pagosCompraRefs,
          })
        > {
  $$ComprasTableTableManager(_$AppDatabase db, $ComprasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ComprasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ComprasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ComprasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
                Value<DateTime> actualizadoEn = const Value.absent(),
                Value<DateTime?> eliminadoEn = const Value.absent(),
                Value<bool> pendienteSync = const Value.absent(),
                Value<String> tipo = const Value.absent(),
                Value<String> proveedorId = const Value.absent(),
                Value<DateTime> fecha = const Value.absent(),
                Value<DateTime> jornada = const Value.absent(),
                Value<String?> numeroFactura = const Value.absent(),
                Value<int> total = const Value.absent(),
                Value<String?> usuarioId = const Value.absent(),
                Value<String?> nota = const Value.absent(),
                Value<bool> anulada = const Value.absent(),
                Value<String?> motivoAnulacion = const Value.absent(),
                Value<String?> anuladaPor = const Value.absent(),
                Value<DateTime?> anuladaEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ComprasCompanion(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                pendienteSync: pendienteSync,
                tipo: tipo,
                proveedorId: proveedorId,
                fecha: fecha,
                jornada: jornada,
                numeroFactura: numeroFactura,
                total: total,
                usuarioId: usuarioId,
                nota: nota,
                anulada: anulada,
                motivoAnulacion: motivoAnulacion,
                anuladaPor: anuladaPor,
                anuladaEn: anuladaEn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
                Value<DateTime> actualizadoEn = const Value.absent(),
                Value<DateTime?> eliminadoEn = const Value.absent(),
                Value<bool> pendienteSync = const Value.absent(),
                required String tipo,
                required String proveedorId,
                Value<DateTime> fecha = const Value.absent(),
                required DateTime jornada,
                Value<String?> numeroFactura = const Value.absent(),
                required int total,
                Value<String?> usuarioId = const Value.absent(),
                Value<String?> nota = const Value.absent(),
                Value<bool> anulada = const Value.absent(),
                Value<String?> motivoAnulacion = const Value.absent(),
                Value<String?> anuladaPor = const Value.absent(),
                Value<DateTime?> anuladaEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ComprasCompanion.insert(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                pendienteSync: pendienteSync,
                tipo: tipo,
                proveedorId: proveedorId,
                fecha: fecha,
                jornada: jornada,
                numeroFactura: numeroFactura,
                total: total,
                usuarioId: usuarioId,
                nota: nota,
                anulada: anulada,
                motivoAnulacion: motivoAnulacion,
                anuladaPor: anuladaPor,
                anuladaEn: anuladaEn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ComprasTable, Compra>(table),
                  $$ComprasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                proveedorId = false,
                lineasCompraRefs = false,
                pagosCompraRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (lineasCompraRefs) db.lineasCompra,
                    if (pagosCompraRefs) db.pagosCompra,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (proveedorId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.proveedorId,
                            referencedTable: $$ComprasTableReferences
                                ._proveedorIdTable(db),
                            referencedColumn: $$ComprasTableReferences
                                ._proveedorIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (lineasCompraRefs)
                        await $_getPrefetchedDataByColumns<
                          Compra,
                          $ComprasTable,
                          LineaCompra,
                          $LineasCompraTable
                        >(
                          currentTable: table,
                          referencedTable: $$ComprasTableReferences
                              ._lineasCompraRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ComprasTableReferences(
                                db,
                                table,
                                p0,
                              ).lineasCompraRefs,
                          currentColumn: 'id',
                          referencedColumn: 'compra_id',
                          typedResults: items,
                        ),
                      if (pagosCompraRefs)
                        await $_getPrefetchedDataByColumns<
                          Compra,
                          $ComprasTable,
                          PagoCompra,
                          $PagosCompraTable
                        >(
                          currentTable: table,
                          referencedTable: $$ComprasTableReferences
                              ._pagosCompraRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ComprasTableReferences(
                                db,
                                table,
                                p0,
                              ).pagosCompraRefs,
                          currentColumn: 'id',
                          referencedColumn: 'compra_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ComprasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ComprasTable,
      Compra,
      $$ComprasTableFilterComposer,
      $$ComprasTableOrderingComposer,
      $$ComprasTableAnnotationComposer,
      $$ComprasTableCreateCompanionBuilder,
      $$ComprasTableUpdateCompanionBuilder,
      (Compra, $$ComprasTableReferences),
      Compra,
      PrefetchHooks Function({
        bool proveedorId,
        bool lineasCompraRefs,
        bool pagosCompraRefs,
      })
    >;
typedef $$LineasCompraTableCreateCompanionBuilder =
    LineasCompraCompanion Function({
      Value<String> id,
      Value<DateTime> creadoEn,
      Value<DateTime> actualizadoEn,
      Value<DateTime?> eliminadoEn,
      Value<bool> pendienteSync,
      required String compraId,
      required String productoId,
      required int cajas,
      required int sueltas,
      required int unidades,
      required int costoUnitario,
      required int subtotal,
      required int costoAnterior,
      required int costoResultante,
      Value<int> rowid,
    });
typedef $$LineasCompraTableUpdateCompanionBuilder =
    LineasCompraCompanion Function({
      Value<String> id,
      Value<DateTime> creadoEn,
      Value<DateTime> actualizadoEn,
      Value<DateTime?> eliminadoEn,
      Value<bool> pendienteSync,
      Value<String> compraId,
      Value<String> productoId,
      Value<int> cajas,
      Value<int> sueltas,
      Value<int> unidades,
      Value<int> costoUnitario,
      Value<int> subtotal,
      Value<int> costoAnterior,
      Value<int> costoResultante,
      Value<int> rowid,
    });

final class $$LineasCompraTableReferences
    extends BaseReferences<_$AppDatabase, $LineasCompraTable, LineaCompra> {
  $$LineasCompraTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ComprasTable _compraIdTable(_$AppDatabase db) =>
      db.compras.createAlias('lineas_compra__compra_id__compras__id');

  $$ComprasTableProcessedTableManager get compraId {
    final $_column = $_itemColumn<String>('compra_id')!;

    final manager = $$ComprasTableTableManager(
      $_db,
      $_db.compras,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_compraIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ProductosTable _productoIdTable(_$AppDatabase db) =>
      db.productos.createAlias('lineas_compra__producto_id__productos__id');

  $$ProductosTableProcessedTableManager get productoId {
    final $_column = $_itemColumn<String>('producto_id')!;

    final manager = $$ProductosTableTableManager(
      $_db,
      $_db.productos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LineasCompraTableFilterComposer
    extends Composer<_$AppDatabase, $LineasCompraTable> {
  $$LineasCompraTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get eliminadoEn => $composableBuilder(
    column: $table.eliminadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pendienteSync => $composableBuilder(
    column: $table.pendienteSync,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cajas => $composableBuilder(
    column: $table.cajas,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sueltas => $composableBuilder(
    column: $table.sueltas,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unidades => $composableBuilder(
    column: $table.unidades,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get costoUnitario => $composableBuilder(
    column: $table.costoUnitario,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get subtotal => $composableBuilder(
    column: $table.subtotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get costoAnterior => $composableBuilder(
    column: $table.costoAnterior,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get costoResultante => $composableBuilder(
    column: $table.costoResultante,
    builder: (column) => ColumnFilters(column),
  );

  $$ComprasTableFilterComposer get compraId {
    final $$ComprasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.compraId,
      referencedTable: $db.compras,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComprasTableFilterComposer(
            $db: $db,
            $table: $db.compras,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductosTableFilterComposer get productoId {
    final $$ProductosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productoId,
      referencedTable: $db.productos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductosTableFilterComposer(
            $db: $db,
            $table: $db.productos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LineasCompraTableOrderingComposer
    extends Composer<_$AppDatabase, $LineasCompraTable> {
  $$LineasCompraTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get eliminadoEn => $composableBuilder(
    column: $table.eliminadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pendienteSync => $composableBuilder(
    column: $table.pendienteSync,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cajas => $composableBuilder(
    column: $table.cajas,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sueltas => $composableBuilder(
    column: $table.sueltas,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unidades => $composableBuilder(
    column: $table.unidades,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get costoUnitario => $composableBuilder(
    column: $table.costoUnitario,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get subtotal => $composableBuilder(
    column: $table.subtotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get costoAnterior => $composableBuilder(
    column: $table.costoAnterior,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get costoResultante => $composableBuilder(
    column: $table.costoResultante,
    builder: (column) => ColumnOrderings(column),
  );

  $$ComprasTableOrderingComposer get compraId {
    final $$ComprasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.compraId,
      referencedTable: $db.compras,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComprasTableOrderingComposer(
            $db: $db,
            $table: $db.compras,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductosTableOrderingComposer get productoId {
    final $$ProductosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productoId,
      referencedTable: $db.productos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductosTableOrderingComposer(
            $db: $db,
            $table: $db.productos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LineasCompraTableAnnotationComposer
    extends Composer<_$AppDatabase, $LineasCompraTable> {
  $$LineasCompraTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get eliminadoEn => $composableBuilder(
    column: $table.eliminadoEn,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get pendienteSync => $composableBuilder(
    column: $table.pendienteSync,
    builder: (column) => column,
  );

  GeneratedColumn<int> get cajas =>
      $composableBuilder(column: $table.cajas, builder: (column) => column);

  GeneratedColumn<int> get sueltas =>
      $composableBuilder(column: $table.sueltas, builder: (column) => column);

  GeneratedColumn<int> get unidades =>
      $composableBuilder(column: $table.unidades, builder: (column) => column);

  GeneratedColumn<int> get costoUnitario => $composableBuilder(
    column: $table.costoUnitario,
    builder: (column) => column,
  );

  GeneratedColumn<int> get subtotal =>
      $composableBuilder(column: $table.subtotal, builder: (column) => column);

  GeneratedColumn<int> get costoAnterior => $composableBuilder(
    column: $table.costoAnterior,
    builder: (column) => column,
  );

  GeneratedColumn<int> get costoResultante => $composableBuilder(
    column: $table.costoResultante,
    builder: (column) => column,
  );

  $$ComprasTableAnnotationComposer get compraId {
    final $$ComprasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.compraId,
      referencedTable: $db.compras,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComprasTableAnnotationComposer(
            $db: $db,
            $table: $db.compras,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductosTableAnnotationComposer get productoId {
    final $$ProductosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productoId,
      referencedTable: $db.productos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductosTableAnnotationComposer(
            $db: $db,
            $table: $db.productos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LineasCompraTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LineasCompraTable,
          LineaCompra,
          $$LineasCompraTableFilterComposer,
          $$LineasCompraTableOrderingComposer,
          $$LineasCompraTableAnnotationComposer,
          $$LineasCompraTableCreateCompanionBuilder,
          $$LineasCompraTableUpdateCompanionBuilder,
          (LineaCompra, $$LineasCompraTableReferences),
          LineaCompra,
          PrefetchHooks Function({bool compraId, bool productoId})
        > {
  $$LineasCompraTableTableManager(_$AppDatabase db, $LineasCompraTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LineasCompraTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LineasCompraTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LineasCompraTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
                Value<DateTime> actualizadoEn = const Value.absent(),
                Value<DateTime?> eliminadoEn = const Value.absent(),
                Value<bool> pendienteSync = const Value.absent(),
                Value<String> compraId = const Value.absent(),
                Value<String> productoId = const Value.absent(),
                Value<int> cajas = const Value.absent(),
                Value<int> sueltas = const Value.absent(),
                Value<int> unidades = const Value.absent(),
                Value<int> costoUnitario = const Value.absent(),
                Value<int> subtotal = const Value.absent(),
                Value<int> costoAnterior = const Value.absent(),
                Value<int> costoResultante = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LineasCompraCompanion(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                pendienteSync: pendienteSync,
                compraId: compraId,
                productoId: productoId,
                cajas: cajas,
                sueltas: sueltas,
                unidades: unidades,
                costoUnitario: costoUnitario,
                subtotal: subtotal,
                costoAnterior: costoAnterior,
                costoResultante: costoResultante,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
                Value<DateTime> actualizadoEn = const Value.absent(),
                Value<DateTime?> eliminadoEn = const Value.absent(),
                Value<bool> pendienteSync = const Value.absent(),
                required String compraId,
                required String productoId,
                required int cajas,
                required int sueltas,
                required int unidades,
                required int costoUnitario,
                required int subtotal,
                required int costoAnterior,
                required int costoResultante,
                Value<int> rowid = const Value.absent(),
              }) => LineasCompraCompanion.insert(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                pendienteSync: pendienteSync,
                compraId: compraId,
                productoId: productoId,
                cajas: cajas,
                sueltas: sueltas,
                unidades: unidades,
                costoUnitario: costoUnitario,
                subtotal: subtotal,
                costoAnterior: costoAnterior,
                costoResultante: costoResultante,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LineasCompraTable, LineaCompra>(table),
                  $$LineasCompraTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({compraId = false, productoId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (compraId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.compraId,
                        referencedTable: $$LineasCompraTableReferences
                            ._compraIdTable(db),
                        referencedColumn: $$LineasCompraTableReferences
                            ._compraIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (productoId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.productoId,
                        referencedTable: $$LineasCompraTableReferences
                            ._productoIdTable(db),
                        referencedColumn: $$LineasCompraTableReferences
                            ._productoIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$LineasCompraTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LineasCompraTable,
      LineaCompra,
      $$LineasCompraTableFilterComposer,
      $$LineasCompraTableOrderingComposer,
      $$LineasCompraTableAnnotationComposer,
      $$LineasCompraTableCreateCompanionBuilder,
      $$LineasCompraTableUpdateCompanionBuilder,
      (LineaCompra, $$LineasCompraTableReferences),
      LineaCompra,
      PrefetchHooks Function({bool compraId, bool productoId})
    >;
typedef $$PagosCompraTableCreateCompanionBuilder =
    PagosCompraCompanion Function({
      Value<String> id,
      Value<DateTime> creadoEn,
      Value<DateTime> actualizadoEn,
      Value<DateTime?> eliminadoEn,
      Value<bool> pendienteSync,
      required String compraId,
      required int valor,
      Value<DateTime> fecha,
      Value<String?> usuarioId,
      Value<String?> nota,
      Value<int> rowid,
    });
typedef $$PagosCompraTableUpdateCompanionBuilder =
    PagosCompraCompanion Function({
      Value<String> id,
      Value<DateTime> creadoEn,
      Value<DateTime> actualizadoEn,
      Value<DateTime?> eliminadoEn,
      Value<bool> pendienteSync,
      Value<String> compraId,
      Value<int> valor,
      Value<DateTime> fecha,
      Value<String?> usuarioId,
      Value<String?> nota,
      Value<int> rowid,
    });

final class $$PagosCompraTableReferences
    extends BaseReferences<_$AppDatabase, $PagosCompraTable, PagoCompra> {
  $$PagosCompraTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ComprasTable _compraIdTable(_$AppDatabase db) =>
      db.compras.createAlias('pagos_compra__compra_id__compras__id');

  $$ComprasTableProcessedTableManager get compraId {
    final $_column = $_itemColumn<String>('compra_id')!;

    final manager = $$ComprasTableTableManager(
      $_db,
      $_db.compras,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_compraIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PagosCompraTableFilterComposer
    extends Composer<_$AppDatabase, $PagosCompraTable> {
  $$PagosCompraTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get eliminadoEn => $composableBuilder(
    column: $table.eliminadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pendienteSync => $composableBuilder(
    column: $table.pendienteSync,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get usuarioId => $composableBuilder(
    column: $table.usuarioId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnFilters(column),
  );

  $$ComprasTableFilterComposer get compraId {
    final $$ComprasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.compraId,
      referencedTable: $db.compras,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComprasTableFilterComposer(
            $db: $db,
            $table: $db.compras,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PagosCompraTableOrderingComposer
    extends Composer<_$AppDatabase, $PagosCompraTable> {
  $$PagosCompraTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get eliminadoEn => $composableBuilder(
    column: $table.eliminadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pendienteSync => $composableBuilder(
    column: $table.pendienteSync,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get usuarioId => $composableBuilder(
    column: $table.usuarioId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnOrderings(column),
  );

  $$ComprasTableOrderingComposer get compraId {
    final $$ComprasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.compraId,
      referencedTable: $db.compras,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComprasTableOrderingComposer(
            $db: $db,
            $table: $db.compras,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PagosCompraTableAnnotationComposer
    extends Composer<_$AppDatabase, $PagosCompraTable> {
  $$PagosCompraTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get eliminadoEn => $composableBuilder(
    column: $table.eliminadoEn,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get pendienteSync => $composableBuilder(
    column: $table.pendienteSync,
    builder: (column) => column,
  );

  GeneratedColumn<int> get valor =>
      $composableBuilder(column: $table.valor, builder: (column) => column);

  GeneratedColumn<DateTime> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  GeneratedColumn<String> get usuarioId =>
      $composableBuilder(column: $table.usuarioId, builder: (column) => column);

  GeneratedColumn<String> get nota =>
      $composableBuilder(column: $table.nota, builder: (column) => column);

  $$ComprasTableAnnotationComposer get compraId {
    final $$ComprasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.compraId,
      referencedTable: $db.compras,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComprasTableAnnotationComposer(
            $db: $db,
            $table: $db.compras,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PagosCompraTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PagosCompraTable,
          PagoCompra,
          $$PagosCompraTableFilterComposer,
          $$PagosCompraTableOrderingComposer,
          $$PagosCompraTableAnnotationComposer,
          $$PagosCompraTableCreateCompanionBuilder,
          $$PagosCompraTableUpdateCompanionBuilder,
          (PagoCompra, $$PagosCompraTableReferences),
          PagoCompra,
          PrefetchHooks Function({bool compraId})
        > {
  $$PagosCompraTableTableManager(_$AppDatabase db, $PagosCompraTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PagosCompraTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PagosCompraTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PagosCompraTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
                Value<DateTime> actualizadoEn = const Value.absent(),
                Value<DateTime?> eliminadoEn = const Value.absent(),
                Value<bool> pendienteSync = const Value.absent(),
                Value<String> compraId = const Value.absent(),
                Value<int> valor = const Value.absent(),
                Value<DateTime> fecha = const Value.absent(),
                Value<String?> usuarioId = const Value.absent(),
                Value<String?> nota = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PagosCompraCompanion(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                pendienteSync: pendienteSync,
                compraId: compraId,
                valor: valor,
                fecha: fecha,
                usuarioId: usuarioId,
                nota: nota,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
                Value<DateTime> actualizadoEn = const Value.absent(),
                Value<DateTime?> eliminadoEn = const Value.absent(),
                Value<bool> pendienteSync = const Value.absent(),
                required String compraId,
                required int valor,
                Value<DateTime> fecha = const Value.absent(),
                Value<String?> usuarioId = const Value.absent(),
                Value<String?> nota = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PagosCompraCompanion.insert(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                pendienteSync: pendienteSync,
                compraId: compraId,
                valor: valor,
                fecha: fecha,
                usuarioId: usuarioId,
                nota: nota,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PagosCompraTable, PagoCompra>(table),
                  $$PagosCompraTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({compraId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (compraId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.compraId,
                        referencedTable: $$PagosCompraTableReferences
                            ._compraIdTable(db),
                        referencedColumn: $$PagosCompraTableReferences
                            ._compraIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PagosCompraTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PagosCompraTable,
      PagoCompra,
      $$PagosCompraTableFilterComposer,
      $$PagosCompraTableOrderingComposer,
      $$PagosCompraTableAnnotationComposer,
      $$PagosCompraTableCreateCompanionBuilder,
      $$PagosCompraTableUpdateCompanionBuilder,
      (PagoCompra, $$PagosCompraTableReferences),
      PagoCompra,
      PrefetchHooks Function({bool compraId})
    >;
typedef $$SalidasTableCreateCompanionBuilder = SalidasCompanion Function({
  Value<String> id,
  Value<DateTime> creadoEn,
  Value<DateTime> actualizadoEn,
  Value<DateTime?> eliminadoEn,
  Value<bool> pendienteSync,
  required String tipo,
  required String motivo,
  Value<String?> responsable,
  Value<DateTime> fecha,
  required DateTime jornada,
  Value<String?> usuarioId,
  required int unidades,
  required int valorCosto,
  required int valorVenta,
  Value<bool> anulada,
  Value<String?> motivoAnulacion,
  Value<String?> anuladaPor,
  Value<DateTime?> anuladaEn,
  Value<int> rowid,
});
typedef $$SalidasTableUpdateCompanionBuilder = SalidasCompanion Function({
  Value<String> id,
  Value<DateTime> creadoEn,
  Value<DateTime> actualizadoEn,
  Value<DateTime?> eliminadoEn,
  Value<bool> pendienteSync,
  Value<String> tipo,
  Value<String> motivo,
  Value<String?> responsable,
  Value<DateTime> fecha,
  Value<DateTime> jornada,
  Value<String?> usuarioId,
  Value<int> unidades,
  Value<int> valorCosto,
  Value<int> valorVenta,
  Value<bool> anulada,
  Value<String?> motivoAnulacion,
  Value<String?> anuladaPor,
  Value<DateTime?> anuladaEn,
  Value<int> rowid,
});

class $$SalidasTableFilterComposer
    extends Composer<_$AppDatabase, $SalidasTable> {
  $$SalidasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get eliminadoEn => $composableBuilder(
    column: $table.eliminadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pendienteSync => $composableBuilder(
    column: $table.pendienteSync,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get motivo => $composableBuilder(
    column: $table.motivo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get responsable => $composableBuilder(
    column: $table.responsable,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get jornada => $composableBuilder(
    column: $table.jornada,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get usuarioId => $composableBuilder(
    column: $table.usuarioId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unidades => $composableBuilder(
    column: $table.unidades,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get valorCosto => $composableBuilder(
    column: $table.valorCosto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get valorVenta => $composableBuilder(
    column: $table.valorVenta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get anulada => $composableBuilder(
    column: $table.anulada,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get motivoAnulacion => $composableBuilder(
    column: $table.motivoAnulacion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get anuladaPor => $composableBuilder(
    column: $table.anuladaPor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get anuladaEn => $composableBuilder(
    column: $table.anuladaEn,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SalidasTableOrderingComposer
    extends Composer<_$AppDatabase, $SalidasTable> {
  $$SalidasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get eliminadoEn => $composableBuilder(
    column: $table.eliminadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pendienteSync => $composableBuilder(
    column: $table.pendienteSync,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get motivo => $composableBuilder(
    column: $table.motivo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get responsable => $composableBuilder(
    column: $table.responsable,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get jornada => $composableBuilder(
    column: $table.jornada,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get usuarioId => $composableBuilder(
    column: $table.usuarioId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unidades => $composableBuilder(
    column: $table.unidades,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get valorCosto => $composableBuilder(
    column: $table.valorCosto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get valorVenta => $composableBuilder(
    column: $table.valorVenta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get anulada => $composableBuilder(
    column: $table.anulada,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get motivoAnulacion => $composableBuilder(
    column: $table.motivoAnulacion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get anuladaPor => $composableBuilder(
    column: $table.anuladaPor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get anuladaEn => $composableBuilder(
    column: $table.anuladaEn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SalidasTableAnnotationComposer
    extends Composer<_$AppDatabase, $SalidasTable> {
  $$SalidasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get eliminadoEn => $composableBuilder(
    column: $table.eliminadoEn,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get pendienteSync => $composableBuilder(
    column: $table.pendienteSync,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<String> get motivo =>
      $composableBuilder(column: $table.motivo, builder: (column) => column);

  GeneratedColumn<String> get responsable => $composableBuilder(
    column: $table.responsable,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  GeneratedColumn<DateTime> get jornada =>
      $composableBuilder(column: $table.jornada, builder: (column) => column);

  GeneratedColumn<String> get usuarioId =>
      $composableBuilder(column: $table.usuarioId, builder: (column) => column);

  GeneratedColumn<int> get unidades =>
      $composableBuilder(column: $table.unidades, builder: (column) => column);

  GeneratedColumn<int> get valorCosto => $composableBuilder(
    column: $table.valorCosto,
    builder: (column) => column,
  );

  GeneratedColumn<int> get valorVenta => $composableBuilder(
    column: $table.valorVenta,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get anulada =>
      $composableBuilder(column: $table.anulada, builder: (column) => column);

  GeneratedColumn<String> get motivoAnulacion => $composableBuilder(
    column: $table.motivoAnulacion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get anuladaPor => $composableBuilder(
    column: $table.anuladaPor,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get anuladaEn =>
      $composableBuilder(column: $table.anuladaEn, builder: (column) => column);
}

class $$SalidasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SalidasTable,
          Salida,
          $$SalidasTableFilterComposer,
          $$SalidasTableOrderingComposer,
          $$SalidasTableAnnotationComposer,
          $$SalidasTableCreateCompanionBuilder,
          $$SalidasTableUpdateCompanionBuilder,
          (Salida, BaseReferences<_$AppDatabase, $SalidasTable, Salida>),
          Salida,
          PrefetchHooks Function()
        > {
  $$SalidasTableTableManager(_$AppDatabase db, $SalidasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SalidasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SalidasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SalidasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
                Value<DateTime> actualizadoEn = const Value.absent(),
                Value<DateTime?> eliminadoEn = const Value.absent(),
                Value<bool> pendienteSync = const Value.absent(),
                Value<String> tipo = const Value.absent(),
                Value<String> motivo = const Value.absent(),
                Value<String?> responsable = const Value.absent(),
                Value<DateTime> fecha = const Value.absent(),
                Value<DateTime> jornada = const Value.absent(),
                Value<String?> usuarioId = const Value.absent(),
                Value<int> unidades = const Value.absent(),
                Value<int> valorCosto = const Value.absent(),
                Value<int> valorVenta = const Value.absent(),
                Value<bool> anulada = const Value.absent(),
                Value<String?> motivoAnulacion = const Value.absent(),
                Value<String?> anuladaPor = const Value.absent(),
                Value<DateTime?> anuladaEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SalidasCompanion(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                pendienteSync: pendienteSync,
                tipo: tipo,
                motivo: motivo,
                responsable: responsable,
                fecha: fecha,
                jornada: jornada,
                usuarioId: usuarioId,
                unidades: unidades,
                valorCosto: valorCosto,
                valorVenta: valorVenta,
                anulada: anulada,
                motivoAnulacion: motivoAnulacion,
                anuladaPor: anuladaPor,
                anuladaEn: anuladaEn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
                Value<DateTime> actualizadoEn = const Value.absent(),
                Value<DateTime?> eliminadoEn = const Value.absent(),
                Value<bool> pendienteSync = const Value.absent(),
                required String tipo,
                required String motivo,
                Value<String?> responsable = const Value.absent(),
                Value<DateTime> fecha = const Value.absent(),
                required DateTime jornada,
                Value<String?> usuarioId = const Value.absent(),
                required int unidades,
                required int valorCosto,
                required int valorVenta,
                Value<bool> anulada = const Value.absent(),
                Value<String?> motivoAnulacion = const Value.absent(),
                Value<String?> anuladaPor = const Value.absent(),
                Value<DateTime?> anuladaEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SalidasCompanion.insert(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                pendienteSync: pendienteSync,
                tipo: tipo,
                motivo: motivo,
                responsable: responsable,
                fecha: fecha,
                jornada: jornada,
                usuarioId: usuarioId,
                unidades: unidades,
                valorCosto: valorCosto,
                valorVenta: valorVenta,
                anulada: anulada,
                motivoAnulacion: motivoAnulacion,
                anuladaPor: anuladaPor,
                anuladaEn: anuladaEn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SalidasTable, Salida>(table),
                  BaseReferences<_$AppDatabase, $SalidasTable, Salida>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SalidasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SalidasTable,
      Salida,
      $$SalidasTableFilterComposer,
      $$SalidasTableOrderingComposer,
      $$SalidasTableAnnotationComposer,
      $$SalidasTableCreateCompanionBuilder,
      $$SalidasTableUpdateCompanionBuilder,
      (Salida, BaseReferences<_$AppDatabase, $SalidasTable, Salida>),
      Salida,
      PrefetchHooks Function()
    >;
typedef $$CierresTableCreateCompanionBuilder = CierresCompanion Function({
  Value<String> id,
  Value<DateTime> creadoEn,
  Value<DateTime> actualizadoEn,
  Value<DateTime?> eliminadoEn,
  Value<bool> pendienteSync,
  required DateTime jornada,
  Value<DateTime> fecha,
  Value<String?> usuarioId,
  required int unidadesVendidas,
  required int ventasEsperadas,
  required int costoVendido,
  required int recaudado,
  required int diferencia,
  Value<String?> nota,
  Value<bool> anulado,
  Value<String?> motivoAnulacion,
  Value<String?> anuladoPor,
  Value<DateTime?> anuladoEn,
  Value<int> rowid,
});
typedef $$CierresTableUpdateCompanionBuilder = CierresCompanion Function({
  Value<String> id,
  Value<DateTime> creadoEn,
  Value<DateTime> actualizadoEn,
  Value<DateTime?> eliminadoEn,
  Value<bool> pendienteSync,
  Value<DateTime> jornada,
  Value<DateTime> fecha,
  Value<String?> usuarioId,
  Value<int> unidadesVendidas,
  Value<int> ventasEsperadas,
  Value<int> costoVendido,
  Value<int> recaudado,
  Value<int> diferencia,
  Value<String?> nota,
  Value<bool> anulado,
  Value<String?> motivoAnulacion,
  Value<String?> anuladoPor,
  Value<DateTime?> anuladoEn,
  Value<int> rowid,
});

final class $$CierresTableReferences
    extends BaseReferences<_$AppDatabase, $CierresTable, Cierre> {
  $$CierresTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$LineasCierreTable, List<LineaCierre>>
  _lineasCierreRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.lineasCierre,
    aliasName: 'cierres__id__lineas_cierre__cierre_id',
  );

  $$LineasCierreTableProcessedTableManager get lineasCierreRefs {
    final manager = $$LineasCierreTableTableManager(
      $_db,
      $_db.lineasCierre,
    ).filter((f) => f.cierreId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_lineasCierreRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RecaudosCierreTable, List<RecaudoCierre>>
  _recaudosCierreRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.recaudosCierre,
    aliasName: 'cierres__id__recaudos_cierre__cierre_id',
  );

  $$RecaudosCierreTableProcessedTableManager get recaudosCierreRefs {
    final manager = $$RecaudosCierreTableTableManager(
      $_db,
      $_db.recaudosCierre,
    ).filter((f) => f.cierreId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_recaudosCierreRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CierresTableFilterComposer
    extends Composer<_$AppDatabase, $CierresTable> {
  $$CierresTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get eliminadoEn => $composableBuilder(
    column: $table.eliminadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pendienteSync => $composableBuilder(
    column: $table.pendienteSync,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get jornada => $composableBuilder(
    column: $table.jornada,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get usuarioId => $composableBuilder(
    column: $table.usuarioId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unidadesVendidas => $composableBuilder(
    column: $table.unidadesVendidas,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ventasEsperadas => $composableBuilder(
    column: $table.ventasEsperadas,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get costoVendido => $composableBuilder(
    column: $table.costoVendido,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recaudado => $composableBuilder(
    column: $table.recaudado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get diferencia => $composableBuilder(
    column: $table.diferencia,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get anulado => $composableBuilder(
    column: $table.anulado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get motivoAnulacion => $composableBuilder(
    column: $table.motivoAnulacion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get anuladoPor => $composableBuilder(
    column: $table.anuladoPor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get anuladoEn => $composableBuilder(
    column: $table.anuladoEn,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> lineasCierreRefs(
    Expression<bool> Function($$LineasCierreTableFilterComposer f) f,
  ) {
    final $$LineasCierreTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lineasCierre,
      getReferencedColumn: (t) => t.cierreId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LineasCierreTableFilterComposer(
            $db: $db,
            $table: $db.lineasCierre,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> recaudosCierreRefs(
    Expression<bool> Function($$RecaudosCierreTableFilterComposer f) f,
  ) {
    final $$RecaudosCierreTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recaudosCierre,
      getReferencedColumn: (t) => t.cierreId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecaudosCierreTableFilterComposer(
            $db: $db,
            $table: $db.recaudosCierre,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CierresTableOrderingComposer
    extends Composer<_$AppDatabase, $CierresTable> {
  $$CierresTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get eliminadoEn => $composableBuilder(
    column: $table.eliminadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pendienteSync => $composableBuilder(
    column: $table.pendienteSync,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get jornada => $composableBuilder(
    column: $table.jornada,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get usuarioId => $composableBuilder(
    column: $table.usuarioId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unidadesVendidas => $composableBuilder(
    column: $table.unidadesVendidas,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ventasEsperadas => $composableBuilder(
    column: $table.ventasEsperadas,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get costoVendido => $composableBuilder(
    column: $table.costoVendido,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recaudado => $composableBuilder(
    column: $table.recaudado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get diferencia => $composableBuilder(
    column: $table.diferencia,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get anulado => $composableBuilder(
    column: $table.anulado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get motivoAnulacion => $composableBuilder(
    column: $table.motivoAnulacion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get anuladoPor => $composableBuilder(
    column: $table.anuladoPor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get anuladoEn => $composableBuilder(
    column: $table.anuladoEn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CierresTableAnnotationComposer
    extends Composer<_$AppDatabase, $CierresTable> {
  $$CierresTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get eliminadoEn => $composableBuilder(
    column: $table.eliminadoEn,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get pendienteSync => $composableBuilder(
    column: $table.pendienteSync,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get jornada =>
      $composableBuilder(column: $table.jornada, builder: (column) => column);

  GeneratedColumn<DateTime> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  GeneratedColumn<String> get usuarioId =>
      $composableBuilder(column: $table.usuarioId, builder: (column) => column);

  GeneratedColumn<int> get unidadesVendidas => $composableBuilder(
    column: $table.unidadesVendidas,
    builder: (column) => column,
  );

  GeneratedColumn<int> get ventasEsperadas => $composableBuilder(
    column: $table.ventasEsperadas,
    builder: (column) => column,
  );

  GeneratedColumn<int> get costoVendido => $composableBuilder(
    column: $table.costoVendido,
    builder: (column) => column,
  );

  GeneratedColumn<int> get recaudado =>
      $composableBuilder(column: $table.recaudado, builder: (column) => column);

  GeneratedColumn<int> get diferencia => $composableBuilder(
    column: $table.diferencia,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nota =>
      $composableBuilder(column: $table.nota, builder: (column) => column);

  GeneratedColumn<bool> get anulado =>
      $composableBuilder(column: $table.anulado, builder: (column) => column);

  GeneratedColumn<String> get motivoAnulacion => $composableBuilder(
    column: $table.motivoAnulacion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get anuladoPor => $composableBuilder(
    column: $table.anuladoPor,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get anuladoEn =>
      $composableBuilder(column: $table.anuladoEn, builder: (column) => column);

  Expression<T> lineasCierreRefs<T extends Object>(
    Expression<T> Function($$LineasCierreTableAnnotationComposer a) f,
  ) {
    final $$LineasCierreTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lineasCierre,
      getReferencedColumn: (t) => t.cierreId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LineasCierreTableAnnotationComposer(
            $db: $db,
            $table: $db.lineasCierre,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> recaudosCierreRefs<T extends Object>(
    Expression<T> Function($$RecaudosCierreTableAnnotationComposer a) f,
  ) {
    final $$RecaudosCierreTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recaudosCierre,
      getReferencedColumn: (t) => t.cierreId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecaudosCierreTableAnnotationComposer(
            $db: $db,
            $table: $db.recaudosCierre,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CierresTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CierresTable,
          Cierre,
          $$CierresTableFilterComposer,
          $$CierresTableOrderingComposer,
          $$CierresTableAnnotationComposer,
          $$CierresTableCreateCompanionBuilder,
          $$CierresTableUpdateCompanionBuilder,
          (Cierre, $$CierresTableReferences),
          Cierre,
          PrefetchHooks Function({
            bool lineasCierreRefs,
            bool recaudosCierreRefs,
          })
        > {
  $$CierresTableTableManager(_$AppDatabase db, $CierresTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CierresTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CierresTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CierresTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
                Value<DateTime> actualizadoEn = const Value.absent(),
                Value<DateTime?> eliminadoEn = const Value.absent(),
                Value<bool> pendienteSync = const Value.absent(),
                Value<DateTime> jornada = const Value.absent(),
                Value<DateTime> fecha = const Value.absent(),
                Value<String?> usuarioId = const Value.absent(),
                Value<int> unidadesVendidas = const Value.absent(),
                Value<int> ventasEsperadas = const Value.absent(),
                Value<int> costoVendido = const Value.absent(),
                Value<int> recaudado = const Value.absent(),
                Value<int> diferencia = const Value.absent(),
                Value<String?> nota = const Value.absent(),
                Value<bool> anulado = const Value.absent(),
                Value<String?> motivoAnulacion = const Value.absent(),
                Value<String?> anuladoPor = const Value.absent(),
                Value<DateTime?> anuladoEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CierresCompanion(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                pendienteSync: pendienteSync,
                jornada: jornada,
                fecha: fecha,
                usuarioId: usuarioId,
                unidadesVendidas: unidadesVendidas,
                ventasEsperadas: ventasEsperadas,
                costoVendido: costoVendido,
                recaudado: recaudado,
                diferencia: diferencia,
                nota: nota,
                anulado: anulado,
                motivoAnulacion: motivoAnulacion,
                anuladoPor: anuladoPor,
                anuladoEn: anuladoEn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
                Value<DateTime> actualizadoEn = const Value.absent(),
                Value<DateTime?> eliminadoEn = const Value.absent(),
                Value<bool> pendienteSync = const Value.absent(),
                required DateTime jornada,
                Value<DateTime> fecha = const Value.absent(),
                Value<String?> usuarioId = const Value.absent(),
                required int unidadesVendidas,
                required int ventasEsperadas,
                required int costoVendido,
                required int recaudado,
                required int diferencia,
                Value<String?> nota = const Value.absent(),
                Value<bool> anulado = const Value.absent(),
                Value<String?> motivoAnulacion = const Value.absent(),
                Value<String?> anuladoPor = const Value.absent(),
                Value<DateTime?> anuladoEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CierresCompanion.insert(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                pendienteSync: pendienteSync,
                jornada: jornada,
                fecha: fecha,
                usuarioId: usuarioId,
                unidadesVendidas: unidadesVendidas,
                ventasEsperadas: ventasEsperadas,
                costoVendido: costoVendido,
                recaudado: recaudado,
                diferencia: diferencia,
                nota: nota,
                anulado: anulado,
                motivoAnulacion: motivoAnulacion,
                anuladoPor: anuladoPor,
                anuladoEn: anuladoEn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CierresTable, Cierre>(table),
                  $$CierresTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({lineasCierreRefs = false, recaudosCierreRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (lineasCierreRefs) db.lineasCierre,
                    if (recaudosCierreRefs) db.recaudosCierre,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (lineasCierreRefs)
                        await $_getPrefetchedDataByColumns<
                          Cierre,
                          $CierresTable,
                          LineaCierre,
                          $LineasCierreTable
                        >(
                          currentTable: table,
                          referencedTable: $$CierresTableReferences
                              ._lineasCierreRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CierresTableReferences(
                                db,
                                table,
                                p0,
                              ).lineasCierreRefs,
                          currentColumn: 'id',
                          referencedColumn: 'cierre_id',
                          typedResults: items,
                        ),
                      if (recaudosCierreRefs)
                        await $_getPrefetchedDataByColumns<
                          Cierre,
                          $CierresTable,
                          RecaudoCierre,
                          $RecaudosCierreTable
                        >(
                          currentTable: table,
                          referencedTable: $$CierresTableReferences
                              ._recaudosCierreRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CierresTableReferences(
                                db,
                                table,
                                p0,
                              ).recaudosCierreRefs,
                          currentColumn: 'id',
                          referencedColumn: 'cierre_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CierresTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CierresTable,
      Cierre,
      $$CierresTableFilterComposer,
      $$CierresTableOrderingComposer,
      $$CierresTableAnnotationComposer,
      $$CierresTableCreateCompanionBuilder,
      $$CierresTableUpdateCompanionBuilder,
      (Cierre, $$CierresTableReferences),
      Cierre,
      PrefetchHooks Function({bool lineasCierreRefs, bool recaudosCierreRefs})
    >;
typedef $$LineasCierreTableCreateCompanionBuilder =
    LineasCierreCompanion Function({
      Value<String> id,
      Value<DateTime> creadoEn,
      Value<DateTime> actualizadoEn,
      Value<DateTime?> eliminadoEn,
      Value<bool> pendienteSync,
      required String cierreId,
      required String productoId,
      required int stockInicial,
      required int entradas,
      required int salidas,
      required int ajustes,
      required int stockSistema,
      required int contado,
      required int vendido,
      required int sobrante,
      required int precioVenta,
      required int costoUnitario,
      Value<int> rowid,
    });
typedef $$LineasCierreTableUpdateCompanionBuilder =
    LineasCierreCompanion Function({
      Value<String> id,
      Value<DateTime> creadoEn,
      Value<DateTime> actualizadoEn,
      Value<DateTime?> eliminadoEn,
      Value<bool> pendienteSync,
      Value<String> cierreId,
      Value<String> productoId,
      Value<int> stockInicial,
      Value<int> entradas,
      Value<int> salidas,
      Value<int> ajustes,
      Value<int> stockSistema,
      Value<int> contado,
      Value<int> vendido,
      Value<int> sobrante,
      Value<int> precioVenta,
      Value<int> costoUnitario,
      Value<int> rowid,
    });

final class $$LineasCierreTableReferences
    extends BaseReferences<_$AppDatabase, $LineasCierreTable, LineaCierre> {
  $$LineasCierreTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CierresTable _cierreIdTable(_$AppDatabase db) =>
      db.cierres.createAlias('lineas_cierre__cierre_id__cierres__id');

  $$CierresTableProcessedTableManager get cierreId {
    final $_column = $_itemColumn<String>('cierre_id')!;

    final manager = $$CierresTableTableManager(
      $_db,
      $_db.cierres,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cierreIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ProductosTable _productoIdTable(_$AppDatabase db) =>
      db.productos.createAlias('lineas_cierre__producto_id__productos__id');

  $$ProductosTableProcessedTableManager get productoId {
    final $_column = $_itemColumn<String>('producto_id')!;

    final manager = $$ProductosTableTableManager(
      $_db,
      $_db.productos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LineasCierreTableFilterComposer
    extends Composer<_$AppDatabase, $LineasCierreTable> {
  $$LineasCierreTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get eliminadoEn => $composableBuilder(
    column: $table.eliminadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pendienteSync => $composableBuilder(
    column: $table.pendienteSync,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stockInicial => $composableBuilder(
    column: $table.stockInicial,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get entradas => $composableBuilder(
    column: $table.entradas,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get salidas => $composableBuilder(
    column: $table.salidas,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ajustes => $composableBuilder(
    column: $table.ajustes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stockSistema => $composableBuilder(
    column: $table.stockSistema,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get contado => $composableBuilder(
    column: $table.contado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get vendido => $composableBuilder(
    column: $table.vendido,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sobrante => $composableBuilder(
    column: $table.sobrante,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get precioVenta => $composableBuilder(
    column: $table.precioVenta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get costoUnitario => $composableBuilder(
    column: $table.costoUnitario,
    builder: (column) => ColumnFilters(column),
  );

  $$CierresTableFilterComposer get cierreId {
    final $$CierresTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cierreId,
      referencedTable: $db.cierres,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CierresTableFilterComposer(
            $db: $db,
            $table: $db.cierres,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductosTableFilterComposer get productoId {
    final $$ProductosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productoId,
      referencedTable: $db.productos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductosTableFilterComposer(
            $db: $db,
            $table: $db.productos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LineasCierreTableOrderingComposer
    extends Composer<_$AppDatabase, $LineasCierreTable> {
  $$LineasCierreTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get eliminadoEn => $composableBuilder(
    column: $table.eliminadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pendienteSync => $composableBuilder(
    column: $table.pendienteSync,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stockInicial => $composableBuilder(
    column: $table.stockInicial,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get entradas => $composableBuilder(
    column: $table.entradas,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get salidas => $composableBuilder(
    column: $table.salidas,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ajustes => $composableBuilder(
    column: $table.ajustes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stockSistema => $composableBuilder(
    column: $table.stockSistema,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get contado => $composableBuilder(
    column: $table.contado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get vendido => $composableBuilder(
    column: $table.vendido,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sobrante => $composableBuilder(
    column: $table.sobrante,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get precioVenta => $composableBuilder(
    column: $table.precioVenta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get costoUnitario => $composableBuilder(
    column: $table.costoUnitario,
    builder: (column) => ColumnOrderings(column),
  );

  $$CierresTableOrderingComposer get cierreId {
    final $$CierresTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cierreId,
      referencedTable: $db.cierres,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CierresTableOrderingComposer(
            $db: $db,
            $table: $db.cierres,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductosTableOrderingComposer get productoId {
    final $$ProductosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productoId,
      referencedTable: $db.productos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductosTableOrderingComposer(
            $db: $db,
            $table: $db.productos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LineasCierreTableAnnotationComposer
    extends Composer<_$AppDatabase, $LineasCierreTable> {
  $$LineasCierreTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get eliminadoEn => $composableBuilder(
    column: $table.eliminadoEn,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get pendienteSync => $composableBuilder(
    column: $table.pendienteSync,
    builder: (column) => column,
  );

  GeneratedColumn<int> get stockInicial => $composableBuilder(
    column: $table.stockInicial,
    builder: (column) => column,
  );

  GeneratedColumn<int> get entradas =>
      $composableBuilder(column: $table.entradas, builder: (column) => column);

  GeneratedColumn<int> get salidas =>
      $composableBuilder(column: $table.salidas, builder: (column) => column);

  GeneratedColumn<int> get ajustes =>
      $composableBuilder(column: $table.ajustes, builder: (column) => column);

  GeneratedColumn<int> get stockSistema => $composableBuilder(
    column: $table.stockSistema,
    builder: (column) => column,
  );

  GeneratedColumn<int> get contado =>
      $composableBuilder(column: $table.contado, builder: (column) => column);

  GeneratedColumn<int> get vendido =>
      $composableBuilder(column: $table.vendido, builder: (column) => column);

  GeneratedColumn<int> get sobrante =>
      $composableBuilder(column: $table.sobrante, builder: (column) => column);

  GeneratedColumn<int> get precioVenta => $composableBuilder(
    column: $table.precioVenta,
    builder: (column) => column,
  );

  GeneratedColumn<int> get costoUnitario => $composableBuilder(
    column: $table.costoUnitario,
    builder: (column) => column,
  );

  $$CierresTableAnnotationComposer get cierreId {
    final $$CierresTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cierreId,
      referencedTable: $db.cierres,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CierresTableAnnotationComposer(
            $db: $db,
            $table: $db.cierres,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductosTableAnnotationComposer get productoId {
    final $$ProductosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productoId,
      referencedTable: $db.productos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductosTableAnnotationComposer(
            $db: $db,
            $table: $db.productos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LineasCierreTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LineasCierreTable,
          LineaCierre,
          $$LineasCierreTableFilterComposer,
          $$LineasCierreTableOrderingComposer,
          $$LineasCierreTableAnnotationComposer,
          $$LineasCierreTableCreateCompanionBuilder,
          $$LineasCierreTableUpdateCompanionBuilder,
          (LineaCierre, $$LineasCierreTableReferences),
          LineaCierre,
          PrefetchHooks Function({bool cierreId, bool productoId})
        > {
  $$LineasCierreTableTableManager(_$AppDatabase db, $LineasCierreTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LineasCierreTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LineasCierreTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LineasCierreTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
                Value<DateTime> actualizadoEn = const Value.absent(),
                Value<DateTime?> eliminadoEn = const Value.absent(),
                Value<bool> pendienteSync = const Value.absent(),
                Value<String> cierreId = const Value.absent(),
                Value<String> productoId = const Value.absent(),
                Value<int> stockInicial = const Value.absent(),
                Value<int> entradas = const Value.absent(),
                Value<int> salidas = const Value.absent(),
                Value<int> ajustes = const Value.absent(),
                Value<int> stockSistema = const Value.absent(),
                Value<int> contado = const Value.absent(),
                Value<int> vendido = const Value.absent(),
                Value<int> sobrante = const Value.absent(),
                Value<int> precioVenta = const Value.absent(),
                Value<int> costoUnitario = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LineasCierreCompanion(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                pendienteSync: pendienteSync,
                cierreId: cierreId,
                productoId: productoId,
                stockInicial: stockInicial,
                entradas: entradas,
                salidas: salidas,
                ajustes: ajustes,
                stockSistema: stockSistema,
                contado: contado,
                vendido: vendido,
                sobrante: sobrante,
                precioVenta: precioVenta,
                costoUnitario: costoUnitario,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
                Value<DateTime> actualizadoEn = const Value.absent(),
                Value<DateTime?> eliminadoEn = const Value.absent(),
                Value<bool> pendienteSync = const Value.absent(),
                required String cierreId,
                required String productoId,
                required int stockInicial,
                required int entradas,
                required int salidas,
                required int ajustes,
                required int stockSistema,
                required int contado,
                required int vendido,
                required int sobrante,
                required int precioVenta,
                required int costoUnitario,
                Value<int> rowid = const Value.absent(),
              }) => LineasCierreCompanion.insert(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                pendienteSync: pendienteSync,
                cierreId: cierreId,
                productoId: productoId,
                stockInicial: stockInicial,
                entradas: entradas,
                salidas: salidas,
                ajustes: ajustes,
                stockSistema: stockSistema,
                contado: contado,
                vendido: vendido,
                sobrante: sobrante,
                precioVenta: precioVenta,
                costoUnitario: costoUnitario,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LineasCierreTable, LineaCierre>(table),
                  $$LineasCierreTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({cierreId = false, productoId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (cierreId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.cierreId,
                        referencedTable: $$LineasCierreTableReferences
                            ._cierreIdTable(db),
                        referencedColumn: $$LineasCierreTableReferences
                            ._cierreIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (productoId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.productoId,
                        referencedTable: $$LineasCierreTableReferences
                            ._productoIdTable(db),
                        referencedColumn: $$LineasCierreTableReferences
                            ._productoIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$LineasCierreTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LineasCierreTable,
      LineaCierre,
      $$LineasCierreTableFilterComposer,
      $$LineasCierreTableOrderingComposer,
      $$LineasCierreTableAnnotationComposer,
      $$LineasCierreTableCreateCompanionBuilder,
      $$LineasCierreTableUpdateCompanionBuilder,
      (LineaCierre, $$LineasCierreTableReferences),
      LineaCierre,
      PrefetchHooks Function({bool cierreId, bool productoId})
    >;
typedef $$RecaudosCierreTableCreateCompanionBuilder =
    RecaudosCierreCompanion Function({
      Value<String> id,
      Value<DateTime> creadoEn,
      Value<DateTime> actualizadoEn,
      Value<DateTime?> eliminadoEn,
      Value<bool> pendienteSync,
      required String cierreId,
      required String metodoPagoId,
      required String nombreMetodo,
      required int valor,
      Value<int> rowid,
    });
typedef $$RecaudosCierreTableUpdateCompanionBuilder =
    RecaudosCierreCompanion Function({
      Value<String> id,
      Value<DateTime> creadoEn,
      Value<DateTime> actualizadoEn,
      Value<DateTime?> eliminadoEn,
      Value<bool> pendienteSync,
      Value<String> cierreId,
      Value<String> metodoPagoId,
      Value<String> nombreMetodo,
      Value<int> valor,
      Value<int> rowid,
    });

final class $$RecaudosCierreTableReferences
    extends BaseReferences<_$AppDatabase, $RecaudosCierreTable, RecaudoCierre> {
  $$RecaudosCierreTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CierresTable _cierreIdTable(_$AppDatabase db) =>
      db.cierres.createAlias('recaudos_cierre__cierre_id__cierres__id');

  $$CierresTableProcessedTableManager get cierreId {
    final $_column = $_itemColumn<String>('cierre_id')!;

    final manager = $$CierresTableTableManager(
      $_db,
      $_db.cierres,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cierreIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $MetodosPagoTable _metodoPagoIdTable(_$AppDatabase db) => db
      .metodosPago
      .createAlias('recaudos_cierre__metodo_pago_id__metodos_pago__id');

  $$MetodosPagoTableProcessedTableManager get metodoPagoId {
    final $_column = $_itemColumn<String>('metodo_pago_id')!;

    final manager = $$MetodosPagoTableTableManager(
      $_db,
      $_db.metodosPago,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_metodoPagoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RecaudosCierreTableFilterComposer
    extends Composer<_$AppDatabase, $RecaudosCierreTable> {
  $$RecaudosCierreTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get eliminadoEn => $composableBuilder(
    column: $table.eliminadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pendienteSync => $composableBuilder(
    column: $table.pendienteSync,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombreMetodo => $composableBuilder(
    column: $table.nombreMetodo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnFilters(column),
  );

  $$CierresTableFilterComposer get cierreId {
    final $$CierresTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cierreId,
      referencedTable: $db.cierres,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CierresTableFilterComposer(
            $db: $db,
            $table: $db.cierres,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MetodosPagoTableFilterComposer get metodoPagoId {
    final $$MetodosPagoTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.metodoPagoId,
      referencedTable: $db.metodosPago,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MetodosPagoTableFilterComposer(
            $db: $db,
            $table: $db.metodosPago,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecaudosCierreTableOrderingComposer
    extends Composer<_$AppDatabase, $RecaudosCierreTable> {
  $$RecaudosCierreTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get eliminadoEn => $composableBuilder(
    column: $table.eliminadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pendienteSync => $composableBuilder(
    column: $table.pendienteSync,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombreMetodo => $composableBuilder(
    column: $table.nombreMetodo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnOrderings(column),
  );

  $$CierresTableOrderingComposer get cierreId {
    final $$CierresTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cierreId,
      referencedTable: $db.cierres,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CierresTableOrderingComposer(
            $db: $db,
            $table: $db.cierres,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MetodosPagoTableOrderingComposer get metodoPagoId {
    final $$MetodosPagoTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.metodoPagoId,
      referencedTable: $db.metodosPago,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MetodosPagoTableOrderingComposer(
            $db: $db,
            $table: $db.metodosPago,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecaudosCierreTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecaudosCierreTable> {
  $$RecaudosCierreTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get eliminadoEn => $composableBuilder(
    column: $table.eliminadoEn,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get pendienteSync => $composableBuilder(
    column: $table.pendienteSync,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nombreMetodo => $composableBuilder(
    column: $table.nombreMetodo,
    builder: (column) => column,
  );

  GeneratedColumn<int> get valor =>
      $composableBuilder(column: $table.valor, builder: (column) => column);

  $$CierresTableAnnotationComposer get cierreId {
    final $$CierresTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cierreId,
      referencedTable: $db.cierres,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CierresTableAnnotationComposer(
            $db: $db,
            $table: $db.cierres,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MetodosPagoTableAnnotationComposer get metodoPagoId {
    final $$MetodosPagoTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.metodoPagoId,
      referencedTable: $db.metodosPago,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MetodosPagoTableAnnotationComposer(
            $db: $db,
            $table: $db.metodosPago,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecaudosCierreTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecaudosCierreTable,
          RecaudoCierre,
          $$RecaudosCierreTableFilterComposer,
          $$RecaudosCierreTableOrderingComposer,
          $$RecaudosCierreTableAnnotationComposer,
          $$RecaudosCierreTableCreateCompanionBuilder,
          $$RecaudosCierreTableUpdateCompanionBuilder,
          (RecaudoCierre, $$RecaudosCierreTableReferences),
          RecaudoCierre,
          PrefetchHooks Function({bool cierreId, bool metodoPagoId})
        > {
  $$RecaudosCierreTableTableManager(
    _$AppDatabase db,
    $RecaudosCierreTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecaudosCierreTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecaudosCierreTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecaudosCierreTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
                Value<DateTime> actualizadoEn = const Value.absent(),
                Value<DateTime?> eliminadoEn = const Value.absent(),
                Value<bool> pendienteSync = const Value.absent(),
                Value<String> cierreId = const Value.absent(),
                Value<String> metodoPagoId = const Value.absent(),
                Value<String> nombreMetodo = const Value.absent(),
                Value<int> valor = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecaudosCierreCompanion(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                pendienteSync: pendienteSync,
                cierreId: cierreId,
                metodoPagoId: metodoPagoId,
                nombreMetodo: nombreMetodo,
                valor: valor,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
                Value<DateTime> actualizadoEn = const Value.absent(),
                Value<DateTime?> eliminadoEn = const Value.absent(),
                Value<bool> pendienteSync = const Value.absent(),
                required String cierreId,
                required String metodoPagoId,
                required String nombreMetodo,
                required int valor,
                Value<int> rowid = const Value.absent(),
              }) => RecaudosCierreCompanion.insert(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                pendienteSync: pendienteSync,
                cierreId: cierreId,
                metodoPagoId: metodoPagoId,
                nombreMetodo: nombreMetodo,
                valor: valor,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecaudosCierreTable, RecaudoCierre>(table),
                  $$RecaudosCierreTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({cierreId = false, metodoPagoId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (cierreId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.cierreId,
                        referencedTable: $$RecaudosCierreTableReferences
                            ._cierreIdTable(db),
                        referencedColumn: $$RecaudosCierreTableReferences
                            ._cierreIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (metodoPagoId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.metodoPagoId,
                        referencedTable: $$RecaudosCierreTableReferences
                            ._metodoPagoIdTable(db),
                        referencedColumn: $$RecaudosCierreTableReferences
                            ._metodoPagoIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$RecaudosCierreTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecaudosCierreTable,
      RecaudoCierre,
      $$RecaudosCierreTableFilterComposer,
      $$RecaudosCierreTableOrderingComposer,
      $$RecaudosCierreTableAnnotationComposer,
      $$RecaudosCierreTableCreateCompanionBuilder,
      $$RecaudosCierreTableUpdateCompanionBuilder,
      (RecaudoCierre, $$RecaudosCierreTableReferences),
      RecaudoCierre,
      PrefetchHooks Function({bool cierreId, bool metodoPagoId})
    >;
typedef $$RegistrosBitacoraTableCreateCompanionBuilder =
    RegistrosBitacoraCompanion Function({
      Value<String> id,
      Value<DateTime> creadoEn,
      Value<DateTime> actualizadoEn,
      Value<DateTime?> eliminadoEn,
      Value<bool> pendienteSync,
      Value<DateTime> fecha,
      Value<String?> usuarioId,
      required String entidad,
      Value<String?> entidadId,
      required String accion,
      required String descripcion,
      Value<String?> detalle,
      Value<int> rowid,
    });
typedef $$RegistrosBitacoraTableUpdateCompanionBuilder =
    RegistrosBitacoraCompanion Function({
      Value<String> id,
      Value<DateTime> creadoEn,
      Value<DateTime> actualizadoEn,
      Value<DateTime?> eliminadoEn,
      Value<bool> pendienteSync,
      Value<DateTime> fecha,
      Value<String?> usuarioId,
      Value<String> entidad,
      Value<String?> entidadId,
      Value<String> accion,
      Value<String> descripcion,
      Value<String?> detalle,
      Value<int> rowid,
    });

class $$RegistrosBitacoraTableFilterComposer
    extends Composer<_$AppDatabase, $RegistrosBitacoraTable> {
  $$RegistrosBitacoraTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get eliminadoEn => $composableBuilder(
    column: $table.eliminadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pendienteSync => $composableBuilder(
    column: $table.pendienteSync,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get usuarioId => $composableBuilder(
    column: $table.usuarioId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entidad => $composableBuilder(
    column: $table.entidad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entidadId => $composableBuilder(
    column: $table.entidadId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accion => $composableBuilder(
    column: $table.accion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get descripcion => $composableBuilder(
    column: $table.descripcion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detalle => $composableBuilder(
    column: $table.detalle,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RegistrosBitacoraTableOrderingComposer
    extends Composer<_$AppDatabase, $RegistrosBitacoraTable> {
  $$RegistrosBitacoraTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get eliminadoEn => $composableBuilder(
    column: $table.eliminadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pendienteSync => $composableBuilder(
    column: $table.pendienteSync,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get usuarioId => $composableBuilder(
    column: $table.usuarioId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entidad => $composableBuilder(
    column: $table.entidad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entidadId => $composableBuilder(
    column: $table.entidadId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accion => $composableBuilder(
    column: $table.accion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get descripcion => $composableBuilder(
    column: $table.descripcion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detalle => $composableBuilder(
    column: $table.detalle,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RegistrosBitacoraTableAnnotationComposer
    extends Composer<_$AppDatabase, $RegistrosBitacoraTable> {
  $$RegistrosBitacoraTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get eliminadoEn => $composableBuilder(
    column: $table.eliminadoEn,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get pendienteSync => $composableBuilder(
    column: $table.pendienteSync,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  GeneratedColumn<String> get usuarioId =>
      $composableBuilder(column: $table.usuarioId, builder: (column) => column);

  GeneratedColumn<String> get entidad =>
      $composableBuilder(column: $table.entidad, builder: (column) => column);

  GeneratedColumn<String> get entidadId =>
      $composableBuilder(column: $table.entidadId, builder: (column) => column);

  GeneratedColumn<String> get accion =>
      $composableBuilder(column: $table.accion, builder: (column) => column);

  GeneratedColumn<String> get descripcion => $composableBuilder(
    column: $table.descripcion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get detalle =>
      $composableBuilder(column: $table.detalle, builder: (column) => column);
}

class $$RegistrosBitacoraTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RegistrosBitacoraTable,
          RegistroBitacora,
          $$RegistrosBitacoraTableFilterComposer,
          $$RegistrosBitacoraTableOrderingComposer,
          $$RegistrosBitacoraTableAnnotationComposer,
          $$RegistrosBitacoraTableCreateCompanionBuilder,
          $$RegistrosBitacoraTableUpdateCompanionBuilder,
          (
            RegistroBitacora,
            BaseReferences<
              _$AppDatabase,
              $RegistrosBitacoraTable,
              RegistroBitacora
            >,
          ),
          RegistroBitacora,
          PrefetchHooks Function()
        > {
  $$RegistrosBitacoraTableTableManager(
    _$AppDatabase db,
    $RegistrosBitacoraTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RegistrosBitacoraTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RegistrosBitacoraTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RegistrosBitacoraTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
                Value<DateTime> actualizadoEn = const Value.absent(),
                Value<DateTime?> eliminadoEn = const Value.absent(),
                Value<bool> pendienteSync = const Value.absent(),
                Value<DateTime> fecha = const Value.absent(),
                Value<String?> usuarioId = const Value.absent(),
                Value<String> entidad = const Value.absent(),
                Value<String?> entidadId = const Value.absent(),
                Value<String> accion = const Value.absent(),
                Value<String> descripcion = const Value.absent(),
                Value<String?> detalle = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RegistrosBitacoraCompanion(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                pendienteSync: pendienteSync,
                fecha: fecha,
                usuarioId: usuarioId,
                entidad: entidad,
                entidadId: entidadId,
                accion: accion,
                descripcion: descripcion,
                detalle: detalle,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
                Value<DateTime> actualizadoEn = const Value.absent(),
                Value<DateTime?> eliminadoEn = const Value.absent(),
                Value<bool> pendienteSync = const Value.absent(),
                Value<DateTime> fecha = const Value.absent(),
                Value<String?> usuarioId = const Value.absent(),
                required String entidad,
                Value<String?> entidadId = const Value.absent(),
                required String accion,
                required String descripcion,
                Value<String?> detalle = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RegistrosBitacoraCompanion.insert(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                pendienteSync: pendienteSync,
                fecha: fecha,
                usuarioId: usuarioId,
                entidad: entidad,
                entidadId: entidadId,
                accion: accion,
                descripcion: descripcion,
                detalle: detalle,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RegistrosBitacoraTable, RegistroBitacora>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $RegistrosBitacoraTable,
                    RegistroBitacora
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RegistrosBitacoraTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RegistrosBitacoraTable,
      RegistroBitacora,
      $$RegistrosBitacoraTableFilterComposer,
      $$RegistrosBitacoraTableOrderingComposer,
      $$RegistrosBitacoraTableAnnotationComposer,
      $$RegistrosBitacoraTableCreateCompanionBuilder,
      $$RegistrosBitacoraTableUpdateCompanionBuilder,
      (
        RegistroBitacora,
        BaseReferences<
          _$AppDatabase,
          $RegistrosBitacoraTable,
          RegistroBitacora
        >,
      ),
      RegistroBitacora,
      PrefetchHooks Function()
    >;
typedef $$EstadosSyncTableCreateCompanionBuilder =
    EstadosSyncCompanion Function({
      required String id,
      Value<String?> url,
      Value<String?> claveAnonima,
      Value<String?> correo,
      Value<String> marcas,
      Value<DateTime?> ultimaSincronizacion,
      Value<String?> ultimoError,
      Value<int> rowid,
    });
typedef $$EstadosSyncTableUpdateCompanionBuilder =
    EstadosSyncCompanion Function({
      Value<String> id,
      Value<String?> url,
      Value<String?> claveAnonima,
      Value<String?> correo,
      Value<String> marcas,
      Value<DateTime?> ultimaSincronizacion,
      Value<String?> ultimoError,
      Value<int> rowid,
    });

class $$EstadosSyncTableFilterComposer
    extends Composer<_$AppDatabase, $EstadosSyncTable> {
  $$EstadosSyncTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get claveAnonima => $composableBuilder(
    column: $table.claveAnonima,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get correo => $composableBuilder(
    column: $table.correo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get marcas => $composableBuilder(
    column: $table.marcas,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get ultimaSincronizacion => $composableBuilder(
    column: $table.ultimaSincronizacion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ultimoError => $composableBuilder(
    column: $table.ultimoError,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EstadosSyncTableOrderingComposer
    extends Composer<_$AppDatabase, $EstadosSyncTable> {
  $$EstadosSyncTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get claveAnonima => $composableBuilder(
    column: $table.claveAnonima,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get correo => $composableBuilder(
    column: $table.correo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get marcas => $composableBuilder(
    column: $table.marcas,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get ultimaSincronizacion => $composableBuilder(
    column: $table.ultimaSincronizacion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ultimoError => $composableBuilder(
    column: $table.ultimoError,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EstadosSyncTableAnnotationComposer
    extends Composer<_$AppDatabase, $EstadosSyncTable> {
  $$EstadosSyncTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get claveAnonima => $composableBuilder(
    column: $table.claveAnonima,
    builder: (column) => column,
  );

  GeneratedColumn<String> get correo =>
      $composableBuilder(column: $table.correo, builder: (column) => column);

  GeneratedColumn<String> get marcas =>
      $composableBuilder(column: $table.marcas, builder: (column) => column);

  GeneratedColumn<DateTime> get ultimaSincronizacion => $composableBuilder(
    column: $table.ultimaSincronizacion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ultimoError => $composableBuilder(
    column: $table.ultimoError,
    builder: (column) => column,
  );
}

class $$EstadosSyncTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EstadosSyncTable,
          EstadoSync,
          $$EstadosSyncTableFilterComposer,
          $$EstadosSyncTableOrderingComposer,
          $$EstadosSyncTableAnnotationComposer,
          $$EstadosSyncTableCreateCompanionBuilder,
          $$EstadosSyncTableUpdateCompanionBuilder,
          (
            EstadoSync,
            BaseReferences<_$AppDatabase, $EstadosSyncTable, EstadoSync>,
          ),
          EstadoSync,
          PrefetchHooks Function()
        > {
  $$EstadosSyncTableTableManager(_$AppDatabase db, $EstadosSyncTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EstadosSyncTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EstadosSyncTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EstadosSyncTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> url = const Value.absent(),
                Value<String?> claveAnonima = const Value.absent(),
                Value<String?> correo = const Value.absent(),
                Value<String> marcas = const Value.absent(),
                Value<DateTime?> ultimaSincronizacion = const Value.absent(),
                Value<String?> ultimoError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EstadosSyncCompanion(
                id: id,
                url: url,
                claveAnonima: claveAnonima,
                correo: correo,
                marcas: marcas,
                ultimaSincronizacion: ultimaSincronizacion,
                ultimoError: ultimoError,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> url = const Value.absent(),
                Value<String?> claveAnonima = const Value.absent(),
                Value<String?> correo = const Value.absent(),
                Value<String> marcas = const Value.absent(),
                Value<DateTime?> ultimaSincronizacion = const Value.absent(),
                Value<String?> ultimoError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EstadosSyncCompanion.insert(
                id: id,
                url: url,
                claveAnonima: claveAnonima,
                correo: correo,
                marcas: marcas,
                ultimaSincronizacion: ultimaSincronizacion,
                ultimoError: ultimoError,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EstadosSyncTable, EstadoSync>(table),
                  BaseReferences<_$AppDatabase, $EstadosSyncTable, EstadoSync>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EstadosSyncTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EstadosSyncTable,
      EstadoSync,
      $$EstadosSyncTableFilterComposer,
      $$EstadosSyncTableOrderingComposer,
      $$EstadosSyncTableAnnotationComposer,
      $$EstadosSyncTableCreateCompanionBuilder,
      $$EstadosSyncTableUpdateCompanionBuilder,
      (
        EstadoSync,
        BaseReferences<_$AppDatabase, $EstadosSyncTable, EstadoSync>,
      ),
      EstadoSync,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ConfiguracionesTableTableManager get configuraciones =>
      $$ConfiguracionesTableTableManager(_db, _db.configuraciones);
  $$MetodosPagoTableTableManager get metodosPago =>
      $$MetodosPagoTableTableManager(_db, _db.metodosPago);
  $$UsuariosTableTableManager get usuarios =>
      $$UsuariosTableTableManager(_db, _db.usuarios);
  $$CategoriasTableTableManager get categorias =>
      $$CategoriasTableTableManager(_db, _db.categorias);
  $$ProductosTableTableManager get productos =>
      $$ProductosTableTableManager(_db, _db.productos);
  $$MovimientosTableTableManager get movimientos =>
      $$MovimientosTableTableManager(_db, _db.movimientos);
  $$ProveedoresTableTableManager get proveedores =>
      $$ProveedoresTableTableManager(_db, _db.proveedores);
  $$ComprasTableTableManager get compras =>
      $$ComprasTableTableManager(_db, _db.compras);
  $$LineasCompraTableTableManager get lineasCompra =>
      $$LineasCompraTableTableManager(_db, _db.lineasCompra);
  $$PagosCompraTableTableManager get pagosCompra =>
      $$PagosCompraTableTableManager(_db, _db.pagosCompra);
  $$SalidasTableTableManager get salidas =>
      $$SalidasTableTableManager(_db, _db.salidas);
  $$CierresTableTableManager get cierres =>
      $$CierresTableTableManager(_db, _db.cierres);
  $$LineasCierreTableTableManager get lineasCierre =>
      $$LineasCierreTableTableManager(_db, _db.lineasCierre);
  $$RecaudosCierreTableTableManager get recaudosCierre =>
      $$RecaudosCierreTableTableManager(_db, _db.recaudosCierre);
  $$RegistrosBitacoraTableTableManager get registrosBitacora =>
      $$RegistrosBitacoraTableTableManager(_db, _db.registrosBitacora);
  $$EstadosSyncTableTableManager get estadosSync =>
      $$EstadosSyncTableTableManager(_db, _db.estadosSync);
}
