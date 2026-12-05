// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'together_foundation_database.dart';

// ignore_for_file: type=lint
class $StorageMetadataTable extends StorageMetadata
    with TableInfo<$StorageMetadataTable, StorageMetadataRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StorageMetadataTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _singletonMeta = const VerificationMeta(
    'singleton',
  );
  @override
  late final GeneratedColumn<int> singleton = GeneratedColumn<int>(
    'singleton',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _formatVersionMeta = const VerificationMeta(
    'formatVersion',
  );
  @override
  late final GeneratedColumn<int> formatVersion = GeneratedColumn<int>(
    'format_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [singleton, formatVersion];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'storage_metadata';
  @override
  VerificationContext validateIntegrity(
    Insertable<StorageMetadataRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('singleton')) {
      context.handle(
        _singletonMeta,
        singleton.isAcceptableOrUnknown(data['singleton']!, _singletonMeta),
      );
    }
    if (data.containsKey('format_version')) {
      context.handle(
        _formatVersionMeta,
        formatVersion.isAcceptableOrUnknown(
          data['format_version']!,
          _formatVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_formatVersionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {singleton};
  @override
  StorageMetadataRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StorageMetadataRow(
      singleton: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}singleton'],
      )!,
      formatVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}format_version'],
      )!,
    );
  }

  @override
  $StorageMetadataTable createAlias(String alias) {
    return $StorageMetadataTable(attachedDatabase, alias);
  }
}

