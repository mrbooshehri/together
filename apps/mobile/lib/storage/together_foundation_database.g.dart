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
    idxActivityDefinitionsCategory,
    idxActivityContextsContext,
    idxRecordedActionsLocalDateCategory,
    idxRecordedActionsActivity,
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
}
