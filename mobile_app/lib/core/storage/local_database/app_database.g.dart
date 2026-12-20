// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ShipsTable extends Ships with TableInfo<$ShipsTable, Ship> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ShipsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imoNumberMeta = const VerificationMeta(
    'imoNumber',
  );
  @override
  late final GeneratedColumn<String> imoNumber = GeneratedColumn<String>(
    'imo_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isDeletedMeta = const VerificationMeta(
    'isDeleted',
  );
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
    'is_deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    imoNumber,
    updatedAt,
    isDeleted,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ships';
  @override
  VerificationContext validateIntegrity(
    Insertable<Ship> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('imo_number')) {
      context.handle(
        _imoNumberMeta,
        imoNumber.isAcceptableOrUnknown(data['imo_number']!, _imoNumberMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('is_deleted')) {
      context.handle(
        _isDeletedMeta,
        isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Ship map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Ship(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      imoNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}imo_number'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      isDeleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_deleted'],
      )!,
    );
  }

  @override
  $ShipsTable createAlias(String alias) {
    return $ShipsTable(attachedDatabase, alias);
  }
}

class Ship extends DataClass implements Insertable<Ship> {
  final String id;
  final String name;
  final String? imoNumber;
  final DateTime updatedAt;
  final bool isDeleted;
  const Ship({
    required this.id,
    required this.name,
    this.imoNumber,
    required this.updatedAt,
    required this.isDeleted,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || imoNumber != null) {
      map['imo_number'] = Variable<String>(imoNumber);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['is_deleted'] = Variable<bool>(isDeleted);
    return map;
  }

  ShipsCompanion toCompanion(bool nullToAbsent) {
    return ShipsCompanion(
      id: Value(id),
      name: Value(name),
      imoNumber: imoNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(imoNumber),
      updatedAt: Value(updatedAt),
      isDeleted: Value(isDeleted),
    );
  }

  factory Ship.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Ship(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      imoNumber: serializer.fromJson<String?>(json['imoNumber']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'imoNumber': serializer.toJson<String?>(imoNumber),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'isDeleted': serializer.toJson<bool>(isDeleted),
    };
  }

  Ship copyWith({
    String? id,
    String? name,
    Value<String?> imoNumber = const Value.absent(),
    DateTime? updatedAt,
    bool? isDeleted,
  }) => Ship(
    id: id ?? this.id,
    name: name ?? this.name,
    imoNumber: imoNumber.present ? imoNumber.value : this.imoNumber,
    updatedAt: updatedAt ?? this.updatedAt,
    isDeleted: isDeleted ?? this.isDeleted,
  );
  Ship copyWithCompanion(ShipsCompanion data) {
    return Ship(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      imoNumber: data.imoNumber.present ? data.imoNumber.value : this.imoNumber,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Ship(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('imoNumber: $imoNumber, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('isDeleted: $isDeleted')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, imoNumber, updatedAt, isDeleted);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Ship &&
          other.id == this.id &&
          other.name == this.name &&
          other.imoNumber == this.imoNumber &&
          other.updatedAt == this.updatedAt &&
          other.isDeleted == this.isDeleted);
}

class ShipsCompanion extends UpdateCompanion<Ship> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> imoNumber;
  final Value<DateTime> updatedAt;
  final Value<bool> isDeleted;
  final Value<int> rowid;
  const ShipsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.imoNumber = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ShipsCompanion.insert({
    required String id,
    required String name,
    this.imoNumber = const Value.absent(),
    required DateTime updatedAt,
    this.isDeleted = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       updatedAt = Value(updatedAt);
  static Insertable<Ship> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? imoNumber,
    Expression<DateTime>? updatedAt,
    Expression<bool>? isDeleted,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (imoNumber != null) 'imo_number': imoNumber,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ShipsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? imoNumber,
    Value<DateTime>? updatedAt,
    Value<bool>? isDeleted,
    Value<int>? rowid,
  }) {
    return ShipsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      imoNumber: imoNumber ?? this.imoNumber,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (imoNumber.present) {
      map['imo_number'] = Variable<String>(imoNumber.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ShipsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('imoNumber: $imoNumber, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ShipParticularsTable extends ShipParticulars
    with TableInfo<$ShipParticularsTable, ShipParticular> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ShipParticularsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shipIdMeta = const VerificationMeta('shipId');
  @override
  late final GeneratedColumn<String> shipId = GeneratedColumn<String>(
    'ship_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, shipId, payloadJson, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ship_particulars';
  @override
  VerificationContext validateIntegrity(
    Insertable<ShipParticular> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('ship_id')) {
      context.handle(
        _shipIdMeta,
        shipId.isAcceptableOrUnknown(data['ship_id']!, _shipIdMeta),
      );
    } else if (isInserting) {
      context.missing(_shipIdMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ShipParticular map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ShipParticular(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      shipId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ship_id'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ShipParticularsTable createAlias(String alias) {
    return $ShipParticularsTable(attachedDatabase, alias);
  }
}

class ShipParticular extends DataClass implements Insertable<ShipParticular> {
  final String id;
  final String shipId;
  final String payloadJson;
  final DateTime updatedAt;
  const ShipParticular({
    required this.id,
    required this.shipId,
    required this.payloadJson,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['ship_id'] = Variable<String>(shipId);
    map['payload_json'] = Variable<String>(payloadJson);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ShipParticularsCompanion toCompanion(bool nullToAbsent) {
    return ShipParticularsCompanion(
      id: Value(id),
      shipId: Value(shipId),
      payloadJson: Value(payloadJson),
      updatedAt: Value(updatedAt),
    );
  }

  factory ShipParticular.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ShipParticular(
      id: serializer.fromJson<String>(json['id']),
      shipId: serializer.fromJson<String>(json['shipId']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'shipId': serializer.toJson<String>(shipId),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ShipParticular copyWith({
    String? id,
    String? shipId,
    String? payloadJson,
    DateTime? updatedAt,
  }) => ShipParticular(
    id: id ?? this.id,
    shipId: shipId ?? this.shipId,
    payloadJson: payloadJson ?? this.payloadJson,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ShipParticular copyWithCompanion(ShipParticularsCompanion data) {
    return ShipParticular(
      id: data.id.present ? data.id.value : this.id,
      shipId: data.shipId.present ? data.shipId.value : this.shipId,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ShipParticular(')
          ..write('id: $id, ')
          ..write('shipId: $shipId, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, shipId, payloadJson, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ShipParticular &&
          other.id == this.id &&
          other.shipId == this.shipId &&
          other.payloadJson == this.payloadJson &&
          other.updatedAt == this.updatedAt);
}

class ShipParticularsCompanion extends UpdateCompanion<ShipParticular> {
  final Value<String> id;
  final Value<String> shipId;
  final Value<String> payloadJson;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ShipParticularsCompanion({
    this.id = const Value.absent(),
    this.shipId = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ShipParticularsCompanion.insert({
    required String id,
    required String shipId,
    required String payloadJson,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       shipId = Value(shipId),
       payloadJson = Value(payloadJson),
       updatedAt = Value(updatedAt);
  static Insertable<ShipParticular> custom({
    Expression<String>? id,
    Expression<String>? shipId,
    Expression<String>? payloadJson,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (shipId != null) 'ship_id': shipId,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ShipParticularsCompanion copyWith({
    Value<String>? id,
    Value<String>? shipId,
    Value<String>? payloadJson,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ShipParticularsCompanion(
      id: id ?? this.id,
      shipId: shipId ?? this.shipId,
      payloadJson: payloadJson ?? this.payloadJson,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (shipId.present) {
      map['ship_id'] = Variable<String>(shipId.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ShipParticularsCompanion(')
          ..write('id: $id, ')
          ..write('shipId: $shipId, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SurveyRecordsTable extends SurveyRecords
    with TableInfo<$SurveyRecordsTable, SurveyRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SurveyRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shipIdMeta = const VerificationMeta('shipId');
  @override
  late final GeneratedColumn<String> shipId = GeneratedColumn<String>(
    'ship_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isDeletedMeta = const VerificationMeta(
    'isDeleted',
  );
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
    'is_deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    shipId,
    status,
    payloadJson,
    updatedAt,
    isDeleted,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'survey_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<SurveyRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('ship_id')) {
      context.handle(
        _shipIdMeta,
        shipId.isAcceptableOrUnknown(data['ship_id']!, _shipIdMeta),
      );
    } else if (isInserting) {
      context.missing(_shipIdMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('is_deleted')) {
      context.handle(
        _isDeletedMeta,
        isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SurveyRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SurveyRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      shipId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ship_id'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      isDeleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_deleted'],
      )!,
    );
  }

  @override
  $SurveyRecordsTable createAlias(String alias) {
    return $SurveyRecordsTable(attachedDatabase, alias);
  }
}

class SurveyRecord extends DataClass implements Insertable<SurveyRecord> {
  final String id;
  final String shipId;
  final String status;
  final String payloadJson;
  final DateTime updatedAt;
  final bool isDeleted;
  const SurveyRecord({
    required this.id,
    required this.shipId,
    required this.status,
    required this.payloadJson,
    required this.updatedAt,
    required this.isDeleted,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['ship_id'] = Variable<String>(shipId);
    map['status'] = Variable<String>(status);
    map['payload_json'] = Variable<String>(payloadJson);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['is_deleted'] = Variable<bool>(isDeleted);
    return map;
  }

  SurveyRecordsCompanion toCompanion(bool nullToAbsent) {
    return SurveyRecordsCompanion(
      id: Value(id),
      shipId: Value(shipId),
      status: Value(status),
      payloadJson: Value(payloadJson),
      updatedAt: Value(updatedAt),
      isDeleted: Value(isDeleted),
    );
  }

  factory SurveyRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SurveyRecord(
      id: serializer.fromJson<String>(json['id']),
      shipId: serializer.fromJson<String>(json['shipId']),
      status: serializer.fromJson<String>(json['status']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'shipId': serializer.toJson<String>(shipId),
      'status': serializer.toJson<String>(status),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'isDeleted': serializer.toJson<bool>(isDeleted),
    };
  }

  SurveyRecord copyWith({
    String? id,
    String? shipId,
    String? status,
    String? payloadJson,
    DateTime? updatedAt,
    bool? isDeleted,
  }) => SurveyRecord(
    id: id ?? this.id,
    shipId: shipId ?? this.shipId,
    status: status ?? this.status,
    payloadJson: payloadJson ?? this.payloadJson,
    updatedAt: updatedAt ?? this.updatedAt,
    isDeleted: isDeleted ?? this.isDeleted,
  );
  SurveyRecord copyWithCompanion(SurveyRecordsCompanion data) {
    return SurveyRecord(
      id: data.id.present ? data.id.value : this.id,
      shipId: data.shipId.present ? data.shipId.value : this.shipId,
      status: data.status.present ? data.status.value : this.status,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SurveyRecord(')
          ..write('id: $id, ')
          ..write('shipId: $shipId, ')
          ..write('status: $status, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('isDeleted: $isDeleted')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, shipId, status, payloadJson, updatedAt, isDeleted);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SurveyRecord &&
          other.id == this.id &&
          other.shipId == this.shipId &&
          other.status == this.status &&
          other.payloadJson == this.payloadJson &&
          other.updatedAt == this.updatedAt &&
          other.isDeleted == this.isDeleted);
}

class SurveyRecordsCompanion extends UpdateCompanion<SurveyRecord> {
  final Value<String> id;
  final Value<String> shipId;
  final Value<String> status;
  final Value<String> payloadJson;
  final Value<DateTime> updatedAt;
  final Value<bool> isDeleted;
  final Value<int> rowid;
  const SurveyRecordsCompanion({
    this.id = const Value.absent(),
    this.shipId = const Value.absent(),
    this.status = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SurveyRecordsCompanion.insert({
    required String id,
    required String shipId,
    required String status,
    required String payloadJson,
    required DateTime updatedAt,
    this.isDeleted = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       shipId = Value(shipId),
       status = Value(status),
       payloadJson = Value(payloadJson),
       updatedAt = Value(updatedAt);
  static Insertable<SurveyRecord> custom({
    Expression<String>? id,
    Expression<String>? shipId,
    Expression<String>? status,
    Expression<String>? payloadJson,
    Expression<DateTime>? updatedAt,
    Expression<bool>? isDeleted,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (shipId != null) 'ship_id': shipId,
      if (status != null) 'status': status,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SurveyRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? shipId,
    Value<String>? status,
    Value<String>? payloadJson,
    Value<DateTime>? updatedAt,
    Value<bool>? isDeleted,
    Value<int>? rowid,
  }) {
    return SurveyRecordsCompanion(
      id: id ?? this.id,
      shipId: shipId ?? this.shipId,
      status: status ?? this.status,
      payloadJson: payloadJson ?? this.payloadJson,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (shipId.present) {
      map['ship_id'] = Variable<String>(shipId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SurveyRecordsCompanion(')
          ..write('id: $id, ')
          ..write('shipId: $shipId, ')
          ..write('status: $status, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DraftReadingsTable extends DraftReadings
    with TableInfo<$DraftReadingsTable, DraftReading> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DraftReadingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _surveyIdMeta = const VerificationMeta(
    'surveyId',
  );
  @override
  late final GeneratedColumn<String> surveyId = GeneratedColumn<String>(
    'survey_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<String> position = GeneratedColumn<String>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _readingMeta = const VerificationMeta(
    'reading',
  );
  @override
  late final GeneratedColumn<double> reading = GeneratedColumn<double>(
    'reading',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _capturedAtMeta = const VerificationMeta(
    'capturedAt',
  );
  @override
  late final GeneratedColumn<DateTime> capturedAt = GeneratedColumn<DateTime>(
    'captured_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _observationIdMeta = const VerificationMeta(
    'observationId',
  );
  @override
  late final GeneratedColumn<String> observationId = GeneratedColumn<String>(
    'observation_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reviewEventIdMeta = const VerificationMeta(
    'reviewEventId',
  );
  @override
  late final GeneratedColumn<String> reviewEventId = GeneratedColumn<String>(
    'review_event_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _confidenceMeta = const VerificationMeta(
    'confidence',
  );
  @override
  late final GeneratedColumn<double> confidence = GeneratedColumn<double>(
    'confidence',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isManualOverrideMeta = const VerificationMeta(
    'isManualOverride',
  );
  @override
  late final GeneratedColumn<bool> isManualOverride = GeneratedColumn<bool>(
    'is_manual_override',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_manual_override" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    surveyId,
    position,
    reading,
    capturedAt,
    observationId,
    reviewEventId,
    confidence,
    isManualOverride,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'draft_readings';
  @override
  VerificationContext validateIntegrity(
    Insertable<DraftReading> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('survey_id')) {
      context.handle(
        _surveyIdMeta,
        surveyId.isAcceptableOrUnknown(data['survey_id']!, _surveyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_surveyIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('reading')) {
      context.handle(
        _readingMeta,
        reading.isAcceptableOrUnknown(data['reading']!, _readingMeta),
      );
    } else if (isInserting) {
      context.missing(_readingMeta);
    }
    if (data.containsKey('captured_at')) {
      context.handle(
        _capturedAtMeta,
        capturedAt.isAcceptableOrUnknown(data['captured_at']!, _capturedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_capturedAtMeta);
    }
    if (data.containsKey('observation_id')) {
      context.handle(
        _observationIdMeta,
        observationId.isAcceptableOrUnknown(
          data['observation_id']!,
          _observationIdMeta,
        ),
      );
    }
    if (data.containsKey('review_event_id')) {
      context.handle(
        _reviewEventIdMeta,
        reviewEventId.isAcceptableOrUnknown(
          data['review_event_id']!,
          _reviewEventIdMeta,
        ),
      );
    }
    if (data.containsKey('confidence')) {
      context.handle(
        _confidenceMeta,
        confidence.isAcceptableOrUnknown(data['confidence']!, _confidenceMeta),
      );
    }
    if (data.containsKey('is_manual_override')) {
      context.handle(
        _isManualOverrideMeta,
        isManualOverride.isAcceptableOrUnknown(
          data['is_manual_override']!,
          _isManualOverrideMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DraftReading map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DraftReading(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      surveyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}survey_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}position'],
      )!,
      reading: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}reading'],
      )!,
      capturedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}captured_at'],
      )!,
      observationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}observation_id'],
      ),
      reviewEventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}review_event_id'],
      ),
      confidence: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}confidence'],
      ),
      isManualOverride: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_manual_override'],
      )!,
    );
  }

  @override
  $DraftReadingsTable createAlias(String alias) {
    return $DraftReadingsTable(attachedDatabase, alias);
  }
}

class DraftReading extends DataClass implements Insertable<DraftReading> {
  final String id;
  final String surveyId;
  final String position;
  final double reading;
  final DateTime capturedAt;
  final String? observationId;
  final String? reviewEventId;
  final double? confidence;
  final bool isManualOverride;
  const DraftReading({
    required this.id,
    required this.surveyId,
    required this.position,
    required this.reading,
    required this.capturedAt,
    this.observationId,
    this.reviewEventId,
    this.confidence,
    required this.isManualOverride,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['survey_id'] = Variable<String>(surveyId);
    map['position'] = Variable<String>(position);
    map['reading'] = Variable<double>(reading);
    map['captured_at'] = Variable<DateTime>(capturedAt);
    if (!nullToAbsent || observationId != null) {
      map['observation_id'] = Variable<String>(observationId);
    }
    if (!nullToAbsent || reviewEventId != null) {
      map['review_event_id'] = Variable<String>(reviewEventId);
    }
    if (!nullToAbsent || confidence != null) {
      map['confidence'] = Variable<double>(confidence);
    }
    map['is_manual_override'] = Variable<bool>(isManualOverride);
    return map;
  }

  DraftReadingsCompanion toCompanion(bool nullToAbsent) {
    return DraftReadingsCompanion(
      id: Value(id),
      surveyId: Value(surveyId),
      position: Value(position),
      reading: Value(reading),
      capturedAt: Value(capturedAt),
      observationId: observationId == null && nullToAbsent
          ? const Value.absent()
          : Value(observationId),
      reviewEventId: reviewEventId == null && nullToAbsent
          ? const Value.absent()
          : Value(reviewEventId),
      confidence: confidence == null && nullToAbsent
          ? const Value.absent()
          : Value(confidence),
      isManualOverride: Value(isManualOverride),
    );
  }

  factory DraftReading.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DraftReading(
      id: serializer.fromJson<String>(json['id']),
      surveyId: serializer.fromJson<String>(json['surveyId']),
      position: serializer.fromJson<String>(json['position']),
      reading: serializer.fromJson<double>(json['reading']),
      capturedAt: serializer.fromJson<DateTime>(json['capturedAt']),
      observationId: serializer.fromJson<String?>(json['observationId']),
      reviewEventId: serializer.fromJson<String?>(json['reviewEventId']),
      confidence: serializer.fromJson<double?>(json['confidence']),
      isManualOverride: serializer.fromJson<bool>(json['isManualOverride']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'surveyId': serializer.toJson<String>(surveyId),
      'position': serializer.toJson<String>(position),
      'reading': serializer.toJson<double>(reading),
      'capturedAt': serializer.toJson<DateTime>(capturedAt),
      'observationId': serializer.toJson<String?>(observationId),
      'reviewEventId': serializer.toJson<String?>(reviewEventId),
      'confidence': serializer.toJson<double?>(confidence),
      'isManualOverride': serializer.toJson<bool>(isManualOverride),
    };
  }

  DraftReading copyWith({
    String? id,
    String? surveyId,
    String? position,
    double? reading,
    DateTime? capturedAt,
    Value<String?> observationId = const Value.absent(),
    Value<String?> reviewEventId = const Value.absent(),
    Value<double?> confidence = const Value.absent(),
    bool? isManualOverride,
  }) => DraftReading(
    id: id ?? this.id,
    surveyId: surveyId ?? this.surveyId,
    position: position ?? this.position,
    reading: reading ?? this.reading,
    capturedAt: capturedAt ?? this.capturedAt,
    observationId: observationId.present
        ? observationId.value
        : this.observationId,
    reviewEventId: reviewEventId.present
        ? reviewEventId.value
        : this.reviewEventId,
    confidence: confidence.present ? confidence.value : this.confidence,
    isManualOverride: isManualOverride ?? this.isManualOverride,
  );
  DraftReading copyWithCompanion(DraftReadingsCompanion data) {
    return DraftReading(
      id: data.id.present ? data.id.value : this.id,
      surveyId: data.surveyId.present ? data.surveyId.value : this.surveyId,
      position: data.position.present ? data.position.value : this.position,
      reading: data.reading.present ? data.reading.value : this.reading,
      capturedAt: data.capturedAt.present
          ? data.capturedAt.value
          : this.capturedAt,
      observationId: data.observationId.present
          ? data.observationId.value
          : this.observationId,
      reviewEventId: data.reviewEventId.present
          ? data.reviewEventId.value
          : this.reviewEventId,
      confidence: data.confidence.present
          ? data.confidence.value
          : this.confidence,
      isManualOverride: data.isManualOverride.present
          ? data.isManualOverride.value
          : this.isManualOverride,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DraftReading(')
          ..write('id: $id, ')
          ..write('surveyId: $surveyId, ')
          ..write('position: $position, ')
          ..write('reading: $reading, ')
          ..write('capturedAt: $capturedAt, ')
          ..write('observationId: $observationId, ')
          ..write('reviewEventId: $reviewEventId, ')
          ..write('confidence: $confidence, ')
          ..write('isManualOverride: $isManualOverride')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    surveyId,
    position,
    reading,
    capturedAt,
    observationId,
    reviewEventId,
    confidence,
    isManualOverride,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DraftReading &&
          other.id == this.id &&
          other.surveyId == this.surveyId &&
          other.position == this.position &&
          other.reading == this.reading &&
          other.capturedAt == this.capturedAt &&
          other.observationId == this.observationId &&
          other.reviewEventId == this.reviewEventId &&
          other.confidence == this.confidence &&
          other.isManualOverride == this.isManualOverride);
}

class DraftReadingsCompanion extends UpdateCompanion<DraftReading> {
  final Value<String> id;
  final Value<String> surveyId;
  final Value<String> position;
  final Value<double> reading;
  final Value<DateTime> capturedAt;
  final Value<String?> observationId;
  final Value<String?> reviewEventId;
  final Value<double?> confidence;
  final Value<bool> isManualOverride;
  final Value<int> rowid;
  const DraftReadingsCompanion({
    this.id = const Value.absent(),
    this.surveyId = const Value.absent(),
    this.position = const Value.absent(),
    this.reading = const Value.absent(),
    this.capturedAt = const Value.absent(),
    this.observationId = const Value.absent(),
    this.reviewEventId = const Value.absent(),
    this.confidence = const Value.absent(),
    this.isManualOverride = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DraftReadingsCompanion.insert({
    required String id,
    required String surveyId,
    required String position,
    required double reading,
    required DateTime capturedAt,
    this.observationId = const Value.absent(),
    this.reviewEventId = const Value.absent(),
    this.confidence = const Value.absent(),
    this.isManualOverride = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       surveyId = Value(surveyId),
       position = Value(position),
       reading = Value(reading),
       capturedAt = Value(capturedAt);
  static Insertable<DraftReading> custom({
    Expression<String>? id,
    Expression<String>? surveyId,
    Expression<String>? position,
    Expression<double>? reading,
    Expression<DateTime>? capturedAt,
    Expression<String>? observationId,
    Expression<String>? reviewEventId,
    Expression<double>? confidence,
    Expression<bool>? isManualOverride,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (surveyId != null) 'survey_id': surveyId,
      if (position != null) 'position': position,
      if (reading != null) 'reading': reading,
      if (capturedAt != null) 'captured_at': capturedAt,
      if (observationId != null) 'observation_id': observationId,
      if (reviewEventId != null) 'review_event_id': reviewEventId,
      if (confidence != null) 'confidence': confidence,
      if (isManualOverride != null) 'is_manual_override': isManualOverride,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DraftReadingsCompanion copyWith({
    Value<String>? id,
    Value<String>? surveyId,
    Value<String>? position,
    Value<double>? reading,
    Value<DateTime>? capturedAt,
    Value<String?>? observationId,
    Value<String?>? reviewEventId,
    Value<double?>? confidence,
    Value<bool>? isManualOverride,
    Value<int>? rowid,
  }) {
    return DraftReadingsCompanion(
      id: id ?? this.id,
      surveyId: surveyId ?? this.surveyId,
      position: position ?? this.position,
      reading: reading ?? this.reading,
      capturedAt: capturedAt ?? this.capturedAt,
      observationId: observationId ?? this.observationId,
      reviewEventId: reviewEventId ?? this.reviewEventId,
      confidence: confidence ?? this.confidence,
      isManualOverride: isManualOverride ?? this.isManualOverride,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (surveyId.present) {
      map['survey_id'] = Variable<String>(surveyId.value);
    }
    if (position.present) {
      map['position'] = Variable<String>(position.value);
    }
    if (reading.present) {
      map['reading'] = Variable<double>(reading.value);
    }
    if (capturedAt.present) {
      map['captured_at'] = Variable<DateTime>(capturedAt.value);
    }
    if (observationId.present) {
      map['observation_id'] = Variable<String>(observationId.value);
    }
    if (reviewEventId.present) {
      map['review_event_id'] = Variable<String>(reviewEventId.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<double>(confidence.value);
    }
    if (isManualOverride.present) {
      map['is_manual_override'] = Variable<bool>(isManualOverride.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DraftReadingsCompanion(')
          ..write('id: $id, ')
          ..write('surveyId: $surveyId, ')
          ..write('position: $position, ')
          ..write('reading: $reading, ')
          ..write('capturedAt: $capturedAt, ')
          ..write('observationId: $observationId, ')
          ..write('reviewEventId: $reviewEventId, ')
          ..write('confidence: $confidence, ')
          ..write('isManualOverride: $isManualOverride, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DraftReadingObservationsTable extends DraftReadingObservations
    with TableInfo<$DraftReadingObservationsTable, DraftReadingObservation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DraftReadingObservationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _surveyIdMeta = const VerificationMeta(
    'surveyId',
  );
  @override
  late final GeneratedColumn<String> surveyId = GeneratedColumn<String>(
    'survey_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stationMeta = const VerificationMeta(
    'station',
  );
  @override
  late final GeneratedColumn<String> station = GeneratedColumn<String>(
    'station',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _capturedAtMeta = const VerificationMeta(
    'capturedAt',
  );
  @override
  late final GeneratedColumn<DateTime> capturedAt = GeneratedColumn<DateTime>(
    'captured_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imagePathMeta = const VerificationMeta(
    'imagePath',
  );
  @override
  late final GeneratedColumn<String> imagePath = GeneratedColumn<String>(
    'image_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _videoPathMeta = const VerificationMeta(
    'videoPath',
  );
  @override
  late final GeneratedColumn<String> videoPath = GeneratedColumn<String>(
    'video_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imageSha256Meta = const VerificationMeta(
    'imageSha256',
  );
  @override
  late final GeneratedColumn<String> imageSha256 = GeneratedColumn<String>(
    'image_sha256',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rawOcrTextMeta = const VerificationMeta(
    'rawOcrText',
  );
  @override
  late final GeneratedColumn<String> rawOcrText = GeneratedColumn<String>(
    'raw_ocr_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _suggestedReadingMeta = const VerificationMeta(
    'suggestedReading',
  );
  @override
  late final GeneratedColumn<double> suggestedReading = GeneratedColumn<double>(
    'suggested_reading',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _confidenceMeta = const VerificationMeta(
    'confidence',
  );
  @override
  late final GeneratedColumn<double> confidence = GeneratedColumn<double>(
    'confidence',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _modelVersionMeta = const VerificationMeta(
    'modelVersion',
  );
  @override
  late final GeneratedColumn<String> modelVersion = GeneratedColumn<String>(
    'model_version',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _extractionMetadataJsonMeta =
      const VerificationMeta('extractionMetadataJson');
  @override
  late final GeneratedColumn<String> extractionMetadataJson =
      GeneratedColumn<String>(
        'extraction_metadata_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    surveyId,
    station,
    capturedAt,
    imagePath,
    videoPath,
    imageSha256,
    rawOcrText,
    suggestedReading,
    confidence,
    modelVersion,
    extractionMetadataJson,
    source,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'draft_reading_observations';
  @override
  VerificationContext validateIntegrity(
    Insertable<DraftReadingObservation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('survey_id')) {
      context.handle(
        _surveyIdMeta,
        surveyId.isAcceptableOrUnknown(data['survey_id']!, _surveyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_surveyIdMeta);
    }
    if (data.containsKey('station')) {
      context.handle(
        _stationMeta,
        station.isAcceptableOrUnknown(data['station']!, _stationMeta),
      );
    } else if (isInserting) {
      context.missing(_stationMeta);
    }
    if (data.containsKey('captured_at')) {
      context.handle(
        _capturedAtMeta,
        capturedAt.isAcceptableOrUnknown(data['captured_at']!, _capturedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_capturedAtMeta);
    }
    if (data.containsKey('image_path')) {
      context.handle(
        _imagePathMeta,
        imagePath.isAcceptableOrUnknown(data['image_path']!, _imagePathMeta),
      );
    }
    if (data.containsKey('video_path')) {
      context.handle(
        _videoPathMeta,
        videoPath.isAcceptableOrUnknown(data['video_path']!, _videoPathMeta),
      );
    }
    if (data.containsKey('image_sha256')) {
      context.handle(
        _imageSha256Meta,
        imageSha256.isAcceptableOrUnknown(
          data['image_sha256']!,
          _imageSha256Meta,
        ),
      );
    }
    if (data.containsKey('raw_ocr_text')) {
      context.handle(
        _rawOcrTextMeta,
        rawOcrText.isAcceptableOrUnknown(
          data['raw_ocr_text']!,
          _rawOcrTextMeta,
        ),
      );
    }
    if (data.containsKey('suggested_reading')) {
      context.handle(
        _suggestedReadingMeta,
        suggestedReading.isAcceptableOrUnknown(
          data['suggested_reading']!,
          _suggestedReadingMeta,
        ),
      );
    }
    if (data.containsKey('confidence')) {
      context.handle(
        _confidenceMeta,
        confidence.isAcceptableOrUnknown(data['confidence']!, _confidenceMeta),
      );
    }
    if (data.containsKey('model_version')) {
      context.handle(
        _modelVersionMeta,
        modelVersion.isAcceptableOrUnknown(
          data['model_version']!,
          _modelVersionMeta,
        ),
      );
    }
    if (data.containsKey('extraction_metadata_json')) {
      context.handle(
        _extractionMetadataJsonMeta,
        extractionMetadataJson.isAcceptableOrUnknown(
          data['extraction_metadata_json']!,
          _extractionMetadataJsonMeta,
        ),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DraftReadingObservation map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DraftReadingObservation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      surveyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}survey_id'],
      )!,
      station: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}station'],
      )!,
      capturedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}captured_at'],
      )!,
      imagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_path'],
      ),
      videoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}video_path'],
      ),
      imageSha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_sha256'],
      ),
      rawOcrText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_ocr_text'],
      ),
      suggestedReading: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}suggested_reading'],
      ),
      confidence: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}confidence'],
      ),
      modelVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model_version'],
      ),
      extractionMetadataJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}extraction_metadata_json'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $DraftReadingObservationsTable createAlias(String alias) {
    return $DraftReadingObservationsTable(attachedDatabase, alias);
  }
}

class DraftReadingObservation extends DataClass
    implements Insertable<DraftReadingObservation> {
  final String id;
  final String surveyId;
  final String station;
  final DateTime capturedAt;
  final String? imagePath;
  final String? videoPath;
  final String? imageSha256;
  final String? rawOcrText;
  final double? suggestedReading;
  final double? confidence;
  final String? modelVersion;
  final String? extractionMetadataJson;
  final String source;
  final DateTime createdAt;
  const DraftReadingObservation({
    required this.id,
    required this.surveyId,
    required this.station,
    required this.capturedAt,
    this.imagePath,
    this.videoPath,
    this.imageSha256,
    this.rawOcrText,
    this.suggestedReading,
    this.confidence,
    this.modelVersion,
    this.extractionMetadataJson,
    required this.source,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['survey_id'] = Variable<String>(surveyId);
    map['station'] = Variable<String>(station);
    map['captured_at'] = Variable<DateTime>(capturedAt);
    if (!nullToAbsent || imagePath != null) {
      map['image_path'] = Variable<String>(imagePath);
    }
    if (!nullToAbsent || videoPath != null) {
      map['video_path'] = Variable<String>(videoPath);
    }
    if (!nullToAbsent || imageSha256 != null) {
      map['image_sha256'] = Variable<String>(imageSha256);
    }
    if (!nullToAbsent || rawOcrText != null) {
      map['raw_ocr_text'] = Variable<String>(rawOcrText);
    }
    if (!nullToAbsent || suggestedReading != null) {
      map['suggested_reading'] = Variable<double>(suggestedReading);
    }
    if (!nullToAbsent || confidence != null) {
      map['confidence'] = Variable<double>(confidence);
    }
    if (!nullToAbsent || modelVersion != null) {
      map['model_version'] = Variable<String>(modelVersion);
    }
    if (!nullToAbsent || extractionMetadataJson != null) {
      map['extraction_metadata_json'] = Variable<String>(
        extractionMetadataJson,
      );
    }
    map['source'] = Variable<String>(source);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  DraftReadingObservationsCompanion toCompanion(bool nullToAbsent) {
    return DraftReadingObservationsCompanion(
      id: Value(id),
      surveyId: Value(surveyId),
      station: Value(station),
      capturedAt: Value(capturedAt),
      imagePath: imagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(imagePath),
      videoPath: videoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(videoPath),
      imageSha256: imageSha256 == null && nullToAbsent
          ? const Value.absent()
          : Value(imageSha256),
      rawOcrText: rawOcrText == null && nullToAbsent
          ? const Value.absent()
          : Value(rawOcrText),
      suggestedReading: suggestedReading == null && nullToAbsent
          ? const Value.absent()
          : Value(suggestedReading),
      confidence: confidence == null && nullToAbsent
          ? const Value.absent()
          : Value(confidence),
      modelVersion: modelVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(modelVersion),
      extractionMetadataJson: extractionMetadataJson == null && nullToAbsent
          ? const Value.absent()
          : Value(extractionMetadataJson),
      source: Value(source),
      createdAt: Value(createdAt),
    );
  }

  factory DraftReadingObservation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DraftReadingObservation(
      id: serializer.fromJson<String>(json['id']),
      surveyId: serializer.fromJson<String>(json['surveyId']),
      station: serializer.fromJson<String>(json['station']),
      capturedAt: serializer.fromJson<DateTime>(json['capturedAt']),
      imagePath: serializer.fromJson<String?>(json['imagePath']),
      videoPath: serializer.fromJson<String?>(json['videoPath']),
      imageSha256: serializer.fromJson<String?>(json['imageSha256']),
      rawOcrText: serializer.fromJson<String?>(json['rawOcrText']),
      suggestedReading: serializer.fromJson<double?>(json['suggestedReading']),
      confidence: serializer.fromJson<double?>(json['confidence']),
      modelVersion: serializer.fromJson<String?>(json['modelVersion']),
      extractionMetadataJson: serializer.fromJson<String?>(
        json['extractionMetadataJson'],
      ),
      source: serializer.fromJson<String>(json['source']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'surveyId': serializer.toJson<String>(surveyId),
      'station': serializer.toJson<String>(station),
      'capturedAt': serializer.toJson<DateTime>(capturedAt),
      'imagePath': serializer.toJson<String?>(imagePath),
      'videoPath': serializer.toJson<String?>(videoPath),
      'imageSha256': serializer.toJson<String?>(imageSha256),
      'rawOcrText': serializer.toJson<String?>(rawOcrText),
      'suggestedReading': serializer.toJson<double?>(suggestedReading),
      'confidence': serializer.toJson<double?>(confidence),
      'modelVersion': serializer.toJson<String?>(modelVersion),
      'extractionMetadataJson': serializer.toJson<String?>(
        extractionMetadataJson,
      ),
      'source': serializer.toJson<String>(source),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  DraftReadingObservation copyWith({
    String? id,
    String? surveyId,
    String? station,
    DateTime? capturedAt,
    Value<String?> imagePath = const Value.absent(),
    Value<String?> videoPath = const Value.absent(),
    Value<String?> imageSha256 = const Value.absent(),
    Value<String?> rawOcrText = const Value.absent(),
    Value<double?> suggestedReading = const Value.absent(),
    Value<double?> confidence = const Value.absent(),
    Value<String?> modelVersion = const Value.absent(),
    Value<String?> extractionMetadataJson = const Value.absent(),
    String? source,
    DateTime? createdAt,
  }) => DraftReadingObservation(
    id: id ?? this.id,
    surveyId: surveyId ?? this.surveyId,
    station: station ?? this.station,
    capturedAt: capturedAt ?? this.capturedAt,
    imagePath: imagePath.present ? imagePath.value : this.imagePath,
    videoPath: videoPath.present ? videoPath.value : this.videoPath,
    imageSha256: imageSha256.present ? imageSha256.value : this.imageSha256,
    rawOcrText: rawOcrText.present ? rawOcrText.value : this.rawOcrText,
    suggestedReading: suggestedReading.present
        ? suggestedReading.value
        : this.suggestedReading,
    confidence: confidence.present ? confidence.value : this.confidence,
    modelVersion: modelVersion.present ? modelVersion.value : this.modelVersion,
    extractionMetadataJson: extractionMetadataJson.present
        ? extractionMetadataJson.value
        : this.extractionMetadataJson,
    source: source ?? this.source,
    createdAt: createdAt ?? this.createdAt,
  );
  DraftReadingObservation copyWithCompanion(
    DraftReadingObservationsCompanion data,
  ) {
    return DraftReadingObservation(
      id: data.id.present ? data.id.value : this.id,
      surveyId: data.surveyId.present ? data.surveyId.value : this.surveyId,
      station: data.station.present ? data.station.value : this.station,
      capturedAt: data.capturedAt.present
          ? data.capturedAt.value
          : this.capturedAt,
      imagePath: data.imagePath.present ? data.imagePath.value : this.imagePath,
      videoPath: data.videoPath.present ? data.videoPath.value : this.videoPath,
      imageSha256: data.imageSha256.present
          ? data.imageSha256.value
          : this.imageSha256,
      rawOcrText: data.rawOcrText.present
          ? data.rawOcrText.value
          : this.rawOcrText,
      suggestedReading: data.suggestedReading.present
          ? data.suggestedReading.value
          : this.suggestedReading,
      confidence: data.confidence.present
          ? data.confidence.value
          : this.confidence,
      modelVersion: data.modelVersion.present
          ? data.modelVersion.value
          : this.modelVersion,
      extractionMetadataJson: data.extractionMetadataJson.present
          ? data.extractionMetadataJson.value
          : this.extractionMetadataJson,
      source: data.source.present ? data.source.value : this.source,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DraftReadingObservation(')
          ..write('id: $id, ')
          ..write('surveyId: $surveyId, ')
          ..write('station: $station, ')
          ..write('capturedAt: $capturedAt, ')
          ..write('imagePath: $imagePath, ')
          ..write('videoPath: $videoPath, ')
          ..write('imageSha256: $imageSha256, ')
          ..write('rawOcrText: $rawOcrText, ')
          ..write('suggestedReading: $suggestedReading, ')
          ..write('confidence: $confidence, ')
          ..write('modelVersion: $modelVersion, ')
          ..write('extractionMetadataJson: $extractionMetadataJson, ')
          ..write('source: $source, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    surveyId,
    station,
    capturedAt,
    imagePath,
    videoPath,
    imageSha256,
    rawOcrText,
    suggestedReading,
    confidence,
    modelVersion,
    extractionMetadataJson,
    source,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DraftReadingObservation &&
          other.id == this.id &&
          other.surveyId == this.surveyId &&
          other.station == this.station &&
          other.capturedAt == this.capturedAt &&
          other.imagePath == this.imagePath &&
          other.videoPath == this.videoPath &&
          other.imageSha256 == this.imageSha256 &&
          other.rawOcrText == this.rawOcrText &&
          other.suggestedReading == this.suggestedReading &&
          other.confidence == this.confidence &&
          other.modelVersion == this.modelVersion &&
          other.extractionMetadataJson == this.extractionMetadataJson &&
          other.source == this.source &&
          other.createdAt == this.createdAt);
}

class DraftReadingObservationsCompanion
    extends UpdateCompanion<DraftReadingObservation> {
  final Value<String> id;
  final Value<String> surveyId;
  final Value<String> station;
  final Value<DateTime> capturedAt;
  final Value<String?> imagePath;
  final Value<String?> videoPath;
  final Value<String?> imageSha256;
  final Value<String?> rawOcrText;
  final Value<double?> suggestedReading;
  final Value<double?> confidence;
  final Value<String?> modelVersion;
  final Value<String?> extractionMetadataJson;
  final Value<String> source;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const DraftReadingObservationsCompanion({
    this.id = const Value.absent(),
    this.surveyId = const Value.absent(),
    this.station = const Value.absent(),
    this.capturedAt = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.videoPath = const Value.absent(),
    this.imageSha256 = const Value.absent(),
    this.rawOcrText = const Value.absent(),
    this.suggestedReading = const Value.absent(),
    this.confidence = const Value.absent(),
    this.modelVersion = const Value.absent(),
    this.extractionMetadataJson = const Value.absent(),
    this.source = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DraftReadingObservationsCompanion.insert({
    required String id,
    required String surveyId,
    required String station,
    required DateTime capturedAt,
    this.imagePath = const Value.absent(),
    this.videoPath = const Value.absent(),
    this.imageSha256 = const Value.absent(),
    this.rawOcrText = const Value.absent(),
    this.suggestedReading = const Value.absent(),
    this.confidence = const Value.absent(),
    this.modelVersion = const Value.absent(),
    this.extractionMetadataJson = const Value.absent(),
    required String source,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       surveyId = Value(surveyId),
       station = Value(station),
       capturedAt = Value(capturedAt),
       source = Value(source),
       createdAt = Value(createdAt);
  static Insertable<DraftReadingObservation> custom({
    Expression<String>? id,
    Expression<String>? surveyId,
    Expression<String>? station,
    Expression<DateTime>? capturedAt,
    Expression<String>? imagePath,
    Expression<String>? videoPath,
    Expression<String>? imageSha256,
    Expression<String>? rawOcrText,
    Expression<double>? suggestedReading,
    Expression<double>? confidence,
    Expression<String>? modelVersion,
    Expression<String>? extractionMetadataJson,
    Expression<String>? source,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (surveyId != null) 'survey_id': surveyId,
      if (station != null) 'station': station,
      if (capturedAt != null) 'captured_at': capturedAt,
      if (imagePath != null) 'image_path': imagePath,
      if (videoPath != null) 'video_path': videoPath,
      if (imageSha256 != null) 'image_sha256': imageSha256,
      if (rawOcrText != null) 'raw_ocr_text': rawOcrText,
      if (suggestedReading != null) 'suggested_reading': suggestedReading,
      if (confidence != null) 'confidence': confidence,
      if (modelVersion != null) 'model_version': modelVersion,
      if (extractionMetadataJson != null)
        'extraction_metadata_json': extractionMetadataJson,
      if (source != null) 'source': source,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DraftReadingObservationsCompanion copyWith({
    Value<String>? id,
    Value<String>? surveyId,
    Value<String>? station,
    Value<DateTime>? capturedAt,
    Value<String?>? imagePath,
    Value<String?>? videoPath,
    Value<String?>? imageSha256,
    Value<String?>? rawOcrText,
    Value<double?>? suggestedReading,
    Value<double?>? confidence,
    Value<String?>? modelVersion,
    Value<String?>? extractionMetadataJson,
    Value<String>? source,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return DraftReadingObservationsCompanion(
      id: id ?? this.id,
      surveyId: surveyId ?? this.surveyId,
      station: station ?? this.station,
      capturedAt: capturedAt ?? this.capturedAt,
      imagePath: imagePath ?? this.imagePath,
      videoPath: videoPath ?? this.videoPath,
      imageSha256: imageSha256 ?? this.imageSha256,
      rawOcrText: rawOcrText ?? this.rawOcrText,
      suggestedReading: suggestedReading ?? this.suggestedReading,
      confidence: confidence ?? this.confidence,
      modelVersion: modelVersion ?? this.modelVersion,
      extractionMetadataJson:
          extractionMetadataJson ?? this.extractionMetadataJson,
      source: source ?? this.source,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (surveyId.present) {
      map['survey_id'] = Variable<String>(surveyId.value);
    }
    if (station.present) {
      map['station'] = Variable<String>(station.value);
    }
    if (capturedAt.present) {
      map['captured_at'] = Variable<DateTime>(capturedAt.value);
    }
    if (imagePath.present) {
      map['image_path'] = Variable<String>(imagePath.value);
    }
    if (videoPath.present) {
      map['video_path'] = Variable<String>(videoPath.value);
    }
    if (imageSha256.present) {
      map['image_sha256'] = Variable<String>(imageSha256.value);
    }
    if (rawOcrText.present) {
      map['raw_ocr_text'] = Variable<String>(rawOcrText.value);
    }
    if (suggestedReading.present) {
      map['suggested_reading'] = Variable<double>(suggestedReading.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<double>(confidence.value);
    }
    if (modelVersion.present) {
      map['model_version'] = Variable<String>(modelVersion.value);
    }
    if (extractionMetadataJson.present) {
      map['extraction_metadata_json'] = Variable<String>(
        extractionMetadataJson.value,
      );
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DraftReadingObservationsCompanion(')
          ..write('id: $id, ')
          ..write('surveyId: $surveyId, ')
          ..write('station: $station, ')
          ..write('capturedAt: $capturedAt, ')
          ..write('imagePath: $imagePath, ')
          ..write('videoPath: $videoPath, ')
          ..write('imageSha256: $imageSha256, ')
          ..write('rawOcrText: $rawOcrText, ')
          ..write('suggestedReading: $suggestedReading, ')
          ..write('confidence: $confidence, ')
          ..write('modelVersion: $modelVersion, ')
          ..write('extractionMetadataJson: $extractionMetadataJson, ')
          ..write('source: $source, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DraftReadingReviewEventsTable extends DraftReadingReviewEvents
    with TableInfo<$DraftReadingReviewEventsTable, DraftReadingReviewEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DraftReadingReviewEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _observationIdMeta = const VerificationMeta(
    'observationId',
  );
  @override
  late final GeneratedColumn<String> observationId = GeneratedColumn<String>(
    'observation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _surveyIdMeta = const VerificationMeta(
    'surveyId',
  );
  @override
  late final GeneratedColumn<String> surveyId = GeneratedColumn<String>(
    'survey_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stationMeta = const VerificationMeta(
    'station',
  );
  @override
  late final GeneratedColumn<String> station = GeneratedColumn<String>(
    'station',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  @override
  late final GeneratedColumn<String> action = GeneratedColumn<String>(
    'action',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reviewedReadingMeta = const VerificationMeta(
    'reviewedReading',
  );
  @override
  late final GeneratedColumn<double> reviewedReading = GeneratedColumn<double>(
    'reviewed_reading',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _correctionReasonMeta = const VerificationMeta(
    'correctionReason',
  );
  @override
  late final GeneratedColumn<String> correctionReason = GeneratedColumn<String>(
    'correction_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reviewerIdMeta = const VerificationMeta(
    'reviewerId',
  );
  @override
  late final GeneratedColumn<String> reviewerId = GeneratedColumn<String>(
    'reviewer_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reviewerRoleMeta = const VerificationMeta(
    'reviewerRole',
  );
  @override
  late final GeneratedColumn<String> reviewerRole = GeneratedColumn<String>(
    'reviewer_role',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reviewedAtMeta = const VerificationMeta(
    'reviewedAt',
  );
  @override
  late final GeneratedColumn<DateTime> reviewedAt = GeneratedColumn<DateTime>(
    'reviewed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    observationId,
    surveyId,
    station,
    action,
    reviewedReading,
    correctionReason,
    reviewerId,
    reviewerRole,
    reviewedAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'draft_reading_review_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<DraftReadingReviewEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('observation_id')) {
      context.handle(
        _observationIdMeta,
        observationId.isAcceptableOrUnknown(
          data['observation_id']!,
          _observationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_observationIdMeta);
    }
    if (data.containsKey('survey_id')) {
      context.handle(
        _surveyIdMeta,
        surveyId.isAcceptableOrUnknown(data['survey_id']!, _surveyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_surveyIdMeta);
    }
    if (data.containsKey('station')) {
      context.handle(
        _stationMeta,
        station.isAcceptableOrUnknown(data['station']!, _stationMeta),
      );
    } else if (isInserting) {
      context.missing(_stationMeta);
    }
    if (data.containsKey('action')) {
      context.handle(
        _actionMeta,
        action.isAcceptableOrUnknown(data['action']!, _actionMeta),
      );
    } else if (isInserting) {
      context.missing(_actionMeta);
    }
    if (data.containsKey('reviewed_reading')) {
      context.handle(
        _reviewedReadingMeta,
        reviewedReading.isAcceptableOrUnknown(
          data['reviewed_reading']!,
          _reviewedReadingMeta,
        ),
      );
    }
    if (data.containsKey('correction_reason')) {
      context.handle(
        _correctionReasonMeta,
        correctionReason.isAcceptableOrUnknown(
          data['correction_reason']!,
          _correctionReasonMeta,
        ),
      );
    }
    if (data.containsKey('reviewer_id')) {
      context.handle(
        _reviewerIdMeta,
        reviewerId.isAcceptableOrUnknown(data['reviewer_id']!, _reviewerIdMeta),
      );
    }
    if (data.containsKey('reviewer_role')) {
      context.handle(
        _reviewerRoleMeta,
        reviewerRole.isAcceptableOrUnknown(
          data['reviewer_role']!,
          _reviewerRoleMeta,
        ),
      );
    }
    if (data.containsKey('reviewed_at')) {
      context.handle(
        _reviewedAtMeta,
        reviewedAt.isAcceptableOrUnknown(data['reviewed_at']!, _reviewedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_reviewedAtMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DraftReadingReviewEvent map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DraftReadingReviewEvent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      observationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}observation_id'],
      )!,
      surveyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}survey_id'],
      )!,
      station: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}station'],
      )!,
      action: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action'],
      )!,
      reviewedReading: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}reviewed_reading'],
      ),
      correctionReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}correction_reason'],
      ),
      reviewerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reviewer_id'],
      ),
      reviewerRole: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reviewer_role'],
      ),
      reviewedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}reviewed_at'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $DraftReadingReviewEventsTable createAlias(String alias) {
    return $DraftReadingReviewEventsTable(attachedDatabase, alias);
  }
}

class DraftReadingReviewEvent extends DataClass
    implements Insertable<DraftReadingReviewEvent> {
  final String id;
  final String observationId;
  final String surveyId;
  final String station;
  final String action;
  final double? reviewedReading;
  final String? correctionReason;
  final String? reviewerId;
  final String? reviewerRole;
  final DateTime reviewedAt;
  final DateTime createdAt;
  const DraftReadingReviewEvent({
    required this.id,
    required this.observationId,
    required this.surveyId,
    required this.station,
    required this.action,
    this.reviewedReading,
    this.correctionReason,
    this.reviewerId,
    this.reviewerRole,
    required this.reviewedAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['observation_id'] = Variable<String>(observationId);
    map['survey_id'] = Variable<String>(surveyId);
    map['station'] = Variable<String>(station);
    map['action'] = Variable<String>(action);
    if (!nullToAbsent || reviewedReading != null) {
      map['reviewed_reading'] = Variable<double>(reviewedReading);
    }
    if (!nullToAbsent || correctionReason != null) {
      map['correction_reason'] = Variable<String>(correctionReason);
    }
    if (!nullToAbsent || reviewerId != null) {
      map['reviewer_id'] = Variable<String>(reviewerId);
    }
    if (!nullToAbsent || reviewerRole != null) {
      map['reviewer_role'] = Variable<String>(reviewerRole);
    }
    map['reviewed_at'] = Variable<DateTime>(reviewedAt);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  DraftReadingReviewEventsCompanion toCompanion(bool nullToAbsent) {
    return DraftReadingReviewEventsCompanion(
      id: Value(id),
      observationId: Value(observationId),
      surveyId: Value(surveyId),
      station: Value(station),
      action: Value(action),
      reviewedReading: reviewedReading == null && nullToAbsent
          ? const Value.absent()
          : Value(reviewedReading),
      correctionReason: correctionReason == null && nullToAbsent
          ? const Value.absent()
          : Value(correctionReason),
      reviewerId: reviewerId == null && nullToAbsent
          ? const Value.absent()
          : Value(reviewerId),
      reviewerRole: reviewerRole == null && nullToAbsent
          ? const Value.absent()
          : Value(reviewerRole),
      reviewedAt: Value(reviewedAt),
      createdAt: Value(createdAt),
    );
  }

  factory DraftReadingReviewEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DraftReadingReviewEvent(
      id: serializer.fromJson<String>(json['id']),
      observationId: serializer.fromJson<String>(json['observationId']),
      surveyId: serializer.fromJson<String>(json['surveyId']),
      station: serializer.fromJson<String>(json['station']),
      action: serializer.fromJson<String>(json['action']),
      reviewedReading: serializer.fromJson<double?>(json['reviewedReading']),
      correctionReason: serializer.fromJson<String?>(json['correctionReason']),
      reviewerId: serializer.fromJson<String?>(json['reviewerId']),
      reviewerRole: serializer.fromJson<String?>(json['reviewerRole']),
      reviewedAt: serializer.fromJson<DateTime>(json['reviewedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'observationId': serializer.toJson<String>(observationId),
      'surveyId': serializer.toJson<String>(surveyId),
      'station': serializer.toJson<String>(station),
      'action': serializer.toJson<String>(action),
      'reviewedReading': serializer.toJson<double?>(reviewedReading),
      'correctionReason': serializer.toJson<String?>(correctionReason),
      'reviewerId': serializer.toJson<String?>(reviewerId),
      'reviewerRole': serializer.toJson<String?>(reviewerRole),
      'reviewedAt': serializer.toJson<DateTime>(reviewedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  DraftReadingReviewEvent copyWith({
    String? id,
    String? observationId,
    String? surveyId,
    String? station,
    String? action,
    Value<double?> reviewedReading = const Value.absent(),
    Value<String?> correctionReason = const Value.absent(),
    Value<String?> reviewerId = const Value.absent(),
    Value<String?> reviewerRole = const Value.absent(),
    DateTime? reviewedAt,
    DateTime? createdAt,
  }) => DraftReadingReviewEvent(
    id: id ?? this.id,
    observationId: observationId ?? this.observationId,
    surveyId: surveyId ?? this.surveyId,
    station: station ?? this.station,
    action: action ?? this.action,
    reviewedReading: reviewedReading.present
        ? reviewedReading.value
        : this.reviewedReading,
    correctionReason: correctionReason.present
        ? correctionReason.value
        : this.correctionReason,
    reviewerId: reviewerId.present ? reviewerId.value : this.reviewerId,
    reviewerRole: reviewerRole.present ? reviewerRole.value : this.reviewerRole,
    reviewedAt: reviewedAt ?? this.reviewedAt,
    createdAt: createdAt ?? this.createdAt,
  );
  DraftReadingReviewEvent copyWithCompanion(
    DraftReadingReviewEventsCompanion data,
  ) {
    return DraftReadingReviewEvent(
      id: data.id.present ? data.id.value : this.id,
      observationId: data.observationId.present
          ? data.observationId.value
          : this.observationId,
      surveyId: data.surveyId.present ? data.surveyId.value : this.surveyId,
      station: data.station.present ? data.station.value : this.station,
      action: data.action.present ? data.action.value : this.action,
      reviewedReading: data.reviewedReading.present
          ? data.reviewedReading.value
          : this.reviewedReading,
      correctionReason: data.correctionReason.present
          ? data.correctionReason.value
          : this.correctionReason,
      reviewerId: data.reviewerId.present
          ? data.reviewerId.value
          : this.reviewerId,
      reviewerRole: data.reviewerRole.present
          ? data.reviewerRole.value
          : this.reviewerRole,
      reviewedAt: data.reviewedAt.present
          ? data.reviewedAt.value
          : this.reviewedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DraftReadingReviewEvent(')
          ..write('id: $id, ')
          ..write('observationId: $observationId, ')
          ..write('surveyId: $surveyId, ')
          ..write('station: $station, ')
          ..write('action: $action, ')
          ..write('reviewedReading: $reviewedReading, ')
          ..write('correctionReason: $correctionReason, ')
          ..write('reviewerId: $reviewerId, ')
          ..write('reviewerRole: $reviewerRole, ')
          ..write('reviewedAt: $reviewedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    observationId,
    surveyId,
    station,
    action,
    reviewedReading,
    correctionReason,
    reviewerId,
    reviewerRole,
    reviewedAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DraftReadingReviewEvent &&
          other.id == this.id &&
          other.observationId == this.observationId &&
          other.surveyId == this.surveyId &&
          other.station == this.station &&
          other.action == this.action &&
          other.reviewedReading == this.reviewedReading &&
          other.correctionReason == this.correctionReason &&
          other.reviewerId == this.reviewerId &&
          other.reviewerRole == this.reviewerRole &&
          other.reviewedAt == this.reviewedAt &&
          other.createdAt == this.createdAt);
}

class DraftReadingReviewEventsCompanion
    extends UpdateCompanion<DraftReadingReviewEvent> {
  final Value<String> id;
  final Value<String> observationId;
  final Value<String> surveyId;
  final Value<String> station;
  final Value<String> action;
  final Value<double?> reviewedReading;
  final Value<String?> correctionReason;
  final Value<String?> reviewerId;
  final Value<String?> reviewerRole;
  final Value<DateTime> reviewedAt;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const DraftReadingReviewEventsCompanion({
    this.id = const Value.absent(),
    this.observationId = const Value.absent(),
    this.surveyId = const Value.absent(),
    this.station = const Value.absent(),
    this.action = const Value.absent(),
    this.reviewedReading = const Value.absent(),
    this.correctionReason = const Value.absent(),
    this.reviewerId = const Value.absent(),
    this.reviewerRole = const Value.absent(),
    this.reviewedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DraftReadingReviewEventsCompanion.insert({
    required String id,
    required String observationId,
    required String surveyId,
    required String station,
    required String action,
    this.reviewedReading = const Value.absent(),
    this.correctionReason = const Value.absent(),
    this.reviewerId = const Value.absent(),
    this.reviewerRole = const Value.absent(),
    required DateTime reviewedAt,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       observationId = Value(observationId),
       surveyId = Value(surveyId),
       station = Value(station),
       action = Value(action),
       reviewedAt = Value(reviewedAt),
       createdAt = Value(createdAt);
  static Insertable<DraftReadingReviewEvent> custom({
    Expression<String>? id,
    Expression<String>? observationId,
    Expression<String>? surveyId,
    Expression<String>? station,
    Expression<String>? action,
    Expression<double>? reviewedReading,
    Expression<String>? correctionReason,
    Expression<String>? reviewerId,
    Expression<String>? reviewerRole,
    Expression<DateTime>? reviewedAt,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (observationId != null) 'observation_id': observationId,
      if (surveyId != null) 'survey_id': surveyId,
      if (station != null) 'station': station,
      if (action != null) 'action': action,
      if (reviewedReading != null) 'reviewed_reading': reviewedReading,
      if (correctionReason != null) 'correction_reason': correctionReason,
      if (reviewerId != null) 'reviewer_id': reviewerId,
      if (reviewerRole != null) 'reviewer_role': reviewerRole,
      if (reviewedAt != null) 'reviewed_at': reviewedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DraftReadingReviewEventsCompanion copyWith({
    Value<String>? id,
    Value<String>? observationId,
    Value<String>? surveyId,
    Value<String>? station,
    Value<String>? action,
    Value<double?>? reviewedReading,
    Value<String?>? correctionReason,
    Value<String?>? reviewerId,
    Value<String?>? reviewerRole,
    Value<DateTime>? reviewedAt,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return DraftReadingReviewEventsCompanion(
      id: id ?? this.id,
      observationId: observationId ?? this.observationId,
      surveyId: surveyId ?? this.surveyId,
      station: station ?? this.station,
      action: action ?? this.action,
      reviewedReading: reviewedReading ?? this.reviewedReading,
      correctionReason: correctionReason ?? this.correctionReason,
      reviewerId: reviewerId ?? this.reviewerId,
      reviewerRole: reviewerRole ?? this.reviewerRole,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (observationId.present) {
      map['observation_id'] = Variable<String>(observationId.value);
    }
    if (surveyId.present) {
      map['survey_id'] = Variable<String>(surveyId.value);
    }
    if (station.present) {
      map['station'] = Variable<String>(station.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (reviewedReading.present) {
      map['reviewed_reading'] = Variable<double>(reviewedReading.value);
    }
    if (correctionReason.present) {
      map['correction_reason'] = Variable<String>(correctionReason.value);
    }
    if (reviewerId.present) {
      map['reviewer_id'] = Variable<String>(reviewerId.value);
    }
    if (reviewerRole.present) {
      map['reviewer_role'] = Variable<String>(reviewerRole.value);
    }
    if (reviewedAt.present) {
      map['reviewed_at'] = Variable<DateTime>(reviewedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DraftReadingReviewEventsCompanion(')
          ..write('id: $id, ')
          ..write('observationId: $observationId, ')
          ..write('surveyId: $surveyId, ')
          ..write('station: $station, ')
          ..write('action: $action, ')
          ..write('reviewedReading: $reviewedReading, ')
          ..write('correctionReason: $correctionReason, ')
          ..write('reviewerId: $reviewerId, ')
          ..write('reviewerRole: $reviewerRole, ')
          ..write('reviewedAt: $reviewedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncQueueEntriesTable extends SyncQueueEntries
    with TableInfo<$SyncQueueEntriesTable, SyncQueueEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncQueueEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityTypeMeta = const VerificationMeta(
    'entityType',
  );
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
    'entity_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _operationMeta = const VerificationMeta(
    'operation',
  );
  @override
  late final GeneratedColumn<String> operation = GeneratedColumn<String>(
    'operation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _attemptCountMeta = const VerificationMeta(
    'attemptCount',
  );
  @override
  late final GeneratedColumn<int> attemptCount = GeneratedColumn<int>(
    'attempt_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _availableAtMeta = const VerificationMeta(
    'availableAt',
  );
  @override
  late final GeneratedColumn<DateTime> availableAt = GeneratedColumn<DateTime>(
    'available_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    entityType,
    entityId,
    operation,
    payloadJson,
    status,
    attemptCount,
    availableAt,
    createdAt,
    lastError,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_queue_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncQueueEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
        _entityTypeMeta,
        entityType.isAcceptableOrUnknown(data['entity_type']!, _entityTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('operation')) {
      context.handle(
        _operationMeta,
        operation.isAcceptableOrUnknown(data['operation']!, _operationMeta),
      );
    } else if (isInserting) {
      context.missing(_operationMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('attempt_count')) {
      context.handle(
        _attemptCountMeta,
        attemptCount.isAcceptableOrUnknown(
          data['attempt_count']!,
          _attemptCountMeta,
        ),
      );
    }
    if (data.containsKey('available_at')) {
      context.handle(
        _availableAtMeta,
        availableAt.isAcceptableOrUnknown(
          data['available_at']!,
          _availableAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_availableAtMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncQueueEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncQueueEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      entityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_type'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      operation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      attemptCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempt_count'],
      )!,
      availableAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}available_at'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
    );
  }

  @override
  $SyncQueueEntriesTable createAlias(String alias) {
    return $SyncQueueEntriesTable(attachedDatabase, alias);
  }
}

class SyncQueueEntry extends DataClass implements Insertable<SyncQueueEntry> {
  final String id;
  final String entityType;
  final String entityId;
  final String operation;
  final String payloadJson;
  final String status;
  final int attemptCount;
  final DateTime availableAt;
  final DateTime createdAt;
  final String? lastError;
  const SyncQueueEntry({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.operation,
    required this.payloadJson,
    required this.status,
    required this.attemptCount,
    required this.availableAt,
    required this.createdAt,
    this.lastError,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    map['operation'] = Variable<String>(operation);
    map['payload_json'] = Variable<String>(payloadJson);
    map['status'] = Variable<String>(status);
    map['attempt_count'] = Variable<int>(attemptCount);
    map['available_at'] = Variable<DateTime>(availableAt);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    return map;
  }

  SyncQueueEntriesCompanion toCompanion(bool nullToAbsent) {
    return SyncQueueEntriesCompanion(
      id: Value(id),
      entityType: Value(entityType),
      entityId: Value(entityId),
      operation: Value(operation),
      payloadJson: Value(payloadJson),
      status: Value(status),
      attemptCount: Value(attemptCount),
      availableAt: Value(availableAt),
      createdAt: Value(createdAt),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
    );
  }

  factory SyncQueueEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncQueueEntry(
      id: serializer.fromJson<String>(json['id']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      operation: serializer.fromJson<String>(json['operation']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      status: serializer.fromJson<String>(json['status']),
      attemptCount: serializer.fromJson<int>(json['attemptCount']),
      availableAt: serializer.fromJson<DateTime>(json['availableAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      lastError: serializer.fromJson<String?>(json['lastError']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'operation': serializer.toJson<String>(operation),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'status': serializer.toJson<String>(status),
      'attemptCount': serializer.toJson<int>(attemptCount),
      'availableAt': serializer.toJson<DateTime>(availableAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'lastError': serializer.toJson<String?>(lastError),
    };
  }

  SyncQueueEntry copyWith({
    String? id,
    String? entityType,
    String? entityId,
    String? operation,
    String? payloadJson,
    String? status,
    int? attemptCount,
    DateTime? availableAt,
    DateTime? createdAt,
    Value<String?> lastError = const Value.absent(),
  }) => SyncQueueEntry(
    id: id ?? this.id,
    entityType: entityType ?? this.entityType,
    entityId: entityId ?? this.entityId,
    operation: operation ?? this.operation,
    payloadJson: payloadJson ?? this.payloadJson,
    status: status ?? this.status,
    attemptCount: attemptCount ?? this.attemptCount,
    availableAt: availableAt ?? this.availableAt,
    createdAt: createdAt ?? this.createdAt,
    lastError: lastError.present ? lastError.value : this.lastError,
  );
  SyncQueueEntry copyWithCompanion(SyncQueueEntriesCompanion data) {
    return SyncQueueEntry(
      id: data.id.present ? data.id.value : this.id,
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      operation: data.operation.present ? data.operation.value : this.operation,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      status: data.status.present ? data.status.value : this.status,
      attemptCount: data.attemptCount.present
          ? data.attemptCount.value
          : this.attemptCount,
      availableAt: data.availableAt.present
          ? data.availableAt.value
          : this.availableAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncQueueEntry(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('operation: $operation, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('status: $status, ')
          ..write('attemptCount: $attemptCount, ')
          ..write('availableAt: $availableAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    entityType,
    entityId,
    operation,
    payloadJson,
    status,
    attemptCount,
    availableAt,
    createdAt,
    lastError,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncQueueEntry &&
          other.id == this.id &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.operation == this.operation &&
          other.payloadJson == this.payloadJson &&
          other.status == this.status &&
          other.attemptCount == this.attemptCount &&
          other.availableAt == this.availableAt &&
          other.createdAt == this.createdAt &&
          other.lastError == this.lastError);
}

class SyncQueueEntriesCompanion extends UpdateCompanion<SyncQueueEntry> {
  final Value<String> id;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<String> operation;
  final Value<String> payloadJson;
  final Value<String> status;
  final Value<int> attemptCount;
  final Value<DateTime> availableAt;
  final Value<DateTime> createdAt;
  final Value<String?> lastError;
  final Value<int> rowid;
  const SyncQueueEntriesCompanion({
    this.id = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.operation = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.status = const Value.absent(),
    this.attemptCount = const Value.absent(),
    this.availableAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncQueueEntriesCompanion.insert({
    required String id,
    required String entityType,
    required String entityId,
    required String operation,
    required String payloadJson,
    required String status,
    this.attemptCount = const Value.absent(),
    required DateTime availableAt,
    required DateTime createdAt,
    this.lastError = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       entityType = Value(entityType),
       entityId = Value(entityId),
       operation = Value(operation),
       payloadJson = Value(payloadJson),
       status = Value(status),
       availableAt = Value(availableAt),
       createdAt = Value(createdAt);
  static Insertable<SyncQueueEntry> custom({
    Expression<String>? id,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? operation,
    Expression<String>? payloadJson,
    Expression<String>? status,
    Expression<int>? attemptCount,
    Expression<DateTime>? availableAt,
    Expression<DateTime>? createdAt,
    Expression<String>? lastError,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (operation != null) 'operation': operation,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (status != null) 'status': status,
      if (attemptCount != null) 'attempt_count': attemptCount,
      if (availableAt != null) 'available_at': availableAt,
      if (createdAt != null) 'created_at': createdAt,
      if (lastError != null) 'last_error': lastError,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncQueueEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? entityType,
    Value<String>? entityId,
    Value<String>? operation,
    Value<String>? payloadJson,
    Value<String>? status,
    Value<int>? attemptCount,
    Value<DateTime>? availableAt,
    Value<DateTime>? createdAt,
    Value<String?>? lastError,
    Value<int>? rowid,
  }) {
    return SyncQueueEntriesCompanion(
      id: id ?? this.id,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      operation: operation ?? this.operation,
      payloadJson: payloadJson ?? this.payloadJson,
      status: status ?? this.status,
      attemptCount: attemptCount ?? this.attemptCount,
      availableAt: availableAt ?? this.availableAt,
      createdAt: createdAt ?? this.createdAt,
      lastError: lastError ?? this.lastError,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (operation.present) {
      map['operation'] = Variable<String>(operation.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (attemptCount.present) {
      map['attempt_count'] = Variable<int>(attemptCount.value);
    }
    if (availableAt.present) {
      map['available_at'] = Variable<DateTime>(availableAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncQueueEntriesCompanion(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('operation: $operation, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('status: $status, ')
          ..write('attemptCount: $attemptCount, ')
          ..write('availableAt: $availableAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastError: $lastError, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ShipsTable ships = $ShipsTable(this);
  late final $ShipParticularsTable shipParticulars = $ShipParticularsTable(
    this,
  );
  late final $SurveyRecordsTable surveyRecords = $SurveyRecordsTable(this);
  late final $DraftReadingsTable draftReadings = $DraftReadingsTable(this);
  late final $DraftReadingObservationsTable draftReadingObservations =
      $DraftReadingObservationsTable(this);
  late final $DraftReadingReviewEventsTable draftReadingReviewEvents =
      $DraftReadingReviewEventsTable(this);
  late final $SyncQueueEntriesTable syncQueueEntries = $SyncQueueEntriesTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    ships,
    shipParticulars,
    surveyRecords,
    draftReadings,
    draftReadingObservations,
    draftReadingReviewEvents,
    syncQueueEntries,
  ];
}

typedef $$ShipsTableCreateCompanionBuilder =
    ShipsCompanion Function({
      required String id,
      required String name,
      Value<String?> imoNumber,
      required DateTime updatedAt,
      Value<bool> isDeleted,
      Value<int> rowid,
    });
typedef $$ShipsTableUpdateCompanionBuilder =
    ShipsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String?> imoNumber,
      Value<DateTime> updatedAt,
      Value<bool> isDeleted,
      Value<int> rowid,
    });

class $$ShipsTableFilterComposer extends Composer<_$AppDatabase, $ShipsTable> {
  $$ShipsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imoNumber => $composableBuilder(
    column: $table.imoNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ShipsTableOrderingComposer
    extends Composer<_$AppDatabase, $ShipsTable> {
  $$ShipsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imoNumber => $composableBuilder(
    column: $table.imoNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ShipsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ShipsTable> {
  $$ShipsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get imoNumber =>
      $composableBuilder(column: $table.imoNumber, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);
}

class $$ShipsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ShipsTable,
          Ship,
          $$ShipsTableFilterComposer,
          $$ShipsTableOrderingComposer,
          $$ShipsTableAnnotationComposer,
          $$ShipsTableCreateCompanionBuilder,
          $$ShipsTableUpdateCompanionBuilder,
          (Ship, BaseReferences<_$AppDatabase, $ShipsTable, Ship>),
          Ship,
          PrefetchHooks Function()
        > {
  $$ShipsTableTableManager(_$AppDatabase db, $ShipsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ShipsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ShipsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ShipsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> imoNumber = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> isDeleted = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ShipsCompanion(
                id: id,
                name: name,
                imoNumber: imoNumber,
                updatedAt: updatedAt,
                isDeleted: isDeleted,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String?> imoNumber = const Value.absent(),
                required DateTime updatedAt,
                Value<bool> isDeleted = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ShipsCompanion.insert(
                id: id,
                name: name,
                imoNumber: imoNumber,
                updatedAt: updatedAt,
                isDeleted: isDeleted,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ShipsTable, Ship>(table),
                  BaseReferences<_$AppDatabase, $ShipsTable, Ship>(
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

typedef $$ShipsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ShipsTable,
      Ship,
      $$ShipsTableFilterComposer,
      $$ShipsTableOrderingComposer,
      $$ShipsTableAnnotationComposer,
      $$ShipsTableCreateCompanionBuilder,
      $$ShipsTableUpdateCompanionBuilder,
      (Ship, BaseReferences<_$AppDatabase, $ShipsTable, Ship>),
      Ship,
      PrefetchHooks Function()
    >;
typedef $$ShipParticularsTableCreateCompanionBuilder =
    ShipParticularsCompanion Function({
      required String id,
      required String shipId,
      required String payloadJson,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$ShipParticularsTableUpdateCompanionBuilder =
    ShipParticularsCompanion Function({
      Value<String> id,
      Value<String> shipId,
      Value<String> payloadJson,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$ShipParticularsTableFilterComposer
    extends Composer<_$AppDatabase, $ShipParticularsTable> {
  $$ShipParticularsTableFilterComposer({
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

  ColumnFilters<String> get shipId => $composableBuilder(
    column: $table.shipId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ShipParticularsTableOrderingComposer
    extends Composer<_$AppDatabase, $ShipParticularsTable> {
  $$ShipParticularsTableOrderingComposer({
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

  ColumnOrderings<String> get shipId => $composableBuilder(
    column: $table.shipId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ShipParticularsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ShipParticularsTable> {
  $$ShipParticularsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get shipId =>
      $composableBuilder(column: $table.shipId, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ShipParticularsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ShipParticularsTable,
          ShipParticular,
          $$ShipParticularsTableFilterComposer,
          $$ShipParticularsTableOrderingComposer,
          $$ShipParticularsTableAnnotationComposer,
          $$ShipParticularsTableCreateCompanionBuilder,
          $$ShipParticularsTableUpdateCompanionBuilder,
          (
            ShipParticular,
            BaseReferences<
              _$AppDatabase,
              $ShipParticularsTable,
              ShipParticular
            >,
          ),
          ShipParticular,
          PrefetchHooks Function()
        > {
  $$ShipParticularsTableTableManager(
    _$AppDatabase db,
    $ShipParticularsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ShipParticularsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ShipParticularsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ShipParticularsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> shipId = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ShipParticularsCompanion(
                id: id,
                shipId: shipId,
                payloadJson: payloadJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String shipId,
                required String payloadJson,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ShipParticularsCompanion.insert(
                id: id,
                shipId: shipId,
                payloadJson: payloadJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ShipParticularsTable, ShipParticular>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ShipParticularsTable,
                    ShipParticular
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ShipParticularsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ShipParticularsTable,
      ShipParticular,
      $$ShipParticularsTableFilterComposer,
      $$ShipParticularsTableOrderingComposer,
      $$ShipParticularsTableAnnotationComposer,
      $$ShipParticularsTableCreateCompanionBuilder,
      $$ShipParticularsTableUpdateCompanionBuilder,
      (
        ShipParticular,
        BaseReferences<_$AppDatabase, $ShipParticularsTable, ShipParticular>,
      ),
      ShipParticular,
      PrefetchHooks Function()
    >;
typedef $$SurveyRecordsTableCreateCompanionBuilder =
    SurveyRecordsCompanion Function({
      required String id,
      required String shipId,
      required String status,
      required String payloadJson,
      required DateTime updatedAt,
      Value<bool> isDeleted,
      Value<int> rowid,
    });
typedef $$SurveyRecordsTableUpdateCompanionBuilder =
    SurveyRecordsCompanion Function({
      Value<String> id,
      Value<String> shipId,
      Value<String> status,
      Value<String> payloadJson,
      Value<DateTime> updatedAt,
      Value<bool> isDeleted,
      Value<int> rowid,
    });

class $$SurveyRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $SurveyRecordsTable> {
  $$SurveyRecordsTableFilterComposer({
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

  ColumnFilters<String> get shipId => $composableBuilder(
    column: $table.shipId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SurveyRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $SurveyRecordsTable> {
  $$SurveyRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get shipId => $composableBuilder(
    column: $table.shipId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SurveyRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SurveyRecordsTable> {
  $$SurveyRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get shipId =>
      $composableBuilder(column: $table.shipId, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);
}

class $$SurveyRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SurveyRecordsTable,
          SurveyRecord,
          $$SurveyRecordsTableFilterComposer,
          $$SurveyRecordsTableOrderingComposer,
          $$SurveyRecordsTableAnnotationComposer,
          $$SurveyRecordsTableCreateCompanionBuilder,
          $$SurveyRecordsTableUpdateCompanionBuilder,
          (
            SurveyRecord,
            BaseReferences<_$AppDatabase, $SurveyRecordsTable, SurveyRecord>,
          ),
          SurveyRecord,
          PrefetchHooks Function()
        > {
  $$SurveyRecordsTableTableManager(_$AppDatabase db, $SurveyRecordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SurveyRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SurveyRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SurveyRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> shipId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> isDeleted = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SurveyRecordsCompanion(
                id: id,
                shipId: shipId,
                status: status,
                payloadJson: payloadJson,
                updatedAt: updatedAt,
                isDeleted: isDeleted,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String shipId,
                required String status,
                required String payloadJson,
                required DateTime updatedAt,
                Value<bool> isDeleted = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SurveyRecordsCompanion.insert(
                id: id,
                shipId: shipId,
                status: status,
                payloadJson: payloadJson,
                updatedAt: updatedAt,
                isDeleted: isDeleted,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SurveyRecordsTable, SurveyRecord>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SurveyRecordsTable,
                    SurveyRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SurveyRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SurveyRecordsTable,
      SurveyRecord,
      $$SurveyRecordsTableFilterComposer,
      $$SurveyRecordsTableOrderingComposer,
      $$SurveyRecordsTableAnnotationComposer,
      $$SurveyRecordsTableCreateCompanionBuilder,
      $$SurveyRecordsTableUpdateCompanionBuilder,
      (
        SurveyRecord,
        BaseReferences<_$AppDatabase, $SurveyRecordsTable, SurveyRecord>,
      ),
      SurveyRecord,
      PrefetchHooks Function()
    >;
typedef $$DraftReadingsTableCreateCompanionBuilder =
    DraftReadingsCompanion Function({
      required String id,
      required String surveyId,
      required String position,
      required double reading,
      required DateTime capturedAt,
      Value<String?> observationId,
      Value<String?> reviewEventId,
      Value<double?> confidence,
      Value<bool> isManualOverride,
      Value<int> rowid,
    });
typedef $$DraftReadingsTableUpdateCompanionBuilder =
    DraftReadingsCompanion Function({
      Value<String> id,
      Value<String> surveyId,
      Value<String> position,
      Value<double> reading,
      Value<DateTime> capturedAt,
      Value<String?> observationId,
      Value<String?> reviewEventId,
      Value<double?> confidence,
      Value<bool> isManualOverride,
      Value<int> rowid,
    });

class $$DraftReadingsTableFilterComposer
    extends Composer<_$AppDatabase, $DraftReadingsTable> {
  $$DraftReadingsTableFilterComposer({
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

  ColumnFilters<String> get surveyId => $composableBuilder(
    column: $table.surveyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get reading => $composableBuilder(
    column: $table.reading,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get capturedAt => $composableBuilder(
    column: $table.capturedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get observationId => $composableBuilder(
    column: $table.observationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reviewEventId => $composableBuilder(
    column: $table.reviewEventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isManualOverride => $composableBuilder(
    column: $table.isManualOverride,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DraftReadingsTableOrderingComposer
    extends Composer<_$AppDatabase, $DraftReadingsTable> {
  $$DraftReadingsTableOrderingComposer({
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

  ColumnOrderings<String> get surveyId => $composableBuilder(
    column: $table.surveyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get reading => $composableBuilder(
    column: $table.reading,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get capturedAt => $composableBuilder(
    column: $table.capturedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get observationId => $composableBuilder(
    column: $table.observationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reviewEventId => $composableBuilder(
    column: $table.reviewEventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isManualOverride => $composableBuilder(
    column: $table.isManualOverride,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DraftReadingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DraftReadingsTable> {
  $$DraftReadingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get surveyId =>
      $composableBuilder(column: $table.surveyId, builder: (column) => column);

  GeneratedColumn<String> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<double> get reading =>
      $composableBuilder(column: $table.reading, builder: (column) => column);

  GeneratedColumn<DateTime> get capturedAt => $composableBuilder(
    column: $table.capturedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get observationId => $composableBuilder(
    column: $table.observationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reviewEventId => $composableBuilder(
    column: $table.reviewEventId,
    builder: (column) => column,
  );

  GeneratedColumn<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isManualOverride => $composableBuilder(
    column: $table.isManualOverride,
    builder: (column) => column,
  );
}

class $$DraftReadingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DraftReadingsTable,
          DraftReading,
          $$DraftReadingsTableFilterComposer,
          $$DraftReadingsTableOrderingComposer,
          $$DraftReadingsTableAnnotationComposer,
          $$DraftReadingsTableCreateCompanionBuilder,
          $$DraftReadingsTableUpdateCompanionBuilder,
          (
            DraftReading,
            BaseReferences<_$AppDatabase, $DraftReadingsTable, DraftReading>,
          ),
          DraftReading,
          PrefetchHooks Function()
        > {
  $$DraftReadingsTableTableManager(_$AppDatabase db, $DraftReadingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DraftReadingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DraftReadingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DraftReadingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> surveyId = const Value.absent(),
                Value<String> position = const Value.absent(),
                Value<double> reading = const Value.absent(),
                Value<DateTime> capturedAt = const Value.absent(),
                Value<String?> observationId = const Value.absent(),
                Value<String?> reviewEventId = const Value.absent(),
                Value<double?> confidence = const Value.absent(),
                Value<bool> isManualOverride = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DraftReadingsCompanion(
                id: id,
                surveyId: surveyId,
                position: position,
                reading: reading,
                capturedAt: capturedAt,
                observationId: observationId,
                reviewEventId: reviewEventId,
                confidence: confidence,
                isManualOverride: isManualOverride,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String surveyId,
                required String position,
                required double reading,
                required DateTime capturedAt,
                Value<String?> observationId = const Value.absent(),
                Value<String?> reviewEventId = const Value.absent(),
                Value<double?> confidence = const Value.absent(),
                Value<bool> isManualOverride = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DraftReadingsCompanion.insert(
                id: id,
                surveyId: surveyId,
                position: position,
                reading: reading,
                capturedAt: capturedAt,
                observationId: observationId,
                reviewEventId: reviewEventId,
                confidence: confidence,
                isManualOverride: isManualOverride,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DraftReadingsTable, DraftReading>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DraftReadingsTable,
                    DraftReading
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DraftReadingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DraftReadingsTable,
      DraftReading,
      $$DraftReadingsTableFilterComposer,
      $$DraftReadingsTableOrderingComposer,
      $$DraftReadingsTableAnnotationComposer,
      $$DraftReadingsTableCreateCompanionBuilder,
      $$DraftReadingsTableUpdateCompanionBuilder,
      (
        DraftReading,
        BaseReferences<_$AppDatabase, $DraftReadingsTable, DraftReading>,
      ),
      DraftReading,
      PrefetchHooks Function()
    >;
typedef $$DraftReadingObservationsTableCreateCompanionBuilder =
    DraftReadingObservationsCompanion Function({
      required String id,
      required String surveyId,
      required String station,
      required DateTime capturedAt,
      Value<String?> imagePath,
      Value<String?> videoPath,
      Value<String?> imageSha256,
      Value<String?> rawOcrText,
      Value<double?> suggestedReading,
      Value<double?> confidence,
      Value<String?> modelVersion,
      Value<String?> extractionMetadataJson,
      required String source,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$DraftReadingObservationsTableUpdateCompanionBuilder =
    DraftReadingObservationsCompanion Function({
      Value<String> id,
      Value<String> surveyId,
      Value<String> station,
      Value<DateTime> capturedAt,
      Value<String?> imagePath,
      Value<String?> videoPath,
      Value<String?> imageSha256,
      Value<String?> rawOcrText,
      Value<double?> suggestedReading,
      Value<double?> confidence,
      Value<String?> modelVersion,
      Value<String?> extractionMetadataJson,
      Value<String> source,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$DraftReadingObservationsTableFilterComposer
    extends Composer<_$AppDatabase, $DraftReadingObservationsTable> {
  $$DraftReadingObservationsTableFilterComposer({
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

  ColumnFilters<String> get surveyId => $composableBuilder(
    column: $table.surveyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get station => $composableBuilder(
    column: $table.station,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get capturedAt => $composableBuilder(
    column: $table.capturedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get videoPath => $composableBuilder(
    column: $table.videoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageSha256 => $composableBuilder(
    column: $table.imageSha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rawOcrText => $composableBuilder(
    column: $table.rawOcrText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get suggestedReading => $composableBuilder(
    column: $table.suggestedReading,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modelVersion => $composableBuilder(
    column: $table.modelVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get extractionMetadataJson => $composableBuilder(
    column: $table.extractionMetadataJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DraftReadingObservationsTableOrderingComposer
    extends Composer<_$AppDatabase, $DraftReadingObservationsTable> {
  $$DraftReadingObservationsTableOrderingComposer({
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

  ColumnOrderings<String> get surveyId => $composableBuilder(
    column: $table.surveyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get station => $composableBuilder(
    column: $table.station,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get capturedAt => $composableBuilder(
    column: $table.capturedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get videoPath => $composableBuilder(
    column: $table.videoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageSha256 => $composableBuilder(
    column: $table.imageSha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawOcrText => $composableBuilder(
    column: $table.rawOcrText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get suggestedReading => $composableBuilder(
    column: $table.suggestedReading,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modelVersion => $composableBuilder(
    column: $table.modelVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get extractionMetadataJson => $composableBuilder(
    column: $table.extractionMetadataJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DraftReadingObservationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DraftReadingObservationsTable> {
  $$DraftReadingObservationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get surveyId =>
      $composableBuilder(column: $table.surveyId, builder: (column) => column);

  GeneratedColumn<String> get station =>
      $composableBuilder(column: $table.station, builder: (column) => column);

  GeneratedColumn<DateTime> get capturedAt => $composableBuilder(
    column: $table.capturedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imagePath =>
      $composableBuilder(column: $table.imagePath, builder: (column) => column);

  GeneratedColumn<String> get videoPath =>
      $composableBuilder(column: $table.videoPath, builder: (column) => column);

  GeneratedColumn<String> get imageSha256 => $composableBuilder(
    column: $table.imageSha256,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rawOcrText => $composableBuilder(
    column: $table.rawOcrText,
    builder: (column) => column,
  );

  GeneratedColumn<double> get suggestedReading => $composableBuilder(
    column: $table.suggestedReading,
    builder: (column) => column,
  );

  GeneratedColumn<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => column,
  );

  GeneratedColumn<String> get modelVersion => $composableBuilder(
    column: $table.modelVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get extractionMetadataJson => $composableBuilder(
    column: $table.extractionMetadataJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$DraftReadingObservationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DraftReadingObservationsTable,
          DraftReadingObservation,
          $$DraftReadingObservationsTableFilterComposer,
          $$DraftReadingObservationsTableOrderingComposer,
          $$DraftReadingObservationsTableAnnotationComposer,
          $$DraftReadingObservationsTableCreateCompanionBuilder,
          $$DraftReadingObservationsTableUpdateCompanionBuilder,
          (
            DraftReadingObservation,
            BaseReferences<
              _$AppDatabase,
              $DraftReadingObservationsTable,
              DraftReadingObservation
            >,
          ),
          DraftReadingObservation,
          PrefetchHooks Function()
        > {
  $$DraftReadingObservationsTableTableManager(
    _$AppDatabase db,
    $DraftReadingObservationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DraftReadingObservationsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$DraftReadingObservationsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$DraftReadingObservationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> surveyId = const Value.absent(),
                Value<String> station = const Value.absent(),
                Value<DateTime> capturedAt = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<String?> videoPath = const Value.absent(),
                Value<String?> imageSha256 = const Value.absent(),
                Value<String?> rawOcrText = const Value.absent(),
                Value<double?> suggestedReading = const Value.absent(),
                Value<double?> confidence = const Value.absent(),
                Value<String?> modelVersion = const Value.absent(),
                Value<String?> extractionMetadataJson = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DraftReadingObservationsCompanion(
                id: id,
                surveyId: surveyId,
                station: station,
                capturedAt: capturedAt,
                imagePath: imagePath,
                videoPath: videoPath,
                imageSha256: imageSha256,
                rawOcrText: rawOcrText,
                suggestedReading: suggestedReading,
                confidence: confidence,
                modelVersion: modelVersion,
                extractionMetadataJson: extractionMetadataJson,
                source: source,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String surveyId,
                required String station,
                required DateTime capturedAt,
                Value<String?> imagePath = const Value.absent(),
                Value<String?> videoPath = const Value.absent(),
                Value<String?> imageSha256 = const Value.absent(),
                Value<String?> rawOcrText = const Value.absent(),
                Value<double?> suggestedReading = const Value.absent(),
                Value<double?> confidence = const Value.absent(),
                Value<String?> modelVersion = const Value.absent(),
                Value<String?> extractionMetadataJson = const Value.absent(),
                required String source,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => DraftReadingObservationsCompanion.insert(
                id: id,
                surveyId: surveyId,
                station: station,
                capturedAt: capturedAt,
                imagePath: imagePath,
                videoPath: videoPath,
                imageSha256: imageSha256,
                rawOcrText: rawOcrText,
                suggestedReading: suggestedReading,
                confidence: confidence,
                modelVersion: modelVersion,
                extractionMetadataJson: extractionMetadataJson,
                source: source,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $DraftReadingObservationsTable,
                    DraftReadingObservation
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DraftReadingObservationsTable,
                    DraftReadingObservation
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DraftReadingObservationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DraftReadingObservationsTable,
      DraftReadingObservation,
      $$DraftReadingObservationsTableFilterComposer,
      $$DraftReadingObservationsTableOrderingComposer,
      $$DraftReadingObservationsTableAnnotationComposer,
      $$DraftReadingObservationsTableCreateCompanionBuilder,
      $$DraftReadingObservationsTableUpdateCompanionBuilder,
      (
        DraftReadingObservation,
        BaseReferences<
          _$AppDatabase,
          $DraftReadingObservationsTable,
          DraftReadingObservation
        >,
      ),
      DraftReadingObservation,
      PrefetchHooks Function()
    >;
typedef $$DraftReadingReviewEventsTableCreateCompanionBuilder =
    DraftReadingReviewEventsCompanion Function({
      required String id,
      required String observationId,
      required String surveyId,
      required String station,
      required String action,
      Value<double?> reviewedReading,
      Value<String?> correctionReason,
      Value<String?> reviewerId,
      Value<String?> reviewerRole,
      required DateTime reviewedAt,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$DraftReadingReviewEventsTableUpdateCompanionBuilder =
    DraftReadingReviewEventsCompanion Function({
      Value<String> id,
      Value<String> observationId,
      Value<String> surveyId,
      Value<String> station,
      Value<String> action,
      Value<double?> reviewedReading,
      Value<String?> correctionReason,
      Value<String?> reviewerId,
      Value<String?> reviewerRole,
      Value<DateTime> reviewedAt,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$DraftReadingReviewEventsTableFilterComposer
    extends Composer<_$AppDatabase, $DraftReadingReviewEventsTable> {
  $$DraftReadingReviewEventsTableFilterComposer({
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

  ColumnFilters<String> get observationId => $composableBuilder(
    column: $table.observationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get surveyId => $composableBuilder(
    column: $table.surveyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get station => $composableBuilder(
    column: $table.station,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get reviewedReading => $composableBuilder(
    column: $table.reviewedReading,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get correctionReason => $composableBuilder(
    column: $table.correctionReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reviewerId => $composableBuilder(
    column: $table.reviewerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reviewerRole => $composableBuilder(
    column: $table.reviewerRole,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DraftReadingReviewEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $DraftReadingReviewEventsTable> {
  $$DraftReadingReviewEventsTableOrderingComposer({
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

  ColumnOrderings<String> get observationId => $composableBuilder(
    column: $table.observationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get surveyId => $composableBuilder(
    column: $table.surveyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get station => $composableBuilder(
    column: $table.station,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get reviewedReading => $composableBuilder(
    column: $table.reviewedReading,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get correctionReason => $composableBuilder(
    column: $table.correctionReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reviewerId => $composableBuilder(
    column: $table.reviewerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reviewerRole => $composableBuilder(
    column: $table.reviewerRole,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DraftReadingReviewEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DraftReadingReviewEventsTable> {
  $$DraftReadingReviewEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get observationId => $composableBuilder(
    column: $table.observationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get surveyId =>
      $composableBuilder(column: $table.surveyId, builder: (column) => column);

  GeneratedColumn<String> get station =>
      $composableBuilder(column: $table.station, builder: (column) => column);

  GeneratedColumn<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<double> get reviewedReading => $composableBuilder(
    column: $table.reviewedReading,
    builder: (column) => column,
  );

  GeneratedColumn<String> get correctionReason => $composableBuilder(
    column: $table.correctionReason,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reviewerId => $composableBuilder(
    column: $table.reviewerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reviewerRole => $composableBuilder(
    column: $table.reviewerRole,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$DraftReadingReviewEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DraftReadingReviewEventsTable,
          DraftReadingReviewEvent,
          $$DraftReadingReviewEventsTableFilterComposer,
          $$DraftReadingReviewEventsTableOrderingComposer,
          $$DraftReadingReviewEventsTableAnnotationComposer,
          $$DraftReadingReviewEventsTableCreateCompanionBuilder,
          $$DraftReadingReviewEventsTableUpdateCompanionBuilder,
          (
            DraftReadingReviewEvent,
            BaseReferences<
              _$AppDatabase,
              $DraftReadingReviewEventsTable,
              DraftReadingReviewEvent
            >,
          ),
          DraftReadingReviewEvent,
          PrefetchHooks Function()
        > {
  $$DraftReadingReviewEventsTableTableManager(
    _$AppDatabase db,
    $DraftReadingReviewEventsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DraftReadingReviewEventsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$DraftReadingReviewEventsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$DraftReadingReviewEventsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> observationId = const Value.absent(),
                Value<String> surveyId = const Value.absent(),
                Value<String> station = const Value.absent(),
                Value<String> action = const Value.absent(),
                Value<double?> reviewedReading = const Value.absent(),
                Value<String?> correctionReason = const Value.absent(),
                Value<String?> reviewerId = const Value.absent(),
                Value<String?> reviewerRole = const Value.absent(),
                Value<DateTime> reviewedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DraftReadingReviewEventsCompanion(
                id: id,
                observationId: observationId,
                surveyId: surveyId,
                station: station,
                action: action,
                reviewedReading: reviewedReading,
                correctionReason: correctionReason,
                reviewerId: reviewerId,
                reviewerRole: reviewerRole,
                reviewedAt: reviewedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String observationId,
                required String surveyId,
                required String station,
                required String action,
                Value<double?> reviewedReading = const Value.absent(),
                Value<String?> correctionReason = const Value.absent(),
                Value<String?> reviewerId = const Value.absent(),
                Value<String?> reviewerRole = const Value.absent(),
                required DateTime reviewedAt,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => DraftReadingReviewEventsCompanion.insert(
                id: id,
                observationId: observationId,
                surveyId: surveyId,
                station: station,
                action: action,
                reviewedReading: reviewedReading,
                correctionReason: correctionReason,
                reviewerId: reviewerId,
                reviewerRole: reviewerRole,
                reviewedAt: reviewedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $DraftReadingReviewEventsTable,
                    DraftReadingReviewEvent
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DraftReadingReviewEventsTable,
                    DraftReadingReviewEvent
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DraftReadingReviewEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DraftReadingReviewEventsTable,
      DraftReadingReviewEvent,
      $$DraftReadingReviewEventsTableFilterComposer,
      $$DraftReadingReviewEventsTableOrderingComposer,
      $$DraftReadingReviewEventsTableAnnotationComposer,
      $$DraftReadingReviewEventsTableCreateCompanionBuilder,
      $$DraftReadingReviewEventsTableUpdateCompanionBuilder,
      (
        DraftReadingReviewEvent,
        BaseReferences<
          _$AppDatabase,
          $DraftReadingReviewEventsTable,
          DraftReadingReviewEvent
        >,
      ),
      DraftReadingReviewEvent,
      PrefetchHooks Function()
    >;
typedef $$SyncQueueEntriesTableCreateCompanionBuilder =
    SyncQueueEntriesCompanion Function({
      required String id,
      required String entityType,
      required String entityId,
      required String operation,
      required String payloadJson,
      required String status,
      Value<int> attemptCount,
      required DateTime availableAt,
      required DateTime createdAt,
      Value<String?> lastError,
      Value<int> rowid,
    });
typedef $$SyncQueueEntriesTableUpdateCompanionBuilder =
    SyncQueueEntriesCompanion Function({
      Value<String> id,
      Value<String> entityType,
      Value<String> entityId,
      Value<String> operation,
      Value<String> payloadJson,
      Value<String> status,
      Value<int> attemptCount,
      Value<DateTime> availableAt,
      Value<DateTime> createdAt,
      Value<String?> lastError,
      Value<int> rowid,
    });

class $$SyncQueueEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $SyncQueueEntriesTable> {
  $$SyncQueueEntriesTableFilterComposer({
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

  ColumnFilters<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get availableAt => $composableBuilder(
    column: $table.availableAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncQueueEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncQueueEntriesTable> {
  $$SyncQueueEntriesTableOrderingComposer({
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

  ColumnOrderings<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get availableAt => $composableBuilder(
    column: $table.availableAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncQueueEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncQueueEntriesTable> {
  $$SyncQueueEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get operation =>
      $composableBuilder(column: $table.operation, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get availableAt => $composableBuilder(
    column: $table.availableAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);
}

class $$SyncQueueEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncQueueEntriesTable,
          SyncQueueEntry,
          $$SyncQueueEntriesTableFilterComposer,
          $$SyncQueueEntriesTableOrderingComposer,
          $$SyncQueueEntriesTableAnnotationComposer,
          $$SyncQueueEntriesTableCreateCompanionBuilder,
          $$SyncQueueEntriesTableUpdateCompanionBuilder,
          (
            SyncQueueEntry,
            BaseReferences<
              _$AppDatabase,
              $SyncQueueEntriesTable,
              SyncQueueEntry
            >,
          ),
          SyncQueueEntry,
          PrefetchHooks Function()
        > {
  $$SyncQueueEntriesTableTableManager(
    _$AppDatabase db,
    $SyncQueueEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncQueueEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncQueueEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncQueueEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> entityType = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<String> operation = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> attemptCount = const Value.absent(),
                Value<DateTime> availableAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncQueueEntriesCompanion(
                id: id,
                entityType: entityType,
                entityId: entityId,
                operation: operation,
                payloadJson: payloadJson,
                status: status,
                attemptCount: attemptCount,
                availableAt: availableAt,
                createdAt: createdAt,
                lastError: lastError,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String entityType,
                required String entityId,
                required String operation,
                required String payloadJson,
                required String status,
                Value<int> attemptCount = const Value.absent(),
                required DateTime availableAt,
                required DateTime createdAt,
                Value<String?> lastError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncQueueEntriesCompanion.insert(
                id: id,
                entityType: entityType,
                entityId: entityId,
                operation: operation,
                payloadJson: payloadJson,
                status: status,
                attemptCount: attemptCount,
                availableAt: availableAt,
                createdAt: createdAt,
                lastError: lastError,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncQueueEntriesTable, SyncQueueEntry>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SyncQueueEntriesTable,
                    SyncQueueEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncQueueEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncQueueEntriesTable,
      SyncQueueEntry,
      $$SyncQueueEntriesTableFilterComposer,
      $$SyncQueueEntriesTableOrderingComposer,
      $$SyncQueueEntriesTableAnnotationComposer,
      $$SyncQueueEntriesTableCreateCompanionBuilder,
      $$SyncQueueEntriesTableUpdateCompanionBuilder,
      (
        SyncQueueEntry,
        BaseReferences<_$AppDatabase, $SyncQueueEntriesTable, SyncQueueEntry>,
      ),
      SyncQueueEntry,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ShipsTableTableManager get ships =>
      $$ShipsTableTableManager(_db, _db.ships);
  $$ShipParticularsTableTableManager get shipParticulars =>
      $$ShipParticularsTableTableManager(_db, _db.shipParticulars);
  $$SurveyRecordsTableTableManager get surveyRecords =>
      $$SurveyRecordsTableTableManager(_db, _db.surveyRecords);
  $$DraftReadingsTableTableManager get draftReadings =>
      $$DraftReadingsTableTableManager(_db, _db.draftReadings);
  $$DraftReadingObservationsTableTableManager get draftReadingObservations =>
      $$DraftReadingObservationsTableTableManager(
        _db,
        _db.draftReadingObservations,
      );
  $$DraftReadingReviewEventsTableTableManager get draftReadingReviewEvents =>
      $$DraftReadingReviewEventsTableTableManager(
        _db,
        _db.draftReadingReviewEvents,
      );
  $$SyncQueueEntriesTableTableManager get syncQueueEntries =>
      $$SyncQueueEntriesTableTableManager(_db, _db.syncQueueEntries);
}