class StorageMetadataRow extends DataClass
    implements Insertable<StorageMetadataRow> {
  final int singleton;
  final int formatVersion;
  const StorageMetadataRow({
    required this.singleton,
    required this.formatVersion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['singleton'] = Variable<int>(singleton);
    map['format_version'] = Variable<int>(formatVersion);
    return map;
  }

  StorageMetadataCompanion toCompanion(bool nullToAbsent) {
    return StorageMetadataCompanion(
      singleton: Value(singleton),
      formatVersion: Value(formatVersion),
    );
  }

  factory StorageMetadataRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StorageMetadataRow(
      singleton: serializer.fromJson<int>(json['singleton']),
      formatVersion: serializer.fromJson<int>(json['formatVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'singleton': serializer.toJson<int>(singleton),
      'formatVersion': serializer.toJson<int>(formatVersion),
    };
  }

  StorageMetadataRow copyWith({int? singleton, int? formatVersion}) =>
      StorageMetadataRow(
        singleton: singleton ?? this.singleton,
        formatVersion: formatVersion ?? this.formatVersion,
      );
  StorageMetadataRow copyWithCompanion(StorageMetadataCompanion data) {
    return StorageMetadataRow(
      singleton: data.singleton.present ? data.singleton.value : this.singleton,
      formatVersion: data.formatVersion.present
          ? data.formatVersion.value
          : this.formatVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StorageMetadataRow(')
          ..write('singleton: $singleton, ')
          ..write('formatVersion: $formatVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(singleton, formatVersion);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StorageMetadataRow &&
          other.singleton == this.singleton &&
          other.formatVersion == this.formatVersion);
}

class StorageMetadataCompanion extends UpdateCompanion<StorageMetadataRow> {
  final Value<int> singleton;
  final Value<int> formatVersion;
  const StorageMetadataCompanion({
    this.singleton = const Value.absent(),
    this.formatVersion = const Value.absent(),
  });
  StorageMetadataCompanion.insert({
    this.singleton = const Value.absent(),
    required int formatVersion,
  }) : formatVersion = Value(formatVersion);
  static Insertable<StorageMetadataRow> custom({
    Expression<int>? singleton,
    Expression<int>? formatVersion,
  }) {
    return RawValuesInsertable({
      if (singleton != null) 'singleton': singleton,
      if (formatVersion != null) 'format_version': formatVersion,
    });
  }

  StorageMetadataCompanion copyWith({
    Value<int>? singleton,
    Value<int>? formatVersion,
  }) {
    return StorageMetadataCompanion(
      singleton: singleton ?? this.singleton,
      formatVersion: formatVersion ?? this.formatVersion,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (singleton.present) {
      map['singleton'] = Variable<int>(singleton.value);
    }
    if (formatVersion.present) {
      map['format_version'] = Variable<int>(formatVersion.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StorageMetadataCompanion(')
          ..write('singleton: $singleton, ')
          ..write('formatVersion: $formatVersion')
          ..write(')'))
        .toString();
  }
}

class $ActivityDefinitionsTable extends ActivityDefinitions
    with TableInfo<$ActivityDefinitionsTable, ActivityDefinitionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ActivityDefinitionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _categoryCodeMeta = const VerificationMeta(
    'categoryCode',
  );
  @override
  late final GeneratedColumn<String> categoryCode = GeneratedColumn<String>(
    'category_code',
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
  static const VerificationMeta _estimatedDurationMinutesMeta =
      const VerificationMeta('estimatedDurationMinutes');
  @override
  late final GeneratedColumn<int> estimatedDurationMinutes =
      GeneratedColumn<int>(
        'estimated_duration_minutes',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _personalNotesMeta = const VerificationMeta(
    'personalNotes',
  );
  @override
  late final GeneratedColumn<String> personalNotes = GeneratedColumn<String>(
    'personal_notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _requiresPreparationMeta =
      const VerificationMeta('requiresPreparation');
  @override
  late final GeneratedColumn<bool> requiresPreparation = GeneratedColumn<bool>(
    'requires_preparation',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("requires_preparation" IN (0, 1))',
    ),
  );
  static const VerificationMeta _preparationNotesMeta = const VerificationMeta(
    'preparationNotes',
  );
  @override
  late final GeneratedColumn<String> preparationNotes = GeneratedColumn<String>(
    'preparation_notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _planningAvailableMeta = const VerificationMeta(
    'planningAvailable',
  );
  @override
  late final GeneratedColumn<bool> planningAvailable = GeneratedColumn<bool>(
    'planning_available',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("planning_available" IN (0, 1))',
    ),
  );
  static const VerificationMeta _createdAtMicrosMeta = const VerificationMeta(
    'createdAtMicros',
  );
  @override
  late final GeneratedColumn<int> createdAtMicros = GeneratedColumn<int>(
    'created_at_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modifiedAtMicrosMeta = const VerificationMeta(
    'modifiedAtMicros',
  );
  @override
  late final GeneratedColumn<int> modifiedAtMicros = GeneratedColumn<int>(
    'modified_at_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    categoryCode,
    description,
    estimatedDurationMinutes,
    personalNotes,
    requiresPreparation,
    preparationNotes,
    planningAvailable,
    createdAtMicros,
    modifiedAtMicros,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'activity_definitions';
  @override
  VerificationContext validateIntegrity(
    Insertable<ActivityDefinitionRow> instance, {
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
    if (data.containsKey('category_code')) {
      context.handle(
        _categoryCodeMeta,
        categoryCode.isAcceptableOrUnknown(
          data['category_code']!,
          _categoryCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_categoryCodeMeta);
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
    if (data.containsKey('estimated_duration_minutes')) {
      context.handle(
        _estimatedDurationMinutesMeta,
        estimatedDurationMinutes.isAcceptableOrUnknown(
          data['estimated_duration_minutes']!,
          _estimatedDurationMinutesMeta,
        ),
      );
    }
    if (data.containsKey('personal_notes')) {
      context.handle(
        _personalNotesMeta,
        personalNotes.isAcceptableOrUnknown(
          data['personal_notes']!,
          _personalNotesMeta,
        ),
      );
    }
    if (data.containsKey('requires_preparation')) {
      context.handle(
        _requiresPreparationMeta,
        requiresPreparation.isAcceptableOrUnknown(
          data['requires_preparation']!,
          _requiresPreparationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_requiresPreparationMeta);
    }
    if (data.containsKey('preparation_notes')) {
      context.handle(
        _preparationNotesMeta,
        preparationNotes.isAcceptableOrUnknown(
          data['preparation_notes']!,
          _preparationNotesMeta,
        ),
      );
    }
    if (data.containsKey('planning_available')) {
      context.handle(
        _planningAvailableMeta,
        planningAvailable.isAcceptableOrUnknown(
          data['planning_available']!,
          _planningAvailableMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_planningAvailableMeta);
    }
    if (data.containsKey('created_at_micros')) {
      context.handle(
        _createdAtMicrosMeta,
        createdAtMicros.isAcceptableOrUnknown(
          data['created_at_micros']!,
          _createdAtMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMicrosMeta);
    }
    if (data.containsKey('modified_at_micros')) {
      context.handle(
        _modifiedAtMicrosMeta,
        modifiedAtMicros.isAcceptableOrUnknown(
          data['modified_at_micros']!,
          _modifiedAtMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_modifiedAtMicrosMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ActivityDefinitionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ActivityDefinitionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      categoryCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_code'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      estimatedDurationMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}estimated_duration_minutes'],
      ),
      personalNotes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}personal_notes'],
      ),
      requiresPreparation: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}requires_preparation'],
      )!,
      preparationNotes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preparation_notes'],
      ),
      planningAvailable: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}planning_available'],
      )!,
      createdAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_micros'],
      )!,
      modifiedAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}modified_at_micros'],
      )!,
    );
  }

  @override
  $ActivityDefinitionsTable createAlias(String alias) {
    return $ActivityDefinitionsTable(attachedDatabase, alias);
  }
}

class ActivityDefinitionRow extends DataClass
    implements Insertable<ActivityDefinitionRow> {
  final String id;
  final String name;
  final String categoryCode;
  final String? description;
  final int? estimatedDurationMinutes;
  final String? personalNotes;
  final bool requiresPreparation;
  final String? preparationNotes;
  final bool planningAvailable;
  final int createdAtMicros;
  final int modifiedAtMicros;
  const ActivityDefinitionRow({
    required this.id,
    required this.name,
    required this.categoryCode,
    this.description,
    this.estimatedDurationMinutes,
    this.personalNotes,
    required this.requiresPreparation,
    this.preparationNotes,
    required this.planningAvailable,
    required this.createdAtMicros,
    required this.modifiedAtMicros,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['category_code'] = Variable<String>(categoryCode);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || estimatedDurationMinutes != null) {
      map['estimated_duration_minutes'] = Variable<int>(
        estimatedDurationMinutes,
      );
    }
    if (!nullToAbsent || personalNotes != null) {
      map['personal_notes'] = Variable<String>(personalNotes);
    }
    map['requires_preparation'] = Variable<bool>(requiresPreparation);
    if (!nullToAbsent || preparationNotes != null) {
      map['preparation_notes'] = Variable<String>(preparationNotes);
    }
    map['planning_available'] = Variable<bool>(planningAvailable);
    map['created_at_micros'] = Variable<int>(createdAtMicros);
    map['modified_at_micros'] = Variable<int>(modifiedAtMicros);
    return map;
  }

  ActivityDefinitionsCompanion toCompanion(bool nullToAbsent) {
    return ActivityDefinitionsCompanion(
      id: Value(id),
      name: Value(name),
      categoryCode: Value(categoryCode),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      estimatedDurationMinutes: estimatedDurationMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(estimatedDurationMinutes),
      personalNotes: personalNotes == null && nullToAbsent
          ? const Value.absent()
          : Value(personalNotes),
      requiresPreparation: Value(requiresPreparation),
      preparationNotes: preparationNotes == null && nullToAbsent
          ? const Value.absent()
          : Value(preparationNotes),
      planningAvailable: Value(planningAvailable),
      createdAtMicros: Value(createdAtMicros),
      modifiedAtMicros: Value(modifiedAtMicros),
    );
  }

  factory ActivityDefinitionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ActivityDefinitionRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      categoryCode: serializer.fromJson<String>(json['categoryCode']),
      description: serializer.fromJson<String?>(json['description']),
      estimatedDurationMinutes: serializer.fromJson<int?>(
        json['estimatedDurationMinutes'],
      ),
      personalNotes: serializer.fromJson<String?>(json['personalNotes']),
      requiresPreparation: serializer.fromJson<bool>(
        json['requiresPreparation'],
      ),
      preparationNotes: serializer.fromJson<String?>(json['preparationNotes']),
      planningAvailable: serializer.fromJson<bool>(json['planningAvailable']),
      createdAtMicros: serializer.fromJson<int>(json['createdAtMicros']),
      modifiedAtMicros: serializer.fromJson<int>(json['modifiedAtMicros']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'categoryCode': serializer.toJson<String>(categoryCode),
      'description': serializer.toJson<String?>(description),
      'estimatedDurationMinutes': serializer.toJson<int?>(
        estimatedDurationMinutes,
      ),
      'personalNotes': serializer.toJson<String?>(personalNotes),
      'requiresPreparation': serializer.toJson<bool>(requiresPreparation),
      'preparationNotes': serializer.toJson<String?>(preparationNotes),
      'planningAvailable': serializer.toJson<bool>(planningAvailable),
      'createdAtMicros': serializer.toJson<int>(createdAtMicros),
      'modifiedAtMicros': serializer.toJson<int>(modifiedAtMicros),
    };
  }

  ActivityDefinitionRow copyWith({
    String? id,
    String? name,
    String? categoryCode,
    Value<String?> description = const Value.absent(),
    Value<int?> estimatedDurationMinutes = const Value.absent(),
    Value<String?> personalNotes = const Value.absent(),
    bool? requiresPreparation,
    Value<String?> preparationNotes = const Value.absent(),
    bool? planningAvailable,
    int? createdAtMicros,
    int? modifiedAtMicros,
  }) => ActivityDefinitionRow(
    id: id ?? this.id,
    name: name ?? this.name,
    categoryCode: categoryCode ?? this.categoryCode,
    description: description.present ? description.value : this.description,
    estimatedDurationMinutes: estimatedDurationMinutes.present
        ? estimatedDurationMinutes.value
        : this.estimatedDurationMinutes,
    personalNotes: personalNotes.present
        ? personalNotes.value
        : this.personalNotes,
    requiresPreparation: requiresPreparation ?? this.requiresPreparation,
    preparationNotes: preparationNotes.present
        ? preparationNotes.value
        : this.preparationNotes,
    planningAvailable: planningAvailable ?? this.planningAvailable,
    createdAtMicros: createdAtMicros ?? this.createdAtMicros,
    modifiedAtMicros: modifiedAtMicros ?? this.modifiedAtMicros,
  );
  ActivityDefinitionRow copyWithCompanion(ActivityDefinitionsCompanion data) {
    return ActivityDefinitionRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      categoryCode: data.categoryCode.present
          ? data.categoryCode.value
          : this.categoryCode,
      description: data.description.present
          ? data.description.value
          : this.description,
      estimatedDurationMinutes: data.estimatedDurationMinutes.present
          ? data.estimatedDurationMinutes.value
          : this.estimatedDurationMinutes,
      personalNotes: data.personalNotes.present
          ? data.personalNotes.value
          : this.personalNotes,
      requiresPreparation: data.requiresPreparation.present
          ? data.requiresPreparation.value
          : this.requiresPreparation,
      preparationNotes: data.preparationNotes.present
          ? data.preparationNotes.value
          : this.preparationNotes,
      planningAvailable: data.planningAvailable.present
          ? data.planningAvailable.value
          : this.planningAvailable,
      createdAtMicros: data.createdAtMicros.present
          ? data.createdAtMicros.value
          : this.createdAtMicros,
      modifiedAtMicros: data.modifiedAtMicros.present
          ? data.modifiedAtMicros.value
          : this.modifiedAtMicros,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ActivityDefinitionRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('categoryCode: $categoryCode, ')
          ..write('description: $description, ')
          ..write('estimatedDurationMinutes: $estimatedDurationMinutes, ')
          ..write('personalNotes: $personalNotes, ')
          ..write('requiresPreparation: $requiresPreparation, ')
          ..write('preparationNotes: $preparationNotes, ')
          ..write('planningAvailable: $planningAvailable, ')
          ..write('createdAtMicros: $createdAtMicros, ')
          ..write('modifiedAtMicros: $modifiedAtMicros')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    categoryCode,
    description,
    estimatedDurationMinutes,
    personalNotes,
    requiresPreparation,
    preparationNotes,
    planningAvailable,
    createdAtMicros,
    modifiedAtMicros,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ActivityDefinitionRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.categoryCode == this.categoryCode &&
          other.description == this.description &&
          other.estimatedDurationMinutes == this.estimatedDurationMinutes &&
          other.personalNotes == this.personalNotes &&
          other.requiresPreparation == this.requiresPreparation &&
          other.preparationNotes == this.preparationNotes &&
          other.planningAvailable == this.planningAvailable &&
          other.createdAtMicros == this.createdAtMicros &&
          other.modifiedAtMicros == this.modifiedAtMicros);
}

class ActivityDefinitionsCompanion
    extends UpdateCompanion<ActivityDefinitionRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> categoryCode;
  final Value<String?> description;
  final Value<int?> estimatedDurationMinutes;
  final Value<String?> personalNotes;
  final Value<bool> requiresPreparation;
  final Value<String?> preparationNotes;
  final Value<bool> planningAvailable;
  final Value<int> createdAtMicros;
  final Value<int> modifiedAtMicros;
  final Value<int> rowid;
  const ActivityDefinitionsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.categoryCode = const Value.absent(),
    this.description = const Value.absent(),
    this.estimatedDurationMinutes = const Value.absent(),
    this.personalNotes = const Value.absent(),
    this.requiresPreparation = const Value.absent(),
    this.preparationNotes = const Value.absent(),
    this.planningAvailable = const Value.absent(),
    this.createdAtMicros = const Value.absent(),
    this.modifiedAtMicros = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ActivityDefinitionsCompanion.insert({
    required String id,
    required String name,
    required String categoryCode,
    this.description = const Value.absent(),
    this.estimatedDurationMinutes = const Value.absent(),
    this.personalNotes = const Value.absent(),
    required bool requiresPreparation,
    this.preparationNotes = const Value.absent(),
    required bool planningAvailable,
    required int createdAtMicros,
    required int modifiedAtMicros,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       categoryCode = Value(categoryCode),
       requiresPreparation = Value(requiresPreparation),
       planningAvailable = Value(planningAvailable),
       createdAtMicros = Value(createdAtMicros),
       modifiedAtMicros = Value(modifiedAtMicros);
  static Insertable<ActivityDefinitionRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? categoryCode,
    Expression<String>? description,
    Expression<int>? estimatedDurationMinutes,
    Expression<String>? personalNotes,
    Expression<bool>? requiresPreparation,
    Expression<String>? preparationNotes,
    Expression<bool>? planningAvailable,
    Expression<int>? createdAtMicros,
    Expression<int>? modifiedAtMicros,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (categoryCode != null) 'category_code': categoryCode,
      if (description != null) 'description': description,
      if (estimatedDurationMinutes != null)
        'estimated_duration_minutes': estimatedDurationMinutes,
      if (personalNotes != null) 'personal_notes': personalNotes,
      if (requiresPreparation != null)
        'requires_preparation': requiresPreparation,
      if (preparationNotes != null) 'preparation_notes': preparationNotes,
      if (planningAvailable != null) 'planning_available': planningAvailable,
      if (createdAtMicros != null) 'created_at_micros': createdAtMicros,
      if (modifiedAtMicros != null) 'modified_at_micros': modifiedAtMicros,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ActivityDefinitionsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? categoryCode,
    Value<String?>? description,
    Value<int?>? estimatedDurationMinutes,
    Value<String?>? personalNotes,
    Value<bool>? requiresPreparation,
    Value<String?>? preparationNotes,
    Value<bool>? planningAvailable,
    Value<int>? createdAtMicros,
    Value<int>? modifiedAtMicros,
    Value<int>? rowid,
  }) {
    return ActivityDefinitionsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      categoryCode: categoryCode ?? this.categoryCode,
      description: description ?? this.description,
      estimatedDurationMinutes:
          estimatedDurationMinutes ?? this.estimatedDurationMinutes,
      personalNotes: personalNotes ?? this.personalNotes,
      requiresPreparation: requiresPreparation ?? this.requiresPreparation,
      preparationNotes: preparationNotes ?? this.preparationNotes,
      planningAvailable: planningAvailable ?? this.planningAvailable,
      createdAtMicros: createdAtMicros ?? this.createdAtMicros,
      modifiedAtMicros: modifiedAtMicros ?? this.modifiedAtMicros,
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
    if (categoryCode.present) {
      map['category_code'] = Variable<String>(categoryCode.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (estimatedDurationMinutes.present) {
      map['estimated_duration_minutes'] = Variable<int>(
        estimatedDurationMinutes.value,
      );
    }
    if (personalNotes.present) {
      map['personal_notes'] = Variable<String>(personalNotes.value);
    }
    if (requiresPreparation.present) {
      map['requires_preparation'] = Variable<bool>(requiresPreparation.value);
    }
    if (preparationNotes.present) {
      map['preparation_notes'] = Variable<String>(preparationNotes.value);
    }
    if (planningAvailable.present) {
      map['planning_available'] = Variable<bool>(planningAvailable.value);
    }
    if (createdAtMicros.present) {
      map['created_at_micros'] = Variable<int>(createdAtMicros.value);
    }
    if (modifiedAtMicros.present) {
      map['modified_at_micros'] = Variable<int>(modifiedAtMicros.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ActivityDefinitionsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('categoryCode: $categoryCode, ')
          ..write('description: $description, ')
          ..write('estimatedDurationMinutes: $estimatedDurationMinutes, ')
          ..write('personalNotes: $personalNotes, ')
          ..write('requiresPreparation: $requiresPreparation, ')
          ..write('preparationNotes: $preparationNotes, ')
          ..write('planningAvailable: $planningAvailable, ')
          ..write('createdAtMicros: $createdAtMicros, ')
          ..write('modifiedAtMicros: $modifiedAtMicros, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ActivityContextsTable extends ActivityContexts
    with TableInfo<$ActivityContextsTable, ActivityContextRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ActivityContextsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _activityIdMeta = const VerificationMeta(
    'activityId',
  );
  @override
  late final GeneratedColumn<String> activityId = GeneratedColumn<String>(
    'activity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES activity_definitions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _contextCodeMeta = const VerificationMeta(
    'contextCode',
  );
  @override
  late final GeneratedColumn<String> contextCode = GeneratedColumn<String>(
    'context_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [activityId, contextCode];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'activity_contexts';
  @override
  VerificationContext validateIntegrity(
    Insertable<ActivityContextRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('activity_id')) {
      context.handle(
        _activityIdMeta,
        activityId.isAcceptableOrUnknown(data['activity_id']!, _activityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_activityIdMeta);
    }
    if (data.containsKey('context_code')) {
      context.handle(
        _contextCodeMeta,
        contextCode.isAcceptableOrUnknown(
          data['context_code']!,
          _contextCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contextCodeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {activityId, contextCode};
  @override
  ActivityContextRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ActivityContextRow(
      activityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity_id'],
      )!,
      contextCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}context_code'],
      )!,
    );
  }

  @override
  $ActivityContextsTable createAlias(String alias) {
    return $ActivityContextsTable(attachedDatabase, alias);
  }
}

class ActivityContextRow extends DataClass
    implements Insertable<ActivityContextRow> {
  final String activityId;
  final String contextCode;
  const ActivityContextRow({
    required this.activityId,
    required this.contextCode,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['activity_id'] = Variable<String>(activityId);
    map['context_code'] = Variable<String>(contextCode);
    return map;
  }

  ActivityContextsCompanion toCompanion(bool nullToAbsent) {
    return ActivityContextsCompanion(
      activityId: Value(activityId),
      contextCode: Value(contextCode),
    );
  }

  factory ActivityContextRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ActivityContextRow(
      activityId: serializer.fromJson<String>(json['activityId']),
      contextCode: serializer.fromJson<String>(json['contextCode']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'activityId': serializer.toJson<String>(activityId),
      'contextCode': serializer.toJson<String>(contextCode),
    };
  }

  ActivityContextRow copyWith({String? activityId, String? contextCode}) =>
      ActivityContextRow(
        activityId: activityId ?? this.activityId,
        contextCode: contextCode ?? this.contextCode,
      );
  ActivityContextRow copyWithCompanion(ActivityContextsCompanion data) {
    return ActivityContextRow(
      activityId: data.activityId.present
          ? data.activityId.value
          : this.activityId,
      contextCode: data.contextCode.present
          ? data.contextCode.value
          : this.contextCode,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ActivityContextRow(')
          ..write('activityId: $activityId, ')
          ..write('contextCode: $contextCode')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(activityId, contextCode);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ActivityContextRow &&
          other.activityId == this.activityId &&
          other.contextCode == this.contextCode);
}

class ActivityContextsCompanion extends UpdateCompanion<ActivityContextRow> {
  final Value<String> activityId;
  final Value<String> contextCode;
  final Value<int> rowid;
  const ActivityContextsCompanion({
    this.activityId = const Value.absent(),
    this.contextCode = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ActivityContextsCompanion.insert({
    required String activityId,
    required String contextCode,
    this.rowid = const Value.absent(),
  }) : activityId = Value(activityId),
       contextCode = Value(contextCode);
  static Insertable<ActivityContextRow> custom({
    Expression<String>? activityId,
    Expression<String>? contextCode,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (activityId != null) 'activity_id': activityId,
      if (contextCode != null) 'context_code': contextCode,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ActivityContextsCompanion copyWith({
    Value<String>? activityId,
    Value<String>? contextCode,
    Value<int>? rowid,
  }) {
    return ActivityContextsCompanion(
      activityId: activityId ?? this.activityId,
      contextCode: contextCode ?? this.contextCode,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (activityId.present) {
      map['activity_id'] = Variable<String>(activityId.value);
    }
    if (contextCode.present) {
      map['context_code'] = Variable<String>(contextCode.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ActivityContextsCompanion(')
          ..write('activityId: $activityId, ')
          ..write('contextCode: $contextCode, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecordedActionsTable extends RecordedActions
    with TableInfo<$RecordedActionsTable, RecordedActionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecordedActionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _occurredAtMicrosMeta = const VerificationMeta(
    'occurredAtMicros',
  );
  @override
  late final GeneratedColumn<int> occurredAtMicros = GeneratedColumn<int>(
    'occurred_at_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originalLocalDateMeta = const VerificationMeta(
    'originalLocalDate',
  );
  @override
  late final GeneratedColumn<String> originalLocalDate =
      GeneratedColumn<String>(
        'original_local_date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _timeZoneIdMeta = const VerificationMeta(
    'timeZoneId',
  );
  @override
  late final GeneratedColumn<String> timeZoneId = GeneratedColumn<String>(
    'time_zone_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryCodeMeta = const VerificationMeta(
    'categoryCode',
  );
  @override
  late final GeneratedColumn<String> categoryCode = GeneratedColumn<String>(
    'category_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originCodeMeta = const VerificationMeta(
    'originCode',
  );
  @override
  late final GeneratedColumn<String> originCode = GeneratedColumn<String>(
    'origin_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actionNotesMeta = const VerificationMeta(
    'actionNotes',
  );
  @override
  late final GeneratedColumn<String> actionNotes = GeneratedColumn<String>(
    'action_notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activityDefinitionIdMeta =
      const VerificationMeta('activityDefinitionId');
  @override
  late final GeneratedColumn<String> activityDefinitionId =
      GeneratedColumn<String>(
        'activity_definition_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _planStepIdMeta = const VerificationMeta(
    'planStepId',
  );
  @override
  late final GeneratedColumn<String> planStepId = GeneratedColumn<String>(
    'plan_step_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reminderOccurrenceIdMeta =
      const VerificationMeta('reminderOccurrenceId');
  @override
  late final GeneratedColumn<String> reminderOccurrenceId =
      GeneratedColumn<String>(
        'reminder_occurrence_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _correctionOfIdMeta = const VerificationMeta(
    'correctionOfId',
  );
  @override
  late final GeneratedColumn<String> correctionOfId = GeneratedColumn<String>(
    'correction_of_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES recorded_actions (id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    occurredAtMicros,
    originalLocalDate,
    timeZoneId,
    categoryCode,
    originCode,
    actionNotes,
    activityDefinitionId,
    planStepId,
    reminderOccurrenceId,
    correctionOfId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recorded_actions';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecordedActionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('occurred_at_micros')) {
      context.handle(
        _occurredAtMicrosMeta,
        occurredAtMicros.isAcceptableOrUnknown(
          data['occurred_at_micros']!,
          _occurredAtMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMicrosMeta);
    }
    if (data.containsKey('original_local_date')) {
      context.handle(
        _originalLocalDateMeta,
        originalLocalDate.isAcceptableOrUnknown(
          data['original_local_date']!,
          _originalLocalDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originalLocalDateMeta);
    }
    if (data.containsKey('time_zone_id')) {
      context.handle(
        _timeZoneIdMeta,
        timeZoneId.isAcceptableOrUnknown(
          data['time_zone_id']!,
          _timeZoneIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_timeZoneIdMeta);
    }
    if (data.containsKey('category_code')) {
      context.handle(
        _categoryCodeMeta,
        categoryCode.isAcceptableOrUnknown(
          data['category_code']!,
          _categoryCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_categoryCodeMeta);
    }
    if (data.containsKey('origin_code')) {
      context.handle(
        _originCodeMeta,
        originCode.isAcceptableOrUnknown(data['origin_code']!, _originCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_originCodeMeta);
    }
    if (data.containsKey('action_notes')) {
      context.handle(
        _actionNotesMeta,
        actionNotes.isAcceptableOrUnknown(
          data['action_notes']!,
          _actionNotesMeta,
        ),
      );
    }
    if (data.containsKey('activity_definition_id')) {
      context.handle(
        _activityDefinitionIdMeta,
        activityDefinitionId.isAcceptableOrUnknown(
          data['activity_definition_id']!,
          _activityDefinitionIdMeta,
        ),
      );
    }
    if (data.containsKey('plan_step_id')) {
      context.handle(
        _planStepIdMeta,
        planStepId.isAcceptableOrUnknown(
          data['plan_step_id']!,
          _planStepIdMeta,
        ),
      );
    }
    if (data.containsKey('reminder_occurrence_id')) {
      context.handle(
        _reminderOccurrenceIdMeta,
        reminderOccurrenceId.isAcceptableOrUnknown(
          data['reminder_occurrence_id']!,
          _reminderOccurrenceIdMeta,
        ),
      );
    }
    if (data.containsKey('correction_of_id')) {
      context.handle(
        _correctionOfIdMeta,
        correctionOfId.isAcceptableOrUnknown(
          data['correction_of_id']!,
          _correctionOfIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {correctionOfId},
  ];
  @override
  RecordedActionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecordedActionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      occurredAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}occurred_at_micros'],
      )!,
      originalLocalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_local_date'],
      )!,
      timeZoneId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_zone_id'],
      )!,
      categoryCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_code'],
      )!,
      originCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin_code'],
      )!,
      actionNotes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action_notes'],
      ),
      activityDefinitionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity_definition_id'],
      ),
      planStepId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_step_id'],
      ),
      reminderOccurrenceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reminder_occurrence_id'],
      ),
      correctionOfId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}correction_of_id'],
      ),
    );
  }

  @override
  $RecordedActionsTable createAlias(String alias) {
    return $RecordedActionsTable(attachedDatabase, alias);
  }
}

class RecordedActionRow extends DataClass
    implements Insertable<RecordedActionRow> {
  final String id;
  final int occurredAtMicros;
  final String originalLocalDate;
  final String timeZoneId;
  final String categoryCode;
  final String originCode;
  final String? actionNotes;

  /// Historical references intentionally have no FK to definitions, plans or
  /// reminders; those aggregates may be removed independently of this record.
  final String? activityDefinitionId;
  final String? planStepId;
  final String? reminderOccurrenceId;
  final String? correctionOfId;
  const RecordedActionRow({
    required this.id,
    required this.occurredAtMicros,
    required this.originalLocalDate,
    required this.timeZoneId,
    required this.categoryCode,
    required this.originCode,
    this.actionNotes,
    this.activityDefinitionId,
    this.planStepId,
    this.reminderOccurrenceId,
    this.correctionOfId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['occurred_at_micros'] = Variable<int>(occurredAtMicros);
    map['original_local_date'] = Variable<String>(originalLocalDate);
    map['time_zone_id'] = Variable<String>(timeZoneId);
    map['category_code'] = Variable<String>(categoryCode);
    map['origin_code'] = Variable<String>(originCode);
    if (!nullToAbsent || actionNotes != null) {
      map['action_notes'] = Variable<String>(actionNotes);
    }
    if (!nullToAbsent || activityDefinitionId != null) {
      map['activity_definition_id'] = Variable<String>(activityDefinitionId);
    }
    if (!nullToAbsent || planStepId != null) {
      map['plan_step_id'] = Variable<String>(planStepId);
    }
    if (!nullToAbsent || reminderOccurrenceId != null) {
      map['reminder_occurrence_id'] = Variable<String>(reminderOccurrenceId);
    }
    if (!nullToAbsent || correctionOfId != null) {
      map['correction_of_id'] = Variable<String>(correctionOfId);
    }
    return map;
  }

  RecordedActionsCompanion toCompanion(bool nullToAbsent) {
    return RecordedActionsCompanion(
      id: Value(id),
      occurredAtMicros: Value(occurredAtMicros),
      originalLocalDate: Value(originalLocalDate),
      timeZoneId: Value(timeZoneId),
      categoryCode: Value(categoryCode),
      originCode: Value(originCode),
      actionNotes: actionNotes == null && nullToAbsent
          ? const Value.absent()
          : Value(actionNotes),
      activityDefinitionId: activityDefinitionId == null && nullToAbsent
          ? const Value.absent()
          : Value(activityDefinitionId),
      planStepId: planStepId == null && nullToAbsent
          ? const Value.absent()
          : Value(planStepId),
      reminderOccurrenceId: reminderOccurrenceId == null && nullToAbsent
          ? const Value.absent()
          : Value(reminderOccurrenceId),
      correctionOfId: correctionOfId == null && nullToAbsent
          ? const Value.absent()
          : Value(correctionOfId),
    );
  }

  factory RecordedActionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecordedActionRow(
      id: serializer.fromJson<String>(json['id']),
      occurredAtMicros: serializer.fromJson<int>(json['occurredAtMicros']),
      originalLocalDate: serializer.fromJson<String>(json['originalLocalDate']),
      timeZoneId: serializer.fromJson<String>(json['timeZoneId']),
      categoryCode: serializer.fromJson<String>(json['categoryCode']),
      originCode: serializer.fromJson<String>(json['originCode']),
      actionNotes: serializer.fromJson<String?>(json['actionNotes']),
      activityDefinitionId: serializer.fromJson<String?>(
        json['activityDefinitionId'],
      ),
      planStepId: serializer.fromJson<String?>(json['planStepId']),
      reminderOccurrenceId: serializer.fromJson<String?>(
        json['reminderOccurrenceId'],
      ),
      correctionOfId: serializer.fromJson<String?>(json['correctionOfId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'occurredAtMicros': serializer.toJson<int>(occurredAtMicros),
      'originalLocalDate': serializer.toJson<String>(originalLocalDate),
      'timeZoneId': serializer.toJson<String>(timeZoneId),
      'categoryCode': serializer.toJson<String>(categoryCode),
      'originCode': serializer.toJson<String>(originCode),
      'actionNotes': serializer.toJson<String?>(actionNotes),
      'activityDefinitionId': serializer.toJson<String?>(activityDefinitionId),
      'planStepId': serializer.toJson<String?>(planStepId),
      'reminderOccurrenceId': serializer.toJson<String?>(reminderOccurrenceId),
      'correctionOfId': serializer.toJson<String?>(correctionOfId),
    };
  }

  RecordedActionRow copyWith({
    String? id,
    int? occurredAtMicros,
    String? originalLocalDate,
    String? timeZoneId,
    String? categoryCode,
    String? originCode,
    Value<String?> actionNotes = const Value.absent(),
    Value<String?> activityDefinitionId = const Value.absent(),
    Value<String?> planStepId = const Value.absent(),
    Value<String?> reminderOccurrenceId = const Value.absent(),
    Value<String?> correctionOfId = const Value.absent(),
  }) => RecordedActionRow(
    id: id ?? this.id,
    occurredAtMicros: occurredAtMicros ?? this.occurredAtMicros,
    originalLocalDate: originalLocalDate ?? this.originalLocalDate,
    timeZoneId: timeZoneId ?? this.timeZoneId,
    categoryCode: categoryCode ?? this.categoryCode,
    originCode: originCode ?? this.originCode,
    actionNotes: actionNotes.present ? actionNotes.value : this.actionNotes,
    activityDefinitionId: activityDefinitionId.present
        ? activityDefinitionId.value
        : this.activityDefinitionId,
    planStepId: planStepId.present ? planStepId.value : this.planStepId,
    reminderOccurrenceId: reminderOccurrenceId.present
        ? reminderOccurrenceId.value
        : this.reminderOccurrenceId,
    correctionOfId: correctionOfId.present
        ? correctionOfId.value
        : this.correctionOfId,
  );
  RecordedActionRow copyWithCompanion(RecordedActionsCompanion data) {
    return RecordedActionRow(
      id: data.id.present ? data.id.value : this.id,
      occurredAtMicros: data.occurredAtMicros.present
          ? data.occurredAtMicros.value
          : this.occurredAtMicros,
      originalLocalDate: data.originalLocalDate.present
          ? data.originalLocalDate.value
          : this.originalLocalDate,
      timeZoneId: data.timeZoneId.present
          ? data.timeZoneId.value
          : this.timeZoneId,
      categoryCode: data.categoryCode.present
          ? data.categoryCode.value
          : this.categoryCode,
      originCode: data.originCode.present
          ? data.originCode.value
          : this.originCode,
      actionNotes: data.actionNotes.present
          ? data.actionNotes.value
          : this.actionNotes,
      activityDefinitionId: data.activityDefinitionId.present
          ? data.activityDefinitionId.value
          : this.activityDefinitionId,
      planStepId: data.planStepId.present
          ? data.planStepId.value
          : this.planStepId,
      reminderOccurrenceId: data.reminderOccurrenceId.present
          ? data.reminderOccurrenceId.value
          : this.reminderOccurrenceId,
      correctionOfId: data.correctionOfId.present
          ? data.correctionOfId.value
          : this.correctionOfId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecordedActionRow(')
          ..write('id: $id, ')
          ..write('occurredAtMicros: $occurredAtMicros, ')
          ..write('originalLocalDate: $originalLocalDate, ')
          ..write('timeZoneId: $timeZoneId, ')
          ..write('categoryCode: $categoryCode, ')
          ..write('originCode: $originCode, ')
          ..write('actionNotes: $actionNotes, ')
          ..write('activityDefinitionId: $activityDefinitionId, ')
          ..write('planStepId: $planStepId, ')
          ..write('reminderOccurrenceId: $reminderOccurrenceId, ')
          ..write('correctionOfId: $correctionOfId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    occurredAtMicros,
    originalLocalDate,
    timeZoneId,
    categoryCode,
    originCode,
    actionNotes,
    activityDefinitionId,
    planStepId,
    reminderOccurrenceId,
    correctionOfId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecordedActionRow &&
          other.id == this.id &&
          other.occurredAtMicros == this.occurredAtMicros &&
          other.originalLocalDate == this.originalLocalDate &&
          other.timeZoneId == this.timeZoneId &&
          other.categoryCode == this.categoryCode &&
          other.originCode == this.originCode &&
          other.actionNotes == this.actionNotes &&
          other.activityDefinitionId == this.activityDefinitionId &&
          other.planStepId == this.planStepId &&
          other.reminderOccurrenceId == this.reminderOccurrenceId &&
          other.correctionOfId == this.correctionOfId);
}

class RecordedActionsCompanion extends UpdateCompanion<RecordedActionRow> {
  final Value<String> id;
  final Value<int> occurredAtMicros;
  final Value<String> originalLocalDate;
  final Value<String> timeZoneId;
  final Value<String> categoryCode;
  final Value<String> originCode;
  final Value<String?> actionNotes;
  final Value<String?> activityDefinitionId;
  final Value<String?> planStepId;
  final Value<String?> reminderOccurrenceId;
  final Value<String?> correctionOfId;
  final Value<int> rowid;
  const RecordedActionsCompanion({
    this.id = const Value.absent(),
    this.occurredAtMicros = const Value.absent(),
    this.originalLocalDate = const Value.absent(),
    this.timeZoneId = const Value.absent(),
    this.categoryCode = const Value.absent(),
    this.originCode = const Value.absent(),
    this.actionNotes = const Value.absent(),
    this.activityDefinitionId = const Value.absent(),
    this.planStepId = const Value.absent(),
    this.reminderOccurrenceId = const Value.absent(),
    this.correctionOfId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecordedActionsCompanion.insert({
    required String id,
    required int occurredAtMicros,
    required String originalLocalDate,
    required String timeZoneId,
    required String categoryCode,
    required String originCode,
    this.actionNotes = const Value.absent(),
    this.activityDefinitionId = const Value.absent(),
    this.planStepId = const Value.absent(),
    this.reminderOccurrenceId = const Value.absent(),
    this.correctionOfId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       occurredAtMicros = Value(occurredAtMicros),
       originalLocalDate = Value(originalLocalDate),
       timeZoneId = Value(timeZoneId),
       categoryCode = Value(categoryCode),
       originCode = Value(originCode);
  static Insertable<RecordedActionRow> custom({
    Expression<String>? id,
    Expression<int>? occurredAtMicros,
    Expression<String>? originalLocalDate,
    Expression<String>? timeZoneId,
    Expression<String>? categoryCode,
    Expression<String>? originCode,
    Expression<String>? actionNotes,
    Expression<String>? activityDefinitionId,
    Expression<String>? planStepId,
    Expression<String>? reminderOccurrenceId,
    Expression<String>? correctionOfId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (occurredAtMicros != null) 'occurred_at_micros': occurredAtMicros,
      if (originalLocalDate != null) 'original_local_date': originalLocalDate,
      if (timeZoneId != null) 'time_zone_id': timeZoneId,
      if (categoryCode != null) 'category_code': categoryCode,
      if (originCode != null) 'origin_code': originCode,
      if (actionNotes != null) 'action_notes': actionNotes,
      if (activityDefinitionId != null)
        'activity_definition_id': activityDefinitionId,
      if (planStepId != null) 'plan_step_id': planStepId,
      if (reminderOccurrenceId != null)
        'reminder_occurrence_id': reminderOccurrenceId,
      if (correctionOfId != null) 'correction_of_id': correctionOfId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecordedActionsCompanion copyWith({
    Value<String>? id,
    Value<int>? occurredAtMicros,
    Value<String>? originalLocalDate,
    Value<String>? timeZoneId,
    Value<String>? categoryCode,
    Value<String>? originCode,
    Value<String?>? actionNotes,
    Value<String?>? activityDefinitionId,
    Value<String?>? planStepId,
    Value<String?>? reminderOccurrenceId,
    Value<String?>? correctionOfId,
    Value<int>? rowid,
  }) {
    return RecordedActionsCompanion(
      id: id ?? this.id,
      occurredAtMicros: occurredAtMicros ?? this.occurredAtMicros,
      originalLocalDate: originalLocalDate ?? this.originalLocalDate,
      timeZoneId: timeZoneId ?? this.timeZoneId,
      categoryCode: categoryCode ?? this.categoryCode,
      originCode: originCode ?? this.originCode,
      actionNotes: actionNotes ?? this.actionNotes,
      activityDefinitionId: activityDefinitionId ?? this.activityDefinitionId,
      planStepId: planStepId ?? this.planStepId,
      reminderOccurrenceId: reminderOccurrenceId ?? this.reminderOccurrenceId,
      correctionOfId: correctionOfId ?? this.correctionOfId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (occurredAtMicros.present) {
      map['occurred_at_micros'] = Variable<int>(occurredAtMicros.value);
    }
    if (originalLocalDate.present) {
      map['original_local_date'] = Variable<String>(originalLocalDate.value);
    }
    if (timeZoneId.present) {
      map['time_zone_id'] = Variable<String>(timeZoneId.value);
    }
    if (categoryCode.present) {
      map['category_code'] = Variable<String>(categoryCode.value);
    }
    if (originCode.present) {
      map['origin_code'] = Variable<String>(originCode.value);
    }
    if (actionNotes.present) {
      map['action_notes'] = Variable<String>(actionNotes.value);
    }
    if (activityDefinitionId.present) {
      map['activity_definition_id'] = Variable<String>(
        activityDefinitionId.value,
      );
    }
    if (planStepId.present) {
      map['plan_step_id'] = Variable<String>(planStepId.value);
    }
    if (reminderOccurrenceId.present) {
      map['reminder_occurrence_id'] = Variable<String>(
        reminderOccurrenceId.value,
      );
    }
    if (correctionOfId.present) {
      map['correction_of_id'] = Variable<String>(correctionOfId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecordedActionsCompanion(')
          ..write('id: $id, ')
          ..write('occurredAtMicros: $occurredAtMicros, ')
          ..write('originalLocalDate: $originalLocalDate, ')
          ..write('timeZoneId: $timeZoneId, ')
          ..write('categoryCode: $categoryCode, ')
          ..write('originCode: $originCode, ')
          ..write('actionNotes: $actionNotes, ')
          ..write('activityDefinitionId: $activityDefinitionId, ')
          ..write('planStepId: $planStepId, ')
          ..write('reminderOccurrenceId: $reminderOccurrenceId, ')
          ..write('correctionOfId: $correctionOfId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ActivitySnapshotsTable extends ActivitySnapshots
    with TableInfo<$ActivitySnapshotsTable, ActivitySnapshotRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ActivitySnapshotsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _actionIdMeta = const VerificationMeta(
    'actionId',
  );
  @override
  late final GeneratedColumn<String> actionId = GeneratedColumn<String>(
    'action_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES recorded_actions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _formatVersionMeta = const VerificationMeta(
    'formatVersion',
  );
  @override
  late final GeneratedColumn<int> formatVersion = GeneratedColumn<int>(
    'format_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  @override
  List<GeneratedColumn> get $columns => [actionId, formatVersion, payloadJson];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'activity_snapshots';
  @override
  VerificationContext validateIntegrity(
    Insertable<ActivitySnapshotRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('action_id')) {
      context.handle(
        _actionIdMeta,
        actionId.isAcceptableOrUnknown(data['action_id']!, _actionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_actionIdMeta);
    }
    if (data.containsKey('format_version')) {
      context.handle(
        _formatVersionMeta,
        formatVersion.isAcceptableOrUnknown(
          data['format_version']!,
          _formatVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_formatVersionMeta);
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {actionId};
  @override
  ActivitySnapshotRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ActivitySnapshotRow(
      actionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action_id'],
      )!,
      formatVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}format_version'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
    );
  }

  @override
  $ActivitySnapshotsTable createAlias(String alias) {
    return $ActivitySnapshotsTable(attachedDatabase, alias);
  }
}

class ActivitySnapshotRow extends DataClass
    implements Insertable<ActivitySnapshotRow> {
  final String actionId;
  final int formatVersion;
  final String payloadJson;
  const ActivitySnapshotRow({
    required this.actionId,
    required this.formatVersion,
    required this.payloadJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['action_id'] = Variable<String>(actionId);
    map['format_version'] = Variable<int>(formatVersion);
    map['payload_json'] = Variable<String>(payloadJson);
    return map;
  }

  ActivitySnapshotsCompanion toCompanion(bool nullToAbsent) {
    return ActivitySnapshotsCompanion(
      actionId: Value(actionId),
      formatVersion: Value(formatVersion),
      payloadJson: Value(payloadJson),
    );
  }

  factory ActivitySnapshotRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ActivitySnapshotRow(
      actionId: serializer.fromJson<String>(json['actionId']),
      formatVersion: serializer.fromJson<int>(json['formatVersion']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'actionId': serializer.toJson<String>(actionId),
      'formatVersion': serializer.toJson<int>(formatVersion),
      'payloadJson': serializer.toJson<String>(payloadJson),
    };
  }

  ActivitySnapshotRow copyWith({
    String? actionId,
    int? formatVersion,
    String? payloadJson,
  }) => ActivitySnapshotRow(
    actionId: actionId ?? this.actionId,
    formatVersion: formatVersion ?? this.formatVersion,
    payloadJson: payloadJson ?? this.payloadJson,
  );
  ActivitySnapshotRow copyWithCompanion(ActivitySnapshotsCompanion data) {
    return ActivitySnapshotRow(
      actionId: data.actionId.present ? data.actionId.value : this.actionId,
      formatVersion: data.formatVersion.present
          ? data.formatVersion.value
          : this.formatVersion,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ActivitySnapshotRow(')
          ..write('actionId: $actionId, ')
          ..write('formatVersion: $formatVersion, ')
          ..write('payloadJson: $payloadJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(actionId, formatVersion, payloadJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ActivitySnapshotRow &&
          other.actionId == this.actionId &&
          other.formatVersion == this.formatVersion &&
          other.payloadJson == this.payloadJson);
}

class ActivitySnapshotsCompanion extends UpdateCompanion<ActivitySnapshotRow> {
  final Value<String> actionId;
  final Value<int> formatVersion;
  final Value<String> payloadJson;
  final Value<int> rowid;
  const ActivitySnapshotsCompanion({
    this.actionId = const Value.absent(),
    this.formatVersion = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ActivitySnapshotsCompanion.insert({
    required String actionId,
    required int formatVersion,
    required String payloadJson,
    this.rowid = const Value.absent(),
  }) : actionId = Value(actionId),
       formatVersion = Value(formatVersion),
       payloadJson = Value(payloadJson);
  static Insertable<ActivitySnapshotRow> custom({
    Expression<String>? actionId,
    Expression<int>? formatVersion,
    Expression<String>? payloadJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (actionId != null) 'action_id': actionId,
      if (formatVersion != null) 'format_version': formatVersion,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ActivitySnapshotsCompanion copyWith({
    Value<String>? actionId,
    Value<int>? formatVersion,
    Value<String>? payloadJson,
    Value<int>? rowid,
  }) {
    return ActivitySnapshotsCompanion(
      actionId: actionId ?? this.actionId,
      formatVersion: formatVersion ?? this.formatVersion,
      payloadJson: payloadJson ?? this.payloadJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (actionId.present) {
      map['action_id'] = Variable<String>(actionId.value);
    }
    if (formatVersion.present) {
      map['format_version'] = Variable<int>(formatVersion.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ActivitySnapshotsCompanion(')
          ..write('actionId: $actionId, ')
          ..write('formatVersion: $formatVersion, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PartnerPreferencesTable extends PartnerPreferences
    with TableInfo<$PartnerPreferencesTable, PartnerPreferenceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PartnerPreferencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeCodeMeta = const VerificationMeta(
    'typeCode',
  );
  @override
  late final GeneratedColumn<String> typeCode = GeneratedColumn<String>(
    'type_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryCodeMeta = const VerificationMeta(
    'categoryCode',
  );
  @override
  late final GeneratedColumn<String> categoryCode = GeneratedColumn<String>(
    'category_code',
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
  static const VerificationMeta _expiresOnMeta = const VerificationMeta(
    'expiresOn',
  );
  @override
  late final GeneratedColumn<String> expiresOn = GeneratedColumn<String>(
    'expires_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _authoredByCodeMeta = const VerificationMeta(
    'authoredByCode',
  );
  @override
  late final GeneratedColumn<String> authoredByCode = GeneratedColumn<String>(
    'authored_by_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _provenanceCodeMeta = const VerificationMeta(
    'provenanceCode',
  );
  @override
  late final GeneratedColumn<String> provenanceCode = GeneratedColumn<String>(
    'provenance_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMicrosMeta = const VerificationMeta(
    'createdAtMicros',
  );
  @override
  late final GeneratedColumn<int> createdAtMicros = GeneratedColumn<int>(
    'created_at_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modifiedAtMicrosMeta = const VerificationMeta(
    'modifiedAtMicros',
  );
  @override
  late final GeneratedColumn<int> modifiedAtMicros = GeneratedColumn<int>(
    'modified_at_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    typeCode,
    categoryCode,
    notes,
    expiresOn,
    authoredByCode,
    provenanceCode,
    createdAtMicros,
    modifiedAtMicros,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'partner_preferences';
  @override
  VerificationContext validateIntegrity(
    Insertable<PartnerPreferenceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('type_code')) {
      context.handle(
        _typeCodeMeta,
        typeCode.isAcceptableOrUnknown(data['type_code']!, _typeCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeCodeMeta);
    }
    if (data.containsKey('category_code')) {
      context.handle(
        _categoryCodeMeta,
        categoryCode.isAcceptableOrUnknown(
          data['category_code']!,
          _categoryCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_categoryCodeMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('expires_on')) {
      context.handle(
        _expiresOnMeta,
        expiresOn.isAcceptableOrUnknown(data['expires_on']!, _expiresOnMeta),
      );
    }
    if (data.containsKey('authored_by_code')) {
      context.handle(
        _authoredByCodeMeta,
        authoredByCode.isAcceptableOrUnknown(
          data['authored_by_code']!,
          _authoredByCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_authoredByCodeMeta);
    }
    if (data.containsKey('provenance_code')) {
      context.handle(
        _provenanceCodeMeta,
        provenanceCode.isAcceptableOrUnknown(
          data['provenance_code']!,
          _provenanceCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_provenanceCodeMeta);
    }
    if (data.containsKey('created_at_micros')) {
      context.handle(
        _createdAtMicrosMeta,
        createdAtMicros.isAcceptableOrUnknown(
          data['created_at_micros']!,
          _createdAtMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMicrosMeta);
    }
    if (data.containsKey('modified_at_micros')) {
      context.handle(
        _modifiedAtMicrosMeta,
        modifiedAtMicros.isAcceptableOrUnknown(
          data['modified_at_micros']!,
          _modifiedAtMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_modifiedAtMicrosMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PartnerPreferenceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PartnerPreferenceRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      typeCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type_code'],
      )!,
      categoryCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_code'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      expiresOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expires_on'],
      ),
      authoredByCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}authored_by_code'],
      )!,
      provenanceCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provenance_code'],
      )!,
      createdAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_micros'],
      )!,
      modifiedAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}modified_at_micros'],
      )!,
    );
  }

  @override
  $PartnerPreferencesTable createAlias(String alias) {
    return $PartnerPreferencesTable(attachedDatabase, alias);
  }
}

class PartnerPreferenceRow extends DataClass
    implements Insertable<PartnerPreferenceRow> {
  final String id;
  final String title;
  final String typeCode;
  final String categoryCode;
  final String? notes;
  final String? expiresOn;
  final String authoredByCode;
  final String provenanceCode;
  final int createdAtMicros;
  final int modifiedAtMicros;
  const PartnerPreferenceRow({
    required this.id,
    required this.title,
    required this.typeCode,
    required this.categoryCode,
    this.notes,
    this.expiresOn,
    required this.authoredByCode,
    required this.provenanceCode,
    required this.createdAtMicros,
    required this.modifiedAtMicros,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['type_code'] = Variable<String>(typeCode);
    map['category_code'] = Variable<String>(categoryCode);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || expiresOn != null) {
      map['expires_on'] = Variable<String>(expiresOn);
    }
    map['authored_by_code'] = Variable<String>(authoredByCode);
    map['provenance_code'] = Variable<String>(provenanceCode);
    map['created_at_micros'] = Variable<int>(createdAtMicros);
    map['modified_at_micros'] = Variable<int>(modifiedAtMicros);
    return map;
  }

  PartnerPreferencesCompanion toCompanion(bool nullToAbsent) {
    return PartnerPreferencesCompanion(
      id: Value(id),
      title: Value(title),
      typeCode: Value(typeCode),
      categoryCode: Value(categoryCode),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      expiresOn: expiresOn == null && nullToAbsent
          ? const Value.absent()
          : Value(expiresOn),
      authoredByCode: Value(authoredByCode),
      provenanceCode: Value(provenanceCode),
      createdAtMicros: Value(createdAtMicros),
      modifiedAtMicros: Value(modifiedAtMicros),
    );
  }

  factory PartnerPreferenceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PartnerPreferenceRow(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      typeCode: serializer.fromJson<String>(json['typeCode']),
      categoryCode: serializer.fromJson<String>(json['categoryCode']),
      notes: serializer.fromJson<String?>(json['notes']),
      expiresOn: serializer.fromJson<String?>(json['expiresOn']),
      authoredByCode: serializer.fromJson<String>(json['authoredByCode']),
      provenanceCode: serializer.fromJson<String>(json['provenanceCode']),
      createdAtMicros: serializer.fromJson<int>(json['createdAtMicros']),
      modifiedAtMicros: serializer.fromJson<int>(json['modifiedAtMicros']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'typeCode': serializer.toJson<String>(typeCode),
      'categoryCode': serializer.toJson<String>(categoryCode),
      'notes': serializer.toJson<String?>(notes),
      'expiresOn': serializer.toJson<String?>(expiresOn),
      'authoredByCode': serializer.toJson<String>(authoredByCode),
      'provenanceCode': serializer.toJson<String>(provenanceCode),
      'createdAtMicros': serializer.toJson<int>(createdAtMicros),
      'modifiedAtMicros': serializer.toJson<int>(modifiedAtMicros),
    };
  }

  PartnerPreferenceRow copyWith({
    String? id,
    String? title,
    String? typeCode,
    String? categoryCode,
    Value<String?> notes = const Value.absent(),
    Value<String?> expiresOn = const Value.absent(),
    String? authoredByCode,
    String? provenanceCode,
    int? createdAtMicros,
    int? modifiedAtMicros,
  }) => PartnerPreferenceRow(
    id: id ?? this.id,
    title: title ?? this.title,
    typeCode: typeCode ?? this.typeCode,
    categoryCode: categoryCode ?? this.categoryCode,
    notes: notes.present ? notes.value : this.notes,
    expiresOn: expiresOn.present ? expiresOn.value : this.expiresOn,
    authoredByCode: authoredByCode ?? this.authoredByCode,
    provenanceCode: provenanceCode ?? this.provenanceCode,
    createdAtMicros: createdAtMicros ?? this.createdAtMicros,
    modifiedAtMicros: modifiedAtMicros ?? this.modifiedAtMicros,
  );
  PartnerPreferenceRow copyWithCompanion(PartnerPreferencesCompanion data) {
    return PartnerPreferenceRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      typeCode: data.typeCode.present ? data.typeCode.value : this.typeCode,
      categoryCode: data.categoryCode.present
          ? data.categoryCode.value
          : this.categoryCode,
      notes: data.notes.present ? data.notes.value : this.notes,
      expiresOn: data.expiresOn.present ? data.expiresOn.value : this.expiresOn,
      authoredByCode: data.authoredByCode.present
          ? data.authoredByCode.value
          : this.authoredByCode,
      provenanceCode: data.provenanceCode.present
          ? data.provenanceCode.value
          : this.provenanceCode,
      createdAtMicros: data.createdAtMicros.present
          ? data.createdAtMicros.value
          : this.createdAtMicros,
      modifiedAtMicros: data.modifiedAtMicros.present
          ? data.modifiedAtMicros.value
          : this.modifiedAtMicros,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PartnerPreferenceRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('typeCode: $typeCode, ')
          ..write('categoryCode: $categoryCode, ')
          ..write('notes: $notes, ')
          ..write('expiresOn: $expiresOn, ')
          ..write('authoredByCode: $authoredByCode, ')
          ..write('provenanceCode: $provenanceCode, ')
          ..write('createdAtMicros: $createdAtMicros, ')
          ..write('modifiedAtMicros: $modifiedAtMicros')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    typeCode,
    categoryCode,
    notes,
    expiresOn,
    authoredByCode,
    provenanceCode,
    createdAtMicros,
    modifiedAtMicros,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PartnerPreferenceRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.typeCode == this.typeCode &&
          other.categoryCode == this.categoryCode &&
          other.notes == this.notes &&
          other.expiresOn == this.expiresOn &&
          other.authoredByCode == this.authoredByCode &&
          other.provenanceCode == this.provenanceCode &&
          other.createdAtMicros == this.createdAtMicros &&
          other.modifiedAtMicros == this.modifiedAtMicros);
}

class PartnerPreferencesCompanion
    extends UpdateCompanion<PartnerPreferenceRow> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> typeCode;
  final Value<String> categoryCode;
  final Value<String?> notes;
  final Value<String?> expiresOn;
  final Value<String> authoredByCode;
  final Value<String> provenanceCode;
  final Value<int> createdAtMicros;
  final Value<int> modifiedAtMicros;
  final Value<int> rowid;
  const PartnerPreferencesCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.typeCode = const Value.absent(),
    this.categoryCode = const Value.absent(),
    this.notes = const Value.absent(),
    this.expiresOn = const Value.absent(),
    this.authoredByCode = const Value.absent(),
    this.provenanceCode = const Value.absent(),
    this.createdAtMicros = const Value.absent(),
    this.modifiedAtMicros = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PartnerPreferencesCompanion.insert({
    required String id,
    required String title,
    required String typeCode,
    required String categoryCode,
    this.notes = const Value.absent(),
    this.expiresOn = const Value.absent(),
    required String authoredByCode,
    required String provenanceCode,
    required int createdAtMicros,
    required int modifiedAtMicros,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       typeCode = Value(typeCode),
       categoryCode = Value(categoryCode),
       authoredByCode = Value(authoredByCode),
       provenanceCode = Value(provenanceCode),
       createdAtMicros = Value(createdAtMicros),
       modifiedAtMicros = Value(modifiedAtMicros);
  static Insertable<PartnerPreferenceRow> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? typeCode,
    Expression<String>? categoryCode,
    Expression<String>? notes,
    Expression<String>? expiresOn,
    Expression<String>? authoredByCode,
    Expression<String>? provenanceCode,
    Expression<int>? createdAtMicros,
    Expression<int>? modifiedAtMicros,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (typeCode != null) 'type_code': typeCode,
      if (categoryCode != null) 'category_code': categoryCode,
      if (notes != null) 'notes': notes,
      if (expiresOn != null) 'expires_on': expiresOn,
      if (authoredByCode != null) 'authored_by_code': authoredByCode,
      if (provenanceCode != null) 'provenance_code': provenanceCode,
      if (createdAtMicros != null) 'created_at_micros': createdAtMicros,
      if (modifiedAtMicros != null) 'modified_at_micros': modifiedAtMicros,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PartnerPreferencesCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? typeCode,
    Value<String>? categoryCode,
    Value<String?>? notes,
    Value<String?>? expiresOn,
    Value<String>? authoredByCode,
    Value<String>? provenanceCode,
    Value<int>? createdAtMicros,
    Value<int>? modifiedAtMicros,
    Value<int>? rowid,
  }) {
    return PartnerPreferencesCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      typeCode: typeCode ?? this.typeCode,
      categoryCode: categoryCode ?? this.categoryCode,
      notes: notes ?? this.notes,
      expiresOn: expiresOn ?? this.expiresOn,
      authoredByCode: authoredByCode ?? this.authoredByCode,
      provenanceCode: provenanceCode ?? this.provenanceCode,
      createdAtMicros: createdAtMicros ?? this.createdAtMicros,
      modifiedAtMicros: modifiedAtMicros ?? this.modifiedAtMicros,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (typeCode.present) {
      map['type_code'] = Variable<String>(typeCode.value);
    }
    if (categoryCode.present) {
      map['category_code'] = Variable<String>(categoryCode.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (expiresOn.present) {
      map['expires_on'] = Variable<String>(expiresOn.value);
    }
    if (authoredByCode.present) {
      map['authored_by_code'] = Variable<String>(authoredByCode.value);
    }
    if (provenanceCode.present) {
      map['provenance_code'] = Variable<String>(provenanceCode.value);
    }
    if (createdAtMicros.present) {
      map['created_at_micros'] = Variable<int>(createdAtMicros.value);
    }
    if (modifiedAtMicros.present) {
      map['modified_at_micros'] = Variable<int>(modifiedAtMicros.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PartnerPreferencesCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('typeCode: $typeCode, ')
          ..write('categoryCode: $categoryCode, ')
          ..write('notes: $notes, ')
          ..write('expiresOn: $expiresOn, ')
          ..write('authoredByCode: $authoredByCode, ')
          ..write('provenanceCode: $provenanceCode, ')
          ..write('createdAtMicros: $createdAtMicros, ')
          ..write('modifiedAtMicros: $modifiedAtMicros, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PartnerPreferenceContextsTable extends PartnerPreferenceContexts
    with
        TableInfo<
          $PartnerPreferenceContextsTable,
          PartnerPreferenceContextRow
        > {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PartnerPreferenceContextsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _preferenceIdMeta = const VerificationMeta(
    'preferenceId',
  );
  @override
  late final GeneratedColumn<String> preferenceId = GeneratedColumn<String>(
    'preference_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES partner_preferences (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _contextCodeMeta = const VerificationMeta(
    'contextCode',
  );
  @override
  late final GeneratedColumn<String> contextCode = GeneratedColumn<String>(
    'context_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [preferenceId, contextCode];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'partner_preference_contexts';
  @override
  VerificationContext validateIntegrity(
    Insertable<PartnerPreferenceContextRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('preference_id')) {
      context.handle(
        _preferenceIdMeta,
        preferenceId.isAcceptableOrUnknown(
          data['preference_id']!,
          _preferenceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_preferenceIdMeta);
    }
    if (data.containsKey('context_code')) {
      context.handle(
        _contextCodeMeta,
        contextCode.isAcceptableOrUnknown(
          data['context_code']!,
          _contextCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contextCodeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {preferenceId, contextCode};
  @override
  PartnerPreferenceContextRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PartnerPreferenceContextRow(
      preferenceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preference_id'],
      )!,
      contextCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}context_code'],
      )!,
    );
  }

  @override
  $PartnerPreferenceContextsTable createAlias(String alias) {
    return $PartnerPreferenceContextsTable(attachedDatabase, alias);
  }
}

class PartnerPreferenceContextRow extends DataClass
    implements Insertable<PartnerPreferenceContextRow> {
  final String preferenceId;
  final String contextCode;
  const PartnerPreferenceContextRow({
    required this.preferenceId,
    required this.contextCode,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['preference_id'] = Variable<String>(preferenceId);
    map['context_code'] = Variable<String>(contextCode);
    return map;
  }

  PartnerPreferenceContextsCompanion toCompanion(bool nullToAbsent) {
    return PartnerPreferenceContextsCompanion(
      preferenceId: Value(preferenceId),
      contextCode: Value(contextCode),
    );
  }

  factory PartnerPreferenceContextRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PartnerPreferenceContextRow(
      preferenceId: serializer.fromJson<String>(json['preferenceId']),
      contextCode: serializer.fromJson<String>(json['contextCode']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'preferenceId': serializer.toJson<String>(preferenceId),
      'contextCode': serializer.toJson<String>(contextCode),
    };
  }

  PartnerPreferenceContextRow copyWith({
    String? preferenceId,
    String? contextCode,
  }) => PartnerPreferenceContextRow(
    preferenceId: preferenceId ?? this.preferenceId,
    contextCode: contextCode ?? this.contextCode,
  );
  PartnerPreferenceContextRow copyWithCompanion(
    PartnerPreferenceContextsCompanion data,
  ) {
    return PartnerPreferenceContextRow(
      preferenceId: data.preferenceId.present
          ? data.preferenceId.value
          : this.preferenceId,
      contextCode: data.contextCode.present
          ? data.contextCode.value
          : this.contextCode,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PartnerPreferenceContextRow(')
          ..write('preferenceId: $preferenceId, ')
          ..write('contextCode: $contextCode')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(preferenceId, contextCode);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PartnerPreferenceContextRow &&
          other.preferenceId == this.preferenceId &&
          other.contextCode == this.contextCode);
}

class PartnerPreferenceContextsCompanion
    extends UpdateCompanion<PartnerPreferenceContextRow> {
  final Value<String> preferenceId;
  final Value<String> contextCode;
  final Value<int> rowid;
  const PartnerPreferenceContextsCompanion({
    this.preferenceId = const Value.absent(),
    this.contextCode = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PartnerPreferenceContextsCompanion.insert({
    required String preferenceId,
    required String contextCode,
    this.rowid = const Value.absent(),
  }) : preferenceId = Value(preferenceId),
       contextCode = Value(contextCode);
  static Insertable<PartnerPreferenceContextRow> custom({
    Expression<String>? preferenceId,
    Expression<String>? contextCode,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (preferenceId != null) 'preference_id': preferenceId,
      if (contextCode != null) 'context_code': contextCode,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PartnerPreferenceContextsCompanion copyWith({
    Value<String>? preferenceId,
    Value<String>? contextCode,
    Value<int>? rowid,
  }) {
    return PartnerPreferenceContextsCompanion(
      preferenceId: preferenceId ?? this.preferenceId,
      contextCode: contextCode ?? this.contextCode,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (preferenceId.present) {
      map['preference_id'] = Variable<String>(preferenceId.value);
    }
    if (contextCode.present) {
      map['context_code'] = Variable<String>(contextCode.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PartnerPreferenceContextsCompanion(')
          ..write('preferenceId: $preferenceId, ')
          ..write('contextCode: $contextCode, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CycleConsentEventsTable extends CycleConsentEvents
    with TableInfo<$CycleConsentEventsTable, CycleConsentEventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CycleConsentEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actionCodeMeta = const VerificationMeta(
    'actionCode',
  );
  @override
  late final GeneratedColumn<String> actionCode = GeneratedColumn<String>(
    'action_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _occurredAtMicrosMeta = const VerificationMeta(
    'occurredAtMicros',
  );
  @override
  late final GeneratedColumn<int> occurredAtMicros = GeneratedColumn<int>(
    'occurred_at_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sequenceMeta = const VerificationMeta(
    'sequence',
  );
  @override
  late final GeneratedColumn<int> sequence = GeneratedColumn<int>(
    'sequence',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _consentVersionMeta = const VerificationMeta(
    'consentVersion',
  );
  @override
  late final GeneratedColumn<String> consentVersion = GeneratedColumn<String>(
    'consent_version',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _provenanceCodeMeta = const VerificationMeta(
    'provenanceCode',
  );
  @override
  late final GeneratedColumn<String> provenanceCode = GeneratedColumn<String>(
    'provenance_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    actionCode,
    occurredAtMicros,
    sequence,
    consentVersion,
    provenanceCode,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cycle_consent_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<CycleConsentEventRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('action_code')) {
      context.handle(
        _actionCodeMeta,
        actionCode.isAcceptableOrUnknown(data['action_code']!, _actionCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_actionCodeMeta);
    }
    if (data.containsKey('occurred_at_micros')) {
      context.handle(
        _occurredAtMicrosMeta,
        occurredAtMicros.isAcceptableOrUnknown(
          data['occurred_at_micros']!,
          _occurredAtMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMicrosMeta);
    }
    if (data.containsKey('sequence')) {
      context.handle(
        _sequenceMeta,
        sequence.isAcceptableOrUnknown(data['sequence']!, _sequenceMeta),
      );
    } else if (isInserting) {
      context.missing(_sequenceMeta);
    }
    if (data.containsKey('consent_version')) {
      context.handle(
        _consentVersionMeta,
        consentVersion.isAcceptableOrUnknown(
          data['consent_version']!,
          _consentVersionMeta,
        ),
      );
    }
    if (data.containsKey('provenance_code')) {
      context.handle(
        _provenanceCodeMeta,
        provenanceCode.isAcceptableOrUnknown(
          data['provenance_code']!,
          _provenanceCodeMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {sequence},
  ];
  @override
  CycleConsentEventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CycleConsentEventRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      actionCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action_code'],
      )!,
      occurredAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}occurred_at_micros'],
      )!,
      sequence: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sequence'],
      )!,
      consentVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}consent_version'],
      ),
      provenanceCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provenance_code'],
      ),
    );
  }

  @override
  $CycleConsentEventsTable createAlias(String alias) {
    return $CycleConsentEventsTable(attachedDatabase, alias);
  }
}

class CycleConsentEventRow extends DataClass
    implements Insertable<CycleConsentEventRow> {
  final String id;
  final String actionCode;
  final int occurredAtMicros;
  final int sequence;
  final String? consentVersion;
  final String? provenanceCode;
  const CycleConsentEventRow({
    required this.id,
    required this.actionCode,
    required this.occurredAtMicros,
    required this.sequence,
    this.consentVersion,
    this.provenanceCode,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['action_code'] = Variable<String>(actionCode);
    map['occurred_at_micros'] = Variable<int>(occurredAtMicros);
    map['sequence'] = Variable<int>(sequence);
    if (!nullToAbsent || consentVersion != null) {
      map['consent_version'] = Variable<String>(consentVersion);
    }
    if (!nullToAbsent || provenanceCode != null) {
      map['provenance_code'] = Variable<String>(provenanceCode);
    }
    return map;
  }

  CycleConsentEventsCompanion toCompanion(bool nullToAbsent) {
    return CycleConsentEventsCompanion(
      id: Value(id),
      actionCode: Value(actionCode),
      occurredAtMicros: Value(occurredAtMicros),
      sequence: Value(sequence),
      consentVersion: consentVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(consentVersion),
      provenanceCode: provenanceCode == null && nullToAbsent
          ? const Value.absent()
          : Value(provenanceCode),
    );
  }

  factory CycleConsentEventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CycleConsentEventRow(
      id: serializer.fromJson<String>(json['id']),
      actionCode: serializer.fromJson<String>(json['actionCode']),
      occurredAtMicros: serializer.fromJson<int>(json['occurredAtMicros']),
      sequence: serializer.fromJson<int>(json['sequence']),
      consentVersion: serializer.fromJson<String?>(json['consentVersion']),
      provenanceCode: serializer.fromJson<String?>(json['provenanceCode']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'actionCode': serializer.toJson<String>(actionCode),
      'occurredAtMicros': serializer.toJson<int>(occurredAtMicros),
      'sequence': serializer.toJson<int>(sequence),
      'consentVersion': serializer.toJson<String?>(consentVersion),
      'provenanceCode': serializer.toJson<String?>(provenanceCode),
    };
  }

  CycleConsentEventRow copyWith({
    String? id,
    String? actionCode,
    int? occurredAtMicros,
    int? sequence,
    Value<String?> consentVersion = const Value.absent(),
    Value<String?> provenanceCode = const Value.absent(),
  }) => CycleConsentEventRow(
    id: id ?? this.id,
    actionCode: actionCode ?? this.actionCode,
    occurredAtMicros: occurredAtMicros ?? this.occurredAtMicros,
    sequence: sequence ?? this.sequence,
    consentVersion: consentVersion.present
        ? consentVersion.value
        : this.consentVersion,
    provenanceCode: provenanceCode.present
        ? provenanceCode.value
        : this.provenanceCode,
  );
  CycleConsentEventRow copyWithCompanion(CycleConsentEventsCompanion data) {
    return CycleConsentEventRow(
      id: data.id.present ? data.id.value : this.id,
      actionCode: data.actionCode.present
          ? data.actionCode.value
          : this.actionCode,
      occurredAtMicros: data.occurredAtMicros.present
          ? data.occurredAtMicros.value
          : this.occurredAtMicros,
      sequence: data.sequence.present ? data.sequence.value : this.sequence,
      consentVersion: data.consentVersion.present
          ? data.consentVersion.value
          : this.consentVersion,
      provenanceCode: data.provenanceCode.present
          ? data.provenanceCode.value
          : this.provenanceCode,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CycleConsentEventRow(')
          ..write('id: $id, ')
          ..write('actionCode: $actionCode, ')
          ..write('occurredAtMicros: $occurredAtMicros, ')
          ..write('sequence: $sequence, ')
          ..write('consentVersion: $consentVersion, ')
          ..write('provenanceCode: $provenanceCode')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    actionCode,
    occurredAtMicros,
    sequence,
    consentVersion,
    provenanceCode,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CycleConsentEventRow &&
          other.id == this.id &&
          other.actionCode == this.actionCode &&
          other.occurredAtMicros == this.occurredAtMicros &&
          other.sequence == this.sequence &&
          other.consentVersion == this.consentVersion &&
          other.provenanceCode == this.provenanceCode);
}

class CycleConsentEventsCompanion
    extends UpdateCompanion<CycleConsentEventRow> {
  final Value<String> id;
  final Value<String> actionCode;
  final Value<int> occurredAtMicros;
  final Value<int> sequence;
  final Value<String?> consentVersion;
  final Value<String?> provenanceCode;
  final Value<int> rowid;
  const CycleConsentEventsCompanion({
    this.id = const Value.absent(),
    this.actionCode = const Value.absent(),
    this.occurredAtMicros = const Value.absent(),
    this.sequence = const Value.absent(),
    this.consentVersion = const Value.absent(),
    this.provenanceCode = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CycleConsentEventsCompanion.insert({
    required String id,
    required String actionCode,
    required int occurredAtMicros,
    required int sequence,
    this.consentVersion = const Value.absent(),
    this.provenanceCode = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       actionCode = Value(actionCode),
       occurredAtMicros = Value(occurredAtMicros),
       sequence = Value(sequence);
  static Insertable<CycleConsentEventRow> custom({
    Expression<String>? id,
    Expression<String>? actionCode,
    Expression<int>? occurredAtMicros,
    Expression<int>? sequence,
    Expression<String>? consentVersion,
    Expression<String>? provenanceCode,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (actionCode != null) 'action_code': actionCode,
      if (occurredAtMicros != null) 'occurred_at_micros': occurredAtMicros,
      if (sequence != null) 'sequence': sequence,
      if (consentVersion != null) 'consent_version': consentVersion,
      if (provenanceCode != null) 'provenance_code': provenanceCode,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CycleConsentEventsCompanion copyWith({
    Value<String>? id,
    Value<String>? actionCode,
    Value<int>? occurredAtMicros,
    Value<int>? sequence,
    Value<String?>? consentVersion,
    Value<String?>? provenanceCode,
    Value<int>? rowid,
  }) {
    return CycleConsentEventsCompanion(
      id: id ?? this.id,
      actionCode: actionCode ?? this.actionCode,
      occurredAtMicros: occurredAtMicros ?? this.occurredAtMicros,
      sequence: sequence ?? this.sequence,
      consentVersion: consentVersion ?? this.consentVersion,
      provenanceCode: provenanceCode ?? this.provenanceCode,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (actionCode.present) {
      map['action_code'] = Variable<String>(actionCode.value);
    }
    if (occurredAtMicros.present) {
      map['occurred_at_micros'] = Variable<int>(occurredAtMicros.value);
    }
    if (sequence.present) {
      map['sequence'] = Variable<int>(sequence.value);
    }
    if (consentVersion.present) {
      map['consent_version'] = Variable<String>(consentVersion.value);
    }
    if (provenanceCode.present) {
      map['provenance_code'] = Variable<String>(provenanceCode.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CycleConsentEventsCompanion(')
          ..write('id: $id, ')
          ..write('actionCode: $actionCode, ')
          ..write('occurredAtMicros: $occurredAtMicros, ')
          ..write('sequence: $sequence, ')
          ..write('consentVersion: $consentVersion, ')
          ..write('provenanceCode: $provenanceCode, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CycleRecordsTable extends CycleRecords
    with TableInfo<$CycleRecordsTable, CycleRecordRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CycleRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  @override
  late final GeneratedColumn<String> endDate = GeneratedColumn<String>(
    'end_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _consentEventIdMeta = const VerificationMeta(
    'consentEventId',
  );
  @override
  late final GeneratedColumn<String> consentEventId = GeneratedColumn<String>(
    'consent_event_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cycle_consent_events (id) ON DELETE RESTRICT',
    ),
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
  static const VerificationMeta _createdAtMicrosMeta = const VerificationMeta(
    'createdAtMicros',
  );
  @override
  late final GeneratedColumn<int> createdAtMicros = GeneratedColumn<int>(
    'created_at_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modifiedAtMicrosMeta = const VerificationMeta(
    'modifiedAtMicros',
  );
  @override
  late final GeneratedColumn<int> modifiedAtMicros = GeneratedColumn<int>(
    'modified_at_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    startDate,
    endDate,
    consentEventId,
    notes,
    createdAtMicros,
    modifiedAtMicros,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cycle_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<CycleRecordRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    }
    if (data.containsKey('consent_event_id')) {
      context.handle(
        _consentEventIdMeta,
        consentEventId.isAcceptableOrUnknown(
          data['consent_event_id']!,
          _consentEventIdMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_at_micros')) {
      context.handle(
        _createdAtMicrosMeta,
        createdAtMicros.isAcceptableOrUnknown(
          data['created_at_micros']!,
          _createdAtMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMicrosMeta);
    }
    if (data.containsKey('modified_at_micros')) {
      context.handle(
        _modifiedAtMicrosMeta,
        modifiedAtMicros.isAcceptableOrUnknown(
          data['modified_at_micros']!,
          _modifiedAtMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_modifiedAtMicrosMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CycleRecordRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CycleRecordRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_date'],
      )!,
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_date'],
      ),
      consentEventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}consent_event_id'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_micros'],
      )!,
      modifiedAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}modified_at_micros'],
      )!,
    );
  }

  @override
  $CycleRecordsTable createAlias(String alias) {
    return $CycleRecordsTable(attachedDatabase, alias);
  }
}

class CycleRecordRow extends DataClass implements Insertable<CycleRecordRow> {
  final String id;
  final String startDate;
  final String? endDate;
  final String? consentEventId;
  final String? notes;
  final int createdAtMicros;
  final int modifiedAtMicros;
  const CycleRecordRow({
    required this.id,
    required this.startDate,
    this.endDate,
    this.consentEventId,
    this.notes,
    required this.createdAtMicros,
    required this.modifiedAtMicros,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['start_date'] = Variable<String>(startDate);
    if (!nullToAbsent || endDate != null) {
      map['end_date'] = Variable<String>(endDate);
    }
    if (!nullToAbsent || consentEventId != null) {
      map['consent_event_id'] = Variable<String>(consentEventId);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at_micros'] = Variable<int>(createdAtMicros);
    map['modified_at_micros'] = Variable<int>(modifiedAtMicros);
    return map;
  }

  CycleRecordsCompanion toCompanion(bool nullToAbsent) {
    return CycleRecordsCompanion(
      id: Value(id),
      startDate: Value(startDate),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
      consentEventId: consentEventId == null && nullToAbsent
          ? const Value.absent()
          : Value(consentEventId),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAtMicros: Value(createdAtMicros),
      modifiedAtMicros: Value(modifiedAtMicros),
    );
  }

  factory CycleRecordRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CycleRecordRow(
      id: serializer.fromJson<String>(json['id']),
      startDate: serializer.fromJson<String>(json['startDate']),
      endDate: serializer.fromJson<String?>(json['endDate']),
      consentEventId: serializer.fromJson<String?>(json['consentEventId']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAtMicros: serializer.fromJson<int>(json['createdAtMicros']),
      modifiedAtMicros: serializer.fromJson<int>(json['modifiedAtMicros']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'startDate': serializer.toJson<String>(startDate),
      'endDate': serializer.toJson<String?>(endDate),
      'consentEventId': serializer.toJson<String?>(consentEventId),
      'notes': serializer.toJson<String?>(notes),
      'createdAtMicros': serializer.toJson<int>(createdAtMicros),
      'modifiedAtMicros': serializer.toJson<int>(modifiedAtMicros),
    };
  }

  CycleRecordRow copyWith({
    String? id,
    String? startDate,
    Value<String?> endDate = const Value.absent(),
    Value<String?> consentEventId = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    int? createdAtMicros,
    int? modifiedAtMicros,
  }) => CycleRecordRow(
    id: id ?? this.id,
    startDate: startDate ?? this.startDate,
    endDate: endDate.present ? endDate.value : this.endDate,
    consentEventId: consentEventId.present
        ? consentEventId.value
        : this.consentEventId,
    notes: notes.present ? notes.value : this.notes,
    createdAtMicros: createdAtMicros ?? this.createdAtMicros,
    modifiedAtMicros: modifiedAtMicros ?? this.modifiedAtMicros,
  );
  CycleRecordRow copyWithCompanion(CycleRecordsCompanion data) {
    return CycleRecordRow(
      id: data.id.present ? data.id.value : this.id,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      consentEventId: data.consentEventId.present
          ? data.consentEventId.value
          : this.consentEventId,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAtMicros: data.createdAtMicros.present
          ? data.createdAtMicros.value
          : this.createdAtMicros,
      modifiedAtMicros: data.modifiedAtMicros.present
          ? data.modifiedAtMicros.value
          : this.modifiedAtMicros,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CycleRecordRow(')
          ..write('id: $id, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('consentEventId: $consentEventId, ')
          ..write('notes: $notes, ')
          ..write('createdAtMicros: $createdAtMicros, ')
          ..write('modifiedAtMicros: $modifiedAtMicros')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    startDate,
    endDate,
    consentEventId,
    notes,
    createdAtMicros,
    modifiedAtMicros,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CycleRecordRow &&
          other.id == this.id &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.consentEventId == this.consentEventId &&
          other.notes == this.notes &&
          other.createdAtMicros == this.createdAtMicros &&
          other.modifiedAtMicros == this.modifiedAtMicros);
}

class CycleRecordsCompanion extends UpdateCompanion<CycleRecordRow> {
  final Value<String> id;
  final Value<String> startDate;
  final Value<String?> endDate;
  final Value<String?> consentEventId;
  final Value<String?> notes;
  final Value<int> createdAtMicros;
  final Value<int> modifiedAtMicros;
  final Value<int> rowid;
  const CycleRecordsCompanion({
    this.id = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.consentEventId = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAtMicros = const Value.absent(),
    this.modifiedAtMicros = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CycleRecordsCompanion.insert({
    required String id,
    required String startDate,
    this.endDate = const Value.absent(),
    this.consentEventId = const Value.absent(),
    this.notes = const Value.absent(),
    required int createdAtMicros,
    required int modifiedAtMicros,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       startDate = Value(startDate),
       createdAtMicros = Value(createdAtMicros),
       modifiedAtMicros = Value(modifiedAtMicros);
  static Insertable<CycleRecordRow> custom({
    Expression<String>? id,
    Expression<String>? startDate,
    Expression<String>? endDate,
    Expression<String>? consentEventId,
    Expression<String>? notes,
    Expression<int>? createdAtMicros,
    Expression<int>? modifiedAtMicros,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (consentEventId != null) 'consent_event_id': consentEventId,
      if (notes != null) 'notes': notes,
      if (createdAtMicros != null) 'created_at_micros': createdAtMicros,
      if (modifiedAtMicros != null) 'modified_at_micros': modifiedAtMicros,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CycleRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? startDate,
    Value<String?>? endDate,
    Value<String?>? consentEventId,
    Value<String?>? notes,
    Value<int>? createdAtMicros,
    Value<int>? modifiedAtMicros,
    Value<int>? rowid,
  }) {
    return CycleRecordsCompanion(
      id: id ?? this.id,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      consentEventId: consentEventId ?? this.consentEventId,
      notes: notes ?? this.notes,
      createdAtMicros: createdAtMicros ?? this.createdAtMicros,
      modifiedAtMicros: modifiedAtMicros ?? this.modifiedAtMicros,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<String>(endDate.value);
    }
    if (consentEventId.present) {
      map['consent_event_id'] = Variable<String>(consentEventId.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAtMicros.present) {
      map['created_at_micros'] = Variable<int>(createdAtMicros.value);
    }
    if (modifiedAtMicros.present) {
      map['modified_at_micros'] = Variable<int>(modifiedAtMicros.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CycleRecordsCompanion(')
          ..write('id: $id, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('consentEventId: $consentEventId, ')
          ..write('notes: $notes, ')
          ..write('createdAtMicros: $createdAtMicros, ')
          ..write('modifiedAtMicros: $modifiedAtMicros, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CycleTrackingSettingsTable extends CycleTrackingSettings
    with TableInfo<$CycleTrackingSettingsTable, CycleTrackingSettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CycleTrackingSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _singletonMeta = const VerificationMeta(
    'singleton',
  );
  @override
  late final GeneratedColumn<int> singleton = GeneratedColumn<int>(
    'singleton',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _trackingEnabledMeta = const VerificationMeta(
    'trackingEnabled',
  );
  @override
  late final GeneratedColumn<bool> trackingEnabled = GeneratedColumn<bool>(
    'tracking_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("tracking_enabled" IN (0, 1))',
    ),
  );
  static const VerificationMeta _estimatesEnabledMeta = const VerificationMeta(
    'estimatesEnabled',
  );
  @override
  late final GeneratedColumn<bool> estimatesEnabled = GeneratedColumn<bool>(
    'estimates_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("estimates_enabled" IN (0, 1))',
    ),
  );
  static const VerificationMeta _preparationWindowDaysMeta =
      const VerificationMeta('preparationWindowDays');
  @override
  late final GeneratedColumn<int> preparationWindowDays = GeneratedColumn<int>(
    'preparation_window_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _privacyConcealedMeta = const VerificationMeta(
    'privacyConcealed',
  );
  @override
  late final GeneratedColumn<bool> privacyConcealed = GeneratedColumn<bool>(
    'privacy_concealed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("privacy_concealed" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    singleton,
    trackingEnabled,
    estimatesEnabled,
    preparationWindowDays,
    privacyConcealed,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cycle_tracking_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<CycleTrackingSettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('singleton')) {
      context.handle(
        _singletonMeta,
        singleton.isAcceptableOrUnknown(data['singleton']!, _singletonMeta),
      );
    }
    if (data.containsKey('tracking_enabled')) {
      context.handle(
        _trackingEnabledMeta,
        trackingEnabled.isAcceptableOrUnknown(
          data['tracking_enabled']!,
          _trackingEnabledMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_trackingEnabledMeta);
    }
    if (data.containsKey('estimates_enabled')) {
      context.handle(
        _estimatesEnabledMeta,
        estimatesEnabled.isAcceptableOrUnknown(
          data['estimates_enabled']!,
          _estimatesEnabledMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_estimatesEnabledMeta);
    }
    if (data.containsKey('preparation_window_days')) {
      context.handle(
        _preparationWindowDaysMeta,
        preparationWindowDays.isAcceptableOrUnknown(
          data['preparation_window_days']!,
          _preparationWindowDaysMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_preparationWindowDaysMeta);
    }
    if (data.containsKey('privacy_concealed')) {
      context.handle(
        _privacyConcealedMeta,
        privacyConcealed.isAcceptableOrUnknown(
          data['privacy_concealed']!,
          _privacyConcealedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_privacyConcealedMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {singleton};
  @override
  CycleTrackingSettingsRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CycleTrackingSettingsRow(
      singleton: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}singleton'],
      )!,
      trackingEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}tracking_enabled'],
      )!,
      estimatesEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}estimates_enabled'],
      )!,
      preparationWindowDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}preparation_window_days'],
      )!,
      privacyConcealed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}privacy_concealed'],
      )!,
    );
  }

  @override
  $CycleTrackingSettingsTable createAlias(String alias) {
    return $CycleTrackingSettingsTable(attachedDatabase, alias);
  }
}

class CycleTrackingSettingsRow extends DataClass
    implements Insertable<CycleTrackingSettingsRow> {
  final int singleton;
  final bool trackingEnabled;
  final bool estimatesEnabled;
  final int preparationWindowDays;
  final bool privacyConcealed;
  const CycleTrackingSettingsRow({
    required this.singleton,
    required this.trackingEnabled,
    required this.estimatesEnabled,
    required this.preparationWindowDays,
    required this.privacyConcealed,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['singleton'] = Variable<int>(singleton);
    map['tracking_enabled'] = Variable<bool>(trackingEnabled);
    map['estimates_enabled'] = Variable<bool>(estimatesEnabled);
    map['preparation_window_days'] = Variable<int>(preparationWindowDays);
    map['privacy_concealed'] = Variable<bool>(privacyConcealed);
    return map;
  }

  CycleTrackingSettingsCompanion toCompanion(bool nullToAbsent) {
    return CycleTrackingSettingsCompanion(
      singleton: Value(singleton),
      trackingEnabled: Value(trackingEnabled),
      estimatesEnabled: Value(estimatesEnabled),
      preparationWindowDays: Value(preparationWindowDays),
      privacyConcealed: Value(privacyConcealed),
    );
  }

  factory CycleTrackingSettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CycleTrackingSettingsRow(
      singleton: serializer.fromJson<int>(json['singleton']),
      trackingEnabled: serializer.fromJson<bool>(json['trackingEnabled']),
      estimatesEnabled: serializer.fromJson<bool>(json['estimatesEnabled']),
      preparationWindowDays: serializer.fromJson<int>(
        json['preparationWindowDays'],
      ),
      privacyConcealed: serializer.fromJson<bool>(json['privacyConcealed']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'singleton': serializer.toJson<int>(singleton),
      'trackingEnabled': serializer.toJson<bool>(trackingEnabled),
      'estimatesEnabled': serializer.toJson<bool>(estimatesEnabled),
      'preparationWindowDays': serializer.toJson<int>(preparationWindowDays),
      'privacyConcealed': serializer.toJson<bool>(privacyConcealed),
    };
  }

  CycleTrackingSettingsRow copyWith({
    int? singleton,
    bool? trackingEnabled,
    bool? estimatesEnabled,
    int? preparationWindowDays,
    bool? privacyConcealed,
  }) => CycleTrackingSettingsRow(
    singleton: singleton ?? this.singleton,
    trackingEnabled: trackingEnabled ?? this.trackingEnabled,
    estimatesEnabled: estimatesEnabled ?? this.estimatesEnabled,
    preparationWindowDays: preparationWindowDays ?? this.preparationWindowDays,
    privacyConcealed: privacyConcealed ?? this.privacyConcealed,
  );
  CycleTrackingSettingsRow copyWithCompanion(
    CycleTrackingSettingsCompanion data,
  ) {
    return CycleTrackingSettingsRow(
      singleton: data.singleton.present ? data.singleton.value : this.singleton,
      trackingEnabled: data.trackingEnabled.present
          ? data.trackingEnabled.value
          : this.trackingEnabled,
      estimatesEnabled: data.estimatesEnabled.present
          ? data.estimatesEnabled.value
          : this.estimatesEnabled,
      preparationWindowDays: data.preparationWindowDays.present
          ? data.preparationWindowDays.value
          : this.preparationWindowDays,
      privacyConcealed: data.privacyConcealed.present
          ? data.privacyConcealed.value
          : this.privacyConcealed,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CycleTrackingSettingsRow(')
          ..write('singleton: $singleton, ')
          ..write('trackingEnabled: $trackingEnabled, ')
          ..write('estimatesEnabled: $estimatesEnabled, ')
          ..write('preparationWindowDays: $preparationWindowDays, ')
          ..write('privacyConcealed: $privacyConcealed')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    singleton,
    trackingEnabled,
    estimatesEnabled,
    preparationWindowDays,
    privacyConcealed,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CycleTrackingSettingsRow &&
          other.singleton == this.singleton &&
          other.trackingEnabled == this.trackingEnabled &&
          other.estimatesEnabled == this.estimatesEnabled &&
          other.preparationWindowDays == this.preparationWindowDays &&
          other.privacyConcealed == this.privacyConcealed);
}

class CycleTrackingSettingsCompanion
    extends UpdateCompanion<CycleTrackingSettingsRow> {
  final Value<int> singleton;
  final Value<bool> trackingEnabled;
  final Value<bool> estimatesEnabled;
  final Value<int> preparationWindowDays;
  final Value<bool> privacyConcealed;
  const CycleTrackingSettingsCompanion({
    this.singleton = const Value.absent(),
    this.trackingEnabled = const Value.absent(),
    this.estimatesEnabled = const Value.absent(),
    this.preparationWindowDays = const Value.absent(),
    this.privacyConcealed = const Value.absent(),
  });
  CycleTrackingSettingsCompanion.insert({
    this.singleton = const Value.absent(),
    required bool trackingEnabled,
    required bool estimatesEnabled,
    required int preparationWindowDays,
    required bool privacyConcealed,
  }) : trackingEnabled = Value(trackingEnabled),
       estimatesEnabled = Value(estimatesEnabled),
       preparationWindowDays = Value(preparationWindowDays),
       privacyConcealed = Value(privacyConcealed);
  static Insertable<CycleTrackingSettingsRow> custom({
    Expression<int>? singleton,
    Expression<bool>? trackingEnabled,
    Expression<bool>? estimatesEnabled,
    Expression<int>? preparationWindowDays,
    Expression<bool>? privacyConcealed,
  }) {
    return RawValuesInsertable({
      if (singleton != null) 'singleton': singleton,
      if (trackingEnabled != null) 'tracking_enabled': trackingEnabled,
      if (estimatesEnabled != null) 'estimates_enabled': estimatesEnabled,
      if (preparationWindowDays != null)
        'preparation_window_days': preparationWindowDays,
      if (privacyConcealed != null) 'privacy_concealed': privacyConcealed,
    });
  }

  CycleTrackingSettingsCompanion copyWith({
    Value<int>? singleton,
    Value<bool>? trackingEnabled,
    Value<bool>? estimatesEnabled,
    Value<int>? preparationWindowDays,
    Value<bool>? privacyConcealed,
  }) {
    return CycleTrackingSettingsCompanion(
      singleton: singleton ?? this.singleton,
      trackingEnabled: trackingEnabled ?? this.trackingEnabled,
      estimatesEnabled: estimatesEnabled ?? this.estimatesEnabled,
      preparationWindowDays:
          preparationWindowDays ?? this.preparationWindowDays,
      privacyConcealed: privacyConcealed ?? this.privacyConcealed,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (singleton.present) {
      map['singleton'] = Variable<int>(singleton.value);
    }
    if (trackingEnabled.present) {
      map['tracking_enabled'] = Variable<bool>(trackingEnabled.value);
    }
    if (estimatesEnabled.present) {
      map['estimates_enabled'] = Variable<bool>(estimatesEnabled.value);
    }
    if (preparationWindowDays.present) {
      map['preparation_window_days'] = Variable<int>(
        preparationWindowDays.value,
      );
    }
    if (privacyConcealed.present) {
      map['privacy_concealed'] = Variable<bool>(privacyConcealed.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CycleTrackingSettingsCompanion(')
          ..write('singleton: $singleton, ')
          ..write('trackingEnabled: $trackingEnabled, ')
          ..write('estimatesEnabled: $estimatesEnabled, ')
          ..write('preparationWindowDays: $preparationWindowDays, ')
          ..write('privacyConcealed: $privacyConcealed')
          ..write(')'))
        .toString();
  }
}

class $CareInventoryItemsTable extends CareInventoryItems
    with TableInfo<$CareInventoryItemsTable, CareInventoryItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CareInventoryItemsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _categoryCodeMeta = const VerificationMeta(
    'categoryCode',
  );
  @override
  late final GeneratedColumn<String> categoryCode = GeneratedColumn<String>(
    'category_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<int> quantity = GeneratedColumn<int>(
    'quantity',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _minimumQuantityMeta = const VerificationMeta(
    'minimumQuantity',
  );
  @override
  late final GeneratedColumn<int> minimumQuantity = GeneratedColumn<int>(
    'minimum_quantity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitCodeMeta = const VerificationMeta(
    'unitCode',
  );
  @override
  late final GeneratedColumn<String> unitCode = GeneratedColumn<String>(
    'unit_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _brandMeta = const VerificationMeta('brand');
  @override
  late final GeneratedColumn<String> brand = GeneratedColumn<String>(
    'brand',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _expiryDateMeta = const VerificationMeta(
    'expiryDate',
  );
  @override
  late final GeneratedColumn<String> expiryDate = GeneratedColumn<String>(
    'expiry_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastCheckedAtMicrosMeta =
      const VerificationMeta('lastCheckedAtMicros');
  @override
  late final GeneratedColumn<int> lastCheckedAtMicros = GeneratedColumn<int>(
    'last_checked_at_micros',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMicrosMeta = const VerificationMeta(
    'createdAtMicros',
  );
  @override
  late final GeneratedColumn<int> createdAtMicros = GeneratedColumn<int>(
    'created_at_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modifiedAtMicrosMeta = const VerificationMeta(
    'modifiedAtMicros',
  );
  @override
  late final GeneratedColumn<int> modifiedAtMicros = GeneratedColumn<int>(
    'modified_at_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    categoryCode,
    quantity,
    minimumQuantity,
    unitCode,
    brand,
    notes,
    expiryDate,
    lastCheckedAtMicros,
    createdAtMicros,
    modifiedAtMicros,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'care_inventory_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<CareInventoryItemRow> instance, {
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
    if (data.containsKey('category_code')) {
      context.handle(
        _categoryCodeMeta,
        categoryCode.isAcceptableOrUnknown(
          data['category_code']!,
          _categoryCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_categoryCodeMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    }
    if (data.containsKey('minimum_quantity')) {
      context.handle(
        _minimumQuantityMeta,
        minimumQuantity.isAcceptableOrUnknown(
          data['minimum_quantity']!,
          _minimumQuantityMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_minimumQuantityMeta);
    }
    if (data.containsKey('unit_code')) {
      context.handle(
        _unitCodeMeta,
        unitCode.isAcceptableOrUnknown(data['unit_code']!, _unitCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_unitCodeMeta);
    }
    if (data.containsKey('brand')) {
      context.handle(
        _brandMeta,
        brand.isAcceptableOrUnknown(data['brand']!, _brandMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('expiry_date')) {
      context.handle(
        _expiryDateMeta,
        expiryDate.isAcceptableOrUnknown(data['expiry_date']!, _expiryDateMeta),
      );
    }
    if (data.containsKey('last_checked_at_micros')) {
      context.handle(
        _lastCheckedAtMicrosMeta,
        lastCheckedAtMicros.isAcceptableOrUnknown(
          data['last_checked_at_micros']!,
          _lastCheckedAtMicrosMeta,
        ),
      );
    }
    if (data.containsKey('created_at_micros')) {
      context.handle(
        _createdAtMicrosMeta,
        createdAtMicros.isAcceptableOrUnknown(
          data['created_at_micros']!,
          _createdAtMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMicrosMeta);
    }
    if (data.containsKey('modified_at_micros')) {
      context.handle(
        _modifiedAtMicrosMeta,
        modifiedAtMicros.isAcceptableOrUnknown(
          data['modified_at_micros']!,
          _modifiedAtMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_modifiedAtMicrosMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CareInventoryItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CareInventoryItemRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      categoryCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_code'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity'],
      ),
      minimumQuantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minimum_quantity'],
      )!,
      unitCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_code'],
      )!,
      brand: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}brand'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      expiryDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expiry_date'],
      ),
      lastCheckedAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_checked_at_micros'],
      ),
      createdAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_micros'],
      )!,
      modifiedAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}modified_at_micros'],
      )!,
    );
  }

  @override
  $CareInventoryItemsTable createAlias(String alias) {
    return $CareInventoryItemsTable(attachedDatabase, alias);
  }
}

class CareInventoryItemRow extends DataClass
    implements Insertable<CareInventoryItemRow> {
  final String id;
  final String name;
  final String categoryCode;
  final int? quantity;
  final int minimumQuantity;
  final String unitCode;
  final String? brand;
  final String? notes;
  final String? expiryDate;
  final int? lastCheckedAtMicros;
  final int createdAtMicros;
  final int modifiedAtMicros;
  const CareInventoryItemRow({
    required this.id,
    required this.name,
    required this.categoryCode,
    this.quantity,
    required this.minimumQuantity,
    required this.unitCode,
    this.brand,
    this.notes,
    this.expiryDate,
    this.lastCheckedAtMicros,
    required this.createdAtMicros,
    required this.modifiedAtMicros,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['category_code'] = Variable<String>(categoryCode);
    if (!nullToAbsent || quantity != null) {
      map['quantity'] = Variable<int>(quantity);
    }
    map['minimum_quantity'] = Variable<int>(minimumQuantity);
    map['unit_code'] = Variable<String>(unitCode);
    if (!nullToAbsent || brand != null) {
      map['brand'] = Variable<String>(brand);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || expiryDate != null) {
      map['expiry_date'] = Variable<String>(expiryDate);
    }
    if (!nullToAbsent || lastCheckedAtMicros != null) {
      map['last_checked_at_micros'] = Variable<int>(lastCheckedAtMicros);
    }
    map['created_at_micros'] = Variable<int>(createdAtMicros);
    map['modified_at_micros'] = Variable<int>(modifiedAtMicros);
    return map;
  }

  CareInventoryItemsCompanion toCompanion(bool nullToAbsent) {
    return CareInventoryItemsCompanion(
      id: Value(id),
      name: Value(name),
      categoryCode: Value(categoryCode),
      quantity: quantity == null && nullToAbsent
          ? const Value.absent()
          : Value(quantity),
      minimumQuantity: Value(minimumQuantity),
      unitCode: Value(unitCode),
      brand: brand == null && nullToAbsent
          ? const Value.absent()
          : Value(brand),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      expiryDate: expiryDate == null && nullToAbsent
          ? const Value.absent()
          : Value(expiryDate),
      lastCheckedAtMicros: lastCheckedAtMicros == null && nullToAbsent
          ? const Value.absent()
          : Value(lastCheckedAtMicros),
      createdAtMicros: Value(createdAtMicros),
      modifiedAtMicros: Value(modifiedAtMicros),
    );
  }

  factory CareInventoryItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CareInventoryItemRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      categoryCode: serializer.fromJson<String>(json['categoryCode']),
      quantity: serializer.fromJson<int?>(json['quantity']),
      minimumQuantity: serializer.fromJson<int>(json['minimumQuantity']),
      unitCode: serializer.fromJson<String>(json['unitCode']),
      brand: serializer.fromJson<String?>(json['brand']),
      notes: serializer.fromJson<String?>(json['notes']),
      expiryDate: serializer.fromJson<String?>(json['expiryDate']),
      lastCheckedAtMicros: serializer.fromJson<int?>(
        json['lastCheckedAtMicros'],
      ),
      createdAtMicros: serializer.fromJson<int>(json['createdAtMicros']),
      modifiedAtMicros: serializer.fromJson<int>(json['modifiedAtMicros']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'categoryCode': serializer.toJson<String>(categoryCode),
      'quantity': serializer.toJson<int?>(quantity),
      'minimumQuantity': serializer.toJson<int>(minimumQuantity),
      'unitCode': serializer.toJson<String>(unitCode),
      'brand': serializer.toJson<String?>(brand),
      'notes': serializer.toJson<String?>(notes),
      'expiryDate': serializer.toJson<String?>(expiryDate),
      'lastCheckedAtMicros': serializer.toJson<int?>(lastCheckedAtMicros),
      'createdAtMicros': serializer.toJson<int>(createdAtMicros),
      'modifiedAtMicros': serializer.toJson<int>(modifiedAtMicros),
    };
  }

  CareInventoryItemRow copyWith({
    String? id,
    String? name,
    String? categoryCode,
    Value<int?> quantity = const Value.absent(),
    int? minimumQuantity,
    String? unitCode,
    Value<String?> brand = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    Value<String?> expiryDate = const Value.absent(),
    Value<int?> lastCheckedAtMicros = const Value.absent(),
    int? createdAtMicros,
    int? modifiedAtMicros,
  }) => CareInventoryItemRow(
    id: id ?? this.id,
    name: name ?? this.name,
    categoryCode: categoryCode ?? this.categoryCode,
    quantity: quantity.present ? quantity.value : this.quantity,
    minimumQuantity: minimumQuantity ?? this.minimumQuantity,
    unitCode: unitCode ?? this.unitCode,
    brand: brand.present ? brand.value : this.brand,
    notes: notes.present ? notes.value : this.notes,
    expiryDate: expiryDate.present ? expiryDate.value : this.expiryDate,
    lastCheckedAtMicros: lastCheckedAtMicros.present
        ? lastCheckedAtMicros.value
        : this.lastCheckedAtMicros,
    createdAtMicros: createdAtMicros ?? this.createdAtMicros,
    modifiedAtMicros: modifiedAtMicros ?? this.modifiedAtMicros,
  );
  CareInventoryItemRow copyWithCompanion(CareInventoryItemsCompanion data) {
    return CareInventoryItemRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      categoryCode: data.categoryCode.present
          ? data.categoryCode.value
          : this.categoryCode,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      minimumQuantity: data.minimumQuantity.present
          ? data.minimumQuantity.value
          : this.minimumQuantity,
      unitCode: data.unitCode.present ? data.unitCode.value : this.unitCode,
      brand: data.brand.present ? data.brand.value : this.brand,
      notes: data.notes.present ? data.notes.value : this.notes,
      expiryDate: data.expiryDate.present
          ? data.expiryDate.value
          : this.expiryDate,
      lastCheckedAtMicros: data.lastCheckedAtMicros.present
          ? data.lastCheckedAtMicros.value
          : this.lastCheckedAtMicros,
      createdAtMicros: data.createdAtMicros.present
          ? data.createdAtMicros.value
          : this.createdAtMicros,
      modifiedAtMicros: data.modifiedAtMicros.present
          ? data.modifiedAtMicros.value
          : this.modifiedAtMicros,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CareInventoryItemRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('categoryCode: $categoryCode, ')
          ..write('quantity: $quantity, ')
          ..write('minimumQuantity: $minimumQuantity, ')
          ..write('unitCode: $unitCode, ')
          ..write('brand: $brand, ')
          ..write('notes: $notes, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('lastCheckedAtMicros: $lastCheckedAtMicros, ')
          ..write('createdAtMicros: $createdAtMicros, ')
          ..write('modifiedAtMicros: $modifiedAtMicros')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    categoryCode,
    quantity,
    minimumQuantity,
    unitCode,
    brand,
    notes,
    expiryDate,
    lastCheckedAtMicros,
    createdAtMicros,
    modifiedAtMicros,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CareInventoryItemRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.categoryCode == this.categoryCode &&
          other.quantity == this.quantity &&
          other.minimumQuantity == this.minimumQuantity &&
          other.unitCode == this.unitCode &&
          other.brand == this.brand &&
          other.notes == this.notes &&
          other.expiryDate == this.expiryDate &&
          other.lastCheckedAtMicros == this.lastCheckedAtMicros &&
          other.createdAtMicros == this.createdAtMicros &&
          other.modifiedAtMicros == this.modifiedAtMicros);
}

class CareInventoryItemsCompanion
    extends UpdateCompanion<CareInventoryItemRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> categoryCode;
  final Value<int?> quantity;
  final Value<int> minimumQuantity;
  final Value<String> unitCode;
  final Value<String?> brand;
  final Value<String?> notes;
  final Value<String?> expiryDate;
  final Value<int?> lastCheckedAtMicros;
  final Value<int> createdAtMicros;
  final Value<int> modifiedAtMicros;
  final Value<int> rowid;
  const CareInventoryItemsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.categoryCode = const Value.absent(),
    this.quantity = const Value.absent(),
    this.minimumQuantity = const Value.absent(),
    this.unitCode = const Value.absent(),
    this.brand = const Value.absent(),
    this.notes = const Value.absent(),
    this.expiryDate = const Value.absent(),
    this.lastCheckedAtMicros = const Value.absent(),
    this.createdAtMicros = const Value.absent(),
    this.modifiedAtMicros = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CareInventoryItemsCompanion.insert({
    required String id,
    required String name,
    required String categoryCode,
    this.quantity = const Value.absent(),
    required int minimumQuantity,
    required String unitCode,
    this.brand = const Value.absent(),
    this.notes = const Value.absent(),
    this.expiryDate = const Value.absent(),
    this.lastCheckedAtMicros = const Value.absent(),
    required int createdAtMicros,
    required int modifiedAtMicros,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       categoryCode = Value(categoryCode),
       minimumQuantity = Value(minimumQuantity),
       unitCode = Value(unitCode),
       createdAtMicros = Value(createdAtMicros),
       modifiedAtMicros = Value(modifiedAtMicros);
  static Insertable<CareInventoryItemRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? categoryCode,
    Expression<int>? quantity,
    Expression<int>? minimumQuantity,
    Expression<String>? unitCode,
    Expression<String>? brand,
    Expression<String>? notes,
    Expression<String>? expiryDate,
    Expression<int>? lastCheckedAtMicros,
    Expression<int>? createdAtMicros,
    Expression<int>? modifiedAtMicros,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (categoryCode != null) 'category_code': categoryCode,
      if (quantity != null) 'quantity': quantity,
      if (minimumQuantity != null) 'minimum_quantity': minimumQuantity,
      if (unitCode != null) 'unit_code': unitCode,
      if (brand != null) 'brand': brand,
      if (notes != null) 'notes': notes,
      if (expiryDate != null) 'expiry_date': expiryDate,
      if (lastCheckedAtMicros != null)
        'last_checked_at_micros': lastCheckedAtMicros,
      if (createdAtMicros != null) 'created_at_micros': createdAtMicros,
      if (modifiedAtMicros != null) 'modified_at_micros': modifiedAtMicros,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CareInventoryItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? categoryCode,
    Value<int?>? quantity,
    Value<int>? minimumQuantity,
    Value<String>? unitCode,
    Value<String?>? brand,
    Value<String?>? notes,
    Value<String?>? expiryDate,
    Value<int?>? lastCheckedAtMicros,
    Value<int>? createdAtMicros,
    Value<int>? modifiedAtMicros,
    Value<int>? rowid,
  }) {
    return CareInventoryItemsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      categoryCode: categoryCode ?? this.categoryCode,
      quantity: quantity ?? this.quantity,
      minimumQuantity: minimumQuantity ?? this.minimumQuantity,
      unitCode: unitCode ?? this.unitCode,
      brand: brand ?? this.brand,
      notes: notes ?? this.notes,
      expiryDate: expiryDate ?? this.expiryDate,
      lastCheckedAtMicros: lastCheckedAtMicros ?? this.lastCheckedAtMicros,
      createdAtMicros: createdAtMicros ?? this.createdAtMicros,
      modifiedAtMicros: modifiedAtMicros ?? this.modifiedAtMicros,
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
    if (categoryCode.present) {
      map['category_code'] = Variable<String>(categoryCode.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (minimumQuantity.present) {
      map['minimum_quantity'] = Variable<int>(minimumQuantity.value);
    }
    if (unitCode.present) {
      map['unit_code'] = Variable<String>(unitCode.value);
    }
    if (brand.present) {
      map['brand'] = Variable<String>(brand.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (expiryDate.present) {
      map['expiry_date'] = Variable<String>(expiryDate.value);
    }
    if (lastCheckedAtMicros.present) {
      map['last_checked_at_micros'] = Variable<int>(lastCheckedAtMicros.value);
    }
    if (createdAtMicros.present) {
      map['created_at_micros'] = Variable<int>(createdAtMicros.value);
    }
    if (modifiedAtMicros.present) {
      map['modified_at_micros'] = Variable<int>(modifiedAtMicros.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CareInventoryItemsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('categoryCode: $categoryCode, ')
          ..write('quantity: $quantity, ')
          ..write('minimumQuantity: $minimumQuantity, ')
          ..write('unitCode: $unitCode, ')
          ..write('brand: $brand, ')
          ..write('notes: $notes, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('lastCheckedAtMicros: $lastCheckedAtMicros, ')
          ..write('createdAtMicros: $createdAtMicros, ')
          ..write('modifiedAtMicros: $modifiedAtMicros, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SavedIdeasTable extends SavedIdeas
    with TableInfo<$SavedIdeasTable, SavedIdeaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedIdeasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeCodeMeta = const VerificationMeta(
    'typeCode',
  );
  @override
  late final GeneratedColumn<String> typeCode = GeneratedColumn<String>(
    'type_code',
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
  static const VerificationMeta _categoryCodeMeta = const VerificationMeta(
    'categoryCode',
  );
  @override
  late final GeneratedColumn<String> categoryCode = GeneratedColumn<String>(
    'category_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMicrosMeta = const VerificationMeta(
    'createdAtMicros',
  );
  @override
  late final GeneratedColumn<int> createdAtMicros = GeneratedColumn<int>(
    'created_at_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modifiedAtMicrosMeta = const VerificationMeta(
    'modifiedAtMicros',
  );
  @override
  late final GeneratedColumn<int> modifiedAtMicros = GeneratedColumn<int>(
    'modified_at_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    typeCode,
    description,
    categoryCode,
    createdAtMicros,
    modifiedAtMicros,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_ideas';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedIdeaRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('type_code')) {
      context.handle(
        _typeCodeMeta,
        typeCode.isAcceptableOrUnknown(data['type_code']!, _typeCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeCodeMeta);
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
    if (data.containsKey('category_code')) {
      context.handle(
        _categoryCodeMeta,
        categoryCode.isAcceptableOrUnknown(
          data['category_code']!,
          _categoryCodeMeta,
        ),
      );
    }
    if (data.containsKey('created_at_micros')) {
      context.handle(
        _createdAtMicrosMeta,
        createdAtMicros.isAcceptableOrUnknown(
          data['created_at_micros']!,
          _createdAtMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMicrosMeta);
    }
    if (data.containsKey('modified_at_micros')) {
      context.handle(
        _modifiedAtMicrosMeta,
        modifiedAtMicros.isAcceptableOrUnknown(
          data['modified_at_micros']!,
          _modifiedAtMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_modifiedAtMicrosMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavedIdeaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedIdeaRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      typeCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type_code'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      categoryCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_code'],
      ),
      createdAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_micros'],
      )!,
      modifiedAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}modified_at_micros'],
      )!,
    );
  }

  @override
  $SavedIdeasTable createAlias(String alias) {
    return $SavedIdeasTable(attachedDatabase, alias);
  }
}

class SavedIdeaRow extends DataClass implements Insertable<SavedIdeaRow> {
  final String id;
  final String title;
  final String typeCode;
  final String? description;
  final String? categoryCode;
  final int createdAtMicros;
  final int modifiedAtMicros;
  const SavedIdeaRow({
    required this.id,
    required this.title,
    required this.typeCode,
    this.description,
    this.categoryCode,
    required this.createdAtMicros,
    required this.modifiedAtMicros,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['type_code'] = Variable<String>(typeCode);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || categoryCode != null) {
      map['category_code'] = Variable<String>(categoryCode);
    }
    map['created_at_micros'] = Variable<int>(createdAtMicros);
    map['modified_at_micros'] = Variable<int>(modifiedAtMicros);
    return map;
  }

  SavedIdeasCompanion toCompanion(bool nullToAbsent) {
    return SavedIdeasCompanion(
      id: Value(id),
      title: Value(title),
      typeCode: Value(typeCode),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      categoryCode: categoryCode == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryCode),
      createdAtMicros: Value(createdAtMicros),
      modifiedAtMicros: Value(modifiedAtMicros),
    );
  }

  factory SavedIdeaRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedIdeaRow(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      typeCode: serializer.fromJson<String>(json['typeCode']),
      description: serializer.fromJson<String?>(json['description']),
      categoryCode: serializer.fromJson<String?>(json['categoryCode']),
      createdAtMicros: serializer.fromJson<int>(json['createdAtMicros']),
      modifiedAtMicros: serializer.fromJson<int>(json['modifiedAtMicros']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'typeCode': serializer.toJson<String>(typeCode),
      'description': serializer.toJson<String?>(description),
      'categoryCode': serializer.toJson<String?>(categoryCode),
      'createdAtMicros': serializer.toJson<int>(createdAtMicros),
      'modifiedAtMicros': serializer.toJson<int>(modifiedAtMicros),
    };
  }

  SavedIdeaRow copyWith({
    String? id,
    String? title,
    String? typeCode,
    Value<String?> description = const Value.absent(),
    Value<String?> categoryCode = const Value.absent(),
    int? createdAtMicros,
    int? modifiedAtMicros,
  }) => SavedIdeaRow(
    id: id ?? this.id,
    title: title ?? this.title,
    typeCode: typeCode ?? this.typeCode,
    description: description.present ? description.value : this.description,
    categoryCode: categoryCode.present ? categoryCode.value : this.categoryCode,
    createdAtMicros: createdAtMicros ?? this.createdAtMicros,
    modifiedAtMicros: modifiedAtMicros ?? this.modifiedAtMicros,
  );
  SavedIdeaRow copyWithCompanion(SavedIdeasCompanion data) {
    return SavedIdeaRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      typeCode: data.typeCode.present ? data.typeCode.value : this.typeCode,
      description: data.description.present
          ? data.description.value
          : this.description,
      categoryCode: data.categoryCode.present
          ? data.categoryCode.value
          : this.categoryCode,
      createdAtMicros: data.createdAtMicros.present
          ? data.createdAtMicros.value
          : this.createdAtMicros,
      modifiedAtMicros: data.modifiedAtMicros.present
          ? data.modifiedAtMicros.value
          : this.modifiedAtMicros,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedIdeaRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('typeCode: $typeCode, ')
          ..write('description: $description, ')
          ..write('categoryCode: $categoryCode, ')
          ..write('createdAtMicros: $createdAtMicros, ')
          ..write('modifiedAtMicros: $modifiedAtMicros')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    typeCode,
    description,
    categoryCode,
    createdAtMicros,
    modifiedAtMicros,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedIdeaRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.typeCode == this.typeCode &&
          other.description == this.description &&
          other.categoryCode == this.categoryCode &&
          other.createdAtMicros == this.createdAtMicros &&
          other.modifiedAtMicros == this.modifiedAtMicros);
}

class SavedIdeasCompanion extends UpdateCompanion<SavedIdeaRow> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> typeCode;
  final Value<String?> description;
  final Value<String?> categoryCode;
  final Value<int> createdAtMicros;
  final Value<int> modifiedAtMicros;
  final Value<int> rowid;
  const SavedIdeasCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.typeCode = const Value.absent(),
    this.description = const Value.absent(),
    this.categoryCode = const Value.absent(),
    this.createdAtMicros = const Value.absent(),
    this.modifiedAtMicros = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SavedIdeasCompanion.insert({
    required String id,
    required String title,
    required String typeCode,
    this.description = const Value.absent(),
    this.categoryCode = const Value.absent(),
    required int createdAtMicros,
    required int modifiedAtMicros,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       typeCode = Value(typeCode),
       createdAtMicros = Value(createdAtMicros),
       modifiedAtMicros = Value(modifiedAtMicros);
  static Insertable<SavedIdeaRow> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? typeCode,
    Expression<String>? description,
    Expression<String>? categoryCode,
    Expression<int>? createdAtMicros,
    Expression<int>? modifiedAtMicros,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (typeCode != null) 'type_code': typeCode,
      if (description != null) 'description': description,
      if (categoryCode != null) 'category_code': categoryCode,
      if (createdAtMicros != null) 'created_at_micros': createdAtMicros,
      if (modifiedAtMicros != null) 'modified_at_micros': modifiedAtMicros,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SavedIdeasCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? typeCode,
    Value<String?>? description,
    Value<String?>? categoryCode,
    Value<int>? createdAtMicros,
    Value<int>? modifiedAtMicros,
    Value<int>? rowid,
  }) {
    return SavedIdeasCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      typeCode: typeCode ?? this.typeCode,
      description: description ?? this.description,
      categoryCode: categoryCode ?? this.categoryCode,
      createdAtMicros: createdAtMicros ?? this.createdAtMicros,
      modifiedAtMicros: modifiedAtMicros ?? this.modifiedAtMicros,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (typeCode.present) {
      map['type_code'] = Variable<String>(typeCode.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (categoryCode.present) {
      map['category_code'] = Variable<String>(categoryCode.value);
    }
    if (createdAtMicros.present) {
      map['created_at_micros'] = Variable<int>(createdAtMicros.value);
    }
    if (modifiedAtMicros.present) {
      map['modified_at_micros'] = Variable<int>(modifiedAtMicros.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedIdeasCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('typeCode: $typeCode, ')
          ..write('description: $description, ')
          ..write('categoryCode: $categoryCode, ')
          ..write('createdAtMicros: $createdAtMicros, ')
          ..write('modifiedAtMicros: $modifiedAtMicros, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$TogetherFoundationDatabase extends GeneratedDatabase {
  _$TogetherFoundationDatabase(QueryExecutor e) : super(e);
  $TogetherFoundationDatabaseManager get managers =>
      $TogetherFoundationDatabaseManager(this);
  late final $StorageMetadataTable storageMetadata = $StorageMetadataTable(
    this,
  );
  late final $ActivityDefinitionsTable activityDefinitions =
      $ActivityDefinitionsTable(this);
  late final $ActivityContextsTable activityContexts = $ActivityContextsTable(
    this,
  );
  late final $RecordedActionsTable recordedActions = $RecordedActionsTable(
    this,
  );
  late final $ActivitySnapshotsTable activitySnapshots =
      $ActivitySnapshotsTable(this);
  late final $PartnerPreferencesTable partnerPreferences =
      $PartnerPreferencesTable(this);
  late final $PartnerPreferenceContextsTable partnerPreferenceContexts =
      $PartnerPreferenceContextsTable(this);
  late final $CycleConsentEventsTable cycleConsentEvents =
      $CycleConsentEventsTable(this);
  late final $CycleRecordsTable cycleRecords = $CycleRecordsTable(this);
  late final $CycleTrackingSettingsTable cycleTrackingSettings =
      $CycleTrackingSettingsTable(this);
  late final $CareInventoryItemsTable careInventoryItems =
      $CareInventoryItemsTable(this);
  late final $SavedIdeasTable savedIdeas = $SavedIdeasTable(this);
  late final Index idxActivityDefinitionsCategory = Index(
    'idx_activity_definitions_category',
    'CREATE INDEX idx_activity_definitions_category ON activity_definitions (category_code)',
  );
  late final Index idxActivityContextsContext = Index(
    'idx_activity_contexts_context',
    'CREATE INDEX idx_activity_contexts_context ON activity_contexts (context_code)',
  );
  late final Index idxRecordedActionsLocalDateCategory = Index(
    'idx_recorded_actions_local_date_category',
    'CREATE INDEX idx_recorded_actions_local_date_category ON recorded_actions (original_local_date, category_code)',
  );
  late final Index idxRecordedActionsActivity = Index(
    'idx_recorded_actions_activity',
    'CREATE INDEX idx_recorded_actions_activity ON recorded_actions (activity_definition_id)',
  );
  late final Index idxPartnerPreferencesCategoryType = Index(
    'idx_partner_preferences_category_type',
    'CREATE INDEX idx_partner_preferences_category_type ON partner_preferences (category_code, type_code)',
  );
  late final Index idxPartnerPreferencesExpiry = Index(
    'idx_partner_preferences_expiry',
    'CREATE INDEX idx_partner_preferences_expiry ON partner_preferences (expires_on)',
  );
  late final Index idxPartnerPreferenceContextsContext = Index(
    'idx_partner_preference_contexts_context',
    'CREATE INDEX idx_partner_preference_contexts_context ON partner_preference_contexts (context_code)',
  );
  late final Index idxCycleConsentEventsOccurred = Index(
    'idx_cycle_consent_events_occurred',
    'CREATE INDEX idx_cycle_consent_events_occurred ON cycle_consent_events (occurred_at_micros, sequence)',
  );
  late final Index idxCycleRecordsStartDate = Index(
    'idx_cycle_records_start_date',
    'CREATE INDEX idx_cycle_records_start_date ON cycle_records (start_date)',
  );
  late final Index idxCareInventoryCategory = Index(
    'idx_care_inventory_category',
    'CREATE INDEX idx_care_inventory_category ON care_inventory_items (category_code)',
  );
  late final Index idxCareInventoryExpiry = Index(
    'idx_care_inventory_expiry',
    'CREATE INDEX idx_care_inventory_expiry ON care_inventory_items (expiry_date)',
  );
  late final Index idxSavedIdeasType = Index(
    'idx_saved_ideas_type',
    'CREATE INDEX idx_saved_ideas_type ON saved_ideas (type_code)',
  );
  late final Index idxSavedIdeasCategory = Index(
    'idx_saved_ideas_category',
    'CREATE INDEX idx_saved_ideas_category ON saved_ideas (category_code)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    storageMetadata,
    activityDefinitions,
    activityContexts,
    recordedActions,
    activitySnapshots,
    partnerPreferences,
    partnerPreferenceContexts,
    cycleConsentEvents,
    cycleRecords,
    cycleTrackingSettings,
    careInventoryItems,
    savedIdeas,
    idxActivityDefinitionsCategory,
    idxActivityContextsContext,
    idxRecordedActionsLocalDateCategory,
    idxRecordedActionsActivity,
    idxPartnerPreferencesCategoryType,
    idxPartnerPreferencesExpiry,
    idxPartnerPreferenceContextsContext,
    idxCycleConsentEventsOccurred,
    idxCycleRecordsStartDate,
    idxCareInventoryCategory,
    idxCareInventoryExpiry,
    idxSavedIdeasType,
    idxSavedIdeasCategory,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'activity_definitions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('activity_contexts', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'recorded_actions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('recorded_actions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'recorded_actions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('activity_snapshots', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'partner_preferences',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('partner_preference_contexts', kind: UpdateKind.delete),
      ],
    ),
  ]);
}

typedef $$StorageMetadataTableCreateCompanionBuilder =
    StorageMetadataCompanion Function({
      Value<int> singleton,
      required int formatVersion,
    });
typedef $$StorageMetadataTableUpdateCompanionBuilder =
    StorageMetadataCompanion Function({
      Value<int> singleton,
      Value<int> formatVersion,
    });

class $$StorageMetadataTableFilterComposer
    extends Composer<_$TogetherFoundationDatabase, $StorageMetadataTable> {
  $$StorageMetadataTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get singleton => $composableBuilder(
    column: $table.singleton,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get formatVersion => $composableBuilder(
    column: $table.formatVersion,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StorageMetadataTableOrderingComposer
    extends Composer<_$TogetherFoundationDatabase, $StorageMetadataTable> {
  $$StorageMetadataTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get singleton => $composableBuilder(
    column: $table.singleton,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get formatVersion => $composableBuilder(
    column: $table.formatVersion,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StorageMetadataTableAnnotationComposer
    extends Composer<_$TogetherFoundationDatabase, $StorageMetadataTable> {
  $$StorageMetadataTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get singleton =>
      $composableBuilder(column: $table.singleton, builder: (column) => column);

  GeneratedColumn<int> get formatVersion => $composableBuilder(
    column: $table.formatVersion,
    builder: (column) => column,
  );
}

class $$StorageMetadataTableTableManager
    extends
        RootTableManager<
          _$TogetherFoundationDatabase,
          $StorageMetadataTable,
          StorageMetadataRow,
          $$StorageMetadataTableFilterComposer,
          $$StorageMetadataTableOrderingComposer,
          $$StorageMetadataTableAnnotationComposer,
          $$StorageMetadataTableCreateCompanionBuilder,
          $$StorageMetadataTableUpdateCompanionBuilder,
          (
            StorageMetadataRow,
            BaseReferences<
              _$TogetherFoundationDatabase,
              $StorageMetadataTable,
              StorageMetadataRow
            >,
          ),
          StorageMetadataRow,
          PrefetchHooks Function()
        > {
  $$StorageMetadataTableTableManager(
    _$TogetherFoundationDatabase db,
    $StorageMetadataTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StorageMetadataTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StorageMetadataTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StorageMetadataTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> singleton = const Value.absent(),
                Value<int> formatVersion = const Value.absent(),
              }) => StorageMetadataCompanion(
                singleton: singleton,
                formatVersion: formatVersion,
              ),
          createCompanionCallback:
              ({
                Value<int> singleton = const Value.absent(),
                required int formatVersion,
              }) => StorageMetadataCompanion.insert(
                singleton: singleton,
                formatVersion: formatVersion,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StorageMetadataTable, StorageMetadataRow>(table),
                  BaseReferences<
                    _$TogetherFoundationDatabase,
                    $StorageMetadataTable,
                    StorageMetadataRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StorageMetadataTableProcessedTableManager =
    ProcessedTableManager<
      _$TogetherFoundationDatabase,
      $StorageMetadataTable,
      StorageMetadataRow,
      $$StorageMetadataTableFilterComposer,
      $$StorageMetadataTableOrderingComposer,
      $$StorageMetadataTableAnnotationComposer,
      $$StorageMetadataTableCreateCompanionBuilder,
      $$StorageMetadataTableUpdateCompanionBuilder,
      (
        StorageMetadataRow,
        BaseReferences<
          _$TogetherFoundationDatabase,
          $StorageMetadataTable,
          StorageMetadataRow
        >,
      ),
      StorageMetadataRow,
      PrefetchHooks Function()
    >;
typedef $$ActivityDefinitionsTableCreateCompanionBuilder =
    ActivityDefinitionsCompanion Function({
      required String id,
      required String name,
      required String categoryCode,
      Value<String?> description,
      Value<int?> estimatedDurationMinutes,
      Value<String?> personalNotes,
      required bool requiresPreparation,
      Value<String?> preparationNotes,
      required bool planningAvailable,
      required int createdAtMicros,
      required int modifiedAtMicros,
      Value<int> rowid,
    });
typedef $$ActivityDefinitionsTableUpdateCompanionBuilder =
    ActivityDefinitionsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> categoryCode,
      Value<String?> description,
      Value<int?> estimatedDurationMinutes,
      Value<String?> personalNotes,
      Value<bool> requiresPreparation,
      Value<String?> preparationNotes,
      Value<bool> planningAvailable,
      Value<int> createdAtMicros,
      Value<int> modifiedAtMicros,
      Value<int> rowid,
    });

final class $$ActivityDefinitionsTableReferences
    extends
        BaseReferences<
          _$TogetherFoundationDatabase,
          $ActivityDefinitionsTable,
          ActivityDefinitionRow
        > {
  $$ActivityDefinitionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$ActivityContextsTable, List<ActivityContextRow>>
  _activityContextsRefsTable(_$TogetherFoundationDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.activityContexts,
        aliasName: 'activity_definitions__id__activity_contexts__activity_id',
      );

  $$ActivityContextsTableProcessedTableManager get activityContextsRefs {
    final manager = $$ActivityContextsTableTableManager(
      $_db,
      $_db.activityContexts,
    ).filter((f) => f.activityId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _activityContextsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ActivityDefinitionsTableFilterComposer
    extends Composer<_$TogetherFoundationDatabase, $ActivityDefinitionsTable> {
  $$ActivityDefinitionsTableFilterComposer({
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

  ColumnFilters<String> get categoryCode => $composableBuilder(
    column: $table.categoryCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get estimatedDurationMinutes => $composableBuilder(
    column: $table.estimatedDurationMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get personalNotes => $composableBuilder(
    column: $table.personalNotes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get requiresPreparation => $composableBuilder(
    column: $table.requiresPreparation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get preparationNotes => $composableBuilder(
    column: $table.preparationNotes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get planningAvailable => $composableBuilder(
    column: $table.planningAvailable,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get modifiedAtMicros => $composableBuilder(
    column: $table.modifiedAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> activityContextsRefs(
    Expression<bool> Function($$ActivityContextsTableFilterComposer f) f,
  ) {
    final $$ActivityContextsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.activityContexts,
      getReferencedColumn: (t) => t.activityId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivityContextsTableFilterComposer(
            $db: $db,
            $table: $db.activityContexts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ActivityDefinitionsTableOrderingComposer
    extends Composer<_$TogetherFoundationDatabase, $ActivityDefinitionsTable> {
  $$ActivityDefinitionsTableOrderingComposer({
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

  ColumnOrderings<String> get categoryCode => $composableBuilder(
    column: $table.categoryCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get estimatedDurationMinutes => $composableBuilder(
    column: $table.estimatedDurationMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get personalNotes => $composableBuilder(
    column: $table.personalNotes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get requiresPreparation => $composableBuilder(
    column: $table.requiresPreparation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get preparationNotes => $composableBuilder(
    column: $table.preparationNotes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get planningAvailable => $composableBuilder(
    column: $table.planningAvailable,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get modifiedAtMicros => $composableBuilder(
    column: $table.modifiedAtMicros,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ActivityDefinitionsTableAnnotationComposer
    extends Composer<_$TogetherFoundationDatabase, $ActivityDefinitionsTable> {
  $$ActivityDefinitionsTableAnnotationComposer({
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

  GeneratedColumn<String> get categoryCode => $composableBuilder(
    column: $table.categoryCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<int> get estimatedDurationMinutes => $composableBuilder(
    column: $table.estimatedDurationMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get personalNotes => $composableBuilder(
    column: $table.personalNotes,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get requiresPreparation => $composableBuilder(
    column: $table.requiresPreparation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get preparationNotes => $composableBuilder(
    column: $table.preparationNotes,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get planningAvailable => $composableBuilder(
    column: $table.planningAvailable,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => column,
  );

  GeneratedColumn<int> get modifiedAtMicros => $composableBuilder(
    column: $table.modifiedAtMicros,
    builder: (column) => column,
  );

  Expression<T> activityContextsRefs<T extends Object>(
    Expression<T> Function($$ActivityContextsTableAnnotationComposer a) f,
  ) {
    final $$ActivityContextsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.activityContexts,
      getReferencedColumn: (t) => t.activityId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivityContextsTableAnnotationComposer(
            $db: $db,
            $table: $db.activityContexts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ActivityDefinitionsTableTableManager
    extends
        RootTableManager<
          _$TogetherFoundationDatabase,
          $ActivityDefinitionsTable,
          ActivityDefinitionRow,
          $$ActivityDefinitionsTableFilterComposer,
          $$ActivityDefinitionsTableOrderingComposer,
          $$ActivityDefinitionsTableAnnotationComposer,
          $$ActivityDefinitionsTableCreateCompanionBuilder,
          $$ActivityDefinitionsTableUpdateCompanionBuilder,
          (ActivityDefinitionRow, $$ActivityDefinitionsTableReferences),
          ActivityDefinitionRow,
          PrefetchHooks Function({bool activityContextsRefs})
        > {
  $$ActivityDefinitionsTableTableManager(
    _$TogetherFoundationDatabase db,
    $ActivityDefinitionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ActivityDefinitionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ActivityDefinitionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ActivityDefinitionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> categoryCode = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<int?> estimatedDurationMinutes = const Value.absent(),
                Value<String?> personalNotes = const Value.absent(),
                Value<bool> requiresPreparation = const Value.absent(),
                Value<String?> preparationNotes = const Value.absent(),
                Value<bool> planningAvailable = const Value.absent(),
                Value<int> createdAtMicros = const Value.absent(),
                Value<int> modifiedAtMicros = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ActivityDefinitionsCompanion(
                id: id,
                name: name,
                categoryCode: categoryCode,
                description: description,
                estimatedDurationMinutes: estimatedDurationMinutes,
                personalNotes: personalNotes,
                requiresPreparation: requiresPreparation,
                preparationNotes: preparationNotes,
                planningAvailable: planningAvailable,
                createdAtMicros: createdAtMicros,
                modifiedAtMicros: modifiedAtMicros,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String categoryCode,
                Value<String?> description = const Value.absent(),
                Value<int?> estimatedDurationMinutes = const Value.absent(),
                Value<String?> personalNotes = const Value.absent(),
                required bool requiresPreparation,
                Value<String?> preparationNotes = const Value.absent(),
                required bool planningAvailable,
                required int createdAtMicros,
                required int modifiedAtMicros,
                Value<int> rowid = const Value.absent(),
              }) => ActivityDefinitionsCompanion.insert(
                id: id,
                name: name,
                categoryCode: categoryCode,
                description: description,
                estimatedDurationMinutes: estimatedDurationMinutes,
                personalNotes: personalNotes,
                requiresPreparation: requiresPreparation,
                preparationNotes: preparationNotes,
                planningAvailable: planningAvailable,
                createdAtMicros: createdAtMicros,
                modifiedAtMicros: modifiedAtMicros,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ActivityDefinitionsTable, ActivityDefinitionRow>(
                    table,
                  ),
                  $$ActivityDefinitionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({activityContextsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (activityContextsRefs) db.activityContexts,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (activityContextsRefs)
                    await $_getPrefetchedDataByColumns<
                      ActivityDefinitionRow,
                      $ActivityDefinitionsTable,
                      ActivityContextRow,
                      $ActivityContextsTable
                    >(
                      currentTable: table,
                      referencedTable: $$ActivityDefinitionsTableReferences
                          ._activityContextsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ActivityDefinitionsTableReferences(
                            db,
                            table,
                            p0,
                          ).activityContextsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'activity_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ActivityDefinitionsTableProcessedTableManager =
    ProcessedTableManager<
      _$TogetherFoundationDatabase,
      $ActivityDefinitionsTable,
      ActivityDefinitionRow,
      $$ActivityDefinitionsTableFilterComposer,
      $$ActivityDefinitionsTableOrderingComposer,
      $$ActivityDefinitionsTableAnnotationComposer,
      $$ActivityDefinitionsTableCreateCompanionBuilder,
      $$ActivityDefinitionsTableUpdateCompanionBuilder,
      (ActivityDefinitionRow, $$ActivityDefinitionsTableReferences),
      ActivityDefinitionRow,
      PrefetchHooks Function({bool activityContextsRefs})
    >;
typedef $$ActivityContextsTableCreateCompanionBuilder =
    ActivityContextsCompanion Function({
      required String activityId,
      required String contextCode,
      Value<int> rowid,
    });
typedef $$ActivityContextsTableUpdateCompanionBuilder =
    ActivityContextsCompanion Function({
      Value<String> activityId,
      Value<String> contextCode,
      Value<int> rowid,
    });

final class $$ActivityContextsTableReferences
    extends
        BaseReferences<
          _$TogetherFoundationDatabase,
          $ActivityContextsTable,
          ActivityContextRow
        > {
  $$ActivityContextsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ActivityDefinitionsTable _activityIdTable(
    _$TogetherFoundationDatabase db,
  ) => db.activityDefinitions.createAlias(
    'activity_contexts__activity_id__activity_definitions__id',
  );

  $$ActivityDefinitionsTableProcessedTableManager get activityId {
    final $_column = $_itemColumn<String>('activity_id')!;

    final manager = $$ActivityDefinitionsTableTableManager(
      $_db,
      $_db.activityDefinitions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_activityIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ActivityContextsTableFilterComposer
    extends Composer<_$TogetherFoundationDatabase, $ActivityContextsTable> {
  $$ActivityContextsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get contextCode => $composableBuilder(
    column: $table.contextCode,
    builder: (column) => ColumnFilters(column),
  );

  $$ActivityDefinitionsTableFilterComposer get activityId {
    final $$ActivityDefinitionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.activityId,
      referencedTable: $db.activityDefinitions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivityDefinitionsTableFilterComposer(
            $db: $db,
            $table: $db.activityDefinitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ActivityContextsTableOrderingComposer
    extends Composer<_$TogetherFoundationDatabase, $ActivityContextsTable> {
  $$ActivityContextsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get contextCode => $composableBuilder(
    column: $table.contextCode,
    builder: (column) => ColumnOrderings(column),
  );

  $$ActivityDefinitionsTableOrderingComposer get activityId {
    final $$ActivityDefinitionsTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.activityId,
          referencedTable: $db.activityDefinitions,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ActivityDefinitionsTableOrderingComposer(
                $db: $db,
                $table: $db.activityDefinitions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$ActivityContextsTableAnnotationComposer
    extends Composer<_$TogetherFoundationDatabase, $ActivityContextsTable> {
  $$ActivityContextsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get contextCode => $composableBuilder(
    column: $table.contextCode,
    builder: (column) => column,
  );

  $$ActivityDefinitionsTableAnnotationComposer get activityId {
    final $$ActivityDefinitionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.activityId,
          referencedTable: $db.activityDefinitions,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ActivityDefinitionsTableAnnotationComposer(
                $db: $db,
                $table: $db.activityDefinitions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$ActivityContextsTableTableManager
    extends
        RootTableManager<
          _$TogetherFoundationDatabase,
          $ActivityContextsTable,
          ActivityContextRow,
          $$ActivityContextsTableFilterComposer,
          $$ActivityContextsTableOrderingComposer,
          $$ActivityContextsTableAnnotationComposer,
          $$ActivityContextsTableCreateCompanionBuilder,
          $$ActivityContextsTableUpdateCompanionBuilder,
          (ActivityContextRow, $$ActivityContextsTableReferences),
          ActivityContextRow,
          PrefetchHooks Function({bool activityId})
        > {
  $$ActivityContextsTableTableManager(
    _$TogetherFoundationDatabase db,
    $ActivityContextsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ActivityContextsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ActivityContextsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ActivityContextsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> activityId = const Value.absent(),
                Value<String> contextCode = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ActivityContextsCompanion(
                activityId: activityId,
                contextCode: contextCode,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String activityId,
                required String contextCode,
                Value<int> rowid = const Value.absent(),
              }) => ActivityContextsCompanion.insert(
                activityId: activityId,
                contextCode: contextCode,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ActivityContextsTable, ActivityContextRow>(
                    table,
                  ),
                  $$ActivityContextsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({activityId = false}) {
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
                    if (activityId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.activityId,
                        referencedTable: $$ActivityContextsTableReferences
                            ._activityIdTable(db),
                        referencedColumn: $$ActivityContextsTableReferences
                            ._activityIdTable(db)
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

typedef $$ActivityContextsTableProcessedTableManager =
    ProcessedTableManager<
      _$TogetherFoundationDatabase,
      $ActivityContextsTable,
      ActivityContextRow,
      $$ActivityContextsTableFilterComposer,
      $$ActivityContextsTableOrderingComposer,
      $$ActivityContextsTableAnnotationComposer,
      $$ActivityContextsTableCreateCompanionBuilder,
      $$ActivityContextsTableUpdateCompanionBuilder,
      (ActivityContextRow, $$ActivityContextsTableReferences),
      ActivityContextRow,
      PrefetchHooks Function({bool activityId})
    >;
typedef $$RecordedActionsTableCreateCompanionBuilder =
    RecordedActionsCompanion Function({
      required String id,
      required int occurredAtMicros,
      required String originalLocalDate,
      required String timeZoneId,
      required String categoryCode,
      required String originCode,
      Value<String?> actionNotes,
      Value<String?> activityDefinitionId,
      Value<String?> planStepId,
      Value<String?> reminderOccurrenceId,
      Value<String?> correctionOfId,
      Value<int> rowid,
    });
typedef $$RecordedActionsTableUpdateCompanionBuilder =
    RecordedActionsCompanion Function({
      Value<String> id,
      Value<int> occurredAtMicros,
      Value<String> originalLocalDate,
      Value<String> timeZoneId,
      Value<String> categoryCode,
      Value<String> originCode,
      Value<String?> actionNotes,
      Value<String?> activityDefinitionId,
      Value<String?> planStepId,
      Value<String?> reminderOccurrenceId,
      Value<String?> correctionOfId,
      Value<int> rowid,
    });

final class $$RecordedActionsTableReferences
    extends
        BaseReferences<
          _$TogetherFoundationDatabase,
          $RecordedActionsTable,
          RecordedActionRow
        > {
  $$RecordedActionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $RecordedActionsTable _correctionOfIdTable(
    _$TogetherFoundationDatabase db,
  ) => db.recordedActions.createAlias(
    'recorded_actions__correction_of_id__recorded_actions__id',
  );

  $$RecordedActionsTableProcessedTableManager? get correctionOfId {
    final $_column = $_itemColumn<String>('correction_of_id');
    if ($_column == null) return null;
    final manager = $$RecordedActionsTableTableManager(
      $_db,
      $_db.recordedActions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_correctionOfIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ActivitySnapshotsTable, List<ActivitySnapshotRow>>
  _activitySnapshotsRefsTable(_$TogetherFoundationDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.activitySnapshots,
        aliasName: 'recorded_actions__id__activity_snapshots__action_id',
      );

  $$ActivitySnapshotsTableProcessedTableManager get activitySnapshotsRefs {
    final manager = $$ActivitySnapshotsTableTableManager(
      $_db,
      $_db.activitySnapshots,
    ).filter((f) => f.actionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _activitySnapshotsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RecordedActionsTableFilterComposer
    extends Composer<_$TogetherFoundationDatabase, $RecordedActionsTable> {
  $$RecordedActionsTableFilterComposer({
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

  ColumnFilters<int> get occurredAtMicros => $composableBuilder(
    column: $table.occurredAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalLocalDate => $composableBuilder(
    column: $table.originalLocalDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeZoneId => $composableBuilder(
    column: $table.timeZoneId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryCode => $composableBuilder(
    column: $table.categoryCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originCode => $composableBuilder(
    column: $table.originCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get actionNotes => $composableBuilder(
    column: $table.actionNotes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activityDefinitionId => $composableBuilder(
    column: $table.activityDefinitionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get planStepId => $composableBuilder(
    column: $table.planStepId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reminderOccurrenceId => $composableBuilder(
    column: $table.reminderOccurrenceId,
    builder: (column) => ColumnFilters(column),
  );

  $$RecordedActionsTableFilterComposer get correctionOfId {
    final $$RecordedActionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.correctionOfId,
      referencedTable: $db.recordedActions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecordedActionsTableFilterComposer(
            $db: $db,
            $table: $db.recordedActions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> activitySnapshotsRefs(
    Expression<bool> Function($$ActivitySnapshotsTableFilterComposer f) f,
  ) {
    final $$ActivitySnapshotsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.activitySnapshots,
      getReferencedColumn: (t) => t.actionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivitySnapshotsTableFilterComposer(
            $db: $db,
            $table: $db.activitySnapshots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RecordedActionsTableOrderingComposer
    extends Composer<_$TogetherFoundationDatabase, $RecordedActionsTable> {
  $$RecordedActionsTableOrderingComposer({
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

  ColumnOrderings<int> get occurredAtMicros => $composableBuilder(
    column: $table.occurredAtMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalLocalDate => $composableBuilder(
    column: $table.originalLocalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeZoneId => $composableBuilder(
    column: $table.timeZoneId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryCode => $composableBuilder(
    column: $table.categoryCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originCode => $composableBuilder(
    column: $table.originCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actionNotes => $composableBuilder(
    column: $table.actionNotes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activityDefinitionId => $composableBuilder(
    column: $table.activityDefinitionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get planStepId => $composableBuilder(
    column: $table.planStepId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reminderOccurrenceId => $composableBuilder(
    column: $table.reminderOccurrenceId,
    builder: (column) => ColumnOrderings(column),
  );

  $$RecordedActionsTableOrderingComposer get correctionOfId {
    final $$RecordedActionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.correctionOfId,
      referencedTable: $db.recordedActions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecordedActionsTableOrderingComposer(
            $db: $db,
            $table: $db.recordedActions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecordedActionsTableAnnotationComposer
    extends Composer<_$TogetherFoundationDatabase, $RecordedActionsTable> {
  $$RecordedActionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get occurredAtMicros => $composableBuilder(
    column: $table.occurredAtMicros,
    builder: (column) => column,
  );

  GeneratedColumn<String> get originalLocalDate => $composableBuilder(
    column: $table.originalLocalDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get timeZoneId => $composableBuilder(
    column: $table.timeZoneId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoryCode => $composableBuilder(
    column: $table.categoryCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get originCode => $composableBuilder(
    column: $table.originCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get actionNotes => $composableBuilder(
    column: $table.actionNotes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get activityDefinitionId => $composableBuilder(
    column: $table.activityDefinitionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get planStepId => $composableBuilder(
    column: $table.planStepId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reminderOccurrenceId => $composableBuilder(
    column: $table.reminderOccurrenceId,
    builder: (column) => column,
  );

  $$RecordedActionsTableAnnotationComposer get correctionOfId {
    final $$RecordedActionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.correctionOfId,
      referencedTable: $db.recordedActions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecordedActionsTableAnnotationComposer(
            $db: $db,
            $table: $db.recordedActions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> activitySnapshotsRefs<T extends Object>(
    Expression<T> Function($$ActivitySnapshotsTableAnnotationComposer a) f,
  ) {
    final $$ActivitySnapshotsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.activitySnapshots,
          getReferencedColumn: (t) => t.actionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ActivitySnapshotsTableAnnotationComposer(
                $db: $db,
                $table: $db.activitySnapshots,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$RecordedActionsTableTableManager
    extends
        RootTableManager<
          _$TogetherFoundationDatabase,
          $RecordedActionsTable,
          RecordedActionRow,
          $$RecordedActionsTableFilterComposer,
          $$RecordedActionsTableOrderingComposer,
          $$RecordedActionsTableAnnotationComposer,
          $$RecordedActionsTableCreateCompanionBuilder,
          $$RecordedActionsTableUpdateCompanionBuilder,
          (RecordedActionRow, $$RecordedActionsTableReferences),
          RecordedActionRow,
          PrefetchHooks Function({
            bool correctionOfId,
            bool activitySnapshotsRefs,
          })
        > {
  $$RecordedActionsTableTableManager(
    _$TogetherFoundationDatabase db,
    $RecordedActionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecordedActionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecordedActionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecordedActionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> occurredAtMicros = const Value.absent(),
                Value<String> originalLocalDate = const Value.absent(),
                Value<String> timeZoneId = const Value.absent(),
                Value<String> categoryCode = const Value.absent(),
                Value<String> originCode = const Value.absent(),
                Value<String?> actionNotes = const Value.absent(),
                Value<String?> activityDefinitionId = const Value.absent(),
                Value<String?> planStepId = const Value.absent(),
                Value<String?> reminderOccurrenceId = const Value.absent(),
                Value<String?> correctionOfId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecordedActionsCompanion(
                id: id,
                occurredAtMicros: occurredAtMicros,
                originalLocalDate: originalLocalDate,
                timeZoneId: timeZoneId,
                categoryCode: categoryCode,
                originCode: originCode,
                actionNotes: actionNotes,
                activityDefinitionId: activityDefinitionId,
                planStepId: planStepId,
                reminderOccurrenceId: reminderOccurrenceId,
                correctionOfId: correctionOfId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int occurredAtMicros,
                required String originalLocalDate,
                required String timeZoneId,
                required String categoryCode,
                required String originCode,
                Value<String?> actionNotes = const Value.absent(),
                Value<String?> activityDefinitionId = const Value.absent(),
                Value<String?> planStepId = const Value.absent(),
                Value<String?> reminderOccurrenceId = const Value.absent(),
                Value<String?> correctionOfId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecordedActionsCompanion.insert(
                id: id,
                occurredAtMicros: occurredAtMicros,
                originalLocalDate: originalLocalDate,
                timeZoneId: timeZoneId,
                categoryCode: categoryCode,
                originCode: originCode,
                actionNotes: actionNotes,
                activityDefinitionId: activityDefinitionId,
                planStepId: planStepId,
                reminderOccurrenceId: reminderOccurrenceId,
                correctionOfId: correctionOfId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecordedActionsTable, RecordedActionRow>(table),
                  $$RecordedActionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({correctionOfId = false, activitySnapshotsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (activitySnapshotsRefs) db.activitySnapshots,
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
                        if (correctionOfId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.correctionOfId,
                            referencedTable: $$RecordedActionsTableReferences
                                ._correctionOfIdTable(db),
                            referencedColumn: $$RecordedActionsTableReferences
                                ._correctionOfIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (activitySnapshotsRefs)
                        await $_getPrefetchedDataByColumns<
                          RecordedActionRow,
                          $RecordedActionsTable,
                          ActivitySnapshotRow,
                          $ActivitySnapshotsTable
                        >(
                          currentTable: table,
                          referencedTable: $$RecordedActionsTableReferences
                              ._activitySnapshotsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RecordedActionsTableReferences(
                                db,
                                table,
                                p0,
                              ).activitySnapshotsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'action_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$RecordedActionsTableProcessedTableManager =
    ProcessedTableManager<
      _$TogetherFoundationDatabase,
      $RecordedActionsTable,
      RecordedActionRow,
      $$RecordedActionsTableFilterComposer,
      $$RecordedActionsTableOrderingComposer,
      $$RecordedActionsTableAnnotationComposer,
      $$RecordedActionsTableCreateCompanionBuilder,
      $$RecordedActionsTableUpdateCompanionBuilder,
      (RecordedActionRow, $$RecordedActionsTableReferences),
      RecordedActionRow,
      PrefetchHooks Function({bool correctionOfId, bool activitySnapshotsRefs})
    >;
typedef $$ActivitySnapshotsTableCreateCompanionBuilder =
    ActivitySnapshotsCompanion Function({
      required String actionId,
      required int formatVersion,
      required String payloadJson,
      Value<int> rowid,
    });
typedef $$ActivitySnapshotsTableUpdateCompanionBuilder =
    ActivitySnapshotsCompanion Function({
      Value<String> actionId,
      Value<int> formatVersion,
      Value<String> payloadJson,
      Value<int> rowid,
    });

final class $$ActivitySnapshotsTableReferences
    extends
        BaseReferences<
          _$TogetherFoundationDatabase,
          $ActivitySnapshotsTable,
          ActivitySnapshotRow
        > {
  $$ActivitySnapshotsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $RecordedActionsTable _actionIdTable(
    _$TogetherFoundationDatabase db,
  ) => db.recordedActions.createAlias(
    'activity_snapshots__action_id__recorded_actions__id',
  );

  $$RecordedActionsTableProcessedTableManager get actionId {
    final $_column = $_itemColumn<String>('action_id')!;

    final manager = $$RecordedActionsTableTableManager(
      $_db,
      $_db.recordedActions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_actionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ActivitySnapshotsTableFilterComposer
    extends Composer<_$TogetherFoundationDatabase, $ActivitySnapshotsTable> {
  $$ActivitySnapshotsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get formatVersion => $composableBuilder(
    column: $table.formatVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  $$RecordedActionsTableFilterComposer get actionId {
    final $$RecordedActionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.actionId,
      referencedTable: $db.recordedActions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecordedActionsTableFilterComposer(
            $db: $db,
            $table: $db.recordedActions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ActivitySnapshotsTableOrderingComposer
    extends Composer<_$TogetherFoundationDatabase, $ActivitySnapshotsTable> {
  $$ActivitySnapshotsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get formatVersion => $composableBuilder(
    column: $table.formatVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  $$RecordedActionsTableOrderingComposer get actionId {
    final $$RecordedActionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.actionId,
      referencedTable: $db.recordedActions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecordedActionsTableOrderingComposer(
            $db: $db,
            $table: $db.recordedActions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ActivitySnapshotsTableAnnotationComposer
    extends Composer<_$TogetherFoundationDatabase, $ActivitySnapshotsTable> {
  $$ActivitySnapshotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get formatVersion => $composableBuilder(
    column: $table.formatVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  $$RecordedActionsTableAnnotationComposer get actionId {
    final $$RecordedActionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.actionId,
      referencedTable: $db.recordedActions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecordedActionsTableAnnotationComposer(
            $db: $db,
            $table: $db.recordedActions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ActivitySnapshotsTableTableManager
    extends
        RootTableManager<
          _$TogetherFoundationDatabase,
          $ActivitySnapshotsTable,
          ActivitySnapshotRow,
          $$ActivitySnapshotsTableFilterComposer,
          $$ActivitySnapshotsTableOrderingComposer,
          $$ActivitySnapshotsTableAnnotationComposer,
          $$ActivitySnapshotsTableCreateCompanionBuilder,
          $$ActivitySnapshotsTableUpdateCompanionBuilder,
          (ActivitySnapshotRow, $$ActivitySnapshotsTableReferences),
          ActivitySnapshotRow,
          PrefetchHooks Function({bool actionId})
        > {
  $$ActivitySnapshotsTableTableManager(
    _$TogetherFoundationDatabase db,
    $ActivitySnapshotsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ActivitySnapshotsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ActivitySnapshotsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ActivitySnapshotsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> actionId = const Value.absent(),
                Value<int> formatVersion = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ActivitySnapshotsCompanion(
                actionId: actionId,
                formatVersion: formatVersion,
                payloadJson: payloadJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String actionId,
                required int formatVersion,
                required String payloadJson,
                Value<int> rowid = const Value.absent(),
              }) => ActivitySnapshotsCompanion.insert(
                actionId: actionId,
                formatVersion: formatVersion,
                payloadJson: payloadJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ActivitySnapshotsTable, ActivitySnapshotRow>(
                    table,
                  ),
                  $$ActivitySnapshotsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({actionId = false}) {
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
                    if (actionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.actionId,
                        referencedTable: $$ActivitySnapshotsTableReferences
                            ._actionIdTable(db),
                        referencedColumn: $$ActivitySnapshotsTableReferences
                            ._actionIdTable(db)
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

typedef $$ActivitySnapshotsTableProcessedTableManager =
    ProcessedTableManager<
      _$TogetherFoundationDatabase,
      $ActivitySnapshotsTable,
      ActivitySnapshotRow,
      $$ActivitySnapshotsTableFilterComposer,
      $$ActivitySnapshotsTableOrderingComposer,
      $$ActivitySnapshotsTableAnnotationComposer,
      $$ActivitySnapshotsTableCreateCompanionBuilder,
      $$ActivitySnapshotsTableUpdateCompanionBuilder,
      (ActivitySnapshotRow, $$ActivitySnapshotsTableReferences),
      ActivitySnapshotRow,
      PrefetchHooks Function({bool actionId})
    >;
typedef $$PartnerPreferencesTableCreateCompanionBuilder =
    PartnerPreferencesCompanion Function({
      required String id,
      required String title,
      required String typeCode,
      required String categoryCode,
      Value<String?> notes,
      Value<String?> expiresOn,
      required String authoredByCode,
      required String provenanceCode,
      required int createdAtMicros,
      required int modifiedAtMicros,
      Value<int> rowid,
    });
typedef $$PartnerPreferencesTableUpdateCompanionBuilder =
    PartnerPreferencesCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String> typeCode,
      Value<String> categoryCode,
      Value<String?> notes,
      Value<String?> expiresOn,
      Value<String> authoredByCode,
      Value<String> provenanceCode,
      Value<int> createdAtMicros,
      Value<int> modifiedAtMicros,
      Value<int> rowid,
    });

final class $$PartnerPreferencesTableReferences
    extends
        BaseReferences<
          _$TogetherFoundationDatabase,
          $PartnerPreferencesTable,
          PartnerPreferenceRow
        > {
  $$PartnerPreferencesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<
    $PartnerPreferenceContextsTable,
    List<PartnerPreferenceContextRow>
  >
  _partnerPreferenceContextsRefsTable(
    _$TogetherFoundationDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.partnerPreferenceContexts,
    aliasName:
        'partner_preferences__id__partner_preference_contexts__preference_id',
  );

  $$PartnerPreferenceContextsTableProcessedTableManager
  get partnerPreferenceContextsRefs {
    final manager = $$PartnerPreferenceContextsTableTableManager(
      $_db,
      $_db.partnerPreferenceContexts,
    ).filter((f) => f.preferenceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _partnerPreferenceContextsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PartnerPreferencesTableFilterComposer
    extends Composer<_$TogetherFoundationDatabase, $PartnerPreferencesTable> {
  $$PartnerPreferencesTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get typeCode => $composableBuilder(
    column: $table.typeCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryCode => $composableBuilder(
    column: $table.categoryCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expiresOn => $composableBuilder(
    column: $table.expiresOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authoredByCode => $composableBuilder(
    column: $table.authoredByCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get provenanceCode => $composableBuilder(
    column: $table.provenanceCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get modifiedAtMicros => $composableBuilder(
    column: $table.modifiedAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> partnerPreferenceContextsRefs(
    Expression<bool> Function($$PartnerPreferenceContextsTableFilterComposer f)
    f,
  ) {
    final $$PartnerPreferenceContextsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.partnerPreferenceContexts,
          getReferencedColumn: (t) => t.preferenceId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PartnerPreferenceContextsTableFilterComposer(
                $db: $db,
                $table: $db.partnerPreferenceContexts,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$PartnerPreferencesTableOrderingComposer
    extends Composer<_$TogetherFoundationDatabase, $PartnerPreferencesTable> {
  $$PartnerPreferencesTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get typeCode => $composableBuilder(
    column: $table.typeCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryCode => $composableBuilder(
    column: $table.categoryCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expiresOn => $composableBuilder(
    column: $table.expiresOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authoredByCode => $composableBuilder(
    column: $table.authoredByCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get provenanceCode => $composableBuilder(
    column: $table.provenanceCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get modifiedAtMicros => $composableBuilder(
    column: $table.modifiedAtMicros,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PartnerPreferencesTableAnnotationComposer
    extends Composer<_$TogetherFoundationDatabase, $PartnerPreferencesTable> {
  $$PartnerPreferencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get typeCode =>
      $composableBuilder(column: $table.typeCode, builder: (column) => column);

  GeneratedColumn<String> get categoryCode => $composableBuilder(
    column: $table.categoryCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get expiresOn =>
      $composableBuilder(column: $table.expiresOn, builder: (column) => column);

  GeneratedColumn<String> get authoredByCode => $composableBuilder(
    column: $table.authoredByCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get provenanceCode => $composableBuilder(
    column: $table.provenanceCode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => column,
  );

  GeneratedColumn<int> get modifiedAtMicros => $composableBuilder(
    column: $table.modifiedAtMicros,
    builder: (column) => column,
  );

  Expression<T> partnerPreferenceContextsRefs<T extends Object>(
    Expression<T> Function($$PartnerPreferenceContextsTableAnnotationComposer a)
    f,
  ) {
    final $$PartnerPreferenceContextsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.partnerPreferenceContexts,
          getReferencedColumn: (t) => t.preferenceId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PartnerPreferenceContextsTableAnnotationComposer(
                $db: $db,
                $table: $db.partnerPreferenceContexts,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$PartnerPreferencesTableTableManager
    extends
        RootTableManager<
          _$TogetherFoundationDatabase,
          $PartnerPreferencesTable,
          PartnerPreferenceRow,
          $$PartnerPreferencesTableFilterComposer,
          $$PartnerPreferencesTableOrderingComposer,
          $$PartnerPreferencesTableAnnotationComposer,
          $$PartnerPreferencesTableCreateCompanionBuilder,
          $$PartnerPreferencesTableUpdateCompanionBuilder,
          (PartnerPreferenceRow, $$PartnerPreferencesTableReferences),
          PartnerPreferenceRow,
          PrefetchHooks Function({bool partnerPreferenceContextsRefs})
        > {
  $$PartnerPreferencesTableTableManager(
    _$TogetherFoundationDatabase db,
    $PartnerPreferencesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PartnerPreferencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PartnerPreferencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PartnerPreferencesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> typeCode = const Value.absent(),
                Value<String> categoryCode = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> expiresOn = const Value.absent(),
                Value<String> authoredByCode = const Value.absent(),
                Value<String> provenanceCode = const Value.absent(),
                Value<int> createdAtMicros = const Value.absent(),
                Value<int> modifiedAtMicros = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PartnerPreferencesCompanion(
                id: id,
                title: title,
                typeCode: typeCode,
                categoryCode: categoryCode,
                notes: notes,
                expiresOn: expiresOn,
                authoredByCode: authoredByCode,
                provenanceCode: provenanceCode,
                createdAtMicros: createdAtMicros,
                modifiedAtMicros: modifiedAtMicros,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String typeCode,
                required String categoryCode,
                Value<String?> notes = const Value.absent(),
                Value<String?> expiresOn = const Value.absent(),
                required String authoredByCode,
                required String provenanceCode,
                required int createdAtMicros,
                required int modifiedAtMicros,
                Value<int> rowid = const Value.absent(),
              }) => PartnerPreferencesCompanion.insert(
                id: id,
                title: title,
                typeCode: typeCode,
                categoryCode: categoryCode,
                notes: notes,
                expiresOn: expiresOn,
                authoredByCode: authoredByCode,
                provenanceCode: provenanceCode,
                createdAtMicros: createdAtMicros,
                modifiedAtMicros: modifiedAtMicros,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PartnerPreferencesTable, PartnerPreferenceRow>(
                    table,
                  ),
                  $$PartnerPreferencesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({partnerPreferenceContextsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (partnerPreferenceContextsRefs) db.partnerPreferenceContexts,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (partnerPreferenceContextsRefs)
                    await $_getPrefetchedDataByColumns<
                      PartnerPreferenceRow,
                      $PartnerPreferencesTable,
                      PartnerPreferenceContextRow,
                      $PartnerPreferenceContextsTable
                    >(
                      currentTable: table,
                      referencedTable: $$PartnerPreferencesTableReferences
                          ._partnerPreferenceContextsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$PartnerPreferencesTableReferences(
                            db,
                            table,
                            p0,
                          ).partnerPreferenceContextsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'preference_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$PartnerPreferencesTableProcessedTableManager =
    ProcessedTableManager<
      _$TogetherFoundationDatabase,
      $PartnerPreferencesTable,
      PartnerPreferenceRow,
      $$PartnerPreferencesTableFilterComposer,
      $$PartnerPreferencesTableOrderingComposer,
      $$PartnerPreferencesTableAnnotationComposer,
      $$PartnerPreferencesTableCreateCompanionBuilder,
      $$PartnerPreferencesTableUpdateCompanionBuilder,
      (PartnerPreferenceRow, $$PartnerPreferencesTableReferences),
      PartnerPreferenceRow,
      PrefetchHooks Function({bool partnerPreferenceContextsRefs})
    >;
typedef $$PartnerPreferenceContextsTableCreateCompanionBuilder =
    PartnerPreferenceContextsCompanion Function({
      required String preferenceId,
      required String contextCode,
      Value<int> rowid,
    });
typedef $$PartnerPreferenceContextsTableUpdateCompanionBuilder =
    PartnerPreferenceContextsCompanion Function({
      Value<String> preferenceId,
      Value<String> contextCode,
      Value<int> rowid,
    });

final class $$PartnerPreferenceContextsTableReferences
    extends
        BaseReferences<
          _$TogetherFoundationDatabase,
          $PartnerPreferenceContextsTable,
          PartnerPreferenceContextRow
        > {
  $$PartnerPreferenceContextsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PartnerPreferencesTable _preferenceIdTable(
    _$TogetherFoundationDatabase db,
  ) => db.partnerPreferences.createAlias(
    'partner_preference_contexts__preference_id__partner_preferences__id',
  );

  $$PartnerPreferencesTableProcessedTableManager get preferenceId {
    final $_column = $_itemColumn<String>('preference_id')!;

    final manager = $$PartnerPreferencesTableTableManager(
      $_db,
      $_db.partnerPreferences,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_preferenceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PartnerPreferenceContextsTableFilterComposer
    extends
        Composer<
          _$TogetherFoundationDatabase,
          $PartnerPreferenceContextsTable
        > {
  $$PartnerPreferenceContextsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get contextCode => $composableBuilder(
    column: $table.contextCode,
    builder: (column) => ColumnFilters(column),
  );

  $$PartnerPreferencesTableFilterComposer get preferenceId {
    final $$PartnerPreferencesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.preferenceId,
      referencedTable: $db.partnerPreferences,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PartnerPreferencesTableFilterComposer(
            $db: $db,
            $table: $db.partnerPreferences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PartnerPreferenceContextsTableOrderingComposer
    extends
        Composer<
          _$TogetherFoundationDatabase,
          $PartnerPreferenceContextsTable
        > {
  $$PartnerPreferenceContextsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get contextCode => $composableBuilder(
    column: $table.contextCode,
    builder: (column) => ColumnOrderings(column),
  );

  $$PartnerPreferencesTableOrderingComposer get preferenceId {
    final $$PartnerPreferencesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.preferenceId,
      referencedTable: $db.partnerPreferences,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PartnerPreferencesTableOrderingComposer(
            $db: $db,
            $table: $db.partnerPreferences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PartnerPreferenceContextsTableAnnotationComposer
    extends
        Composer<
          _$TogetherFoundationDatabase,
          $PartnerPreferenceContextsTable
        > {
  $$PartnerPreferenceContextsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get contextCode => $composableBuilder(
    column: $table.contextCode,
    builder: (column) => column,
  );

  $$PartnerPreferencesTableAnnotationComposer get preferenceId {
    final $$PartnerPreferencesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.preferenceId,
          referencedTable: $db.partnerPreferences,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PartnerPreferencesTableAnnotationComposer(
                $db: $db,
                $table: $db.partnerPreferences,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$PartnerPreferenceContextsTableTableManager
    extends
        RootTableManager<
          _$TogetherFoundationDatabase,
          $PartnerPreferenceContextsTable,
          PartnerPreferenceContextRow,
          $$PartnerPreferenceContextsTableFilterComposer,
          $$PartnerPreferenceContextsTableOrderingComposer,
          $$PartnerPreferenceContextsTableAnnotationComposer,
          $$PartnerPreferenceContextsTableCreateCompanionBuilder,
          $$PartnerPreferenceContextsTableUpdateCompanionBuilder,
          (
            PartnerPreferenceContextRow,
            $$PartnerPreferenceContextsTableReferences,
          ),
          PartnerPreferenceContextRow,
          PrefetchHooks Function({bool preferenceId})
        > {
  $$PartnerPreferenceContextsTableTableManager(
    _$TogetherFoundationDatabase db,
    $PartnerPreferenceContextsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PartnerPreferenceContextsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$PartnerPreferenceContextsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PartnerPreferenceContextsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> preferenceId = const Value.absent(),
                Value<String> contextCode = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PartnerPreferenceContextsCompanion(
                preferenceId: preferenceId,
                contextCode: contextCode,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String preferenceId,
                required String contextCode,
                Value<int> rowid = const Value.absent(),
              }) => PartnerPreferenceContextsCompanion.insert(
                preferenceId: preferenceId,
                contextCode: contextCode,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $PartnerPreferenceContextsTable,
                    PartnerPreferenceContextRow
                  >(table),
                  $$PartnerPreferenceContextsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({preferenceId = false}) {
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
                    if (preferenceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.preferenceId,
                        referencedTable:
                            $$PartnerPreferenceContextsTableReferences
                                ._preferenceIdTable(db),
                        referencedColumn:
                            $$PartnerPreferenceContextsTableReferences
                                ._preferenceIdTable(db)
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

typedef $$PartnerPreferenceContextsTableProcessedTableManager =
    ProcessedTableManager<
      _$TogetherFoundationDatabase,
      $PartnerPreferenceContextsTable,
      PartnerPreferenceContextRow,
      $$PartnerPreferenceContextsTableFilterComposer,
      $$PartnerPreferenceContextsTableOrderingComposer,
      $$PartnerPreferenceContextsTableAnnotationComposer,
      $$PartnerPreferenceContextsTableCreateCompanionBuilder,
      $$PartnerPreferenceContextsTableUpdateCompanionBuilder,
      (PartnerPreferenceContextRow, $$PartnerPreferenceContextsTableReferences),
      PartnerPreferenceContextRow,
      PrefetchHooks Function({bool preferenceId})
    >;
typedef $$CycleConsentEventsTableCreateCompanionBuilder =
    CycleConsentEventsCompanion Function({
      required String id,
      required String actionCode,
      required int occurredAtMicros,
      required int sequence,
      Value<String?> consentVersion,
      Value<String?> provenanceCode,
      Value<int> rowid,
    });
typedef $$CycleConsentEventsTableUpdateCompanionBuilder =
    CycleConsentEventsCompanion Function({
      Value<String> id,
      Value<String> actionCode,
      Value<int> occurredAtMicros,
      Value<int> sequence,
      Value<String?> consentVersion,
      Value<String?> provenanceCode,
      Value<int> rowid,
    });

final class $$CycleConsentEventsTableReferences
    extends
        BaseReferences<
          _$TogetherFoundationDatabase,
          $CycleConsentEventsTable,
          CycleConsentEventRow
        > {
  $$CycleConsentEventsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$CycleRecordsTable, List<CycleRecordRow>>
  _cycleRecordsRefsTable(_$TogetherFoundationDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.cycleRecords,
        aliasName: 'cycle_consent_events__id__cycle_records__consent_event_id',
      );

  $$CycleRecordsTableProcessedTableManager get cycleRecordsRefs {
    final manager = $$CycleRecordsTableTableManager(
      $_db,
      $_db.cycleRecords,
    ).filter((f) => f.consentEventId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_cycleRecordsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CycleConsentEventsTableFilterComposer
    extends Composer<_$TogetherFoundationDatabase, $CycleConsentEventsTable> {
  $$CycleConsentEventsTableFilterComposer({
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

  ColumnFilters<String> get actionCode => $composableBuilder(
    column: $table.actionCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get occurredAtMicros => $composableBuilder(
    column: $table.occurredAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get consentVersion => $composableBuilder(
    column: $table.consentVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get provenanceCode => $composableBuilder(
    column: $table.provenanceCode,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> cycleRecordsRefs(
    Expression<bool> Function($$CycleRecordsTableFilterComposer f) f,
  ) {
    final $$CycleRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cycleRecords,
      getReferencedColumn: (t) => t.consentEventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CycleRecordsTableFilterComposer(
            $db: $db,
            $table: $db.cycleRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CycleConsentEventsTableOrderingComposer
    extends Composer<_$TogetherFoundationDatabase, $CycleConsentEventsTable> {
  $$CycleConsentEventsTableOrderingComposer({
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

  ColumnOrderings<String> get actionCode => $composableBuilder(
    column: $table.actionCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get occurredAtMicros => $composableBuilder(
    column: $table.occurredAtMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get consentVersion => $composableBuilder(
    column: $table.consentVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get provenanceCode => $composableBuilder(
    column: $table.provenanceCode,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CycleConsentEventsTableAnnotationComposer
    extends Composer<_$TogetherFoundationDatabase, $CycleConsentEventsTable> {
  $$CycleConsentEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get actionCode => $composableBuilder(
    column: $table.actionCode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get occurredAtMicros => $composableBuilder(
    column: $table.occurredAtMicros,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sequence =>
      $composableBuilder(column: $table.sequence, builder: (column) => column);

  GeneratedColumn<String> get consentVersion => $composableBuilder(
    column: $table.consentVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get provenanceCode => $composableBuilder(
    column: $table.provenanceCode,
    builder: (column) => column,
  );

  Expression<T> cycleRecordsRefs<T extends Object>(
    Expression<T> Function($$CycleRecordsTableAnnotationComposer a) f,
  ) {
    final $$CycleRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cycleRecords,
      getReferencedColumn: (t) => t.consentEventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CycleRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.cycleRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CycleConsentEventsTableTableManager
    extends
        RootTableManager<
          _$TogetherFoundationDatabase,
          $CycleConsentEventsTable,
          CycleConsentEventRow,
          $$CycleConsentEventsTableFilterComposer,
          $$CycleConsentEventsTableOrderingComposer,
          $$CycleConsentEventsTableAnnotationComposer,
          $$CycleConsentEventsTableCreateCompanionBuilder,
          $$CycleConsentEventsTableUpdateCompanionBuilder,
          (CycleConsentEventRow, $$CycleConsentEventsTableReferences),
          CycleConsentEventRow,
          PrefetchHooks Function({bool cycleRecordsRefs})
        > {
  $$CycleConsentEventsTableTableManager(
    _$TogetherFoundationDatabase db,
    $CycleConsentEventsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CycleConsentEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CycleConsentEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CycleConsentEventsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> actionCode = const Value.absent(),
                Value<int> occurredAtMicros = const Value.absent(),
                Value<int> sequence = const Value.absent(),
                Value<String?> consentVersion = const Value.absent(),
                Value<String?> provenanceCode = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CycleConsentEventsCompanion(
                id: id,
                actionCode: actionCode,
                occurredAtMicros: occurredAtMicros,
                sequence: sequence,
                consentVersion: consentVersion,
                provenanceCode: provenanceCode,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String actionCode,
                required int occurredAtMicros,
                required int sequence,
                Value<String?> consentVersion = const Value.absent(),
                Value<String?> provenanceCode = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CycleConsentEventsCompanion.insert(
                id: id,
                actionCode: actionCode,
                occurredAtMicros: occurredAtMicros,
                sequence: sequence,
                consentVersion: consentVersion,
                provenanceCode: provenanceCode,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CycleConsentEventsTable, CycleConsentEventRow>(
                    table,
                  ),
                  $$CycleConsentEventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({cycleRecordsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (cycleRecordsRefs) db.cycleRecords],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (cycleRecordsRefs)
                    await $_getPrefetchedDataByColumns<
                      CycleConsentEventRow,
                      $CycleConsentEventsTable,
                      CycleRecordRow,
                      $CycleRecordsTable
                    >(
                      currentTable: table,
                      referencedTable: $$CycleConsentEventsTableReferences
                          ._cycleRecordsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$CycleConsentEventsTableReferences(
                            db,
                            table,
                            p0,
                          ).cycleRecordsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'consent_event_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CycleConsentEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$TogetherFoundationDatabase,
      $CycleConsentEventsTable,
      CycleConsentEventRow,
      $$CycleConsentEventsTableFilterComposer,
      $$CycleConsentEventsTableOrderingComposer,
      $$CycleConsentEventsTableAnnotationComposer,
      $$CycleConsentEventsTableCreateCompanionBuilder,
      $$CycleConsentEventsTableUpdateCompanionBuilder,
      (CycleConsentEventRow, $$CycleConsentEventsTableReferences),
      CycleConsentEventRow,
      PrefetchHooks Function({bool cycleRecordsRefs})
    >;
typedef $$CycleRecordsTableCreateCompanionBuilder =
    CycleRecordsCompanion Function({
      required String id,
      required String startDate,
      Value<String?> endDate,
      Value<String?> consentEventId,
      Value<String?> notes,
      required int createdAtMicros,
      required int modifiedAtMicros,
      Value<int> rowid,
    });
typedef $$CycleRecordsTableUpdateCompanionBuilder =
    CycleRecordsCompanion Function({
      Value<String> id,
      Value<String> startDate,
      Value<String?> endDate,
      Value<String?> consentEventId,
      Value<String?> notes,
      Value<int> createdAtMicros,
      Value<int> modifiedAtMicros,
      Value<int> rowid,
    });

final class $$CycleRecordsTableReferences
    extends
        BaseReferences<
          _$TogetherFoundationDatabase,
          $CycleRecordsTable,
          CycleRecordRow
        > {
  $$CycleRecordsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CycleConsentEventsTable _consentEventIdTable(
    _$TogetherFoundationDatabase db,
  ) => db.cycleConsentEvents.createAlias(
    'cycle_records__consent_event_id__cycle_consent_events__id',
  );

  $$CycleConsentEventsTableProcessedTableManager? get consentEventId {
    final $_column = $_itemColumn<String>('consent_event_id');
    if ($_column == null) return null;
    final manager = $$CycleConsentEventsTableTableManager(
      $_db,
      $_db.cycleConsentEvents,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_consentEventIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CycleRecordsTableFilterComposer
    extends Composer<_$TogetherFoundationDatabase, $CycleRecordsTable> {
  $$CycleRecordsTableFilterComposer({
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

  ColumnFilters<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get modifiedAtMicros => $composableBuilder(
    column: $table.modifiedAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  $$CycleConsentEventsTableFilterComposer get consentEventId {
    final $$CycleConsentEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.consentEventId,
      referencedTable: $db.cycleConsentEvents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CycleConsentEventsTableFilterComposer(
            $db: $db,
            $table: $db.cycleConsentEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CycleRecordsTableOrderingComposer
    extends Composer<_$TogetherFoundationDatabase, $CycleRecordsTable> {
  $$CycleRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get modifiedAtMicros => $composableBuilder(
    column: $table.modifiedAtMicros,
    builder: (column) => ColumnOrderings(column),
  );

  $$CycleConsentEventsTableOrderingComposer get consentEventId {
    final $$CycleConsentEventsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.consentEventId,
      referencedTable: $db.cycleConsentEvents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CycleConsentEventsTableOrderingComposer(
            $db: $db,
            $table: $db.cycleConsentEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CycleRecordsTableAnnotationComposer
    extends Composer<_$TogetherFoundationDatabase, $CycleRecordsTable> {
  $$CycleRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<String> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => column,
  );

  GeneratedColumn<int> get modifiedAtMicros => $composableBuilder(
    column: $table.modifiedAtMicros,
    builder: (column) => column,
  );

  $$CycleConsentEventsTableAnnotationComposer get consentEventId {
    final $$CycleConsentEventsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.consentEventId,
          referencedTable: $db.cycleConsentEvents,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CycleConsentEventsTableAnnotationComposer(
                $db: $db,
                $table: $db.cycleConsentEvents,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$CycleRecordsTableTableManager
    extends
        RootTableManager<
          _$TogetherFoundationDatabase,
          $CycleRecordsTable,
          CycleRecordRow,
          $$CycleRecordsTableFilterComposer,
          $$CycleRecordsTableOrderingComposer,
          $$CycleRecordsTableAnnotationComposer,
          $$CycleRecordsTableCreateCompanionBuilder,
          $$CycleRecordsTableUpdateCompanionBuilder,
          (CycleRecordRow, $$CycleRecordsTableReferences),
          CycleRecordRow,
          PrefetchHooks Function({bool consentEventId})
        > {
  $$CycleRecordsTableTableManager(
    _$TogetherFoundationDatabase db,
    $CycleRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CycleRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CycleRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CycleRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> startDate = const Value.absent(),
                Value<String?> endDate = const Value.absent(),
                Value<String?> consentEventId = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> createdAtMicros = const Value.absent(),
                Value<int> modifiedAtMicros = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CycleRecordsCompanion(
                id: id,
                startDate: startDate,
                endDate: endDate,
                consentEventId: consentEventId,
                notes: notes,
                createdAtMicros: createdAtMicros,
                modifiedAtMicros: modifiedAtMicros,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String startDate,
                Value<String?> endDate = const Value.absent(),
                Value<String?> consentEventId = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                required int createdAtMicros,
                required int modifiedAtMicros,
                Value<int> rowid = const Value.absent(),
              }) => CycleRecordsCompanion.insert(
                id: id,
                startDate: startDate,
                endDate: endDate,
                consentEventId: consentEventId,
                notes: notes,
                createdAtMicros: createdAtMicros,
                modifiedAtMicros: modifiedAtMicros,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CycleRecordsTable, CycleRecordRow>(table),
                  $$CycleRecordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({consentEventId = false}) {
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
                    if (consentEventId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.consentEventId,
                        referencedTable: $$CycleRecordsTableReferences
                            ._consentEventIdTable(db),
                        referencedColumn: $$CycleRecordsTableReferences
                            ._consentEventIdTable(db)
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

typedef $$CycleRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$TogetherFoundationDatabase,
      $CycleRecordsTable,
      CycleRecordRow,
      $$CycleRecordsTableFilterComposer,
      $$CycleRecordsTableOrderingComposer,
      $$CycleRecordsTableAnnotationComposer,
      $$CycleRecordsTableCreateCompanionBuilder,
      $$CycleRecordsTableUpdateCompanionBuilder,
      (CycleRecordRow, $$CycleRecordsTableReferences),
      CycleRecordRow,
      PrefetchHooks Function({bool consentEventId})
    >;
typedef $$CycleTrackingSettingsTableCreateCompanionBuilder =
    CycleTrackingSettingsCompanion Function({
      Value<int> singleton,
      required bool trackingEnabled,
      required bool estimatesEnabled,
      required int preparationWindowDays,
      required bool privacyConcealed,
    });
typedef $$CycleTrackingSettingsTableUpdateCompanionBuilder =
    CycleTrackingSettingsCompanion Function({
      Value<int> singleton,
      Value<bool> trackingEnabled,
      Value<bool> estimatesEnabled,
      Value<int> preparationWindowDays,
      Value<bool> privacyConcealed,
    });

class $$CycleTrackingSettingsTableFilterComposer
    extends
        Composer<_$TogetherFoundationDatabase, $CycleTrackingSettingsTable> {
  $$CycleTrackingSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get singleton => $composableBuilder(
    column: $table.singleton,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get trackingEnabled => $composableBuilder(
    column: $table.trackingEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get estimatesEnabled => $composableBuilder(
    column: $table.estimatesEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get preparationWindowDays => $composableBuilder(
    column: $table.preparationWindowDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get privacyConcealed => $composableBuilder(
    column: $table.privacyConcealed,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CycleTrackingSettingsTableOrderingComposer
    extends
        Composer<_$TogetherFoundationDatabase, $CycleTrackingSettingsTable> {
  $$CycleTrackingSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get singleton => $composableBuilder(
    column: $table.singleton,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get trackingEnabled => $composableBuilder(
    column: $table.trackingEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get estimatesEnabled => $composableBuilder(
    column: $table.estimatesEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get preparationWindowDays => $composableBuilder(
    column: $table.preparationWindowDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get privacyConcealed => $composableBuilder(
    column: $table.privacyConcealed,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CycleTrackingSettingsTableAnnotationComposer
    extends
        Composer<_$TogetherFoundationDatabase, $CycleTrackingSettingsTable> {
  $$CycleTrackingSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get singleton =>
      $composableBuilder(column: $table.singleton, builder: (column) => column);

  GeneratedColumn<bool> get trackingEnabled => $composableBuilder(
    column: $table.trackingEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get estimatesEnabled => $composableBuilder(
    column: $table.estimatesEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get preparationWindowDays => $composableBuilder(
    column: $table.preparationWindowDays,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get privacyConcealed => $composableBuilder(
    column: $table.privacyConcealed,
    builder: (column) => column,
  );
}

class $$CycleTrackingSettingsTableTableManager
    extends
        RootTableManager<
          _$TogetherFoundationDatabase,
          $CycleTrackingSettingsTable,
          CycleTrackingSettingsRow,
          $$CycleTrackingSettingsTableFilterComposer,
          $$CycleTrackingSettingsTableOrderingComposer,
          $$CycleTrackingSettingsTableAnnotationComposer,
          $$CycleTrackingSettingsTableCreateCompanionBuilder,
          $$CycleTrackingSettingsTableUpdateCompanionBuilder,
          (
            CycleTrackingSettingsRow,
            BaseReferences<
              _$TogetherFoundationDatabase,
              $CycleTrackingSettingsTable,
              CycleTrackingSettingsRow
            >,
          ),
          CycleTrackingSettingsRow,
          PrefetchHooks Function()
        > {
  $$CycleTrackingSettingsTableTableManager(
    _$TogetherFoundationDatabase db,
    $CycleTrackingSettingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CycleTrackingSettingsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$CycleTrackingSettingsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CycleTrackingSettingsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> singleton = const Value.absent(),
                Value<bool> trackingEnabled = const Value.absent(),
                Value<bool> estimatesEnabled = const Value.absent(),
                Value<int> preparationWindowDays = const Value.absent(),
                Value<bool> privacyConcealed = const Value.absent(),
              }) => CycleTrackingSettingsCompanion(
                singleton: singleton,
                trackingEnabled: trackingEnabled,
                estimatesEnabled: estimatesEnabled,
                preparationWindowDays: preparationWindowDays,
                privacyConcealed: privacyConcealed,
              ),
          createCompanionCallback:
              ({
                Value<int> singleton = const Value.absent(),
                required bool trackingEnabled,
                required bool estimatesEnabled,
                required int preparationWindowDays,
                required bool privacyConcealed,
              }) => CycleTrackingSettingsCompanion.insert(
                singleton: singleton,
                trackingEnabled: trackingEnabled,
                estimatesEnabled: estimatesEnabled,
                preparationWindowDays: preparationWindowDays,
                privacyConcealed: privacyConcealed,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $CycleTrackingSettingsTable,
                    CycleTrackingSettingsRow
                  >(table),
                  BaseReferences<
                    _$TogetherFoundationDatabase,
                    $CycleTrackingSettingsTable,
                    CycleTrackingSettingsRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CycleTrackingSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$TogetherFoundationDatabase,
      $CycleTrackingSettingsTable,
      CycleTrackingSettingsRow,
      $$CycleTrackingSettingsTableFilterComposer,
      $$CycleTrackingSettingsTableOrderingComposer,
      $$CycleTrackingSettingsTableAnnotationComposer,
      $$CycleTrackingSettingsTableCreateCompanionBuilder,
      $$CycleTrackingSettingsTableUpdateCompanionBuilder,
      (
        CycleTrackingSettingsRow,
        BaseReferences<
          _$TogetherFoundationDatabase,
          $CycleTrackingSettingsTable,
          CycleTrackingSettingsRow
        >,
      ),
      CycleTrackingSettingsRow,
      PrefetchHooks Function()
    >;
typedef $$CareInventoryItemsTableCreateCompanionBuilder =
    CareInventoryItemsCompanion Function({
      required String id,
      required String name,
      required String categoryCode,
      Value<int?> quantity,
      required int minimumQuantity,
      required String unitCode,
      Value<String?> brand,
      Value<String?> notes,
      Value<String?> expiryDate,
      Value<int?> lastCheckedAtMicros,
      required int createdAtMicros,
      required int modifiedAtMicros,
      Value<int> rowid,
    });
typedef $$CareInventoryItemsTableUpdateCompanionBuilder =
    CareInventoryItemsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> categoryCode,
      Value<int?> quantity,
      Value<int> minimumQuantity,
      Value<String> unitCode,
      Value<String?> brand,
      Value<String?> notes,
      Value<String?> expiryDate,
      Value<int?> lastCheckedAtMicros,
      Value<int> createdAtMicros,
      Value<int> modifiedAtMicros,
      Value<int> rowid,
    });

class $$CareInventoryItemsTableFilterComposer
    extends Composer<_$TogetherFoundationDatabase, $CareInventoryItemsTable> {
  $$CareInventoryItemsTableFilterComposer({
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

  ColumnFilters<String> get categoryCode => $composableBuilder(
    column: $table.categoryCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minimumQuantity => $composableBuilder(
    column: $table.minimumQuantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitCode => $composableBuilder(
    column: $table.unitCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastCheckedAtMicros => $composableBuilder(
    column: $table.lastCheckedAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get modifiedAtMicros => $composableBuilder(
    column: $table.modifiedAtMicros,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CareInventoryItemsTableOrderingComposer
    extends Composer<_$TogetherFoundationDatabase, $CareInventoryItemsTable> {
  $$CareInventoryItemsTableOrderingComposer({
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

  ColumnOrderings<String> get categoryCode => $composableBuilder(
    column: $table.categoryCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minimumQuantity => $composableBuilder(
    column: $table.minimumQuantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitCode => $composableBuilder(
    column: $table.unitCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastCheckedAtMicros => $composableBuilder(
    column: $table.lastCheckedAtMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get modifiedAtMicros => $composableBuilder(
    column: $table.modifiedAtMicros,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CareInventoryItemsTableAnnotationComposer
    extends Composer<_$TogetherFoundationDatabase, $CareInventoryItemsTable> {
  $$CareInventoryItemsTableAnnotationComposer({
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

  GeneratedColumn<String> get categoryCode => $composableBuilder(
    column: $table.categoryCode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<int> get minimumQuantity => $composableBuilder(
    column: $table.minimumQuantity,
    builder: (column) => column,
  );

  GeneratedColumn<String> get unitCode =>
      $composableBuilder(column: $table.unitCode, builder: (column) => column);

  GeneratedColumn<String> get brand =>
      $composableBuilder(column: $table.brand, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastCheckedAtMicros => $composableBuilder(
    column: $table.lastCheckedAtMicros,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => column,
  );

  GeneratedColumn<int> get modifiedAtMicros => $composableBuilder(
    column: $table.modifiedAtMicros,
    builder: (column) => column,
  );
}

class $$CareInventoryItemsTableTableManager
    extends
        RootTableManager<
          _$TogetherFoundationDatabase,
          $CareInventoryItemsTable,
          CareInventoryItemRow,
          $$CareInventoryItemsTableFilterComposer,
          $$CareInventoryItemsTableOrderingComposer,
          $$CareInventoryItemsTableAnnotationComposer,
          $$CareInventoryItemsTableCreateCompanionBuilder,
          $$CareInventoryItemsTableUpdateCompanionBuilder,
          (
            CareInventoryItemRow,
            BaseReferences<
              _$TogetherFoundationDatabase,
              $CareInventoryItemsTable,
              CareInventoryItemRow
            >,
          ),
          CareInventoryItemRow,
          PrefetchHooks Function()
        > {
  $$CareInventoryItemsTableTableManager(
    _$TogetherFoundationDatabase db,
    $CareInventoryItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CareInventoryItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CareInventoryItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CareInventoryItemsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> categoryCode = const Value.absent(),
                Value<int?> quantity = const Value.absent(),
                Value<int> minimumQuantity = const Value.absent(),
                Value<String> unitCode = const Value.absent(),
                Value<String?> brand = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> expiryDate = const Value.absent(),
                Value<int?> lastCheckedAtMicros = const Value.absent(),
                Value<int> createdAtMicros = const Value.absent(),
                Value<int> modifiedAtMicros = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CareInventoryItemsCompanion(
                id: id,
                name: name,
                categoryCode: categoryCode,
                quantity: quantity,
                minimumQuantity: minimumQuantity,
                unitCode: unitCode,
                brand: brand,
                notes: notes,
                expiryDate: expiryDate,
                lastCheckedAtMicros: lastCheckedAtMicros,
                createdAtMicros: createdAtMicros,
                modifiedAtMicros: modifiedAtMicros,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String categoryCode,
                Value<int?> quantity = const Value.absent(),
                required int minimumQuantity,
                required String unitCode,
                Value<String?> brand = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> expiryDate = const Value.absent(),
                Value<int?> lastCheckedAtMicros = const Value.absent(),
                required int createdAtMicros,
                required int modifiedAtMicros,
                Value<int> rowid = const Value.absent(),
              }) => CareInventoryItemsCompanion.insert(
                id: id,
                name: name,
                categoryCode: categoryCode,
                quantity: quantity,
                minimumQuantity: minimumQuantity,
                unitCode: unitCode,
                brand: brand,
                notes: notes,
                expiryDate: expiryDate,
                lastCheckedAtMicros: lastCheckedAtMicros,
                createdAtMicros: createdAtMicros,
                modifiedAtMicros: modifiedAtMicros,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CareInventoryItemsTable, CareInventoryItemRow>(
                    table,
                  ),
                  BaseReferences<
                    _$TogetherFoundationDatabase,
                    $CareInventoryItemsTable,
                    CareInventoryItemRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CareInventoryItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$TogetherFoundationDatabase,
      $CareInventoryItemsTable,
      CareInventoryItemRow,
      $$CareInventoryItemsTableFilterComposer,
      $$CareInventoryItemsTableOrderingComposer,
      $$CareInventoryItemsTableAnnotationComposer,
      $$CareInventoryItemsTableCreateCompanionBuilder,
      $$CareInventoryItemsTableUpdateCompanionBuilder,
      (
        CareInventoryItemRow,
        BaseReferences<
          _$TogetherFoundationDatabase,
          $CareInventoryItemsTable,
          CareInventoryItemRow
        >,
      ),
      CareInventoryItemRow,
      PrefetchHooks Function()
    >;
typedef $$SavedIdeasTableCreateCompanionBuilder = SavedIdeasCompanion Function({
  required String id,
  required String title,
  required String typeCode,
  Value<String?> description,
  Value<String?> categoryCode,
  required int createdAtMicros,
  required int modifiedAtMicros,
  Value<int> rowid,
});
typedef $$SavedIdeasTableUpdateCompanionBuilder = SavedIdeasCompanion Function({
  Value<String> id,
  Value<String> title,
  Value<String> typeCode,
  Value<String?> description,
  Value<String?> categoryCode,
  Value<int> createdAtMicros,
  Value<int> modifiedAtMicros,
  Value<int> rowid,
});

class $$SavedIdeasTableFilterComposer
    extends Composer<_$TogetherFoundationDatabase, $SavedIdeasTable> {
  $$SavedIdeasTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get typeCode => $composableBuilder(
    column: $table.typeCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryCode => $composableBuilder(
    column: $table.categoryCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get modifiedAtMicros => $composableBuilder(
    column: $table.modifiedAtMicros,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SavedIdeasTableOrderingComposer
    extends Composer<_$TogetherFoundationDatabase, $SavedIdeasTable> {
  $$SavedIdeasTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get typeCode => $composableBuilder(
    column: $table.typeCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryCode => $composableBuilder(
    column: $table.categoryCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get modifiedAtMicros => $composableBuilder(
    column: $table.modifiedAtMicros,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SavedIdeasTableAnnotationComposer
    extends Composer<_$TogetherFoundationDatabase, $SavedIdeasTable> {
  $$SavedIdeasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get typeCode =>
      $composableBuilder(column: $table.typeCode, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoryCode => $composableBuilder(
    column: $table.categoryCode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => column,
  );

  GeneratedColumn<int> get modifiedAtMicros => $composableBuilder(
    column: $table.modifiedAtMicros,
    builder: (column) => column,
  );
}

class $$SavedIdeasTableTableManager
    extends
        RootTableManager<
          _$TogetherFoundationDatabase,
          $SavedIdeasTable,
          SavedIdeaRow,
          $$SavedIdeasTableFilterComposer,
          $$SavedIdeasTableOrderingComposer,
          $$SavedIdeasTableAnnotationComposer,
          $$SavedIdeasTableCreateCompanionBuilder,
          $$SavedIdeasTableUpdateCompanionBuilder,
          (
            SavedIdeaRow,
            BaseReferences<
              _$TogetherFoundationDatabase,
              $SavedIdeasTable,
              SavedIdeaRow
            >,
          ),
          SavedIdeaRow,
          PrefetchHooks Function()
        > {
  $$SavedIdeasTableTableManager(
    _$TogetherFoundationDatabase db,
    $SavedIdeasTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavedIdeasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavedIdeasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavedIdeasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> typeCode = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> categoryCode = const Value.absent(),
                Value<int> createdAtMicros = const Value.absent(),
                Value<int> modifiedAtMicros = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SavedIdeasCompanion(
                id: id,
                title: title,
                typeCode: typeCode,
                description: description,
                categoryCode: categoryCode,
                createdAtMicros: createdAtMicros,
                modifiedAtMicros: modifiedAtMicros,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String typeCode,
                Value<String?> description = const Value.absent(),
                Value<String?> categoryCode = const Value.absent(),
                required int createdAtMicros,
                required int modifiedAtMicros,
                Value<int> rowid = const Value.absent(),
              }) => SavedIdeasCompanion.insert(
                id: id,
                title: title,
                typeCode: typeCode,
                description: description,
                categoryCode: categoryCode,
                createdAtMicros: createdAtMicros,
                modifiedAtMicros: modifiedAtMicros,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavedIdeasTable, SavedIdeaRow>(table),
                  BaseReferences<
                    _$TogetherFoundationDatabase,
                    $SavedIdeasTable,
                    SavedIdeaRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SavedIdeasTableProcessedTableManager =
    ProcessedTableManager<
      _$TogetherFoundationDatabase,
      $SavedIdeasTable,
      SavedIdeaRow,
      $$SavedIdeasTableFilterComposer,
      $$SavedIdeasTableOrderingComposer,
      $$SavedIdeasTableAnnotationComposer,
      $$SavedIdeasTableCreateCompanionBuilder,
      $$SavedIdeasTableUpdateCompanionBuilder,
      (
        SavedIdeaRow,
        BaseReferences<
          _$TogetherFoundationDatabase,
          $SavedIdeasTable,
          SavedIdeaRow
        >,
      ),
      SavedIdeaRow,
      PrefetchHooks Function()
    >;

class $TogetherFoundationDatabaseManager {
  final _$TogetherFoundationDatabase _db;
  $TogetherFoundationDatabaseManager(this._db);
  $$StorageMetadataTableTableManager get storageMetadata =>
      $$StorageMetadataTableTableManager(_db, _db.storageMetadata);
  $$ActivityDefinitionsTableTableManager get activityDefinitions =>
      $$ActivityDefinitionsTableTableManager(_db, _db.activityDefinitions);
  $$ActivityContextsTableTableManager get activityContexts =>
      $$ActivityContextsTableTableManager(_db, _db.activityContexts);
  $$RecordedActionsTableTableManager get recordedActions =>
      $$RecordedActionsTableTableManager(_db, _db.recordedActions);
  $$ActivitySnapshotsTableTableManager get activitySnapshots =>
      $$ActivitySnapshotsTableTableManager(_db, _db.activitySnapshots);
  $$PartnerPreferencesTableTableManager get partnerPreferences =>
      $$PartnerPreferencesTableTableManager(_db, _db.partnerPreferences);
  $$PartnerPreferenceContextsTableTableManager get partnerPreferenceContexts =>
      $$PartnerPreferenceContextsTableTableManager(
        _db,
        _db.partnerPreferenceContexts,
      );
  $$CycleConsentEventsTableTableManager get cycleConsentEvents =>
      $$CycleConsentEventsTableTableManager(_db, _db.cycleConsentEvents);
  $$CycleRecordsTableTableManager get cycleRecords =>
      $$CycleRecordsTableTableManager(_db, _db.cycleRecords);
  $$CycleTrackingSettingsTableTableManager get cycleTrackingSettings =>
      $$CycleTrackingSettingsTableTableManager(_db, _db.cycleTrackingSettings);
  $$CareInventoryItemsTableTableManager get careInventoryItems =>
      $$CareInventoryItemsTableTableManager(_db, _db.careInventoryItems);
  $$SavedIdeasTableTableManager get savedIdeas =>
      $$SavedIdeasTableTableManager(_db, _db.savedIdeas);
}
