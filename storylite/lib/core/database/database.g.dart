// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $StoreTable extends Store with TableInfo<$StoreTable, StoreData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoreTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _storeTypeMeta = const VerificationMeta(
    'storeType',
  );
  @override
  late final GeneratedColumn<String> storeType = GeneratedColumn<String>(
    'store_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, storeType, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'store';
  @override
  VerificationContext validateIntegrity(
    Insertable<StoreData> instance, {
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
    if (data.containsKey('store_type')) {
      context.handle(
        _storeTypeMeta,
        storeType.isAcceptableOrUnknown(data['store_type']!, _storeTypeMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  StoreData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoreData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      storeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_type'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $StoreTable createAlias(String alias) {
    return $StoreTable(attachedDatabase, alias);
  }
}

class StoreData extends DataClass implements Insertable<StoreData> {
  final String id;
  final String name;
  final String? storeType;
  final DateTime createdAt;
  const StoreData({
    required this.id,
    required this.name,
    this.storeType,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || storeType != null) {
      map['store_type'] = Variable<String>(storeType);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  StoreCompanion toCompanion(bool nullToAbsent) {
    return StoreCompanion(
      id: Value(id),
      name: Value(name),
      storeType: storeType == null && nullToAbsent
          ? const Value.absent()
          : Value(storeType),
      createdAt: Value(createdAt),
    );
  }

  factory StoreData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoreData(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      storeType: serializer.fromJson<String?>(json['storeType']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'storeType': serializer.toJson<String?>(storeType),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  StoreData copyWith({
    String? id,
    String? name,
    Value<String?> storeType = const Value.absent(),
    DateTime? createdAt,
  }) => StoreData(
    id: id ?? this.id,
    name: name ?? this.name,
    storeType: storeType.present ? storeType.value : this.storeType,
    createdAt: createdAt ?? this.createdAt,
  );
  StoreData copyWithCompanion(StoreCompanion data) {
    return StoreData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      storeType: data.storeType.present ? data.storeType.value : this.storeType,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoreData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('storeType: $storeType, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, storeType, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoreData &&
          other.id == this.id &&
          other.name == this.name &&
          other.storeType == this.storeType &&
          other.createdAt == this.createdAt);
}

class StoreCompanion extends UpdateCompanion<StoreData> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> storeType;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const StoreCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.storeType = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoreCompanion.insert({
    required String id,
    required String name,
    this.storeType = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name);
  static Insertable<StoreData> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? storeType,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (storeType != null) 'store_type': storeType,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoreCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? storeType,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return StoreCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      storeType: storeType ?? this.storeType,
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
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (storeType.present) {
      map['store_type'] = Variable<String>(storeType.value);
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
    return (StringBuffer('StoreCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('storeType: $storeType, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UserTable extends User with TableInfo<$UserTable, UserData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _saltMeta = const VerificationMeta('salt');
  @override
  late final GeneratedColumn<String> salt = GeneratedColumn<String>(
    'salt',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    pinHash,
    salt,
    role,
    phone,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserData> instance, {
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
    if (data.containsKey('pin_hash')) {
      context.handle(
        _pinHashMeta,
        pinHash.isAcceptableOrUnknown(data['pin_hash']!, _pinHashMeta),
      );
    } else if (isInserting) {
      context.missing(_pinHashMeta);
    }
    if (data.containsKey('salt')) {
      context.handle(
        _saltMeta,
        salt.isAcceptableOrUnknown(data['salt']!, _saltMeta),
      );
    } else if (isInserting) {
      context.missing(_saltMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  UserData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      pinHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pin_hash'],
      )!,
      salt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}salt'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $UserTable createAlias(String alias) {
    return $UserTable(attachedDatabase, alias);
  }
}

class UserData extends DataClass implements Insertable<UserData> {
  final String id;
  final String name;
  final String pinHash;
  final String salt;
  final String role;
  final String? phone;
  final DateTime createdAt;
  const UserData({
    required this.id,
    required this.name,
    required this.pinHash,
    required this.salt,
    required this.role,
    this.phone,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['pin_hash'] = Variable<String>(pinHash);
    map['salt'] = Variable<String>(salt);
    map['role'] = Variable<String>(role);
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  UserCompanion toCompanion(bool nullToAbsent) {
    return UserCompanion(
      id: Value(id),
      name: Value(name),
      pinHash: Value(pinHash),
      salt: Value(salt),
      role: Value(role),
      phone: phone == null && nullToAbsent
          ? const Value.absent()
          : Value(phone),
      createdAt: Value(createdAt),
    );
  }

  factory UserData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserData(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      pinHash: serializer.fromJson<String>(json['pinHash']),
      salt: serializer.fromJson<String>(json['salt']),
      role: serializer.fromJson<String>(json['role']),
      phone: serializer.fromJson<String?>(json['phone']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'pinHash': serializer.toJson<String>(pinHash),
      'salt': serializer.toJson<String>(salt),
      'role': serializer.toJson<String>(role),
      'phone': serializer.toJson<String?>(phone),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  UserData copyWith({
    String? id,
    String? name,
    String? pinHash,
    String? salt,
    String? role,
    Value<String?> phone = const Value.absent(),
    DateTime? createdAt,
  }) => UserData(
    id: id ?? this.id,
    name: name ?? this.name,
    pinHash: pinHash ?? this.pinHash,
    salt: salt ?? this.salt,
    role: role ?? this.role,
    phone: phone.present ? phone.value : this.phone,
    createdAt: createdAt ?? this.createdAt,
  );
  UserData copyWithCompanion(UserCompanion data) {
    return UserData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      pinHash: data.pinHash.present ? data.pinHash.value : this.pinHash,
      salt: data.salt.present ? data.salt.value : this.salt,
      role: data.role.present ? data.role.value : this.role,
      phone: data.phone.present ? data.phone.value : this.phone,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('pinHash: $pinHash, ')
          ..write('salt: $salt, ')
          ..write('role: $role, ')
          ..write('phone: $phone, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, pinHash, salt, role, phone, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserData &&
          other.id == this.id &&
          other.name == this.name &&
          other.pinHash == this.pinHash &&
          other.salt == this.salt &&
          other.role == this.role &&
          other.phone == this.phone &&
          other.createdAt == this.createdAt);
}

class UserCompanion extends UpdateCompanion<UserData> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> pinHash;
  final Value<String> salt;
  final Value<String> role;
  final Value<String?> phone;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const UserCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.pinHash = const Value.absent(),
    this.salt = const Value.absent(),
    this.role = const Value.absent(),
    this.phone = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserCompanion.insert({
    required String id,
    required String name,
    required String pinHash,
    required String salt,
    required String role,
    this.phone = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       pinHash = Value(pinHash),
       salt = Value(salt),
       role = Value(role);
  static Insertable<UserData> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? pinHash,
    Expression<String>? salt,
    Expression<String>? role,
    Expression<String>? phone,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (pinHash != null) 'pin_hash': pinHash,
      if (salt != null) 'salt': salt,
      if (role != null) 'role': role,
      if (phone != null) 'phone': phone,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? pinHash,
    Value<String>? salt,
    Value<String>? role,
    Value<String?>? phone,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return UserCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      pinHash: pinHash ?? this.pinHash,
      salt: salt ?? this.salt,
      role: role ?? this.role,
      phone: phone ?? this.phone,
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
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (pinHash.present) {
      map['pin_hash'] = Variable<String>(pinHash.value);
    }
    if (salt.present) {
      map['salt'] = Variable<String>(salt.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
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
    return (StringBuffer('UserCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('pinHash: $pinHash, ')
          ..write('salt: $salt, ')
          ..write('role: $role, ')
          ..write('phone: $phone, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ItemCategoryTable extends ItemCategory
    with TableInfo<$ItemCategoryTable, ItemCategoryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ItemCategoryTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _createdByMeta = const VerificationMeta(
    'createdBy',
  );
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
    'created_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdByNameMeta = const VerificationMeta(
    'createdByName',
  );
  @override
  late final GeneratedColumn<String> createdByName = GeneratedColumn<String>(
    'created_by_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    sortOrder,
    createdAt,
    createdBy,
    createdByName,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'item_category';
  @override
  VerificationContext validateIntegrity(
    Insertable<ItemCategoryData> instance, {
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
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    }
    if (data.containsKey('created_by_name')) {
      context.handle(
        _createdByNameMeta,
        createdByName.isAcceptableOrUnknown(
          data['created_by_name']!,
          _createdByNameMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  ItemCategoryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ItemCategoryData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by'],
      ),
      createdByName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by_name'],
      ),
    );
  }

  @override
  $ItemCategoryTable createAlias(String alias) {
    return $ItemCategoryTable(attachedDatabase, alias);
  }
}

class ItemCategoryData extends DataClass
    implements Insertable<ItemCategoryData> {
  final String id;
  final String name;
  final int sortOrder;
  final DateTime createdAt;
  final String? createdBy;
  final String? createdByName;
  const ItemCategoryData({
    required this.id,
    required this.name,
    required this.sortOrder,
    required this.createdAt,
    this.createdBy,
    this.createdByName,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || createdBy != null) {
      map['created_by'] = Variable<String>(createdBy);
    }
    if (!nullToAbsent || createdByName != null) {
      map['created_by_name'] = Variable<String>(createdByName);
    }
    return map;
  }

  ItemCategoryCompanion toCompanion(bool nullToAbsent) {
    return ItemCategoryCompanion(
      id: Value(id),
      name: Value(name),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
      createdBy: createdBy == null && nullToAbsent
          ? const Value.absent()
          : Value(createdBy),
      createdByName: createdByName == null && nullToAbsent
          ? const Value.absent()
          : Value(createdByName),
    );
  }

  factory ItemCategoryData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ItemCategoryData(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      createdBy: serializer.fromJson<String?>(json['createdBy']),
      createdByName: serializer.fromJson<String?>(json['createdByName']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'createdBy': serializer.toJson<String?>(createdBy),
      'createdByName': serializer.toJson<String?>(createdByName),
    };
  }

  ItemCategoryData copyWith({
    String? id,
    String? name,
    int? sortOrder,
    DateTime? createdAt,
    Value<String?> createdBy = const Value.absent(),
    Value<String?> createdByName = const Value.absent(),
  }) => ItemCategoryData(
    id: id ?? this.id,
    name: name ?? this.name,
    sortOrder: sortOrder ?? this.sortOrder,
    createdAt: createdAt ?? this.createdAt,
    createdBy: createdBy.present ? createdBy.value : this.createdBy,
    createdByName: createdByName.present
        ? createdByName.value
        : this.createdByName,
  );
  ItemCategoryData copyWithCompanion(ItemCategoryCompanion data) {
    return ItemCategoryData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      createdByName: data.createdByName.present
          ? data.createdByName.value
          : this.createdByName,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ItemCategoryData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdByName: $createdByName')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, sortOrder, createdAt, createdBy, createdByName);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ItemCategoryData &&
          other.id == this.id &&
          other.name == this.name &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt &&
          other.createdBy == this.createdBy &&
          other.createdByName == this.createdByName);
}

class ItemCategoryCompanion extends UpdateCompanion<ItemCategoryData> {
  final Value<String> id;
  final Value<String> name;
  final Value<int> sortOrder;
  final Value<DateTime> createdAt;
  final Value<String?> createdBy;
  final Value<String?> createdByName;
  final Value<int> rowid;
  const ItemCategoryCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdByName = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ItemCategoryCompanion.insert({
    required String id,
    required String name,
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdByName = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name);
  static Insertable<ItemCategoryData> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? sortOrder,
    Expression<DateTime>? createdAt,
    Expression<String>? createdBy,
    Expression<String>? createdByName,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (createdBy != null) 'created_by': createdBy,
      if (createdByName != null) 'created_by_name': createdByName,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ItemCategoryCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<int>? sortOrder,
    Value<DateTime>? createdAt,
    Value<String?>? createdBy,
    Value<String?>? createdByName,
    Value<int>? rowid,
  }) {
    return ItemCategoryCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      createdBy: createdBy ?? this.createdBy,
      createdByName: createdByName ?? this.createdByName,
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
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (createdByName.present) {
      map['created_by_name'] = Variable<String>(createdByName.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItemCategoryCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdByName: $createdByName, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UnitTable extends Unit with TableInfo<$UnitTable, UnitData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UnitTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _symbolMeta = const VerificationMeta('symbol');
  @override
  late final GeneratedColumn<String> symbol = GeneratedColumn<String>(
    'symbol',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _allowsDecimalsMeta = const VerificationMeta(
    'allowsDecimals',
  );
  @override
  late final GeneratedColumn<bool> allowsDecimals = GeneratedColumn<bool>(
    'allows_decimals',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("allows_decimals" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isPresetMeta = const VerificationMeta(
    'isPreset',
  );
  @override
  late final GeneratedColumn<bool> isPreset = GeneratedColumn<bool>(
    'is_preset',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_preset" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _createdByMeta = const VerificationMeta(
    'createdBy',
  );
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
    'created_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdByNameMeta = const VerificationMeta(
    'createdByName',
  );
  @override
  late final GeneratedColumn<String> createdByName = GeneratedColumn<String>(
    'created_by_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    symbol,
    allowsDecimals,
    isPreset,
    createdAt,
    createdBy,
    createdByName,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'unit';
  @override
  VerificationContext validateIntegrity(
    Insertable<UnitData> instance, {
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
    if (data.containsKey('symbol')) {
      context.handle(
        _symbolMeta,
        symbol.isAcceptableOrUnknown(data['symbol']!, _symbolMeta),
      );
    } else if (isInserting) {
      context.missing(_symbolMeta);
    }
    if (data.containsKey('allows_decimals')) {
      context.handle(
        _allowsDecimalsMeta,
        allowsDecimals.isAcceptableOrUnknown(
          data['allows_decimals']!,
          _allowsDecimalsMeta,
        ),
      );
    }
    if (data.containsKey('is_preset')) {
      context.handle(
        _isPresetMeta,
        isPreset.isAcceptableOrUnknown(data['is_preset']!, _isPresetMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    }
    if (data.containsKey('created_by_name')) {
      context.handle(
        _createdByNameMeta,
        createdByName.isAcceptableOrUnknown(
          data['created_by_name']!,
          _createdByNameMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  UnitData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UnitData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      symbol: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}symbol'],
      )!,
      allowsDecimals: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}allows_decimals'],
      )!,
      isPreset: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_preset'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by'],
      ),
      createdByName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by_name'],
      ),
    );
  }

  @override
  $UnitTable createAlias(String alias) {
    return $UnitTable(attachedDatabase, alias);
  }
}

class UnitData extends DataClass implements Insertable<UnitData> {
  final String id;
  final String name;
  final String symbol;
  final bool allowsDecimals;
  final bool isPreset;
  final DateTime createdAt;
  final String? createdBy;
  final String? createdByName;
  const UnitData({
    required this.id,
    required this.name,
    required this.symbol,
    required this.allowsDecimals,
    required this.isPreset,
    required this.createdAt,
    this.createdBy,
    this.createdByName,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['symbol'] = Variable<String>(symbol);
    map['allows_decimals'] = Variable<bool>(allowsDecimals);
    map['is_preset'] = Variable<bool>(isPreset);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || createdBy != null) {
      map['created_by'] = Variable<String>(createdBy);
    }
    if (!nullToAbsent || createdByName != null) {
      map['created_by_name'] = Variable<String>(createdByName);
    }
    return map;
  }

  UnitCompanion toCompanion(bool nullToAbsent) {
    return UnitCompanion(
      id: Value(id),
      name: Value(name),
      symbol: Value(symbol),
      allowsDecimals: Value(allowsDecimals),
      isPreset: Value(isPreset),
      createdAt: Value(createdAt),
      createdBy: createdBy == null && nullToAbsent
          ? const Value.absent()
          : Value(createdBy),
      createdByName: createdByName == null && nullToAbsent
          ? const Value.absent()
          : Value(createdByName),
    );
  }

  factory UnitData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UnitData(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      symbol: serializer.fromJson<String>(json['symbol']),
      allowsDecimals: serializer.fromJson<bool>(json['allowsDecimals']),
      isPreset: serializer.fromJson<bool>(json['isPreset']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      createdBy: serializer.fromJson<String?>(json['createdBy']),
      createdByName: serializer.fromJson<String?>(json['createdByName']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'symbol': serializer.toJson<String>(symbol),
      'allowsDecimals': serializer.toJson<bool>(allowsDecimals),
      'isPreset': serializer.toJson<bool>(isPreset),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'createdBy': serializer.toJson<String?>(createdBy),
      'createdByName': serializer.toJson<String?>(createdByName),
    };
  }

  UnitData copyWith({
    String? id,
    String? name,
    String? symbol,
    bool? allowsDecimals,
    bool? isPreset,
    DateTime? createdAt,
    Value<String?> createdBy = const Value.absent(),
    Value<String?> createdByName = const Value.absent(),
  }) => UnitData(
    id: id ?? this.id,
    name: name ?? this.name,
    symbol: symbol ?? this.symbol,
    allowsDecimals: allowsDecimals ?? this.allowsDecimals,
    isPreset: isPreset ?? this.isPreset,
    createdAt: createdAt ?? this.createdAt,
    createdBy: createdBy.present ? createdBy.value : this.createdBy,
    createdByName: createdByName.present
        ? createdByName.value
        : this.createdByName,
  );
  UnitData copyWithCompanion(UnitCompanion data) {
    return UnitData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      symbol: data.symbol.present ? data.symbol.value : this.symbol,
      allowsDecimals: data.allowsDecimals.present
          ? data.allowsDecimals.value
          : this.allowsDecimals,
      isPreset: data.isPreset.present ? data.isPreset.value : this.isPreset,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      createdByName: data.createdByName.present
          ? data.createdByName.value
          : this.createdByName,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UnitData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('symbol: $symbol, ')
          ..write('allowsDecimals: $allowsDecimals, ')
          ..write('isPreset: $isPreset, ')
          ..write('createdAt: $createdAt, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdByName: $createdByName')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    symbol,
    allowsDecimals,
    isPreset,
    createdAt,
    createdBy,
    createdByName,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UnitData &&
          other.id == this.id &&
          other.name == this.name &&
          other.symbol == this.symbol &&
          other.allowsDecimals == this.allowsDecimals &&
          other.isPreset == this.isPreset &&
          other.createdAt == this.createdAt &&
          other.createdBy == this.createdBy &&
          other.createdByName == this.createdByName);
}

class UnitCompanion extends UpdateCompanion<UnitData> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> symbol;
  final Value<bool> allowsDecimals;
  final Value<bool> isPreset;
  final Value<DateTime> createdAt;
  final Value<String?> createdBy;
  final Value<String?> createdByName;
  final Value<int> rowid;
  const UnitCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.symbol = const Value.absent(),
    this.allowsDecimals = const Value.absent(),
    this.isPreset = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdByName = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UnitCompanion.insert({
    required String id,
    required String name,
    required String symbol,
    this.allowsDecimals = const Value.absent(),
    this.isPreset = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdByName = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       symbol = Value(symbol);
  static Insertable<UnitData> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? symbol,
    Expression<bool>? allowsDecimals,
    Expression<bool>? isPreset,
    Expression<DateTime>? createdAt,
    Expression<String>? createdBy,
    Expression<String>? createdByName,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (symbol != null) 'symbol': symbol,
      if (allowsDecimals != null) 'allows_decimals': allowsDecimals,
      if (isPreset != null) 'is_preset': isPreset,
      if (createdAt != null) 'created_at': createdAt,
      if (createdBy != null) 'created_by': createdBy,
      if (createdByName != null) 'created_by_name': createdByName,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UnitCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? symbol,
    Value<bool>? allowsDecimals,
    Value<bool>? isPreset,
    Value<DateTime>? createdAt,
    Value<String?>? createdBy,
    Value<String?>? createdByName,
    Value<int>? rowid,
  }) {
    return UnitCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      symbol: symbol ?? this.symbol,
      allowsDecimals: allowsDecimals ?? this.allowsDecimals,
      isPreset: isPreset ?? this.isPreset,
      createdAt: createdAt ?? this.createdAt,
      createdBy: createdBy ?? this.createdBy,
      createdByName: createdByName ?? this.createdByName,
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
    if (symbol.present) {
      map['symbol'] = Variable<String>(symbol.value);
    }
    if (allowsDecimals.present) {
      map['allows_decimals'] = Variable<bool>(allowsDecimals.value);
    }
    if (isPreset.present) {
      map['is_preset'] = Variable<bool>(isPreset.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (createdByName.present) {
      map['created_by_name'] = Variable<String>(createdByName.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UnitCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('symbol: $symbol, ')
          ..write('allowsDecimals: $allowsDecimals, ')
          ..write('isPreset: $isPreset, ')
          ..write('createdAt: $createdAt, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdByName: $createdByName, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ItemTable extends Item with TableInfo<$ItemTable, ItemData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ItemTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _unitIdMeta = const VerificationMeta('unitId');
  @override
  late final GeneratedColumn<String> unitId = GeneratedColumn<String>(
    'unit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _costPriceMeta = const VerificationMeta(
    'costPrice',
  );
  @override
  late final GeneratedColumn<int> costPrice = GeneratedColumn<int>(
    'cost_price',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sellingPriceMeta = const VerificationMeta(
    'sellingPrice',
  );
  @override
  late final GeneratedColumn<int> sellingPrice = GeneratedColumn<int>(
    'selling_price',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _allowPriceOverrideMeta =
      const VerificationMeta('allowPriceOverride');
  @override
  late final GeneratedColumn<bool> allowPriceOverride = GeneratedColumn<bool>(
    'allow_price_override',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("allow_price_override" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lowStockThresholdMeta = const VerificationMeta(
    'lowStockThreshold',
  );
  @override
  late final GeneratedColumn<int> lowStockThreshold = GeneratedColumn<int>(
    'low_stock_threshold',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _hasExpiryDateMeta = const VerificationMeta(
    'hasExpiryDate',
  );
  @override
  late final GeneratedColumn<bool> hasExpiryDate = GeneratedColumn<bool>(
    'has_expiry_date',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_expiry_date" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _createdByMeta = const VerificationMeta(
    'createdBy',
  );
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
    'created_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdByNameMeta = const VerificationMeta(
    'createdByName',
  );
  @override
  late final GeneratedColumn<String> createdByName = GeneratedColumn<String>(
    'created_by_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    description,
    categoryId,
    unitId,
    costPrice,
    sellingPrice,
    allowPriceOverride,
    lowStockThreshold,
    isActive,
    hasExpiryDate,
    createdAt,
    createdBy,
    createdByName,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'item';
  @override
  VerificationContext validateIntegrity(
    Insertable<ItemData> instance, {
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
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('unit_id')) {
      context.handle(
        _unitIdMeta,
        unitId.isAcceptableOrUnknown(data['unit_id']!, _unitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_unitIdMeta);
    }
    if (data.containsKey('cost_price')) {
      context.handle(
        _costPriceMeta,
        costPrice.isAcceptableOrUnknown(data['cost_price']!, _costPriceMeta),
      );
    } else if (isInserting) {
      context.missing(_costPriceMeta);
    }
    if (data.containsKey('selling_price')) {
      context.handle(
        _sellingPriceMeta,
        sellingPrice.isAcceptableOrUnknown(
          data['selling_price']!,
          _sellingPriceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sellingPriceMeta);
    }
    if (data.containsKey('allow_price_override')) {
      context.handle(
        _allowPriceOverrideMeta,
        allowPriceOverride.isAcceptableOrUnknown(
          data['allow_price_override']!,
          _allowPriceOverrideMeta,
        ),
      );
    }
    if (data.containsKey('low_stock_threshold')) {
      context.handle(
        _lowStockThresholdMeta,
        lowStockThreshold.isAcceptableOrUnknown(
          data['low_stock_threshold']!,
          _lowStockThresholdMeta,
        ),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('has_expiry_date')) {
      context.handle(
        _hasExpiryDateMeta,
        hasExpiryDate.isAcceptableOrUnknown(
          data['has_expiry_date']!,
          _hasExpiryDateMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    }
    if (data.containsKey('created_by_name')) {
      context.handle(
        _createdByNameMeta,
        createdByName.isAcceptableOrUnknown(
          data['created_by_name']!,
          _createdByNameMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  ItemData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ItemData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      ),
      unitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_id'],
      )!,
      costPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cost_price'],
      )!,
      sellingPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}selling_price'],
      )!,
      allowPriceOverride: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}allow_price_override'],
      )!,
      lowStockThreshold: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}low_stock_threshold'],
      ),
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      hasExpiryDate: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_expiry_date'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by'],
      ),
      createdByName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by_name'],
      ),
    );
  }

  @override
  $ItemTable createAlias(String alias) {
    return $ItemTable(attachedDatabase, alias);
  }
}

class ItemData extends DataClass implements Insertable<ItemData> {
  final String id;
  final String name;
  final String? description;
  final String? categoryId;
  final String unitId;
  final int costPrice;
  final int sellingPrice;
  final bool allowPriceOverride;
  final int? lowStockThreshold;
  final bool isActive;
  final bool hasExpiryDate;
  final DateTime createdAt;
  final String? createdBy;
  final String? createdByName;
  const ItemData({
    required this.id,
    required this.name,
    this.description,
    this.categoryId,
    required this.unitId,
    required this.costPrice,
    required this.sellingPrice,
    required this.allowPriceOverride,
    this.lowStockThreshold,
    required this.isActive,
    required this.hasExpiryDate,
    required this.createdAt,
    this.createdBy,
    this.createdByName,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    map['unit_id'] = Variable<String>(unitId);
    map['cost_price'] = Variable<int>(costPrice);
    map['selling_price'] = Variable<int>(sellingPrice);
    map['allow_price_override'] = Variable<bool>(allowPriceOverride);
    if (!nullToAbsent || lowStockThreshold != null) {
      map['low_stock_threshold'] = Variable<int>(lowStockThreshold);
    }
    map['is_active'] = Variable<bool>(isActive);
    map['has_expiry_date'] = Variable<bool>(hasExpiryDate);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || createdBy != null) {
      map['created_by'] = Variable<String>(createdBy);
    }
    if (!nullToAbsent || createdByName != null) {
      map['created_by_name'] = Variable<String>(createdByName);
    }
    return map;
  }

  ItemCompanion toCompanion(bool nullToAbsent) {
    return ItemCompanion(
      id: Value(id),
      name: Value(name),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      unitId: Value(unitId),
      costPrice: Value(costPrice),
      sellingPrice: Value(sellingPrice),
      allowPriceOverride: Value(allowPriceOverride),
      lowStockThreshold: lowStockThreshold == null && nullToAbsent
          ? const Value.absent()
          : Value(lowStockThreshold),
      isActive: Value(isActive),
      hasExpiryDate: Value(hasExpiryDate),
      createdAt: Value(createdAt),
      createdBy: createdBy == null && nullToAbsent
          ? const Value.absent()
          : Value(createdBy),
      createdByName: createdByName == null && nullToAbsent
          ? const Value.absent()
          : Value(createdByName),
    );
  }

  factory ItemData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ItemData(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String?>(json['description']),
      categoryId: serializer.fromJson<String?>(json['categoryId']),
      unitId: serializer.fromJson<String>(json['unitId']),
      costPrice: serializer.fromJson<int>(json['costPrice']),
      sellingPrice: serializer.fromJson<int>(json['sellingPrice']),
      allowPriceOverride: serializer.fromJson<bool>(json['allowPriceOverride']),
      lowStockThreshold: serializer.fromJson<int?>(json['lowStockThreshold']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      hasExpiryDate: serializer.fromJson<bool>(json['hasExpiryDate']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      createdBy: serializer.fromJson<String?>(json['createdBy']),
      createdByName: serializer.fromJson<String?>(json['createdByName']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String?>(description),
      'categoryId': serializer.toJson<String?>(categoryId),
      'unitId': serializer.toJson<String>(unitId),
      'costPrice': serializer.toJson<int>(costPrice),
      'sellingPrice': serializer.toJson<int>(sellingPrice),
      'allowPriceOverride': serializer.toJson<bool>(allowPriceOverride),
      'lowStockThreshold': serializer.toJson<int?>(lowStockThreshold),
      'isActive': serializer.toJson<bool>(isActive),
      'hasExpiryDate': serializer.toJson<bool>(hasExpiryDate),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'createdBy': serializer.toJson<String?>(createdBy),
      'createdByName': serializer.toJson<String?>(createdByName),
    };
  }

  ItemData copyWith({
    String? id,
    String? name,
    Value<String?> description = const Value.absent(),
    Value<String?> categoryId = const Value.absent(),
    String? unitId,
    int? costPrice,
    int? sellingPrice,
    bool? allowPriceOverride,
    Value<int?> lowStockThreshold = const Value.absent(),
    bool? isActive,
    bool? hasExpiryDate,
    DateTime? createdAt,
    Value<String?> createdBy = const Value.absent(),
    Value<String?> createdByName = const Value.absent(),
  }) => ItemData(
    id: id ?? this.id,
    name: name ?? this.name,
    description: description.present ? description.value : this.description,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    unitId: unitId ?? this.unitId,
    costPrice: costPrice ?? this.costPrice,
    sellingPrice: sellingPrice ?? this.sellingPrice,
    allowPriceOverride: allowPriceOverride ?? this.allowPriceOverride,
    lowStockThreshold: lowStockThreshold.present
        ? lowStockThreshold.value
        : this.lowStockThreshold,
    isActive: isActive ?? this.isActive,
    hasExpiryDate: hasExpiryDate ?? this.hasExpiryDate,
    createdAt: createdAt ?? this.createdAt,
    createdBy: createdBy.present ? createdBy.value : this.createdBy,
    createdByName: createdByName.present
        ? createdByName.value
        : this.createdByName,
  );
  ItemData copyWithCompanion(ItemCompanion data) {
    return ItemData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      unitId: data.unitId.present ? data.unitId.value : this.unitId,
      costPrice: data.costPrice.present ? data.costPrice.value : this.costPrice,
      sellingPrice: data.sellingPrice.present
          ? data.sellingPrice.value
          : this.sellingPrice,
      allowPriceOverride: data.allowPriceOverride.present
          ? data.allowPriceOverride.value
          : this.allowPriceOverride,
      lowStockThreshold: data.lowStockThreshold.present
          ? data.lowStockThreshold.value
          : this.lowStockThreshold,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      hasExpiryDate: data.hasExpiryDate.present
          ? data.hasExpiryDate.value
          : this.hasExpiryDate,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      createdByName: data.createdByName.present
          ? data.createdByName.value
          : this.createdByName,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ItemData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('categoryId: $categoryId, ')
          ..write('unitId: $unitId, ')
          ..write('costPrice: $costPrice, ')
          ..write('sellingPrice: $sellingPrice, ')
          ..write('allowPriceOverride: $allowPriceOverride, ')
          ..write('lowStockThreshold: $lowStockThreshold, ')
          ..write('isActive: $isActive, ')
          ..write('hasExpiryDate: $hasExpiryDate, ')
          ..write('createdAt: $createdAt, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdByName: $createdByName')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    description,
    categoryId,
    unitId,
    costPrice,
    sellingPrice,
    allowPriceOverride,
    lowStockThreshold,
    isActive,
    hasExpiryDate,
    createdAt,
    createdBy,
    createdByName,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ItemData &&
          other.id == this.id &&
          other.name == this.name &&
          other.description == this.description &&
          other.categoryId == this.categoryId &&
          other.unitId == this.unitId &&
          other.costPrice == this.costPrice &&
          other.sellingPrice == this.sellingPrice &&
          other.allowPriceOverride == this.allowPriceOverride &&
          other.lowStockThreshold == this.lowStockThreshold &&
          other.isActive == this.isActive &&
          other.hasExpiryDate == this.hasExpiryDate &&
          other.createdAt == this.createdAt &&
          other.createdBy == this.createdBy &&
          other.createdByName == this.createdByName);
}

class ItemCompanion extends UpdateCompanion<ItemData> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> description;
  final Value<String?> categoryId;
  final Value<String> unitId;
  final Value<int> costPrice;
  final Value<int> sellingPrice;
  final Value<bool> allowPriceOverride;
  final Value<int?> lowStockThreshold;
  final Value<bool> isActive;
  final Value<bool> hasExpiryDate;
  final Value<DateTime> createdAt;
  final Value<String?> createdBy;
  final Value<String?> createdByName;
  final Value<int> rowid;
  const ItemCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.unitId = const Value.absent(),
    this.costPrice = const Value.absent(),
    this.sellingPrice = const Value.absent(),
    this.allowPriceOverride = const Value.absent(),
    this.lowStockThreshold = const Value.absent(),
    this.isActive = const Value.absent(),
    this.hasExpiryDate = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdByName = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ItemCompanion.insert({
    required String id,
    required String name,
    this.description = const Value.absent(),
    this.categoryId = const Value.absent(),
    required String unitId,
    required int costPrice,
    required int sellingPrice,
    this.allowPriceOverride = const Value.absent(),
    this.lowStockThreshold = const Value.absent(),
    this.isActive = const Value.absent(),
    this.hasExpiryDate = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdByName = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       unitId = Value(unitId),
       costPrice = Value(costPrice),
       sellingPrice = Value(sellingPrice);
  static Insertable<ItemData> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? categoryId,
    Expression<String>? unitId,
    Expression<int>? costPrice,
    Expression<int>? sellingPrice,
    Expression<bool>? allowPriceOverride,
    Expression<int>? lowStockThreshold,
    Expression<bool>? isActive,
    Expression<bool>? hasExpiryDate,
    Expression<DateTime>? createdAt,
    Expression<String>? createdBy,
    Expression<String>? createdByName,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (categoryId != null) 'category_id': categoryId,
      if (unitId != null) 'unit_id': unitId,
      if (costPrice != null) 'cost_price': costPrice,
      if (sellingPrice != null) 'selling_price': sellingPrice,
      if (allowPriceOverride != null)
        'allow_price_override': allowPriceOverride,
      if (lowStockThreshold != null) 'low_stock_threshold': lowStockThreshold,
      if (isActive != null) 'is_active': isActive,
      if (hasExpiryDate != null) 'has_expiry_date': hasExpiryDate,
      if (createdAt != null) 'created_at': createdAt,
      if (createdBy != null) 'created_by': createdBy,
      if (createdByName != null) 'created_by_name': createdByName,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ItemCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? description,
    Value<String?>? categoryId,
    Value<String>? unitId,
    Value<int>? costPrice,
    Value<int>? sellingPrice,
    Value<bool>? allowPriceOverride,
    Value<int?>? lowStockThreshold,
    Value<bool>? isActive,
    Value<bool>? hasExpiryDate,
    Value<DateTime>? createdAt,
    Value<String?>? createdBy,
    Value<String?>? createdByName,
    Value<int>? rowid,
  }) {
    return ItemCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      categoryId: categoryId ?? this.categoryId,
      unitId: unitId ?? this.unitId,
      costPrice: costPrice ?? this.costPrice,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      allowPriceOverride: allowPriceOverride ?? this.allowPriceOverride,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      isActive: isActive ?? this.isActive,
      hasExpiryDate: hasExpiryDate ?? this.hasExpiryDate,
      createdAt: createdAt ?? this.createdAt,
      createdBy: createdBy ?? this.createdBy,
      createdByName: createdByName ?? this.createdByName,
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
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (unitId.present) {
      map['unit_id'] = Variable<String>(unitId.value);
    }
    if (costPrice.present) {
      map['cost_price'] = Variable<int>(costPrice.value);
    }
    if (sellingPrice.present) {
      map['selling_price'] = Variable<int>(sellingPrice.value);
    }
    if (allowPriceOverride.present) {
      map['allow_price_override'] = Variable<bool>(allowPriceOverride.value);
    }
    if (lowStockThreshold.present) {
      map['low_stock_threshold'] = Variable<int>(lowStockThreshold.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (hasExpiryDate.present) {
      map['has_expiry_date'] = Variable<bool>(hasExpiryDate.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (createdByName.present) {
      map['created_by_name'] = Variable<String>(createdByName.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItemCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('categoryId: $categoryId, ')
          ..write('unitId: $unitId, ')
          ..write('costPrice: $costPrice, ')
          ..write('sellingPrice: $sellingPrice, ')
          ..write('allowPriceOverride: $allowPriceOverride, ')
          ..write('lowStockThreshold: $lowStockThreshold, ')
          ..write('isActive: $isActive, ')
          ..write('hasExpiryDate: $hasExpiryDate, ')
          ..write('createdAt: $createdAt, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdByName: $createdByName, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings with TableInfo<$SettingsTable, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Setting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class Setting extends DataClass implements Insertable<Setting> {
  final String key;
  final String value;
  const Setting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(key: Value(key), value: Value(value));
  }

  factory Setting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  Setting copyWith({String? key, String? value}) =>
      Setting(key: key ?? this.key, value: value ?? this.value);
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Setting && other.key == this.key && other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<Setting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DeviceSequenceTable extends DeviceSequence
    with TableInfo<$DeviceSequenceTable, DeviceSequenceData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DeviceSequenceTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<int> deviceId = GeneratedColumn<int>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  static const VerificationMeta _lastSequenceMeta = const VerificationMeta(
    'lastSequence',
  );
  @override
  late final GeneratedColumn<int> lastSequence = GeneratedColumn<int>(
    'last_sequence',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [deviceId, entityType, lastSequence];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'device_sequence';
  @override
  VerificationContext validateIntegrity(
    Insertable<DeviceSequenceData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
        _entityTypeMeta,
        entityType.isAcceptableOrUnknown(data['entity_type']!, _entityTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('last_sequence')) {
      context.handle(
        _lastSequenceMeta,
        lastSequence.isAcceptableOrUnknown(
          data['last_sequence']!,
          _lastSequenceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastSequenceMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {deviceId, entityType};
  @override
  DeviceSequenceData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeviceSequenceData(
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}device_id'],
      )!,
      entityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_type'],
      )!,
      lastSequence: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_sequence'],
      )!,
    );
  }

  @override
  $DeviceSequenceTable createAlias(String alias) {
    return $DeviceSequenceTable(attachedDatabase, alias);
  }
}

class DeviceSequenceData extends DataClass
    implements Insertable<DeviceSequenceData> {
  final int deviceId;
  final String entityType;
  final int lastSequence;
  const DeviceSequenceData({
    required this.deviceId,
    required this.entityType,
    required this.lastSequence,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['device_id'] = Variable<int>(deviceId);
    map['entity_type'] = Variable<String>(entityType);
    map['last_sequence'] = Variable<int>(lastSequence);
    return map;
  }

  DeviceSequenceCompanion toCompanion(bool nullToAbsent) {
    return DeviceSequenceCompanion(
      deviceId: Value(deviceId),
      entityType: Value(entityType),
      lastSequence: Value(lastSequence),
    );
  }

  factory DeviceSequenceData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeviceSequenceData(
      deviceId: serializer.fromJson<int>(json['deviceId']),
      entityType: serializer.fromJson<String>(json['entityType']),
      lastSequence: serializer.fromJson<int>(json['lastSequence']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'deviceId': serializer.toJson<int>(deviceId),
      'entityType': serializer.toJson<String>(entityType),
      'lastSequence': serializer.toJson<int>(lastSequence),
    };
  }

  DeviceSequenceData copyWith({
    int? deviceId,
    String? entityType,
    int? lastSequence,
  }) => DeviceSequenceData(
    deviceId: deviceId ?? this.deviceId,
    entityType: entityType ?? this.entityType,
    lastSequence: lastSequence ?? this.lastSequence,
  );
  DeviceSequenceData copyWithCompanion(DeviceSequenceCompanion data) {
    return DeviceSequenceData(
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      lastSequence: data.lastSequence.present
          ? data.lastSequence.value
          : this.lastSequence,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeviceSequenceData(')
          ..write('deviceId: $deviceId, ')
          ..write('entityType: $entityType, ')
          ..write('lastSequence: $lastSequence')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(deviceId, entityType, lastSequence);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeviceSequenceData &&
          other.deviceId == this.deviceId &&
          other.entityType == this.entityType &&
          other.lastSequence == this.lastSequence);
}

class DeviceSequenceCompanion extends UpdateCompanion<DeviceSequenceData> {
  final Value<int> deviceId;
  final Value<String> entityType;
  final Value<int> lastSequence;
  final Value<int> rowid;
  const DeviceSequenceCompanion({
    this.deviceId = const Value.absent(),
    this.entityType = const Value.absent(),
    this.lastSequence = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DeviceSequenceCompanion.insert({
    required int deviceId,
    required String entityType,
    required int lastSequence,
    this.rowid = const Value.absent(),
  }) : deviceId = Value(deviceId),
       entityType = Value(entityType),
       lastSequence = Value(lastSequence);
  static Insertable<DeviceSequenceData> custom({
    Expression<int>? deviceId,
    Expression<String>? entityType,
    Expression<int>? lastSequence,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (deviceId != null) 'device_id': deviceId,
      if (entityType != null) 'entity_type': entityType,
      if (lastSequence != null) 'last_sequence': lastSequence,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DeviceSequenceCompanion copyWith({
    Value<int>? deviceId,
    Value<String>? entityType,
    Value<int>? lastSequence,
    Value<int>? rowid,
  }) {
    return DeviceSequenceCompanion(
      deviceId: deviceId ?? this.deviceId,
      entityType: entityType ?? this.entityType,
      lastSequence: lastSequence ?? this.lastSequence,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (deviceId.present) {
      map['device_id'] = Variable<int>(deviceId.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (lastSequence.present) {
      map['last_sequence'] = Variable<int>(lastSequence.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DeviceSequenceCompanion(')
          ..write('deviceId: $deviceId, ')
          ..write('entityType: $entityType, ')
          ..write('lastSequence: $lastSequence, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SaleTable extends Sale with TableInfo<$SaleTable, SaleData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SaleTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refNoMeta = const VerificationMeta('refNo');
  @override
  late final GeneratedColumn<String> refNo = GeneratedColumn<String>(
    'ref_no',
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _createdByMeta = const VerificationMeta(
    'createdBy',
  );
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
    'created_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalAmountMeta = const VerificationMeta(
    'totalAmount',
  );
  @override
  late final GeneratedColumn<int> totalAmount = GeneratedColumn<int>(
    'total_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _saleStatusMeta = const VerificationMeta(
    'saleStatus',
  );
  @override
  late final GeneratedColumn<String> saleStatus = GeneratedColumn<String>(
    'sale_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('active'),
  );
  static const VerificationMeta _voidedAtMeta = const VerificationMeta(
    'voidedAt',
  );
  @override
  late final GeneratedColumn<DateTime> voidedAt = GeneratedColumn<DateTime>(
    'voided_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _paymentMethodMeta = const VerificationMeta(
    'paymentMethod',
  );
  @override
  late final GeneratedColumn<String> paymentMethod = GeneratedColumn<String>(
    'payment_method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('cash'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    refNo,
    createdAt,
    createdBy,
    totalAmount,
    saleStatus,
    voidedAt,
    customerId,
    paymentMethod,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sale';
  @override
  VerificationContext validateIntegrity(
    Insertable<SaleData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('ref_no')) {
      context.handle(
        _refNoMeta,
        refNo.isAcceptableOrUnknown(data['ref_no']!, _refNoMeta),
      );
    } else if (isInserting) {
      context.missing(_refNoMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    } else if (isInserting) {
      context.missing(_createdByMeta);
    }
    if (data.containsKey('total_amount')) {
      context.handle(
        _totalAmountMeta,
        totalAmount.isAcceptableOrUnknown(
          data['total_amount']!,
          _totalAmountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalAmountMeta);
    }
    if (data.containsKey('sale_status')) {
      context.handle(
        _saleStatusMeta,
        saleStatus.isAcceptableOrUnknown(data['sale_status']!, _saleStatusMeta),
      );
    }
    if (data.containsKey('voided_at')) {
      context.handle(
        _voidedAtMeta,
        voidedAt.isAcceptableOrUnknown(data['voided_at']!, _voidedAtMeta),
      );
    }
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    }
    if (data.containsKey('payment_method')) {
      context.handle(
        _paymentMethodMeta,
        paymentMethod.isAcceptableOrUnknown(
          data['payment_method']!,
          _paymentMethodMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  SaleData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SaleData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      refNo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ref_no'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by'],
      )!,
      totalAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_amount'],
      )!,
      saleStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sale_status'],
      )!,
      voidedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}voided_at'],
      ),
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_id'],
      ),
      paymentMethod: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payment_method'],
      )!,
    );
  }

  @override
  $SaleTable createAlias(String alias) {
    return $SaleTable(attachedDatabase, alias);
  }
}

class SaleData extends DataClass implements Insertable<SaleData> {
  final String id;
  final String refNo;
  final DateTime createdAt;
  final String createdBy;
  final int totalAmount;
  final String saleStatus;
  final DateTime? voidedAt;
  final String? customerId;
  final String paymentMethod;
  const SaleData({
    required this.id,
    required this.refNo,
    required this.createdAt,
    required this.createdBy,
    required this.totalAmount,
    required this.saleStatus,
    this.voidedAt,
    this.customerId,
    required this.paymentMethod,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['ref_no'] = Variable<String>(refNo);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['created_by'] = Variable<String>(createdBy);
    map['total_amount'] = Variable<int>(totalAmount);
    map['sale_status'] = Variable<String>(saleStatus);
    if (!nullToAbsent || voidedAt != null) {
      map['voided_at'] = Variable<DateTime>(voidedAt);
    }
    if (!nullToAbsent || customerId != null) {
      map['customer_id'] = Variable<String>(customerId);
    }
    map['payment_method'] = Variable<String>(paymentMethod);
    return map;
  }

  SaleCompanion toCompanion(bool nullToAbsent) {
    return SaleCompanion(
      id: Value(id),
      refNo: Value(refNo),
      createdAt: Value(createdAt),
      createdBy: Value(createdBy),
      totalAmount: Value(totalAmount),
      saleStatus: Value(saleStatus),
      voidedAt: voidedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(voidedAt),
      customerId: customerId == null && nullToAbsent
          ? const Value.absent()
          : Value(customerId),
      paymentMethod: Value(paymentMethod),
    );
  }

  factory SaleData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SaleData(
      id: serializer.fromJson<String>(json['id']),
      refNo: serializer.fromJson<String>(json['refNo']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      createdBy: serializer.fromJson<String>(json['createdBy']),
      totalAmount: serializer.fromJson<int>(json['totalAmount']),
      saleStatus: serializer.fromJson<String>(json['saleStatus']),
      voidedAt: serializer.fromJson<DateTime?>(json['voidedAt']),
      customerId: serializer.fromJson<String?>(json['customerId']),
      paymentMethod: serializer.fromJson<String>(json['paymentMethod']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'refNo': serializer.toJson<String>(refNo),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'createdBy': serializer.toJson<String>(createdBy),
      'totalAmount': serializer.toJson<int>(totalAmount),
      'saleStatus': serializer.toJson<String>(saleStatus),
      'voidedAt': serializer.toJson<DateTime?>(voidedAt),
      'customerId': serializer.toJson<String?>(customerId),
      'paymentMethod': serializer.toJson<String>(paymentMethod),
    };
  }

  SaleData copyWith({
    String? id,
    String? refNo,
    DateTime? createdAt,
    String? createdBy,
    int? totalAmount,
    String? saleStatus,
    Value<DateTime?> voidedAt = const Value.absent(),
    Value<String?> customerId = const Value.absent(),
    String? paymentMethod,
  }) => SaleData(
    id: id ?? this.id,
    refNo: refNo ?? this.refNo,
    createdAt: createdAt ?? this.createdAt,
    createdBy: createdBy ?? this.createdBy,
    totalAmount: totalAmount ?? this.totalAmount,
    saleStatus: saleStatus ?? this.saleStatus,
    voidedAt: voidedAt.present ? voidedAt.value : this.voidedAt,
    customerId: customerId.present ? customerId.value : this.customerId,
    paymentMethod: paymentMethod ?? this.paymentMethod,
  );
  SaleData copyWithCompanion(SaleCompanion data) {
    return SaleData(
      id: data.id.present ? data.id.value : this.id,
      refNo: data.refNo.present ? data.refNo.value : this.refNo,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      totalAmount: data.totalAmount.present
          ? data.totalAmount.value
          : this.totalAmount,
      saleStatus: data.saleStatus.present
          ? data.saleStatus.value
          : this.saleStatus,
      voidedAt: data.voidedAt.present ? data.voidedAt.value : this.voidedAt,
      customerId: data.customerId.present
          ? data.customerId.value
          : this.customerId,
      paymentMethod: data.paymentMethod.present
          ? data.paymentMethod.value
          : this.paymentMethod,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SaleData(')
          ..write('id: $id, ')
          ..write('refNo: $refNo, ')
          ..write('createdAt: $createdAt, ')
          ..write('createdBy: $createdBy, ')
          ..write('totalAmount: $totalAmount, ')
          ..write('saleStatus: $saleStatus, ')
          ..write('voidedAt: $voidedAt, ')
          ..write('customerId: $customerId, ')
          ..write('paymentMethod: $paymentMethod')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    refNo,
    createdAt,
    createdBy,
    totalAmount,
    saleStatus,
    voidedAt,
    customerId,
    paymentMethod,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SaleData &&
          other.id == this.id &&
          other.refNo == this.refNo &&
          other.createdAt == this.createdAt &&
          other.createdBy == this.createdBy &&
          other.totalAmount == this.totalAmount &&
          other.saleStatus == this.saleStatus &&
          other.voidedAt == this.voidedAt &&
          other.customerId == this.customerId &&
          other.paymentMethod == this.paymentMethod);
}

class SaleCompanion extends UpdateCompanion<SaleData> {
  final Value<String> id;
  final Value<String> refNo;
  final Value<DateTime> createdAt;
  final Value<String> createdBy;
  final Value<int> totalAmount;
  final Value<String> saleStatus;
  final Value<DateTime?> voidedAt;
  final Value<String?> customerId;
  final Value<String> paymentMethod;
  final Value<int> rowid;
  const SaleCompanion({
    this.id = const Value.absent(),
    this.refNo = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.totalAmount = const Value.absent(),
    this.saleStatus = const Value.absent(),
    this.voidedAt = const Value.absent(),
    this.customerId = const Value.absent(),
    this.paymentMethod = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SaleCompanion.insert({
    required String id,
    required String refNo,
    this.createdAt = const Value.absent(),
    required String createdBy,
    required int totalAmount,
    this.saleStatus = const Value.absent(),
    this.voidedAt = const Value.absent(),
    this.customerId = const Value.absent(),
    this.paymentMethod = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       refNo = Value(refNo),
       createdBy = Value(createdBy),
       totalAmount = Value(totalAmount);
  static Insertable<SaleData> custom({
    Expression<String>? id,
    Expression<String>? refNo,
    Expression<DateTime>? createdAt,
    Expression<String>? createdBy,
    Expression<int>? totalAmount,
    Expression<String>? saleStatus,
    Expression<DateTime>? voidedAt,
    Expression<String>? customerId,
    Expression<String>? paymentMethod,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (refNo != null) 'ref_no': refNo,
      if (createdAt != null) 'created_at': createdAt,
      if (createdBy != null) 'created_by': createdBy,
      if (totalAmount != null) 'total_amount': totalAmount,
      if (saleStatus != null) 'sale_status': saleStatus,
      if (voidedAt != null) 'voided_at': voidedAt,
      if (customerId != null) 'customer_id': customerId,
      if (paymentMethod != null) 'payment_method': paymentMethod,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SaleCompanion copyWith({
    Value<String>? id,
    Value<String>? refNo,
    Value<DateTime>? createdAt,
    Value<String>? createdBy,
    Value<int>? totalAmount,
    Value<String>? saleStatus,
    Value<DateTime?>? voidedAt,
    Value<String?>? customerId,
    Value<String>? paymentMethod,
    Value<int>? rowid,
  }) {
    return SaleCompanion(
      id: id ?? this.id,
      refNo: refNo ?? this.refNo,
      createdAt: createdAt ?? this.createdAt,
      createdBy: createdBy ?? this.createdBy,
      totalAmount: totalAmount ?? this.totalAmount,
      saleStatus: saleStatus ?? this.saleStatus,
      voidedAt: voidedAt ?? this.voidedAt,
      customerId: customerId ?? this.customerId,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (refNo.present) {
      map['ref_no'] = Variable<String>(refNo.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (totalAmount.present) {
      map['total_amount'] = Variable<int>(totalAmount.value);
    }
    if (saleStatus.present) {
      map['sale_status'] = Variable<String>(saleStatus.value);
    }
    if (voidedAt.present) {
      map['voided_at'] = Variable<DateTime>(voidedAt.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (paymentMethod.present) {
      map['payment_method'] = Variable<String>(paymentMethod.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SaleCompanion(')
          ..write('id: $id, ')
          ..write('refNo: $refNo, ')
          ..write('createdAt: $createdAt, ')
          ..write('createdBy: $createdBy, ')
          ..write('totalAmount: $totalAmount, ')
          ..write('saleStatus: $saleStatus, ')
          ..write('voidedAt: $voidedAt, ')
          ..write('customerId: $customerId, ')
          ..write('paymentMethod: $paymentMethod, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SaleItemTable extends SaleItem
    with TableInfo<$SaleItemTable, SaleItemData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SaleItemTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _saleIdMeta = const VerificationMeta('saleId');
  @override
  late final GeneratedColumn<String> saleId = GeneratedColumn<String>(
    'sale_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemNameMeta = const VerificationMeta(
    'itemName',
  );
  @override
  late final GeneratedColumn<String> itemName = GeneratedColumn<String>(
    'item_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitPriceMeta = const VerificationMeta(
    'unitPrice',
  );
  @override
  late final GeneratedColumn<int> unitPrice = GeneratedColumn<int>(
    'unit_price',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _costPriceMeta = const VerificationMeta(
    'costPrice',
  );
  @override
  late final GeneratedColumn<int> costPrice = GeneratedColumn<int>(
    'cost_price',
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
  static const VerificationMeta _cogsMeta = const VerificationMeta('cogs');
  @override
  late final GeneratedColumn<int> cogs = GeneratedColumn<int>(
    'cogs',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _unitIdMeta = const VerificationMeta('unitId');
  @override
  late final GeneratedColumn<String> unitId = GeneratedColumn<String>(
    'unit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitNameMeta = const VerificationMeta(
    'unitName',
  );
  @override
  late final GeneratedColumn<String> unitName = GeneratedColumn<String>(
    'unit_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitSymbolMeta = const VerificationMeta(
    'unitSymbol',
  );
  @override
  late final GeneratedColumn<String> unitSymbol = GeneratedColumn<String>(
    'unit_symbol',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    saleId,
    itemId,
    itemName,
    quantity,
    unitPrice,
    costPrice,
    subtotal,
    cogs,
    unitId,
    unitName,
    unitSymbol,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sale_item';
  @override
  VerificationContext validateIntegrity(
    Insertable<SaleItemData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('sale_id')) {
      context.handle(
        _saleIdMeta,
        saleId.isAcceptableOrUnknown(data['sale_id']!, _saleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_saleIdMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('item_name')) {
      context.handle(
        _itemNameMeta,
        itemName.isAcceptableOrUnknown(data['item_name']!, _itemNameMeta),
      );
    } else if (isInserting) {
      context.missing(_itemNameMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('unit_price')) {
      context.handle(
        _unitPriceMeta,
        unitPrice.isAcceptableOrUnknown(data['unit_price']!, _unitPriceMeta),
      );
    } else if (isInserting) {
      context.missing(_unitPriceMeta);
    }
    if (data.containsKey('cost_price')) {
      context.handle(
        _costPriceMeta,
        costPrice.isAcceptableOrUnknown(data['cost_price']!, _costPriceMeta),
      );
    } else if (isInserting) {
      context.missing(_costPriceMeta);
    }
    if (data.containsKey('subtotal')) {
      context.handle(
        _subtotalMeta,
        subtotal.isAcceptableOrUnknown(data['subtotal']!, _subtotalMeta),
      );
    } else if (isInserting) {
      context.missing(_subtotalMeta);
    }
    if (data.containsKey('cogs')) {
      context.handle(
        _cogsMeta,
        cogs.isAcceptableOrUnknown(data['cogs']!, _cogsMeta),
      );
    }
    if (data.containsKey('unit_id')) {
      context.handle(
        _unitIdMeta,
        unitId.isAcceptableOrUnknown(data['unit_id']!, _unitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_unitIdMeta);
    }
    if (data.containsKey('unit_name')) {
      context.handle(
        _unitNameMeta,
        unitName.isAcceptableOrUnknown(data['unit_name']!, _unitNameMeta),
      );
    } else if (isInserting) {
      context.missing(_unitNameMeta);
    }
    if (data.containsKey('unit_symbol')) {
      context.handle(
        _unitSymbolMeta,
        unitSymbol.isAcceptableOrUnknown(data['unit_symbol']!, _unitSymbolMeta),
      );
    } else if (isInserting) {
      context.missing(_unitSymbolMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  SaleItemData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SaleItemData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      saleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sale_id'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      itemName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_name'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantity'],
      )!,
      unitPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unit_price'],
      )!,
      costPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cost_price'],
      )!,
      subtotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}subtotal'],
      )!,
      cogs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cogs'],
      )!,
      unitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_id'],
      )!,
      unitName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_name'],
      )!,
      unitSymbol: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_symbol'],
      )!,
    );
  }

  @override
  $SaleItemTable createAlias(String alias) {
    return $SaleItemTable(attachedDatabase, alias);
  }
}

class SaleItemData extends DataClass implements Insertable<SaleItemData> {
  final String id;
  final String saleId;
  final String itemId;
  final String itemName;
  final double quantity;
  final int unitPrice;
  final int costPrice;
  final int subtotal;
  final int cogs;
  final String unitId;
  final String unitName;
  final String unitSymbol;
  const SaleItemData({
    required this.id,
    required this.saleId,
    required this.itemId,
    required this.itemName,
    required this.quantity,
    required this.unitPrice,
    required this.costPrice,
    required this.subtotal,
    required this.cogs,
    required this.unitId,
    required this.unitName,
    required this.unitSymbol,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['sale_id'] = Variable<String>(saleId);
    map['item_id'] = Variable<String>(itemId);
    map['item_name'] = Variable<String>(itemName);
    map['quantity'] = Variable<double>(quantity);
    map['unit_price'] = Variable<int>(unitPrice);
    map['cost_price'] = Variable<int>(costPrice);
    map['subtotal'] = Variable<int>(subtotal);
    map['cogs'] = Variable<int>(cogs);
    map['unit_id'] = Variable<String>(unitId);
    map['unit_name'] = Variable<String>(unitName);
    map['unit_symbol'] = Variable<String>(unitSymbol);
    return map;
  }

  SaleItemCompanion toCompanion(bool nullToAbsent) {
    return SaleItemCompanion(
      id: Value(id),
      saleId: Value(saleId),
      itemId: Value(itemId),
      itemName: Value(itemName),
      quantity: Value(quantity),
      unitPrice: Value(unitPrice),
      costPrice: Value(costPrice),
      subtotal: Value(subtotal),
      cogs: Value(cogs),
      unitId: Value(unitId),
      unitName: Value(unitName),
      unitSymbol: Value(unitSymbol),
    );
  }

  factory SaleItemData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SaleItemData(
      id: serializer.fromJson<String>(json['id']),
      saleId: serializer.fromJson<String>(json['saleId']),
      itemId: serializer.fromJson<String>(json['itemId']),
      itemName: serializer.fromJson<String>(json['itemName']),
      quantity: serializer.fromJson<double>(json['quantity']),
      unitPrice: serializer.fromJson<int>(json['unitPrice']),
      costPrice: serializer.fromJson<int>(json['costPrice']),
      subtotal: serializer.fromJson<int>(json['subtotal']),
      cogs: serializer.fromJson<int>(json['cogs']),
      unitId: serializer.fromJson<String>(json['unitId']),
      unitName: serializer.fromJson<String>(json['unitName']),
      unitSymbol: serializer.fromJson<String>(json['unitSymbol']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'saleId': serializer.toJson<String>(saleId),
      'itemId': serializer.toJson<String>(itemId),
      'itemName': serializer.toJson<String>(itemName),
      'quantity': serializer.toJson<double>(quantity),
      'unitPrice': serializer.toJson<int>(unitPrice),
      'costPrice': serializer.toJson<int>(costPrice),
      'subtotal': serializer.toJson<int>(subtotal),
      'cogs': serializer.toJson<int>(cogs),
      'unitId': serializer.toJson<String>(unitId),
      'unitName': serializer.toJson<String>(unitName),
      'unitSymbol': serializer.toJson<String>(unitSymbol),
    };
  }

  SaleItemData copyWith({
    String? id,
    String? saleId,
    String? itemId,
    String? itemName,
    double? quantity,
    int? unitPrice,
    int? costPrice,
    int? subtotal,
    int? cogs,
    String? unitId,
    String? unitName,
    String? unitSymbol,
  }) => SaleItemData(
    id: id ?? this.id,
    saleId: saleId ?? this.saleId,
    itemId: itemId ?? this.itemId,
    itemName: itemName ?? this.itemName,
    quantity: quantity ?? this.quantity,
    unitPrice: unitPrice ?? this.unitPrice,
    costPrice: costPrice ?? this.costPrice,
    subtotal: subtotal ?? this.subtotal,
    cogs: cogs ?? this.cogs,
    unitId: unitId ?? this.unitId,
    unitName: unitName ?? this.unitName,
    unitSymbol: unitSymbol ?? this.unitSymbol,
  );
  SaleItemData copyWithCompanion(SaleItemCompanion data) {
    return SaleItemData(
      id: data.id.present ? data.id.value : this.id,
      saleId: data.saleId.present ? data.saleId.value : this.saleId,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      itemName: data.itemName.present ? data.itemName.value : this.itemName,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      unitPrice: data.unitPrice.present ? data.unitPrice.value : this.unitPrice,
      costPrice: data.costPrice.present ? data.costPrice.value : this.costPrice,
      subtotal: data.subtotal.present ? data.subtotal.value : this.subtotal,
      cogs: data.cogs.present ? data.cogs.value : this.cogs,
      unitId: data.unitId.present ? data.unitId.value : this.unitId,
      unitName: data.unitName.present ? data.unitName.value : this.unitName,
      unitSymbol: data.unitSymbol.present
          ? data.unitSymbol.value
          : this.unitSymbol,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SaleItemData(')
          ..write('id: $id, ')
          ..write('saleId: $saleId, ')
          ..write('itemId: $itemId, ')
          ..write('itemName: $itemName, ')
          ..write('quantity: $quantity, ')
          ..write('unitPrice: $unitPrice, ')
          ..write('costPrice: $costPrice, ')
          ..write('subtotal: $subtotal, ')
          ..write('cogs: $cogs, ')
          ..write('unitId: $unitId, ')
          ..write('unitName: $unitName, ')
          ..write('unitSymbol: $unitSymbol')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    saleId,
    itemId,
    itemName,
    quantity,
    unitPrice,
    costPrice,
    subtotal,
    cogs,
    unitId,
    unitName,
    unitSymbol,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SaleItemData &&
          other.id == this.id &&
          other.saleId == this.saleId &&
          other.itemId == this.itemId &&
          other.itemName == this.itemName &&
          other.quantity == this.quantity &&
          other.unitPrice == this.unitPrice &&
          other.costPrice == this.costPrice &&
          other.subtotal == this.subtotal &&
          other.cogs == this.cogs &&
          other.unitId == this.unitId &&
          other.unitName == this.unitName &&
          other.unitSymbol == this.unitSymbol);
}

class SaleItemCompanion extends UpdateCompanion<SaleItemData> {
  final Value<String> id;
  final Value<String> saleId;
  final Value<String> itemId;
  final Value<String> itemName;
  final Value<double> quantity;
  final Value<int> unitPrice;
  final Value<int> costPrice;
  final Value<int> subtotal;
  final Value<int> cogs;
  final Value<String> unitId;
  final Value<String> unitName;
  final Value<String> unitSymbol;
  final Value<int> rowid;
  const SaleItemCompanion({
    this.id = const Value.absent(),
    this.saleId = const Value.absent(),
    this.itemId = const Value.absent(),
    this.itemName = const Value.absent(),
    this.quantity = const Value.absent(),
    this.unitPrice = const Value.absent(),
    this.costPrice = const Value.absent(),
    this.subtotal = const Value.absent(),
    this.cogs = const Value.absent(),
    this.unitId = const Value.absent(),
    this.unitName = const Value.absent(),
    this.unitSymbol = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SaleItemCompanion.insert({
    required String id,
    required String saleId,
    required String itemId,
    required String itemName,
    required double quantity,
    required int unitPrice,
    required int costPrice,
    required int subtotal,
    this.cogs = const Value.absent(),
    required String unitId,
    required String unitName,
    required String unitSymbol,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       saleId = Value(saleId),
       itemId = Value(itemId),
       itemName = Value(itemName),
       quantity = Value(quantity),
       unitPrice = Value(unitPrice),
       costPrice = Value(costPrice),
       subtotal = Value(subtotal),
       unitId = Value(unitId),
       unitName = Value(unitName),
       unitSymbol = Value(unitSymbol);
  static Insertable<SaleItemData> custom({
    Expression<String>? id,
    Expression<String>? saleId,
    Expression<String>? itemId,
    Expression<String>? itemName,
    Expression<double>? quantity,
    Expression<int>? unitPrice,
    Expression<int>? costPrice,
    Expression<int>? subtotal,
    Expression<int>? cogs,
    Expression<String>? unitId,
    Expression<String>? unitName,
    Expression<String>? unitSymbol,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (saleId != null) 'sale_id': saleId,
      if (itemId != null) 'item_id': itemId,
      if (itemName != null) 'item_name': itemName,
      if (quantity != null) 'quantity': quantity,
      if (unitPrice != null) 'unit_price': unitPrice,
      if (costPrice != null) 'cost_price': costPrice,
      if (subtotal != null) 'subtotal': subtotal,
      if (cogs != null) 'cogs': cogs,
      if (unitId != null) 'unit_id': unitId,
      if (unitName != null) 'unit_name': unitName,
      if (unitSymbol != null) 'unit_symbol': unitSymbol,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SaleItemCompanion copyWith({
    Value<String>? id,
    Value<String>? saleId,
    Value<String>? itemId,
    Value<String>? itemName,
    Value<double>? quantity,
    Value<int>? unitPrice,
    Value<int>? costPrice,
    Value<int>? subtotal,
    Value<int>? cogs,
    Value<String>? unitId,
    Value<String>? unitName,
    Value<String>? unitSymbol,
    Value<int>? rowid,
  }) {
    return SaleItemCompanion(
      id: id ?? this.id,
      saleId: saleId ?? this.saleId,
      itemId: itemId ?? this.itemId,
      itemName: itemName ?? this.itemName,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      costPrice: costPrice ?? this.costPrice,
      subtotal: subtotal ?? this.subtotal,
      cogs: cogs ?? this.cogs,
      unitId: unitId ?? this.unitId,
      unitName: unitName ?? this.unitName,
      unitSymbol: unitSymbol ?? this.unitSymbol,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (saleId.present) {
      map['sale_id'] = Variable<String>(saleId.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (itemName.present) {
      map['item_name'] = Variable<String>(itemName.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (unitPrice.present) {
      map['unit_price'] = Variable<int>(unitPrice.value);
    }
    if (costPrice.present) {
      map['cost_price'] = Variable<int>(costPrice.value);
    }
    if (subtotal.present) {
      map['subtotal'] = Variable<int>(subtotal.value);
    }
    if (cogs.present) {
      map['cogs'] = Variable<int>(cogs.value);
    }
    if (unitId.present) {
      map['unit_id'] = Variable<String>(unitId.value);
    }
    if (unitName.present) {
      map['unit_name'] = Variable<String>(unitName.value);
    }
    if (unitSymbol.present) {
      map['unit_symbol'] = Variable<String>(unitSymbol.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SaleItemCompanion(')
          ..write('id: $id, ')
          ..write('saleId: $saleId, ')
          ..write('itemId: $itemId, ')
          ..write('itemName: $itemName, ')
          ..write('quantity: $quantity, ')
          ..write('unitPrice: $unitPrice, ')
          ..write('costPrice: $costPrice, ')
          ..write('subtotal: $subtotal, ')
          ..write('cogs: $cogs, ')
          ..write('unitId: $unitId, ')
          ..write('unitName: $unitName, ')
          ..write('unitSymbol: $unitSymbol, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReceivingTable extends Receiving
    with TableInfo<$ReceivingTable, ReceivingData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReceivingTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refNoMeta = const VerificationMeta('refNo');
  @override
  late final GeneratedColumn<String> refNo = GeneratedColumn<String>(
    'ref_no',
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _receivingDateMeta = const VerificationMeta(
    'receivingDate',
  );
  @override
  late final GeneratedColumn<DateTime> receivingDate =
      GeneratedColumn<DateTime>(
        'receiving_date',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _createdByMeta = const VerificationMeta(
    'createdBy',
  );
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
    'created_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supplierIdMeta = const VerificationMeta(
    'supplierId',
  );
  @override
  late final GeneratedColumn<String> supplierId = GeneratedColumn<String>(
    'supplier_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    refNo,
    createdAt,
    receivingDate,
    createdBy,
    notes,
    supplierId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'receiving';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReceivingData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('ref_no')) {
      context.handle(
        _refNoMeta,
        refNo.isAcceptableOrUnknown(data['ref_no']!, _refNoMeta),
      );
    } else if (isInserting) {
      context.missing(_refNoMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('receiving_date')) {
      context.handle(
        _receivingDateMeta,
        receivingDate.isAcceptableOrUnknown(
          data['receiving_date']!,
          _receivingDateMeta,
        ),
      );
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    } else if (isInserting) {
      context.missing(_createdByMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('supplier_id')) {
      context.handle(
        _supplierIdMeta,
        supplierId.isAcceptableOrUnknown(data['supplier_id']!, _supplierIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  ReceivingData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReceivingData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      refNo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ref_no'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      receivingDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}receiving_date'],
      ),
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      supplierId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}supplier_id'],
      ),
    );
  }

  @override
  $ReceivingTable createAlias(String alias) {
    return $ReceivingTable(attachedDatabase, alias);
  }
}

class ReceivingData extends DataClass implements Insertable<ReceivingData> {
  final String id;
  final String refNo;
  final DateTime createdAt;
  final DateTime? receivingDate;
  final String createdBy;
  final String? notes;
  final String? supplierId;
  const ReceivingData({
    required this.id,
    required this.refNo,
    required this.createdAt,
    this.receivingDate,
    required this.createdBy,
    this.notes,
    this.supplierId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['ref_no'] = Variable<String>(refNo);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || receivingDate != null) {
      map['receiving_date'] = Variable<DateTime>(receivingDate);
    }
    map['created_by'] = Variable<String>(createdBy);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || supplierId != null) {
      map['supplier_id'] = Variable<String>(supplierId);
    }
    return map;
  }

  ReceivingCompanion toCompanion(bool nullToAbsent) {
    return ReceivingCompanion(
      id: Value(id),
      refNo: Value(refNo),
      createdAt: Value(createdAt),
      receivingDate: receivingDate == null && nullToAbsent
          ? const Value.absent()
          : Value(receivingDate),
      createdBy: Value(createdBy),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      supplierId: supplierId == null && nullToAbsent
          ? const Value.absent()
          : Value(supplierId),
    );
  }

  factory ReceivingData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReceivingData(
      id: serializer.fromJson<String>(json['id']),
      refNo: serializer.fromJson<String>(json['refNo']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      receivingDate: serializer.fromJson<DateTime?>(json['receivingDate']),
      createdBy: serializer.fromJson<String>(json['createdBy']),
      notes: serializer.fromJson<String?>(json['notes']),
      supplierId: serializer.fromJson<String?>(json['supplierId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'refNo': serializer.toJson<String>(refNo),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'receivingDate': serializer.toJson<DateTime?>(receivingDate),
      'createdBy': serializer.toJson<String>(createdBy),
      'notes': serializer.toJson<String?>(notes),
      'supplierId': serializer.toJson<String?>(supplierId),
    };
  }

  ReceivingData copyWith({
    String? id,
    String? refNo,
    DateTime? createdAt,
    Value<DateTime?> receivingDate = const Value.absent(),
    String? createdBy,
    Value<String?> notes = const Value.absent(),
    Value<String?> supplierId = const Value.absent(),
  }) => ReceivingData(
    id: id ?? this.id,
    refNo: refNo ?? this.refNo,
    createdAt: createdAt ?? this.createdAt,
    receivingDate: receivingDate.present
        ? receivingDate.value
        : this.receivingDate,
    createdBy: createdBy ?? this.createdBy,
    notes: notes.present ? notes.value : this.notes,
    supplierId: supplierId.present ? supplierId.value : this.supplierId,
  );
  ReceivingData copyWithCompanion(ReceivingCompanion data) {
    return ReceivingData(
      id: data.id.present ? data.id.value : this.id,
      refNo: data.refNo.present ? data.refNo.value : this.refNo,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      receivingDate: data.receivingDate.present
          ? data.receivingDate.value
          : this.receivingDate,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      notes: data.notes.present ? data.notes.value : this.notes,
      supplierId: data.supplierId.present
          ? data.supplierId.value
          : this.supplierId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReceivingData(')
          ..write('id: $id, ')
          ..write('refNo: $refNo, ')
          ..write('createdAt: $createdAt, ')
          ..write('receivingDate: $receivingDate, ')
          ..write('createdBy: $createdBy, ')
          ..write('notes: $notes, ')
          ..write('supplierId: $supplierId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    refNo,
    createdAt,
    receivingDate,
    createdBy,
    notes,
    supplierId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReceivingData &&
          other.id == this.id &&
          other.refNo == this.refNo &&
          other.createdAt == this.createdAt &&
          other.receivingDate == this.receivingDate &&
          other.createdBy == this.createdBy &&
          other.notes == this.notes &&
          other.supplierId == this.supplierId);
}

class ReceivingCompanion extends UpdateCompanion<ReceivingData> {
  final Value<String> id;
  final Value<String> refNo;
  final Value<DateTime> createdAt;
  final Value<DateTime?> receivingDate;
  final Value<String> createdBy;
  final Value<String?> notes;
  final Value<String?> supplierId;
  final Value<int> rowid;
  const ReceivingCompanion({
    this.id = const Value.absent(),
    this.refNo = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.receivingDate = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.notes = const Value.absent(),
    this.supplierId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReceivingCompanion.insert({
    required String id,
    required String refNo,
    this.createdAt = const Value.absent(),
    this.receivingDate = const Value.absent(),
    required String createdBy,
    this.notes = const Value.absent(),
    this.supplierId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       refNo = Value(refNo),
       createdBy = Value(createdBy);
  static Insertable<ReceivingData> custom({
    Expression<String>? id,
    Expression<String>? refNo,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? receivingDate,
    Expression<String>? createdBy,
    Expression<String>? notes,
    Expression<String>? supplierId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (refNo != null) 'ref_no': refNo,
      if (createdAt != null) 'created_at': createdAt,
      if (receivingDate != null) 'receiving_date': receivingDate,
      if (createdBy != null) 'created_by': createdBy,
      if (notes != null) 'notes': notes,
      if (supplierId != null) 'supplier_id': supplierId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReceivingCompanion copyWith({
    Value<String>? id,
    Value<String>? refNo,
    Value<DateTime>? createdAt,
    Value<DateTime?>? receivingDate,
    Value<String>? createdBy,
    Value<String?>? notes,
    Value<String?>? supplierId,
    Value<int>? rowid,
  }) {
    return ReceivingCompanion(
      id: id ?? this.id,
      refNo: refNo ?? this.refNo,
      createdAt: createdAt ?? this.createdAt,
      receivingDate: receivingDate ?? this.receivingDate,
      createdBy: createdBy ?? this.createdBy,
      notes: notes ?? this.notes,
      supplierId: supplierId ?? this.supplierId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (refNo.present) {
      map['ref_no'] = Variable<String>(refNo.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (receivingDate.present) {
      map['receiving_date'] = Variable<DateTime>(receivingDate.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (supplierId.present) {
      map['supplier_id'] = Variable<String>(supplierId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReceivingCompanion(')
          ..write('id: $id, ')
          ..write('refNo: $refNo, ')
          ..write('createdAt: $createdAt, ')
          ..write('receivingDate: $receivingDate, ')
          ..write('createdBy: $createdBy, ')
          ..write('notes: $notes, ')
          ..write('supplierId: $supplierId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReceivingItemTable extends ReceivingItem
    with TableInfo<$ReceivingItemTable, ReceivingItemData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReceivingItemTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _receivingIdMeta = const VerificationMeta(
    'receivingId',
  );
  @override
  late final GeneratedColumn<String> receivingId = GeneratedColumn<String>(
    'receiving_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemNameMeta = const VerificationMeta(
    'itemName',
  );
  @override
  late final GeneratedColumn<String> itemName = GeneratedColumn<String>(
    'item_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _costPriceMeta = const VerificationMeta(
    'costPrice',
  );
  @override
  late final GeneratedColumn<int> costPrice = GeneratedColumn<int>(
    'cost_price',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitIdMeta = const VerificationMeta('unitId');
  @override
  late final GeneratedColumn<String> unitId = GeneratedColumn<String>(
    'unit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitNameMeta = const VerificationMeta(
    'unitName',
  );
  @override
  late final GeneratedColumn<String> unitName = GeneratedColumn<String>(
    'unit_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitSymbolMeta = const VerificationMeta(
    'unitSymbol',
  );
  @override
  late final GeneratedColumn<String> unitSymbol = GeneratedColumn<String>(
    'unit_symbol',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    receivingId,
    itemId,
    itemName,
    quantity,
    costPrice,
    unitId,
    unitName,
    unitSymbol,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'receiving_item';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReceivingItemData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('receiving_id')) {
      context.handle(
        _receivingIdMeta,
        receivingId.isAcceptableOrUnknown(
          data['receiving_id']!,
          _receivingIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_receivingIdMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('item_name')) {
      context.handle(
        _itemNameMeta,
        itemName.isAcceptableOrUnknown(data['item_name']!, _itemNameMeta),
      );
    } else if (isInserting) {
      context.missing(_itemNameMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('cost_price')) {
      context.handle(
        _costPriceMeta,
        costPrice.isAcceptableOrUnknown(data['cost_price']!, _costPriceMeta),
      );
    } else if (isInserting) {
      context.missing(_costPriceMeta);
    }
    if (data.containsKey('unit_id')) {
      context.handle(
        _unitIdMeta,
        unitId.isAcceptableOrUnknown(data['unit_id']!, _unitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_unitIdMeta);
    }
    if (data.containsKey('unit_name')) {
      context.handle(
        _unitNameMeta,
        unitName.isAcceptableOrUnknown(data['unit_name']!, _unitNameMeta),
      );
    } else if (isInserting) {
      context.missing(_unitNameMeta);
    }
    if (data.containsKey('unit_symbol')) {
      context.handle(
        _unitSymbolMeta,
        unitSymbol.isAcceptableOrUnknown(data['unit_symbol']!, _unitSymbolMeta),
      );
    } else if (isInserting) {
      context.missing(_unitSymbolMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  ReceivingItemData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReceivingItemData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      receivingId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}receiving_id'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      itemName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_name'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantity'],
      )!,
      costPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cost_price'],
      )!,
      unitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_id'],
      )!,
      unitName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_name'],
      )!,
      unitSymbol: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_symbol'],
      )!,
    );
  }

  @override
  $ReceivingItemTable createAlias(String alias) {
    return $ReceivingItemTable(attachedDatabase, alias);
  }
}

class ReceivingItemData extends DataClass
    implements Insertable<ReceivingItemData> {
  final String id;
  final String receivingId;
  final String itemId;
  final String itemName;
  final double quantity;
  final int costPrice;
  final String unitId;
  final String unitName;
  final String unitSymbol;
  const ReceivingItemData({
    required this.id,
    required this.receivingId,
    required this.itemId,
    required this.itemName,
    required this.quantity,
    required this.costPrice,
    required this.unitId,
    required this.unitName,
    required this.unitSymbol,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['receiving_id'] = Variable<String>(receivingId);
    map['item_id'] = Variable<String>(itemId);
    map['item_name'] = Variable<String>(itemName);
    map['quantity'] = Variable<double>(quantity);
    map['cost_price'] = Variable<int>(costPrice);
    map['unit_id'] = Variable<String>(unitId);
    map['unit_name'] = Variable<String>(unitName);
    map['unit_symbol'] = Variable<String>(unitSymbol);
    return map;
  }

  ReceivingItemCompanion toCompanion(bool nullToAbsent) {
    return ReceivingItemCompanion(
      id: Value(id),
      receivingId: Value(receivingId),
      itemId: Value(itemId),
      itemName: Value(itemName),
      quantity: Value(quantity),
      costPrice: Value(costPrice),
      unitId: Value(unitId),
      unitName: Value(unitName),
      unitSymbol: Value(unitSymbol),
    );
  }

  factory ReceivingItemData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReceivingItemData(
      id: serializer.fromJson<String>(json['id']),
      receivingId: serializer.fromJson<String>(json['receivingId']),
      itemId: serializer.fromJson<String>(json['itemId']),
      itemName: serializer.fromJson<String>(json['itemName']),
      quantity: serializer.fromJson<double>(json['quantity']),
      costPrice: serializer.fromJson<int>(json['costPrice']),
      unitId: serializer.fromJson<String>(json['unitId']),
      unitName: serializer.fromJson<String>(json['unitName']),
      unitSymbol: serializer.fromJson<String>(json['unitSymbol']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'receivingId': serializer.toJson<String>(receivingId),
      'itemId': serializer.toJson<String>(itemId),
      'itemName': serializer.toJson<String>(itemName),
      'quantity': serializer.toJson<double>(quantity),
      'costPrice': serializer.toJson<int>(costPrice),
      'unitId': serializer.toJson<String>(unitId),
      'unitName': serializer.toJson<String>(unitName),
      'unitSymbol': serializer.toJson<String>(unitSymbol),
    };
  }

  ReceivingItemData copyWith({
    String? id,
    String? receivingId,
    String? itemId,
    String? itemName,
    double? quantity,
    int? costPrice,
    String? unitId,
    String? unitName,
    String? unitSymbol,
  }) => ReceivingItemData(
    id: id ?? this.id,
    receivingId: receivingId ?? this.receivingId,
    itemId: itemId ?? this.itemId,
    itemName: itemName ?? this.itemName,
    quantity: quantity ?? this.quantity,
    costPrice: costPrice ?? this.costPrice,
    unitId: unitId ?? this.unitId,
    unitName: unitName ?? this.unitName,
    unitSymbol: unitSymbol ?? this.unitSymbol,
  );
  ReceivingItemData copyWithCompanion(ReceivingItemCompanion data) {
    return ReceivingItemData(
      id: data.id.present ? data.id.value : this.id,
      receivingId: data.receivingId.present
          ? data.receivingId.value
          : this.receivingId,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      itemName: data.itemName.present ? data.itemName.value : this.itemName,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      costPrice: data.costPrice.present ? data.costPrice.value : this.costPrice,
      unitId: data.unitId.present ? data.unitId.value : this.unitId,
      unitName: data.unitName.present ? data.unitName.value : this.unitName,
      unitSymbol: data.unitSymbol.present
          ? data.unitSymbol.value
          : this.unitSymbol,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReceivingItemData(')
          ..write('id: $id, ')
          ..write('receivingId: $receivingId, ')
          ..write('itemId: $itemId, ')
          ..write('itemName: $itemName, ')
          ..write('quantity: $quantity, ')
          ..write('costPrice: $costPrice, ')
          ..write('unitId: $unitId, ')
          ..write('unitName: $unitName, ')
          ..write('unitSymbol: $unitSymbol')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    receivingId,
    itemId,
    itemName,
    quantity,
    costPrice,
    unitId,
    unitName,
    unitSymbol,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReceivingItemData &&
          other.id == this.id &&
          other.receivingId == this.receivingId &&
          other.itemId == this.itemId &&
          other.itemName == this.itemName &&
          other.quantity == this.quantity &&
          other.costPrice == this.costPrice &&
          other.unitId == this.unitId &&
          other.unitName == this.unitName &&
          other.unitSymbol == this.unitSymbol);
}

class ReceivingItemCompanion extends UpdateCompanion<ReceivingItemData> {
  final Value<String> id;
  final Value<String> receivingId;
  final Value<String> itemId;
  final Value<String> itemName;
  final Value<double> quantity;
  final Value<int> costPrice;
  final Value<String> unitId;
  final Value<String> unitName;
  final Value<String> unitSymbol;
  final Value<int> rowid;
  const ReceivingItemCompanion({
    this.id = const Value.absent(),
    this.receivingId = const Value.absent(),
    this.itemId = const Value.absent(),
    this.itemName = const Value.absent(),
    this.quantity = const Value.absent(),
    this.costPrice = const Value.absent(),
    this.unitId = const Value.absent(),
    this.unitName = const Value.absent(),
    this.unitSymbol = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReceivingItemCompanion.insert({
    required String id,
    required String receivingId,
    required String itemId,
    required String itemName,
    required double quantity,
    required int costPrice,
    required String unitId,
    required String unitName,
    required String unitSymbol,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       receivingId = Value(receivingId),
       itemId = Value(itemId),
       itemName = Value(itemName),
       quantity = Value(quantity),
       costPrice = Value(costPrice),
       unitId = Value(unitId),
       unitName = Value(unitName),
       unitSymbol = Value(unitSymbol);
  static Insertable<ReceivingItemData> custom({
    Expression<String>? id,
    Expression<String>? receivingId,
    Expression<String>? itemId,
    Expression<String>? itemName,
    Expression<double>? quantity,
    Expression<int>? costPrice,
    Expression<String>? unitId,
    Expression<String>? unitName,
    Expression<String>? unitSymbol,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (receivingId != null) 'receiving_id': receivingId,
      if (itemId != null) 'item_id': itemId,
      if (itemName != null) 'item_name': itemName,
      if (quantity != null) 'quantity': quantity,
      if (costPrice != null) 'cost_price': costPrice,
      if (unitId != null) 'unit_id': unitId,
      if (unitName != null) 'unit_name': unitName,
      if (unitSymbol != null) 'unit_symbol': unitSymbol,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReceivingItemCompanion copyWith({
    Value<String>? id,
    Value<String>? receivingId,
    Value<String>? itemId,
    Value<String>? itemName,
    Value<double>? quantity,
    Value<int>? costPrice,
    Value<String>? unitId,
    Value<String>? unitName,
    Value<String>? unitSymbol,
    Value<int>? rowid,
  }) {
    return ReceivingItemCompanion(
      id: id ?? this.id,
      receivingId: receivingId ?? this.receivingId,
      itemId: itemId ?? this.itemId,
      itemName: itemName ?? this.itemName,
      quantity: quantity ?? this.quantity,
      costPrice: costPrice ?? this.costPrice,
      unitId: unitId ?? this.unitId,
      unitName: unitName ?? this.unitName,
      unitSymbol: unitSymbol ?? this.unitSymbol,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (receivingId.present) {
      map['receiving_id'] = Variable<String>(receivingId.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (itemName.present) {
      map['item_name'] = Variable<String>(itemName.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (costPrice.present) {
      map['cost_price'] = Variable<int>(costPrice.value);
    }
    if (unitId.present) {
      map['unit_id'] = Variable<String>(unitId.value);
    }
    if (unitName.present) {
      map['unit_name'] = Variable<String>(unitName.value);
    }
    if (unitSymbol.present) {
      map['unit_symbol'] = Variable<String>(unitSymbol.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReceivingItemCompanion(')
          ..write('id: $id, ')
          ..write('receivingId: $receivingId, ')
          ..write('itemId: $itemId, ')
          ..write('itemName: $itemName, ')
          ..write('quantity: $quantity, ')
          ..write('costPrice: $costPrice, ')
          ..write('unitId: $unitId, ')
          ..write('unitName: $unitName, ')
          ..write('unitSymbol: $unitSymbol, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SupplierTable extends Supplier
    with TableInfo<$SupplierTable, SupplierData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SupplierTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _createdByMeta = const VerificationMeta(
    'createdBy',
  );
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
    'created_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdByNameMeta = const VerificationMeta(
    'createdByName',
  );
  @override
  late final GeneratedColumn<String> createdByName = GeneratedColumn<String>(
    'created_by_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    createdAt,
    createdBy,
    createdByName,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'supplier';
  @override
  VerificationContext validateIntegrity(
    Insertable<SupplierData> instance, {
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
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    }
    if (data.containsKey('created_by_name')) {
      context.handle(
        _createdByNameMeta,
        createdByName.isAcceptableOrUnknown(
          data['created_by_name']!,
          _createdByNameMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  SupplierData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SupplierData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by'],
      ),
      createdByName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by_name'],
      ),
    );
  }

  @override
  $SupplierTable createAlias(String alias) {
    return $SupplierTable(attachedDatabase, alias);
  }
}

class SupplierData extends DataClass implements Insertable<SupplierData> {
  final String id;
  final String name;
  final DateTime createdAt;
  final String? createdBy;
  final String? createdByName;
  const SupplierData({
    required this.id,
    required this.name,
    required this.createdAt,
    this.createdBy,
    this.createdByName,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || createdBy != null) {
      map['created_by'] = Variable<String>(createdBy);
    }
    if (!nullToAbsent || createdByName != null) {
      map['created_by_name'] = Variable<String>(createdByName);
    }
    return map;
  }

  SupplierCompanion toCompanion(bool nullToAbsent) {
    return SupplierCompanion(
      id: Value(id),
      name: Value(name),
      createdAt: Value(createdAt),
      createdBy: createdBy == null && nullToAbsent
          ? const Value.absent()
          : Value(createdBy),
      createdByName: createdByName == null && nullToAbsent
          ? const Value.absent()
          : Value(createdByName),
    );
  }

  factory SupplierData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SupplierData(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      createdBy: serializer.fromJson<String?>(json['createdBy']),
      createdByName: serializer.fromJson<String?>(json['createdByName']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'createdBy': serializer.toJson<String?>(createdBy),
      'createdByName': serializer.toJson<String?>(createdByName),
    };
  }

  SupplierData copyWith({
    String? id,
    String? name,
    DateTime? createdAt,
    Value<String?> createdBy = const Value.absent(),
    Value<String?> createdByName = const Value.absent(),
  }) => SupplierData(
    id: id ?? this.id,
    name: name ?? this.name,
    createdAt: createdAt ?? this.createdAt,
    createdBy: createdBy.present ? createdBy.value : this.createdBy,
    createdByName: createdByName.present
        ? createdByName.value
        : this.createdByName,
  );
  SupplierData copyWithCompanion(SupplierCompanion data) {
    return SupplierData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      createdByName: data.createdByName.present
          ? data.createdByName.value
          : this.createdByName,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SupplierData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdByName: $createdByName')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, createdAt, createdBy, createdByName);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SupplierData &&
          other.id == this.id &&
          other.name == this.name &&
          other.createdAt == this.createdAt &&
          other.createdBy == this.createdBy &&
          other.createdByName == this.createdByName);
}

class SupplierCompanion extends UpdateCompanion<SupplierData> {
  final Value<String> id;
  final Value<String> name;
  final Value<DateTime> createdAt;
  final Value<String?> createdBy;
  final Value<String?> createdByName;
  final Value<int> rowid;
  const SupplierCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdByName = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SupplierCompanion.insert({
    required String id,
    required String name,
    this.createdAt = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdByName = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name);
  static Insertable<SupplierData> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<DateTime>? createdAt,
    Expression<String>? createdBy,
    Expression<String>? createdByName,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (createdAt != null) 'created_at': createdAt,
      if (createdBy != null) 'created_by': createdBy,
      if (createdByName != null) 'created_by_name': createdByName,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SupplierCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<DateTime>? createdAt,
    Value<String?>? createdBy,
    Value<String?>? createdByName,
    Value<int>? rowid,
  }) {
    return SupplierCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      createdBy: createdBy ?? this.createdBy,
      createdByName: createdByName ?? this.createdByName,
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
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (createdByName.present) {
      map['created_by_name'] = Variable<String>(createdByName.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SupplierCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdByName: $createdByName, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CustomerTable extends Customer
    with TableInfo<$CustomerTable, CustomerData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomerTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _createdByMeta = const VerificationMeta(
    'createdBy',
  );
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
    'created_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdByNameMeta = const VerificationMeta(
    'createdByName',
  );
  @override
  late final GeneratedColumn<String> createdByName = GeneratedColumn<String>(
    'created_by_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    createdAt,
    createdBy,
    createdByName,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'customer';
  @override
  VerificationContext validateIntegrity(
    Insertable<CustomerData> instance, {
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
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    }
    if (data.containsKey('created_by_name')) {
      context.handle(
        _createdByNameMeta,
        createdByName.isAcceptableOrUnknown(
          data['created_by_name']!,
          _createdByNameMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  CustomerData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomerData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by'],
      ),
      createdByName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by_name'],
      ),
    );
  }

  @override
  $CustomerTable createAlias(String alias) {
    return $CustomerTable(attachedDatabase, alias);
  }
}

class CustomerData extends DataClass implements Insertable<CustomerData> {
  final String id;
  final String name;
  final DateTime createdAt;
  final String? createdBy;
  final String? createdByName;
  const CustomerData({
    required this.id,
    required this.name,
    required this.createdAt,
    this.createdBy,
    this.createdByName,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || createdBy != null) {
      map['created_by'] = Variable<String>(createdBy);
    }
    if (!nullToAbsent || createdByName != null) {
      map['created_by_name'] = Variable<String>(createdByName);
    }
    return map;
  }

  CustomerCompanion toCompanion(bool nullToAbsent) {
    return CustomerCompanion(
      id: Value(id),
      name: Value(name),
      createdAt: Value(createdAt),
      createdBy: createdBy == null && nullToAbsent
          ? const Value.absent()
          : Value(createdBy),
      createdByName: createdByName == null && nullToAbsent
          ? const Value.absent()
          : Value(createdByName),
    );
  }

  factory CustomerData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomerData(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      createdBy: serializer.fromJson<String?>(json['createdBy']),
      createdByName: serializer.fromJson<String?>(json['createdByName']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'createdBy': serializer.toJson<String?>(createdBy),
      'createdByName': serializer.toJson<String?>(createdByName),
    };
  }

  CustomerData copyWith({
    String? id,
    String? name,
    DateTime? createdAt,
    Value<String?> createdBy = const Value.absent(),
    Value<String?> createdByName = const Value.absent(),
  }) => CustomerData(
    id: id ?? this.id,
    name: name ?? this.name,
    createdAt: createdAt ?? this.createdAt,
    createdBy: createdBy.present ? createdBy.value : this.createdBy,
    createdByName: createdByName.present
        ? createdByName.value
        : this.createdByName,
  );
  CustomerData copyWithCompanion(CustomerCompanion data) {
    return CustomerData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      createdByName: data.createdByName.present
          ? data.createdByName.value
          : this.createdByName,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomerData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdByName: $createdByName')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, createdAt, createdBy, createdByName);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomerData &&
          other.id == this.id &&
          other.name == this.name &&
          other.createdAt == this.createdAt &&
          other.createdBy == this.createdBy &&
          other.createdByName == this.createdByName);
}

class CustomerCompanion extends UpdateCompanion<CustomerData> {
  final Value<String> id;
  final Value<String> name;
  final Value<DateTime> createdAt;
  final Value<String?> createdBy;
  final Value<String?> createdByName;
  final Value<int> rowid;
  const CustomerCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdByName = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomerCompanion.insert({
    required String id,
    required String name,
    this.createdAt = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdByName = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name);
  static Insertable<CustomerData> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<DateTime>? createdAt,
    Expression<String>? createdBy,
    Expression<String>? createdByName,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (createdAt != null) 'created_at': createdAt,
      if (createdBy != null) 'created_by': createdBy,
      if (createdByName != null) 'created_by_name': createdByName,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomerCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<DateTime>? createdAt,
    Value<String?>? createdBy,
    Value<String?>? createdByName,
    Value<int>? rowid,
  }) {
    return CustomerCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      createdBy: createdBy ?? this.createdBy,
      createdByName: createdByName ?? this.createdByName,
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
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (createdByName.present) {
      map['created_by_name'] = Variable<String>(createdByName.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomerCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdByName: $createdByName, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StockMovementTable extends StockMovement
    with TableInfo<$StockMovementTable, StockMovementData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StockMovementTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityChangeMeta = const VerificationMeta(
    'quantityChange',
  );
  @override
  late final GeneratedColumn<double> quantityChange = GeneratedColumn<double>(
    'quantity_change',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _referenceTypeMeta = const VerificationMeta(
    'referenceType',
  );
  @override
  late final GeneratedColumn<String> referenceType = GeneratedColumn<String>(
    'reference_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _referenceIdMeta = const VerificationMeta(
    'referenceId',
  );
  @override
  late final GeneratedColumn<String> referenceId = GeneratedColumn<String>(
    'reference_id',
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    itemId,
    quantityChange,
    type,
    referenceType,
    referenceId,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stock_movement';
  @override
  VerificationContext validateIntegrity(
    Insertable<StockMovementData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('quantity_change')) {
      context.handle(
        _quantityChangeMeta,
        quantityChange.isAcceptableOrUnknown(
          data['quantity_change']!,
          _quantityChangeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_quantityChangeMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('reference_type')) {
      context.handle(
        _referenceTypeMeta,
        referenceType.isAcceptableOrUnknown(
          data['reference_type']!,
          _referenceTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_referenceTypeMeta);
    }
    if (data.containsKey('reference_id')) {
      context.handle(
        _referenceIdMeta,
        referenceId.isAcceptableOrUnknown(
          data['reference_id']!,
          _referenceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_referenceIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  StockMovementData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StockMovementData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      quantityChange: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantity_change'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      referenceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference_type'],
      )!,
      referenceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $StockMovementTable createAlias(String alias) {
    return $StockMovementTable(attachedDatabase, alias);
  }
}

class StockMovementData extends DataClass
    implements Insertable<StockMovementData> {
  final String id;
  final String itemId;
  final double quantityChange;
  final String type;
  final String referenceType;
  final String referenceId;
  final DateTime createdAt;
  const StockMovementData({
    required this.id,
    required this.itemId,
    required this.quantityChange,
    required this.type,
    required this.referenceType,
    required this.referenceId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['item_id'] = Variable<String>(itemId);
    map['quantity_change'] = Variable<double>(quantityChange);
    map['type'] = Variable<String>(type);
    map['reference_type'] = Variable<String>(referenceType);
    map['reference_id'] = Variable<String>(referenceId);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  StockMovementCompanion toCompanion(bool nullToAbsent) {
    return StockMovementCompanion(
      id: Value(id),
      itemId: Value(itemId),
      quantityChange: Value(quantityChange),
      type: Value(type),
      referenceType: Value(referenceType),
      referenceId: Value(referenceId),
      createdAt: Value(createdAt),
    );
  }

  factory StockMovementData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StockMovementData(
      id: serializer.fromJson<String>(json['id']),
      itemId: serializer.fromJson<String>(json['itemId']),
      quantityChange: serializer.fromJson<double>(json['quantityChange']),
      type: serializer.fromJson<String>(json['type']),
      referenceType: serializer.fromJson<String>(json['referenceType']),
      referenceId: serializer.fromJson<String>(json['referenceId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'itemId': serializer.toJson<String>(itemId),
      'quantityChange': serializer.toJson<double>(quantityChange),
      'type': serializer.toJson<String>(type),
      'referenceType': serializer.toJson<String>(referenceType),
      'referenceId': serializer.toJson<String>(referenceId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  StockMovementData copyWith({
    String? id,
    String? itemId,
    double? quantityChange,
    String? type,
    String? referenceType,
    String? referenceId,
    DateTime? createdAt,
  }) => StockMovementData(
    id: id ?? this.id,
    itemId: itemId ?? this.itemId,
    quantityChange: quantityChange ?? this.quantityChange,
    type: type ?? this.type,
    referenceType: referenceType ?? this.referenceType,
    referenceId: referenceId ?? this.referenceId,
    createdAt: createdAt ?? this.createdAt,
  );
  StockMovementData copyWithCompanion(StockMovementCompanion data) {
    return StockMovementData(
      id: data.id.present ? data.id.value : this.id,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      quantityChange: data.quantityChange.present
          ? data.quantityChange.value
          : this.quantityChange,
      type: data.type.present ? data.type.value : this.type,
      referenceType: data.referenceType.present
          ? data.referenceType.value
          : this.referenceType,
      referenceId: data.referenceId.present
          ? data.referenceId.value
          : this.referenceId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StockMovementData(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('quantityChange: $quantityChange, ')
          ..write('type: $type, ')
          ..write('referenceType: $referenceType, ')
          ..write('referenceId: $referenceId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    itemId,
    quantityChange,
    type,
    referenceType,
    referenceId,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StockMovementData &&
          other.id == this.id &&
          other.itemId == this.itemId &&
          other.quantityChange == this.quantityChange &&
          other.type == this.type &&
          other.referenceType == this.referenceType &&
          other.referenceId == this.referenceId &&
          other.createdAt == this.createdAt);
}

class StockMovementCompanion extends UpdateCompanion<StockMovementData> {
  final Value<String> id;
  final Value<String> itemId;
  final Value<double> quantityChange;
  final Value<String> type;
  final Value<String> referenceType;
  final Value<String> referenceId;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const StockMovementCompanion({
    this.id = const Value.absent(),
    this.itemId = const Value.absent(),
    this.quantityChange = const Value.absent(),
    this.type = const Value.absent(),
    this.referenceType = const Value.absent(),
    this.referenceId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StockMovementCompanion.insert({
    required String id,
    required String itemId,
    required double quantityChange,
    required String type,
    required String referenceType,
    required String referenceId,
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       itemId = Value(itemId),
       quantityChange = Value(quantityChange),
       type = Value(type),
       referenceType = Value(referenceType),
       referenceId = Value(referenceId);
  static Insertable<StockMovementData> custom({
    Expression<String>? id,
    Expression<String>? itemId,
    Expression<double>? quantityChange,
    Expression<String>? type,
    Expression<String>? referenceType,
    Expression<String>? referenceId,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (itemId != null) 'item_id': itemId,
      if (quantityChange != null) 'quantity_change': quantityChange,
      if (type != null) 'type': type,
      if (referenceType != null) 'reference_type': referenceType,
      if (referenceId != null) 'reference_id': referenceId,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StockMovementCompanion copyWith({
    Value<String>? id,
    Value<String>? itemId,
    Value<double>? quantityChange,
    Value<String>? type,
    Value<String>? referenceType,
    Value<String>? referenceId,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return StockMovementCompanion(
      id: id ?? this.id,
      itemId: itemId ?? this.itemId,
      quantityChange: quantityChange ?? this.quantityChange,
      type: type ?? this.type,
      referenceType: referenceType ?? this.referenceType,
      referenceId: referenceId ?? this.referenceId,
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
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (quantityChange.present) {
      map['quantity_change'] = Variable<double>(quantityChange.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (referenceType.present) {
      map['reference_type'] = Variable<String>(referenceType.value);
    }
    if (referenceId.present) {
      map['reference_id'] = Variable<String>(referenceId.value);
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
    return (StringBuffer('StockMovementCompanion(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('quantityChange: $quantityChange, ')
          ..write('type: $type, ')
          ..write('referenceType: $referenceType, ')
          ..write('referenceId: $referenceId, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StockAdjustmentTable extends StockAdjustment
    with TableInfo<$StockAdjustmentTable, StockAdjustmentData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StockAdjustmentTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refNoMeta = const VerificationMeta('refNo');
  @override
  late final GeneratedColumn<String> refNo = GeneratedColumn<String>(
    'ref_no',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _previousQuantityMeta = const VerificationMeta(
    'previousQuantity',
  );
  @override
  late final GeneratedColumn<double> previousQuantity = GeneratedColumn<double>(
    'previous_quantity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _newQuantityMeta = const VerificationMeta(
    'newQuantity',
  );
  @override
  late final GeneratedColumn<double> newQuantity = GeneratedColumn<double>(
    'new_quantity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityChangeMeta = const VerificationMeta(
    'quantityChange',
  );
  @override
  late final GeneratedColumn<double> quantityChange = GeneratedColumn<double>(
    'quantity_change',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdByMeta = const VerificationMeta(
    'createdBy',
  );
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
    'created_by',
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    refNo,
    itemId,
    previousQuantity,
    newQuantity,
    quantityChange,
    reason,
    createdBy,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stock_adjustment';
  @override
  VerificationContext validateIntegrity(
    Insertable<StockAdjustmentData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('ref_no')) {
      context.handle(
        _refNoMeta,
        refNo.isAcceptableOrUnknown(data['ref_no']!, _refNoMeta),
      );
    } else if (isInserting) {
      context.missing(_refNoMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('previous_quantity')) {
      context.handle(
        _previousQuantityMeta,
        previousQuantity.isAcceptableOrUnknown(
          data['previous_quantity']!,
          _previousQuantityMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_previousQuantityMeta);
    }
    if (data.containsKey('new_quantity')) {
      context.handle(
        _newQuantityMeta,
        newQuantity.isAcceptableOrUnknown(
          data['new_quantity']!,
          _newQuantityMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_newQuantityMeta);
    }
    if (data.containsKey('quantity_change')) {
      context.handle(
        _quantityChangeMeta,
        quantityChange.isAcceptableOrUnknown(
          data['quantity_change']!,
          _quantityChangeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_quantityChangeMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    } else if (isInserting) {
      context.missing(_reasonMeta);
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    } else if (isInserting) {
      context.missing(_createdByMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  StockAdjustmentData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StockAdjustmentData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      refNo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ref_no'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      previousQuantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}previous_quantity'],
      )!,
      newQuantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}new_quantity'],
      )!,
      quantityChange: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantity_change'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      )!,
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $StockAdjustmentTable createAlias(String alias) {
    return $StockAdjustmentTable(attachedDatabase, alias);
  }
}

class StockAdjustmentData extends DataClass
    implements Insertable<StockAdjustmentData> {
  final String id;
  final String refNo;
  final String itemId;
  final double previousQuantity;
  final double newQuantity;
  final double quantityChange;
  final String reason;
  final String createdBy;
  final DateTime createdAt;
  const StockAdjustmentData({
    required this.id,
    required this.refNo,
    required this.itemId,
    required this.previousQuantity,
    required this.newQuantity,
    required this.quantityChange,
    required this.reason,
    required this.createdBy,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['ref_no'] = Variable<String>(refNo);
    map['item_id'] = Variable<String>(itemId);
    map['previous_quantity'] = Variable<double>(previousQuantity);
    map['new_quantity'] = Variable<double>(newQuantity);
    map['quantity_change'] = Variable<double>(quantityChange);
    map['reason'] = Variable<String>(reason);
    map['created_by'] = Variable<String>(createdBy);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  StockAdjustmentCompanion toCompanion(bool nullToAbsent) {
    return StockAdjustmentCompanion(
      id: Value(id),
      refNo: Value(refNo),
      itemId: Value(itemId),
      previousQuantity: Value(previousQuantity),
      newQuantity: Value(newQuantity),
      quantityChange: Value(quantityChange),
      reason: Value(reason),
      createdBy: Value(createdBy),
      createdAt: Value(createdAt),
    );
  }

  factory StockAdjustmentData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StockAdjustmentData(
      id: serializer.fromJson<String>(json['id']),
      refNo: serializer.fromJson<String>(json['refNo']),
      itemId: serializer.fromJson<String>(json['itemId']),
      previousQuantity: serializer.fromJson<double>(json['previousQuantity']),
      newQuantity: serializer.fromJson<double>(json['newQuantity']),
      quantityChange: serializer.fromJson<double>(json['quantityChange']),
      reason: serializer.fromJson<String>(json['reason']),
      createdBy: serializer.fromJson<String>(json['createdBy']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'refNo': serializer.toJson<String>(refNo),
      'itemId': serializer.toJson<String>(itemId),
      'previousQuantity': serializer.toJson<double>(previousQuantity),
      'newQuantity': serializer.toJson<double>(newQuantity),
      'quantityChange': serializer.toJson<double>(quantityChange),
      'reason': serializer.toJson<String>(reason),
      'createdBy': serializer.toJson<String>(createdBy),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  StockAdjustmentData copyWith({
    String? id,
    String? refNo,
    String? itemId,
    double? previousQuantity,
    double? newQuantity,
    double? quantityChange,
    String? reason,
    String? createdBy,
    DateTime? createdAt,
  }) => StockAdjustmentData(
    id: id ?? this.id,
    refNo: refNo ?? this.refNo,
    itemId: itemId ?? this.itemId,
    previousQuantity: previousQuantity ?? this.previousQuantity,
    newQuantity: newQuantity ?? this.newQuantity,
    quantityChange: quantityChange ?? this.quantityChange,
    reason: reason ?? this.reason,
    createdBy: createdBy ?? this.createdBy,
    createdAt: createdAt ?? this.createdAt,
  );
  StockAdjustmentData copyWithCompanion(StockAdjustmentCompanion data) {
    return StockAdjustmentData(
      id: data.id.present ? data.id.value : this.id,
      refNo: data.refNo.present ? data.refNo.value : this.refNo,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      previousQuantity: data.previousQuantity.present
          ? data.previousQuantity.value
          : this.previousQuantity,
      newQuantity: data.newQuantity.present
          ? data.newQuantity.value
          : this.newQuantity,
      quantityChange: data.quantityChange.present
          ? data.quantityChange.value
          : this.quantityChange,
      reason: data.reason.present ? data.reason.value : this.reason,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StockAdjustmentData(')
          ..write('id: $id, ')
          ..write('refNo: $refNo, ')
          ..write('itemId: $itemId, ')
          ..write('previousQuantity: $previousQuantity, ')
          ..write('newQuantity: $newQuantity, ')
          ..write('quantityChange: $quantityChange, ')
          ..write('reason: $reason, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    refNo,
    itemId,
    previousQuantity,
    newQuantity,
    quantityChange,
    reason,
    createdBy,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StockAdjustmentData &&
          other.id == this.id &&
          other.refNo == this.refNo &&
          other.itemId == this.itemId &&
          other.previousQuantity == this.previousQuantity &&
          other.newQuantity == this.newQuantity &&
          other.quantityChange == this.quantityChange &&
          other.reason == this.reason &&
          other.createdBy == this.createdBy &&
          other.createdAt == this.createdAt);
}

class StockAdjustmentCompanion extends UpdateCompanion<StockAdjustmentData> {
  final Value<String> id;
  final Value<String> refNo;
  final Value<String> itemId;
  final Value<double> previousQuantity;
  final Value<double> newQuantity;
  final Value<double> quantityChange;
  final Value<String> reason;
  final Value<String> createdBy;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const StockAdjustmentCompanion({
    this.id = const Value.absent(),
    this.refNo = const Value.absent(),
    this.itemId = const Value.absent(),
    this.previousQuantity = const Value.absent(),
    this.newQuantity = const Value.absent(),
    this.quantityChange = const Value.absent(),
    this.reason = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StockAdjustmentCompanion.insert({
    required String id,
    required String refNo,
    required String itemId,
    required double previousQuantity,
    required double newQuantity,
    required double quantityChange,
    required String reason,
    required String createdBy,
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       refNo = Value(refNo),
       itemId = Value(itemId),
       previousQuantity = Value(previousQuantity),
       newQuantity = Value(newQuantity),
       quantityChange = Value(quantityChange),
       reason = Value(reason),
       createdBy = Value(createdBy);
  static Insertable<StockAdjustmentData> custom({
    Expression<String>? id,
    Expression<String>? refNo,
    Expression<String>? itemId,
    Expression<double>? previousQuantity,
    Expression<double>? newQuantity,
    Expression<double>? quantityChange,
    Expression<String>? reason,
    Expression<String>? createdBy,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (refNo != null) 'ref_no': refNo,
      if (itemId != null) 'item_id': itemId,
      if (previousQuantity != null) 'previous_quantity': previousQuantity,
      if (newQuantity != null) 'new_quantity': newQuantity,
      if (quantityChange != null) 'quantity_change': quantityChange,
      if (reason != null) 'reason': reason,
      if (createdBy != null) 'created_by': createdBy,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StockAdjustmentCompanion copyWith({
    Value<String>? id,
    Value<String>? refNo,
    Value<String>? itemId,
    Value<double>? previousQuantity,
    Value<double>? newQuantity,
    Value<double>? quantityChange,
    Value<String>? reason,
    Value<String>? createdBy,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return StockAdjustmentCompanion(
      id: id ?? this.id,
      refNo: refNo ?? this.refNo,
      itemId: itemId ?? this.itemId,
      previousQuantity: previousQuantity ?? this.previousQuantity,
      newQuantity: newQuantity ?? this.newQuantity,
      quantityChange: quantityChange ?? this.quantityChange,
      reason: reason ?? this.reason,
      createdBy: createdBy ?? this.createdBy,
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
    if (refNo.present) {
      map['ref_no'] = Variable<String>(refNo.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (previousQuantity.present) {
      map['previous_quantity'] = Variable<double>(previousQuantity.value);
    }
    if (newQuantity.present) {
      map['new_quantity'] = Variable<double>(newQuantity.value);
    }
    if (quantityChange.present) {
      map['quantity_change'] = Variable<double>(quantityChange.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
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
    return (StringBuffer('StockAdjustmentCompanion(')
          ..write('id: $id, ')
          ..write('refNo: $refNo, ')
          ..write('itemId: $itemId, ')
          ..write('previousQuantity: $previousQuantity, ')
          ..write('newQuantity: $newQuantity, ')
          ..write('quantityChange: $quantityChange, ')
          ..write('reason: $reason, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxEventTable extends OutboxEvent
    with TableInfo<$OutboxEventTable, OutboxEventData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxEventTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eventTypeMeta = const VerificationMeta(
    'eventType',
  );
  @override
  late final GeneratedColumn<String> eventType = GeneratedColumn<String>(
    'event_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _aggregateTypeMeta = const VerificationMeta(
    'aggregateType',
  );
  @override
  late final GeneratedColumn<String> aggregateType = GeneratedColumn<String>(
    'aggregate_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _aggregateIdMeta = const VerificationMeta(
    'aggregateId',
  );
  @override
  late final GeneratedColumn<String> aggregateId = GeneratedColumn<String>(
    'aggregate_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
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
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    eventType,
    aggregateType,
    aggregateId,
    payload,
    status,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox_event';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxEventData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('event_type')) {
      context.handle(
        _eventTypeMeta,
        eventType.isAcceptableOrUnknown(data['event_type']!, _eventTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_eventTypeMeta);
    }
    if (data.containsKey('aggregate_type')) {
      context.handle(
        _aggregateTypeMeta,
        aggregateType.isAcceptableOrUnknown(
          data['aggregate_type']!,
          _aggregateTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_aggregateTypeMeta);
    }
    if (data.containsKey('aggregate_id')) {
      context.handle(
        _aggregateIdMeta,
        aggregateId.isAcceptableOrUnknown(
          data['aggregate_id']!,
          _aggregateIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_aggregateIdMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  OutboxEventData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxEventData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      eventType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_type'],
      )!,
      aggregateType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}aggregate_type'],
      )!,
      aggregateId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}aggregate_id'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $OutboxEventTable createAlias(String alias) {
    return $OutboxEventTable(attachedDatabase, alias);
  }
}

class OutboxEventData extends DataClass implements Insertable<OutboxEventData> {
  final String id;
  final String eventType;
  final String aggregateType;
  final String aggregateId;
  final String payload;
  final String status;
  final DateTime createdAt;
  const OutboxEventData({
    required this.id,
    required this.eventType,
    required this.aggregateType,
    required this.aggregateId,
    required this.payload,
    required this.status,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['event_type'] = Variable<String>(eventType);
    map['aggregate_type'] = Variable<String>(aggregateType);
    map['aggregate_id'] = Variable<String>(aggregateId);
    map['payload'] = Variable<String>(payload);
    map['status'] = Variable<String>(status);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  OutboxEventCompanion toCompanion(bool nullToAbsent) {
    return OutboxEventCompanion(
      id: Value(id),
      eventType: Value(eventType),
      aggregateType: Value(aggregateType),
      aggregateId: Value(aggregateId),
      payload: Value(payload),
      status: Value(status),
      createdAt: Value(createdAt),
    );
  }

  factory OutboxEventData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxEventData(
      id: serializer.fromJson<String>(json['id']),
      eventType: serializer.fromJson<String>(json['eventType']),
      aggregateType: serializer.fromJson<String>(json['aggregateType']),
      aggregateId: serializer.fromJson<String>(json['aggregateId']),
      payload: serializer.fromJson<String>(json['payload']),
      status: serializer.fromJson<String>(json['status']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'eventType': serializer.toJson<String>(eventType),
      'aggregateType': serializer.toJson<String>(aggregateType),
      'aggregateId': serializer.toJson<String>(aggregateId),
      'payload': serializer.toJson<String>(payload),
      'status': serializer.toJson<String>(status),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  OutboxEventData copyWith({
    String? id,
    String? eventType,
    String? aggregateType,
    String? aggregateId,
    String? payload,
    String? status,
    DateTime? createdAt,
  }) => OutboxEventData(
    id: id ?? this.id,
    eventType: eventType ?? this.eventType,
    aggregateType: aggregateType ?? this.aggregateType,
    aggregateId: aggregateId ?? this.aggregateId,
    payload: payload ?? this.payload,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
  );
  OutboxEventData copyWithCompanion(OutboxEventCompanion data) {
    return OutboxEventData(
      id: data.id.present ? data.id.value : this.id,
      eventType: data.eventType.present ? data.eventType.value : this.eventType,
      aggregateType: data.aggregateType.present
          ? data.aggregateType.value
          : this.aggregateType,
      aggregateId: data.aggregateId.present
          ? data.aggregateId.value
          : this.aggregateId,
      payload: data.payload.present ? data.payload.value : this.payload,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxEventData(')
          ..write('id: $id, ')
          ..write('eventType: $eventType, ')
          ..write('aggregateType: $aggregateType, ')
          ..write('aggregateId: $aggregateId, ')
          ..write('payload: $payload, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    eventType,
    aggregateType,
    aggregateId,
    payload,
    status,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxEventData &&
          other.id == this.id &&
          other.eventType == this.eventType &&
          other.aggregateType == this.aggregateType &&
          other.aggregateId == this.aggregateId &&
          other.payload == this.payload &&
          other.status == this.status &&
          other.createdAt == this.createdAt);
}

class OutboxEventCompanion extends UpdateCompanion<OutboxEventData> {
  final Value<String> id;
  final Value<String> eventType;
  final Value<String> aggregateType;
  final Value<String> aggregateId;
  final Value<String> payload;
  final Value<String> status;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const OutboxEventCompanion({
    this.id = const Value.absent(),
    this.eventType = const Value.absent(),
    this.aggregateType = const Value.absent(),
    this.aggregateId = const Value.absent(),
    this.payload = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OutboxEventCompanion.insert({
    required String id,
    required String eventType,
    required String aggregateType,
    required String aggregateId,
    required String payload,
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       eventType = Value(eventType),
       aggregateType = Value(aggregateType),
       aggregateId = Value(aggregateId),
       payload = Value(payload);
  static Insertable<OutboxEventData> custom({
    Expression<String>? id,
    Expression<String>? eventType,
    Expression<String>? aggregateType,
    Expression<String>? aggregateId,
    Expression<String>? payload,
    Expression<String>? status,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (eventType != null) 'event_type': eventType,
      if (aggregateType != null) 'aggregate_type': aggregateType,
      if (aggregateId != null) 'aggregate_id': aggregateId,
      if (payload != null) 'payload': payload,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OutboxEventCompanion copyWith({
    Value<String>? id,
    Value<String>? eventType,
    Value<String>? aggregateType,
    Value<String>? aggregateId,
    Value<String>? payload,
    Value<String>? status,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return OutboxEventCompanion(
      id: id ?? this.id,
      eventType: eventType ?? this.eventType,
      aggregateType: aggregateType ?? this.aggregateType,
      aggregateId: aggregateId ?? this.aggregateId,
      payload: payload ?? this.payload,
      status: status ?? this.status,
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
    if (eventType.present) {
      map['event_type'] = Variable<String>(eventType.value);
    }
    if (aggregateType.present) {
      map['aggregate_type'] = Variable<String>(aggregateType.value);
    }
    if (aggregateId.present) {
      map['aggregate_id'] = Variable<String>(aggregateId.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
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
    return (StringBuffer('OutboxEventCompanion(')
          ..write('id: $id, ')
          ..write('eventType: $eventType, ')
          ..write('aggregateType: $aggregateType, ')
          ..write('aggregateId: $aggregateId, ')
          ..write('payload: $payload, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StockBatchTable extends StockBatch
    with TableInfo<$StockBatchTable, StockBatchData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StockBatchTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originalQuantityMeta = const VerificationMeta(
    'originalQuantity',
  );
  @override
  late final GeneratedColumn<double> originalQuantity = GeneratedColumn<double>(
    'original_quantity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _remainingQuantityMeta = const VerificationMeta(
    'remainingQuantity',
  );
  @override
  late final GeneratedColumn<double> remainingQuantity =
      GeneratedColumn<double>(
        'remaining_quantity',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _unitCostMeta = const VerificationMeta(
    'unitCost',
  );
  @override
  late final GeneratedColumn<int> unitCost = GeneratedColumn<int>(
    'unit_cost',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _receivedAtMeta = const VerificationMeta(
    'receivedAt',
  );
  @override
  late final GeneratedColumn<DateTime> receivedAt = GeneratedColumn<DateTime>(
    'received_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _expiryDateMeta = const VerificationMeta(
    'expiryDate',
  );
  @override
  late final GeneratedColumn<DateTime> expiryDate = GeneratedColumn<DateTime>(
    'expiry_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceTransactionIdMeta =
      const VerificationMeta('sourceTransactionId');
  @override
  late final GeneratedColumn<String> sourceTransactionId =
      GeneratedColumn<String>(
        'source_transaction_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _receivingItemIdMeta = const VerificationMeta(
    'receivingItemId',
  );
  @override
  late final GeneratedColumn<String> receivingItemId = GeneratedColumn<String>(
    'receiving_item_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    itemId,
    originalQuantity,
    remainingQuantity,
    unitCost,
    receivedAt,
    expiryDate,
    sourceTransactionId,
    receivingItemId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stock_batch';
  @override
  VerificationContext validateIntegrity(
    Insertable<StockBatchData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('original_quantity')) {
      context.handle(
        _originalQuantityMeta,
        originalQuantity.isAcceptableOrUnknown(
          data['original_quantity']!,
          _originalQuantityMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originalQuantityMeta);
    }
    if (data.containsKey('remaining_quantity')) {
      context.handle(
        _remainingQuantityMeta,
        remainingQuantity.isAcceptableOrUnknown(
          data['remaining_quantity']!,
          _remainingQuantityMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_remainingQuantityMeta);
    }
    if (data.containsKey('unit_cost')) {
      context.handle(
        _unitCostMeta,
        unitCost.isAcceptableOrUnknown(data['unit_cost']!, _unitCostMeta),
      );
    } else if (isInserting) {
      context.missing(_unitCostMeta);
    }
    if (data.containsKey('received_at')) {
      context.handle(
        _receivedAtMeta,
        receivedAt.isAcceptableOrUnknown(data['received_at']!, _receivedAtMeta),
      );
    }
    if (data.containsKey('expiry_date')) {
      context.handle(
        _expiryDateMeta,
        expiryDate.isAcceptableOrUnknown(data['expiry_date']!, _expiryDateMeta),
      );
    }
    if (data.containsKey('source_transaction_id')) {
      context.handle(
        _sourceTransactionIdMeta,
        sourceTransactionId.isAcceptableOrUnknown(
          data['source_transaction_id']!,
          _sourceTransactionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sourceTransactionIdMeta);
    }
    if (data.containsKey('receiving_item_id')) {
      context.handle(
        _receivingItemIdMeta,
        receivingItemId.isAcceptableOrUnknown(
          data['receiving_item_id']!,
          _receivingItemIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  StockBatchData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StockBatchData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      originalQuantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}original_quantity'],
      )!,
      remainingQuantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}remaining_quantity'],
      )!,
      unitCost: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unit_cost'],
      )!,
      receivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}received_at'],
      )!,
      expiryDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expiry_date'],
      ),
      sourceTransactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_transaction_id'],
      )!,
      receivingItemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}receiving_item_id'],
      ),
    );
  }

  @override
  $StockBatchTable createAlias(String alias) {
    return $StockBatchTable(attachedDatabase, alias);
  }
}

class StockBatchData extends DataClass implements Insertable<StockBatchData> {
  final String id;
  final String itemId;
  final double originalQuantity;
  final double remainingQuantity;
  final int unitCost;
  final DateTime receivedAt;
  final DateTime? expiryDate;
  final String sourceTransactionId;
  final String? receivingItemId;
  const StockBatchData({
    required this.id,
    required this.itemId,
    required this.originalQuantity,
    required this.remainingQuantity,
    required this.unitCost,
    required this.receivedAt,
    this.expiryDate,
    required this.sourceTransactionId,
    this.receivingItemId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['item_id'] = Variable<String>(itemId);
    map['original_quantity'] = Variable<double>(originalQuantity);
    map['remaining_quantity'] = Variable<double>(remainingQuantity);
    map['unit_cost'] = Variable<int>(unitCost);
    map['received_at'] = Variable<DateTime>(receivedAt);
    if (!nullToAbsent || expiryDate != null) {
      map['expiry_date'] = Variable<DateTime>(expiryDate);
    }
    map['source_transaction_id'] = Variable<String>(sourceTransactionId);
    if (!nullToAbsent || receivingItemId != null) {
      map['receiving_item_id'] = Variable<String>(receivingItemId);
    }
    return map;
  }

  StockBatchCompanion toCompanion(bool nullToAbsent) {
    return StockBatchCompanion(
      id: Value(id),
      itemId: Value(itemId),
      originalQuantity: Value(originalQuantity),
      remainingQuantity: Value(remainingQuantity),
      unitCost: Value(unitCost),
      receivedAt: Value(receivedAt),
      expiryDate: expiryDate == null && nullToAbsent
          ? const Value.absent()
          : Value(expiryDate),
      sourceTransactionId: Value(sourceTransactionId),
      receivingItemId: receivingItemId == null && nullToAbsent
          ? const Value.absent()
          : Value(receivingItemId),
    );
  }

  factory StockBatchData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StockBatchData(
      id: serializer.fromJson<String>(json['id']),
      itemId: serializer.fromJson<String>(json['itemId']),
      originalQuantity: serializer.fromJson<double>(json['originalQuantity']),
      remainingQuantity: serializer.fromJson<double>(json['remainingQuantity']),
      unitCost: serializer.fromJson<int>(json['unitCost']),
      receivedAt: serializer.fromJson<DateTime>(json['receivedAt']),
      expiryDate: serializer.fromJson<DateTime?>(json['expiryDate']),
      sourceTransactionId: serializer.fromJson<String>(
        json['sourceTransactionId'],
      ),
      receivingItemId: serializer.fromJson<String?>(json['receivingItemId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'itemId': serializer.toJson<String>(itemId),
      'originalQuantity': serializer.toJson<double>(originalQuantity),
      'remainingQuantity': serializer.toJson<double>(remainingQuantity),
      'unitCost': serializer.toJson<int>(unitCost),
      'receivedAt': serializer.toJson<DateTime>(receivedAt),
      'expiryDate': serializer.toJson<DateTime?>(expiryDate),
      'sourceTransactionId': serializer.toJson<String>(sourceTransactionId),
      'receivingItemId': serializer.toJson<String?>(receivingItemId),
    };
  }

  StockBatchData copyWith({
    String? id,
    String? itemId,
    double? originalQuantity,
    double? remainingQuantity,
    int? unitCost,
    DateTime? receivedAt,
    Value<DateTime?> expiryDate = const Value.absent(),
    String? sourceTransactionId,
    Value<String?> receivingItemId = const Value.absent(),
  }) => StockBatchData(
    id: id ?? this.id,
    itemId: itemId ?? this.itemId,
    originalQuantity: originalQuantity ?? this.originalQuantity,
    remainingQuantity: remainingQuantity ?? this.remainingQuantity,
    unitCost: unitCost ?? this.unitCost,
    receivedAt: receivedAt ?? this.receivedAt,
    expiryDate: expiryDate.present ? expiryDate.value : this.expiryDate,
    sourceTransactionId: sourceTransactionId ?? this.sourceTransactionId,
    receivingItemId: receivingItemId.present
        ? receivingItemId.value
        : this.receivingItemId,
  );
  StockBatchData copyWithCompanion(StockBatchCompanion data) {
    return StockBatchData(
      id: data.id.present ? data.id.value : this.id,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      originalQuantity: data.originalQuantity.present
          ? data.originalQuantity.value
          : this.originalQuantity,
      remainingQuantity: data.remainingQuantity.present
          ? data.remainingQuantity.value
          : this.remainingQuantity,
      unitCost: data.unitCost.present ? data.unitCost.value : this.unitCost,
      receivedAt: data.receivedAt.present
          ? data.receivedAt.value
          : this.receivedAt,
      expiryDate: data.expiryDate.present
          ? data.expiryDate.value
          : this.expiryDate,
      sourceTransactionId: data.sourceTransactionId.present
          ? data.sourceTransactionId.value
          : this.sourceTransactionId,
      receivingItemId: data.receivingItemId.present
          ? data.receivingItemId.value
          : this.receivingItemId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StockBatchData(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('originalQuantity: $originalQuantity, ')
          ..write('remainingQuantity: $remainingQuantity, ')
          ..write('unitCost: $unitCost, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('sourceTransactionId: $sourceTransactionId, ')
          ..write('receivingItemId: $receivingItemId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    itemId,
    originalQuantity,
    remainingQuantity,
    unitCost,
    receivedAt,
    expiryDate,
    sourceTransactionId,
    receivingItemId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StockBatchData &&
          other.id == this.id &&
          other.itemId == this.itemId &&
          other.originalQuantity == this.originalQuantity &&
          other.remainingQuantity == this.remainingQuantity &&
          other.unitCost == this.unitCost &&
          other.receivedAt == this.receivedAt &&
          other.expiryDate == this.expiryDate &&
          other.sourceTransactionId == this.sourceTransactionId &&
          other.receivingItemId == this.receivingItemId);
}

class StockBatchCompanion extends UpdateCompanion<StockBatchData> {
  final Value<String> id;
  final Value<String> itemId;
  final Value<double> originalQuantity;
  final Value<double> remainingQuantity;
  final Value<int> unitCost;
  final Value<DateTime> receivedAt;
  final Value<DateTime?> expiryDate;
  final Value<String> sourceTransactionId;
  final Value<String?> receivingItemId;
  final Value<int> rowid;
  const StockBatchCompanion({
    this.id = const Value.absent(),
    this.itemId = const Value.absent(),
    this.originalQuantity = const Value.absent(),
    this.remainingQuantity = const Value.absent(),
    this.unitCost = const Value.absent(),
    this.receivedAt = const Value.absent(),
    this.expiryDate = const Value.absent(),
    this.sourceTransactionId = const Value.absent(),
    this.receivingItemId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StockBatchCompanion.insert({
    required String id,
    required String itemId,
    required double originalQuantity,
    required double remainingQuantity,
    required int unitCost,
    this.receivedAt = const Value.absent(),
    this.expiryDate = const Value.absent(),
    required String sourceTransactionId,
    this.receivingItemId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       itemId = Value(itemId),
       originalQuantity = Value(originalQuantity),
       remainingQuantity = Value(remainingQuantity),
       unitCost = Value(unitCost),
       sourceTransactionId = Value(sourceTransactionId);
  static Insertable<StockBatchData> custom({
    Expression<String>? id,
    Expression<String>? itemId,
    Expression<double>? originalQuantity,
    Expression<double>? remainingQuantity,
    Expression<int>? unitCost,
    Expression<DateTime>? receivedAt,
    Expression<DateTime>? expiryDate,
    Expression<String>? sourceTransactionId,
    Expression<String>? receivingItemId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (itemId != null) 'item_id': itemId,
      if (originalQuantity != null) 'original_quantity': originalQuantity,
      if (remainingQuantity != null) 'remaining_quantity': remainingQuantity,
      if (unitCost != null) 'unit_cost': unitCost,
      if (receivedAt != null) 'received_at': receivedAt,
      if (expiryDate != null) 'expiry_date': expiryDate,
      if (sourceTransactionId != null)
        'source_transaction_id': sourceTransactionId,
      if (receivingItemId != null) 'receiving_item_id': receivingItemId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StockBatchCompanion copyWith({
    Value<String>? id,
    Value<String>? itemId,
    Value<double>? originalQuantity,
    Value<double>? remainingQuantity,
    Value<int>? unitCost,
    Value<DateTime>? receivedAt,
    Value<DateTime?>? expiryDate,
    Value<String>? sourceTransactionId,
    Value<String?>? receivingItemId,
    Value<int>? rowid,
  }) {
    return StockBatchCompanion(
      id: id ?? this.id,
      itemId: itemId ?? this.itemId,
      originalQuantity: originalQuantity ?? this.originalQuantity,
      remainingQuantity: remainingQuantity ?? this.remainingQuantity,
      unitCost: unitCost ?? this.unitCost,
      receivedAt: receivedAt ?? this.receivedAt,
      expiryDate: expiryDate ?? this.expiryDate,
      sourceTransactionId: sourceTransactionId ?? this.sourceTransactionId,
      receivingItemId: receivingItemId ?? this.receivingItemId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (originalQuantity.present) {
      map['original_quantity'] = Variable<double>(originalQuantity.value);
    }
    if (remainingQuantity.present) {
      map['remaining_quantity'] = Variable<double>(remainingQuantity.value);
    }
    if (unitCost.present) {
      map['unit_cost'] = Variable<int>(unitCost.value);
    }
    if (receivedAt.present) {
      map['received_at'] = Variable<DateTime>(receivedAt.value);
    }
    if (expiryDate.present) {
      map['expiry_date'] = Variable<DateTime>(expiryDate.value);
    }
    if (sourceTransactionId.present) {
      map['source_transaction_id'] = Variable<String>(
        sourceTransactionId.value,
      );
    }
    if (receivingItemId.present) {
      map['receiving_item_id'] = Variable<String>(receivingItemId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StockBatchCompanion(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('originalQuantity: $originalQuantity, ')
          ..write('remainingQuantity: $remainingQuantity, ')
          ..write('unitCost: $unitCost, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('sourceTransactionId: $sourceTransactionId, ')
          ..write('receivingItemId: $receivingItemId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SaleItemBatchTable extends SaleItemBatch
    with TableInfo<$SaleItemBatchTable, SaleItemBatchData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SaleItemBatchTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _saleItemIdMeta = const VerificationMeta(
    'saleItemId',
  );
  @override
  late final GeneratedColumn<String> saleItemId = GeneratedColumn<String>(
    'sale_item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _batchIdMeta = const VerificationMeta(
    'batchId',
  );
  @override
  late final GeneratedColumn<String> batchId = GeneratedColumn<String>(
    'batch_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _consumedQuantityMeta = const VerificationMeta(
    'consumedQuantity',
  );
  @override
  late final GeneratedColumn<double> consumedQuantity = GeneratedColumn<double>(
    'consumed_quantity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitCostMeta = const VerificationMeta(
    'unitCost',
  );
  @override
  late final GeneratedColumn<int> unitCost = GeneratedColumn<int>(
    'unit_cost',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _consumedCostMeta = const VerificationMeta(
    'consumedCost',
  );
  @override
  late final GeneratedColumn<int> consumedCost = GeneratedColumn<int>(
    'consumed_cost',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    saleItemId,
    batchId,
    consumedQuantity,
    unitCost,
    consumedCost,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sale_item_batch';
  @override
  VerificationContext validateIntegrity(
    Insertable<SaleItemBatchData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('sale_item_id')) {
      context.handle(
        _saleItemIdMeta,
        saleItemId.isAcceptableOrUnknown(
          data['sale_item_id']!,
          _saleItemIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_saleItemIdMeta);
    }
    if (data.containsKey('batch_id')) {
      context.handle(
        _batchIdMeta,
        batchId.isAcceptableOrUnknown(data['batch_id']!, _batchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_batchIdMeta);
    }
    if (data.containsKey('consumed_quantity')) {
      context.handle(
        _consumedQuantityMeta,
        consumedQuantity.isAcceptableOrUnknown(
          data['consumed_quantity']!,
          _consumedQuantityMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_consumedQuantityMeta);
    }
    if (data.containsKey('unit_cost')) {
      context.handle(
        _unitCostMeta,
        unitCost.isAcceptableOrUnknown(data['unit_cost']!, _unitCostMeta),
      );
    } else if (isInserting) {
      context.missing(_unitCostMeta);
    }
    if (data.containsKey('consumed_cost')) {
      context.handle(
        _consumedCostMeta,
        consumedCost.isAcceptableOrUnknown(
          data['consumed_cost']!,
          _consumedCostMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_consumedCostMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {saleItemId, batchId};
  @override
  SaleItemBatchData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SaleItemBatchData(
      saleItemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sale_item_id'],
      )!,
      batchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}batch_id'],
      )!,
      consumedQuantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}consumed_quantity'],
      )!,
      unitCost: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unit_cost'],
      )!,
      consumedCost: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}consumed_cost'],
      )!,
    );
  }

  @override
  $SaleItemBatchTable createAlias(String alias) {
    return $SaleItemBatchTable(attachedDatabase, alias);
  }
}

class SaleItemBatchData extends DataClass
    implements Insertable<SaleItemBatchData> {
  final String saleItemId;
  final String batchId;
  final double consumedQuantity;
  final int unitCost;
  final int consumedCost;
  const SaleItemBatchData({
    required this.saleItemId,
    required this.batchId,
    required this.consumedQuantity,
    required this.unitCost,
    required this.consumedCost,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['sale_item_id'] = Variable<String>(saleItemId);
    map['batch_id'] = Variable<String>(batchId);
    map['consumed_quantity'] = Variable<double>(consumedQuantity);
    map['unit_cost'] = Variable<int>(unitCost);
    map['consumed_cost'] = Variable<int>(consumedCost);
    return map;
  }

  SaleItemBatchCompanion toCompanion(bool nullToAbsent) {
    return SaleItemBatchCompanion(
      saleItemId: Value(saleItemId),
      batchId: Value(batchId),
      consumedQuantity: Value(consumedQuantity),
      unitCost: Value(unitCost),
      consumedCost: Value(consumedCost),
    );
  }

  factory SaleItemBatchData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SaleItemBatchData(
      saleItemId: serializer.fromJson<String>(json['saleItemId']),
      batchId: serializer.fromJson<String>(json['batchId']),
      consumedQuantity: serializer.fromJson<double>(json['consumedQuantity']),
      unitCost: serializer.fromJson<int>(json['unitCost']),
      consumedCost: serializer.fromJson<int>(json['consumedCost']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'saleItemId': serializer.toJson<String>(saleItemId),
      'batchId': serializer.toJson<String>(batchId),
      'consumedQuantity': serializer.toJson<double>(consumedQuantity),
      'unitCost': serializer.toJson<int>(unitCost),
      'consumedCost': serializer.toJson<int>(consumedCost),
    };
  }

  SaleItemBatchData copyWith({
    String? saleItemId,
    String? batchId,
    double? consumedQuantity,
    int? unitCost,
    int? consumedCost,
  }) => SaleItemBatchData(
    saleItemId: saleItemId ?? this.saleItemId,
    batchId: batchId ?? this.batchId,
    consumedQuantity: consumedQuantity ?? this.consumedQuantity,
    unitCost: unitCost ?? this.unitCost,
    consumedCost: consumedCost ?? this.consumedCost,
  );
  SaleItemBatchData copyWithCompanion(SaleItemBatchCompanion data) {
    return SaleItemBatchData(
      saleItemId: data.saleItemId.present
          ? data.saleItemId.value
          : this.saleItemId,
      batchId: data.batchId.present ? data.batchId.value : this.batchId,
      consumedQuantity: data.consumedQuantity.present
          ? data.consumedQuantity.value
          : this.consumedQuantity,
      unitCost: data.unitCost.present ? data.unitCost.value : this.unitCost,
      consumedCost: data.consumedCost.present
          ? data.consumedCost.value
          : this.consumedCost,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SaleItemBatchData(')
          ..write('saleItemId: $saleItemId, ')
          ..write('batchId: $batchId, ')
          ..write('consumedQuantity: $consumedQuantity, ')
          ..write('unitCost: $unitCost, ')
          ..write('consumedCost: $consumedCost')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    saleItemId,
    batchId,
    consumedQuantity,
    unitCost,
    consumedCost,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SaleItemBatchData &&
          other.saleItemId == this.saleItemId &&
          other.batchId == this.batchId &&
          other.consumedQuantity == this.consumedQuantity &&
          other.unitCost == this.unitCost &&
          other.consumedCost == this.consumedCost);
}

class SaleItemBatchCompanion extends UpdateCompanion<SaleItemBatchData> {
  final Value<String> saleItemId;
  final Value<String> batchId;
  final Value<double> consumedQuantity;
  final Value<int> unitCost;
  final Value<int> consumedCost;
  final Value<int> rowid;
  const SaleItemBatchCompanion({
    this.saleItemId = const Value.absent(),
    this.batchId = const Value.absent(),
    this.consumedQuantity = const Value.absent(),
    this.unitCost = const Value.absent(),
    this.consumedCost = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SaleItemBatchCompanion.insert({
    required String saleItemId,
    required String batchId,
    required double consumedQuantity,
    required int unitCost,
    required int consumedCost,
    this.rowid = const Value.absent(),
  }) : saleItemId = Value(saleItemId),
       batchId = Value(batchId),
       consumedQuantity = Value(consumedQuantity),
       unitCost = Value(unitCost),
       consumedCost = Value(consumedCost);
  static Insertable<SaleItemBatchData> custom({
    Expression<String>? saleItemId,
    Expression<String>? batchId,
    Expression<double>? consumedQuantity,
    Expression<int>? unitCost,
    Expression<int>? consumedCost,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (saleItemId != null) 'sale_item_id': saleItemId,
      if (batchId != null) 'batch_id': batchId,
      if (consumedQuantity != null) 'consumed_quantity': consumedQuantity,
      if (unitCost != null) 'unit_cost': unitCost,
      if (consumedCost != null) 'consumed_cost': consumedCost,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SaleItemBatchCompanion copyWith({
    Value<String>? saleItemId,
    Value<String>? batchId,
    Value<double>? consumedQuantity,
    Value<int>? unitCost,
    Value<int>? consumedCost,
    Value<int>? rowid,
  }) {
    return SaleItemBatchCompanion(
      saleItemId: saleItemId ?? this.saleItemId,
      batchId: batchId ?? this.batchId,
      consumedQuantity: consumedQuantity ?? this.consumedQuantity,
      unitCost: unitCost ?? this.unitCost,
      consumedCost: consumedCost ?? this.consumedCost,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (saleItemId.present) {
      map['sale_item_id'] = Variable<String>(saleItemId.value);
    }
    if (batchId.present) {
      map['batch_id'] = Variable<String>(batchId.value);
    }
    if (consumedQuantity.present) {
      map['consumed_quantity'] = Variable<double>(consumedQuantity.value);
    }
    if (unitCost.present) {
      map['unit_cost'] = Variable<int>(unitCost.value);
    }
    if (consumedCost.present) {
      map['consumed_cost'] = Variable<int>(consumedCost.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SaleItemBatchCompanion(')
          ..write('saleItemId: $saleItemId, ')
          ..write('batchId: $batchId, ')
          ..write('consumedQuantity: $consumedQuantity, ')
          ..write('unitCost: $unitCost, ')
          ..write('consumedCost: $consumedCost, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CashTransactionTable extends CashTransaction
    with TableInfo<$CashTransactionTable, CashTransactionData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CashTransactionTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refNoMeta = const VerificationMeta('refNo');
  @override
  late final GeneratedColumn<String> refNo = GeneratedColumn<String>(
    'ref_no',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _directionMeta = const VerificationMeta(
    'direction',
  );
  @override
  late final GeneratedColumn<String> direction = GeneratedColumn<String>(
    'direction',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _saleIdMeta = const VerificationMeta('saleId');
  @override
  late final GeneratedColumn<String> saleId = GeneratedColumn<String>(
    'sale_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdByMeta = const VerificationMeta(
    'createdBy',
  );
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
    'created_by',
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    refNo,
    direction,
    type,
    amount,
    saleId,
    customerId,
    note,
    createdBy,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cash_transaction';
  @override
  VerificationContext validateIntegrity(
    Insertable<CashTransactionData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('ref_no')) {
      context.handle(
        _refNoMeta,
        refNo.isAcceptableOrUnknown(data['ref_no']!, _refNoMeta),
      );
    } else if (isInserting) {
      context.missing(_refNoMeta);
    }
    if (data.containsKey('direction')) {
      context.handle(
        _directionMeta,
        direction.isAcceptableOrUnknown(data['direction']!, _directionMeta),
      );
    } else if (isInserting) {
      context.missing(_directionMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('sale_id')) {
      context.handle(
        _saleIdMeta,
        saleId.isAcceptableOrUnknown(data['sale_id']!, _saleIdMeta),
      );
    }
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    } else if (isInserting) {
      context.missing(_createdByMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  CashTransactionData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CashTransactionData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      refNo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ref_no'],
      )!,
      direction: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}direction'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      saleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sale_id'],
      ),
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_id'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CashTransactionTable createAlias(String alias) {
    return $CashTransactionTable(attachedDatabase, alias);
  }
}

class CashTransactionData extends DataClass
    implements Insertable<CashTransactionData> {
  final String id;
  final String refNo;
  final String direction;
  final String type;
  final int amount;
  final String? saleId;
  final String? customerId;
  final String? note;
  final String createdBy;
  final DateTime createdAt;
  const CashTransactionData({
    required this.id,
    required this.refNo,
    required this.direction,
    required this.type,
    required this.amount,
    this.saleId,
    this.customerId,
    this.note,
    required this.createdBy,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['ref_no'] = Variable<String>(refNo);
    map['direction'] = Variable<String>(direction);
    map['type'] = Variable<String>(type);
    map['amount'] = Variable<int>(amount);
    if (!nullToAbsent || saleId != null) {
      map['sale_id'] = Variable<String>(saleId);
    }
    if (!nullToAbsent || customerId != null) {
      map['customer_id'] = Variable<String>(customerId);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['created_by'] = Variable<String>(createdBy);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  CashTransactionCompanion toCompanion(bool nullToAbsent) {
    return CashTransactionCompanion(
      id: Value(id),
      refNo: Value(refNo),
      direction: Value(direction),
      type: Value(type),
      amount: Value(amount),
      saleId: saleId == null && nullToAbsent
          ? const Value.absent()
          : Value(saleId),
      customerId: customerId == null && nullToAbsent
          ? const Value.absent()
          : Value(customerId),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      createdBy: Value(createdBy),
      createdAt: Value(createdAt),
    );
  }

  factory CashTransactionData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CashTransactionData(
      id: serializer.fromJson<String>(json['id']),
      refNo: serializer.fromJson<String>(json['refNo']),
      direction: serializer.fromJson<String>(json['direction']),
      type: serializer.fromJson<String>(json['type']),
      amount: serializer.fromJson<int>(json['amount']),
      saleId: serializer.fromJson<String?>(json['saleId']),
      customerId: serializer.fromJson<String?>(json['customerId']),
      note: serializer.fromJson<String?>(json['note']),
      createdBy: serializer.fromJson<String>(json['createdBy']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'refNo': serializer.toJson<String>(refNo),
      'direction': serializer.toJson<String>(direction),
      'type': serializer.toJson<String>(type),
      'amount': serializer.toJson<int>(amount),
      'saleId': serializer.toJson<String?>(saleId),
      'customerId': serializer.toJson<String?>(customerId),
      'note': serializer.toJson<String?>(note),
      'createdBy': serializer.toJson<String>(createdBy),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  CashTransactionData copyWith({
    String? id,
    String? refNo,
    String? direction,
    String? type,
    int? amount,
    Value<String?> saleId = const Value.absent(),
    Value<String?> customerId = const Value.absent(),
    Value<String?> note = const Value.absent(),
    String? createdBy,
    DateTime? createdAt,
  }) => CashTransactionData(
    id: id ?? this.id,
    refNo: refNo ?? this.refNo,
    direction: direction ?? this.direction,
    type: type ?? this.type,
    amount: amount ?? this.amount,
    saleId: saleId.present ? saleId.value : this.saleId,
    customerId: customerId.present ? customerId.value : this.customerId,
    note: note.present ? note.value : this.note,
    createdBy: createdBy ?? this.createdBy,
    createdAt: createdAt ?? this.createdAt,
  );
  CashTransactionData copyWithCompanion(CashTransactionCompanion data) {
    return CashTransactionData(
      id: data.id.present ? data.id.value : this.id,
      refNo: data.refNo.present ? data.refNo.value : this.refNo,
      direction: data.direction.present ? data.direction.value : this.direction,
      type: data.type.present ? data.type.value : this.type,
      amount: data.amount.present ? data.amount.value : this.amount,
      saleId: data.saleId.present ? data.saleId.value : this.saleId,
      customerId: data.customerId.present
          ? data.customerId.value
          : this.customerId,
      note: data.note.present ? data.note.value : this.note,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CashTransactionData(')
          ..write('id: $id, ')
          ..write('refNo: $refNo, ')
          ..write('direction: $direction, ')
          ..write('type: $type, ')
          ..write('amount: $amount, ')
          ..write('saleId: $saleId, ')
          ..write('customerId: $customerId, ')
          ..write('note: $note, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    refNo,
    direction,
    type,
    amount,
    saleId,
    customerId,
    note,
    createdBy,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CashTransactionData &&
          other.id == this.id &&
          other.refNo == this.refNo &&
          other.direction == this.direction &&
          other.type == this.type &&
          other.amount == this.amount &&
          other.saleId == this.saleId &&
          other.customerId == this.customerId &&
          other.note == this.note &&
          other.createdBy == this.createdBy &&
          other.createdAt == this.createdAt);
}

class CashTransactionCompanion extends UpdateCompanion<CashTransactionData> {
  final Value<String> id;
  final Value<String> refNo;
  final Value<String> direction;
  final Value<String> type;
  final Value<int> amount;
  final Value<String?> saleId;
  final Value<String?> customerId;
  final Value<String?> note;
  final Value<String> createdBy;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const CashTransactionCompanion({
    this.id = const Value.absent(),
    this.refNo = const Value.absent(),
    this.direction = const Value.absent(),
    this.type = const Value.absent(),
    this.amount = const Value.absent(),
    this.saleId = const Value.absent(),
    this.customerId = const Value.absent(),
    this.note = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CashTransactionCompanion.insert({
    required String id,
    required String refNo,
    required String direction,
    required String type,
    required int amount,
    this.saleId = const Value.absent(),
    this.customerId = const Value.absent(),
    this.note = const Value.absent(),
    required String createdBy,
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       refNo = Value(refNo),
       direction = Value(direction),
       type = Value(type),
       amount = Value(amount),
       createdBy = Value(createdBy);
  static Insertable<CashTransactionData> custom({
    Expression<String>? id,
    Expression<String>? refNo,
    Expression<String>? direction,
    Expression<String>? type,
    Expression<int>? amount,
    Expression<String>? saleId,
    Expression<String>? customerId,
    Expression<String>? note,
    Expression<String>? createdBy,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (refNo != null) 'ref_no': refNo,
      if (direction != null) 'direction': direction,
      if (type != null) 'type': type,
      if (amount != null) 'amount': amount,
      if (saleId != null) 'sale_id': saleId,
      if (customerId != null) 'customer_id': customerId,
      if (note != null) 'note': note,
      if (createdBy != null) 'created_by': createdBy,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CashTransactionCompanion copyWith({
    Value<String>? id,
    Value<String>? refNo,
    Value<String>? direction,
    Value<String>? type,
    Value<int>? amount,
    Value<String?>? saleId,
    Value<String?>? customerId,
    Value<String?>? note,
    Value<String>? createdBy,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return CashTransactionCompanion(
      id: id ?? this.id,
      refNo: refNo ?? this.refNo,
      direction: direction ?? this.direction,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      saleId: saleId ?? this.saleId,
      customerId: customerId ?? this.customerId,
      note: note ?? this.note,
      createdBy: createdBy ?? this.createdBy,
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
    if (refNo.present) {
      map['ref_no'] = Variable<String>(refNo.value);
    }
    if (direction.present) {
      map['direction'] = Variable<String>(direction.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (saleId.present) {
      map['sale_id'] = Variable<String>(saleId.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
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
    return (StringBuffer('CashTransactionCompanion(')
          ..write('id: $id, ')
          ..write('refNo: $refNo, ')
          ..write('direction: $direction, ')
          ..write('type: $type, ')
          ..write('amount: $amount, ')
          ..write('saleId: $saleId, ')
          ..write('customerId: $customerId, ')
          ..write('note: $note, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CashCountTable extends CashCount
    with TableInfo<$CashCountTable, CashCountData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CashCountTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refNoMeta = const VerificationMeta('refNo');
  @override
  late final GeneratedColumn<String> refNo = GeneratedColumn<String>(
    'ref_no',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _countDateMeta = const VerificationMeta(
    'countDate',
  );
  @override
  late final GeneratedColumn<DateTime> countDate = GeneratedColumn<DateTime>(
    'count_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _expectedCashMeta = const VerificationMeta(
    'expectedCash',
  );
  @override
  late final GeneratedColumn<int> expectedCash = GeneratedColumn<int>(
    'expected_cash',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actualCashMeta = const VerificationMeta(
    'actualCash',
  );
  @override
  late final GeneratedColumn<int> actualCash = GeneratedColumn<int>(
    'actual_cash',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _differenceMeta = const VerificationMeta(
    'difference',
  );
  @override
  late final GeneratedColumn<int> difference = GeneratedColumn<int>(
    'difference',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _countedByMeta = const VerificationMeta(
    'countedBy',
  );
  @override
  late final GeneratedColumn<String> countedBy = GeneratedColumn<String>(
    'counted_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _countedAtMeta = const VerificationMeta(
    'countedAt',
  );
  @override
  late final GeneratedColumn<DateTime> countedAt = GeneratedColumn<DateTime>(
    'counted_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    refNo,
    countDate,
    expectedCash,
    actualCash,
    difference,
    note,
    countedBy,
    countedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cash_count';
  @override
  VerificationContext validateIntegrity(
    Insertable<CashCountData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('ref_no')) {
      context.handle(
        _refNoMeta,
        refNo.isAcceptableOrUnknown(data['ref_no']!, _refNoMeta),
      );
    } else if (isInserting) {
      context.missing(_refNoMeta);
    }
    if (data.containsKey('count_date')) {
      context.handle(
        _countDateMeta,
        countDate.isAcceptableOrUnknown(data['count_date']!, _countDateMeta),
      );
    }
    if (data.containsKey('expected_cash')) {
      context.handle(
        _expectedCashMeta,
        expectedCash.isAcceptableOrUnknown(
          data['expected_cash']!,
          _expectedCashMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_expectedCashMeta);
    }
    if (data.containsKey('actual_cash')) {
      context.handle(
        _actualCashMeta,
        actualCash.isAcceptableOrUnknown(data['actual_cash']!, _actualCashMeta),
      );
    } else if (isInserting) {
      context.missing(_actualCashMeta);
    }
    if (data.containsKey('difference')) {
      context.handle(
        _differenceMeta,
        difference.isAcceptableOrUnknown(data['difference']!, _differenceMeta),
      );
    } else if (isInserting) {
      context.missing(_differenceMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('counted_by')) {
      context.handle(
        _countedByMeta,
        countedBy.isAcceptableOrUnknown(data['counted_by']!, _countedByMeta),
      );
    } else if (isInserting) {
      context.missing(_countedByMeta);
    }
    if (data.containsKey('counted_at')) {
      context.handle(
        _countedAtMeta,
        countedAt.isAcceptableOrUnknown(data['counted_at']!, _countedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  CashCountData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CashCountData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      refNo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ref_no'],
      )!,
      countDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}count_date'],
      )!,
      expectedCash: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expected_cash'],
      )!,
      actualCash: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actual_cash'],
      )!,
      difference: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}difference'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      countedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}counted_by'],
      )!,
      countedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}counted_at'],
      )!,
    );
  }

  @override
  $CashCountTable createAlias(String alias) {
    return $CashCountTable(attachedDatabase, alias);
  }
}

class CashCountData extends DataClass implements Insertable<CashCountData> {
  final String id;
  final String refNo;
  final DateTime countDate;
  final int expectedCash;
  final int actualCash;
  final int difference;
  final String? note;
  final String countedBy;
  final DateTime countedAt;
  const CashCountData({
    required this.id,
    required this.refNo,
    required this.countDate,
    required this.expectedCash,
    required this.actualCash,
    required this.difference,
    this.note,
    required this.countedBy,
    required this.countedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['ref_no'] = Variable<String>(refNo);
    map['count_date'] = Variable<DateTime>(countDate);
    map['expected_cash'] = Variable<int>(expectedCash);
    map['actual_cash'] = Variable<int>(actualCash);
    map['difference'] = Variable<int>(difference);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['counted_by'] = Variable<String>(countedBy);
    map['counted_at'] = Variable<DateTime>(countedAt);
    return map;
  }

  CashCountCompanion toCompanion(bool nullToAbsent) {
    return CashCountCompanion(
      id: Value(id),
      refNo: Value(refNo),
      countDate: Value(countDate),
      expectedCash: Value(expectedCash),
      actualCash: Value(actualCash),
      difference: Value(difference),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      countedBy: Value(countedBy),
      countedAt: Value(countedAt),
    );
  }

  factory CashCountData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CashCountData(
      id: serializer.fromJson<String>(json['id']),
      refNo: serializer.fromJson<String>(json['refNo']),
      countDate: serializer.fromJson<DateTime>(json['countDate']),
      expectedCash: serializer.fromJson<int>(json['expectedCash']),
      actualCash: serializer.fromJson<int>(json['actualCash']),
      difference: serializer.fromJson<int>(json['difference']),
      note: serializer.fromJson<String?>(json['note']),
      countedBy: serializer.fromJson<String>(json['countedBy']),
      countedAt: serializer.fromJson<DateTime>(json['countedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'refNo': serializer.toJson<String>(refNo),
      'countDate': serializer.toJson<DateTime>(countDate),
      'expectedCash': serializer.toJson<int>(expectedCash),
      'actualCash': serializer.toJson<int>(actualCash),
      'difference': serializer.toJson<int>(difference),
      'note': serializer.toJson<String?>(note),
      'countedBy': serializer.toJson<String>(countedBy),
      'countedAt': serializer.toJson<DateTime>(countedAt),
    };
  }

  CashCountData copyWith({
    String? id,
    String? refNo,
    DateTime? countDate,
    int? expectedCash,
    int? actualCash,
    int? difference,
    Value<String?> note = const Value.absent(),
    String? countedBy,
    DateTime? countedAt,
  }) => CashCountData(
    id: id ?? this.id,
    refNo: refNo ?? this.refNo,
    countDate: countDate ?? this.countDate,
    expectedCash: expectedCash ?? this.expectedCash,
    actualCash: actualCash ?? this.actualCash,
    difference: difference ?? this.difference,
    note: note.present ? note.value : this.note,
    countedBy: countedBy ?? this.countedBy,
    countedAt: countedAt ?? this.countedAt,
  );
  CashCountData copyWithCompanion(CashCountCompanion data) {
    return CashCountData(
      id: data.id.present ? data.id.value : this.id,
      refNo: data.refNo.present ? data.refNo.value : this.refNo,
      countDate: data.countDate.present ? data.countDate.value : this.countDate,
      expectedCash: data.expectedCash.present
          ? data.expectedCash.value
          : this.expectedCash,
      actualCash: data.actualCash.present
          ? data.actualCash.value
          : this.actualCash,
      difference: data.difference.present
          ? data.difference.value
          : this.difference,
      note: data.note.present ? data.note.value : this.note,
      countedBy: data.countedBy.present ? data.countedBy.value : this.countedBy,
      countedAt: data.countedAt.present ? data.countedAt.value : this.countedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CashCountData(')
          ..write('id: $id, ')
          ..write('refNo: $refNo, ')
          ..write('countDate: $countDate, ')
          ..write('expectedCash: $expectedCash, ')
          ..write('actualCash: $actualCash, ')
          ..write('difference: $difference, ')
          ..write('note: $note, ')
          ..write('countedBy: $countedBy, ')
          ..write('countedAt: $countedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    refNo,
    countDate,
    expectedCash,
    actualCash,
    difference,
    note,
    countedBy,
    countedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CashCountData &&
          other.id == this.id &&
          other.refNo == this.refNo &&
          other.countDate == this.countDate &&
          other.expectedCash == this.expectedCash &&
          other.actualCash == this.actualCash &&
          other.difference == this.difference &&
          other.note == this.note &&
          other.countedBy == this.countedBy &&
          other.countedAt == this.countedAt);
}

class CashCountCompanion extends UpdateCompanion<CashCountData> {
  final Value<String> id;
  final Value<String> refNo;
  final Value<DateTime> countDate;
  final Value<int> expectedCash;
  final Value<int> actualCash;
  final Value<int> difference;
  final Value<String?> note;
  final Value<String> countedBy;
  final Value<DateTime> countedAt;
  final Value<int> rowid;
  const CashCountCompanion({
    this.id = const Value.absent(),
    this.refNo = const Value.absent(),
    this.countDate = const Value.absent(),
    this.expectedCash = const Value.absent(),
    this.actualCash = const Value.absent(),
    this.difference = const Value.absent(),
    this.note = const Value.absent(),
    this.countedBy = const Value.absent(),
    this.countedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CashCountCompanion.insert({
    required String id,
    required String refNo,
    this.countDate = const Value.absent(),
    required int expectedCash,
    required int actualCash,
    required int difference,
    this.note = const Value.absent(),
    required String countedBy,
    this.countedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       refNo = Value(refNo),
       expectedCash = Value(expectedCash),
       actualCash = Value(actualCash),
       difference = Value(difference),
       countedBy = Value(countedBy);
  static Insertable<CashCountData> custom({
    Expression<String>? id,
    Expression<String>? refNo,
    Expression<DateTime>? countDate,
    Expression<int>? expectedCash,
    Expression<int>? actualCash,
    Expression<int>? difference,
    Expression<String>? note,
    Expression<String>? countedBy,
    Expression<DateTime>? countedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (refNo != null) 'ref_no': refNo,
      if (countDate != null) 'count_date': countDate,
      if (expectedCash != null) 'expected_cash': expectedCash,
      if (actualCash != null) 'actual_cash': actualCash,
      if (difference != null) 'difference': difference,
      if (note != null) 'note': note,
      if (countedBy != null) 'counted_by': countedBy,
      if (countedAt != null) 'counted_at': countedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CashCountCompanion copyWith({
    Value<String>? id,
    Value<String>? refNo,
    Value<DateTime>? countDate,
    Value<int>? expectedCash,
    Value<int>? actualCash,
    Value<int>? difference,
    Value<String?>? note,
    Value<String>? countedBy,
    Value<DateTime>? countedAt,
    Value<int>? rowid,
  }) {
    return CashCountCompanion(
      id: id ?? this.id,
      refNo: refNo ?? this.refNo,
      countDate: countDate ?? this.countDate,
      expectedCash: expectedCash ?? this.expectedCash,
      actualCash: actualCash ?? this.actualCash,
      difference: difference ?? this.difference,
      note: note ?? this.note,
      countedBy: countedBy ?? this.countedBy,
      countedAt: countedAt ?? this.countedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (refNo.present) {
      map['ref_no'] = Variable<String>(refNo.value);
    }
    if (countDate.present) {
      map['count_date'] = Variable<DateTime>(countDate.value);
    }
    if (expectedCash.present) {
      map['expected_cash'] = Variable<int>(expectedCash.value);
    }
    if (actualCash.present) {
      map['actual_cash'] = Variable<int>(actualCash.value);
    }
    if (difference.present) {
      map['difference'] = Variable<int>(difference.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (countedBy.present) {
      map['counted_by'] = Variable<String>(countedBy.value);
    }
    if (countedAt.present) {
      map['counted_at'] = Variable<DateTime>(countedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CashCountCompanion(')
          ..write('id: $id, ')
          ..write('refNo: $refNo, ')
          ..write('countDate: $countDate, ')
          ..write('expectedCash: $expectedCash, ')
          ..write('actualCash: $actualCash, ')
          ..write('difference: $difference, ')
          ..write('note: $note, ')
          ..write('countedBy: $countedBy, ')
          ..write('countedAt: $countedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StockCountTable extends StockCount
    with TableInfo<$StockCountTable, StockCountData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StockCountTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refNoMeta = const VerificationMeta('refNo');
  @override
  late final GeneratedColumn<String> refNo = GeneratedColumn<String>(
    'ref_no',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _countDateMeta = const VerificationMeta(
    'countDate',
  );
  @override
  late final GeneratedColumn<DateTime> countDate = GeneratedColumn<DateTime>(
    'count_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _countedByMeta = const VerificationMeta(
    'countedBy',
  );
  @override
  late final GeneratedColumn<String> countedBy = GeneratedColumn<String>(
    'counted_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _appliedAtMeta = const VerificationMeta(
    'appliedAt',
  );
  @override
  late final GeneratedColumn<DateTime> appliedAt = GeneratedColumn<DateTime>(
    'applied_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    refNo,
    countDate,
    countedBy,
    note,
    appliedAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stock_count';
  @override
  VerificationContext validateIntegrity(
    Insertable<StockCountData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('ref_no')) {
      context.handle(
        _refNoMeta,
        refNo.isAcceptableOrUnknown(data['ref_no']!, _refNoMeta),
      );
    } else if (isInserting) {
      context.missing(_refNoMeta);
    }
    if (data.containsKey('count_date')) {
      context.handle(
        _countDateMeta,
        countDate.isAcceptableOrUnknown(data['count_date']!, _countDateMeta),
      );
    }
    if (data.containsKey('counted_by')) {
      context.handle(
        _countedByMeta,
        countedBy.isAcceptableOrUnknown(data['counted_by']!, _countedByMeta),
      );
    } else if (isInserting) {
      context.missing(_countedByMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('applied_at')) {
      context.handle(
        _appliedAtMeta,
        appliedAt.isAcceptableOrUnknown(data['applied_at']!, _appliedAtMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  StockCountData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StockCountData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      refNo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ref_no'],
      )!,
      countDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}count_date'],
      )!,
      countedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}counted_by'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      appliedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}applied_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $StockCountTable createAlias(String alias) {
    return $StockCountTable(attachedDatabase, alias);
  }
}

class StockCountData extends DataClass implements Insertable<StockCountData> {
  final String id;
  final String refNo;
  final DateTime countDate;
  final String countedBy;
  final String? note;
  final DateTime? appliedAt;
  final DateTime createdAt;
  const StockCountData({
    required this.id,
    required this.refNo,
    required this.countDate,
    required this.countedBy,
    this.note,
    this.appliedAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['ref_no'] = Variable<String>(refNo);
    map['count_date'] = Variable<DateTime>(countDate);
    map['counted_by'] = Variable<String>(countedBy);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || appliedAt != null) {
      map['applied_at'] = Variable<DateTime>(appliedAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  StockCountCompanion toCompanion(bool nullToAbsent) {
    return StockCountCompanion(
      id: Value(id),
      refNo: Value(refNo),
      countDate: Value(countDate),
      countedBy: Value(countedBy),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      appliedAt: appliedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(appliedAt),
      createdAt: Value(createdAt),
    );
  }

  factory StockCountData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StockCountData(
      id: serializer.fromJson<String>(json['id']),
      refNo: serializer.fromJson<String>(json['refNo']),
      countDate: serializer.fromJson<DateTime>(json['countDate']),
      countedBy: serializer.fromJson<String>(json['countedBy']),
      note: serializer.fromJson<String?>(json['note']),
      appliedAt: serializer.fromJson<DateTime?>(json['appliedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'refNo': serializer.toJson<String>(refNo),
      'countDate': serializer.toJson<DateTime>(countDate),
      'countedBy': serializer.toJson<String>(countedBy),
      'note': serializer.toJson<String?>(note),
      'appliedAt': serializer.toJson<DateTime?>(appliedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  StockCountData copyWith({
    String? id,
    String? refNo,
    DateTime? countDate,
    String? countedBy,
    Value<String?> note = const Value.absent(),
    Value<DateTime?> appliedAt = const Value.absent(),
    DateTime? createdAt,
  }) => StockCountData(
    id: id ?? this.id,
    refNo: refNo ?? this.refNo,
    countDate: countDate ?? this.countDate,
    countedBy: countedBy ?? this.countedBy,
    note: note.present ? note.value : this.note,
    appliedAt: appliedAt.present ? appliedAt.value : this.appliedAt,
    createdAt: createdAt ?? this.createdAt,
  );
  StockCountData copyWithCompanion(StockCountCompanion data) {
    return StockCountData(
      id: data.id.present ? data.id.value : this.id,
      refNo: data.refNo.present ? data.refNo.value : this.refNo,
      countDate: data.countDate.present ? data.countDate.value : this.countDate,
      countedBy: data.countedBy.present ? data.countedBy.value : this.countedBy,
      note: data.note.present ? data.note.value : this.note,
      appliedAt: data.appliedAt.present ? data.appliedAt.value : this.appliedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StockCountData(')
          ..write('id: $id, ')
          ..write('refNo: $refNo, ')
          ..write('countDate: $countDate, ')
          ..write('countedBy: $countedBy, ')
          ..write('note: $note, ')
          ..write('appliedAt: $appliedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, refNo, countDate, countedBy, note, appliedAt, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StockCountData &&
          other.id == this.id &&
          other.refNo == this.refNo &&
          other.countDate == this.countDate &&
          other.countedBy == this.countedBy &&
          other.note == this.note &&
          other.appliedAt == this.appliedAt &&
          other.createdAt == this.createdAt);
}

class StockCountCompanion extends UpdateCompanion<StockCountData> {
  final Value<String> id;
  final Value<String> refNo;
  final Value<DateTime> countDate;
  final Value<String> countedBy;
  final Value<String?> note;
  final Value<DateTime?> appliedAt;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const StockCountCompanion({
    this.id = const Value.absent(),
    this.refNo = const Value.absent(),
    this.countDate = const Value.absent(),
    this.countedBy = const Value.absent(),
    this.note = const Value.absent(),
    this.appliedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StockCountCompanion.insert({
    required String id,
    required String refNo,
    this.countDate = const Value.absent(),
    required String countedBy,
    this.note = const Value.absent(),
    this.appliedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       refNo = Value(refNo),
       countedBy = Value(countedBy);
  static Insertable<StockCountData> custom({
    Expression<String>? id,
    Expression<String>? refNo,
    Expression<DateTime>? countDate,
    Expression<String>? countedBy,
    Expression<String>? note,
    Expression<DateTime>? appliedAt,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (refNo != null) 'ref_no': refNo,
      if (countDate != null) 'count_date': countDate,
      if (countedBy != null) 'counted_by': countedBy,
      if (note != null) 'note': note,
      if (appliedAt != null) 'applied_at': appliedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StockCountCompanion copyWith({
    Value<String>? id,
    Value<String>? refNo,
    Value<DateTime>? countDate,
    Value<String>? countedBy,
    Value<String?>? note,
    Value<DateTime?>? appliedAt,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return StockCountCompanion(
      id: id ?? this.id,
      refNo: refNo ?? this.refNo,
      countDate: countDate ?? this.countDate,
      countedBy: countedBy ?? this.countedBy,
      note: note ?? this.note,
      appliedAt: appliedAt ?? this.appliedAt,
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
    if (refNo.present) {
      map['ref_no'] = Variable<String>(refNo.value);
    }
    if (countDate.present) {
      map['count_date'] = Variable<DateTime>(countDate.value);
    }
    if (countedBy.present) {
      map['counted_by'] = Variable<String>(countedBy.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (appliedAt.present) {
      map['applied_at'] = Variable<DateTime>(appliedAt.value);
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
    return (StringBuffer('StockCountCompanion(')
          ..write('id: $id, ')
          ..write('refNo: $refNo, ')
          ..write('countDate: $countDate, ')
          ..write('countedBy: $countedBy, ')
          ..write('note: $note, ')
          ..write('appliedAt: $appliedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StockCountItemTable extends StockCountItem
    with TableInfo<$StockCountItemTable, StockCountItemData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StockCountItemTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stockCountIdMeta = const VerificationMeta(
    'stockCountId',
  );
  @override
  late final GeneratedColumn<String> stockCountId = GeneratedColumn<String>(
    'stock_count_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _systemQtySnapshotMeta = const VerificationMeta(
    'systemQtySnapshot',
  );
  @override
  late final GeneratedColumn<double> systemQtySnapshot =
      GeneratedColumn<double>(
        'system_qty_snapshot',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _countedQtyMeta = const VerificationMeta(
    'countedQty',
  );
  @override
  late final GeneratedColumn<double> countedQty = GeneratedColumn<double>(
    'counted_qty',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _differenceMeta = const VerificationMeta(
    'difference',
  );
  @override
  late final GeneratedColumn<double> difference = GeneratedColumn<double>(
    'difference',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    stockCountId,
    itemId,
    systemQtySnapshot,
    countedQty,
    difference,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stock_count_item';
  @override
  VerificationContext validateIntegrity(
    Insertable<StockCountItemData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('stock_count_id')) {
      context.handle(
        _stockCountIdMeta,
        stockCountId.isAcceptableOrUnknown(
          data['stock_count_id']!,
          _stockCountIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_stockCountIdMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('system_qty_snapshot')) {
      context.handle(
        _systemQtySnapshotMeta,
        systemQtySnapshot.isAcceptableOrUnknown(
          data['system_qty_snapshot']!,
          _systemQtySnapshotMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_systemQtySnapshotMeta);
    }
    if (data.containsKey('counted_qty')) {
      context.handle(
        _countedQtyMeta,
        countedQty.isAcceptableOrUnknown(data['counted_qty']!, _countedQtyMeta),
      );
    } else if (isInserting) {
      context.missing(_countedQtyMeta);
    }
    if (data.containsKey('difference')) {
      context.handle(
        _differenceMeta,
        difference.isAcceptableOrUnknown(data['difference']!, _differenceMeta),
      );
    } else if (isInserting) {
      context.missing(_differenceMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  StockCountItemData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StockCountItemData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      stockCountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stock_count_id'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      systemQtySnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}system_qty_snapshot'],
      )!,
      countedQty: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}counted_qty'],
      )!,
      difference: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}difference'],
      )!,
    );
  }

  @override
  $StockCountItemTable createAlias(String alias) {
    return $StockCountItemTable(attachedDatabase, alias);
  }
}

class StockCountItemData extends DataClass
    implements Insertable<StockCountItemData> {
  final String id;
  final String stockCountId;
  final String itemId;
  final double systemQtySnapshot;
  final double countedQty;
  final double difference;
  const StockCountItemData({
    required this.id,
    required this.stockCountId,
    required this.itemId,
    required this.systemQtySnapshot,
    required this.countedQty,
    required this.difference,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['stock_count_id'] = Variable<String>(stockCountId);
    map['item_id'] = Variable<String>(itemId);
    map['system_qty_snapshot'] = Variable<double>(systemQtySnapshot);
    map['counted_qty'] = Variable<double>(countedQty);
    map['difference'] = Variable<double>(difference);
    return map;
  }

  StockCountItemCompanion toCompanion(bool nullToAbsent) {
    return StockCountItemCompanion(
      id: Value(id),
      stockCountId: Value(stockCountId),
      itemId: Value(itemId),
      systemQtySnapshot: Value(systemQtySnapshot),
      countedQty: Value(countedQty),
      difference: Value(difference),
    );
  }

  factory StockCountItemData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StockCountItemData(
      id: serializer.fromJson<String>(json['id']),
      stockCountId: serializer.fromJson<String>(json['stockCountId']),
      itemId: serializer.fromJson<String>(json['itemId']),
      systemQtySnapshot: serializer.fromJson<double>(json['systemQtySnapshot']),
      countedQty: serializer.fromJson<double>(json['countedQty']),
      difference: serializer.fromJson<double>(json['difference']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'stockCountId': serializer.toJson<String>(stockCountId),
      'itemId': serializer.toJson<String>(itemId),
      'systemQtySnapshot': serializer.toJson<double>(systemQtySnapshot),
      'countedQty': serializer.toJson<double>(countedQty),
      'difference': serializer.toJson<double>(difference),
    };
  }

  StockCountItemData copyWith({
    String? id,
    String? stockCountId,
    String? itemId,
    double? systemQtySnapshot,
    double? countedQty,
    double? difference,
  }) => StockCountItemData(
    id: id ?? this.id,
    stockCountId: stockCountId ?? this.stockCountId,
    itemId: itemId ?? this.itemId,
    systemQtySnapshot: systemQtySnapshot ?? this.systemQtySnapshot,
    countedQty: countedQty ?? this.countedQty,
    difference: difference ?? this.difference,
  );
  StockCountItemData copyWithCompanion(StockCountItemCompanion data) {
    return StockCountItemData(
      id: data.id.present ? data.id.value : this.id,
      stockCountId: data.stockCountId.present
          ? data.stockCountId.value
          : this.stockCountId,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      systemQtySnapshot: data.systemQtySnapshot.present
          ? data.systemQtySnapshot.value
          : this.systemQtySnapshot,
      countedQty: data.countedQty.present
          ? data.countedQty.value
          : this.countedQty,
      difference: data.difference.present
          ? data.difference.value
          : this.difference,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StockCountItemData(')
          ..write('id: $id, ')
          ..write('stockCountId: $stockCountId, ')
          ..write('itemId: $itemId, ')
          ..write('systemQtySnapshot: $systemQtySnapshot, ')
          ..write('countedQty: $countedQty, ')
          ..write('difference: $difference')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    stockCountId,
    itemId,
    systemQtySnapshot,
    countedQty,
    difference,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StockCountItemData &&
          other.id == this.id &&
          other.stockCountId == this.stockCountId &&
          other.itemId == this.itemId &&
          other.systemQtySnapshot == this.systemQtySnapshot &&
          other.countedQty == this.countedQty &&
          other.difference == this.difference);
}

class StockCountItemCompanion extends UpdateCompanion<StockCountItemData> {
  final Value<String> id;
  final Value<String> stockCountId;
  final Value<String> itemId;
  final Value<double> systemQtySnapshot;
  final Value<double> countedQty;
  final Value<double> difference;
  final Value<int> rowid;
  const StockCountItemCompanion({
    this.id = const Value.absent(),
    this.stockCountId = const Value.absent(),
    this.itemId = const Value.absent(),
    this.systemQtySnapshot = const Value.absent(),
    this.countedQty = const Value.absent(),
    this.difference = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StockCountItemCompanion.insert({
    required String id,
    required String stockCountId,
    required String itemId,
    required double systemQtySnapshot,
    required double countedQty,
    required double difference,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       stockCountId = Value(stockCountId),
       itemId = Value(itemId),
       systemQtySnapshot = Value(systemQtySnapshot),
       countedQty = Value(countedQty),
       difference = Value(difference);
  static Insertable<StockCountItemData> custom({
    Expression<String>? id,
    Expression<String>? stockCountId,
    Expression<String>? itemId,
    Expression<double>? systemQtySnapshot,
    Expression<double>? countedQty,
    Expression<double>? difference,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (stockCountId != null) 'stock_count_id': stockCountId,
      if (itemId != null) 'item_id': itemId,
      if (systemQtySnapshot != null) 'system_qty_snapshot': systemQtySnapshot,
      if (countedQty != null) 'counted_qty': countedQty,
      if (difference != null) 'difference': difference,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StockCountItemCompanion copyWith({
    Value<String>? id,
    Value<String>? stockCountId,
    Value<String>? itemId,
    Value<double>? systemQtySnapshot,
    Value<double>? countedQty,
    Value<double>? difference,
    Value<int>? rowid,
  }) {
    return StockCountItemCompanion(
      id: id ?? this.id,
      stockCountId: stockCountId ?? this.stockCountId,
      itemId: itemId ?? this.itemId,
      systemQtySnapshot: systemQtySnapshot ?? this.systemQtySnapshot,
      countedQty: countedQty ?? this.countedQty,
      difference: difference ?? this.difference,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (stockCountId.present) {
      map['stock_count_id'] = Variable<String>(stockCountId.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (systemQtySnapshot.present) {
      map['system_qty_snapshot'] = Variable<double>(systemQtySnapshot.value);
    }
    if (countedQty.present) {
      map['counted_qty'] = Variable<double>(countedQty.value);
    }
    if (difference.present) {
      map['difference'] = Variable<double>(difference.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StockCountItemCompanion(')
          ..write('id: $id, ')
          ..write('stockCountId: $stockCountId, ')
          ..write('itemId: $itemId, ')
          ..write('systemQtySnapshot: $systemQtySnapshot, ')
          ..write('countedQty: $countedQty, ')
          ..write('difference: $difference, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SnapshotStampTable extends SnapshotStamp
    with TableInfo<$SnapshotStampTable, SnapshotStampData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SnapshotStampTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _storeNameMeta = const VerificationMeta(
    'storeName',
  );
  @override
  late final GeneratedColumn<String> storeName = GeneratedColumn<String>(
    'store_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _appVersionMeta = const VerificationMeta(
    'appVersion',
  );
  @override
  late final GeneratedColumn<String> appVersion = GeneratedColumn<String>(
    'app_version',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _schemaVersionMeta = const VerificationMeta(
    'schemaVersion',
  );
  @override
  late final GeneratedColumn<int> schemaVersion = GeneratedColumn<int>(
    'schema_version',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _capturedAtMeta = const VerificationMeta(
    'capturedAt',
  );
  @override
  late final GeneratedColumn<DateTime> capturedAt = GeneratedColumn<DateTime>(
    'captured_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    storeName,
    deviceId,
    appVersion,
    schemaVersion,
    kind,
    capturedAt,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_info';
  @override
  VerificationContext validateIntegrity(
    Insertable<SnapshotStampData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('store_name')) {
      context.handle(
        _storeNameMeta,
        storeName.isAcceptableOrUnknown(data['store_name']!, _storeNameMeta),
      );
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    }
    if (data.containsKey('app_version')) {
      context.handle(
        _appVersionMeta,
        appVersion.isAcceptableOrUnknown(data['app_version']!, _appVersionMeta),
      );
    }
    if (data.containsKey('schema_version')) {
      context.handle(
        _schemaVersionMeta,
        schemaVersion.isAcceptableOrUnknown(
          data['schema_version']!,
          _schemaVersionMeta,
        ),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('captured_at')) {
      context.handle(
        _capturedAtMeta,
        capturedAt.isAcceptableOrUnknown(data['captured_at']!, _capturedAtMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SnapshotStampData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SnapshotStampData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      storeName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_name'],
      ),
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      ),
      appVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}app_version'],
      ),
      schemaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}schema_version'],
      ),
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      ),
      capturedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}captured_at'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $SnapshotStampTable createAlias(String alias) {
    return $SnapshotStampTable(attachedDatabase, alias);
  }
}

class SnapshotStampData extends DataClass
    implements Insertable<SnapshotStampData> {
  final int id;
  final String? storeName;
  final String? deviceId;
  final String? appVersion;
  final int? schemaVersion;
  final String? kind;
  final DateTime? capturedAt;
  final String? note;
  const SnapshotStampData({
    required this.id,
    this.storeName,
    this.deviceId,
    this.appVersion,
    this.schemaVersion,
    this.kind,
    this.capturedAt,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || storeName != null) {
      map['store_name'] = Variable<String>(storeName);
    }
    if (!nullToAbsent || deviceId != null) {
      map['device_id'] = Variable<String>(deviceId);
    }
    if (!nullToAbsent || appVersion != null) {
      map['app_version'] = Variable<String>(appVersion);
    }
    if (!nullToAbsent || schemaVersion != null) {
      map['schema_version'] = Variable<int>(schemaVersion);
    }
    if (!nullToAbsent || kind != null) {
      map['kind'] = Variable<String>(kind);
    }
    if (!nullToAbsent || capturedAt != null) {
      map['captured_at'] = Variable<DateTime>(capturedAt);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  SnapshotStampCompanion toCompanion(bool nullToAbsent) {
    return SnapshotStampCompanion(
      id: Value(id),
      storeName: storeName == null && nullToAbsent
          ? const Value.absent()
          : Value(storeName),
      deviceId: deviceId == null && nullToAbsent
          ? const Value.absent()
          : Value(deviceId),
      appVersion: appVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(appVersion),
      schemaVersion: schemaVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(schemaVersion),
      kind: kind == null && nullToAbsent ? const Value.absent() : Value(kind),
      capturedAt: capturedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(capturedAt),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory SnapshotStampData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SnapshotStampData(
      id: serializer.fromJson<int>(json['id']),
      storeName: serializer.fromJson<String?>(json['storeName']),
      deviceId: serializer.fromJson<String?>(json['deviceId']),
      appVersion: serializer.fromJson<String?>(json['appVersion']),
      schemaVersion: serializer.fromJson<int?>(json['schemaVersion']),
      kind: serializer.fromJson<String?>(json['kind']),
      capturedAt: serializer.fromJson<DateTime?>(json['capturedAt']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'storeName': serializer.toJson<String?>(storeName),
      'deviceId': serializer.toJson<String?>(deviceId),
      'appVersion': serializer.toJson<String?>(appVersion),
      'schemaVersion': serializer.toJson<int?>(schemaVersion),
      'kind': serializer.toJson<String?>(kind),
      'capturedAt': serializer.toJson<DateTime?>(capturedAt),
      'note': serializer.toJson<String?>(note),
    };
  }

  SnapshotStampData copyWith({
    int? id,
    Value<String?> storeName = const Value.absent(),
    Value<String?> deviceId = const Value.absent(),
    Value<String?> appVersion = const Value.absent(),
    Value<int?> schemaVersion = const Value.absent(),
    Value<String?> kind = const Value.absent(),
    Value<DateTime?> capturedAt = const Value.absent(),
    Value<String?> note = const Value.absent(),
  }) => SnapshotStampData(
    id: id ?? this.id,
    storeName: storeName.present ? storeName.value : this.storeName,
    deviceId: deviceId.present ? deviceId.value : this.deviceId,
    appVersion: appVersion.present ? appVersion.value : this.appVersion,
    schemaVersion: schemaVersion.present
        ? schemaVersion.value
        : this.schemaVersion,
    kind: kind.present ? kind.value : this.kind,
    capturedAt: capturedAt.present ? capturedAt.value : this.capturedAt,
    note: note.present ? note.value : this.note,
  );
  SnapshotStampData copyWithCompanion(SnapshotStampCompanion data) {
    return SnapshotStampData(
      id: data.id.present ? data.id.value : this.id,
      storeName: data.storeName.present ? data.storeName.value : this.storeName,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      appVersion: data.appVersion.present
          ? data.appVersion.value
          : this.appVersion,
      schemaVersion: data.schemaVersion.present
          ? data.schemaVersion.value
          : this.schemaVersion,
      kind: data.kind.present ? data.kind.value : this.kind,
      capturedAt: data.capturedAt.present
          ? data.capturedAt.value
          : this.capturedAt,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SnapshotStampData(')
          ..write('id: $id, ')
          ..write('storeName: $storeName, ')
          ..write('deviceId: $deviceId, ')
          ..write('appVersion: $appVersion, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('kind: $kind, ')
          ..write('capturedAt: $capturedAt, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    storeName,
    deviceId,
    appVersion,
    schemaVersion,
    kind,
    capturedAt,
    note,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SnapshotStampData &&
          other.id == this.id &&
          other.storeName == this.storeName &&
          other.deviceId == this.deviceId &&
          other.appVersion == this.appVersion &&
          other.schemaVersion == this.schemaVersion &&
          other.kind == this.kind &&
          other.capturedAt == this.capturedAt &&
          other.note == this.note);
}

class SnapshotStampCompanion extends UpdateCompanion<SnapshotStampData> {
  final Value<int> id;
  final Value<String?> storeName;
  final Value<String?> deviceId;
  final Value<String?> appVersion;
  final Value<int?> schemaVersion;
  final Value<String?> kind;
  final Value<DateTime?> capturedAt;
  final Value<String?> note;
  const SnapshotStampCompanion({
    this.id = const Value.absent(),
    this.storeName = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.appVersion = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    this.kind = const Value.absent(),
    this.capturedAt = const Value.absent(),
    this.note = const Value.absent(),
  });
  SnapshotStampCompanion.insert({
    this.id = const Value.absent(),
    this.storeName = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.appVersion = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    this.kind = const Value.absent(),
    this.capturedAt = const Value.absent(),
    this.note = const Value.absent(),
  });
  static Insertable<SnapshotStampData> custom({
    Expression<int>? id,
    Expression<String>? storeName,
    Expression<String>? deviceId,
    Expression<String>? appVersion,
    Expression<int>? schemaVersion,
    Expression<String>? kind,
    Expression<DateTime>? capturedAt,
    Expression<String>? note,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storeName != null) 'store_name': storeName,
      if (deviceId != null) 'device_id': deviceId,
      if (appVersion != null) 'app_version': appVersion,
      if (schemaVersion != null) 'schema_version': schemaVersion,
      if (kind != null) 'kind': kind,
      if (capturedAt != null) 'captured_at': capturedAt,
      if (note != null) 'note': note,
    });
  }

  SnapshotStampCompanion copyWith({
    Value<int>? id,
    Value<String?>? storeName,
    Value<String?>? deviceId,
    Value<String?>? appVersion,
    Value<int?>? schemaVersion,
    Value<String?>? kind,
    Value<DateTime?>? capturedAt,
    Value<String?>? note,
  }) {
    return SnapshotStampCompanion(
      id: id ?? this.id,
      storeName: storeName ?? this.storeName,
      deviceId: deviceId ?? this.deviceId,
      appVersion: appVersion ?? this.appVersion,
      schemaVersion: schemaVersion ?? this.schemaVersion,
      kind: kind ?? this.kind,
      capturedAt: capturedAt ?? this.capturedAt,
      note: note ?? this.note,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (storeName.present) {
      map['store_name'] = Variable<String>(storeName.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (appVersion.present) {
      map['app_version'] = Variable<String>(appVersion.value);
    }
    if (schemaVersion.present) {
      map['schema_version'] = Variable<int>(schemaVersion.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (capturedAt.present) {
      map['captured_at'] = Variable<DateTime>(capturedAt.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SnapshotStampCompanion(')
          ..write('id: $id, ')
          ..write('storeName: $storeName, ')
          ..write('deviceId: $deviceId, ')
          ..write('appVersion: $appVersion, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('kind: $kind, ')
          ..write('capturedAt: $capturedAt, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $StoreTable store = $StoreTable(this);
  late final $UserTable user = $UserTable(this);
  late final $ItemCategoryTable itemCategory = $ItemCategoryTable(this);
  late final $UnitTable unit = $UnitTable(this);
  late final $ItemTable item = $ItemTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $DeviceSequenceTable deviceSequence = $DeviceSequenceTable(this);
  late final $SaleTable sale = $SaleTable(this);
  late final $SaleItemTable saleItem = $SaleItemTable(this);
  late final $ReceivingTable receiving = $ReceivingTable(this);
  late final $ReceivingItemTable receivingItem = $ReceivingItemTable(this);
  late final $SupplierTable supplier = $SupplierTable(this);
  late final $CustomerTable customer = $CustomerTable(this);
  late final $StockMovementTable stockMovement = $StockMovementTable(this);
  late final $StockAdjustmentTable stockAdjustment = $StockAdjustmentTable(
    this,
  );
  late final $OutboxEventTable outboxEvent = $OutboxEventTable(this);
  late final $StockBatchTable stockBatch = $StockBatchTable(this);
  late final $SaleItemBatchTable saleItemBatch = $SaleItemBatchTable(this);
  late final $CashTransactionTable cashTransaction = $CashTransactionTable(
    this,
  );
  late final $CashCountTable cashCount = $CashCountTable(this);
  late final $StockCountTable stockCount = $StockCountTable(this);
  late final $StockCountItemTable stockCountItem = $StockCountItemTable(this);
  late final $SnapshotStampTable snapshotStamp = $SnapshotStampTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    store,
    user,
    itemCategory,
    unit,
    item,
    settings,
    deviceSequence,
    sale,
    saleItem,
    receiving,
    receivingItem,
    supplier,
    customer,
    stockMovement,
    stockAdjustment,
    outboxEvent,
    stockBatch,
    saleItemBatch,
    cashTransaction,
    cashCount,
    stockCount,
    stockCountItem,
    snapshotStamp,
  ];
}

typedef $$StoreTableCreateCompanionBuilder =
    StoreCompanion Function({
      required String id,
      required String name,
      Value<String?> storeType,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$StoreTableUpdateCompanionBuilder =
    StoreCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String?> storeType,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$StoreTableFilterComposer extends Composer<_$AppDatabase, $StoreTable> {
  $$StoreTableFilterComposer({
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

  ColumnFilters<String> get storeType => $composableBuilder(
    column: $table.storeType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StoreTableOrderingComposer
    extends Composer<_$AppDatabase, $StoreTable> {
  $$StoreTableOrderingComposer({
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

  ColumnOrderings<String> get storeType => $composableBuilder(
    column: $table.storeType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StoreTableAnnotationComposer
    extends Composer<_$AppDatabase, $StoreTable> {
  $$StoreTableAnnotationComposer({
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

  GeneratedColumn<String> get storeType =>
      $composableBuilder(column: $table.storeType, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$StoreTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StoreTable,
          StoreData,
          $$StoreTableFilterComposer,
          $$StoreTableOrderingComposer,
          $$StoreTableAnnotationComposer,
          $$StoreTableCreateCompanionBuilder,
          $$StoreTableUpdateCompanionBuilder,
          (StoreData, BaseReferences<_$AppDatabase, $StoreTable, StoreData>),
          StoreData,
          PrefetchHooks Function()
        > {
  $$StoreTableTableManager(_$AppDatabase db, $StoreTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StoreTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StoreTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StoreTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> storeType = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StoreCompanion(
                id: id,
                name: name,
                storeType: storeType,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String?> storeType = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StoreCompanion.insert(
                id: id,
                name: name,
                storeType: storeType,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StoreTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StoreTable,
      StoreData,
      $$StoreTableFilterComposer,
      $$StoreTableOrderingComposer,
      $$StoreTableAnnotationComposer,
      $$StoreTableCreateCompanionBuilder,
      $$StoreTableUpdateCompanionBuilder,
      (StoreData, BaseReferences<_$AppDatabase, $StoreTable, StoreData>),
      StoreData,
      PrefetchHooks Function()
    >;
typedef $$UserTableCreateCompanionBuilder =
    UserCompanion Function({
      required String id,
      required String name,
      required String pinHash,
      required String salt,
      required String role,
      Value<String?> phone,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$UserTableUpdateCompanionBuilder =
    UserCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> pinHash,
      Value<String> salt,
      Value<String> role,
      Value<String?> phone,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$UserTableFilterComposer extends Composer<_$AppDatabase, $UserTable> {
  $$UserTableFilterComposer({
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

  ColumnFilters<String> get pinHash => $composableBuilder(
    column: $table.pinHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get salt => $composableBuilder(
    column: $table.salt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserTableOrderingComposer extends Composer<_$AppDatabase, $UserTable> {
  $$UserTableOrderingComposer({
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

  ColumnOrderings<String> get pinHash => $composableBuilder(
    column: $table.pinHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get salt => $composableBuilder(
    column: $table.salt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserTable> {
  $$UserTableAnnotationComposer({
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

  GeneratedColumn<String> get pinHash =>
      $composableBuilder(column: $table.pinHash, builder: (column) => column);

  GeneratedColumn<String> get salt =>
      $composableBuilder(column: $table.salt, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$UserTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserTable,
          UserData,
          $$UserTableFilterComposer,
          $$UserTableOrderingComposer,
          $$UserTableAnnotationComposer,
          $$UserTableCreateCompanionBuilder,
          $$UserTableUpdateCompanionBuilder,
          (UserData, BaseReferences<_$AppDatabase, $UserTable, UserData>),
          UserData,
          PrefetchHooks Function()
        > {
  $$UserTableTableManager(_$AppDatabase db, $UserTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> pinHash = const Value.absent(),
                Value<String> salt = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserCompanion(
                id: id,
                name: name,
                pinHash: pinHash,
                salt: salt,
                role: role,
                phone: phone,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String pinHash,
                required String salt,
                required String role,
                Value<String?> phone = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserCompanion.insert(
                id: id,
                name: name,
                pinHash: pinHash,
                salt: salt,
                role: role,
                phone: phone,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserTable,
      UserData,
      $$UserTableFilterComposer,
      $$UserTableOrderingComposer,
      $$UserTableAnnotationComposer,
      $$UserTableCreateCompanionBuilder,
      $$UserTableUpdateCompanionBuilder,
      (UserData, BaseReferences<_$AppDatabase, $UserTable, UserData>),
      UserData,
      PrefetchHooks Function()
    >;
typedef $$ItemCategoryTableCreateCompanionBuilder =
    ItemCategoryCompanion Function({
      required String id,
      required String name,
      Value<int> sortOrder,
      Value<DateTime> createdAt,
      Value<String?> createdBy,
      Value<String?> createdByName,
      Value<int> rowid,
    });
typedef $$ItemCategoryTableUpdateCompanionBuilder =
    ItemCategoryCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<int> sortOrder,
      Value<DateTime> createdAt,
      Value<String?> createdBy,
      Value<String?> createdByName,
      Value<int> rowid,
    });

class $$ItemCategoryTableFilterComposer
    extends Composer<_$AppDatabase, $ItemCategoryTable> {
  $$ItemCategoryTableFilterComposer({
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

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdByName => $composableBuilder(
    column: $table.createdByName,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ItemCategoryTableOrderingComposer
    extends Composer<_$AppDatabase, $ItemCategoryTable> {
  $$ItemCategoryTableOrderingComposer({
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

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdByName => $composableBuilder(
    column: $table.createdByName,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ItemCategoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $ItemCategoryTable> {
  $$ItemCategoryTableAnnotationComposer({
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

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<String> get createdByName => $composableBuilder(
    column: $table.createdByName,
    builder: (column) => column,
  );
}

class $$ItemCategoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ItemCategoryTable,
          ItemCategoryData,
          $$ItemCategoryTableFilterComposer,
          $$ItemCategoryTableOrderingComposer,
          $$ItemCategoryTableAnnotationComposer,
          $$ItemCategoryTableCreateCompanionBuilder,
          $$ItemCategoryTableUpdateCompanionBuilder,
          (
            ItemCategoryData,
            BaseReferences<_$AppDatabase, $ItemCategoryTable, ItemCategoryData>,
          ),
          ItemCategoryData,
          PrefetchHooks Function()
        > {
  $$ItemCategoryTableTableManager(_$AppDatabase db, $ItemCategoryTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ItemCategoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ItemCategoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ItemCategoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                Value<String?> createdByName = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItemCategoryCompanion(
                id: id,
                name: name,
                sortOrder: sortOrder,
                createdAt: createdAt,
                createdBy: createdBy,
                createdByName: createdByName,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                Value<String?> createdByName = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItemCategoryCompanion.insert(
                id: id,
                name: name,
                sortOrder: sortOrder,
                createdAt: createdAt,
                createdBy: createdBy,
                createdByName: createdByName,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ItemCategoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ItemCategoryTable,
      ItemCategoryData,
      $$ItemCategoryTableFilterComposer,
      $$ItemCategoryTableOrderingComposer,
      $$ItemCategoryTableAnnotationComposer,
      $$ItemCategoryTableCreateCompanionBuilder,
      $$ItemCategoryTableUpdateCompanionBuilder,
      (
        ItemCategoryData,
        BaseReferences<_$AppDatabase, $ItemCategoryTable, ItemCategoryData>,
      ),
      ItemCategoryData,
      PrefetchHooks Function()
    >;
typedef $$UnitTableCreateCompanionBuilder =
    UnitCompanion Function({
      required String id,
      required String name,
      required String symbol,
      Value<bool> allowsDecimals,
      Value<bool> isPreset,
      Value<DateTime> createdAt,
      Value<String?> createdBy,
      Value<String?> createdByName,
      Value<int> rowid,
    });
typedef $$UnitTableUpdateCompanionBuilder =
    UnitCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> symbol,
      Value<bool> allowsDecimals,
      Value<bool> isPreset,
      Value<DateTime> createdAt,
      Value<String?> createdBy,
      Value<String?> createdByName,
      Value<int> rowid,
    });

class $$UnitTableFilterComposer extends Composer<_$AppDatabase, $UnitTable> {
  $$UnitTableFilterComposer({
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

  ColumnFilters<String> get symbol => $composableBuilder(
    column: $table.symbol,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get allowsDecimals => $composableBuilder(
    column: $table.allowsDecimals,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPreset => $composableBuilder(
    column: $table.isPreset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdByName => $composableBuilder(
    column: $table.createdByName,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UnitTableOrderingComposer extends Composer<_$AppDatabase, $UnitTable> {
  $$UnitTableOrderingComposer({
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

  ColumnOrderings<String> get symbol => $composableBuilder(
    column: $table.symbol,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get allowsDecimals => $composableBuilder(
    column: $table.allowsDecimals,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPreset => $composableBuilder(
    column: $table.isPreset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdByName => $composableBuilder(
    column: $table.createdByName,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UnitTableAnnotationComposer
    extends Composer<_$AppDatabase, $UnitTable> {
  $$UnitTableAnnotationComposer({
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

  GeneratedColumn<String> get symbol =>
      $composableBuilder(column: $table.symbol, builder: (column) => column);

  GeneratedColumn<bool> get allowsDecimals => $composableBuilder(
    column: $table.allowsDecimals,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isPreset =>
      $composableBuilder(column: $table.isPreset, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<String> get createdByName => $composableBuilder(
    column: $table.createdByName,
    builder: (column) => column,
  );
}

class $$UnitTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UnitTable,
          UnitData,
          $$UnitTableFilterComposer,
          $$UnitTableOrderingComposer,
          $$UnitTableAnnotationComposer,
          $$UnitTableCreateCompanionBuilder,
          $$UnitTableUpdateCompanionBuilder,
          (UnitData, BaseReferences<_$AppDatabase, $UnitTable, UnitData>),
          UnitData,
          PrefetchHooks Function()
        > {
  $$UnitTableTableManager(_$AppDatabase db, $UnitTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UnitTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UnitTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UnitTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> symbol = const Value.absent(),
                Value<bool> allowsDecimals = const Value.absent(),
                Value<bool> isPreset = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                Value<String?> createdByName = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UnitCompanion(
                id: id,
                name: name,
                symbol: symbol,
                allowsDecimals: allowsDecimals,
                isPreset: isPreset,
                createdAt: createdAt,
                createdBy: createdBy,
                createdByName: createdByName,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String symbol,
                Value<bool> allowsDecimals = const Value.absent(),
                Value<bool> isPreset = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                Value<String?> createdByName = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UnitCompanion.insert(
                id: id,
                name: name,
                symbol: symbol,
                allowsDecimals: allowsDecimals,
                isPreset: isPreset,
                createdAt: createdAt,
                createdBy: createdBy,
                createdByName: createdByName,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UnitTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UnitTable,
      UnitData,
      $$UnitTableFilterComposer,
      $$UnitTableOrderingComposer,
      $$UnitTableAnnotationComposer,
      $$UnitTableCreateCompanionBuilder,
      $$UnitTableUpdateCompanionBuilder,
      (UnitData, BaseReferences<_$AppDatabase, $UnitTable, UnitData>),
      UnitData,
      PrefetchHooks Function()
    >;
typedef $$ItemTableCreateCompanionBuilder =
    ItemCompanion Function({
      required String id,
      required String name,
      Value<String?> description,
      Value<String?> categoryId,
      required String unitId,
      required int costPrice,
      required int sellingPrice,
      Value<bool> allowPriceOverride,
      Value<int?> lowStockThreshold,
      Value<bool> isActive,
      Value<bool> hasExpiryDate,
      Value<DateTime> createdAt,
      Value<String?> createdBy,
      Value<String?> createdByName,
      Value<int> rowid,
    });
typedef $$ItemTableUpdateCompanionBuilder =
    ItemCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String?> description,
      Value<String?> categoryId,
      Value<String> unitId,
      Value<int> costPrice,
      Value<int> sellingPrice,
      Value<bool> allowPriceOverride,
      Value<int?> lowStockThreshold,
      Value<bool> isActive,
      Value<bool> hasExpiryDate,
      Value<DateTime> createdAt,
      Value<String?> createdBy,
      Value<String?> createdByName,
      Value<int> rowid,
    });

class $$ItemTableFilterComposer extends Composer<_$AppDatabase, $ItemTable> {
  $$ItemTableFilterComposer({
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

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitId => $composableBuilder(
    column: $table.unitId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get costPrice => $composableBuilder(
    column: $table.costPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sellingPrice => $composableBuilder(
    column: $table.sellingPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get allowPriceOverride => $composableBuilder(
    column: $table.allowPriceOverride,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lowStockThreshold => $composableBuilder(
    column: $table.lowStockThreshold,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasExpiryDate => $composableBuilder(
    column: $table.hasExpiryDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdByName => $composableBuilder(
    column: $table.createdByName,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ItemTableOrderingComposer extends Composer<_$AppDatabase, $ItemTable> {
  $$ItemTableOrderingComposer({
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

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitId => $composableBuilder(
    column: $table.unitId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get costPrice => $composableBuilder(
    column: $table.costPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sellingPrice => $composableBuilder(
    column: $table.sellingPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get allowPriceOverride => $composableBuilder(
    column: $table.allowPriceOverride,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lowStockThreshold => $composableBuilder(
    column: $table.lowStockThreshold,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasExpiryDate => $composableBuilder(
    column: $table.hasExpiryDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdByName => $composableBuilder(
    column: $table.createdByName,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ItemTableAnnotationComposer
    extends Composer<_$AppDatabase, $ItemTable> {
  $$ItemTableAnnotationComposer({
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

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get unitId =>
      $composableBuilder(column: $table.unitId, builder: (column) => column);

  GeneratedColumn<int> get costPrice =>
      $composableBuilder(column: $table.costPrice, builder: (column) => column);

  GeneratedColumn<int> get sellingPrice => $composableBuilder(
    column: $table.sellingPrice,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get allowPriceOverride => $composableBuilder(
    column: $table.allowPriceOverride,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lowStockThreshold => $composableBuilder(
    column: $table.lowStockThreshold,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<bool> get hasExpiryDate => $composableBuilder(
    column: $table.hasExpiryDate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<String> get createdByName => $composableBuilder(
    column: $table.createdByName,
    builder: (column) => column,
  );
}

class $$ItemTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ItemTable,
          ItemData,
          $$ItemTableFilterComposer,
          $$ItemTableOrderingComposer,
          $$ItemTableAnnotationComposer,
          $$ItemTableCreateCompanionBuilder,
          $$ItemTableUpdateCompanionBuilder,
          (ItemData, BaseReferences<_$AppDatabase, $ItemTable, ItemData>),
          ItemData,
          PrefetchHooks Function()
        > {
  $$ItemTableTableManager(_$AppDatabase db, $ItemTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ItemTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ItemTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ItemTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<String> unitId = const Value.absent(),
                Value<int> costPrice = const Value.absent(),
                Value<int> sellingPrice = const Value.absent(),
                Value<bool> allowPriceOverride = const Value.absent(),
                Value<int?> lowStockThreshold = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<bool> hasExpiryDate = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                Value<String?> createdByName = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItemCompanion(
                id: id,
                name: name,
                description: description,
                categoryId: categoryId,
                unitId: unitId,
                costPrice: costPrice,
                sellingPrice: sellingPrice,
                allowPriceOverride: allowPriceOverride,
                lowStockThreshold: lowStockThreshold,
                isActive: isActive,
                hasExpiryDate: hasExpiryDate,
                createdAt: createdAt,
                createdBy: createdBy,
                createdByName: createdByName,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String?> description = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                required String unitId,
                required int costPrice,
                required int sellingPrice,
                Value<bool> allowPriceOverride = const Value.absent(),
                Value<int?> lowStockThreshold = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<bool> hasExpiryDate = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                Value<String?> createdByName = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItemCompanion.insert(
                id: id,
                name: name,
                description: description,
                categoryId: categoryId,
                unitId: unitId,
                costPrice: costPrice,
                sellingPrice: sellingPrice,
                allowPriceOverride: allowPriceOverride,
                lowStockThreshold: lowStockThreshold,
                isActive: isActive,
                hasExpiryDate: hasExpiryDate,
                createdAt: createdAt,
                createdBy: createdBy,
                createdByName: createdByName,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ItemTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ItemTable,
      ItemData,
      $$ItemTableFilterComposer,
      $$ItemTableOrderingComposer,
      $$ItemTableAnnotationComposer,
      $$ItemTableCreateCompanionBuilder,
      $$ItemTableUpdateCompanionBuilder,
      (ItemData, BaseReferences<_$AppDatabase, $ItemTable, ItemData>),
      ItemData,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder =
    SettingsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$SettingsTableUpdateCompanionBuilder =
    SettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          Setting,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
          Setting,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      Setting,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
      Setting,
      PrefetchHooks Function()
    >;
typedef $$DeviceSequenceTableCreateCompanionBuilder =
    DeviceSequenceCompanion Function({
      required int deviceId,
      required String entityType,
      required int lastSequence,
      Value<int> rowid,
    });
typedef $$DeviceSequenceTableUpdateCompanionBuilder =
    DeviceSequenceCompanion Function({
      Value<int> deviceId,
      Value<String> entityType,
      Value<int> lastSequence,
      Value<int> rowid,
    });

class $$DeviceSequenceTableFilterComposer
    extends Composer<_$AppDatabase, $DeviceSequenceTable> {
  $$DeviceSequenceTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastSequence => $composableBuilder(
    column: $table.lastSequence,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DeviceSequenceTableOrderingComposer
    extends Composer<_$AppDatabase, $DeviceSequenceTable> {
  $$DeviceSequenceTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastSequence => $composableBuilder(
    column: $table.lastSequence,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DeviceSequenceTableAnnotationComposer
    extends Composer<_$AppDatabase, $DeviceSequenceTable> {
  $$DeviceSequenceTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastSequence => $composableBuilder(
    column: $table.lastSequence,
    builder: (column) => column,
  );
}

class $$DeviceSequenceTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DeviceSequenceTable,
          DeviceSequenceData,
          $$DeviceSequenceTableFilterComposer,
          $$DeviceSequenceTableOrderingComposer,
          $$DeviceSequenceTableAnnotationComposer,
          $$DeviceSequenceTableCreateCompanionBuilder,
          $$DeviceSequenceTableUpdateCompanionBuilder,
          (
            DeviceSequenceData,
            BaseReferences<
              _$AppDatabase,
              $DeviceSequenceTable,
              DeviceSequenceData
            >,
          ),
          DeviceSequenceData,
          PrefetchHooks Function()
        > {
  $$DeviceSequenceTableTableManager(
    _$AppDatabase db,
    $DeviceSequenceTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DeviceSequenceTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DeviceSequenceTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DeviceSequenceTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> deviceId = const Value.absent(),
                Value<String> entityType = const Value.absent(),
                Value<int> lastSequence = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DeviceSequenceCompanion(
                deviceId: deviceId,
                entityType: entityType,
                lastSequence: lastSequence,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int deviceId,
                required String entityType,
                required int lastSequence,
                Value<int> rowid = const Value.absent(),
              }) => DeviceSequenceCompanion.insert(
                deviceId: deviceId,
                entityType: entityType,
                lastSequence: lastSequence,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DeviceSequenceTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DeviceSequenceTable,
      DeviceSequenceData,
      $$DeviceSequenceTableFilterComposer,
      $$DeviceSequenceTableOrderingComposer,
      $$DeviceSequenceTableAnnotationComposer,
      $$DeviceSequenceTableCreateCompanionBuilder,
      $$DeviceSequenceTableUpdateCompanionBuilder,
      (
        DeviceSequenceData,
        BaseReferences<_$AppDatabase, $DeviceSequenceTable, DeviceSequenceData>,
      ),
      DeviceSequenceData,
      PrefetchHooks Function()
    >;
typedef $$SaleTableCreateCompanionBuilder =
    SaleCompanion Function({
      required String id,
      required String refNo,
      Value<DateTime> createdAt,
      required String createdBy,
      required int totalAmount,
      Value<String> saleStatus,
      Value<DateTime?> voidedAt,
      Value<String?> customerId,
      Value<String> paymentMethod,
      Value<int> rowid,
    });
typedef $$SaleTableUpdateCompanionBuilder =
    SaleCompanion Function({
      Value<String> id,
      Value<String> refNo,
      Value<DateTime> createdAt,
      Value<String> createdBy,
      Value<int> totalAmount,
      Value<String> saleStatus,
      Value<DateTime?> voidedAt,
      Value<String?> customerId,
      Value<String> paymentMethod,
      Value<int> rowid,
    });

class $$SaleTableFilterComposer extends Composer<_$AppDatabase, $SaleTable> {
  $$SaleTableFilterComposer({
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

  ColumnFilters<String> get refNo => $composableBuilder(
    column: $table.refNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalAmount => $composableBuilder(
    column: $table.totalAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get saleStatus => $composableBuilder(
    column: $table.saleStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get voidedAt => $composableBuilder(
    column: $table.voidedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SaleTableOrderingComposer extends Composer<_$AppDatabase, $SaleTable> {
  $$SaleTableOrderingComposer({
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

  ColumnOrderings<String> get refNo => $composableBuilder(
    column: $table.refNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalAmount => $composableBuilder(
    column: $table.totalAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get saleStatus => $composableBuilder(
    column: $table.saleStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get voidedAt => $composableBuilder(
    column: $table.voidedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SaleTableAnnotationComposer
    extends Composer<_$AppDatabase, $SaleTable> {
  $$SaleTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get refNo =>
      $composableBuilder(column: $table.refNo, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<int> get totalAmount => $composableBuilder(
    column: $table.totalAmount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get saleStatus => $composableBuilder(
    column: $table.saleStatus,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get voidedAt =>
      $composableBuilder(column: $table.voidedAt, builder: (column) => column);

  GeneratedColumn<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => column,
  );
}

class $$SaleTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SaleTable,
          SaleData,
          $$SaleTableFilterComposer,
          $$SaleTableOrderingComposer,
          $$SaleTableAnnotationComposer,
          $$SaleTableCreateCompanionBuilder,
          $$SaleTableUpdateCompanionBuilder,
          (SaleData, BaseReferences<_$AppDatabase, $SaleTable, SaleData>),
          SaleData,
          PrefetchHooks Function()
        > {
  $$SaleTableTableManager(_$AppDatabase db, $SaleTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SaleTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SaleTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SaleTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> refNo = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> createdBy = const Value.absent(),
                Value<int> totalAmount = const Value.absent(),
                Value<String> saleStatus = const Value.absent(),
                Value<DateTime?> voidedAt = const Value.absent(),
                Value<String?> customerId = const Value.absent(),
                Value<String> paymentMethod = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SaleCompanion(
                id: id,
                refNo: refNo,
                createdAt: createdAt,
                createdBy: createdBy,
                totalAmount: totalAmount,
                saleStatus: saleStatus,
                voidedAt: voidedAt,
                customerId: customerId,
                paymentMethod: paymentMethod,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String refNo,
                Value<DateTime> createdAt = const Value.absent(),
                required String createdBy,
                required int totalAmount,
                Value<String> saleStatus = const Value.absent(),
                Value<DateTime?> voidedAt = const Value.absent(),
                Value<String?> customerId = const Value.absent(),
                Value<String> paymentMethod = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SaleCompanion.insert(
                id: id,
                refNo: refNo,
                createdAt: createdAt,
                createdBy: createdBy,
                totalAmount: totalAmount,
                saleStatus: saleStatus,
                voidedAt: voidedAt,
                customerId: customerId,
                paymentMethod: paymentMethod,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SaleTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SaleTable,
      SaleData,
      $$SaleTableFilterComposer,
      $$SaleTableOrderingComposer,
      $$SaleTableAnnotationComposer,
      $$SaleTableCreateCompanionBuilder,
      $$SaleTableUpdateCompanionBuilder,
      (SaleData, BaseReferences<_$AppDatabase, $SaleTable, SaleData>),
      SaleData,
      PrefetchHooks Function()
    >;
typedef $$SaleItemTableCreateCompanionBuilder =
    SaleItemCompanion Function({
      required String id,
      required String saleId,
      required String itemId,
      required String itemName,
      required double quantity,
      required int unitPrice,
      required int costPrice,
      required int subtotal,
      Value<int> cogs,
      required String unitId,
      required String unitName,
      required String unitSymbol,
      Value<int> rowid,
    });
typedef $$SaleItemTableUpdateCompanionBuilder =
    SaleItemCompanion Function({
      Value<String> id,
      Value<String> saleId,
      Value<String> itemId,
      Value<String> itemName,
      Value<double> quantity,
      Value<int> unitPrice,
      Value<int> costPrice,
      Value<int> subtotal,
      Value<int> cogs,
      Value<String> unitId,
      Value<String> unitName,
      Value<String> unitSymbol,
      Value<int> rowid,
    });

class $$SaleItemTableFilterComposer
    extends Composer<_$AppDatabase, $SaleItemTable> {
  $$SaleItemTableFilterComposer({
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

  ColumnFilters<String> get saleId => $composableBuilder(
    column: $table.saleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemName => $composableBuilder(
    column: $table.itemName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unitPrice => $composableBuilder(
    column: $table.unitPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get costPrice => $composableBuilder(
    column: $table.costPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get subtotal => $composableBuilder(
    column: $table.subtotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cogs => $composableBuilder(
    column: $table.cogs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitId => $composableBuilder(
    column: $table.unitId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitName => $composableBuilder(
    column: $table.unitName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitSymbol => $composableBuilder(
    column: $table.unitSymbol,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SaleItemTableOrderingComposer
    extends Composer<_$AppDatabase, $SaleItemTable> {
  $$SaleItemTableOrderingComposer({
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

  ColumnOrderings<String> get saleId => $composableBuilder(
    column: $table.saleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemName => $composableBuilder(
    column: $table.itemName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unitPrice => $composableBuilder(
    column: $table.unitPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get costPrice => $composableBuilder(
    column: $table.costPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get subtotal => $composableBuilder(
    column: $table.subtotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cogs => $composableBuilder(
    column: $table.cogs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitId => $composableBuilder(
    column: $table.unitId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitName => $composableBuilder(
    column: $table.unitName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitSymbol => $composableBuilder(
    column: $table.unitSymbol,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SaleItemTableAnnotationComposer
    extends Composer<_$AppDatabase, $SaleItemTable> {
  $$SaleItemTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get saleId =>
      $composableBuilder(column: $table.saleId, builder: (column) => column);

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<String> get itemName =>
      $composableBuilder(column: $table.itemName, builder: (column) => column);

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<int> get unitPrice =>
      $composableBuilder(column: $table.unitPrice, builder: (column) => column);

  GeneratedColumn<int> get costPrice =>
      $composableBuilder(column: $table.costPrice, builder: (column) => column);

  GeneratedColumn<int> get subtotal =>
      $composableBuilder(column: $table.subtotal, builder: (column) => column);

  GeneratedColumn<int> get cogs =>
      $composableBuilder(column: $table.cogs, builder: (column) => column);

  GeneratedColumn<String> get unitId =>
      $composableBuilder(column: $table.unitId, builder: (column) => column);

  GeneratedColumn<String> get unitName =>
      $composableBuilder(column: $table.unitName, builder: (column) => column);

  GeneratedColumn<String> get unitSymbol => $composableBuilder(
    column: $table.unitSymbol,
    builder: (column) => column,
  );
}

class $$SaleItemTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SaleItemTable,
          SaleItemData,
          $$SaleItemTableFilterComposer,
          $$SaleItemTableOrderingComposer,
          $$SaleItemTableAnnotationComposer,
          $$SaleItemTableCreateCompanionBuilder,
          $$SaleItemTableUpdateCompanionBuilder,
          (
            SaleItemData,
            BaseReferences<_$AppDatabase, $SaleItemTable, SaleItemData>,
          ),
          SaleItemData,
          PrefetchHooks Function()
        > {
  $$SaleItemTableTableManager(_$AppDatabase db, $SaleItemTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SaleItemTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SaleItemTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SaleItemTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> saleId = const Value.absent(),
                Value<String> itemId = const Value.absent(),
                Value<String> itemName = const Value.absent(),
                Value<double> quantity = const Value.absent(),
                Value<int> unitPrice = const Value.absent(),
                Value<int> costPrice = const Value.absent(),
                Value<int> subtotal = const Value.absent(),
                Value<int> cogs = const Value.absent(),
                Value<String> unitId = const Value.absent(),
                Value<String> unitName = const Value.absent(),
                Value<String> unitSymbol = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SaleItemCompanion(
                id: id,
                saleId: saleId,
                itemId: itemId,
                itemName: itemName,
                quantity: quantity,
                unitPrice: unitPrice,
                costPrice: costPrice,
                subtotal: subtotal,
                cogs: cogs,
                unitId: unitId,
                unitName: unitName,
                unitSymbol: unitSymbol,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String saleId,
                required String itemId,
                required String itemName,
                required double quantity,
                required int unitPrice,
                required int costPrice,
                required int subtotal,
                Value<int> cogs = const Value.absent(),
                required String unitId,
                required String unitName,
                required String unitSymbol,
                Value<int> rowid = const Value.absent(),
              }) => SaleItemCompanion.insert(
                id: id,
                saleId: saleId,
                itemId: itemId,
                itemName: itemName,
                quantity: quantity,
                unitPrice: unitPrice,
                costPrice: costPrice,
                subtotal: subtotal,
                cogs: cogs,
                unitId: unitId,
                unitName: unitName,
                unitSymbol: unitSymbol,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SaleItemTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SaleItemTable,
      SaleItemData,
      $$SaleItemTableFilterComposer,
      $$SaleItemTableOrderingComposer,
      $$SaleItemTableAnnotationComposer,
      $$SaleItemTableCreateCompanionBuilder,
      $$SaleItemTableUpdateCompanionBuilder,
      (
        SaleItemData,
        BaseReferences<_$AppDatabase, $SaleItemTable, SaleItemData>,
      ),
      SaleItemData,
      PrefetchHooks Function()
    >;
typedef $$ReceivingTableCreateCompanionBuilder =
    ReceivingCompanion Function({
      required String id,
      required String refNo,
      Value<DateTime> createdAt,
      Value<DateTime?> receivingDate,
      required String createdBy,
      Value<String?> notes,
      Value<String?> supplierId,
      Value<int> rowid,
    });
typedef $$ReceivingTableUpdateCompanionBuilder =
    ReceivingCompanion Function({
      Value<String> id,
      Value<String> refNo,
      Value<DateTime> createdAt,
      Value<DateTime?> receivingDate,
      Value<String> createdBy,
      Value<String?> notes,
      Value<String?> supplierId,
      Value<int> rowid,
    });

class $$ReceivingTableFilterComposer
    extends Composer<_$AppDatabase, $ReceivingTable> {
  $$ReceivingTableFilterComposer({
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

  ColumnFilters<String> get refNo => $composableBuilder(
    column: $table.refNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get receivingDate => $composableBuilder(
    column: $table.receivingDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get supplierId => $composableBuilder(
    column: $table.supplierId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReceivingTableOrderingComposer
    extends Composer<_$AppDatabase, $ReceivingTable> {
  $$ReceivingTableOrderingComposer({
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

  ColumnOrderings<String> get refNo => $composableBuilder(
    column: $table.refNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get receivingDate => $composableBuilder(
    column: $table.receivingDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get supplierId => $composableBuilder(
    column: $table.supplierId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReceivingTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReceivingTable> {
  $$ReceivingTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get refNo =>
      $composableBuilder(column: $table.refNo, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get receivingDate => $composableBuilder(
    column: $table.receivingDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get supplierId => $composableBuilder(
    column: $table.supplierId,
    builder: (column) => column,
  );
}

class $$ReceivingTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReceivingTable,
          ReceivingData,
          $$ReceivingTableFilterComposer,
          $$ReceivingTableOrderingComposer,
          $$ReceivingTableAnnotationComposer,
          $$ReceivingTableCreateCompanionBuilder,
          $$ReceivingTableUpdateCompanionBuilder,
          (
            ReceivingData,
            BaseReferences<_$AppDatabase, $ReceivingTable, ReceivingData>,
          ),
          ReceivingData,
          PrefetchHooks Function()
        > {
  $$ReceivingTableTableManager(_$AppDatabase db, $ReceivingTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReceivingTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReceivingTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReceivingTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> refNo = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> receivingDate = const Value.absent(),
                Value<String> createdBy = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> supplierId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReceivingCompanion(
                id: id,
                refNo: refNo,
                createdAt: createdAt,
                receivingDate: receivingDate,
                createdBy: createdBy,
                notes: notes,
                supplierId: supplierId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String refNo,
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> receivingDate = const Value.absent(),
                required String createdBy,
                Value<String?> notes = const Value.absent(),
                Value<String?> supplierId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReceivingCompanion.insert(
                id: id,
                refNo: refNo,
                createdAt: createdAt,
                receivingDate: receivingDate,
                createdBy: createdBy,
                notes: notes,
                supplierId: supplierId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReceivingTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReceivingTable,
      ReceivingData,
      $$ReceivingTableFilterComposer,
      $$ReceivingTableOrderingComposer,
      $$ReceivingTableAnnotationComposer,
      $$ReceivingTableCreateCompanionBuilder,
      $$ReceivingTableUpdateCompanionBuilder,
      (
        ReceivingData,
        BaseReferences<_$AppDatabase, $ReceivingTable, ReceivingData>,
      ),
      ReceivingData,
      PrefetchHooks Function()
    >;
typedef $$ReceivingItemTableCreateCompanionBuilder =
    ReceivingItemCompanion Function({
      required String id,
      required String receivingId,
      required String itemId,
      required String itemName,
      required double quantity,
      required int costPrice,
      required String unitId,
      required String unitName,
      required String unitSymbol,
      Value<int> rowid,
    });
typedef $$ReceivingItemTableUpdateCompanionBuilder =
    ReceivingItemCompanion Function({
      Value<String> id,
      Value<String> receivingId,
      Value<String> itemId,
      Value<String> itemName,
      Value<double> quantity,
      Value<int> costPrice,
      Value<String> unitId,
      Value<String> unitName,
      Value<String> unitSymbol,
      Value<int> rowid,
    });

class $$ReceivingItemTableFilterComposer
    extends Composer<_$AppDatabase, $ReceivingItemTable> {
  $$ReceivingItemTableFilterComposer({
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

  ColumnFilters<String> get receivingId => $composableBuilder(
    column: $table.receivingId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemName => $composableBuilder(
    column: $table.itemName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get costPrice => $composableBuilder(
    column: $table.costPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitId => $composableBuilder(
    column: $table.unitId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitName => $composableBuilder(
    column: $table.unitName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitSymbol => $composableBuilder(
    column: $table.unitSymbol,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReceivingItemTableOrderingComposer
    extends Composer<_$AppDatabase, $ReceivingItemTable> {
  $$ReceivingItemTableOrderingComposer({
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

  ColumnOrderings<String> get receivingId => $composableBuilder(
    column: $table.receivingId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemName => $composableBuilder(
    column: $table.itemName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get costPrice => $composableBuilder(
    column: $table.costPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitId => $composableBuilder(
    column: $table.unitId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitName => $composableBuilder(
    column: $table.unitName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitSymbol => $composableBuilder(
    column: $table.unitSymbol,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReceivingItemTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReceivingItemTable> {
  $$ReceivingItemTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get receivingId => $composableBuilder(
    column: $table.receivingId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<String> get itemName =>
      $composableBuilder(column: $table.itemName, builder: (column) => column);

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<int> get costPrice =>
      $composableBuilder(column: $table.costPrice, builder: (column) => column);

  GeneratedColumn<String> get unitId =>
      $composableBuilder(column: $table.unitId, builder: (column) => column);

  GeneratedColumn<String> get unitName =>
      $composableBuilder(column: $table.unitName, builder: (column) => column);

  GeneratedColumn<String> get unitSymbol => $composableBuilder(
    column: $table.unitSymbol,
    builder: (column) => column,
  );
}

class $$ReceivingItemTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReceivingItemTable,
          ReceivingItemData,
          $$ReceivingItemTableFilterComposer,
          $$ReceivingItemTableOrderingComposer,
          $$ReceivingItemTableAnnotationComposer,
          $$ReceivingItemTableCreateCompanionBuilder,
          $$ReceivingItemTableUpdateCompanionBuilder,
          (
            ReceivingItemData,
            BaseReferences<
              _$AppDatabase,
              $ReceivingItemTable,
              ReceivingItemData
            >,
          ),
          ReceivingItemData,
          PrefetchHooks Function()
        > {
  $$ReceivingItemTableTableManager(_$AppDatabase db, $ReceivingItemTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReceivingItemTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReceivingItemTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReceivingItemTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> receivingId = const Value.absent(),
                Value<String> itemId = const Value.absent(),
                Value<String> itemName = const Value.absent(),
                Value<double> quantity = const Value.absent(),
                Value<int> costPrice = const Value.absent(),
                Value<String> unitId = const Value.absent(),
                Value<String> unitName = const Value.absent(),
                Value<String> unitSymbol = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReceivingItemCompanion(
                id: id,
                receivingId: receivingId,
                itemId: itemId,
                itemName: itemName,
                quantity: quantity,
                costPrice: costPrice,
                unitId: unitId,
                unitName: unitName,
                unitSymbol: unitSymbol,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String receivingId,
                required String itemId,
                required String itemName,
                required double quantity,
                required int costPrice,
                required String unitId,
                required String unitName,
                required String unitSymbol,
                Value<int> rowid = const Value.absent(),
              }) => ReceivingItemCompanion.insert(
                id: id,
                receivingId: receivingId,
                itemId: itemId,
                itemName: itemName,
                quantity: quantity,
                costPrice: costPrice,
                unitId: unitId,
                unitName: unitName,
                unitSymbol: unitSymbol,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReceivingItemTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReceivingItemTable,
      ReceivingItemData,
      $$ReceivingItemTableFilterComposer,
      $$ReceivingItemTableOrderingComposer,
      $$ReceivingItemTableAnnotationComposer,
      $$ReceivingItemTableCreateCompanionBuilder,
      $$ReceivingItemTableUpdateCompanionBuilder,
      (
        ReceivingItemData,
        BaseReferences<_$AppDatabase, $ReceivingItemTable, ReceivingItemData>,
      ),
      ReceivingItemData,
      PrefetchHooks Function()
    >;
typedef $$SupplierTableCreateCompanionBuilder =
    SupplierCompanion Function({
      required String id,
      required String name,
      Value<DateTime> createdAt,
      Value<String?> createdBy,
      Value<String?> createdByName,
      Value<int> rowid,
    });
typedef $$SupplierTableUpdateCompanionBuilder =
    SupplierCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<DateTime> createdAt,
      Value<String?> createdBy,
      Value<String?> createdByName,
      Value<int> rowid,
    });

class $$SupplierTableFilterComposer
    extends Composer<_$AppDatabase, $SupplierTable> {
  $$SupplierTableFilterComposer({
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

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdByName => $composableBuilder(
    column: $table.createdByName,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SupplierTableOrderingComposer
    extends Composer<_$AppDatabase, $SupplierTable> {
  $$SupplierTableOrderingComposer({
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

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdByName => $composableBuilder(
    column: $table.createdByName,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SupplierTableAnnotationComposer
    extends Composer<_$AppDatabase, $SupplierTable> {
  $$SupplierTableAnnotationComposer({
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

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<String> get createdByName => $composableBuilder(
    column: $table.createdByName,
    builder: (column) => column,
  );
}

class $$SupplierTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SupplierTable,
          SupplierData,
          $$SupplierTableFilterComposer,
          $$SupplierTableOrderingComposer,
          $$SupplierTableAnnotationComposer,
          $$SupplierTableCreateCompanionBuilder,
          $$SupplierTableUpdateCompanionBuilder,
          (
            SupplierData,
            BaseReferences<_$AppDatabase, $SupplierTable, SupplierData>,
          ),
          SupplierData,
          PrefetchHooks Function()
        > {
  $$SupplierTableTableManager(_$AppDatabase db, $SupplierTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SupplierTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SupplierTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SupplierTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                Value<String?> createdByName = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SupplierCompanion(
                id: id,
                name: name,
                createdAt: createdAt,
                createdBy: createdBy,
                createdByName: createdByName,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                Value<String?> createdByName = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SupplierCompanion.insert(
                id: id,
                name: name,
                createdAt: createdAt,
                createdBy: createdBy,
                createdByName: createdByName,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SupplierTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SupplierTable,
      SupplierData,
      $$SupplierTableFilterComposer,
      $$SupplierTableOrderingComposer,
      $$SupplierTableAnnotationComposer,
      $$SupplierTableCreateCompanionBuilder,
      $$SupplierTableUpdateCompanionBuilder,
      (
        SupplierData,
        BaseReferences<_$AppDatabase, $SupplierTable, SupplierData>,
      ),
      SupplierData,
      PrefetchHooks Function()
    >;
typedef $$CustomerTableCreateCompanionBuilder =
    CustomerCompanion Function({
      required String id,
      required String name,
      Value<DateTime> createdAt,
      Value<String?> createdBy,
      Value<String?> createdByName,
      Value<int> rowid,
    });
typedef $$CustomerTableUpdateCompanionBuilder =
    CustomerCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<DateTime> createdAt,
      Value<String?> createdBy,
      Value<String?> createdByName,
      Value<int> rowid,
    });

class $$CustomerTableFilterComposer
    extends Composer<_$AppDatabase, $CustomerTable> {
  $$CustomerTableFilterComposer({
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

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdByName => $composableBuilder(
    column: $table.createdByName,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CustomerTableOrderingComposer
    extends Composer<_$AppDatabase, $CustomerTable> {
  $$CustomerTableOrderingComposer({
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

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdByName => $composableBuilder(
    column: $table.createdByName,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CustomerTableAnnotationComposer
    extends Composer<_$AppDatabase, $CustomerTable> {
  $$CustomerTableAnnotationComposer({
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

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<String> get createdByName => $composableBuilder(
    column: $table.createdByName,
    builder: (column) => column,
  );
}

class $$CustomerTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CustomerTable,
          CustomerData,
          $$CustomerTableFilterComposer,
          $$CustomerTableOrderingComposer,
          $$CustomerTableAnnotationComposer,
          $$CustomerTableCreateCompanionBuilder,
          $$CustomerTableUpdateCompanionBuilder,
          (
            CustomerData,
            BaseReferences<_$AppDatabase, $CustomerTable, CustomerData>,
          ),
          CustomerData,
          PrefetchHooks Function()
        > {
  $$CustomerTableTableManager(_$AppDatabase db, $CustomerTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomerTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomerTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomerTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                Value<String?> createdByName = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomerCompanion(
                id: id,
                name: name,
                createdAt: createdAt,
                createdBy: createdBy,
                createdByName: createdByName,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                Value<String?> createdByName = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomerCompanion.insert(
                id: id,
                name: name,
                createdAt: createdAt,
                createdBy: createdBy,
                createdByName: createdByName,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CustomerTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CustomerTable,
      CustomerData,
      $$CustomerTableFilterComposer,
      $$CustomerTableOrderingComposer,
      $$CustomerTableAnnotationComposer,
      $$CustomerTableCreateCompanionBuilder,
      $$CustomerTableUpdateCompanionBuilder,
      (
        CustomerData,
        BaseReferences<_$AppDatabase, $CustomerTable, CustomerData>,
      ),
      CustomerData,
      PrefetchHooks Function()
    >;
typedef $$StockMovementTableCreateCompanionBuilder =
    StockMovementCompanion Function({
      required String id,
      required String itemId,
      required double quantityChange,
      required String type,
      required String referenceType,
      required String referenceId,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$StockMovementTableUpdateCompanionBuilder =
    StockMovementCompanion Function({
      Value<String> id,
      Value<String> itemId,
      Value<double> quantityChange,
      Value<String> type,
      Value<String> referenceType,
      Value<String> referenceId,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$StockMovementTableFilterComposer
    extends Composer<_$AppDatabase, $StockMovementTable> {
  $$StockMovementTableFilterComposer({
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

  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantityChange => $composableBuilder(
    column: $table.quantityChange,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referenceType => $composableBuilder(
    column: $table.referenceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referenceId => $composableBuilder(
    column: $table.referenceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StockMovementTableOrderingComposer
    extends Composer<_$AppDatabase, $StockMovementTable> {
  $$StockMovementTableOrderingComposer({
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

  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantityChange => $composableBuilder(
    column: $table.quantityChange,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referenceType => $composableBuilder(
    column: $table.referenceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referenceId => $composableBuilder(
    column: $table.referenceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StockMovementTableAnnotationComposer
    extends Composer<_$AppDatabase, $StockMovementTable> {
  $$StockMovementTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<double> get quantityChange => $composableBuilder(
    column: $table.quantityChange,
    builder: (column) => column,
  );

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get referenceType => $composableBuilder(
    column: $table.referenceType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get referenceId => $composableBuilder(
    column: $table.referenceId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$StockMovementTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StockMovementTable,
          StockMovementData,
          $$StockMovementTableFilterComposer,
          $$StockMovementTableOrderingComposer,
          $$StockMovementTableAnnotationComposer,
          $$StockMovementTableCreateCompanionBuilder,
          $$StockMovementTableUpdateCompanionBuilder,
          (
            StockMovementData,
            BaseReferences<
              _$AppDatabase,
              $StockMovementTable,
              StockMovementData
            >,
          ),
          StockMovementData,
          PrefetchHooks Function()
        > {
  $$StockMovementTableTableManager(_$AppDatabase db, $StockMovementTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StockMovementTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StockMovementTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StockMovementTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> itemId = const Value.absent(),
                Value<double> quantityChange = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> referenceType = const Value.absent(),
                Value<String> referenceId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StockMovementCompanion(
                id: id,
                itemId: itemId,
                quantityChange: quantityChange,
                type: type,
                referenceType: referenceType,
                referenceId: referenceId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String itemId,
                required double quantityChange,
                required String type,
                required String referenceType,
                required String referenceId,
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StockMovementCompanion.insert(
                id: id,
                itemId: itemId,
                quantityChange: quantityChange,
                type: type,
                referenceType: referenceType,
                referenceId: referenceId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StockMovementTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StockMovementTable,
      StockMovementData,
      $$StockMovementTableFilterComposer,
      $$StockMovementTableOrderingComposer,
      $$StockMovementTableAnnotationComposer,
      $$StockMovementTableCreateCompanionBuilder,
      $$StockMovementTableUpdateCompanionBuilder,
      (
        StockMovementData,
        BaseReferences<_$AppDatabase, $StockMovementTable, StockMovementData>,
      ),
      StockMovementData,
      PrefetchHooks Function()
    >;
typedef $$StockAdjustmentTableCreateCompanionBuilder =
    StockAdjustmentCompanion Function({
      required String id,
      required String refNo,
      required String itemId,
      required double previousQuantity,
      required double newQuantity,
      required double quantityChange,
      required String reason,
      required String createdBy,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$StockAdjustmentTableUpdateCompanionBuilder =
    StockAdjustmentCompanion Function({
      Value<String> id,
      Value<String> refNo,
      Value<String> itemId,
      Value<double> previousQuantity,
      Value<double> newQuantity,
      Value<double> quantityChange,
      Value<String> reason,
      Value<String> createdBy,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$StockAdjustmentTableFilterComposer
    extends Composer<_$AppDatabase, $StockAdjustmentTable> {
  $$StockAdjustmentTableFilterComposer({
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

  ColumnFilters<String> get refNo => $composableBuilder(
    column: $table.refNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get previousQuantity => $composableBuilder(
    column: $table.previousQuantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get newQuantity => $composableBuilder(
    column: $table.newQuantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantityChange => $composableBuilder(
    column: $table.quantityChange,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StockAdjustmentTableOrderingComposer
    extends Composer<_$AppDatabase, $StockAdjustmentTable> {
  $$StockAdjustmentTableOrderingComposer({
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

  ColumnOrderings<String> get refNo => $composableBuilder(
    column: $table.refNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get previousQuantity => $composableBuilder(
    column: $table.previousQuantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get newQuantity => $composableBuilder(
    column: $table.newQuantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantityChange => $composableBuilder(
    column: $table.quantityChange,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StockAdjustmentTableAnnotationComposer
    extends Composer<_$AppDatabase, $StockAdjustmentTable> {
  $$StockAdjustmentTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get refNo =>
      $composableBuilder(column: $table.refNo, builder: (column) => column);

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<double> get previousQuantity => $composableBuilder(
    column: $table.previousQuantity,
    builder: (column) => column,
  );

  GeneratedColumn<double> get newQuantity => $composableBuilder(
    column: $table.newQuantity,
    builder: (column) => column,
  );

  GeneratedColumn<double> get quantityChange => $composableBuilder(
    column: $table.quantityChange,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$StockAdjustmentTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StockAdjustmentTable,
          StockAdjustmentData,
          $$StockAdjustmentTableFilterComposer,
          $$StockAdjustmentTableOrderingComposer,
          $$StockAdjustmentTableAnnotationComposer,
          $$StockAdjustmentTableCreateCompanionBuilder,
          $$StockAdjustmentTableUpdateCompanionBuilder,
          (
            StockAdjustmentData,
            BaseReferences<
              _$AppDatabase,
              $StockAdjustmentTable,
              StockAdjustmentData
            >,
          ),
          StockAdjustmentData,
          PrefetchHooks Function()
        > {
  $$StockAdjustmentTableTableManager(
    _$AppDatabase db,
    $StockAdjustmentTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StockAdjustmentTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StockAdjustmentTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StockAdjustmentTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> refNo = const Value.absent(),
                Value<String> itemId = const Value.absent(),
                Value<double> previousQuantity = const Value.absent(),
                Value<double> newQuantity = const Value.absent(),
                Value<double> quantityChange = const Value.absent(),
                Value<String> reason = const Value.absent(),
                Value<String> createdBy = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StockAdjustmentCompanion(
                id: id,
                refNo: refNo,
                itemId: itemId,
                previousQuantity: previousQuantity,
                newQuantity: newQuantity,
                quantityChange: quantityChange,
                reason: reason,
                createdBy: createdBy,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String refNo,
                required String itemId,
                required double previousQuantity,
                required double newQuantity,
                required double quantityChange,
                required String reason,
                required String createdBy,
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StockAdjustmentCompanion.insert(
                id: id,
                refNo: refNo,
                itemId: itemId,
                previousQuantity: previousQuantity,
                newQuantity: newQuantity,
                quantityChange: quantityChange,
                reason: reason,
                createdBy: createdBy,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StockAdjustmentTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StockAdjustmentTable,
      StockAdjustmentData,
      $$StockAdjustmentTableFilterComposer,
      $$StockAdjustmentTableOrderingComposer,
      $$StockAdjustmentTableAnnotationComposer,
      $$StockAdjustmentTableCreateCompanionBuilder,
      $$StockAdjustmentTableUpdateCompanionBuilder,
      (
        StockAdjustmentData,
        BaseReferences<
          _$AppDatabase,
          $StockAdjustmentTable,
          StockAdjustmentData
        >,
      ),
      StockAdjustmentData,
      PrefetchHooks Function()
    >;
typedef $$OutboxEventTableCreateCompanionBuilder =
    OutboxEventCompanion Function({
      required String id,
      required String eventType,
      required String aggregateType,
      required String aggregateId,
      required String payload,
      Value<String> status,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$OutboxEventTableUpdateCompanionBuilder =
    OutboxEventCompanion Function({
      Value<String> id,
      Value<String> eventType,
      Value<String> aggregateType,
      Value<String> aggregateId,
      Value<String> payload,
      Value<String> status,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$OutboxEventTableFilterComposer
    extends Composer<_$AppDatabase, $OutboxEventTable> {
  $$OutboxEventTableFilterComposer({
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

  ColumnFilters<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aggregateType => $composableBuilder(
    column: $table.aggregateType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aggregateId => $composableBuilder(
    column: $table.aggregateId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OutboxEventTableOrderingComposer
    extends Composer<_$AppDatabase, $OutboxEventTable> {
  $$OutboxEventTableOrderingComposer({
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

  ColumnOrderings<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aggregateType => $composableBuilder(
    column: $table.aggregateType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aggregateId => $composableBuilder(
    column: $table.aggregateId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutboxEventTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutboxEventTable> {
  $$OutboxEventTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get eventType =>
      $composableBuilder(column: $table.eventType, builder: (column) => column);

  GeneratedColumn<String> get aggregateType => $composableBuilder(
    column: $table.aggregateType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get aggregateId => $composableBuilder(
    column: $table.aggregateId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$OutboxEventTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OutboxEventTable,
          OutboxEventData,
          $$OutboxEventTableFilterComposer,
          $$OutboxEventTableOrderingComposer,
          $$OutboxEventTableAnnotationComposer,
          $$OutboxEventTableCreateCompanionBuilder,
          $$OutboxEventTableUpdateCompanionBuilder,
          (
            OutboxEventData,
            BaseReferences<_$AppDatabase, $OutboxEventTable, OutboxEventData>,
          ),
          OutboxEventData,
          PrefetchHooks Function()
        > {
  $$OutboxEventTableTableManager(_$AppDatabase db, $OutboxEventTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxEventTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxEventTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxEventTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> eventType = const Value.absent(),
                Value<String> aggregateType = const Value.absent(),
                Value<String> aggregateId = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OutboxEventCompanion(
                id: id,
                eventType: eventType,
                aggregateType: aggregateType,
                aggregateId: aggregateId,
                payload: payload,
                status: status,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String eventType,
                required String aggregateType,
                required String aggregateId,
                required String payload,
                Value<String> status = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OutboxEventCompanion.insert(
                id: id,
                eventType: eventType,
                aggregateType: aggregateType,
                aggregateId: aggregateId,
                payload: payload,
                status: status,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OutboxEventTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OutboxEventTable,
      OutboxEventData,
      $$OutboxEventTableFilterComposer,
      $$OutboxEventTableOrderingComposer,
      $$OutboxEventTableAnnotationComposer,
      $$OutboxEventTableCreateCompanionBuilder,
      $$OutboxEventTableUpdateCompanionBuilder,
      (
        OutboxEventData,
        BaseReferences<_$AppDatabase, $OutboxEventTable, OutboxEventData>,
      ),
      OutboxEventData,
      PrefetchHooks Function()
    >;
typedef $$StockBatchTableCreateCompanionBuilder =
    StockBatchCompanion Function({
      required String id,
      required String itemId,
      required double originalQuantity,
      required double remainingQuantity,
      required int unitCost,
      Value<DateTime> receivedAt,
      Value<DateTime?> expiryDate,
      required String sourceTransactionId,
      Value<String?> receivingItemId,
      Value<int> rowid,
    });
typedef $$StockBatchTableUpdateCompanionBuilder =
    StockBatchCompanion Function({
      Value<String> id,
      Value<String> itemId,
      Value<double> originalQuantity,
      Value<double> remainingQuantity,
      Value<int> unitCost,
      Value<DateTime> receivedAt,
      Value<DateTime?> expiryDate,
      Value<String> sourceTransactionId,
      Value<String?> receivingItemId,
      Value<int> rowid,
    });

class $$StockBatchTableFilterComposer
    extends Composer<_$AppDatabase, $StockBatchTable> {
  $$StockBatchTableFilterComposer({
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

  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get originalQuantity => $composableBuilder(
    column: $table.originalQuantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get remainingQuantity => $composableBuilder(
    column: $table.remainingQuantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unitCost => $composableBuilder(
    column: $table.unitCost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceTransactionId => $composableBuilder(
    column: $table.sourceTransactionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get receivingItemId => $composableBuilder(
    column: $table.receivingItemId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StockBatchTableOrderingComposer
    extends Composer<_$AppDatabase, $StockBatchTable> {
  $$StockBatchTableOrderingComposer({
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

  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get originalQuantity => $composableBuilder(
    column: $table.originalQuantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get remainingQuantity => $composableBuilder(
    column: $table.remainingQuantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unitCost => $composableBuilder(
    column: $table.unitCost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceTransactionId => $composableBuilder(
    column: $table.sourceTransactionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get receivingItemId => $composableBuilder(
    column: $table.receivingItemId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StockBatchTableAnnotationComposer
    extends Composer<_$AppDatabase, $StockBatchTable> {
  $$StockBatchTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<double> get originalQuantity => $composableBuilder(
    column: $table.originalQuantity,
    builder: (column) => column,
  );

  GeneratedColumn<double> get remainingQuantity => $composableBuilder(
    column: $table.remainingQuantity,
    builder: (column) => column,
  );

  GeneratedColumn<int> get unitCost =>
      $composableBuilder(column: $table.unitCost, builder: (column) => column);

  GeneratedColumn<DateTime> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceTransactionId => $composableBuilder(
    column: $table.sourceTransactionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get receivingItemId => $composableBuilder(
    column: $table.receivingItemId,
    builder: (column) => column,
  );
}

class $$StockBatchTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StockBatchTable,
          StockBatchData,
          $$StockBatchTableFilterComposer,
          $$StockBatchTableOrderingComposer,
          $$StockBatchTableAnnotationComposer,
          $$StockBatchTableCreateCompanionBuilder,
          $$StockBatchTableUpdateCompanionBuilder,
          (
            StockBatchData,
            BaseReferences<_$AppDatabase, $StockBatchTable, StockBatchData>,
          ),
          StockBatchData,
          PrefetchHooks Function()
        > {
  $$StockBatchTableTableManager(_$AppDatabase db, $StockBatchTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StockBatchTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StockBatchTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StockBatchTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> itemId = const Value.absent(),
                Value<double> originalQuantity = const Value.absent(),
                Value<double> remainingQuantity = const Value.absent(),
                Value<int> unitCost = const Value.absent(),
                Value<DateTime> receivedAt = const Value.absent(),
                Value<DateTime?> expiryDate = const Value.absent(),
                Value<String> sourceTransactionId = const Value.absent(),
                Value<String?> receivingItemId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StockBatchCompanion(
                id: id,
                itemId: itemId,
                originalQuantity: originalQuantity,
                remainingQuantity: remainingQuantity,
                unitCost: unitCost,
                receivedAt: receivedAt,
                expiryDate: expiryDate,
                sourceTransactionId: sourceTransactionId,
                receivingItemId: receivingItemId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String itemId,
                required double originalQuantity,
                required double remainingQuantity,
                required int unitCost,
                Value<DateTime> receivedAt = const Value.absent(),
                Value<DateTime?> expiryDate = const Value.absent(),
                required String sourceTransactionId,
                Value<String?> receivingItemId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StockBatchCompanion.insert(
                id: id,
                itemId: itemId,
                originalQuantity: originalQuantity,
                remainingQuantity: remainingQuantity,
                unitCost: unitCost,
                receivedAt: receivedAt,
                expiryDate: expiryDate,
                sourceTransactionId: sourceTransactionId,
                receivingItemId: receivingItemId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StockBatchTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StockBatchTable,
      StockBatchData,
      $$StockBatchTableFilterComposer,
      $$StockBatchTableOrderingComposer,
      $$StockBatchTableAnnotationComposer,
      $$StockBatchTableCreateCompanionBuilder,
      $$StockBatchTableUpdateCompanionBuilder,
      (
        StockBatchData,
        BaseReferences<_$AppDatabase, $StockBatchTable, StockBatchData>,
      ),
      StockBatchData,
      PrefetchHooks Function()
    >;
typedef $$SaleItemBatchTableCreateCompanionBuilder =
    SaleItemBatchCompanion Function({
      required String saleItemId,
      required String batchId,
      required double consumedQuantity,
      required int unitCost,
      required int consumedCost,
      Value<int> rowid,
    });
typedef $$SaleItemBatchTableUpdateCompanionBuilder =
    SaleItemBatchCompanion Function({
      Value<String> saleItemId,
      Value<String> batchId,
      Value<double> consumedQuantity,
      Value<int> unitCost,
      Value<int> consumedCost,
      Value<int> rowid,
    });

class $$SaleItemBatchTableFilterComposer
    extends Composer<_$AppDatabase, $SaleItemBatchTable> {
  $$SaleItemBatchTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get saleItemId => $composableBuilder(
    column: $table.saleItemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get batchId => $composableBuilder(
    column: $table.batchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get consumedQuantity => $composableBuilder(
    column: $table.consumedQuantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unitCost => $composableBuilder(
    column: $table.unitCost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get consumedCost => $composableBuilder(
    column: $table.consumedCost,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SaleItemBatchTableOrderingComposer
    extends Composer<_$AppDatabase, $SaleItemBatchTable> {
  $$SaleItemBatchTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get saleItemId => $composableBuilder(
    column: $table.saleItemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get batchId => $composableBuilder(
    column: $table.batchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get consumedQuantity => $composableBuilder(
    column: $table.consumedQuantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unitCost => $composableBuilder(
    column: $table.unitCost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get consumedCost => $composableBuilder(
    column: $table.consumedCost,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SaleItemBatchTableAnnotationComposer
    extends Composer<_$AppDatabase, $SaleItemBatchTable> {
  $$SaleItemBatchTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get saleItemId => $composableBuilder(
    column: $table.saleItemId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get batchId =>
      $composableBuilder(column: $table.batchId, builder: (column) => column);

  GeneratedColumn<double> get consumedQuantity => $composableBuilder(
    column: $table.consumedQuantity,
    builder: (column) => column,
  );

  GeneratedColumn<int> get unitCost =>
      $composableBuilder(column: $table.unitCost, builder: (column) => column);

  GeneratedColumn<int> get consumedCost => $composableBuilder(
    column: $table.consumedCost,
    builder: (column) => column,
  );
}

class $$SaleItemBatchTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SaleItemBatchTable,
          SaleItemBatchData,
          $$SaleItemBatchTableFilterComposer,
          $$SaleItemBatchTableOrderingComposer,
          $$SaleItemBatchTableAnnotationComposer,
          $$SaleItemBatchTableCreateCompanionBuilder,
          $$SaleItemBatchTableUpdateCompanionBuilder,
          (
            SaleItemBatchData,
            BaseReferences<
              _$AppDatabase,
              $SaleItemBatchTable,
              SaleItemBatchData
            >,
          ),
          SaleItemBatchData,
          PrefetchHooks Function()
        > {
  $$SaleItemBatchTableTableManager(_$AppDatabase db, $SaleItemBatchTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SaleItemBatchTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SaleItemBatchTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SaleItemBatchTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> saleItemId = const Value.absent(),
                Value<String> batchId = const Value.absent(),
                Value<double> consumedQuantity = const Value.absent(),
                Value<int> unitCost = const Value.absent(),
                Value<int> consumedCost = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SaleItemBatchCompanion(
                saleItemId: saleItemId,
                batchId: batchId,
                consumedQuantity: consumedQuantity,
                unitCost: unitCost,
                consumedCost: consumedCost,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String saleItemId,
                required String batchId,
                required double consumedQuantity,
                required int unitCost,
                required int consumedCost,
                Value<int> rowid = const Value.absent(),
              }) => SaleItemBatchCompanion.insert(
                saleItemId: saleItemId,
                batchId: batchId,
                consumedQuantity: consumedQuantity,
                unitCost: unitCost,
                consumedCost: consumedCost,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SaleItemBatchTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SaleItemBatchTable,
      SaleItemBatchData,
      $$SaleItemBatchTableFilterComposer,
      $$SaleItemBatchTableOrderingComposer,
      $$SaleItemBatchTableAnnotationComposer,
      $$SaleItemBatchTableCreateCompanionBuilder,
      $$SaleItemBatchTableUpdateCompanionBuilder,
      (
        SaleItemBatchData,
        BaseReferences<_$AppDatabase, $SaleItemBatchTable, SaleItemBatchData>,
      ),
      SaleItemBatchData,
      PrefetchHooks Function()
    >;
typedef $$CashTransactionTableCreateCompanionBuilder =
    CashTransactionCompanion Function({
      required String id,
      required String refNo,
      required String direction,
      required String type,
      required int amount,
      Value<String?> saleId,
      Value<String?> customerId,
      Value<String?> note,
      required String createdBy,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$CashTransactionTableUpdateCompanionBuilder =
    CashTransactionCompanion Function({
      Value<String> id,
      Value<String> refNo,
      Value<String> direction,
      Value<String> type,
      Value<int> amount,
      Value<String?> saleId,
      Value<String?> customerId,
      Value<String?> note,
      Value<String> createdBy,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$CashTransactionTableFilterComposer
    extends Composer<_$AppDatabase, $CashTransactionTable> {
  $$CashTransactionTableFilterComposer({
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

  ColumnFilters<String> get refNo => $composableBuilder(
    column: $table.refNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get saleId => $composableBuilder(
    column: $table.saleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CashTransactionTableOrderingComposer
    extends Composer<_$AppDatabase, $CashTransactionTable> {
  $$CashTransactionTableOrderingComposer({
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

  ColumnOrderings<String> get refNo => $composableBuilder(
    column: $table.refNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get saleId => $composableBuilder(
    column: $table.saleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CashTransactionTableAnnotationComposer
    extends Composer<_$AppDatabase, $CashTransactionTable> {
  $$CashTransactionTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get refNo =>
      $composableBuilder(column: $table.refNo, builder: (column) => column);

  GeneratedColumn<String> get direction =>
      $composableBuilder(column: $table.direction, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get saleId =>
      $composableBuilder(column: $table.saleId, builder: (column) => column);

  GeneratedColumn<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$CashTransactionTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CashTransactionTable,
          CashTransactionData,
          $$CashTransactionTableFilterComposer,
          $$CashTransactionTableOrderingComposer,
          $$CashTransactionTableAnnotationComposer,
          $$CashTransactionTableCreateCompanionBuilder,
          $$CashTransactionTableUpdateCompanionBuilder,
          (
            CashTransactionData,
            BaseReferences<
              _$AppDatabase,
              $CashTransactionTable,
              CashTransactionData
            >,
          ),
          CashTransactionData,
          PrefetchHooks Function()
        > {
  $$CashTransactionTableTableManager(
    _$AppDatabase db,
    $CashTransactionTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CashTransactionTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CashTransactionTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CashTransactionTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> refNo = const Value.absent(),
                Value<String> direction = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String?> saleId = const Value.absent(),
                Value<String?> customerId = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String> createdBy = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CashTransactionCompanion(
                id: id,
                refNo: refNo,
                direction: direction,
                type: type,
                amount: amount,
                saleId: saleId,
                customerId: customerId,
                note: note,
                createdBy: createdBy,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String refNo,
                required String direction,
                required String type,
                required int amount,
                Value<String?> saleId = const Value.absent(),
                Value<String?> customerId = const Value.absent(),
                Value<String?> note = const Value.absent(),
                required String createdBy,
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CashTransactionCompanion.insert(
                id: id,
                refNo: refNo,
                direction: direction,
                type: type,
                amount: amount,
                saleId: saleId,
                customerId: customerId,
                note: note,
                createdBy: createdBy,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CashTransactionTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CashTransactionTable,
      CashTransactionData,
      $$CashTransactionTableFilterComposer,
      $$CashTransactionTableOrderingComposer,
      $$CashTransactionTableAnnotationComposer,
      $$CashTransactionTableCreateCompanionBuilder,
      $$CashTransactionTableUpdateCompanionBuilder,
      (
        CashTransactionData,
        BaseReferences<
          _$AppDatabase,
          $CashTransactionTable,
          CashTransactionData
        >,
      ),
      CashTransactionData,
      PrefetchHooks Function()
    >;
typedef $$CashCountTableCreateCompanionBuilder =
    CashCountCompanion Function({
      required String id,
      required String refNo,
      Value<DateTime> countDate,
      required int expectedCash,
      required int actualCash,
      required int difference,
      Value<String?> note,
      required String countedBy,
      Value<DateTime> countedAt,
      Value<int> rowid,
    });
typedef $$CashCountTableUpdateCompanionBuilder =
    CashCountCompanion Function({
      Value<String> id,
      Value<String> refNo,
      Value<DateTime> countDate,
      Value<int> expectedCash,
      Value<int> actualCash,
      Value<int> difference,
      Value<String?> note,
      Value<String> countedBy,
      Value<DateTime> countedAt,
      Value<int> rowid,
    });

class $$CashCountTableFilterComposer
    extends Composer<_$AppDatabase, $CashCountTable> {
  $$CashCountTableFilterComposer({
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

  ColumnFilters<String> get refNo => $composableBuilder(
    column: $table.refNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get countDate => $composableBuilder(
    column: $table.countDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expectedCash => $composableBuilder(
    column: $table.expectedCash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get actualCash => $composableBuilder(
    column: $table.actualCash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get difference => $composableBuilder(
    column: $table.difference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get countedBy => $composableBuilder(
    column: $table.countedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get countedAt => $composableBuilder(
    column: $table.countedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CashCountTableOrderingComposer
    extends Composer<_$AppDatabase, $CashCountTable> {
  $$CashCountTableOrderingComposer({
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

  ColumnOrderings<String> get refNo => $composableBuilder(
    column: $table.refNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get countDate => $composableBuilder(
    column: $table.countDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expectedCash => $composableBuilder(
    column: $table.expectedCash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get actualCash => $composableBuilder(
    column: $table.actualCash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get difference => $composableBuilder(
    column: $table.difference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get countedBy => $composableBuilder(
    column: $table.countedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get countedAt => $composableBuilder(
    column: $table.countedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CashCountTableAnnotationComposer
    extends Composer<_$AppDatabase, $CashCountTable> {
  $$CashCountTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get refNo =>
      $composableBuilder(column: $table.refNo, builder: (column) => column);

  GeneratedColumn<DateTime> get countDate =>
      $composableBuilder(column: $table.countDate, builder: (column) => column);

  GeneratedColumn<int> get expectedCash => $composableBuilder(
    column: $table.expectedCash,
    builder: (column) => column,
  );

  GeneratedColumn<int> get actualCash => $composableBuilder(
    column: $table.actualCash,
    builder: (column) => column,
  );

  GeneratedColumn<int> get difference => $composableBuilder(
    column: $table.difference,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get countedBy =>
      $composableBuilder(column: $table.countedBy, builder: (column) => column);

  GeneratedColumn<DateTime> get countedAt =>
      $composableBuilder(column: $table.countedAt, builder: (column) => column);
}

class $$CashCountTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CashCountTable,
          CashCountData,
          $$CashCountTableFilterComposer,
          $$CashCountTableOrderingComposer,
          $$CashCountTableAnnotationComposer,
          $$CashCountTableCreateCompanionBuilder,
          $$CashCountTableUpdateCompanionBuilder,
          (
            CashCountData,
            BaseReferences<_$AppDatabase, $CashCountTable, CashCountData>,
          ),
          CashCountData,
          PrefetchHooks Function()
        > {
  $$CashCountTableTableManager(_$AppDatabase db, $CashCountTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CashCountTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CashCountTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CashCountTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> refNo = const Value.absent(),
                Value<DateTime> countDate = const Value.absent(),
                Value<int> expectedCash = const Value.absent(),
                Value<int> actualCash = const Value.absent(),
                Value<int> difference = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String> countedBy = const Value.absent(),
                Value<DateTime> countedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CashCountCompanion(
                id: id,
                refNo: refNo,
                countDate: countDate,
                expectedCash: expectedCash,
                actualCash: actualCash,
                difference: difference,
                note: note,
                countedBy: countedBy,
                countedAt: countedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String refNo,
                Value<DateTime> countDate = const Value.absent(),
                required int expectedCash,
                required int actualCash,
                required int difference,
                Value<String?> note = const Value.absent(),
                required String countedBy,
                Value<DateTime> countedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CashCountCompanion.insert(
                id: id,
                refNo: refNo,
                countDate: countDate,
                expectedCash: expectedCash,
                actualCash: actualCash,
                difference: difference,
                note: note,
                countedBy: countedBy,
                countedAt: countedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CashCountTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CashCountTable,
      CashCountData,
      $$CashCountTableFilterComposer,
      $$CashCountTableOrderingComposer,
      $$CashCountTableAnnotationComposer,
      $$CashCountTableCreateCompanionBuilder,
      $$CashCountTableUpdateCompanionBuilder,
      (
        CashCountData,
        BaseReferences<_$AppDatabase, $CashCountTable, CashCountData>,
      ),
      CashCountData,
      PrefetchHooks Function()
    >;
typedef $$StockCountTableCreateCompanionBuilder =
    StockCountCompanion Function({
      required String id,
      required String refNo,
      Value<DateTime> countDate,
      required String countedBy,
      Value<String?> note,
      Value<DateTime?> appliedAt,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$StockCountTableUpdateCompanionBuilder =
    StockCountCompanion Function({
      Value<String> id,
      Value<String> refNo,
      Value<DateTime> countDate,
      Value<String> countedBy,
      Value<String?> note,
      Value<DateTime?> appliedAt,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$StockCountTableFilterComposer
    extends Composer<_$AppDatabase, $StockCountTable> {
  $$StockCountTableFilterComposer({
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

  ColumnFilters<String> get refNo => $composableBuilder(
    column: $table.refNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get countDate => $composableBuilder(
    column: $table.countDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get countedBy => $composableBuilder(
    column: $table.countedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get appliedAt => $composableBuilder(
    column: $table.appliedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StockCountTableOrderingComposer
    extends Composer<_$AppDatabase, $StockCountTable> {
  $$StockCountTableOrderingComposer({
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

  ColumnOrderings<String> get refNo => $composableBuilder(
    column: $table.refNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get countDate => $composableBuilder(
    column: $table.countDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get countedBy => $composableBuilder(
    column: $table.countedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get appliedAt => $composableBuilder(
    column: $table.appliedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StockCountTableAnnotationComposer
    extends Composer<_$AppDatabase, $StockCountTable> {
  $$StockCountTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get refNo =>
      $composableBuilder(column: $table.refNo, builder: (column) => column);

  GeneratedColumn<DateTime> get countDate =>
      $composableBuilder(column: $table.countDate, builder: (column) => column);

  GeneratedColumn<String> get countedBy =>
      $composableBuilder(column: $table.countedBy, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get appliedAt =>
      $composableBuilder(column: $table.appliedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$StockCountTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StockCountTable,
          StockCountData,
          $$StockCountTableFilterComposer,
          $$StockCountTableOrderingComposer,
          $$StockCountTableAnnotationComposer,
          $$StockCountTableCreateCompanionBuilder,
          $$StockCountTableUpdateCompanionBuilder,
          (
            StockCountData,
            BaseReferences<_$AppDatabase, $StockCountTable, StockCountData>,
          ),
          StockCountData,
          PrefetchHooks Function()
        > {
  $$StockCountTableTableManager(_$AppDatabase db, $StockCountTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StockCountTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StockCountTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StockCountTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> refNo = const Value.absent(),
                Value<DateTime> countDate = const Value.absent(),
                Value<String> countedBy = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime?> appliedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StockCountCompanion(
                id: id,
                refNo: refNo,
                countDate: countDate,
                countedBy: countedBy,
                note: note,
                appliedAt: appliedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String refNo,
                Value<DateTime> countDate = const Value.absent(),
                required String countedBy,
                Value<String?> note = const Value.absent(),
                Value<DateTime?> appliedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StockCountCompanion.insert(
                id: id,
                refNo: refNo,
                countDate: countDate,
                countedBy: countedBy,
                note: note,
                appliedAt: appliedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StockCountTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StockCountTable,
      StockCountData,
      $$StockCountTableFilterComposer,
      $$StockCountTableOrderingComposer,
      $$StockCountTableAnnotationComposer,
      $$StockCountTableCreateCompanionBuilder,
      $$StockCountTableUpdateCompanionBuilder,
      (
        StockCountData,
        BaseReferences<_$AppDatabase, $StockCountTable, StockCountData>,
      ),
      StockCountData,
      PrefetchHooks Function()
    >;
typedef $$StockCountItemTableCreateCompanionBuilder =
    StockCountItemCompanion Function({
      required String id,
      required String stockCountId,
      required String itemId,
      required double systemQtySnapshot,
      required double countedQty,
      required double difference,
      Value<int> rowid,
    });
typedef $$StockCountItemTableUpdateCompanionBuilder =
    StockCountItemCompanion Function({
      Value<String> id,
      Value<String> stockCountId,
      Value<String> itemId,
      Value<double> systemQtySnapshot,
      Value<double> countedQty,
      Value<double> difference,
      Value<int> rowid,
    });

class $$StockCountItemTableFilterComposer
    extends Composer<_$AppDatabase, $StockCountItemTable> {
  $$StockCountItemTableFilterComposer({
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

  ColumnFilters<String> get stockCountId => $composableBuilder(
    column: $table.stockCountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get systemQtySnapshot => $composableBuilder(
    column: $table.systemQtySnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get countedQty => $composableBuilder(
    column: $table.countedQty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get difference => $composableBuilder(
    column: $table.difference,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StockCountItemTableOrderingComposer
    extends Composer<_$AppDatabase, $StockCountItemTable> {
  $$StockCountItemTableOrderingComposer({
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

  ColumnOrderings<String> get stockCountId => $composableBuilder(
    column: $table.stockCountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get systemQtySnapshot => $composableBuilder(
    column: $table.systemQtySnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get countedQty => $composableBuilder(
    column: $table.countedQty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get difference => $composableBuilder(
    column: $table.difference,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StockCountItemTableAnnotationComposer
    extends Composer<_$AppDatabase, $StockCountItemTable> {
  $$StockCountItemTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get stockCountId => $composableBuilder(
    column: $table.stockCountId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<double> get systemQtySnapshot => $composableBuilder(
    column: $table.systemQtySnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<double> get countedQty => $composableBuilder(
    column: $table.countedQty,
    builder: (column) => column,
  );

  GeneratedColumn<double> get difference => $composableBuilder(
    column: $table.difference,
    builder: (column) => column,
  );
}

class $$StockCountItemTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StockCountItemTable,
          StockCountItemData,
          $$StockCountItemTableFilterComposer,
          $$StockCountItemTableOrderingComposer,
          $$StockCountItemTableAnnotationComposer,
          $$StockCountItemTableCreateCompanionBuilder,
          $$StockCountItemTableUpdateCompanionBuilder,
          (
            StockCountItemData,
            BaseReferences<
              _$AppDatabase,
              $StockCountItemTable,
              StockCountItemData
            >,
          ),
          StockCountItemData,
          PrefetchHooks Function()
        > {
  $$StockCountItemTableTableManager(
    _$AppDatabase db,
    $StockCountItemTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StockCountItemTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StockCountItemTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StockCountItemTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> stockCountId = const Value.absent(),
                Value<String> itemId = const Value.absent(),
                Value<double> systemQtySnapshot = const Value.absent(),
                Value<double> countedQty = const Value.absent(),
                Value<double> difference = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StockCountItemCompanion(
                id: id,
                stockCountId: stockCountId,
                itemId: itemId,
                systemQtySnapshot: systemQtySnapshot,
                countedQty: countedQty,
                difference: difference,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String stockCountId,
                required String itemId,
                required double systemQtySnapshot,
                required double countedQty,
                required double difference,
                Value<int> rowid = const Value.absent(),
              }) => StockCountItemCompanion.insert(
                id: id,
                stockCountId: stockCountId,
                itemId: itemId,
                systemQtySnapshot: systemQtySnapshot,
                countedQty: countedQty,
                difference: difference,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StockCountItemTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StockCountItemTable,
      StockCountItemData,
      $$StockCountItemTableFilterComposer,
      $$StockCountItemTableOrderingComposer,
      $$StockCountItemTableAnnotationComposer,
      $$StockCountItemTableCreateCompanionBuilder,
      $$StockCountItemTableUpdateCompanionBuilder,
      (
        StockCountItemData,
        BaseReferences<_$AppDatabase, $StockCountItemTable, StockCountItemData>,
      ),
      StockCountItemData,
      PrefetchHooks Function()
    >;
typedef $$SnapshotStampTableCreateCompanionBuilder =
    SnapshotStampCompanion Function({
      Value<int> id,
      Value<String?> storeName,
      Value<String?> deviceId,
      Value<String?> appVersion,
      Value<int?> schemaVersion,
      Value<String?> kind,
      Value<DateTime?> capturedAt,
      Value<String?> note,
    });
typedef $$SnapshotStampTableUpdateCompanionBuilder =
    SnapshotStampCompanion Function({
      Value<int> id,
      Value<String?> storeName,
      Value<String?> deviceId,
      Value<String?> appVersion,
      Value<int?> schemaVersion,
      Value<String?> kind,
      Value<DateTime?> capturedAt,
      Value<String?> note,
    });

class $$SnapshotStampTableFilterComposer
    extends Composer<_$AppDatabase, $SnapshotStampTable> {
  $$SnapshotStampTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get storeName => $composableBuilder(
    column: $table.storeName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get appVersion => $composableBuilder(
    column: $table.appVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get capturedAt => $composableBuilder(
    column: $table.capturedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SnapshotStampTableOrderingComposer
    extends Composer<_$AppDatabase, $SnapshotStampTable> {
  $$SnapshotStampTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storeName => $composableBuilder(
    column: $table.storeName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get appVersion => $composableBuilder(
    column: $table.appVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get capturedAt => $composableBuilder(
    column: $table.capturedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SnapshotStampTableAnnotationComposer
    extends Composer<_$AppDatabase, $SnapshotStampTable> {
  $$SnapshotStampTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get storeName =>
      $composableBuilder(column: $table.storeName, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get appVersion => $composableBuilder(
    column: $table.appVersion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<DateTime> get capturedAt => $composableBuilder(
    column: $table.capturedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);
}

class $$SnapshotStampTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SnapshotStampTable,
          SnapshotStampData,
          $$SnapshotStampTableFilterComposer,
          $$SnapshotStampTableOrderingComposer,
          $$SnapshotStampTableAnnotationComposer,
          $$SnapshotStampTableCreateCompanionBuilder,
          $$SnapshotStampTableUpdateCompanionBuilder,
          (
            SnapshotStampData,
            BaseReferences<
              _$AppDatabase,
              $SnapshotStampTable,
              SnapshotStampData
            >,
          ),
          SnapshotStampData,
          PrefetchHooks Function()
        > {
  $$SnapshotStampTableTableManager(_$AppDatabase db, $SnapshotStampTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SnapshotStampTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SnapshotStampTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SnapshotStampTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> storeName = const Value.absent(),
                Value<String?> deviceId = const Value.absent(),
                Value<String?> appVersion = const Value.absent(),
                Value<int?> schemaVersion = const Value.absent(),
                Value<String?> kind = const Value.absent(),
                Value<DateTime?> capturedAt = const Value.absent(),
                Value<String?> note = const Value.absent(),
              }) => SnapshotStampCompanion(
                id: id,
                storeName: storeName,
                deviceId: deviceId,
                appVersion: appVersion,
                schemaVersion: schemaVersion,
                kind: kind,
                capturedAt: capturedAt,
                note: note,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> storeName = const Value.absent(),
                Value<String?> deviceId = const Value.absent(),
                Value<String?> appVersion = const Value.absent(),
                Value<int?> schemaVersion = const Value.absent(),
                Value<String?> kind = const Value.absent(),
                Value<DateTime?> capturedAt = const Value.absent(),
                Value<String?> note = const Value.absent(),
              }) => SnapshotStampCompanion.insert(
                id: id,
                storeName: storeName,
                deviceId: deviceId,
                appVersion: appVersion,
                schemaVersion: schemaVersion,
                kind: kind,
                capturedAt: capturedAt,
                note: note,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SnapshotStampTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SnapshotStampTable,
      SnapshotStampData,
      $$SnapshotStampTableFilterComposer,
      $$SnapshotStampTableOrderingComposer,
      $$SnapshotStampTableAnnotationComposer,
      $$SnapshotStampTableCreateCompanionBuilder,
      $$SnapshotStampTableUpdateCompanionBuilder,
      (
        SnapshotStampData,
        BaseReferences<_$AppDatabase, $SnapshotStampTable, SnapshotStampData>,
      ),
      SnapshotStampData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$StoreTableTableManager get store =>
      $$StoreTableTableManager(_db, _db.store);
  $$UserTableTableManager get user => $$UserTableTableManager(_db, _db.user);
  $$ItemCategoryTableTableManager get itemCategory =>
      $$ItemCategoryTableTableManager(_db, _db.itemCategory);
  $$UnitTableTableManager get unit => $$UnitTableTableManager(_db, _db.unit);
  $$ItemTableTableManager get item => $$ItemTableTableManager(_db, _db.item);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$DeviceSequenceTableTableManager get deviceSequence =>
      $$DeviceSequenceTableTableManager(_db, _db.deviceSequence);
  $$SaleTableTableManager get sale => $$SaleTableTableManager(_db, _db.sale);
  $$SaleItemTableTableManager get saleItem =>
      $$SaleItemTableTableManager(_db, _db.saleItem);
  $$ReceivingTableTableManager get receiving =>
      $$ReceivingTableTableManager(_db, _db.receiving);
  $$ReceivingItemTableTableManager get receivingItem =>
      $$ReceivingItemTableTableManager(_db, _db.receivingItem);
  $$SupplierTableTableManager get supplier =>
      $$SupplierTableTableManager(_db, _db.supplier);
  $$CustomerTableTableManager get customer =>
      $$CustomerTableTableManager(_db, _db.customer);
  $$StockMovementTableTableManager get stockMovement =>
      $$StockMovementTableTableManager(_db, _db.stockMovement);
  $$StockAdjustmentTableTableManager get stockAdjustment =>
      $$StockAdjustmentTableTableManager(_db, _db.stockAdjustment);
  $$OutboxEventTableTableManager get outboxEvent =>
      $$OutboxEventTableTableManager(_db, _db.outboxEvent);
  $$StockBatchTableTableManager get stockBatch =>
      $$StockBatchTableTableManager(_db, _db.stockBatch);
  $$SaleItemBatchTableTableManager get saleItemBatch =>
      $$SaleItemBatchTableTableManager(_db, _db.saleItemBatch);
  $$CashTransactionTableTableManager get cashTransaction =>
      $$CashTransactionTableTableManager(_db, _db.cashTransaction);
  $$CashCountTableTableManager get cashCount =>
      $$CashCountTableTableManager(_db, _db.cashCount);
  $$StockCountTableTableManager get stockCount =>
      $$StockCountTableTableManager(_db, _db.stockCount);
  $$StockCountItemTableTableManager get stockCountItem =>
      $$StockCountItemTableTableManager(_db, _db.stockCountItem);
  $$SnapshotStampTableTableManager get snapshotStamp =>
      $$SnapshotStampTableTableManager(_db, _db.snapshotStamp);
}
