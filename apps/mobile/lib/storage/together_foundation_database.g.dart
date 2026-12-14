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
  static const VerificationMeta _careCategoryCodeMeta = const VerificationMeta(
    'careCategoryCode',
  );
  @override
  late final GeneratedColumn<String> careCategoryCode = GeneratedColumn<String>(
    'care_category_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    careCategoryCode,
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
    if (data.containsKey('care_category_code')) {
      context.handle(
        _careCategoryCodeMeta,
        careCategoryCode.isAcceptableOrUnknown(
          data['care_category_code']!,
          _careCategoryCodeMeta,
        ),
      );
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
      careCategoryCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}care_category_code'],
      ),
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
  final String? careCategoryCode;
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
    this.careCategoryCode,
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
    if (!nullToAbsent || careCategoryCode != null) {
      map['care_category_code'] = Variable<String>(careCategoryCode);
    }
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
      careCategoryCode: careCategoryCode == null && nullToAbsent
          ? const Value.absent()
          : Value(careCategoryCode),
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
      careCategoryCode: serializer.fromJson<String?>(json['careCategoryCode']),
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
      'careCategoryCode': serializer.toJson<String?>(careCategoryCode),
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
    Value<String?> careCategoryCode = const Value.absent(),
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
    careCategoryCode: careCategoryCode.present
        ? careCategoryCode.value
        : this.careCategoryCode,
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
      careCategoryCode: data.careCategoryCode.present
          ? data.careCategoryCode.value
          : this.careCategoryCode,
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
          ..write('careCategoryCode: $careCategoryCode, ')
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
    careCategoryCode,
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
          other.careCategoryCode == this.careCategoryCode &&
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
  final Value<String?> careCategoryCode;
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
    this.careCategoryCode = const Value.absent(),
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
    this.careCategoryCode = const Value.absent(),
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
    Expression<String>? careCategoryCode,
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
      if (careCategoryCode != null) 'care_category_code': careCategoryCode,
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
    Value<String?>? careCategoryCode,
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
      careCategoryCode: careCategoryCode ?? this.careCategoryCode,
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
    if (careCategoryCode.present) {
      map['care_category_code'] = Variable<String>(careCategoryCode.value);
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
          ..write('careCategoryCode: $careCategoryCode, ')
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

class $CalendarSourcesTable extends CalendarSources
    with TableInfo<$CalendarSourcesTable, CalendarSourceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CalendarSourcesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _providerIdMeta = const VerificationMeta(
    'providerId',
  );
  @override
  late final GeneratedColumn<String> providerId = GeneratedColumn<String>(
    'provider_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountScopeMeta = const VerificationMeta(
    'accountScope',
  );
  @override
  late final GeneratedColumn<String> accountScope = GeneratedColumn<String>(
    'account_scope',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _providerCalendarIdMeta =
      const VerificationMeta('providerCalendarId');
  @override
  late final GeneratedColumn<String> providerCalendarId =
      GeneratedColumn<String>(
        'provider_calendar_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
  );
  static const VerificationMeta _stateCodeMeta = const VerificationMeta(
    'stateCode',
  );
  @override
  late final GeneratedColumn<String> stateCode = GeneratedColumn<String>(
    'state_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastSeenAtMicrosMeta = const VerificationMeta(
    'lastSeenAtMicros',
  );
  @override
  late final GeneratedColumn<int> lastSeenAtMicros = GeneratedColumn<int>(
    'last_seen_at_micros',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
  List<GeneratedColumn> get $columns => [
    id,
    providerId,
    accountScope,
    providerCalendarId,
    displayName,
    enabled,
    stateCode,
    lastSeenAtMicros,
    payloadJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'calendar_sources';
  @override
  VerificationContext validateIntegrity(
    Insertable<CalendarSourceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('provider_id')) {
      context.handle(
        _providerIdMeta,
        providerId.isAcceptableOrUnknown(data['provider_id']!, _providerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_providerIdMeta);
    }
    if (data.containsKey('account_scope')) {
      context.handle(
        _accountScopeMeta,
        accountScope.isAcceptableOrUnknown(
          data['account_scope']!,
          _accountScopeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_accountScopeMeta);
    }
    if (data.containsKey('provider_calendar_id')) {
      context.handle(
        _providerCalendarIdMeta,
        providerCalendarId.isAcceptableOrUnknown(
          data['provider_calendar_id']!,
          _providerCalendarIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_providerCalendarIdMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    } else if (isInserting) {
      context.missing(_enabledMeta);
    }
    if (data.containsKey('state_code')) {
      context.handle(
        _stateCodeMeta,
        stateCode.isAcceptableOrUnknown(data['state_code']!, _stateCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_stateCodeMeta);
    }
    if (data.containsKey('last_seen_at_micros')) {
      context.handle(
        _lastSeenAtMicrosMeta,
        lastSeenAtMicros.isAcceptableOrUnknown(
          data['last_seen_at_micros']!,
          _lastSeenAtMicrosMeta,
        ),
      );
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {providerId, accountScope, providerCalendarId},
  ];
  @override
  CalendarSourceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CalendarSourceRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      providerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provider_id'],
      )!,
      accountScope: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_scope'],
      )!,
      providerCalendarId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provider_calendar_id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      stateCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state_code'],
      )!,
      lastSeenAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_seen_at_micros'],
      ),
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
    );
  }

  @override
  $CalendarSourcesTable createAlias(String alias) {
    return $CalendarSourcesTable(attachedDatabase, alias);
  }
}

class CalendarSourceRow extends DataClass
    implements Insertable<CalendarSourceRow> {
  final String id;
  final String providerId;
  final String accountScope;
  final String providerCalendarId;
  final String displayName;
  final bool enabled;
  final String stateCode;
  final int? lastSeenAtMicros;
  final String payloadJson;
  const CalendarSourceRow({
    required this.id,
    required this.providerId,
    required this.accountScope,
    required this.providerCalendarId,
    required this.displayName,
    required this.enabled,
    required this.stateCode,
    this.lastSeenAtMicros,
    required this.payloadJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['provider_id'] = Variable<String>(providerId);
    map['account_scope'] = Variable<String>(accountScope);
    map['provider_calendar_id'] = Variable<String>(providerCalendarId);
    map['display_name'] = Variable<String>(displayName);
    map['enabled'] = Variable<bool>(enabled);
    map['state_code'] = Variable<String>(stateCode);
    if (!nullToAbsent || lastSeenAtMicros != null) {
      map['last_seen_at_micros'] = Variable<int>(lastSeenAtMicros);
    }
    map['payload_json'] = Variable<String>(payloadJson);
    return map;
  }

  CalendarSourcesCompanion toCompanion(bool nullToAbsent) {
    return CalendarSourcesCompanion(
      id: Value(id),
      providerId: Value(providerId),
      accountScope: Value(accountScope),
      providerCalendarId: Value(providerCalendarId),
      displayName: Value(displayName),
      enabled: Value(enabled),
      stateCode: Value(stateCode),
      lastSeenAtMicros: lastSeenAtMicros == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSeenAtMicros),
      payloadJson: Value(payloadJson),
    );
  }

  factory CalendarSourceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CalendarSourceRow(
      id: serializer.fromJson<String>(json['id']),
      providerId: serializer.fromJson<String>(json['providerId']),
      accountScope: serializer.fromJson<String>(json['accountScope']),
      providerCalendarId: serializer.fromJson<String>(
        json['providerCalendarId'],
      ),
      displayName: serializer.fromJson<String>(json['displayName']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      stateCode: serializer.fromJson<String>(json['stateCode']),
      lastSeenAtMicros: serializer.fromJson<int?>(json['lastSeenAtMicros']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'providerId': serializer.toJson<String>(providerId),
      'accountScope': serializer.toJson<String>(accountScope),
      'providerCalendarId': serializer.toJson<String>(providerCalendarId),
      'displayName': serializer.toJson<String>(displayName),
      'enabled': serializer.toJson<bool>(enabled),
      'stateCode': serializer.toJson<String>(stateCode),
      'lastSeenAtMicros': serializer.toJson<int?>(lastSeenAtMicros),
      'payloadJson': serializer.toJson<String>(payloadJson),
    };
  }

  CalendarSourceRow copyWith({
    String? id,
    String? providerId,
    String? accountScope,
    String? providerCalendarId,
    String? displayName,
    bool? enabled,
    String? stateCode,
    Value<int?> lastSeenAtMicros = const Value.absent(),
    String? payloadJson,
  }) => CalendarSourceRow(
    id: id ?? this.id,
    providerId: providerId ?? this.providerId,
    accountScope: accountScope ?? this.accountScope,
    providerCalendarId: providerCalendarId ?? this.providerCalendarId,
    displayName: displayName ?? this.displayName,
    enabled: enabled ?? this.enabled,
    stateCode: stateCode ?? this.stateCode,
    lastSeenAtMicros: lastSeenAtMicros.present
        ? lastSeenAtMicros.value
        : this.lastSeenAtMicros,
    payloadJson: payloadJson ?? this.payloadJson,
  );
  CalendarSourceRow copyWithCompanion(CalendarSourcesCompanion data) {
    return CalendarSourceRow(
      id: data.id.present ? data.id.value : this.id,
      providerId: data.providerId.present
          ? data.providerId.value
          : this.providerId,
      accountScope: data.accountScope.present
          ? data.accountScope.value
          : this.accountScope,
      providerCalendarId: data.providerCalendarId.present
          ? data.providerCalendarId.value
          : this.providerCalendarId,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      stateCode: data.stateCode.present ? data.stateCode.value : this.stateCode,
      lastSeenAtMicros: data.lastSeenAtMicros.present
          ? data.lastSeenAtMicros.value
          : this.lastSeenAtMicros,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CalendarSourceRow(')
          ..write('id: $id, ')
          ..write('providerId: $providerId, ')
          ..write('accountScope: $accountScope, ')
          ..write('providerCalendarId: $providerCalendarId, ')
          ..write('displayName: $displayName, ')
          ..write('enabled: $enabled, ')
          ..write('stateCode: $stateCode, ')
          ..write('lastSeenAtMicros: $lastSeenAtMicros, ')
          ..write('payloadJson: $payloadJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    providerId,
    accountScope,
    providerCalendarId,
    displayName,
    enabled,
    stateCode,
    lastSeenAtMicros,
    payloadJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CalendarSourceRow &&
          other.id == this.id &&
          other.providerId == this.providerId &&
          other.accountScope == this.accountScope &&
          other.providerCalendarId == this.providerCalendarId &&
          other.displayName == this.displayName &&
          other.enabled == this.enabled &&
          other.stateCode == this.stateCode &&
          other.lastSeenAtMicros == this.lastSeenAtMicros &&
          other.payloadJson == this.payloadJson);
}

class CalendarSourcesCompanion extends UpdateCompanion<CalendarSourceRow> {
  final Value<String> id;
  final Value<String> providerId;
  final Value<String> accountScope;
  final Value<String> providerCalendarId;
  final Value<String> displayName;
  final Value<bool> enabled;
  final Value<String> stateCode;
  final Value<int?> lastSeenAtMicros;
  final Value<String> payloadJson;
  final Value<int> rowid;
  const CalendarSourcesCompanion({
    this.id = const Value.absent(),
    this.providerId = const Value.absent(),
    this.accountScope = const Value.absent(),
    this.providerCalendarId = const Value.absent(),
    this.displayName = const Value.absent(),
    this.enabled = const Value.absent(),
    this.stateCode = const Value.absent(),
    this.lastSeenAtMicros = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CalendarSourcesCompanion.insert({
    required String id,
    required String providerId,
    required String accountScope,
    required String providerCalendarId,
    required String displayName,
    required bool enabled,
    required String stateCode,
    this.lastSeenAtMicros = const Value.absent(),
    required String payloadJson,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       providerId = Value(providerId),
       accountScope = Value(accountScope),
       providerCalendarId = Value(providerCalendarId),
       displayName = Value(displayName),
       enabled = Value(enabled),
       stateCode = Value(stateCode),
       payloadJson = Value(payloadJson);
  static Insertable<CalendarSourceRow> custom({
    Expression<String>? id,
    Expression<String>? providerId,
    Expression<String>? accountScope,
    Expression<String>? providerCalendarId,
    Expression<String>? displayName,
    Expression<bool>? enabled,
    Expression<String>? stateCode,
    Expression<int>? lastSeenAtMicros,
    Expression<String>? payloadJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (providerId != null) 'provider_id': providerId,
      if (accountScope != null) 'account_scope': accountScope,
      if (providerCalendarId != null)
        'provider_calendar_id': providerCalendarId,
      if (displayName != null) 'display_name': displayName,
      if (enabled != null) 'enabled': enabled,
      if (stateCode != null) 'state_code': stateCode,
      if (lastSeenAtMicros != null) 'last_seen_at_micros': lastSeenAtMicros,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CalendarSourcesCompanion copyWith({
    Value<String>? id,
    Value<String>? providerId,
    Value<String>? accountScope,
    Value<String>? providerCalendarId,
    Value<String>? displayName,
    Value<bool>? enabled,
    Value<String>? stateCode,
    Value<int?>? lastSeenAtMicros,
    Value<String>? payloadJson,
    Value<int>? rowid,
  }) {
    return CalendarSourcesCompanion(
      id: id ?? this.id,
      providerId: providerId ?? this.providerId,
      accountScope: accountScope ?? this.accountScope,
      providerCalendarId: providerCalendarId ?? this.providerCalendarId,
      displayName: displayName ?? this.displayName,
      enabled: enabled ?? this.enabled,
      stateCode: stateCode ?? this.stateCode,
      lastSeenAtMicros: lastSeenAtMicros ?? this.lastSeenAtMicros,
      payloadJson: payloadJson ?? this.payloadJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (providerId.present) {
      map['provider_id'] = Variable<String>(providerId.value);
    }
    if (accountScope.present) {
      map['account_scope'] = Variable<String>(accountScope.value);
    }
    if (providerCalendarId.present) {
      map['provider_calendar_id'] = Variable<String>(providerCalendarId.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (stateCode.present) {
      map['state_code'] = Variable<String>(stateCode.value);
    }
    if (lastSeenAtMicros.present) {
      map['last_seen_at_micros'] = Variable<int>(lastSeenAtMicros.value);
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
    return (StringBuffer('CalendarSourcesCompanion(')
          ..write('id: $id, ')
          ..write('providerId: $providerId, ')
          ..write('accountScope: $accountScope, ')
          ..write('providerCalendarId: $providerCalendarId, ')
          ..write('displayName: $displayName, ')
          ..write('enabled: $enabled, ')
          ..write('stateCode: $stateCode, ')
          ..write('lastSeenAtMicros: $lastSeenAtMicros, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OccasionsTable extends Occasions
    with TableInfo<$OccasionsTable, OccasionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OccasionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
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
  static const VerificationMeta _timeMeta = const VerificationMeta('time');
  @override
  late final GeneratedColumn<String> time = GeneratedColumn<String>(
    'time',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _timeZoneIdMeta = const VerificationMeta(
    'timeZoneId',
  );
  @override
  late final GeneratedColumn<String> timeZoneId = GeneratedColumn<String>(
    'time_zone_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES calendar_sources (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _externalStableKeyMeta = const VerificationMeta(
    'externalStableKey',
  );
  @override
  late final GeneratedColumn<String> externalStableKey =
      GeneratedColumn<String>(
        'external_stable_key',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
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
  List<GeneratedColumn> get $columns => [
    id,
    title,
    date,
    originCode,
    time,
    timeZoneId,
    sourceId,
    externalStableKey,
    payloadJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'occasions';
  @override
  VerificationContext validateIntegrity(
    Insertable<OccasionRow> instance, {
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
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('origin_code')) {
      context.handle(
        _originCodeMeta,
        originCode.isAcceptableOrUnknown(data['origin_code']!, _originCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_originCodeMeta);
    }
    if (data.containsKey('time')) {
      context.handle(
        _timeMeta,
        time.isAcceptableOrUnknown(data['time']!, _timeMeta),
      );
    }
    if (data.containsKey('time_zone_id')) {
      context.handle(
        _timeZoneIdMeta,
        timeZoneId.isAcceptableOrUnknown(
          data['time_zone_id']!,
          _timeZoneIdMeta,
        ),
      );
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    }
    if (data.containsKey('external_stable_key')) {
      context.handle(
        _externalStableKeyMeta,
        externalStableKey.isAcceptableOrUnknown(
          data['external_stable_key']!,
          _externalStableKeyMeta,
        ),
      );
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {externalStableKey},
  ];
  @override
  OccasionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OccasionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      originCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin_code'],
      )!,
      time: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time'],
      ),
      timeZoneId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_zone_id'],
      ),
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      ),
      externalStableKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}external_stable_key'],
      ),
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
    );
  }

  @override
  $OccasionsTable createAlias(String alias) {
    return $OccasionsTable(attachedDatabase, alias);
  }
}

class OccasionRow extends DataClass implements Insertable<OccasionRow> {
  final String id;
  final String title;
  final String date;
  final String originCode;
  final String? time;
  final String? timeZoneId;
  final String? sourceId;
  final String? externalStableKey;
  final String payloadJson;
  const OccasionRow({
    required this.id,
    required this.title,
    required this.date,
    required this.originCode,
    this.time,
    this.timeZoneId,
    this.sourceId,
    this.externalStableKey,
    required this.payloadJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['date'] = Variable<String>(date);
    map['origin_code'] = Variable<String>(originCode);
    if (!nullToAbsent || time != null) {
      map['time'] = Variable<String>(time);
    }
    if (!nullToAbsent || timeZoneId != null) {
      map['time_zone_id'] = Variable<String>(timeZoneId);
    }
    if (!nullToAbsent || sourceId != null) {
      map['source_id'] = Variable<String>(sourceId);
    }
    if (!nullToAbsent || externalStableKey != null) {
      map['external_stable_key'] = Variable<String>(externalStableKey);
    }
    map['payload_json'] = Variable<String>(payloadJson);
    return map;
  }

  OccasionsCompanion toCompanion(bool nullToAbsent) {
    return OccasionsCompanion(
      id: Value(id),
      title: Value(title),
      date: Value(date),
      originCode: Value(originCode),
      time: time == null && nullToAbsent ? const Value.absent() : Value(time),
      timeZoneId: timeZoneId == null && nullToAbsent
          ? const Value.absent()
          : Value(timeZoneId),
      sourceId: sourceId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceId),
      externalStableKey: externalStableKey == null && nullToAbsent
          ? const Value.absent()
          : Value(externalStableKey),
      payloadJson: Value(payloadJson),
    );
  }

  factory OccasionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OccasionRow(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      date: serializer.fromJson<String>(json['date']),
      originCode: serializer.fromJson<String>(json['originCode']),
      time: serializer.fromJson<String?>(json['time']),
      timeZoneId: serializer.fromJson<String?>(json['timeZoneId']),
      sourceId: serializer.fromJson<String?>(json['sourceId']),
      externalStableKey: serializer.fromJson<String?>(
        json['externalStableKey'],
      ),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'date': serializer.toJson<String>(date),
      'originCode': serializer.toJson<String>(originCode),
      'time': serializer.toJson<String?>(time),
      'timeZoneId': serializer.toJson<String?>(timeZoneId),
      'sourceId': serializer.toJson<String?>(sourceId),
      'externalStableKey': serializer.toJson<String?>(externalStableKey),
      'payloadJson': serializer.toJson<String>(payloadJson),
    };
  }

  OccasionRow copyWith({
    String? id,
    String? title,
    String? date,
    String? originCode,
    Value<String?> time = const Value.absent(),
    Value<String?> timeZoneId = const Value.absent(),
    Value<String?> sourceId = const Value.absent(),
    Value<String?> externalStableKey = const Value.absent(),
    String? payloadJson,
  }) => OccasionRow(
    id: id ?? this.id,
    title: title ?? this.title,
    date: date ?? this.date,
    originCode: originCode ?? this.originCode,
    time: time.present ? time.value : this.time,
    timeZoneId: timeZoneId.present ? timeZoneId.value : this.timeZoneId,
    sourceId: sourceId.present ? sourceId.value : this.sourceId,
    externalStableKey: externalStableKey.present
        ? externalStableKey.value
        : this.externalStableKey,
    payloadJson: payloadJson ?? this.payloadJson,
  );
  OccasionRow copyWithCompanion(OccasionsCompanion data) {
    return OccasionRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      date: data.date.present ? data.date.value : this.date,
      originCode: data.originCode.present
          ? data.originCode.value
          : this.originCode,
      time: data.time.present ? data.time.value : this.time,
      timeZoneId: data.timeZoneId.present
          ? data.timeZoneId.value
          : this.timeZoneId,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      externalStableKey: data.externalStableKey.present
          ? data.externalStableKey.value
          : this.externalStableKey,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OccasionRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('date: $date, ')
          ..write('originCode: $originCode, ')
          ..write('time: $time, ')
          ..write('timeZoneId: $timeZoneId, ')
          ..write('sourceId: $sourceId, ')
          ..write('externalStableKey: $externalStableKey, ')
          ..write('payloadJson: $payloadJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    date,
    originCode,
    time,
    timeZoneId,
    sourceId,
    externalStableKey,
    payloadJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OccasionRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.date == this.date &&
          other.originCode == this.originCode &&
          other.time == this.time &&
          other.timeZoneId == this.timeZoneId &&
          other.sourceId == this.sourceId &&
          other.externalStableKey == this.externalStableKey &&
          other.payloadJson == this.payloadJson);
}

class OccasionsCompanion extends UpdateCompanion<OccasionRow> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> date;
  final Value<String> originCode;
  final Value<String?> time;
  final Value<String?> timeZoneId;
  final Value<String?> sourceId;
  final Value<String?> externalStableKey;
  final Value<String> payloadJson;
  final Value<int> rowid;
  const OccasionsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.date = const Value.absent(),
    this.originCode = const Value.absent(),
    this.time = const Value.absent(),
    this.timeZoneId = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.externalStableKey = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OccasionsCompanion.insert({
    required String id,
    required String title,
    required String date,
    required String originCode,
    this.time = const Value.absent(),
    this.timeZoneId = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.externalStableKey = const Value.absent(),
    required String payloadJson,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       date = Value(date),
       originCode = Value(originCode),
       payloadJson = Value(payloadJson);
  static Insertable<OccasionRow> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? date,
    Expression<String>? originCode,
    Expression<String>? time,
    Expression<String>? timeZoneId,
    Expression<String>? sourceId,
    Expression<String>? externalStableKey,
    Expression<String>? payloadJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (date != null) 'date': date,
      if (originCode != null) 'origin_code': originCode,
      if (time != null) 'time': time,
      if (timeZoneId != null) 'time_zone_id': timeZoneId,
      if (sourceId != null) 'source_id': sourceId,
      if (externalStableKey != null) 'external_stable_key': externalStableKey,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OccasionsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? date,
    Value<String>? originCode,
    Value<String?>? time,
    Value<String?>? timeZoneId,
    Value<String?>? sourceId,
    Value<String?>? externalStableKey,
    Value<String>? payloadJson,
    Value<int>? rowid,
  }) {
    return OccasionsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      date: date ?? this.date,
      originCode: originCode ?? this.originCode,
      time: time ?? this.time,
      timeZoneId: timeZoneId ?? this.timeZoneId,
      sourceId: sourceId ?? this.sourceId,
      externalStableKey: externalStableKey ?? this.externalStableKey,
      payloadJson: payloadJson ?? this.payloadJson,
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
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (originCode.present) {
      map['origin_code'] = Variable<String>(originCode.value);
    }
    if (time.present) {
      map['time'] = Variable<String>(time.value);
    }
    if (timeZoneId.present) {
      map['time_zone_id'] = Variable<String>(timeZoneId.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (externalStableKey.present) {
      map['external_stable_key'] = Variable<String>(externalStableKey.value);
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
    return (StringBuffer('OccasionsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('date: $date, ')
          ..write('originCode: $originCode, ')
          ..write('time: $time, ')
          ..write('timeZoneId: $timeZoneId, ')
          ..write('sourceId: $sourceId, ')
          ..write('externalStableKey: $externalStableKey, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MomentPlansTable extends MomentPlans
    with TableInfo<$MomentPlansTable, MomentPlanRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MomentPlansTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _statusCodeMeta = const VerificationMeta(
    'statusCode',
  );
  @override
  late final GeneratedColumn<String> statusCode = GeneratedColumn<String>(
    'status_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _planTypeCodeMeta = const VerificationMeta(
    'planTypeCode',
  );
  @override
  late final GeneratedColumn<String> planTypeCode = GeneratedColumn<String>(
    'plan_type_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _specialPlanCategoryCodeMeta =
      const VerificationMeta('specialPlanCategoryCode');
  @override
  late final GeneratedColumn<String> specialPlanCategoryCode =
      GeneratedColumn<String>(
        'special_plan_category_code',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints: 'CHECK (special_plan_category_code IS NULL OR (special_plan_category_code IN (\'celebration\', \'anniversary\', \'birthday\', \'trip\', \'surprise\', \'other\') AND plan_type_code = \'special\'))',
      );
  static const VerificationMeta _anchorKindCodeMeta = const VerificationMeta(
    'anchorKindCode',
  );
  @override
  late final GeneratedColumn<String> anchorKindCode = GeneratedColumn<String>(
    'anchor_kind_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _anchorDateMeta = const VerificationMeta(
    'anchorDate',
  );
  @override
  late final GeneratedColumn<String> anchorDate = GeneratedColumn<String>(
    'anchor_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _anchorTimeMeta = const VerificationMeta(
    'anchorTime',
  );
  @override
  late final GeneratedColumn<String> anchorTime = GeneratedColumn<String>(
    'anchor_time',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _anchorTimeZoneIdMeta = const VerificationMeta(
    'anchorTimeZoneId',
  );
  @override
  late final GeneratedColumn<String> anchorTimeZoneId = GeneratedColumn<String>(
    'anchor_time_zone_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _occasionIdMeta = const VerificationMeta(
    'occasionId',
  );
  @override
  late final GeneratedColumn<String> occasionId = GeneratedColumn<String>(
    'occasion_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES occasions (id) ON DELETE RESTRICT',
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
  List<GeneratedColumn> get $columns => [
    id,
    title,
    statusCode,
    planTypeCode,
    specialPlanCategoryCode,
    anchorKindCode,
    anchorDate,
    anchorTime,
    anchorTimeZoneId,
    occasionId,
    createdAtMicros,
    modifiedAtMicros,
    payloadJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'moment_plans';
  @override
  VerificationContext validateIntegrity(
    Insertable<MomentPlanRow> instance, {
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
    if (data.containsKey('status_code')) {
      context.handle(
        _statusCodeMeta,
        statusCode.isAcceptableOrUnknown(data['status_code']!, _statusCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_statusCodeMeta);
    }
    if (data.containsKey('plan_type_code')) {
      context.handle(
        _planTypeCodeMeta,
        planTypeCode.isAcceptableOrUnknown(
          data['plan_type_code']!,
          _planTypeCodeMeta,
        ),
      );
    }
    if (data.containsKey('special_plan_category_code')) {
      context.handle(
        _specialPlanCategoryCodeMeta,
        specialPlanCategoryCode.isAcceptableOrUnknown(
          data['special_plan_category_code']!,
          _specialPlanCategoryCodeMeta,
        ),
      );
    }
    if (data.containsKey('anchor_kind_code')) {
      context.handle(
        _anchorKindCodeMeta,
        anchorKindCode.isAcceptableOrUnknown(
          data['anchor_kind_code']!,
          _anchorKindCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_anchorKindCodeMeta);
    }
    if (data.containsKey('anchor_date')) {
      context.handle(
        _anchorDateMeta,
        anchorDate.isAcceptableOrUnknown(data['anchor_date']!, _anchorDateMeta),
      );
    }
    if (data.containsKey('anchor_time')) {
      context.handle(
        _anchorTimeMeta,
        anchorTime.isAcceptableOrUnknown(data['anchor_time']!, _anchorTimeMeta),
      );
    }
    if (data.containsKey('anchor_time_zone_id')) {
      context.handle(
        _anchorTimeZoneIdMeta,
        anchorTimeZoneId.isAcceptableOrUnknown(
          data['anchor_time_zone_id']!,
          _anchorTimeZoneIdMeta,
        ),
      );
    }
    if (data.containsKey('occasion_id')) {
      context.handle(
        _occasionIdMeta,
        occasionId.isAcceptableOrUnknown(data['occasion_id']!, _occasionIdMeta),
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MomentPlanRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MomentPlanRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      statusCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status_code'],
      )!,
      planTypeCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_type_code'],
      ),
      specialPlanCategoryCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}special_plan_category_code'],
      ),
      anchorKindCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}anchor_kind_code'],
      )!,
      anchorDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}anchor_date'],
      ),
      anchorTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}anchor_time'],
      ),
      anchorTimeZoneId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}anchor_time_zone_id'],
      ),
      occasionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occasion_id'],
      ),
      createdAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_micros'],
      )!,
      modifiedAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}modified_at_micros'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
    );
  }

  @override
  $MomentPlansTable createAlias(String alias) {
    return $MomentPlansTable(attachedDatabase, alias);
  }
}

class MomentPlanRow extends DataClass implements Insertable<MomentPlanRow> {
  final String id;
  final String title;
  final String statusCode;
  final String? planTypeCode;
  final String? specialPlanCategoryCode;
  final String anchorKindCode;
  final String? anchorDate;
  final String? anchorTime;
  final String? anchorTimeZoneId;
  final String? occasionId;
  final int createdAtMicros;
  final int modifiedAtMicros;
  final String payloadJson;
  const MomentPlanRow({
    required this.id,
    required this.title,
    required this.statusCode,
    this.planTypeCode,
    this.specialPlanCategoryCode,
    required this.anchorKindCode,
    this.anchorDate,
    this.anchorTime,
    this.anchorTimeZoneId,
    this.occasionId,
    required this.createdAtMicros,
    required this.modifiedAtMicros,
    required this.payloadJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['status_code'] = Variable<String>(statusCode);
    if (!nullToAbsent || planTypeCode != null) {
      map['plan_type_code'] = Variable<String>(planTypeCode);
    }
    if (!nullToAbsent || specialPlanCategoryCode != null) {
      map['special_plan_category_code'] = Variable<String>(
        specialPlanCategoryCode,
      );
    }
    map['anchor_kind_code'] = Variable<String>(anchorKindCode);
    if (!nullToAbsent || anchorDate != null) {
      map['anchor_date'] = Variable<String>(anchorDate);
    }
    if (!nullToAbsent || anchorTime != null) {
      map['anchor_time'] = Variable<String>(anchorTime);
    }
    if (!nullToAbsent || anchorTimeZoneId != null) {
      map['anchor_time_zone_id'] = Variable<String>(anchorTimeZoneId);
    }
    if (!nullToAbsent || occasionId != null) {
      map['occasion_id'] = Variable<String>(occasionId);
    }
    map['created_at_micros'] = Variable<int>(createdAtMicros);
    map['modified_at_micros'] = Variable<int>(modifiedAtMicros);
    map['payload_json'] = Variable<String>(payloadJson);
    return map;
  }

  MomentPlansCompanion toCompanion(bool nullToAbsent) {
    return MomentPlansCompanion(
      id: Value(id),
      title: Value(title),
      statusCode: Value(statusCode),
      planTypeCode: planTypeCode == null && nullToAbsent
          ? const Value.absent()
          : Value(planTypeCode),
      specialPlanCategoryCode: specialPlanCategoryCode == null && nullToAbsent
          ? const Value.absent()
          : Value(specialPlanCategoryCode),
      anchorKindCode: Value(anchorKindCode),
      anchorDate: anchorDate == null && nullToAbsent
          ? const Value.absent()
          : Value(anchorDate),
      anchorTime: anchorTime == null && nullToAbsent
          ? const Value.absent()
          : Value(anchorTime),
      anchorTimeZoneId: anchorTimeZoneId == null && nullToAbsent
          ? const Value.absent()
          : Value(anchorTimeZoneId),
      occasionId: occasionId == null && nullToAbsent
          ? const Value.absent()
          : Value(occasionId),
      createdAtMicros: Value(createdAtMicros),
      modifiedAtMicros: Value(modifiedAtMicros),
      payloadJson: Value(payloadJson),
    );
  }

  factory MomentPlanRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MomentPlanRow(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      statusCode: serializer.fromJson<String>(json['statusCode']),
      planTypeCode: serializer.fromJson<String?>(json['planTypeCode']),
      specialPlanCategoryCode: serializer.fromJson<String?>(
        json['specialPlanCategoryCode'],
      ),
      anchorKindCode: serializer.fromJson<String>(json['anchorKindCode']),
      anchorDate: serializer.fromJson<String?>(json['anchorDate']),
      anchorTime: serializer.fromJson<String?>(json['anchorTime']),
      anchorTimeZoneId: serializer.fromJson<String?>(json['anchorTimeZoneId']),
      occasionId: serializer.fromJson<String?>(json['occasionId']),
      createdAtMicros: serializer.fromJson<int>(json['createdAtMicros']),
      modifiedAtMicros: serializer.fromJson<int>(json['modifiedAtMicros']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'statusCode': serializer.toJson<String>(statusCode),
      'planTypeCode': serializer.toJson<String?>(planTypeCode),
      'specialPlanCategoryCode': serializer.toJson<String?>(
        specialPlanCategoryCode,
      ),
      'anchorKindCode': serializer.toJson<String>(anchorKindCode),
      'anchorDate': serializer.toJson<String?>(anchorDate),
      'anchorTime': serializer.toJson<String?>(anchorTime),
      'anchorTimeZoneId': serializer.toJson<String?>(anchorTimeZoneId),
      'occasionId': serializer.toJson<String?>(occasionId),
      'createdAtMicros': serializer.toJson<int>(createdAtMicros),
      'modifiedAtMicros': serializer.toJson<int>(modifiedAtMicros),
      'payloadJson': serializer.toJson<String>(payloadJson),
    };
  }

  MomentPlanRow copyWith({
    String? id,
    String? title,
    String? statusCode,
    Value<String?> planTypeCode = const Value.absent(),
    Value<String?> specialPlanCategoryCode = const Value.absent(),
    String? anchorKindCode,
    Value<String?> anchorDate = const Value.absent(),
    Value<String?> anchorTime = const Value.absent(),
    Value<String?> anchorTimeZoneId = const Value.absent(),
    Value<String?> occasionId = const Value.absent(),
    int? createdAtMicros,
    int? modifiedAtMicros,
    String? payloadJson,
  }) => MomentPlanRow(
    id: id ?? this.id,
    title: title ?? this.title,
    statusCode: statusCode ?? this.statusCode,
    planTypeCode: planTypeCode.present ? planTypeCode.value : this.planTypeCode,
    specialPlanCategoryCode: specialPlanCategoryCode.present
        ? specialPlanCategoryCode.value
        : this.specialPlanCategoryCode,
    anchorKindCode: anchorKindCode ?? this.anchorKindCode,
    anchorDate: anchorDate.present ? anchorDate.value : this.anchorDate,
    anchorTime: anchorTime.present ? anchorTime.value : this.anchorTime,
    anchorTimeZoneId: anchorTimeZoneId.present
        ? anchorTimeZoneId.value
        : this.anchorTimeZoneId,
    occasionId: occasionId.present ? occasionId.value : this.occasionId,
    createdAtMicros: createdAtMicros ?? this.createdAtMicros,
    modifiedAtMicros: modifiedAtMicros ?? this.modifiedAtMicros,
    payloadJson: payloadJson ?? this.payloadJson,
  );
  MomentPlanRow copyWithCompanion(MomentPlansCompanion data) {
    return MomentPlanRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      statusCode: data.statusCode.present
          ? data.statusCode.value
          : this.statusCode,
      planTypeCode: data.planTypeCode.present
          ? data.planTypeCode.value
          : this.planTypeCode,
      specialPlanCategoryCode: data.specialPlanCategoryCode.present
          ? data.specialPlanCategoryCode.value
          : this.specialPlanCategoryCode,
      anchorKindCode: data.anchorKindCode.present
          ? data.anchorKindCode.value
          : this.anchorKindCode,
      anchorDate: data.anchorDate.present
          ? data.anchorDate.value
          : this.anchorDate,
      anchorTime: data.anchorTime.present
          ? data.anchorTime.value
          : this.anchorTime,
      anchorTimeZoneId: data.anchorTimeZoneId.present
          ? data.anchorTimeZoneId.value
          : this.anchorTimeZoneId,
      occasionId: data.occasionId.present
          ? data.occasionId.value
          : this.occasionId,
      createdAtMicros: data.createdAtMicros.present
          ? data.createdAtMicros.value
          : this.createdAtMicros,
      modifiedAtMicros: data.modifiedAtMicros.present
          ? data.modifiedAtMicros.value
          : this.modifiedAtMicros,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MomentPlanRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('statusCode: $statusCode, ')
          ..write('planTypeCode: $planTypeCode, ')
          ..write('specialPlanCategoryCode: $specialPlanCategoryCode, ')
          ..write('anchorKindCode: $anchorKindCode, ')
          ..write('anchorDate: $anchorDate, ')
          ..write('anchorTime: $anchorTime, ')
          ..write('anchorTimeZoneId: $anchorTimeZoneId, ')
          ..write('occasionId: $occasionId, ')
          ..write('createdAtMicros: $createdAtMicros, ')
          ..write('modifiedAtMicros: $modifiedAtMicros, ')
          ..write('payloadJson: $payloadJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    statusCode,
    planTypeCode,
    specialPlanCategoryCode,
    anchorKindCode,
    anchorDate,
    anchorTime,
    anchorTimeZoneId,
    occasionId,
    createdAtMicros,
    modifiedAtMicros,
    payloadJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MomentPlanRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.statusCode == this.statusCode &&
          other.planTypeCode == this.planTypeCode &&
          other.specialPlanCategoryCode == this.specialPlanCategoryCode &&
          other.anchorKindCode == this.anchorKindCode &&
          other.anchorDate == this.anchorDate &&
          other.anchorTime == this.anchorTime &&
          other.anchorTimeZoneId == this.anchorTimeZoneId &&
          other.occasionId == this.occasionId &&
          other.createdAtMicros == this.createdAtMicros &&
          other.modifiedAtMicros == this.modifiedAtMicros &&
          other.payloadJson == this.payloadJson);
}

class MomentPlansCompanion extends UpdateCompanion<MomentPlanRow> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> statusCode;
  final Value<String?> planTypeCode;
  final Value<String?> specialPlanCategoryCode;
  final Value<String> anchorKindCode;
  final Value<String?> anchorDate;
  final Value<String?> anchorTime;
  final Value<String?> anchorTimeZoneId;
  final Value<String?> occasionId;
  final Value<int> createdAtMicros;
  final Value<int> modifiedAtMicros;
  final Value<String> payloadJson;
  final Value<int> rowid;
  const MomentPlansCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.statusCode = const Value.absent(),
    this.planTypeCode = const Value.absent(),
    this.specialPlanCategoryCode = const Value.absent(),
    this.anchorKindCode = const Value.absent(),
    this.anchorDate = const Value.absent(),
    this.anchorTime = const Value.absent(),
    this.anchorTimeZoneId = const Value.absent(),
    this.occasionId = const Value.absent(),
    this.createdAtMicros = const Value.absent(),
    this.modifiedAtMicros = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MomentPlansCompanion.insert({
    required String id,
    required String title,
    required String statusCode,
    this.planTypeCode = const Value.absent(),
    this.specialPlanCategoryCode = const Value.absent(),
    required String anchorKindCode,
    this.anchorDate = const Value.absent(),
    this.anchorTime = const Value.absent(),
    this.anchorTimeZoneId = const Value.absent(),
    this.occasionId = const Value.absent(),
    required int createdAtMicros,
    required int modifiedAtMicros,
    required String payloadJson,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       statusCode = Value(statusCode),
       anchorKindCode = Value(anchorKindCode),
       createdAtMicros = Value(createdAtMicros),
       modifiedAtMicros = Value(modifiedAtMicros),
       payloadJson = Value(payloadJson);
  static Insertable<MomentPlanRow> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? statusCode,
    Expression<String>? planTypeCode,
    Expression<String>? specialPlanCategoryCode,
    Expression<String>? anchorKindCode,
    Expression<String>? anchorDate,
    Expression<String>? anchorTime,
    Expression<String>? anchorTimeZoneId,
    Expression<String>? occasionId,
    Expression<int>? createdAtMicros,
    Expression<int>? modifiedAtMicros,
    Expression<String>? payloadJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (statusCode != null) 'status_code': statusCode,
      if (planTypeCode != null) 'plan_type_code': planTypeCode,
      if (specialPlanCategoryCode != null)
        'special_plan_category_code': specialPlanCategoryCode,
      if (anchorKindCode != null) 'anchor_kind_code': anchorKindCode,
      if (anchorDate != null) 'anchor_date': anchorDate,
      if (anchorTime != null) 'anchor_time': anchorTime,
      if (anchorTimeZoneId != null) 'anchor_time_zone_id': anchorTimeZoneId,
      if (occasionId != null) 'occasion_id': occasionId,
      if (createdAtMicros != null) 'created_at_micros': createdAtMicros,
      if (modifiedAtMicros != null) 'modified_at_micros': modifiedAtMicros,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MomentPlansCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? statusCode,
    Value<String?>? planTypeCode,
    Value<String?>? specialPlanCategoryCode,
    Value<String>? anchorKindCode,
    Value<String?>? anchorDate,
    Value<String?>? anchorTime,
    Value<String?>? anchorTimeZoneId,
    Value<String?>? occasionId,
    Value<int>? createdAtMicros,
    Value<int>? modifiedAtMicros,
    Value<String>? payloadJson,
    Value<int>? rowid,
  }) {
    return MomentPlansCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      statusCode: statusCode ?? this.statusCode,
      planTypeCode: planTypeCode ?? this.planTypeCode,
      specialPlanCategoryCode:
          specialPlanCategoryCode ?? this.specialPlanCategoryCode,
      anchorKindCode: anchorKindCode ?? this.anchorKindCode,
      anchorDate: anchorDate ?? this.anchorDate,
      anchorTime: anchorTime ?? this.anchorTime,
      anchorTimeZoneId: anchorTimeZoneId ?? this.anchorTimeZoneId,
      occasionId: occasionId ?? this.occasionId,
      createdAtMicros: createdAtMicros ?? this.createdAtMicros,
      modifiedAtMicros: modifiedAtMicros ?? this.modifiedAtMicros,
      payloadJson: payloadJson ?? this.payloadJson,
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
    if (statusCode.present) {
      map['status_code'] = Variable<String>(statusCode.value);
    }
    if (planTypeCode.present) {
      map['plan_type_code'] = Variable<String>(planTypeCode.value);
    }
    if (specialPlanCategoryCode.present) {
      map['special_plan_category_code'] = Variable<String>(
        specialPlanCategoryCode.value,
      );
    }
    if (anchorKindCode.present) {
      map['anchor_kind_code'] = Variable<String>(anchorKindCode.value);
    }
    if (anchorDate.present) {
      map['anchor_date'] = Variable<String>(anchorDate.value);
    }
    if (anchorTime.present) {
      map['anchor_time'] = Variable<String>(anchorTime.value);
    }
    if (anchorTimeZoneId.present) {
      map['anchor_time_zone_id'] = Variable<String>(anchorTimeZoneId.value);
    }
    if (occasionId.present) {
      map['occasion_id'] = Variable<String>(occasionId.value);
    }
    if (createdAtMicros.present) {
      map['created_at_micros'] = Variable<int>(createdAtMicros.value);
    }
    if (modifiedAtMicros.present) {
      map['modified_at_micros'] = Variable<int>(modifiedAtMicros.value);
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
    return (StringBuffer('MomentPlansCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('statusCode: $statusCode, ')
          ..write('planTypeCode: $planTypeCode, ')
          ..write('specialPlanCategoryCode: $specialPlanCategoryCode, ')
          ..write('anchorKindCode: $anchorKindCode, ')
          ..write('anchorDate: $anchorDate, ')
          ..write('anchorTime: $anchorTime, ')
          ..write('anchorTimeZoneId: $anchorTimeZoneId, ')
          ..write('occasionId: $occasionId, ')
          ..write('createdAtMicros: $createdAtMicros, ')
          ..write('modifiedAtMicros: $modifiedAtMicros, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlanMilestonesTable extends PlanMilestones
    with TableInfo<$PlanMilestonesTable, PlanMilestoneRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlanMilestonesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _planIdMeta = const VerificationMeta('planId');
  @override
  late final GeneratedColumn<String> planId = GeneratedColumn<String>(
    'plan_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES moment_plans (id) ON DELETE CASCADE',
    ),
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
  static const VerificationMeta _targetDateMeta = const VerificationMeta(
    'targetDate',
  );
  @override
  late final GeneratedColumn<String> targetDate = GeneratedColumn<String>(
    'target_date',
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
  static const VerificationMeta _statusCodeMeta = const VerificationMeta(
    'statusCode',
  );
  @override
  late final GeneratedColumn<String> statusCode = GeneratedColumn<String>(
    'status_code',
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
  static const VerificationMeta _updatedAtMicrosMeta = const VerificationMeta(
    'updatedAtMicros',
  );
  @override
  late final GeneratedColumn<int> updatedAtMicros = GeneratedColumn<int>(
    'updated_at_micros',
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
  List<GeneratedColumn> get $columns => [
    id,
    planId,
    name,
    targetDate,
    notes,
    statusCode,
    createdAtMicros,
    updatedAtMicros,
    payloadJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plan_milestones';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlanMilestoneRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('plan_id')) {
      context.handle(
        _planIdMeta,
        planId.isAcceptableOrUnknown(data['plan_id']!, _planIdMeta),
      );
    } else if (isInserting) {
      context.missing(_planIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('target_date')) {
      context.handle(
        _targetDateMeta,
        targetDate.isAcceptableOrUnknown(data['target_date']!, _targetDateMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('status_code')) {
      context.handle(
        _statusCodeMeta,
        statusCode.isAcceptableOrUnknown(data['status_code']!, _statusCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_statusCodeMeta);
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
    if (data.containsKey('updated_at_micros')) {
      context.handle(
        _updatedAtMicrosMeta,
        updatedAtMicros.isAcceptableOrUnknown(
          data['updated_at_micros']!,
          _updatedAtMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMicrosMeta);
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlanMilestoneRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlanMilestoneRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      planId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      targetDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_date'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      statusCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status_code'],
      )!,
      createdAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_micros'],
      )!,
      updatedAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_micros'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
    );
  }

  @override
  $PlanMilestonesTable createAlias(String alias) {
    return $PlanMilestonesTable(attachedDatabase, alias);
  }
}

class PlanMilestoneRow extends DataClass
    implements Insertable<PlanMilestoneRow> {
  final String id;
  final String planId;
  final String name;
  final String? targetDate;
  final String? notes;
  final String statusCode;
  final int createdAtMicros;
  final int updatedAtMicros;
  final String payloadJson;
  const PlanMilestoneRow({
    required this.id,
    required this.planId,
    required this.name,
    this.targetDate,
    this.notes,
    required this.statusCode,
    required this.createdAtMicros,
    required this.updatedAtMicros,
    required this.payloadJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['plan_id'] = Variable<String>(planId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || targetDate != null) {
      map['target_date'] = Variable<String>(targetDate);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['status_code'] = Variable<String>(statusCode);
    map['created_at_micros'] = Variable<int>(createdAtMicros);
    map['updated_at_micros'] = Variable<int>(updatedAtMicros);
    map['payload_json'] = Variable<String>(payloadJson);
    return map;
  }

  PlanMilestonesCompanion toCompanion(bool nullToAbsent) {
    return PlanMilestonesCompanion(
      id: Value(id),
      planId: Value(planId),
      name: Value(name),
      targetDate: targetDate == null && nullToAbsent
          ? const Value.absent()
          : Value(targetDate),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      statusCode: Value(statusCode),
      createdAtMicros: Value(createdAtMicros),
      updatedAtMicros: Value(updatedAtMicros),
      payloadJson: Value(payloadJson),
    );
  }

  factory PlanMilestoneRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlanMilestoneRow(
      id: serializer.fromJson<String>(json['id']),
      planId: serializer.fromJson<String>(json['planId']),
      name: serializer.fromJson<String>(json['name']),
      targetDate: serializer.fromJson<String?>(json['targetDate']),
      notes: serializer.fromJson<String?>(json['notes']),
      statusCode: serializer.fromJson<String>(json['statusCode']),
      createdAtMicros: serializer.fromJson<int>(json['createdAtMicros']),
      updatedAtMicros: serializer.fromJson<int>(json['updatedAtMicros']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'planId': serializer.toJson<String>(planId),
      'name': serializer.toJson<String>(name),
      'targetDate': serializer.toJson<String?>(targetDate),
      'notes': serializer.toJson<String?>(notes),
      'statusCode': serializer.toJson<String>(statusCode),
      'createdAtMicros': serializer.toJson<int>(createdAtMicros),
      'updatedAtMicros': serializer.toJson<int>(updatedAtMicros),
      'payloadJson': serializer.toJson<String>(payloadJson),
    };
  }

  PlanMilestoneRow copyWith({
    String? id,
    String? planId,
    String? name,
    Value<String?> targetDate = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    String? statusCode,
    int? createdAtMicros,
    int? updatedAtMicros,
    String? payloadJson,
  }) => PlanMilestoneRow(
    id: id ?? this.id,
    planId: planId ?? this.planId,
    name: name ?? this.name,
    targetDate: targetDate.present ? targetDate.value : this.targetDate,
    notes: notes.present ? notes.value : this.notes,
    statusCode: statusCode ?? this.statusCode,
    createdAtMicros: createdAtMicros ?? this.createdAtMicros,
    updatedAtMicros: updatedAtMicros ?? this.updatedAtMicros,
    payloadJson: payloadJson ?? this.payloadJson,
  );
  PlanMilestoneRow copyWithCompanion(PlanMilestonesCompanion data) {
    return PlanMilestoneRow(
      id: data.id.present ? data.id.value : this.id,
      planId: data.planId.present ? data.planId.value : this.planId,
      name: data.name.present ? data.name.value : this.name,
      targetDate: data.targetDate.present
          ? data.targetDate.value
          : this.targetDate,
      notes: data.notes.present ? data.notes.value : this.notes,
      statusCode: data.statusCode.present
          ? data.statusCode.value
          : this.statusCode,
      createdAtMicros: data.createdAtMicros.present
          ? data.createdAtMicros.value
          : this.createdAtMicros,
      updatedAtMicros: data.updatedAtMicros.present
          ? data.updatedAtMicros.value
          : this.updatedAtMicros,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlanMilestoneRow(')
          ..write('id: $id, ')
          ..write('planId: $planId, ')
          ..write('name: $name, ')
          ..write('targetDate: $targetDate, ')
          ..write('notes: $notes, ')
          ..write('statusCode: $statusCode, ')
          ..write('createdAtMicros: $createdAtMicros, ')
          ..write('updatedAtMicros: $updatedAtMicros, ')
          ..write('payloadJson: $payloadJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    planId,
    name,
    targetDate,
    notes,
    statusCode,
    createdAtMicros,
    updatedAtMicros,
    payloadJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlanMilestoneRow &&
          other.id == this.id &&
          other.planId == this.planId &&
          other.name == this.name &&
          other.targetDate == this.targetDate &&
          other.notes == this.notes &&
          other.statusCode == this.statusCode &&
          other.createdAtMicros == this.createdAtMicros &&
          other.updatedAtMicros == this.updatedAtMicros &&
          other.payloadJson == this.payloadJson);
}

class PlanMilestonesCompanion extends UpdateCompanion<PlanMilestoneRow> {
  final Value<String> id;
  final Value<String> planId;
  final Value<String> name;
  final Value<String?> targetDate;
  final Value<String?> notes;
  final Value<String> statusCode;
  final Value<int> createdAtMicros;
  final Value<int> updatedAtMicros;
  final Value<String> payloadJson;
  final Value<int> rowid;
  const PlanMilestonesCompanion({
    this.id = const Value.absent(),
    this.planId = const Value.absent(),
    this.name = const Value.absent(),
    this.targetDate = const Value.absent(),
    this.notes = const Value.absent(),
    this.statusCode = const Value.absent(),
    this.createdAtMicros = const Value.absent(),
    this.updatedAtMicros = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlanMilestonesCompanion.insert({
    required String id,
    required String planId,
    required String name,
    this.targetDate = const Value.absent(),
    this.notes = const Value.absent(),
    required String statusCode,
    required int createdAtMicros,
    required int updatedAtMicros,
    required String payloadJson,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       planId = Value(planId),
       name = Value(name),
       statusCode = Value(statusCode),
       createdAtMicros = Value(createdAtMicros),
       updatedAtMicros = Value(updatedAtMicros),
       payloadJson = Value(payloadJson);
  static Insertable<PlanMilestoneRow> custom({
    Expression<String>? id,
    Expression<String>? planId,
    Expression<String>? name,
    Expression<String>? targetDate,
    Expression<String>? notes,
    Expression<String>? statusCode,
    Expression<int>? createdAtMicros,
    Expression<int>? updatedAtMicros,
    Expression<String>? payloadJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (planId != null) 'plan_id': planId,
      if (name != null) 'name': name,
      if (targetDate != null) 'target_date': targetDate,
      if (notes != null) 'notes': notes,
      if (statusCode != null) 'status_code': statusCode,
      if (createdAtMicros != null) 'created_at_micros': createdAtMicros,
      if (updatedAtMicros != null) 'updated_at_micros': updatedAtMicros,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlanMilestonesCompanion copyWith({
    Value<String>? id,
    Value<String>? planId,
    Value<String>? name,
    Value<String?>? targetDate,
    Value<String?>? notes,
    Value<String>? statusCode,
    Value<int>? createdAtMicros,
    Value<int>? updatedAtMicros,
    Value<String>? payloadJson,
    Value<int>? rowid,
  }) {
    return PlanMilestonesCompanion(
      id: id ?? this.id,
      planId: planId ?? this.planId,
      name: name ?? this.name,
      targetDate: targetDate ?? this.targetDate,
      notes: notes ?? this.notes,
      statusCode: statusCode ?? this.statusCode,
      createdAtMicros: createdAtMicros ?? this.createdAtMicros,
      updatedAtMicros: updatedAtMicros ?? this.updatedAtMicros,
      payloadJson: payloadJson ?? this.payloadJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (planId.present) {
      map['plan_id'] = Variable<String>(planId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (targetDate.present) {
      map['target_date'] = Variable<String>(targetDate.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (statusCode.present) {
      map['status_code'] = Variable<String>(statusCode.value);
    }
    if (createdAtMicros.present) {
      map['created_at_micros'] = Variable<int>(createdAtMicros.value);
    }
    if (updatedAtMicros.present) {
      map['updated_at_micros'] = Variable<int>(updatedAtMicros.value);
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
    return (StringBuffer('PlanMilestonesCompanion(')
          ..write('id: $id, ')
          ..write('planId: $planId, ')
          ..write('name: $name, ')
          ..write('targetDate: $targetDate, ')
          ..write('notes: $notes, ')
          ..write('statusCode: $statusCode, ')
          ..write('createdAtMicros: $createdAtMicros, ')
          ..write('updatedAtMicros: $updatedAtMicros, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlanMilestoneEventsTable extends PlanMilestoneEvents
    with TableInfo<$PlanMilestoneEventsTable, PlanMilestoneEventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlanMilestoneEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _milestoneIdMeta = const VerificationMeta(
    'milestoneId',
  );
  @override
  late final GeneratedColumn<String> milestoneId = GeneratedColumn<String>(
    'milestone_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES plan_milestones (id) ON DELETE CASCADE',
    ),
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
  List<GeneratedColumn> get $columns => [
    id,
    milestoneId,
    sequence,
    typeCode,
    occurredAtMicros,
    payloadJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plan_milestone_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlanMilestoneEventRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('milestone_id')) {
      context.handle(
        _milestoneIdMeta,
        milestoneId.isAcceptableOrUnknown(
          data['milestone_id']!,
          _milestoneIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_milestoneIdMeta);
    }
    if (data.containsKey('sequence')) {
      context.handle(
        _sequenceMeta,
        sequence.isAcceptableOrUnknown(data['sequence']!, _sequenceMeta),
      );
    } else if (isInserting) {
      context.missing(_sequenceMeta);
    }
    if (data.containsKey('type_code')) {
      context.handle(
        _typeCodeMeta,
        typeCode.isAcceptableOrUnknown(data['type_code']!, _typeCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeCodeMeta);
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {milestoneId, sequence},
  ];
  @override
  PlanMilestoneEventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlanMilestoneEventRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      milestoneId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}milestone_id'],
      )!,
      sequence: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sequence'],
      )!,
      typeCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type_code'],
      )!,
      occurredAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}occurred_at_micros'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
    );
  }

  @override
  $PlanMilestoneEventsTable createAlias(String alias) {
    return $PlanMilestoneEventsTable(attachedDatabase, alias);
  }
}

class PlanMilestoneEventRow extends DataClass
    implements Insertable<PlanMilestoneEventRow> {
  final String id;
  final String milestoneId;
  final int sequence;
  final String typeCode;
  final int occurredAtMicros;
  final String payloadJson;
  const PlanMilestoneEventRow({
    required this.id,
    required this.milestoneId,
    required this.sequence,
    required this.typeCode,
    required this.occurredAtMicros,
    required this.payloadJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['milestone_id'] = Variable<String>(milestoneId);
    map['sequence'] = Variable<int>(sequence);
    map['type_code'] = Variable<String>(typeCode);
    map['occurred_at_micros'] = Variable<int>(occurredAtMicros);
    map['payload_json'] = Variable<String>(payloadJson);
    return map;
  }

  PlanMilestoneEventsCompanion toCompanion(bool nullToAbsent) {
    return PlanMilestoneEventsCompanion(
      id: Value(id),
      milestoneId: Value(milestoneId),
      sequence: Value(sequence),
      typeCode: Value(typeCode),
      occurredAtMicros: Value(occurredAtMicros),
      payloadJson: Value(payloadJson),
    );
  }

  factory PlanMilestoneEventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlanMilestoneEventRow(
      id: serializer.fromJson<String>(json['id']),
      milestoneId: serializer.fromJson<String>(json['milestoneId']),
      sequence: serializer.fromJson<int>(json['sequence']),
      typeCode: serializer.fromJson<String>(json['typeCode']),
      occurredAtMicros: serializer.fromJson<int>(json['occurredAtMicros']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'milestoneId': serializer.toJson<String>(milestoneId),
      'sequence': serializer.toJson<int>(sequence),
      'typeCode': serializer.toJson<String>(typeCode),
      'occurredAtMicros': serializer.toJson<int>(occurredAtMicros),
      'payloadJson': serializer.toJson<String>(payloadJson),
    };
  }

  PlanMilestoneEventRow copyWith({
    String? id,
    String? milestoneId,
    int? sequence,
    String? typeCode,
    int? occurredAtMicros,
    String? payloadJson,
  }) => PlanMilestoneEventRow(
    id: id ?? this.id,
    milestoneId: milestoneId ?? this.milestoneId,
    sequence: sequence ?? this.sequence,
    typeCode: typeCode ?? this.typeCode,
    occurredAtMicros: occurredAtMicros ?? this.occurredAtMicros,
    payloadJson: payloadJson ?? this.payloadJson,
  );
  PlanMilestoneEventRow copyWithCompanion(PlanMilestoneEventsCompanion data) {
    return PlanMilestoneEventRow(
      id: data.id.present ? data.id.value : this.id,
      milestoneId: data.milestoneId.present
          ? data.milestoneId.value
          : this.milestoneId,
      sequence: data.sequence.present ? data.sequence.value : this.sequence,
      typeCode: data.typeCode.present ? data.typeCode.value : this.typeCode,
      occurredAtMicros: data.occurredAtMicros.present
          ? data.occurredAtMicros.value
          : this.occurredAtMicros,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlanMilestoneEventRow(')
          ..write('id: $id, ')
          ..write('milestoneId: $milestoneId, ')
          ..write('sequence: $sequence, ')
          ..write('typeCode: $typeCode, ')
          ..write('occurredAtMicros: $occurredAtMicros, ')
          ..write('payloadJson: $payloadJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    milestoneId,
    sequence,
    typeCode,
    occurredAtMicros,
    payloadJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlanMilestoneEventRow &&
          other.id == this.id &&
          other.milestoneId == this.milestoneId &&
          other.sequence == this.sequence &&
          other.typeCode == this.typeCode &&
          other.occurredAtMicros == this.occurredAtMicros &&
          other.payloadJson == this.payloadJson);
}

class PlanMilestoneEventsCompanion
    extends UpdateCompanion<PlanMilestoneEventRow> {
  final Value<String> id;
  final Value<String> milestoneId;
  final Value<int> sequence;
  final Value<String> typeCode;
  final Value<int> occurredAtMicros;
  final Value<String> payloadJson;
  final Value<int> rowid;
  const PlanMilestoneEventsCompanion({
    this.id = const Value.absent(),
    this.milestoneId = const Value.absent(),
    this.sequence = const Value.absent(),
    this.typeCode = const Value.absent(),
    this.occurredAtMicros = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlanMilestoneEventsCompanion.insert({
    required String id,
    required String milestoneId,
    required int sequence,
    required String typeCode,
    required int occurredAtMicros,
    required String payloadJson,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       milestoneId = Value(milestoneId),
       sequence = Value(sequence),
       typeCode = Value(typeCode),
       occurredAtMicros = Value(occurredAtMicros),
       payloadJson = Value(payloadJson);
  static Insertable<PlanMilestoneEventRow> custom({
    Expression<String>? id,
    Expression<String>? milestoneId,
    Expression<int>? sequence,
    Expression<String>? typeCode,
    Expression<int>? occurredAtMicros,
    Expression<String>? payloadJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (milestoneId != null) 'milestone_id': milestoneId,
      if (sequence != null) 'sequence': sequence,
      if (typeCode != null) 'type_code': typeCode,
      if (occurredAtMicros != null) 'occurred_at_micros': occurredAtMicros,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlanMilestoneEventsCompanion copyWith({
    Value<String>? id,
    Value<String>? milestoneId,
    Value<int>? sequence,
    Value<String>? typeCode,
    Value<int>? occurredAtMicros,
    Value<String>? payloadJson,
    Value<int>? rowid,
  }) {
    return PlanMilestoneEventsCompanion(
      id: id ?? this.id,
      milestoneId: milestoneId ?? this.milestoneId,
      sequence: sequence ?? this.sequence,
      typeCode: typeCode ?? this.typeCode,
      occurredAtMicros: occurredAtMicros ?? this.occurredAtMicros,
      payloadJson: payloadJson ?? this.payloadJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (milestoneId.present) {
      map['milestone_id'] = Variable<String>(milestoneId.value);
    }
    if (sequence.present) {
      map['sequence'] = Variable<int>(sequence.value);
    }
    if (typeCode.present) {
      map['type_code'] = Variable<String>(typeCode.value);
    }
    if (occurredAtMicros.present) {
      map['occurred_at_micros'] = Variable<int>(occurredAtMicros.value);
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
    return (StringBuffer('PlanMilestoneEventsCompanion(')
          ..write('id: $id, ')
          ..write('milestoneId: $milestoneId, ')
          ..write('sequence: $sequence, ')
          ..write('typeCode: $typeCode, ')
          ..write('occurredAtMicros: $occurredAtMicros, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlanStepsTable extends PlanSteps
    with TableInfo<$PlanStepsTable, PlanStepRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlanStepsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _planIdMeta = const VerificationMeta('planId');
  @override
  late final GeneratedColumn<String> planId = GeneratedColumn<String>(
    'plan_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES moment_plans (id) ON DELETE CASCADE',
    ),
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
  static const VerificationMeta _isRequiredMeta = const VerificationMeta(
    'isRequired',
  );
  @override
  late final GeneratedColumn<bool> isRequired = GeneratedColumn<bool>(
    'is_required',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_required" IN (0, 1))',
    ),
  );
  static const VerificationMeta _statusCodeMeta = const VerificationMeta(
    'statusCode',
  );
  @override
  late final GeneratedColumn<String> statusCode = GeneratedColumn<String>(
    'status_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _requiredSkipApprovedMeta =
      const VerificationMeta('requiredSkipApproved');
  @override
  late final GeneratedColumn<bool> requiredSkipApproved = GeneratedColumn<bool>(
    'required_skip_approved',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("required_skip_approved" IN (0, 1))',
    ),
  );
  static const VerificationMeta _relativeOffsetMinutesMeta =
      const VerificationMeta('relativeOffsetMinutes');
  @override
  late final GeneratedColumn<int> relativeOffsetMinutes = GeneratedColumn<int>(
    'relative_offset_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _recordedActionIdMeta = const VerificationMeta(
    'recordedActionId',
  );
  @override
  late final GeneratedColumn<String> recordedActionId = GeneratedColumn<String>(
    'recorded_action_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES recorded_actions (id) ON DELETE SET NULL',
    ),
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
  List<GeneratedColumn> get $columns => [
    id,
    planId,
    title,
    sequence,
    isRequired,
    statusCode,
    requiredSkipApproved,
    relativeOffsetMinutes,
    recordedActionId,
    payloadJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plan_steps';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlanStepRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('plan_id')) {
      context.handle(
        _planIdMeta,
        planId.isAcceptableOrUnknown(data['plan_id']!, _planIdMeta),
      );
    } else if (isInserting) {
      context.missing(_planIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('sequence')) {
      context.handle(
        _sequenceMeta,
        sequence.isAcceptableOrUnknown(data['sequence']!, _sequenceMeta),
      );
    } else if (isInserting) {
      context.missing(_sequenceMeta);
    }
    if (data.containsKey('is_required')) {
      context.handle(
        _isRequiredMeta,
        isRequired.isAcceptableOrUnknown(data['is_required']!, _isRequiredMeta),
      );
    } else if (isInserting) {
      context.missing(_isRequiredMeta);
    }
    if (data.containsKey('status_code')) {
      context.handle(
        _statusCodeMeta,
        statusCode.isAcceptableOrUnknown(data['status_code']!, _statusCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_statusCodeMeta);
    }
    if (data.containsKey('required_skip_approved')) {
      context.handle(
        _requiredSkipApprovedMeta,
        requiredSkipApproved.isAcceptableOrUnknown(
          data['required_skip_approved']!,
          _requiredSkipApprovedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_requiredSkipApprovedMeta);
    }
    if (data.containsKey('relative_offset_minutes')) {
      context.handle(
        _relativeOffsetMinutesMeta,
        relativeOffsetMinutes.isAcceptableOrUnknown(
          data['relative_offset_minutes']!,
          _relativeOffsetMinutesMeta,
        ),
      );
    }
    if (data.containsKey('recorded_action_id')) {
      context.handle(
        _recordedActionIdMeta,
        recordedActionId.isAcceptableOrUnknown(
          data['recorded_action_id']!,
          _recordedActionIdMeta,
        ),
      );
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {planId, sequence},
  ];
  @override
  PlanStepRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlanStepRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      planId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      sequence: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sequence'],
      )!,
      isRequired: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_required'],
      )!,
      statusCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status_code'],
      )!,
      requiredSkipApproved: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}required_skip_approved'],
      )!,
      relativeOffsetMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}relative_offset_minutes'],
      ),
      recordedActionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recorded_action_id'],
      ),
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
    );
  }

  @override
  $PlanStepsTable createAlias(String alias) {
    return $PlanStepsTable(attachedDatabase, alias);
  }
}

class PlanStepRow extends DataClass implements Insertable<PlanStepRow> {
  final String id;
  final String planId;
  final String title;
  final int sequence;
  final bool isRequired;
  final String statusCode;
  final bool requiredSkipApproved;
  final int? relativeOffsetMinutes;
  final String? recordedActionId;
  final String payloadJson;
  const PlanStepRow({
    required this.id,
    required this.planId,
    required this.title,
    required this.sequence,
    required this.isRequired,
    required this.statusCode,
    required this.requiredSkipApproved,
    this.relativeOffsetMinutes,
    this.recordedActionId,
    required this.payloadJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['plan_id'] = Variable<String>(planId);
    map['title'] = Variable<String>(title);
    map['sequence'] = Variable<int>(sequence);
    map['is_required'] = Variable<bool>(isRequired);
    map['status_code'] = Variable<String>(statusCode);
    map['required_skip_approved'] = Variable<bool>(requiredSkipApproved);
    if (!nullToAbsent || relativeOffsetMinutes != null) {
      map['relative_offset_minutes'] = Variable<int>(relativeOffsetMinutes);
    }
    if (!nullToAbsent || recordedActionId != null) {
      map['recorded_action_id'] = Variable<String>(recordedActionId);
    }
    map['payload_json'] = Variable<String>(payloadJson);
    return map;
  }

  PlanStepsCompanion toCompanion(bool nullToAbsent) {
    return PlanStepsCompanion(
      id: Value(id),
      planId: Value(planId),
      title: Value(title),
      sequence: Value(sequence),
      isRequired: Value(isRequired),
      statusCode: Value(statusCode),
      requiredSkipApproved: Value(requiredSkipApproved),
      relativeOffsetMinutes: relativeOffsetMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(relativeOffsetMinutes),
      recordedActionId: recordedActionId == null && nullToAbsent
          ? const Value.absent()
          : Value(recordedActionId),
      payloadJson: Value(payloadJson),
    );
  }

  factory PlanStepRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlanStepRow(
      id: serializer.fromJson<String>(json['id']),
      planId: serializer.fromJson<String>(json['planId']),
      title: serializer.fromJson<String>(json['title']),
      sequence: serializer.fromJson<int>(json['sequence']),
      isRequired: serializer.fromJson<bool>(json['isRequired']),
      statusCode: serializer.fromJson<String>(json['statusCode']),
      requiredSkipApproved: serializer.fromJson<bool>(
        json['requiredSkipApproved'],
      ),
      relativeOffsetMinutes: serializer.fromJson<int?>(
        json['relativeOffsetMinutes'],
      ),
      recordedActionId: serializer.fromJson<String?>(json['recordedActionId']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'planId': serializer.toJson<String>(planId),
      'title': serializer.toJson<String>(title),
      'sequence': serializer.toJson<int>(sequence),
      'isRequired': serializer.toJson<bool>(isRequired),
      'statusCode': serializer.toJson<String>(statusCode),
      'requiredSkipApproved': serializer.toJson<bool>(requiredSkipApproved),
      'relativeOffsetMinutes': serializer.toJson<int?>(relativeOffsetMinutes),
      'recordedActionId': serializer.toJson<String?>(recordedActionId),
      'payloadJson': serializer.toJson<String>(payloadJson),
    };
  }

  PlanStepRow copyWith({
    String? id,
    String? planId,
    String? title,
    int? sequence,
    bool? isRequired,
    String? statusCode,
    bool? requiredSkipApproved,
    Value<int?> relativeOffsetMinutes = const Value.absent(),
    Value<String?> recordedActionId = const Value.absent(),
    String? payloadJson,
  }) => PlanStepRow(
    id: id ?? this.id,
    planId: planId ?? this.planId,
    title: title ?? this.title,
    sequence: sequence ?? this.sequence,
    isRequired: isRequired ?? this.isRequired,
    statusCode: statusCode ?? this.statusCode,
    requiredSkipApproved: requiredSkipApproved ?? this.requiredSkipApproved,
    relativeOffsetMinutes: relativeOffsetMinutes.present
        ? relativeOffsetMinutes.value
        : this.relativeOffsetMinutes,
    recordedActionId: recordedActionId.present
        ? recordedActionId.value
        : this.recordedActionId,
    payloadJson: payloadJson ?? this.payloadJson,
  );
  PlanStepRow copyWithCompanion(PlanStepsCompanion data) {
    return PlanStepRow(
      id: data.id.present ? data.id.value : this.id,
      planId: data.planId.present ? data.planId.value : this.planId,
      title: data.title.present ? data.title.value : this.title,
      sequence: data.sequence.present ? data.sequence.value : this.sequence,
      isRequired: data.isRequired.present
          ? data.isRequired.value
          : this.isRequired,
      statusCode: data.statusCode.present
          ? data.statusCode.value
          : this.statusCode,
      requiredSkipApproved: data.requiredSkipApproved.present
          ? data.requiredSkipApproved.value
          : this.requiredSkipApproved,
      relativeOffsetMinutes: data.relativeOffsetMinutes.present
          ? data.relativeOffsetMinutes.value
          : this.relativeOffsetMinutes,
      recordedActionId: data.recordedActionId.present
          ? data.recordedActionId.value
          : this.recordedActionId,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlanStepRow(')
          ..write('id: $id, ')
          ..write('planId: $planId, ')
          ..write('title: $title, ')
          ..write('sequence: $sequence, ')
          ..write('isRequired: $isRequired, ')
          ..write('statusCode: $statusCode, ')
          ..write('requiredSkipApproved: $requiredSkipApproved, ')
          ..write('relativeOffsetMinutes: $relativeOffsetMinutes, ')
          ..write('recordedActionId: $recordedActionId, ')
          ..write('payloadJson: $payloadJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    planId,
    title,
    sequence,
    isRequired,
    statusCode,
    requiredSkipApproved,
    relativeOffsetMinutes,
    recordedActionId,
    payloadJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlanStepRow &&
          other.id == this.id &&
          other.planId == this.planId &&
          other.title == this.title &&
          other.sequence == this.sequence &&
          other.isRequired == this.isRequired &&
          other.statusCode == this.statusCode &&
          other.requiredSkipApproved == this.requiredSkipApproved &&
          other.relativeOffsetMinutes == this.relativeOffsetMinutes &&
          other.recordedActionId == this.recordedActionId &&
          other.payloadJson == this.payloadJson);
}

class PlanStepsCompanion extends UpdateCompanion<PlanStepRow> {
  final Value<String> id;
  final Value<String> planId;
  final Value<String> title;
  final Value<int> sequence;
  final Value<bool> isRequired;
  final Value<String> statusCode;
  final Value<bool> requiredSkipApproved;
  final Value<int?> relativeOffsetMinutes;
  final Value<String?> recordedActionId;
  final Value<String> payloadJson;
  final Value<int> rowid;
  const PlanStepsCompanion({
    this.id = const Value.absent(),
    this.planId = const Value.absent(),
    this.title = const Value.absent(),
    this.sequence = const Value.absent(),
    this.isRequired = const Value.absent(),
    this.statusCode = const Value.absent(),
    this.requiredSkipApproved = const Value.absent(),
    this.relativeOffsetMinutes = const Value.absent(),
    this.recordedActionId = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlanStepsCompanion.insert({
    required String id,
    required String planId,
    required String title,
    required int sequence,
    required bool isRequired,
    required String statusCode,
    required bool requiredSkipApproved,
    this.relativeOffsetMinutes = const Value.absent(),
    this.recordedActionId = const Value.absent(),
    required String payloadJson,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       planId = Value(planId),
       title = Value(title),
       sequence = Value(sequence),
       isRequired = Value(isRequired),
       statusCode = Value(statusCode),
       requiredSkipApproved = Value(requiredSkipApproved),
       payloadJson = Value(payloadJson);
  static Insertable<PlanStepRow> custom({
    Expression<String>? id,
    Expression<String>? planId,
    Expression<String>? title,
    Expression<int>? sequence,
    Expression<bool>? isRequired,
    Expression<String>? statusCode,
    Expression<bool>? requiredSkipApproved,
    Expression<int>? relativeOffsetMinutes,
    Expression<String>? recordedActionId,
    Expression<String>? payloadJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (planId != null) 'plan_id': planId,
      if (title != null) 'title': title,
      if (sequence != null) 'sequence': sequence,
      if (isRequired != null) 'is_required': isRequired,
      if (statusCode != null) 'status_code': statusCode,
      if (requiredSkipApproved != null)
        'required_skip_approved': requiredSkipApproved,
      if (relativeOffsetMinutes != null)
        'relative_offset_minutes': relativeOffsetMinutes,
      if (recordedActionId != null) 'recorded_action_id': recordedActionId,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlanStepsCompanion copyWith({
    Value<String>? id,
    Value<String>? planId,
    Value<String>? title,
    Value<int>? sequence,
    Value<bool>? isRequired,
    Value<String>? statusCode,
    Value<bool>? requiredSkipApproved,
    Value<int?>? relativeOffsetMinutes,
    Value<String?>? recordedActionId,
    Value<String>? payloadJson,
    Value<int>? rowid,
  }) {
    return PlanStepsCompanion(
      id: id ?? this.id,
      planId: planId ?? this.planId,
      title: title ?? this.title,
      sequence: sequence ?? this.sequence,
      isRequired: isRequired ?? this.isRequired,
      statusCode: statusCode ?? this.statusCode,
      requiredSkipApproved: requiredSkipApproved ?? this.requiredSkipApproved,
      relativeOffsetMinutes:
          relativeOffsetMinutes ?? this.relativeOffsetMinutes,
      recordedActionId: recordedActionId ?? this.recordedActionId,
      payloadJson: payloadJson ?? this.payloadJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (planId.present) {
      map['plan_id'] = Variable<String>(planId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (sequence.present) {
      map['sequence'] = Variable<int>(sequence.value);
    }
    if (isRequired.present) {
      map['is_required'] = Variable<bool>(isRequired.value);
    }
    if (statusCode.present) {
      map['status_code'] = Variable<String>(statusCode.value);
    }
    if (requiredSkipApproved.present) {
      map['required_skip_approved'] = Variable<bool>(
        requiredSkipApproved.value,
      );
    }
    if (relativeOffsetMinutes.present) {
      map['relative_offset_minutes'] = Variable<int>(
        relativeOffsetMinutes.value,
      );
    }
    if (recordedActionId.present) {
      map['recorded_action_id'] = Variable<String>(recordedActionId.value);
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
    return (StringBuffer('PlanStepsCompanion(')
          ..write('id: $id, ')
          ..write('planId: $planId, ')
          ..write('title: $title, ')
          ..write('sequence: $sequence, ')
          ..write('isRequired: $isRequired, ')
          ..write('statusCode: $statusCode, ')
          ..write('requiredSkipApproved: $requiredSkipApproved, ')
          ..write('relativeOffsetMinutes: $relativeOffsetMinutes, ')
          ..write('recordedActionId: $recordedActionId, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlanMilestoneTaskAssociationsTable extends PlanMilestoneTaskAssociations
    with
        TableInfo<
          $PlanMilestoneTaskAssociationsTable,
          PlanMilestoneTaskAssociationRow
        > {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlanMilestoneTaskAssociationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _planIdMeta = const VerificationMeta('planId');
  @override
  late final GeneratedColumn<String> planId = GeneratedColumn<String>(
    'plan_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES moment_plans (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _milestoneIdMeta = const VerificationMeta(
    'milestoneId',
  );
  @override
  late final GeneratedColumn<String> milestoneId = GeneratedColumn<String>(
    'milestone_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES plan_milestones (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _stepIdMeta = const VerificationMeta('stepId');
  @override
  late final GeneratedColumn<String> stepId = GeneratedColumn<String>(
    'step_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES plan_steps (id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [planId, milestoneId, stepId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plan_milestone_task_links';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlanMilestoneTaskAssociationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('plan_id')) {
      context.handle(
        _planIdMeta,
        planId.isAcceptableOrUnknown(data['plan_id']!, _planIdMeta),
      );
    } else if (isInserting) {
      context.missing(_planIdMeta);
    }
    if (data.containsKey('milestone_id')) {
      context.handle(
        _milestoneIdMeta,
        milestoneId.isAcceptableOrUnknown(
          data['milestone_id']!,
          _milestoneIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_milestoneIdMeta);
    }
    if (data.containsKey('step_id')) {
      context.handle(
        _stepIdMeta,
        stepId.isAcceptableOrUnknown(data['step_id']!, _stepIdMeta),
      );
    } else if (isInserting) {
      context.missing(_stepIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {planId, milestoneId, stepId};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {milestoneId, stepId},
  ];
  @override
  PlanMilestoneTaskAssociationRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlanMilestoneTaskAssociationRow(
      planId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_id'],
      )!,
      milestoneId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}milestone_id'],
      )!,
      stepId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}step_id'],
      )!,
    );
  }

  @override
  $PlanMilestoneTaskAssociationsTable createAlias(String alias) {
    return $PlanMilestoneTaskAssociationsTable(attachedDatabase, alias);
  }
}

class PlanMilestoneTaskAssociationRow extends DataClass
    implements Insertable<PlanMilestoneTaskAssociationRow> {
  final String planId;
  final String milestoneId;
  final String stepId;
  const PlanMilestoneTaskAssociationRow({
    required this.planId,
    required this.milestoneId,
    required this.stepId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['plan_id'] = Variable<String>(planId);
    map['milestone_id'] = Variable<String>(milestoneId);
    map['step_id'] = Variable<String>(stepId);
    return map;
  }

  PlanMilestoneTaskAssociationsCompanion toCompanion(bool nullToAbsent) {
    return PlanMilestoneTaskAssociationsCompanion(
      planId: Value(planId),
      milestoneId: Value(milestoneId),
      stepId: Value(stepId),
    );
  }

  factory PlanMilestoneTaskAssociationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlanMilestoneTaskAssociationRow(
      planId: serializer.fromJson<String>(json['planId']),
      milestoneId: serializer.fromJson<String>(json['milestoneId']),
      stepId: serializer.fromJson<String>(json['stepId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'planId': serializer.toJson<String>(planId),
      'milestoneId': serializer.toJson<String>(milestoneId),
      'stepId': serializer.toJson<String>(stepId),
    };
  }

  PlanMilestoneTaskAssociationRow copyWith({
    String? planId,
    String? milestoneId,
    String? stepId,
  }) => PlanMilestoneTaskAssociationRow(
    planId: planId ?? this.planId,
    milestoneId: milestoneId ?? this.milestoneId,
    stepId: stepId ?? this.stepId,
  );
  PlanMilestoneTaskAssociationRow copyWithCompanion(
    PlanMilestoneTaskAssociationsCompanion data,
  ) {
    return PlanMilestoneTaskAssociationRow(
      planId: data.planId.present ? data.planId.value : this.planId,
      milestoneId: data.milestoneId.present
          ? data.milestoneId.value
          : this.milestoneId,
      stepId: data.stepId.present ? data.stepId.value : this.stepId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlanMilestoneTaskAssociationRow(')
          ..write('planId: $planId, ')
          ..write('milestoneId: $milestoneId, ')
          ..write('stepId: $stepId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(planId, milestoneId, stepId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlanMilestoneTaskAssociationRow &&
          other.planId == this.planId &&
          other.milestoneId == this.milestoneId &&
          other.stepId == this.stepId);
}

class PlanMilestoneTaskAssociationsCompanion
    extends UpdateCompanion<PlanMilestoneTaskAssociationRow> {
  final Value<String> planId;
  final Value<String> milestoneId;
  final Value<String> stepId;
  final Value<int> rowid;
  const PlanMilestoneTaskAssociationsCompanion({
    this.planId = const Value.absent(),
    this.milestoneId = const Value.absent(),
    this.stepId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlanMilestoneTaskAssociationsCompanion.insert({
    required String planId,
    required String milestoneId,
    required String stepId,
    this.rowid = const Value.absent(),
  }) : planId = Value(planId),
       milestoneId = Value(milestoneId),
       stepId = Value(stepId);
  static Insertable<PlanMilestoneTaskAssociationRow> custom({
    Expression<String>? planId,
    Expression<String>? milestoneId,
    Expression<String>? stepId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (planId != null) 'plan_id': planId,
      if (milestoneId != null) 'milestone_id': milestoneId,
      if (stepId != null) 'step_id': stepId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlanMilestoneTaskAssociationsCompanion copyWith({
    Value<String>? planId,
    Value<String>? milestoneId,
    Value<String>? stepId,
    Value<int>? rowid,
  }) {
    return PlanMilestoneTaskAssociationsCompanion(
      planId: planId ?? this.planId,
      milestoneId: milestoneId ?? this.milestoneId,
      stepId: stepId ?? this.stepId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (planId.present) {
      map['plan_id'] = Variable<String>(planId.value);
    }
    if (milestoneId.present) {
      map['milestone_id'] = Variable<String>(milestoneId.value);
    }
    if (stepId.present) {
      map['step_id'] = Variable<String>(stepId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlanMilestoneTaskAssociationsCompanion(')
          ..write('planId: $planId, ')
          ..write('milestoneId: $milestoneId, ')
          ..write('stepId: $stepId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlanStepDependenciesTable extends PlanStepDependencies
    with TableInfo<$PlanStepDependenciesTable, PlanStepDependencyRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlanStepDependenciesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _planIdMeta = const VerificationMeta('planId');
  @override
  late final GeneratedColumn<String> planId = GeneratedColumn<String>(
    'plan_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES moment_plans (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _prerequisiteStepIdMeta =
      const VerificationMeta('prerequisiteStepId');
  @override
  late final GeneratedColumn<String> prerequisiteStepId =
      GeneratedColumn<String>(
        'prerequisite_step_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES plan_steps (id) ON DELETE CASCADE',
        ),
      );
  static const VerificationMeta _dependentStepIdMeta = const VerificationMeta(
    'dependentStepId',
  );
  @override
  late final GeneratedColumn<String> dependentStepId = GeneratedColumn<String>(
    'dependent_step_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES plan_steps (id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    planId,
    prerequisiteStepId,
    dependentStepId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plan_step_dependencies';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlanStepDependencyRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('plan_id')) {
      context.handle(
        _planIdMeta,
        planId.isAcceptableOrUnknown(data['plan_id']!, _planIdMeta),
      );
    } else if (isInserting) {
      context.missing(_planIdMeta);
    }
    if (data.containsKey('prerequisite_step_id')) {
      context.handle(
        _prerequisiteStepIdMeta,
        prerequisiteStepId.isAcceptableOrUnknown(
          data['prerequisite_step_id']!,
          _prerequisiteStepIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_prerequisiteStepIdMeta);
    }
    if (data.containsKey('dependent_step_id')) {
      context.handle(
        _dependentStepIdMeta,
        dependentStepId.isAcceptableOrUnknown(
          data['dependent_step_id']!,
          _dependentStepIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dependentStepIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {
    planId,
    prerequisiteStepId,
    dependentStepId,
  };
  @override
  PlanStepDependencyRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlanStepDependencyRow(
      planId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_id'],
      )!,
      prerequisiteStepId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prerequisite_step_id'],
      )!,
      dependentStepId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dependent_step_id'],
      )!,
    );
  }

  @override
  $PlanStepDependenciesTable createAlias(String alias) {
    return $PlanStepDependenciesTable(attachedDatabase, alias);
  }
}

class PlanStepDependencyRow extends DataClass
    implements Insertable<PlanStepDependencyRow> {
  final String planId;
  final String prerequisiteStepId;
  final String dependentStepId;
  const PlanStepDependencyRow({
    required this.planId,
    required this.prerequisiteStepId,
    required this.dependentStepId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['plan_id'] = Variable<String>(planId);
    map['prerequisite_step_id'] = Variable<String>(prerequisiteStepId);
    map['dependent_step_id'] = Variable<String>(dependentStepId);
    return map;
  }

  PlanStepDependenciesCompanion toCompanion(bool nullToAbsent) {
    return PlanStepDependenciesCompanion(
      planId: Value(planId),
      prerequisiteStepId: Value(prerequisiteStepId),
      dependentStepId: Value(dependentStepId),
    );
  }

  factory PlanStepDependencyRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlanStepDependencyRow(
      planId: serializer.fromJson<String>(json['planId']),
      prerequisiteStepId: serializer.fromJson<String>(
        json['prerequisiteStepId'],
      ),
      dependentStepId: serializer.fromJson<String>(json['dependentStepId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'planId': serializer.toJson<String>(planId),
      'prerequisiteStepId': serializer.toJson<String>(prerequisiteStepId),
      'dependentStepId': serializer.toJson<String>(dependentStepId),
    };
  }

  PlanStepDependencyRow copyWith({
    String? planId,
    String? prerequisiteStepId,
    String? dependentStepId,
  }) => PlanStepDependencyRow(
    planId: planId ?? this.planId,
    prerequisiteStepId: prerequisiteStepId ?? this.prerequisiteStepId,
    dependentStepId: dependentStepId ?? this.dependentStepId,
  );
  PlanStepDependencyRow copyWithCompanion(PlanStepDependenciesCompanion data) {
    return PlanStepDependencyRow(
      planId: data.planId.present ? data.planId.value : this.planId,
      prerequisiteStepId: data.prerequisiteStepId.present
          ? data.prerequisiteStepId.value
          : this.prerequisiteStepId,
      dependentStepId: data.dependentStepId.present
          ? data.dependentStepId.value
          : this.dependentStepId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlanStepDependencyRow(')
          ..write('planId: $planId, ')
          ..write('prerequisiteStepId: $prerequisiteStepId, ')
          ..write('dependentStepId: $dependentStepId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(planId, prerequisiteStepId, dependentStepId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlanStepDependencyRow &&
          other.planId == this.planId &&
          other.prerequisiteStepId == this.prerequisiteStepId &&
          other.dependentStepId == this.dependentStepId);
}

class PlanStepDependenciesCompanion
    extends UpdateCompanion<PlanStepDependencyRow> {
  final Value<String> planId;
  final Value<String> prerequisiteStepId;
  final Value<String> dependentStepId;
  final Value<int> rowid;
  const PlanStepDependenciesCompanion({
    this.planId = const Value.absent(),
    this.prerequisiteStepId = const Value.absent(),
    this.dependentStepId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlanStepDependenciesCompanion.insert({
    required String planId,
    required String prerequisiteStepId,
    required String dependentStepId,
    this.rowid = const Value.absent(),
  }) : planId = Value(planId),
       prerequisiteStepId = Value(prerequisiteStepId),
       dependentStepId = Value(dependentStepId);
  static Insertable<PlanStepDependencyRow> custom({
    Expression<String>? planId,
    Expression<String>? prerequisiteStepId,
    Expression<String>? dependentStepId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (planId != null) 'plan_id': planId,
      if (prerequisiteStepId != null)
        'prerequisite_step_id': prerequisiteStepId,
      if (dependentStepId != null) 'dependent_step_id': dependentStepId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlanStepDependenciesCompanion copyWith({
    Value<String>? planId,
    Value<String>? prerequisiteStepId,
    Value<String>? dependentStepId,
    Value<int>? rowid,
  }) {
    return PlanStepDependenciesCompanion(
      planId: planId ?? this.planId,
      prerequisiteStepId: prerequisiteStepId ?? this.prerequisiteStepId,
      dependentStepId: dependentStepId ?? this.dependentStepId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (planId.present) {
      map['plan_id'] = Variable<String>(planId.value);
    }
    if (prerequisiteStepId.present) {
      map['prerequisite_step_id'] = Variable<String>(prerequisiteStepId.value);
    }
    if (dependentStepId.present) {
      map['dependent_step_id'] = Variable<String>(dependentStepId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlanStepDependenciesCompanion(')
          ..write('planId: $planId, ')
          ..write('prerequisiteStepId: $prerequisiteStepId, ')
          ..write('dependentStepId: $dependentStepId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlanStepScheduleRevisionsTable extends PlanStepScheduleRevisions
    with
        TableInfo<
          $PlanStepScheduleRevisionsTable,
          PlanStepScheduleRevisionRow
        > {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlanStepScheduleRevisionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _planIdMeta = const VerificationMeta('planId');
  @override
  late final GeneratedColumn<String> planId = GeneratedColumn<String>(
    'plan_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES moment_plans (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _stepIdMeta = const VerificationMeta('stepId');
  @override
  late final GeneratedColumn<String> stepId = GeneratedColumn<String>(
    'step_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES plan_steps (id) ON DELETE CASCADE',
    ),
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
  List<GeneratedColumn> get $columns => [
    id,
    planId,
    stepId,
    sequence,
    payloadJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plan_step_schedule_revisions';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlanStepScheduleRevisionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('plan_id')) {
      context.handle(
        _planIdMeta,
        planId.isAcceptableOrUnknown(data['plan_id']!, _planIdMeta),
      );
    } else if (isInserting) {
      context.missing(_planIdMeta);
    }
    if (data.containsKey('step_id')) {
      context.handle(
        _stepIdMeta,
        stepId.isAcceptableOrUnknown(data['step_id']!, _stepIdMeta),
      );
    } else if (isInserting) {
      context.missing(_stepIdMeta);
    }
    if (data.containsKey('sequence')) {
      context.handle(
        _sequenceMeta,
        sequence.isAcceptableOrUnknown(data['sequence']!, _sequenceMeta),
      );
    } else if (isInserting) {
      context.missing(_sequenceMeta);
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {stepId, sequence},
  ];
  @override
  PlanStepScheduleRevisionRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlanStepScheduleRevisionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      planId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_id'],
      )!,
      stepId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}step_id'],
      )!,
      sequence: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sequence'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
    );
  }

  @override
  $PlanStepScheduleRevisionsTable createAlias(String alias) {
    return $PlanStepScheduleRevisionsTable(attachedDatabase, alias);
  }
}

class PlanStepScheduleRevisionRow extends DataClass
    implements Insertable<PlanStepScheduleRevisionRow> {
  final String id;
  final String planId;
  final String stepId;
  final int sequence;
  final String payloadJson;
  const PlanStepScheduleRevisionRow({
    required this.id,
    required this.planId,
    required this.stepId,
    required this.sequence,
    required this.payloadJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['plan_id'] = Variable<String>(planId);
    map['step_id'] = Variable<String>(stepId);
    map['sequence'] = Variable<int>(sequence);
    map['payload_json'] = Variable<String>(payloadJson);
    return map;
  }

  PlanStepScheduleRevisionsCompanion toCompanion(bool nullToAbsent) {
    return PlanStepScheduleRevisionsCompanion(
      id: Value(id),
      planId: Value(planId),
      stepId: Value(stepId),
      sequence: Value(sequence),
      payloadJson: Value(payloadJson),
    );
  }

  factory PlanStepScheduleRevisionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlanStepScheduleRevisionRow(
      id: serializer.fromJson<String>(json['id']),
      planId: serializer.fromJson<String>(json['planId']),
      stepId: serializer.fromJson<String>(json['stepId']),
      sequence: serializer.fromJson<int>(json['sequence']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'planId': serializer.toJson<String>(planId),
      'stepId': serializer.toJson<String>(stepId),
      'sequence': serializer.toJson<int>(sequence),
      'payloadJson': serializer.toJson<String>(payloadJson),
    };
  }

  PlanStepScheduleRevisionRow copyWith({
    String? id,
    String? planId,
    String? stepId,
    int? sequence,
    String? payloadJson,
  }) => PlanStepScheduleRevisionRow(
    id: id ?? this.id,
    planId: planId ?? this.planId,
    stepId: stepId ?? this.stepId,
    sequence: sequence ?? this.sequence,
    payloadJson: payloadJson ?? this.payloadJson,
  );
  PlanStepScheduleRevisionRow copyWithCompanion(
    PlanStepScheduleRevisionsCompanion data,
  ) {
    return PlanStepScheduleRevisionRow(
      id: data.id.present ? data.id.value : this.id,
      planId: data.planId.present ? data.planId.value : this.planId,
      stepId: data.stepId.present ? data.stepId.value : this.stepId,
      sequence: data.sequence.present ? data.sequence.value : this.sequence,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlanStepScheduleRevisionRow(')
          ..write('id: $id, ')
          ..write('planId: $planId, ')
          ..write('stepId: $stepId, ')
          ..write('sequence: $sequence, ')
          ..write('payloadJson: $payloadJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, planId, stepId, sequence, payloadJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlanStepScheduleRevisionRow &&
          other.id == this.id &&
          other.planId == this.planId &&
          other.stepId == this.stepId &&
          other.sequence == this.sequence &&
          other.payloadJson == this.payloadJson);
}

class PlanStepScheduleRevisionsCompanion
    extends UpdateCompanion<PlanStepScheduleRevisionRow> {
  final Value<String> id;
  final Value<String> planId;
  final Value<String> stepId;
  final Value<int> sequence;
  final Value<String> payloadJson;
  final Value<int> rowid;
  const PlanStepScheduleRevisionsCompanion({
    this.id = const Value.absent(),
    this.planId = const Value.absent(),
    this.stepId = const Value.absent(),
    this.sequence = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlanStepScheduleRevisionsCompanion.insert({
    required String id,
    required String planId,
    required String stepId,
    required int sequence,
    required String payloadJson,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       planId = Value(planId),
       stepId = Value(stepId),
       sequence = Value(sequence),
       payloadJson = Value(payloadJson);
  static Insertable<PlanStepScheduleRevisionRow> custom({
    Expression<String>? id,
    Expression<String>? planId,
    Expression<String>? stepId,
    Expression<int>? sequence,
    Expression<String>? payloadJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (planId != null) 'plan_id': planId,
      if (stepId != null) 'step_id': stepId,
      if (sequence != null) 'sequence': sequence,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlanStepScheduleRevisionsCompanion copyWith({
    Value<String>? id,
    Value<String>? planId,
    Value<String>? stepId,
    Value<int>? sequence,
    Value<String>? payloadJson,
    Value<int>? rowid,
  }) {
    return PlanStepScheduleRevisionsCompanion(
      id: id ?? this.id,
      planId: planId ?? this.planId,
      stepId: stepId ?? this.stepId,
      sequence: sequence ?? this.sequence,
      payloadJson: payloadJson ?? this.payloadJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (planId.present) {
      map['plan_id'] = Variable<String>(planId.value);
    }
    if (stepId.present) {
      map['step_id'] = Variable<String>(stepId.value);
    }
    if (sequence.present) {
      map['sequence'] = Variable<int>(sequence.value);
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
    return (StringBuffer('PlanStepScheduleRevisionsCompanion(')
          ..write('id: $id, ')
          ..write('planId: $planId, ')
          ..write('stepId: $stepId, ')
          ..write('sequence: $sequence, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReminderDefinitionsTable extends ReminderDefinitions
    with TableInfo<$ReminderDefinitionsTable, ReminderDefinitionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReminderDefinitionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _strategyCodeMeta = const VerificationMeta(
    'strategyCode',
  );
  @override
  late final GeneratedColumn<String> strategyCode = GeneratedColumn<String>(
    'strategy_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recurrenceCodeMeta = const VerificationMeta(
    'recurrenceCode',
  );
  @override
  late final GeneratedColumn<String> recurrenceCode = GeneratedColumn<String>(
    'recurrence_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recurrenceAnchorDateMeta =
      const VerificationMeta('recurrenceAnchorDate');
  @override
  late final GeneratedColumn<String> recurrenceAnchorDate =
      GeneratedColumn<String>(
        'recurrence_anchor_date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
  );
  static const VerificationMeta _occasionIdMeta = const VerificationMeta(
    'occasionId',
  );
  @override
  late final GeneratedColumn<String> occasionId = GeneratedColumn<String>(
    'occasion_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES occasions (id) ON DELETE RESTRICT',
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
  List<GeneratedColumn> get $columns => [
    id,
    title,
    strategyCode,
    recurrenceCode,
    recurrenceAnchorDate,
    enabled,
    occasionId,
    createdAtMicros,
    modifiedAtMicros,
    payloadJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reminder_definitions';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReminderDefinitionRow> instance, {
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
    if (data.containsKey('strategy_code')) {
      context.handle(
        _strategyCodeMeta,
        strategyCode.isAcceptableOrUnknown(
          data['strategy_code']!,
          _strategyCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_strategyCodeMeta);
    }
    if (data.containsKey('recurrence_code')) {
      context.handle(
        _recurrenceCodeMeta,
        recurrenceCode.isAcceptableOrUnknown(
          data['recurrence_code']!,
          _recurrenceCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recurrenceCodeMeta);
    }
    if (data.containsKey('recurrence_anchor_date')) {
      context.handle(
        _recurrenceAnchorDateMeta,
        recurrenceAnchorDate.isAcceptableOrUnknown(
          data['recurrence_anchor_date']!,
          _recurrenceAnchorDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recurrenceAnchorDateMeta);
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    } else if (isInserting) {
      context.missing(_enabledMeta);
    }
    if (data.containsKey('occasion_id')) {
      context.handle(
        _occasionIdMeta,
        occasionId.isAcceptableOrUnknown(data['occasion_id']!, _occasionIdMeta),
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReminderDefinitionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReminderDefinitionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      strategyCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}strategy_code'],
      )!,
      recurrenceCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recurrence_code'],
      )!,
      recurrenceAnchorDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recurrence_anchor_date'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      occasionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occasion_id'],
      ),
      createdAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_micros'],
      )!,
      modifiedAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}modified_at_micros'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
    );
  }

  @override
  $ReminderDefinitionsTable createAlias(String alias) {
    return $ReminderDefinitionsTable(attachedDatabase, alias);
  }
}

class ReminderDefinitionRow extends DataClass
    implements Insertable<ReminderDefinitionRow> {
  final String id;
  final String title;
  final String strategyCode;
  final String recurrenceCode;
  final String recurrenceAnchorDate;
  final bool enabled;
  final String? occasionId;
  final int createdAtMicros;
  final int modifiedAtMicros;
  final String payloadJson;
  const ReminderDefinitionRow({
    required this.id,
    required this.title,
    required this.strategyCode,
    required this.recurrenceCode,
    required this.recurrenceAnchorDate,
    required this.enabled,
    this.occasionId,
    required this.createdAtMicros,
    required this.modifiedAtMicros,
    required this.payloadJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['strategy_code'] = Variable<String>(strategyCode);
    map['recurrence_code'] = Variable<String>(recurrenceCode);
    map['recurrence_anchor_date'] = Variable<String>(recurrenceAnchorDate);
    map['enabled'] = Variable<bool>(enabled);
    if (!nullToAbsent || occasionId != null) {
      map['occasion_id'] = Variable<String>(occasionId);
    }
    map['created_at_micros'] = Variable<int>(createdAtMicros);
    map['modified_at_micros'] = Variable<int>(modifiedAtMicros);
    map['payload_json'] = Variable<String>(payloadJson);
    return map;
  }

  ReminderDefinitionsCompanion toCompanion(bool nullToAbsent) {
    return ReminderDefinitionsCompanion(
      id: Value(id),
      title: Value(title),
      strategyCode: Value(strategyCode),
      recurrenceCode: Value(recurrenceCode),
      recurrenceAnchorDate: Value(recurrenceAnchorDate),
      enabled: Value(enabled),
      occasionId: occasionId == null && nullToAbsent
          ? const Value.absent()
          : Value(occasionId),
      createdAtMicros: Value(createdAtMicros),
      modifiedAtMicros: Value(modifiedAtMicros),
      payloadJson: Value(payloadJson),
    );
  }

  factory ReminderDefinitionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReminderDefinitionRow(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      strategyCode: serializer.fromJson<String>(json['strategyCode']),
      recurrenceCode: serializer.fromJson<String>(json['recurrenceCode']),
      recurrenceAnchorDate: serializer.fromJson<String>(
        json['recurrenceAnchorDate'],
      ),
      enabled: serializer.fromJson<bool>(json['enabled']),
      occasionId: serializer.fromJson<String?>(json['occasionId']),
      createdAtMicros: serializer.fromJson<int>(json['createdAtMicros']),
      modifiedAtMicros: serializer.fromJson<int>(json['modifiedAtMicros']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'strategyCode': serializer.toJson<String>(strategyCode),
      'recurrenceCode': serializer.toJson<String>(recurrenceCode),
      'recurrenceAnchorDate': serializer.toJson<String>(recurrenceAnchorDate),
      'enabled': serializer.toJson<bool>(enabled),
      'occasionId': serializer.toJson<String?>(occasionId),
      'createdAtMicros': serializer.toJson<int>(createdAtMicros),
      'modifiedAtMicros': serializer.toJson<int>(modifiedAtMicros),
      'payloadJson': serializer.toJson<String>(payloadJson),
    };
  }

  ReminderDefinitionRow copyWith({
    String? id,
    String? title,
    String? strategyCode,
    String? recurrenceCode,
    String? recurrenceAnchorDate,
    bool? enabled,
    Value<String?> occasionId = const Value.absent(),
    int? createdAtMicros,
    int? modifiedAtMicros,
    String? payloadJson,
  }) => ReminderDefinitionRow(
    id: id ?? this.id,
    title: title ?? this.title,
    strategyCode: strategyCode ?? this.strategyCode,
    recurrenceCode: recurrenceCode ?? this.recurrenceCode,
    recurrenceAnchorDate: recurrenceAnchorDate ?? this.recurrenceAnchorDate,
    enabled: enabled ?? this.enabled,
    occasionId: occasionId.present ? occasionId.value : this.occasionId,
    createdAtMicros: createdAtMicros ?? this.createdAtMicros,
    modifiedAtMicros: modifiedAtMicros ?? this.modifiedAtMicros,
    payloadJson: payloadJson ?? this.payloadJson,
  );
  ReminderDefinitionRow copyWithCompanion(ReminderDefinitionsCompanion data) {
    return ReminderDefinitionRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      strategyCode: data.strategyCode.present
          ? data.strategyCode.value
          : this.strategyCode,
      recurrenceCode: data.recurrenceCode.present
          ? data.recurrenceCode.value
          : this.recurrenceCode,
      recurrenceAnchorDate: data.recurrenceAnchorDate.present
          ? data.recurrenceAnchorDate.value
          : this.recurrenceAnchorDate,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      occasionId: data.occasionId.present
          ? data.occasionId.value
          : this.occasionId,
      createdAtMicros: data.createdAtMicros.present
          ? data.createdAtMicros.value
          : this.createdAtMicros,
      modifiedAtMicros: data.modifiedAtMicros.present
          ? data.modifiedAtMicros.value
          : this.modifiedAtMicros,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReminderDefinitionRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('strategyCode: $strategyCode, ')
          ..write('recurrenceCode: $recurrenceCode, ')
          ..write('recurrenceAnchorDate: $recurrenceAnchorDate, ')
          ..write('enabled: $enabled, ')
          ..write('occasionId: $occasionId, ')
          ..write('createdAtMicros: $createdAtMicros, ')
          ..write('modifiedAtMicros: $modifiedAtMicros, ')
          ..write('payloadJson: $payloadJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    strategyCode,
    recurrenceCode,
    recurrenceAnchorDate,
    enabled,
    occasionId,
    createdAtMicros,
    modifiedAtMicros,
    payloadJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReminderDefinitionRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.strategyCode == this.strategyCode &&
          other.recurrenceCode == this.recurrenceCode &&
          other.recurrenceAnchorDate == this.recurrenceAnchorDate &&
          other.enabled == this.enabled &&
          other.occasionId == this.occasionId &&
          other.createdAtMicros == this.createdAtMicros &&
          other.modifiedAtMicros == this.modifiedAtMicros &&
          other.payloadJson == this.payloadJson);
}

class ReminderDefinitionsCompanion
    extends UpdateCompanion<ReminderDefinitionRow> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> strategyCode;
  final Value<String> recurrenceCode;
  final Value<String> recurrenceAnchorDate;
  final Value<bool> enabled;
  final Value<String?> occasionId;
  final Value<int> createdAtMicros;
  final Value<int> modifiedAtMicros;
  final Value<String> payloadJson;
  final Value<int> rowid;
  const ReminderDefinitionsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.strategyCode = const Value.absent(),
    this.recurrenceCode = const Value.absent(),
    this.recurrenceAnchorDate = const Value.absent(),
    this.enabled = const Value.absent(),
    this.occasionId = const Value.absent(),
    this.createdAtMicros = const Value.absent(),
    this.modifiedAtMicros = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReminderDefinitionsCompanion.insert({
    required String id,
    required String title,
    required String strategyCode,
    required String recurrenceCode,
    required String recurrenceAnchorDate,
    required bool enabled,
    this.occasionId = const Value.absent(),
    required int createdAtMicros,
    required int modifiedAtMicros,
    required String payloadJson,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       strategyCode = Value(strategyCode),
       recurrenceCode = Value(recurrenceCode),
       recurrenceAnchorDate = Value(recurrenceAnchorDate),
       enabled = Value(enabled),
       createdAtMicros = Value(createdAtMicros),
       modifiedAtMicros = Value(modifiedAtMicros),
       payloadJson = Value(payloadJson);
  static Insertable<ReminderDefinitionRow> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? strategyCode,
    Expression<String>? recurrenceCode,
    Expression<String>? recurrenceAnchorDate,
    Expression<bool>? enabled,
    Expression<String>? occasionId,
    Expression<int>? createdAtMicros,
    Expression<int>? modifiedAtMicros,
    Expression<String>? payloadJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (strategyCode != null) 'strategy_code': strategyCode,
      if (recurrenceCode != null) 'recurrence_code': recurrenceCode,
      if (recurrenceAnchorDate != null)
        'recurrence_anchor_date': recurrenceAnchorDate,
      if (enabled != null) 'enabled': enabled,
      if (occasionId != null) 'occasion_id': occasionId,
      if (createdAtMicros != null) 'created_at_micros': createdAtMicros,
      if (modifiedAtMicros != null) 'modified_at_micros': modifiedAtMicros,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReminderDefinitionsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? strategyCode,
    Value<String>? recurrenceCode,
    Value<String>? recurrenceAnchorDate,
    Value<bool>? enabled,
    Value<String?>? occasionId,
    Value<int>? createdAtMicros,
    Value<int>? modifiedAtMicros,
    Value<String>? payloadJson,
    Value<int>? rowid,
  }) {
    return ReminderDefinitionsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      strategyCode: strategyCode ?? this.strategyCode,
      recurrenceCode: recurrenceCode ?? this.recurrenceCode,
      recurrenceAnchorDate: recurrenceAnchorDate ?? this.recurrenceAnchorDate,
      enabled: enabled ?? this.enabled,
      occasionId: occasionId ?? this.occasionId,
      createdAtMicros: createdAtMicros ?? this.createdAtMicros,
      modifiedAtMicros: modifiedAtMicros ?? this.modifiedAtMicros,
      payloadJson: payloadJson ?? this.payloadJson,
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
    if (strategyCode.present) {
      map['strategy_code'] = Variable<String>(strategyCode.value);
    }
    if (recurrenceCode.present) {
      map['recurrence_code'] = Variable<String>(recurrenceCode.value);
    }
    if (recurrenceAnchorDate.present) {
      map['recurrence_anchor_date'] = Variable<String>(
        recurrenceAnchorDate.value,
      );
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (occasionId.present) {
      map['occasion_id'] = Variable<String>(occasionId.value);
    }
    if (createdAtMicros.present) {
      map['created_at_micros'] = Variable<int>(createdAtMicros.value);
    }
    if (modifiedAtMicros.present) {
      map['modified_at_micros'] = Variable<int>(modifiedAtMicros.value);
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
    return (StringBuffer('ReminderDefinitionsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('strategyCode: $strategyCode, ')
          ..write('recurrenceCode: $recurrenceCode, ')
          ..write('recurrenceAnchorDate: $recurrenceAnchorDate, ')
          ..write('enabled: $enabled, ')
          ..write('occasionId: $occasionId, ')
          ..write('createdAtMicros: $createdAtMicros, ')
          ..write('modifiedAtMicros: $modifiedAtMicros, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReminderOccurrencesTable extends ReminderOccurrences
    with TableInfo<$ReminderOccurrencesTable, ReminderOccurrenceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReminderOccurrencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reminderIdMeta = const VerificationMeta(
    'reminderId',
  );
  @override
  late final GeneratedColumn<String> reminderId = GeneratedColumn<String>(
    'reminder_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES reminder_definitions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _recurrenceDateMeta = const VerificationMeta(
    'recurrenceDate',
  );
  @override
  late final GeneratedColumn<String> recurrenceDate = GeneratedColumn<String>(
    'recurrence_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stageIdMeta = const VerificationMeta(
    'stageId',
  );
  @override
  late final GeneratedColumn<String> stageId = GeneratedColumn<String>(
    'stage_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notificationIdMeta = const VerificationMeta(
    'notificationId',
  );
  @override
  late final GeneratedColumn<int> notificationId = GeneratedColumn<int>(
    'notification_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deliveryStateCodeMeta = const VerificationMeta(
    'deliveryStateCode',
  );
  @override
  late final GeneratedColumn<String> deliveryStateCode =
      GeneratedColumn<String>(
        'delivery_state_code',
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    reminderId,
    recurrenceDate,
    stageId,
    notificationId,
    deliveryStateCode,
    payloadJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reminder_occurrences';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReminderOccurrenceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('reminder_id')) {
      context.handle(
        _reminderIdMeta,
        reminderId.isAcceptableOrUnknown(data['reminder_id']!, _reminderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_reminderIdMeta);
    }
    if (data.containsKey('recurrence_date')) {
      context.handle(
        _recurrenceDateMeta,
        recurrenceDate.isAcceptableOrUnknown(
          data['recurrence_date']!,
          _recurrenceDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recurrenceDateMeta);
    }
    if (data.containsKey('stage_id')) {
      context.handle(
        _stageIdMeta,
        stageId.isAcceptableOrUnknown(data['stage_id']!, _stageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_stageIdMeta);
    }
    if (data.containsKey('notification_id')) {
      context.handle(
        _notificationIdMeta,
        notificationId.isAcceptableOrUnknown(
          data['notification_id']!,
          _notificationIdMeta,
        ),
      );
    }
    if (data.containsKey('delivery_state_code')) {
      context.handle(
        _deliveryStateCodeMeta,
        deliveryStateCode.isAcceptableOrUnknown(
          data['delivery_state_code']!,
          _deliveryStateCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_deliveryStateCodeMeta);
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {reminderId, recurrenceDate, stageId},
    {notificationId},
  ];
  @override
  ReminderOccurrenceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReminderOccurrenceRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      reminderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reminder_id'],
      )!,
      recurrenceDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recurrence_date'],
      )!,
      stageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stage_id'],
      )!,
      notificationId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}notification_id'],
      ),
      deliveryStateCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}delivery_state_code'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
    );
  }

  @override
  $ReminderOccurrencesTable createAlias(String alias) {
    return $ReminderOccurrencesTable(attachedDatabase, alias);
  }
}

class ReminderOccurrenceRow extends DataClass
    implements Insertable<ReminderOccurrenceRow> {
  final String id;
  final String reminderId;
  final String recurrenceDate;
  final String stageId;
  final int? notificationId;
  final String deliveryStateCode;
  final String payloadJson;
  const ReminderOccurrenceRow({
    required this.id,
    required this.reminderId,
    required this.recurrenceDate,
    required this.stageId,
    this.notificationId,
    required this.deliveryStateCode,
    required this.payloadJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['reminder_id'] = Variable<String>(reminderId);
    map['recurrence_date'] = Variable<String>(recurrenceDate);
    map['stage_id'] = Variable<String>(stageId);
    if (!nullToAbsent || notificationId != null) {
      map['notification_id'] = Variable<int>(notificationId);
    }
    map['delivery_state_code'] = Variable<String>(deliveryStateCode);
    map['payload_json'] = Variable<String>(payloadJson);
    return map;
  }

  ReminderOccurrencesCompanion toCompanion(bool nullToAbsent) {
    return ReminderOccurrencesCompanion(
      id: Value(id),
      reminderId: Value(reminderId),
      recurrenceDate: Value(recurrenceDate),
      stageId: Value(stageId),
      notificationId: notificationId == null && nullToAbsent
          ? const Value.absent()
          : Value(notificationId),
      deliveryStateCode: Value(deliveryStateCode),
      payloadJson: Value(payloadJson),
    );
  }

  factory ReminderOccurrenceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReminderOccurrenceRow(
      id: serializer.fromJson<String>(json['id']),
      reminderId: serializer.fromJson<String>(json['reminderId']),
      recurrenceDate: serializer.fromJson<String>(json['recurrenceDate']),
      stageId: serializer.fromJson<String>(json['stageId']),
      notificationId: serializer.fromJson<int?>(json['notificationId']),
      deliveryStateCode: serializer.fromJson<String>(json['deliveryStateCode']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'reminderId': serializer.toJson<String>(reminderId),
      'recurrenceDate': serializer.toJson<String>(recurrenceDate),
      'stageId': serializer.toJson<String>(stageId),
      'notificationId': serializer.toJson<int?>(notificationId),
      'deliveryStateCode': serializer.toJson<String>(deliveryStateCode),
      'payloadJson': serializer.toJson<String>(payloadJson),
    };
  }

  ReminderOccurrenceRow copyWith({
    String? id,
    String? reminderId,
    String? recurrenceDate,
    String? stageId,
    Value<int?> notificationId = const Value.absent(),
    String? deliveryStateCode,
    String? payloadJson,
  }) => ReminderOccurrenceRow(
    id: id ?? this.id,
    reminderId: reminderId ?? this.reminderId,
    recurrenceDate: recurrenceDate ?? this.recurrenceDate,
    stageId: stageId ?? this.stageId,
    notificationId: notificationId.present
        ? notificationId.value
        : this.notificationId,
    deliveryStateCode: deliveryStateCode ?? this.deliveryStateCode,
    payloadJson: payloadJson ?? this.payloadJson,
  );
  ReminderOccurrenceRow copyWithCompanion(ReminderOccurrencesCompanion data) {
    return ReminderOccurrenceRow(
      id: data.id.present ? data.id.value : this.id,
      reminderId: data.reminderId.present
          ? data.reminderId.value
          : this.reminderId,
      recurrenceDate: data.recurrenceDate.present
          ? data.recurrenceDate.value
          : this.recurrenceDate,
      stageId: data.stageId.present ? data.stageId.value : this.stageId,
      notificationId: data.notificationId.present
          ? data.notificationId.value
          : this.notificationId,
      deliveryStateCode: data.deliveryStateCode.present
          ? data.deliveryStateCode.value
          : this.deliveryStateCode,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReminderOccurrenceRow(')
          ..write('id: $id, ')
          ..write('reminderId: $reminderId, ')
          ..write('recurrenceDate: $recurrenceDate, ')
          ..write('stageId: $stageId, ')
          ..write('notificationId: $notificationId, ')
          ..write('deliveryStateCode: $deliveryStateCode, ')
          ..write('payloadJson: $payloadJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    reminderId,
    recurrenceDate,
    stageId,
    notificationId,
    deliveryStateCode,
    payloadJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReminderOccurrenceRow &&
          other.id == this.id &&
          other.reminderId == this.reminderId &&
          other.recurrenceDate == this.recurrenceDate &&
          other.stageId == this.stageId &&
          other.notificationId == this.notificationId &&
          other.deliveryStateCode == this.deliveryStateCode &&
          other.payloadJson == this.payloadJson);
}

class ReminderOccurrencesCompanion
    extends UpdateCompanion<ReminderOccurrenceRow> {
  final Value<String> id;
  final Value<String> reminderId;
  final Value<String> recurrenceDate;
  final Value<String> stageId;
  final Value<int?> notificationId;
  final Value<String> deliveryStateCode;
  final Value<String> payloadJson;
  final Value<int> rowid;
  const ReminderOccurrencesCompanion({
    this.id = const Value.absent(),
    this.reminderId = const Value.absent(),
    this.recurrenceDate = const Value.absent(),
    this.stageId = const Value.absent(),
    this.notificationId = const Value.absent(),
    this.deliveryStateCode = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReminderOccurrencesCompanion.insert({
    required String id,
    required String reminderId,
    required String recurrenceDate,
    required String stageId,
    this.notificationId = const Value.absent(),
    required String deliveryStateCode,
    required String payloadJson,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       reminderId = Value(reminderId),
       recurrenceDate = Value(recurrenceDate),
       stageId = Value(stageId),
       deliveryStateCode = Value(deliveryStateCode),
       payloadJson = Value(payloadJson);
  static Insertable<ReminderOccurrenceRow> custom({
    Expression<String>? id,
    Expression<String>? reminderId,
    Expression<String>? recurrenceDate,
    Expression<String>? stageId,
    Expression<int>? notificationId,
    Expression<String>? deliveryStateCode,
    Expression<String>? payloadJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (reminderId != null) 'reminder_id': reminderId,
      if (recurrenceDate != null) 'recurrence_date': recurrenceDate,
      if (stageId != null) 'stage_id': stageId,
      if (notificationId != null) 'notification_id': notificationId,
      if (deliveryStateCode != null) 'delivery_state_code': deliveryStateCode,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReminderOccurrencesCompanion copyWith({
    Value<String>? id,
    Value<String>? reminderId,
    Value<String>? recurrenceDate,
    Value<String>? stageId,
    Value<int?>? notificationId,
    Value<String>? deliveryStateCode,
    Value<String>? payloadJson,
    Value<int>? rowid,
  }) {
    return ReminderOccurrencesCompanion(
      id: id ?? this.id,
      reminderId: reminderId ?? this.reminderId,
      recurrenceDate: recurrenceDate ?? this.recurrenceDate,
      stageId: stageId ?? this.stageId,
      notificationId: notificationId ?? this.notificationId,
      deliveryStateCode: deliveryStateCode ?? this.deliveryStateCode,
      payloadJson: payloadJson ?? this.payloadJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (reminderId.present) {
      map['reminder_id'] = Variable<String>(reminderId.value);
    }
    if (recurrenceDate.present) {
      map['recurrence_date'] = Variable<String>(recurrenceDate.value);
    }
    if (stageId.present) {
      map['stage_id'] = Variable<String>(stageId.value);
    }
    if (notificationId.present) {
      map['notification_id'] = Variable<int>(notificationId.value);
    }
    if (deliveryStateCode.present) {
      map['delivery_state_code'] = Variable<String>(deliveryStateCode.value);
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
    return (StringBuffer('ReminderOccurrencesCompanion(')
          ..write('id: $id, ')
          ..write('reminderId: $reminderId, ')
          ..write('recurrenceDate: $recurrenceDate, ')
          ..write('stageId: $stageId, ')
          ..write('notificationId: $notificationId, ')
          ..write('deliveryStateCode: $deliveryStateCode, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReminderOutcomeRevisionsTable extends ReminderOutcomeRevisions
    with TableInfo<$ReminderOutcomeRevisionsTable, ReminderOutcomeRevisionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReminderOutcomeRevisionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _occurrenceIdMeta = const VerificationMeta(
    'occurrenceId',
  );
  @override
  late final GeneratedColumn<String> occurrenceId = GeneratedColumn<String>(
    'occurrence_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES reminder_occurrences (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _outcomeCodeMeta = const VerificationMeta(
    'outcomeCode',
  );
  @override
  late final GeneratedColumn<String> outcomeCode = GeneratedColumn<String>(
    'outcome_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordedAtMicrosMeta = const VerificationMeta(
    'recordedAtMicros',
  );
  @override
  late final GeneratedColumn<int> recordedAtMicros = GeneratedColumn<int>(
    'recorded_at_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _correctsRevisionIdMeta =
      const VerificationMeta('correctsRevisionId');
  @override
  late final GeneratedColumn<String> correctsRevisionId =
      GeneratedColumn<String>(
        'corrects_revision_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES reminder_outcome_revisions (id) ON DELETE CASCADE',
        ),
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
  List<GeneratedColumn> get $columns => [
    id,
    occurrenceId,
    outcomeCode,
    recordedAtMicros,
    correctsRevisionId,
    payloadJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reminder_outcome_revisions';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReminderOutcomeRevisionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('occurrence_id')) {
      context.handle(
        _occurrenceIdMeta,
        occurrenceId.isAcceptableOrUnknown(
          data['occurrence_id']!,
          _occurrenceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_occurrenceIdMeta);
    }
    if (data.containsKey('outcome_code')) {
      context.handle(
        _outcomeCodeMeta,
        outcomeCode.isAcceptableOrUnknown(
          data['outcome_code']!,
          _outcomeCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_outcomeCodeMeta);
    }
    if (data.containsKey('recorded_at_micros')) {
      context.handle(
        _recordedAtMicrosMeta,
        recordedAtMicros.isAcceptableOrUnknown(
          data['recorded_at_micros']!,
          _recordedAtMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMicrosMeta);
    }
    if (data.containsKey('corrects_revision_id')) {
      context.handle(
        _correctsRevisionIdMeta,
        correctsRevisionId.isAcceptableOrUnknown(
          data['corrects_revision_id']!,
          _correctsRevisionIdMeta,
        ),
      );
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {correctsRevisionId},
  ];
  @override
  ReminderOutcomeRevisionRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReminderOutcomeRevisionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      occurrenceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occurrence_id'],
      )!,
      outcomeCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}outcome_code'],
      )!,
      recordedAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recorded_at_micros'],
      )!,
      correctsRevisionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}corrects_revision_id'],
      ),
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
    );
  }

  @override
  $ReminderOutcomeRevisionsTable createAlias(String alias) {
    return $ReminderOutcomeRevisionsTable(attachedDatabase, alias);
  }
}

class ReminderOutcomeRevisionRow extends DataClass
    implements Insertable<ReminderOutcomeRevisionRow> {
  final String id;
  final String occurrenceId;
  final String outcomeCode;
  final int recordedAtMicros;
  final String? correctsRevisionId;
  final String payloadJson;
  const ReminderOutcomeRevisionRow({
    required this.id,
    required this.occurrenceId,
    required this.outcomeCode,
    required this.recordedAtMicros,
    this.correctsRevisionId,
    required this.payloadJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['occurrence_id'] = Variable<String>(occurrenceId);
    map['outcome_code'] = Variable<String>(outcomeCode);
    map['recorded_at_micros'] = Variable<int>(recordedAtMicros);
    if (!nullToAbsent || correctsRevisionId != null) {
      map['corrects_revision_id'] = Variable<String>(correctsRevisionId);
    }
    map['payload_json'] = Variable<String>(payloadJson);
    return map;
  }

  ReminderOutcomeRevisionsCompanion toCompanion(bool nullToAbsent) {
    return ReminderOutcomeRevisionsCompanion(
      id: Value(id),
      occurrenceId: Value(occurrenceId),
      outcomeCode: Value(outcomeCode),
      recordedAtMicros: Value(recordedAtMicros),
      correctsRevisionId: correctsRevisionId == null && nullToAbsent
          ? const Value.absent()
          : Value(correctsRevisionId),
      payloadJson: Value(payloadJson),
    );
  }

  factory ReminderOutcomeRevisionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReminderOutcomeRevisionRow(
      id: serializer.fromJson<String>(json['id']),
      occurrenceId: serializer.fromJson<String>(json['occurrenceId']),
      outcomeCode: serializer.fromJson<String>(json['outcomeCode']),
      recordedAtMicros: serializer.fromJson<int>(json['recordedAtMicros']),
      correctsRevisionId: serializer.fromJson<String?>(
        json['correctsRevisionId'],
      ),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'occurrenceId': serializer.toJson<String>(occurrenceId),
      'outcomeCode': serializer.toJson<String>(outcomeCode),
      'recordedAtMicros': serializer.toJson<int>(recordedAtMicros),
      'correctsRevisionId': serializer.toJson<String?>(correctsRevisionId),
      'payloadJson': serializer.toJson<String>(payloadJson),
    };
  }

  ReminderOutcomeRevisionRow copyWith({
    String? id,
    String? occurrenceId,
    String? outcomeCode,
    int? recordedAtMicros,
    Value<String?> correctsRevisionId = const Value.absent(),
    String? payloadJson,
  }) => ReminderOutcomeRevisionRow(
    id: id ?? this.id,
    occurrenceId: occurrenceId ?? this.occurrenceId,
    outcomeCode: outcomeCode ?? this.outcomeCode,
    recordedAtMicros: recordedAtMicros ?? this.recordedAtMicros,
    correctsRevisionId: correctsRevisionId.present
        ? correctsRevisionId.value
        : this.correctsRevisionId,
    payloadJson: payloadJson ?? this.payloadJson,
  );
  ReminderOutcomeRevisionRow copyWithCompanion(
    ReminderOutcomeRevisionsCompanion data,
  ) {
    return ReminderOutcomeRevisionRow(
      id: data.id.present ? data.id.value : this.id,
      occurrenceId: data.occurrenceId.present
          ? data.occurrenceId.value
          : this.occurrenceId,
      outcomeCode: data.outcomeCode.present
          ? data.outcomeCode.value
          : this.outcomeCode,
      recordedAtMicros: data.recordedAtMicros.present
          ? data.recordedAtMicros.value
          : this.recordedAtMicros,
      correctsRevisionId: data.correctsRevisionId.present
          ? data.correctsRevisionId.value
          : this.correctsRevisionId,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReminderOutcomeRevisionRow(')
          ..write('id: $id, ')
          ..write('occurrenceId: $occurrenceId, ')
          ..write('outcomeCode: $outcomeCode, ')
          ..write('recordedAtMicros: $recordedAtMicros, ')
          ..write('correctsRevisionId: $correctsRevisionId, ')
          ..write('payloadJson: $payloadJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    occurrenceId,
    outcomeCode,
    recordedAtMicros,
    correctsRevisionId,
    payloadJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReminderOutcomeRevisionRow &&
          other.id == this.id &&
          other.occurrenceId == this.occurrenceId &&
          other.outcomeCode == this.outcomeCode &&
          other.recordedAtMicros == this.recordedAtMicros &&
          other.correctsRevisionId == this.correctsRevisionId &&
          other.payloadJson == this.payloadJson);
}

class ReminderOutcomeRevisionsCompanion
    extends UpdateCompanion<ReminderOutcomeRevisionRow> {
  final Value<String> id;
  final Value<String> occurrenceId;
  final Value<String> outcomeCode;
  final Value<int> recordedAtMicros;
  final Value<String?> correctsRevisionId;
  final Value<String> payloadJson;
  final Value<int> rowid;
  const ReminderOutcomeRevisionsCompanion({
    this.id = const Value.absent(),
    this.occurrenceId = const Value.absent(),
    this.outcomeCode = const Value.absent(),
    this.recordedAtMicros = const Value.absent(),
    this.correctsRevisionId = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReminderOutcomeRevisionsCompanion.insert({
    required String id,
    required String occurrenceId,
    required String outcomeCode,
    required int recordedAtMicros,
    this.correctsRevisionId = const Value.absent(),
    required String payloadJson,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       occurrenceId = Value(occurrenceId),
       outcomeCode = Value(outcomeCode),
       recordedAtMicros = Value(recordedAtMicros),
       payloadJson = Value(payloadJson);
  static Insertable<ReminderOutcomeRevisionRow> custom({
    Expression<String>? id,
    Expression<String>? occurrenceId,
    Expression<String>? outcomeCode,
    Expression<int>? recordedAtMicros,
    Expression<String>? correctsRevisionId,
    Expression<String>? payloadJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (occurrenceId != null) 'occurrence_id': occurrenceId,
      if (outcomeCode != null) 'outcome_code': outcomeCode,
      if (recordedAtMicros != null) 'recorded_at_micros': recordedAtMicros,
      if (correctsRevisionId != null)
        'corrects_revision_id': correctsRevisionId,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReminderOutcomeRevisionsCompanion copyWith({
    Value<String>? id,
    Value<String>? occurrenceId,
    Value<String>? outcomeCode,
    Value<int>? recordedAtMicros,
    Value<String?>? correctsRevisionId,
    Value<String>? payloadJson,
    Value<int>? rowid,
  }) {
    return ReminderOutcomeRevisionsCompanion(
      id: id ?? this.id,
      occurrenceId: occurrenceId ?? this.occurrenceId,
      outcomeCode: outcomeCode ?? this.outcomeCode,
      recordedAtMicros: recordedAtMicros ?? this.recordedAtMicros,
      correctsRevisionId: correctsRevisionId ?? this.correctsRevisionId,
      payloadJson: payloadJson ?? this.payloadJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (occurrenceId.present) {
      map['occurrence_id'] = Variable<String>(occurrenceId.value);
    }
    if (outcomeCode.present) {
      map['outcome_code'] = Variable<String>(outcomeCode.value);
    }
    if (recordedAtMicros.present) {
      map['recorded_at_micros'] = Variable<int>(recordedAtMicros.value);
    }
    if (correctsRevisionId.present) {
      map['corrects_revision_id'] = Variable<String>(correctsRevisionId.value);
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
    return (StringBuffer('ReminderOutcomeRevisionsCompanion(')
          ..write('id: $id, ')
          ..write('occurrenceId: $occurrenceId, ')
          ..write('outcomeCode: $outcomeCode, ')
          ..write('recordedAtMicros: $recordedAtMicros, ')
          ..write('correctsRevisionId: $correctsRevisionId, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CompletionIdempotencyTable extends CompletionIdempotency
    with TableInfo<$CompletionIdempotencyTable, CompletionIdempotencyRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CompletionIdempotencyTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idempotencyKeyMeta = const VerificationMeta(
    'idempotencyKey',
  );
  @override
  late final GeneratedColumn<String> idempotencyKey = GeneratedColumn<String>(
    'idempotency_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _operationKindMeta = const VerificationMeta(
    'operationKind',
  );
  @override
  late final GeneratedColumn<String> operationKind = GeneratedColumn<String>(
    'operation_kind',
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
  static const VerificationMeta _childIdMeta = const VerificationMeta(
    'childId',
  );
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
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
  );
  static const VerificationMeta _completedAtMicrosMeta = const VerificationMeta(
    'completedAtMicros',
  );
  @override
  late final GeneratedColumn<int> completedAtMicros = GeneratedColumn<int>(
    'completed_at_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionIdMeta = const VerificationMeta(
    'revisionId',
  );
  @override
  late final GeneratedColumn<String> revisionId = GeneratedColumn<String>(
    'revision_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    idempotencyKey,
    operationKind,
    aggregateId,
    childId,
    actionId,
    completedAtMicros,
    revisionId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'completion_idempotency';
  @override
  VerificationContext validateIntegrity(
    Insertable<CompletionIdempotencyRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('idempotency_key')) {
      context.handle(
        _idempotencyKeyMeta,
        idempotencyKey.isAcceptableOrUnknown(
          data['idempotency_key']!,
          _idempotencyKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_idempotencyKeyMeta);
    }
    if (data.containsKey('operation_kind')) {
      context.handle(
        _operationKindMeta,
        operationKind.isAcceptableOrUnknown(
          data['operation_kind']!,
          _operationKindMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_operationKindMeta);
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
    if (data.containsKey('child_id')) {
      context.handle(
        _childIdMeta,
        childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta),
      );
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('action_id')) {
      context.handle(
        _actionIdMeta,
        actionId.isAcceptableOrUnknown(data['action_id']!, _actionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_actionIdMeta);
    }
    if (data.containsKey('completed_at_micros')) {
      context.handle(
        _completedAtMicrosMeta,
        completedAtMicros.isAcceptableOrUnknown(
          data['completed_at_micros']!,
          _completedAtMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_completedAtMicrosMeta);
    }
    if (data.containsKey('revision_id')) {
      context.handle(
        _revisionIdMeta,
        revisionId.isAcceptableOrUnknown(data['revision_id']!, _revisionIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {idempotencyKey};
  @override
  CompletionIdempotencyRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CompletionIdempotencyRow(
      idempotencyKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}idempotency_key'],
      )!,
      operationKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_kind'],
      )!,
      aggregateId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}aggregate_id'],
      )!,
      childId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}child_id'],
      )!,
      actionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action_id'],
      )!,
      completedAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completed_at_micros'],
      )!,
      revisionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}revision_id'],
      ),
    );
  }

  @override
  $CompletionIdempotencyTable createAlias(String alias) {
    return $CompletionIdempotencyTable(attachedDatabase, alias);
  }
}

class CompletionIdempotencyRow extends DataClass
    implements Insertable<CompletionIdempotencyRow> {
  final String idempotencyKey;
  final String operationKind;
  final String aggregateId;
  final String childId;
  final String actionId;
  final int completedAtMicros;
  final String? revisionId;
  const CompletionIdempotencyRow({
    required this.idempotencyKey,
    required this.operationKind,
    required this.aggregateId,
    required this.childId,
    required this.actionId,
    required this.completedAtMicros,
    this.revisionId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['idempotency_key'] = Variable<String>(idempotencyKey);
    map['operation_kind'] = Variable<String>(operationKind);
    map['aggregate_id'] = Variable<String>(aggregateId);
    map['child_id'] = Variable<String>(childId);
    map['action_id'] = Variable<String>(actionId);
    map['completed_at_micros'] = Variable<int>(completedAtMicros);
    if (!nullToAbsent || revisionId != null) {
      map['revision_id'] = Variable<String>(revisionId);
    }
    return map;
  }

  CompletionIdempotencyCompanion toCompanion(bool nullToAbsent) {
    return CompletionIdempotencyCompanion(
      idempotencyKey: Value(idempotencyKey),
      operationKind: Value(operationKind),
      aggregateId: Value(aggregateId),
      childId: Value(childId),
      actionId: Value(actionId),
      completedAtMicros: Value(completedAtMicros),
      revisionId: revisionId == null && nullToAbsent
          ? const Value.absent()
          : Value(revisionId),
    );
  }

  factory CompletionIdempotencyRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CompletionIdempotencyRow(
      idempotencyKey: serializer.fromJson<String>(json['idempotencyKey']),
      operationKind: serializer.fromJson<String>(json['operationKind']),
      aggregateId: serializer.fromJson<String>(json['aggregateId']),
      childId: serializer.fromJson<String>(json['childId']),
      actionId: serializer.fromJson<String>(json['actionId']),
      completedAtMicros: serializer.fromJson<int>(json['completedAtMicros']),
      revisionId: serializer.fromJson<String?>(json['revisionId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'idempotencyKey': serializer.toJson<String>(idempotencyKey),
      'operationKind': serializer.toJson<String>(operationKind),
      'aggregateId': serializer.toJson<String>(aggregateId),
      'childId': serializer.toJson<String>(childId),
      'actionId': serializer.toJson<String>(actionId),
      'completedAtMicros': serializer.toJson<int>(completedAtMicros),
      'revisionId': serializer.toJson<String?>(revisionId),
    };
  }

  CompletionIdempotencyRow copyWith({
    String? idempotencyKey,
    String? operationKind,
    String? aggregateId,
    String? childId,
    String? actionId,
    int? completedAtMicros,
    Value<String?> revisionId = const Value.absent(),
  }) => CompletionIdempotencyRow(
    idempotencyKey: idempotencyKey ?? this.idempotencyKey,
    operationKind: operationKind ?? this.operationKind,
    aggregateId: aggregateId ?? this.aggregateId,
    childId: childId ?? this.childId,
    actionId: actionId ?? this.actionId,
    completedAtMicros: completedAtMicros ?? this.completedAtMicros,
    revisionId: revisionId.present ? revisionId.value : this.revisionId,
  );
  CompletionIdempotencyRow copyWithCompanion(
    CompletionIdempotencyCompanion data,
  ) {
    return CompletionIdempotencyRow(
      idempotencyKey: data.idempotencyKey.present
          ? data.idempotencyKey.value
          : this.idempotencyKey,
      operationKind: data.operationKind.present
          ? data.operationKind.value
          : this.operationKind,
      aggregateId: data.aggregateId.present
          ? data.aggregateId.value
          : this.aggregateId,
      childId: data.childId.present ? data.childId.value : this.childId,
      actionId: data.actionId.present ? data.actionId.value : this.actionId,
      completedAtMicros: data.completedAtMicros.present
          ? data.completedAtMicros.value
          : this.completedAtMicros,
      revisionId: data.revisionId.present
          ? data.revisionId.value
          : this.revisionId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CompletionIdempotencyRow(')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('operationKind: $operationKind, ')
          ..write('aggregateId: $aggregateId, ')
          ..write('childId: $childId, ')
          ..write('actionId: $actionId, ')
          ..write('completedAtMicros: $completedAtMicros, ')
          ..write('revisionId: $revisionId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    idempotencyKey,
    operationKind,
    aggregateId,
    childId,
    actionId,
    completedAtMicros,
    revisionId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CompletionIdempotencyRow &&
          other.idempotencyKey == this.idempotencyKey &&
          other.operationKind == this.operationKind &&
          other.aggregateId == this.aggregateId &&
          other.childId == this.childId &&
          other.actionId == this.actionId &&
          other.completedAtMicros == this.completedAtMicros &&
          other.revisionId == this.revisionId);
}

class CompletionIdempotencyCompanion
    extends UpdateCompanion<CompletionIdempotencyRow> {
  final Value<String> idempotencyKey;
  final Value<String> operationKind;
  final Value<String> aggregateId;
  final Value<String> childId;
  final Value<String> actionId;
  final Value<int> completedAtMicros;
  final Value<String?> revisionId;
  final Value<int> rowid;
  const CompletionIdempotencyCompanion({
    this.idempotencyKey = const Value.absent(),
    this.operationKind = const Value.absent(),
    this.aggregateId = const Value.absent(),
    this.childId = const Value.absent(),
    this.actionId = const Value.absent(),
    this.completedAtMicros = const Value.absent(),
    this.revisionId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CompletionIdempotencyCompanion.insert({
    required String idempotencyKey,
    required String operationKind,
    required String aggregateId,
    required String childId,
    required String actionId,
    required int completedAtMicros,
    this.revisionId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : idempotencyKey = Value(idempotencyKey),
       operationKind = Value(operationKind),
       aggregateId = Value(aggregateId),
       childId = Value(childId),
       actionId = Value(actionId),
       completedAtMicros = Value(completedAtMicros);
  static Insertable<CompletionIdempotencyRow> custom({
    Expression<String>? idempotencyKey,
    Expression<String>? operationKind,
    Expression<String>? aggregateId,
    Expression<String>? childId,
    Expression<String>? actionId,
    Expression<int>? completedAtMicros,
    Expression<String>? revisionId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (idempotencyKey != null) 'idempotency_key': idempotencyKey,
      if (operationKind != null) 'operation_kind': operationKind,
      if (aggregateId != null) 'aggregate_id': aggregateId,
      if (childId != null) 'child_id': childId,
      if (actionId != null) 'action_id': actionId,
      if (completedAtMicros != null) 'completed_at_micros': completedAtMicros,
      if (revisionId != null) 'revision_id': revisionId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CompletionIdempotencyCompanion copyWith({
    Value<String>? idempotencyKey,
    Value<String>? operationKind,
    Value<String>? aggregateId,
    Value<String>? childId,
    Value<String>? actionId,
    Value<int>? completedAtMicros,
    Value<String?>? revisionId,
    Value<int>? rowid,
  }) {
    return CompletionIdempotencyCompanion(
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      operationKind: operationKind ?? this.operationKind,
      aggregateId: aggregateId ?? this.aggregateId,
      childId: childId ?? this.childId,
      actionId: actionId ?? this.actionId,
      completedAtMicros: completedAtMicros ?? this.completedAtMicros,
      revisionId: revisionId ?? this.revisionId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (idempotencyKey.present) {
      map['idempotency_key'] = Variable<String>(idempotencyKey.value);
    }
    if (operationKind.present) {
      map['operation_kind'] = Variable<String>(operationKind.value);
    }
    if (aggregateId.present) {
      map['aggregate_id'] = Variable<String>(aggregateId.value);
    }
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (actionId.present) {
      map['action_id'] = Variable<String>(actionId.value);
    }
    if (completedAtMicros.present) {
      map['completed_at_micros'] = Variable<int>(completedAtMicros.value);
    }
    if (revisionId.present) {
      map['revision_id'] = Variable<String>(revisionId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CompletionIdempotencyCompanion(')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('operationKind: $operationKind, ')
          ..write('aggregateId: $aggregateId, ')
          ..write('childId: $childId, ')
          ..write('actionId: $actionId, ')
          ..write('completedAtMicros: $completedAtMicros, ')
          ..write('revisionId: $revisionId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AvailabilityRulesTable extends AvailabilityRules
    with TableInfo<$AvailabilityRulesTable, AvailabilityRuleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AvailabilityRulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subjectCodeMeta = const VerificationMeta(
    'subjectCode',
  );
  @override
  late final GeneratedColumn<String> subjectCode = GeneratedColumn<String>(
    'subject_code',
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
  static const VerificationMeta _effectiveFromMeta = const VerificationMeta(
    'effectiveFrom',
  );
  @override
  late final GeneratedColumn<String> effectiveFrom = GeneratedColumn<String>(
    'effective_from',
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
  List<GeneratedColumn> get $columns => [
    id,
    subjectCode,
    provenanceCode,
    effectiveFrom,
    expiresOn,
    payloadJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'availability_rules';
  @override
  VerificationContext validateIntegrity(
    Insertable<AvailabilityRuleRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('subject_code')) {
      context.handle(
        _subjectCodeMeta,
        subjectCode.isAcceptableOrUnknown(
          data['subject_code']!,
          _subjectCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_subjectCodeMeta);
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
    if (data.containsKey('effective_from')) {
      context.handle(
        _effectiveFromMeta,
        effectiveFrom.isAcceptableOrUnknown(
          data['effective_from']!,
          _effectiveFromMeta,
        ),
      );
    }
    if (data.containsKey('expires_on')) {
      context.handle(
        _expiresOnMeta,
        expiresOn.isAcceptableOrUnknown(data['expires_on']!, _expiresOnMeta),
      );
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AvailabilityRuleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AvailabilityRuleRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      subjectCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject_code'],
      )!,
      provenanceCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provenance_code'],
      )!,
      effectiveFrom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}effective_from'],
      ),
      expiresOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expires_on'],
      ),
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
    );
  }

  @override
  $AvailabilityRulesTable createAlias(String alias) {
    return $AvailabilityRulesTable(attachedDatabase, alias);
  }
}

class AvailabilityRuleRow extends DataClass
    implements Insertable<AvailabilityRuleRow> {
  final String id;
  final String subjectCode;
  final String provenanceCode;
  final String? effectiveFrom;
  final String? expiresOn;
  final String payloadJson;
  const AvailabilityRuleRow({
    required this.id,
    required this.subjectCode,
    required this.provenanceCode,
    this.effectiveFrom,
    this.expiresOn,
    required this.payloadJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['subject_code'] = Variable<String>(subjectCode);
    map['provenance_code'] = Variable<String>(provenanceCode);
    if (!nullToAbsent || effectiveFrom != null) {
      map['effective_from'] = Variable<String>(effectiveFrom);
    }
    if (!nullToAbsent || expiresOn != null) {
      map['expires_on'] = Variable<String>(expiresOn);
    }
    map['payload_json'] = Variable<String>(payloadJson);
    return map;
  }

  AvailabilityRulesCompanion toCompanion(bool nullToAbsent) {
    return AvailabilityRulesCompanion(
      id: Value(id),
      subjectCode: Value(subjectCode),
      provenanceCode: Value(provenanceCode),
      effectiveFrom: effectiveFrom == null && nullToAbsent
          ? const Value.absent()
          : Value(effectiveFrom),
      expiresOn: expiresOn == null && nullToAbsent
          ? const Value.absent()
          : Value(expiresOn),
      payloadJson: Value(payloadJson),
    );
  }

  factory AvailabilityRuleRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AvailabilityRuleRow(
      id: serializer.fromJson<String>(json['id']),
      subjectCode: serializer.fromJson<String>(json['subjectCode']),
      provenanceCode: serializer.fromJson<String>(json['provenanceCode']),
      effectiveFrom: serializer.fromJson<String?>(json['effectiveFrom']),
      expiresOn: serializer.fromJson<String?>(json['expiresOn']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'subjectCode': serializer.toJson<String>(subjectCode),
      'provenanceCode': serializer.toJson<String>(provenanceCode),
      'effectiveFrom': serializer.toJson<String?>(effectiveFrom),
      'expiresOn': serializer.toJson<String?>(expiresOn),
      'payloadJson': serializer.toJson<String>(payloadJson),
    };
  }

  AvailabilityRuleRow copyWith({
    String? id,
    String? subjectCode,
    String? provenanceCode,
    Value<String?> effectiveFrom = const Value.absent(),
    Value<String?> expiresOn = const Value.absent(),
    String? payloadJson,
  }) => AvailabilityRuleRow(
    id: id ?? this.id,
    subjectCode: subjectCode ?? this.subjectCode,
    provenanceCode: provenanceCode ?? this.provenanceCode,
    effectiveFrom: effectiveFrom.present
        ? effectiveFrom.value
        : this.effectiveFrom,
    expiresOn: expiresOn.present ? expiresOn.value : this.expiresOn,
    payloadJson: payloadJson ?? this.payloadJson,
  );
  AvailabilityRuleRow copyWithCompanion(AvailabilityRulesCompanion data) {
    return AvailabilityRuleRow(
      id: data.id.present ? data.id.value : this.id,
      subjectCode: data.subjectCode.present
          ? data.subjectCode.value
          : this.subjectCode,
      provenanceCode: data.provenanceCode.present
          ? data.provenanceCode.value
          : this.provenanceCode,
      effectiveFrom: data.effectiveFrom.present
          ? data.effectiveFrom.value
          : this.effectiveFrom,
      expiresOn: data.expiresOn.present ? data.expiresOn.value : this.expiresOn,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AvailabilityRuleRow(')
          ..write('id: $id, ')
          ..write('subjectCode: $subjectCode, ')
          ..write('provenanceCode: $provenanceCode, ')
          ..write('effectiveFrom: $effectiveFrom, ')
          ..write('expiresOn: $expiresOn, ')
          ..write('payloadJson: $payloadJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    subjectCode,
    provenanceCode,
    effectiveFrom,
    expiresOn,
    payloadJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AvailabilityRuleRow &&
          other.id == this.id &&
          other.subjectCode == this.subjectCode &&
          other.provenanceCode == this.provenanceCode &&
          other.effectiveFrom == this.effectiveFrom &&
          other.expiresOn == this.expiresOn &&
          other.payloadJson == this.payloadJson);
}

class AvailabilityRulesCompanion extends UpdateCompanion<AvailabilityRuleRow> {
  final Value<String> id;
  final Value<String> subjectCode;
  final Value<String> provenanceCode;
  final Value<String?> effectiveFrom;
  final Value<String?> expiresOn;
  final Value<String> payloadJson;
  final Value<int> rowid;
  const AvailabilityRulesCompanion({
    this.id = const Value.absent(),
    this.subjectCode = const Value.absent(),
    this.provenanceCode = const Value.absent(),
    this.effectiveFrom = const Value.absent(),
    this.expiresOn = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AvailabilityRulesCompanion.insert({
    required String id,
    required String subjectCode,
    required String provenanceCode,
    this.effectiveFrom = const Value.absent(),
    this.expiresOn = const Value.absent(),
    required String payloadJson,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       subjectCode = Value(subjectCode),
       provenanceCode = Value(provenanceCode),
       payloadJson = Value(payloadJson);
  static Insertable<AvailabilityRuleRow> custom({
    Expression<String>? id,
    Expression<String>? subjectCode,
    Expression<String>? provenanceCode,
    Expression<String>? effectiveFrom,
    Expression<String>? expiresOn,
    Expression<String>? payloadJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (subjectCode != null) 'subject_code': subjectCode,
      if (provenanceCode != null) 'provenance_code': provenanceCode,
      if (effectiveFrom != null) 'effective_from': effectiveFrom,
      if (expiresOn != null) 'expires_on': expiresOn,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AvailabilityRulesCompanion copyWith({
    Value<String>? id,
    Value<String>? subjectCode,
    Value<String>? provenanceCode,
    Value<String?>? effectiveFrom,
    Value<String?>? expiresOn,
    Value<String>? payloadJson,
    Value<int>? rowid,
  }) {
    return AvailabilityRulesCompanion(
      id: id ?? this.id,
      subjectCode: subjectCode ?? this.subjectCode,
      provenanceCode: provenanceCode ?? this.provenanceCode,
      effectiveFrom: effectiveFrom ?? this.effectiveFrom,
      expiresOn: expiresOn ?? this.expiresOn,
      payloadJson: payloadJson ?? this.payloadJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (subjectCode.present) {
      map['subject_code'] = Variable<String>(subjectCode.value);
    }
    if (provenanceCode.present) {
      map['provenance_code'] = Variable<String>(provenanceCode.value);
    }
    if (effectiveFrom.present) {
      map['effective_from'] = Variable<String>(effectiveFrom.value);
    }
    if (expiresOn.present) {
      map['expires_on'] = Variable<String>(expiresOn.value);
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
    return (StringBuffer('AvailabilityRulesCompanion(')
          ..write('id: $id, ')
          ..write('subjectCode: $subjectCode, ')
          ..write('provenanceCode: $provenanceCode, ')
          ..write('effectiveFrom: $effectiveFrom, ')
          ..write('expiresOn: $expiresOn, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AvailabilityExceptionsTable extends AvailabilityExceptions
    with TableInfo<$AvailabilityExceptionsTable, AvailabilityExceptionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AvailabilityExceptionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subjectCodeMeta = const VerificationMeta(
    'subjectCode',
  );
  @override
  late final GeneratedColumn<String> subjectCode = GeneratedColumn<String>(
    'subject_code',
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
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  List<GeneratedColumn> get $columns => [
    id,
    subjectCode,
    provenanceCode,
    date,
    expiresOn,
    payloadJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'availability_exceptions';
  @override
  VerificationContext validateIntegrity(
    Insertable<AvailabilityExceptionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('subject_code')) {
      context.handle(
        _subjectCodeMeta,
        subjectCode.isAcceptableOrUnknown(
          data['subject_code']!,
          _subjectCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_subjectCodeMeta);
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
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('expires_on')) {
      context.handle(
        _expiresOnMeta,
        expiresOn.isAcceptableOrUnknown(data['expires_on']!, _expiresOnMeta),
      );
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AvailabilityExceptionRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AvailabilityExceptionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      subjectCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject_code'],
      )!,
      provenanceCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provenance_code'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      expiresOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expires_on'],
      ),
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
    );
  }

  @override
  $AvailabilityExceptionsTable createAlias(String alias) {
    return $AvailabilityExceptionsTable(attachedDatabase, alias);
  }
}

class AvailabilityExceptionRow extends DataClass
    implements Insertable<AvailabilityExceptionRow> {
  final String id;
  final String subjectCode;
  final String provenanceCode;
  final String date;
  final String? expiresOn;
  final String payloadJson;
  const AvailabilityExceptionRow({
    required this.id,
    required this.subjectCode,
    required this.provenanceCode,
    required this.date,
    this.expiresOn,
    required this.payloadJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['subject_code'] = Variable<String>(subjectCode);
    map['provenance_code'] = Variable<String>(provenanceCode);
    map['date'] = Variable<String>(date);
    if (!nullToAbsent || expiresOn != null) {
      map['expires_on'] = Variable<String>(expiresOn);
    }
    map['payload_json'] = Variable<String>(payloadJson);
    return map;
  }

  AvailabilityExceptionsCompanion toCompanion(bool nullToAbsent) {
    return AvailabilityExceptionsCompanion(
      id: Value(id),
      subjectCode: Value(subjectCode),
      provenanceCode: Value(provenanceCode),
      date: Value(date),
      expiresOn: expiresOn == null && nullToAbsent
          ? const Value.absent()
          : Value(expiresOn),
      payloadJson: Value(payloadJson),
    );
  }

  factory AvailabilityExceptionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AvailabilityExceptionRow(
      id: serializer.fromJson<String>(json['id']),
      subjectCode: serializer.fromJson<String>(json['subjectCode']),
      provenanceCode: serializer.fromJson<String>(json['provenanceCode']),
      date: serializer.fromJson<String>(json['date']),
      expiresOn: serializer.fromJson<String?>(json['expiresOn']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'subjectCode': serializer.toJson<String>(subjectCode),
      'provenanceCode': serializer.toJson<String>(provenanceCode),
      'date': serializer.toJson<String>(date),
      'expiresOn': serializer.toJson<String?>(expiresOn),
      'payloadJson': serializer.toJson<String>(payloadJson),
    };
  }

  AvailabilityExceptionRow copyWith({
    String? id,
    String? subjectCode,
    String? provenanceCode,
    String? date,
    Value<String?> expiresOn = const Value.absent(),
    String? payloadJson,
  }) => AvailabilityExceptionRow(
    id: id ?? this.id,
    subjectCode: subjectCode ?? this.subjectCode,
    provenanceCode: provenanceCode ?? this.provenanceCode,
    date: date ?? this.date,
    expiresOn: expiresOn.present ? expiresOn.value : this.expiresOn,
    payloadJson: payloadJson ?? this.payloadJson,
  );
  AvailabilityExceptionRow copyWithCompanion(
    AvailabilityExceptionsCompanion data,
  ) {
    return AvailabilityExceptionRow(
      id: data.id.present ? data.id.value : this.id,
      subjectCode: data.subjectCode.present
          ? data.subjectCode.value
          : this.subjectCode,
      provenanceCode: data.provenanceCode.present
          ? data.provenanceCode.value
          : this.provenanceCode,
      date: data.date.present ? data.date.value : this.date,
      expiresOn: data.expiresOn.present ? data.expiresOn.value : this.expiresOn,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AvailabilityExceptionRow(')
          ..write('id: $id, ')
          ..write('subjectCode: $subjectCode, ')
          ..write('provenanceCode: $provenanceCode, ')
          ..write('date: $date, ')
          ..write('expiresOn: $expiresOn, ')
          ..write('payloadJson: $payloadJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    subjectCode,
    provenanceCode,
    date,
    expiresOn,
    payloadJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AvailabilityExceptionRow &&
          other.id == this.id &&
          other.subjectCode == this.subjectCode &&
          other.provenanceCode == this.provenanceCode &&
          other.date == this.date &&
          other.expiresOn == this.expiresOn &&
          other.payloadJson == this.payloadJson);
}

class AvailabilityExceptionsCompanion
    extends UpdateCompanion<AvailabilityExceptionRow> {
  final Value<String> id;
  final Value<String> subjectCode;
  final Value<String> provenanceCode;
  final Value<String> date;
  final Value<String?> expiresOn;
  final Value<String> payloadJson;
  final Value<int> rowid;
  const AvailabilityExceptionsCompanion({
    this.id = const Value.absent(),
    this.subjectCode = const Value.absent(),
    this.provenanceCode = const Value.absent(),
    this.date = const Value.absent(),
    this.expiresOn = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AvailabilityExceptionsCompanion.insert({
    required String id,
    required String subjectCode,
    required String provenanceCode,
    required String date,
    this.expiresOn = const Value.absent(),
    required String payloadJson,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       subjectCode = Value(subjectCode),
       provenanceCode = Value(provenanceCode),
       date = Value(date),
       payloadJson = Value(payloadJson);
  static Insertable<AvailabilityExceptionRow> custom({
    Expression<String>? id,
    Expression<String>? subjectCode,
    Expression<String>? provenanceCode,
    Expression<String>? date,
    Expression<String>? expiresOn,
    Expression<String>? payloadJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (subjectCode != null) 'subject_code': subjectCode,
      if (provenanceCode != null) 'provenance_code': provenanceCode,
      if (date != null) 'date': date,
      if (expiresOn != null) 'expires_on': expiresOn,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AvailabilityExceptionsCompanion copyWith({
    Value<String>? id,
    Value<String>? subjectCode,
    Value<String>? provenanceCode,
    Value<String>? date,
    Value<String?>? expiresOn,
    Value<String>? payloadJson,
    Value<int>? rowid,
  }) {
    return AvailabilityExceptionsCompanion(
      id: id ?? this.id,
      subjectCode: subjectCode ?? this.subjectCode,
      provenanceCode: provenanceCode ?? this.provenanceCode,
      date: date ?? this.date,
      expiresOn: expiresOn ?? this.expiresOn,
      payloadJson: payloadJson ?? this.payloadJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (subjectCode.present) {
      map['subject_code'] = Variable<String>(subjectCode.value);
    }
    if (provenanceCode.present) {
      map['provenance_code'] = Variable<String>(provenanceCode.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (expiresOn.present) {
      map['expires_on'] = Variable<String>(expiresOn.value);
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
    return (StringBuffer('AvailabilityExceptionsCompanion(')
          ..write('id: $id, ')
          ..write('subjectCode: $subjectCode, ')
          ..write('provenanceCode: $provenanceCode, ')
          ..write('date: $date, ')
          ..write('expiresOn: $expiresOn, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $KnownCommitmentsTable extends KnownCommitments
    with TableInfo<$KnownCommitmentsTable, KnownCommitmentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KnownCommitmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subjectCodeMeta = const VerificationMeta(
    'subjectCode',
  );
  @override
  late final GeneratedColumn<String> subjectCode = GeneratedColumn<String>(
    'subject_code',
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
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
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
  List<GeneratedColumn> get $columns => [
    id,
    subjectCode,
    provenanceCode,
    date,
    endDate,
    timeZoneId,
    expiresOn,
    payloadJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'known_commitments';
  @override
  VerificationContext validateIntegrity(
    Insertable<KnownCommitmentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('subject_code')) {
      context.handle(
        _subjectCodeMeta,
        subjectCode.isAcceptableOrUnknown(
          data['subject_code']!,
          _subjectCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_subjectCodeMeta);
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
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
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
    if (data.containsKey('expires_on')) {
      context.handle(
        _expiresOnMeta,
        expiresOn.isAcceptableOrUnknown(data['expires_on']!, _expiresOnMeta),
      );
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  KnownCommitmentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KnownCommitmentRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      subjectCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject_code'],
      )!,
      provenanceCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provenance_code'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_date'],
      ),
      timeZoneId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_zone_id'],
      )!,
      expiresOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expires_on'],
      ),
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
    );
  }

  @override
  $KnownCommitmentsTable createAlias(String alias) {
    return $KnownCommitmentsTable(attachedDatabase, alias);
  }
}

class KnownCommitmentRow extends DataClass
    implements Insertable<KnownCommitmentRow> {
  final String id;
  final String subjectCode;
  final String provenanceCode;
  final String date;
  final String? endDate;
  final String timeZoneId;
  final String? expiresOn;
  final String payloadJson;
  const KnownCommitmentRow({
    required this.id,
    required this.subjectCode,
    required this.provenanceCode,
    required this.date,
    this.endDate,
    required this.timeZoneId,
    this.expiresOn,
    required this.payloadJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['subject_code'] = Variable<String>(subjectCode);
    map['provenance_code'] = Variable<String>(provenanceCode);
    map['date'] = Variable<String>(date);
    if (!nullToAbsent || endDate != null) {
      map['end_date'] = Variable<String>(endDate);
    }
    map['time_zone_id'] = Variable<String>(timeZoneId);
    if (!nullToAbsent || expiresOn != null) {
      map['expires_on'] = Variable<String>(expiresOn);
    }
    map['payload_json'] = Variable<String>(payloadJson);
    return map;
  }

  KnownCommitmentsCompanion toCompanion(bool nullToAbsent) {
    return KnownCommitmentsCompanion(
      id: Value(id),
      subjectCode: Value(subjectCode),
      provenanceCode: Value(provenanceCode),
      date: Value(date),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
      timeZoneId: Value(timeZoneId),
      expiresOn: expiresOn == null && nullToAbsent
          ? const Value.absent()
          : Value(expiresOn),
      payloadJson: Value(payloadJson),
    );
  }

  factory KnownCommitmentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KnownCommitmentRow(
      id: serializer.fromJson<String>(json['id']),
      subjectCode: serializer.fromJson<String>(json['subjectCode']),
      provenanceCode: serializer.fromJson<String>(json['provenanceCode']),
      date: serializer.fromJson<String>(json['date']),
      endDate: serializer.fromJson<String?>(json['endDate']),
      timeZoneId: serializer.fromJson<String>(json['timeZoneId']),
      expiresOn: serializer.fromJson<String?>(json['expiresOn']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'subjectCode': serializer.toJson<String>(subjectCode),
      'provenanceCode': serializer.toJson<String>(provenanceCode),
      'date': serializer.toJson<String>(date),
      'endDate': serializer.toJson<String?>(endDate),
      'timeZoneId': serializer.toJson<String>(timeZoneId),
      'expiresOn': serializer.toJson<String?>(expiresOn),
      'payloadJson': serializer.toJson<String>(payloadJson),
    };
  }

  KnownCommitmentRow copyWith({
    String? id,
    String? subjectCode,
    String? provenanceCode,
    String? date,
    Value<String?> endDate = const Value.absent(),
    String? timeZoneId,
    Value<String?> expiresOn = const Value.absent(),
    String? payloadJson,
  }) => KnownCommitmentRow(
    id: id ?? this.id,
    subjectCode: subjectCode ?? this.subjectCode,
    provenanceCode: provenanceCode ?? this.provenanceCode,
    date: date ?? this.date,
    endDate: endDate.present ? endDate.value : this.endDate,
    timeZoneId: timeZoneId ?? this.timeZoneId,
    expiresOn: expiresOn.present ? expiresOn.value : this.expiresOn,
    payloadJson: payloadJson ?? this.payloadJson,
  );
  KnownCommitmentRow copyWithCompanion(KnownCommitmentsCompanion data) {
    return KnownCommitmentRow(
      id: data.id.present ? data.id.value : this.id,
      subjectCode: data.subjectCode.present
          ? data.subjectCode.value
          : this.subjectCode,
      provenanceCode: data.provenanceCode.present
          ? data.provenanceCode.value
          : this.provenanceCode,
      date: data.date.present ? data.date.value : this.date,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      timeZoneId: data.timeZoneId.present
          ? data.timeZoneId.value
          : this.timeZoneId,
      expiresOn: data.expiresOn.present ? data.expiresOn.value : this.expiresOn,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KnownCommitmentRow(')
          ..write('id: $id, ')
          ..write('subjectCode: $subjectCode, ')
          ..write('provenanceCode: $provenanceCode, ')
          ..write('date: $date, ')
          ..write('endDate: $endDate, ')
          ..write('timeZoneId: $timeZoneId, ')
          ..write('expiresOn: $expiresOn, ')
          ..write('payloadJson: $payloadJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    subjectCode,
    provenanceCode,
    date,
    endDate,
    timeZoneId,
    expiresOn,
    payloadJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KnownCommitmentRow &&
          other.id == this.id &&
          other.subjectCode == this.subjectCode &&
          other.provenanceCode == this.provenanceCode &&
          other.date == this.date &&
          other.endDate == this.endDate &&
          other.timeZoneId == this.timeZoneId &&
          other.expiresOn == this.expiresOn &&
          other.payloadJson == this.payloadJson);
}

class KnownCommitmentsCompanion extends UpdateCompanion<KnownCommitmentRow> {
  final Value<String> id;
  final Value<String> subjectCode;
  final Value<String> provenanceCode;
  final Value<String> date;
  final Value<String?> endDate;
  final Value<String> timeZoneId;
  final Value<String?> expiresOn;
  final Value<String> payloadJson;
  final Value<int> rowid;
  const KnownCommitmentsCompanion({
    this.id = const Value.absent(),
    this.subjectCode = const Value.absent(),
    this.provenanceCode = const Value.absent(),
    this.date = const Value.absent(),
    this.endDate = const Value.absent(),
    this.timeZoneId = const Value.absent(),
    this.expiresOn = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KnownCommitmentsCompanion.insert({
    required String id,
    required String subjectCode,
    required String provenanceCode,
    required String date,
    this.endDate = const Value.absent(),
    required String timeZoneId,
    this.expiresOn = const Value.absent(),
    required String payloadJson,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       subjectCode = Value(subjectCode),
       provenanceCode = Value(provenanceCode),
       date = Value(date),
       timeZoneId = Value(timeZoneId),
       payloadJson = Value(payloadJson);
  static Insertable<KnownCommitmentRow> custom({
    Expression<String>? id,
    Expression<String>? subjectCode,
    Expression<String>? provenanceCode,
    Expression<String>? date,
    Expression<String>? endDate,
    Expression<String>? timeZoneId,
    Expression<String>? expiresOn,
    Expression<String>? payloadJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (subjectCode != null) 'subject_code': subjectCode,
      if (provenanceCode != null) 'provenance_code': provenanceCode,
      if (date != null) 'date': date,
      if (endDate != null) 'end_date': endDate,
      if (timeZoneId != null) 'time_zone_id': timeZoneId,
      if (expiresOn != null) 'expires_on': expiresOn,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  KnownCommitmentsCompanion copyWith({
    Value<String>? id,
    Value<String>? subjectCode,
    Value<String>? provenanceCode,
    Value<String>? date,
    Value<String?>? endDate,
    Value<String>? timeZoneId,
    Value<String?>? expiresOn,
    Value<String>? payloadJson,
    Value<int>? rowid,
  }) {
    return KnownCommitmentsCompanion(
      id: id ?? this.id,
      subjectCode: subjectCode ?? this.subjectCode,
      provenanceCode: provenanceCode ?? this.provenanceCode,
      date: date ?? this.date,
      endDate: endDate ?? this.endDate,
      timeZoneId: timeZoneId ?? this.timeZoneId,
      expiresOn: expiresOn ?? this.expiresOn,
      payloadJson: payloadJson ?? this.payloadJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (subjectCode.present) {
      map['subject_code'] = Variable<String>(subjectCode.value);
    }
    if (provenanceCode.present) {
      map['provenance_code'] = Variable<String>(provenanceCode.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<String>(endDate.value);
    }
    if (timeZoneId.present) {
      map['time_zone_id'] = Variable<String>(timeZoneId.value);
    }
    if (expiresOn.present) {
      map['expires_on'] = Variable<String>(expiresOn.value);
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
    return (StringBuffer('KnownCommitmentsCompanion(')
          ..write('id: $id, ')
          ..write('subjectCode: $subjectCode, ')
          ..write('provenanceCode: $provenanceCode, ')
          ..write('date: $date, ')
          ..write('endDate: $endDate, ')
          ..write('timeZoneId: $timeZoneId, ')
          ..write('expiresOn: $expiresOn, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PersonalGoalsTable extends PersonalGoals
    with TableInfo<$PersonalGoalsTable, PersonalGoalRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PersonalGoalsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _targetCountMeta = const VerificationMeta(
    'targetCount',
  );
  @override
  late final GeneratedColumn<int> targetCount = GeneratedColumn<int>(
    'target_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _frequencyCodeMeta = const VerificationMeta(
    'frequencyCode',
  );
  @override
  late final GeneratedColumn<String> frequencyCode = GeneratedColumn<String>(
    'frequency_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusCodeMeta = const VerificationMeta(
    'statusCode',
  );
  @override
  late final GeneratedColumn<String> statusCode = GeneratedColumn<String>(
    'status_code',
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
  List<GeneratedColumn> get $columns => [
    id,
    title,
    categoryCode,
    targetCount,
    frequencyCode,
    statusCode,
    createdAtMicros,
    payloadJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'personal_goals';
  @override
  VerificationContext validateIntegrity(
    Insertable<PersonalGoalRow> instance, {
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
    if (data.containsKey('category_code')) {
      context.handle(
        _categoryCodeMeta,
        categoryCode.isAcceptableOrUnknown(
          data['category_code']!,
          _categoryCodeMeta,
        ),
      );
    }
    if (data.containsKey('target_count')) {
      context.handle(
        _targetCountMeta,
        targetCount.isAcceptableOrUnknown(
          data['target_count']!,
          _targetCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetCountMeta);
    }
    if (data.containsKey('frequency_code')) {
      context.handle(
        _frequencyCodeMeta,
        frequencyCode.isAcceptableOrUnknown(
          data['frequency_code']!,
          _frequencyCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_frequencyCodeMeta);
    }
    if (data.containsKey('status_code')) {
      context.handle(
        _statusCodeMeta,
        statusCode.isAcceptableOrUnknown(data['status_code']!, _statusCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_statusCodeMeta);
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PersonalGoalRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PersonalGoalRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      categoryCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_code'],
      ),
      targetCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_count'],
      )!,
      frequencyCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}frequency_code'],
      )!,
      statusCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status_code'],
      )!,
      createdAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_micros'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
    );
  }

  @override
  $PersonalGoalsTable createAlias(String alias) {
    return $PersonalGoalsTable(attachedDatabase, alias);
  }
}

class PersonalGoalRow extends DataClass implements Insertable<PersonalGoalRow> {
  final String id;
  final String title;
  final String? categoryCode;
  final int targetCount;
  final String frequencyCode;
  final String statusCode;
  final int createdAtMicros;
  final String payloadJson;
  const PersonalGoalRow({
    required this.id,
    required this.title,
    this.categoryCode,
    required this.targetCount,
    required this.frequencyCode,
    required this.statusCode,
    required this.createdAtMicros,
    required this.payloadJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || categoryCode != null) {
      map['category_code'] = Variable<String>(categoryCode);
    }
    map['target_count'] = Variable<int>(targetCount);
    map['frequency_code'] = Variable<String>(frequencyCode);
    map['status_code'] = Variable<String>(statusCode);
    map['created_at_micros'] = Variable<int>(createdAtMicros);
    map['payload_json'] = Variable<String>(payloadJson);
    return map;
  }

  PersonalGoalsCompanion toCompanion(bool nullToAbsent) {
    return PersonalGoalsCompanion(
      id: Value(id),
      title: Value(title),
      categoryCode: categoryCode == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryCode),
      targetCount: Value(targetCount),
      frequencyCode: Value(frequencyCode),
      statusCode: Value(statusCode),
      createdAtMicros: Value(createdAtMicros),
      payloadJson: Value(payloadJson),
    );
  }

  factory PersonalGoalRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PersonalGoalRow(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      categoryCode: serializer.fromJson<String?>(json['categoryCode']),
      targetCount: serializer.fromJson<int>(json['targetCount']),
      frequencyCode: serializer.fromJson<String>(json['frequencyCode']),
      statusCode: serializer.fromJson<String>(json['statusCode']),
      createdAtMicros: serializer.fromJson<int>(json['createdAtMicros']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'categoryCode': serializer.toJson<String?>(categoryCode),
      'targetCount': serializer.toJson<int>(targetCount),
      'frequencyCode': serializer.toJson<String>(frequencyCode),
      'statusCode': serializer.toJson<String>(statusCode),
      'createdAtMicros': serializer.toJson<int>(createdAtMicros),
      'payloadJson': serializer.toJson<String>(payloadJson),
    };
  }

  PersonalGoalRow copyWith({
    String? id,
    String? title,
    Value<String?> categoryCode = const Value.absent(),
    int? targetCount,
    String? frequencyCode,
    String? statusCode,
    int? createdAtMicros,
    String? payloadJson,
  }) => PersonalGoalRow(
    id: id ?? this.id,
    title: title ?? this.title,
    categoryCode: categoryCode.present ? categoryCode.value : this.categoryCode,
    targetCount: targetCount ?? this.targetCount,
    frequencyCode: frequencyCode ?? this.frequencyCode,
    statusCode: statusCode ?? this.statusCode,
    createdAtMicros: createdAtMicros ?? this.createdAtMicros,
    payloadJson: payloadJson ?? this.payloadJson,
  );
  PersonalGoalRow copyWithCompanion(PersonalGoalsCompanion data) {
    return PersonalGoalRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      categoryCode: data.categoryCode.present
          ? data.categoryCode.value
          : this.categoryCode,
      targetCount: data.targetCount.present
          ? data.targetCount.value
          : this.targetCount,
      frequencyCode: data.frequencyCode.present
          ? data.frequencyCode.value
          : this.frequencyCode,
      statusCode: data.statusCode.present
          ? data.statusCode.value
          : this.statusCode,
      createdAtMicros: data.createdAtMicros.present
          ? data.createdAtMicros.value
          : this.createdAtMicros,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PersonalGoalRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('categoryCode: $categoryCode, ')
          ..write('targetCount: $targetCount, ')
          ..write('frequencyCode: $frequencyCode, ')
          ..write('statusCode: $statusCode, ')
          ..write('createdAtMicros: $createdAtMicros, ')
          ..write('payloadJson: $payloadJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    categoryCode,
    targetCount,
    frequencyCode,
    statusCode,
    createdAtMicros,
    payloadJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PersonalGoalRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.categoryCode == this.categoryCode &&
          other.targetCount == this.targetCount &&
          other.frequencyCode == this.frequencyCode &&
          other.statusCode == this.statusCode &&
          other.createdAtMicros == this.createdAtMicros &&
          other.payloadJson == this.payloadJson);
}

class PersonalGoalsCompanion extends UpdateCompanion<PersonalGoalRow> {
  final Value<String> id;
  final Value<String> title;
  final Value<String?> categoryCode;
  final Value<int> targetCount;
  final Value<String> frequencyCode;
  final Value<String> statusCode;
  final Value<int> createdAtMicros;
  final Value<String> payloadJson;
  final Value<int> rowid;
  const PersonalGoalsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.categoryCode = const Value.absent(),
    this.targetCount = const Value.absent(),
    this.frequencyCode = const Value.absent(),
    this.statusCode = const Value.absent(),
    this.createdAtMicros = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PersonalGoalsCompanion.insert({
    required String id,
    required String title,
    this.categoryCode = const Value.absent(),
    required int targetCount,
    required String frequencyCode,
    required String statusCode,
    required int createdAtMicros,
    required String payloadJson,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       targetCount = Value(targetCount),
       frequencyCode = Value(frequencyCode),
       statusCode = Value(statusCode),
       createdAtMicros = Value(createdAtMicros),
       payloadJson = Value(payloadJson);
  static Insertable<PersonalGoalRow> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? categoryCode,
    Expression<int>? targetCount,
    Expression<String>? frequencyCode,
    Expression<String>? statusCode,
    Expression<int>? createdAtMicros,
    Expression<String>? payloadJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (categoryCode != null) 'category_code': categoryCode,
      if (targetCount != null) 'target_count': targetCount,
      if (frequencyCode != null) 'frequency_code': frequencyCode,
      if (statusCode != null) 'status_code': statusCode,
      if (createdAtMicros != null) 'created_at_micros': createdAtMicros,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PersonalGoalsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String?>? categoryCode,
    Value<int>? targetCount,
    Value<String>? frequencyCode,
    Value<String>? statusCode,
    Value<int>? createdAtMicros,
    Value<String>? payloadJson,
    Value<int>? rowid,
  }) {
    return PersonalGoalsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      categoryCode: categoryCode ?? this.categoryCode,
      targetCount: targetCount ?? this.targetCount,
      frequencyCode: frequencyCode ?? this.frequencyCode,
      statusCode: statusCode ?? this.statusCode,
      createdAtMicros: createdAtMicros ?? this.createdAtMicros,
      payloadJson: payloadJson ?? this.payloadJson,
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
    if (categoryCode.present) {
      map['category_code'] = Variable<String>(categoryCode.value);
    }
    if (targetCount.present) {
      map['target_count'] = Variable<int>(targetCount.value);
    }
    if (frequencyCode.present) {
      map['frequency_code'] = Variable<String>(frequencyCode.value);
    }
    if (statusCode.present) {
      map['status_code'] = Variable<String>(statusCode.value);
    }
    if (createdAtMicros.present) {
      map['created_at_micros'] = Variable<int>(createdAtMicros.value);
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
    return (StringBuffer('PersonalGoalsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('categoryCode: $categoryCode, ')
          ..write('targetCount: $targetCount, ')
          ..write('frequencyCode: $frequencyCode, ')
          ..write('statusCode: $statusCode, ')
          ..write('createdAtMicros: $createdAtMicros, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlanBudgetsTable extends PlanBudgets
    with TableInfo<$PlanBudgetsTable, PlanBudgetRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlanBudgetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _planIdMeta = const VerificationMeta('planId');
  @override
  late final GeneratedColumn<String> planId = GeneratedColumn<String>(
    'plan_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES moment_plans (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _currencyCodeMeta = const VerificationMeta(
    'currencyCode',
  );
  @override
  late final GeneratedColumn<String> currencyCode = GeneratedColumn<String>(
    'currency_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minorUnitsMeta = const VerificationMeta(
    'minorUnits',
  );
  @override
  late final GeneratedColumn<int> minorUnits = GeneratedColumn<int>(
    'minor_units',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _spendingLimitMinorUnitsMeta =
      const VerificationMeta('spendingLimitMinorUnits');
  @override
  late final GeneratedColumn<int> spendingLimitMinorUnits =
      GeneratedColumn<int>(
        'spending_limit_minor_units',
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
  static const VerificationMeta _updatedAtMicrosMeta = const VerificationMeta(
    'updatedAtMicros',
  );
  @override
  late final GeneratedColumn<int> updatedAtMicros = GeneratedColumn<int>(
    'updated_at_micros',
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
  List<GeneratedColumn> get $columns => [
    planId,
    currencyCode,
    minorUnits,
    spendingLimitMinorUnits,
    createdAtMicros,
    updatedAtMicros,
    payloadJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plan_budgets';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlanBudgetRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('plan_id')) {
      context.handle(
        _planIdMeta,
        planId.isAcceptableOrUnknown(data['plan_id']!, _planIdMeta),
      );
    } else if (isInserting) {
      context.missing(_planIdMeta);
    }
    if (data.containsKey('currency_code')) {
      context.handle(
        _currencyCodeMeta,
        currencyCode.isAcceptableOrUnknown(
          data['currency_code']!,
          _currencyCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_currencyCodeMeta);
    }
    if (data.containsKey('minor_units')) {
      context.handle(
        _minorUnitsMeta,
        minorUnits.isAcceptableOrUnknown(data['minor_units']!, _minorUnitsMeta),
      );
    } else if (isInserting) {
      context.missing(_minorUnitsMeta);
    }
    if (data.containsKey('spending_limit_minor_units')) {
      context.handle(
        _spendingLimitMinorUnitsMeta,
        spendingLimitMinorUnits.isAcceptableOrUnknown(
          data['spending_limit_minor_units']!,
          _spendingLimitMinorUnitsMeta,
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
    if (data.containsKey('updated_at_micros')) {
      context.handle(
        _updatedAtMicrosMeta,
        updatedAtMicros.isAcceptableOrUnknown(
          data['updated_at_micros']!,
          _updatedAtMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMicrosMeta);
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
  Set<GeneratedColumn> get $primaryKey => {planId};
  @override
  PlanBudgetRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlanBudgetRow(
      planId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_id'],
      )!,
      currencyCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency_code'],
      )!,
      minorUnits: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minor_units'],
      )!,
      spendingLimitMinorUnits: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}spending_limit_minor_units'],
      ),
      createdAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_micros'],
      )!,
      updatedAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_micros'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
    );
  }

  @override
  $PlanBudgetsTable createAlias(String alias) {
    return $PlanBudgetsTable(attachedDatabase, alias);
  }
}

class PlanBudgetRow extends DataClass implements Insertable<PlanBudgetRow> {
  final String planId;
  final String currencyCode;
  final int minorUnits;
  final int? spendingLimitMinorUnits;
  final int createdAtMicros;
  final int updatedAtMicros;
  final String payloadJson;
  const PlanBudgetRow({
    required this.planId,
    required this.currencyCode,
    required this.minorUnits,
    this.spendingLimitMinorUnits,
    required this.createdAtMicros,
    required this.updatedAtMicros,
    required this.payloadJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['plan_id'] = Variable<String>(planId);
    map['currency_code'] = Variable<String>(currencyCode);
    map['minor_units'] = Variable<int>(minorUnits);
    if (!nullToAbsent || spendingLimitMinorUnits != null) {
      map['spending_limit_minor_units'] = Variable<int>(
        spendingLimitMinorUnits,
      );
    }
    map['created_at_micros'] = Variable<int>(createdAtMicros);
    map['updated_at_micros'] = Variable<int>(updatedAtMicros);
    map['payload_json'] = Variable<String>(payloadJson);
    return map;
  }

  PlanBudgetsCompanion toCompanion(bool nullToAbsent) {
    return PlanBudgetsCompanion(
      planId: Value(planId),
      currencyCode: Value(currencyCode),
      minorUnits: Value(minorUnits),
      spendingLimitMinorUnits: spendingLimitMinorUnits == null && nullToAbsent
          ? const Value.absent()
          : Value(spendingLimitMinorUnits),
      createdAtMicros: Value(createdAtMicros),
      updatedAtMicros: Value(updatedAtMicros),
      payloadJson: Value(payloadJson),
    );
  }

  factory PlanBudgetRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlanBudgetRow(
      planId: serializer.fromJson<String>(json['planId']),
      currencyCode: serializer.fromJson<String>(json['currencyCode']),
      minorUnits: serializer.fromJson<int>(json['minorUnits']),
      spendingLimitMinorUnits: serializer.fromJson<int?>(
        json['spendingLimitMinorUnits'],
      ),
      createdAtMicros: serializer.fromJson<int>(json['createdAtMicros']),
      updatedAtMicros: serializer.fromJson<int>(json['updatedAtMicros']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'planId': serializer.toJson<String>(planId),
      'currencyCode': serializer.toJson<String>(currencyCode),
      'minorUnits': serializer.toJson<int>(minorUnits),
      'spendingLimitMinorUnits': serializer.toJson<int?>(
        spendingLimitMinorUnits,
      ),
      'createdAtMicros': serializer.toJson<int>(createdAtMicros),
      'updatedAtMicros': serializer.toJson<int>(updatedAtMicros),
      'payloadJson': serializer.toJson<String>(payloadJson),
    };
  }

  PlanBudgetRow copyWith({
    String? planId,
    String? currencyCode,
    int? minorUnits,
    Value<int?> spendingLimitMinorUnits = const Value.absent(),
    int? createdAtMicros,
    int? updatedAtMicros,
    String? payloadJson,
  }) => PlanBudgetRow(
    planId: planId ?? this.planId,
    currencyCode: currencyCode ?? this.currencyCode,
    minorUnits: minorUnits ?? this.minorUnits,
    spendingLimitMinorUnits: spendingLimitMinorUnits.present
        ? spendingLimitMinorUnits.value
        : this.spendingLimitMinorUnits,
    createdAtMicros: createdAtMicros ?? this.createdAtMicros,
    updatedAtMicros: updatedAtMicros ?? this.updatedAtMicros,
    payloadJson: payloadJson ?? this.payloadJson,
  );
  PlanBudgetRow copyWithCompanion(PlanBudgetsCompanion data) {
    return PlanBudgetRow(
      planId: data.planId.present ? data.planId.value : this.planId,
      currencyCode: data.currencyCode.present
          ? data.currencyCode.value
          : this.currencyCode,
      minorUnits: data.minorUnits.present
          ? data.minorUnits.value
          : this.minorUnits,
      spendingLimitMinorUnits: data.spendingLimitMinorUnits.present
          ? data.spendingLimitMinorUnits.value
          : this.spendingLimitMinorUnits,
      createdAtMicros: data.createdAtMicros.present
          ? data.createdAtMicros.value
          : this.createdAtMicros,
      updatedAtMicros: data.updatedAtMicros.present
          ? data.updatedAtMicros.value
          : this.updatedAtMicros,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlanBudgetRow(')
          ..write('planId: $planId, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('minorUnits: $minorUnits, ')
          ..write('spendingLimitMinorUnits: $spendingLimitMinorUnits, ')
          ..write('createdAtMicros: $createdAtMicros, ')
          ..write('updatedAtMicros: $updatedAtMicros, ')
          ..write('payloadJson: $payloadJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    planId,
    currencyCode,
    minorUnits,
    spendingLimitMinorUnits,
    createdAtMicros,
    updatedAtMicros,
    payloadJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlanBudgetRow &&
          other.planId == this.planId &&
          other.currencyCode == this.currencyCode &&
          other.minorUnits == this.minorUnits &&
          other.spendingLimitMinorUnits == this.spendingLimitMinorUnits &&
          other.createdAtMicros == this.createdAtMicros &&
          other.updatedAtMicros == this.updatedAtMicros &&
          other.payloadJson == this.payloadJson);
}

class PlanBudgetsCompanion extends UpdateCompanion<PlanBudgetRow> {
  final Value<String> planId;
  final Value<String> currencyCode;
  final Value<int> minorUnits;
  final Value<int?> spendingLimitMinorUnits;
  final Value<int> createdAtMicros;
  final Value<int> updatedAtMicros;
  final Value<String> payloadJson;
  final Value<int> rowid;
  const PlanBudgetsCompanion({
    this.planId = const Value.absent(),
    this.currencyCode = const Value.absent(),
    this.minorUnits = const Value.absent(),
    this.spendingLimitMinorUnits = const Value.absent(),
    this.createdAtMicros = const Value.absent(),
    this.updatedAtMicros = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlanBudgetsCompanion.insert({
    required String planId,
    required String currencyCode,
    required int minorUnits,
    this.spendingLimitMinorUnits = const Value.absent(),
    required int createdAtMicros,
    required int updatedAtMicros,
    required String payloadJson,
    this.rowid = const Value.absent(),
  }) : planId = Value(planId),
       currencyCode = Value(currencyCode),
       minorUnits = Value(minorUnits),
       createdAtMicros = Value(createdAtMicros),
       updatedAtMicros = Value(updatedAtMicros),
       payloadJson = Value(payloadJson);
  static Insertable<PlanBudgetRow> custom({
    Expression<String>? planId,
    Expression<String>? currencyCode,
    Expression<int>? minorUnits,
    Expression<int>? spendingLimitMinorUnits,
    Expression<int>? createdAtMicros,
    Expression<int>? updatedAtMicros,
    Expression<String>? payloadJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (planId != null) 'plan_id': planId,
      if (currencyCode != null) 'currency_code': currencyCode,
      if (minorUnits != null) 'minor_units': minorUnits,
      if (spendingLimitMinorUnits != null)
        'spending_limit_minor_units': spendingLimitMinorUnits,
      if (createdAtMicros != null) 'created_at_micros': createdAtMicros,
      if (updatedAtMicros != null) 'updated_at_micros': updatedAtMicros,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlanBudgetsCompanion copyWith({
    Value<String>? planId,
    Value<String>? currencyCode,
    Value<int>? minorUnits,
    Value<int?>? spendingLimitMinorUnits,
    Value<int>? createdAtMicros,
    Value<int>? updatedAtMicros,
    Value<String>? payloadJson,
    Value<int>? rowid,
  }) {
    return PlanBudgetsCompanion(
      planId: planId ?? this.planId,
      currencyCode: currencyCode ?? this.currencyCode,
      minorUnits: minorUnits ?? this.minorUnits,
      spendingLimitMinorUnits:
          spendingLimitMinorUnits ?? this.spendingLimitMinorUnits,
      createdAtMicros: createdAtMicros ?? this.createdAtMicros,
      updatedAtMicros: updatedAtMicros ?? this.updatedAtMicros,
      payloadJson: payloadJson ?? this.payloadJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (planId.present) {
      map['plan_id'] = Variable<String>(planId.value);
    }
    if (currencyCode.present) {
      map['currency_code'] = Variable<String>(currencyCode.value);
    }
    if (minorUnits.present) {
      map['minor_units'] = Variable<int>(minorUnits.value);
    }
    if (spendingLimitMinorUnits.present) {
      map['spending_limit_minor_units'] = Variable<int>(
        spendingLimitMinorUnits.value,
      );
    }
    if (createdAtMicros.present) {
      map['created_at_micros'] = Variable<int>(createdAtMicros.value);
    }
    if (updatedAtMicros.present) {
      map['updated_at_micros'] = Variable<int>(updatedAtMicros.value);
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
    return (StringBuffer('PlanBudgetsCompanion(')
          ..write('planId: $planId, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('minorUnits: $minorUnits, ')
          ..write('spendingLimitMinorUnits: $spendingLimitMinorUnits, ')
          ..write('createdAtMicros: $createdAtMicros, ')
          ..write('updatedAtMicros: $updatedAtMicros, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlanExpensesTable extends PlanExpenses
    with TableInfo<$PlanExpensesTable, PlanExpenseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlanExpensesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _planIdMeta = const VerificationMeta('planId');
  @override
  late final GeneratedColumn<String> planId = GeneratedColumn<String>(
    'plan_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES moment_plans (id) ON DELETE CASCADE',
    ),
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
  static const VerificationMeta _estimatedAmountMinorUnitsMeta =
      const VerificationMeta('estimatedAmountMinorUnits');
  @override
  late final GeneratedColumn<int> estimatedAmountMinorUnits =
      GeneratedColumn<int>(
        'estimated_amount_minor_units',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _actualAmountMinorUnitsMeta =
      const VerificationMeta('actualAmountMinorUnits');
  @override
  late final GeneratedColumn<int> actualAmountMinorUnits = GeneratedColumn<int>(
    'actual_amount_minor_units',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _actualSpendingDateMeta =
      const VerificationMeta('actualSpendingDate');
  @override
  late final GeneratedColumn<String> actualSpendingDate =
      GeneratedColumn<String>(
        'actual_spending_date',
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
  static const VerificationMeta _updatedAtMicrosMeta = const VerificationMeta(
    'updatedAtMicros',
  );
  @override
  late final GeneratedColumn<int> updatedAtMicros = GeneratedColumn<int>(
    'updated_at_micros',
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
  List<GeneratedColumn> get $columns => [
    id,
    planId,
    name,
    categoryCode,
    estimatedAmountMinorUnits,
    actualAmountMinorUnits,
    actualSpendingDate,
    notes,
    createdAtMicros,
    updatedAtMicros,
    payloadJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plan_expenses';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlanExpenseRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('plan_id')) {
      context.handle(
        _planIdMeta,
        planId.isAcceptableOrUnknown(data['plan_id']!, _planIdMeta),
      );
    } else if (isInserting) {
      context.missing(_planIdMeta);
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
    if (data.containsKey('estimated_amount_minor_units')) {
      context.handle(
        _estimatedAmountMinorUnitsMeta,
        estimatedAmountMinorUnits.isAcceptableOrUnknown(
          data['estimated_amount_minor_units']!,
          _estimatedAmountMinorUnitsMeta,
        ),
      );
    }
    if (data.containsKey('actual_amount_minor_units')) {
      context.handle(
        _actualAmountMinorUnitsMeta,
        actualAmountMinorUnits.isAcceptableOrUnknown(
          data['actual_amount_minor_units']!,
          _actualAmountMinorUnitsMeta,
        ),
      );
    }
    if (data.containsKey('actual_spending_date')) {
      context.handle(
        _actualSpendingDateMeta,
        actualSpendingDate.isAcceptableOrUnknown(
          data['actual_spending_date']!,
          _actualSpendingDateMeta,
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
    if (data.containsKey('updated_at_micros')) {
      context.handle(
        _updatedAtMicrosMeta,
        updatedAtMicros.isAcceptableOrUnknown(
          data['updated_at_micros']!,
          _updatedAtMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMicrosMeta);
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlanExpenseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlanExpenseRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      planId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      categoryCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_code'],
      )!,
      estimatedAmountMinorUnits: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}estimated_amount_minor_units'],
      ),
      actualAmountMinorUnits: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actual_amount_minor_units'],
      ),
      actualSpendingDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}actual_spending_date'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_micros'],
      )!,
      updatedAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_micros'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
    );
  }

  @override
  $PlanExpensesTable createAlias(String alias) {
    return $PlanExpensesTable(attachedDatabase, alias);
  }
}

class PlanExpenseRow extends DataClass implements Insertable<PlanExpenseRow> {
  final String id;
  final String planId;
  final String name;
  final String categoryCode;
  final int? estimatedAmountMinorUnits;
  final int? actualAmountMinorUnits;
  final String? actualSpendingDate;
  final String? notes;
  final int createdAtMicros;
  final int updatedAtMicros;
  final String payloadJson;
  const PlanExpenseRow({
    required this.id,
    required this.planId,
    required this.name,
    required this.categoryCode,
    this.estimatedAmountMinorUnits,
    this.actualAmountMinorUnits,
    this.actualSpendingDate,
    this.notes,
    required this.createdAtMicros,
    required this.updatedAtMicros,
    required this.payloadJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['plan_id'] = Variable<String>(planId);
    map['name'] = Variable<String>(name);
    map['category_code'] = Variable<String>(categoryCode);
    if (!nullToAbsent || estimatedAmountMinorUnits != null) {
      map['estimated_amount_minor_units'] = Variable<int>(
        estimatedAmountMinorUnits,
      );
    }
    if (!nullToAbsent || actualAmountMinorUnits != null) {
      map['actual_amount_minor_units'] = Variable<int>(actualAmountMinorUnits);
    }
    if (!nullToAbsent || actualSpendingDate != null) {
      map['actual_spending_date'] = Variable<String>(actualSpendingDate);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at_micros'] = Variable<int>(createdAtMicros);
    map['updated_at_micros'] = Variable<int>(updatedAtMicros);
    map['payload_json'] = Variable<String>(payloadJson);
    return map;
  }

  PlanExpensesCompanion toCompanion(bool nullToAbsent) {
    return PlanExpensesCompanion(
      id: Value(id),
      planId: Value(planId),
      name: Value(name),
      categoryCode: Value(categoryCode),
      estimatedAmountMinorUnits:
          estimatedAmountMinorUnits == null && nullToAbsent
          ? const Value.absent()
          : Value(estimatedAmountMinorUnits),
      actualAmountMinorUnits: actualAmountMinorUnits == null && nullToAbsent
          ? const Value.absent()
          : Value(actualAmountMinorUnits),
      actualSpendingDate: actualSpendingDate == null && nullToAbsent
          ? const Value.absent()
          : Value(actualSpendingDate),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAtMicros: Value(createdAtMicros),
      updatedAtMicros: Value(updatedAtMicros),
      payloadJson: Value(payloadJson),
    );
  }

  factory PlanExpenseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlanExpenseRow(
      id: serializer.fromJson<String>(json['id']),
      planId: serializer.fromJson<String>(json['planId']),
      name: serializer.fromJson<String>(json['name']),
      categoryCode: serializer.fromJson<String>(json['categoryCode']),
      estimatedAmountMinorUnits: serializer.fromJson<int?>(
        json['estimatedAmountMinorUnits'],
      ),
      actualAmountMinorUnits: serializer.fromJson<int?>(
        json['actualAmountMinorUnits'],
      ),
      actualSpendingDate: serializer.fromJson<String?>(
        json['actualSpendingDate'],
      ),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAtMicros: serializer.fromJson<int>(json['createdAtMicros']),
      updatedAtMicros: serializer.fromJson<int>(json['updatedAtMicros']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'planId': serializer.toJson<String>(planId),
      'name': serializer.toJson<String>(name),
      'categoryCode': serializer.toJson<String>(categoryCode),
      'estimatedAmountMinorUnits': serializer.toJson<int?>(
        estimatedAmountMinorUnits,
      ),
      'actualAmountMinorUnits': serializer.toJson<int?>(actualAmountMinorUnits),
      'actualSpendingDate': serializer.toJson<String?>(actualSpendingDate),
      'notes': serializer.toJson<String?>(notes),
      'createdAtMicros': serializer.toJson<int>(createdAtMicros),
      'updatedAtMicros': serializer.toJson<int>(updatedAtMicros),
      'payloadJson': serializer.toJson<String>(payloadJson),
    };
  }

  PlanExpenseRow copyWith({
    String? id,
    String? planId,
    String? name,
    String? categoryCode,
    Value<int?> estimatedAmountMinorUnits = const Value.absent(),
    Value<int?> actualAmountMinorUnits = const Value.absent(),
    Value<String?> actualSpendingDate = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    int? createdAtMicros,
    int? updatedAtMicros,
    String? payloadJson,
  }) => PlanExpenseRow(
    id: id ?? this.id,
    planId: planId ?? this.planId,
    name: name ?? this.name,
    categoryCode: categoryCode ?? this.categoryCode,
    estimatedAmountMinorUnits: estimatedAmountMinorUnits.present
        ? estimatedAmountMinorUnits.value
        : this.estimatedAmountMinorUnits,
    actualAmountMinorUnits: actualAmountMinorUnits.present
        ? actualAmountMinorUnits.value
        : this.actualAmountMinorUnits,
    actualSpendingDate: actualSpendingDate.present
        ? actualSpendingDate.value
        : this.actualSpendingDate,
    notes: notes.present ? notes.value : this.notes,
    createdAtMicros: createdAtMicros ?? this.createdAtMicros,
    updatedAtMicros: updatedAtMicros ?? this.updatedAtMicros,
    payloadJson: payloadJson ?? this.payloadJson,
  );
  PlanExpenseRow copyWithCompanion(PlanExpensesCompanion data) {
    return PlanExpenseRow(
      id: data.id.present ? data.id.value : this.id,
      planId: data.planId.present ? data.planId.value : this.planId,
      name: data.name.present ? data.name.value : this.name,
      categoryCode: data.categoryCode.present
          ? data.categoryCode.value
          : this.categoryCode,
      estimatedAmountMinorUnits: data.estimatedAmountMinorUnits.present
          ? data.estimatedAmountMinorUnits.value
          : this.estimatedAmountMinorUnits,
      actualAmountMinorUnits: data.actualAmountMinorUnits.present
          ? data.actualAmountMinorUnits.value
          : this.actualAmountMinorUnits,
      actualSpendingDate: data.actualSpendingDate.present
          ? data.actualSpendingDate.value
          : this.actualSpendingDate,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAtMicros: data.createdAtMicros.present
          ? data.createdAtMicros.value
          : this.createdAtMicros,
      updatedAtMicros: data.updatedAtMicros.present
          ? data.updatedAtMicros.value
          : this.updatedAtMicros,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlanExpenseRow(')
          ..write('id: $id, ')
          ..write('planId: $planId, ')
          ..write('name: $name, ')
          ..write('categoryCode: $categoryCode, ')
          ..write('estimatedAmountMinorUnits: $estimatedAmountMinorUnits, ')
          ..write('actualAmountMinorUnits: $actualAmountMinorUnits, ')
          ..write('actualSpendingDate: $actualSpendingDate, ')
          ..write('notes: $notes, ')
          ..write('createdAtMicros: $createdAtMicros, ')
          ..write('updatedAtMicros: $updatedAtMicros, ')
          ..write('payloadJson: $payloadJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    planId,
    name,
    categoryCode,
    estimatedAmountMinorUnits,
    actualAmountMinorUnits,
    actualSpendingDate,
    notes,
    createdAtMicros,
    updatedAtMicros,
    payloadJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlanExpenseRow &&
          other.id == this.id &&
          other.planId == this.planId &&
          other.name == this.name &&
          other.categoryCode == this.categoryCode &&
          other.estimatedAmountMinorUnits == this.estimatedAmountMinorUnits &&
          other.actualAmountMinorUnits == this.actualAmountMinorUnits &&
          other.actualSpendingDate == this.actualSpendingDate &&
          other.notes == this.notes &&
          other.createdAtMicros == this.createdAtMicros &&
          other.updatedAtMicros == this.updatedAtMicros &&
          other.payloadJson == this.payloadJson);
}

class PlanExpensesCompanion extends UpdateCompanion<PlanExpenseRow> {
  final Value<String> id;
  final Value<String> planId;
  final Value<String> name;
  final Value<String> categoryCode;
  final Value<int?> estimatedAmountMinorUnits;
  final Value<int?> actualAmountMinorUnits;
  final Value<String?> actualSpendingDate;
  final Value<String?> notes;
  final Value<int> createdAtMicros;
  final Value<int> updatedAtMicros;
  final Value<String> payloadJson;
  final Value<int> rowid;
  const PlanExpensesCompanion({
    this.id = const Value.absent(),
    this.planId = const Value.absent(),
    this.name = const Value.absent(),
    this.categoryCode = const Value.absent(),
    this.estimatedAmountMinorUnits = const Value.absent(),
    this.actualAmountMinorUnits = const Value.absent(),
    this.actualSpendingDate = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAtMicros = const Value.absent(),
    this.updatedAtMicros = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlanExpensesCompanion.insert({
    required String id,
    required String planId,
    required String name,
    required String categoryCode,
    this.estimatedAmountMinorUnits = const Value.absent(),
    this.actualAmountMinorUnits = const Value.absent(),
    this.actualSpendingDate = const Value.absent(),
    this.notes = const Value.absent(),
    required int createdAtMicros,
    required int updatedAtMicros,
    required String payloadJson,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       planId = Value(planId),
       name = Value(name),
       categoryCode = Value(categoryCode),
       createdAtMicros = Value(createdAtMicros),
       updatedAtMicros = Value(updatedAtMicros),
       payloadJson = Value(payloadJson);
  static Insertable<PlanExpenseRow> custom({
    Expression<String>? id,
    Expression<String>? planId,
    Expression<String>? name,
    Expression<String>? categoryCode,
    Expression<int>? estimatedAmountMinorUnits,
    Expression<int>? actualAmountMinorUnits,
    Expression<String>? actualSpendingDate,
    Expression<String>? notes,
    Expression<int>? createdAtMicros,
    Expression<int>? updatedAtMicros,
    Expression<String>? payloadJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (planId != null) 'plan_id': planId,
      if (name != null) 'name': name,
      if (categoryCode != null) 'category_code': categoryCode,
      if (estimatedAmountMinorUnits != null)
        'estimated_amount_minor_units': estimatedAmountMinorUnits,
      if (actualAmountMinorUnits != null)
        'actual_amount_minor_units': actualAmountMinorUnits,
      if (actualSpendingDate != null)
        'actual_spending_date': actualSpendingDate,
      if (notes != null) 'notes': notes,
      if (createdAtMicros != null) 'created_at_micros': createdAtMicros,
      if (updatedAtMicros != null) 'updated_at_micros': updatedAtMicros,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlanExpensesCompanion copyWith({
    Value<String>? id,
    Value<String>? planId,
    Value<String>? name,
    Value<String>? categoryCode,
    Value<int?>? estimatedAmountMinorUnits,
    Value<int?>? actualAmountMinorUnits,
    Value<String?>? actualSpendingDate,
    Value<String?>? notes,
    Value<int>? createdAtMicros,
    Value<int>? updatedAtMicros,
    Value<String>? payloadJson,
    Value<int>? rowid,
  }) {
    return PlanExpensesCompanion(
      id: id ?? this.id,
      planId: planId ?? this.planId,
      name: name ?? this.name,
      categoryCode: categoryCode ?? this.categoryCode,
      estimatedAmountMinorUnits:
          estimatedAmountMinorUnits ?? this.estimatedAmountMinorUnits,
      actualAmountMinorUnits:
          actualAmountMinorUnits ?? this.actualAmountMinorUnits,
      actualSpendingDate: actualSpendingDate ?? this.actualSpendingDate,
      notes: notes ?? this.notes,
      createdAtMicros: createdAtMicros ?? this.createdAtMicros,
      updatedAtMicros: updatedAtMicros ?? this.updatedAtMicros,
      payloadJson: payloadJson ?? this.payloadJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (planId.present) {
      map['plan_id'] = Variable<String>(planId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (categoryCode.present) {
      map['category_code'] = Variable<String>(categoryCode.value);
    }
    if (estimatedAmountMinorUnits.present) {
      map['estimated_amount_minor_units'] = Variable<int>(
        estimatedAmountMinorUnits.value,
      );
    }
    if (actualAmountMinorUnits.present) {
      map['actual_amount_minor_units'] = Variable<int>(
        actualAmountMinorUnits.value,
      );
    }
    if (actualSpendingDate.present) {
      map['actual_spending_date'] = Variable<String>(actualSpendingDate.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAtMicros.present) {
      map['created_at_micros'] = Variable<int>(createdAtMicros.value);
    }
    if (updatedAtMicros.present) {
      map['updated_at_micros'] = Variable<int>(updatedAtMicros.value);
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
    return (StringBuffer('PlanExpensesCompanion(')
          ..write('id: $id, ')
          ..write('planId: $planId, ')
          ..write('name: $name, ')
          ..write('categoryCode: $categoryCode, ')
          ..write('estimatedAmountMinorUnits: $estimatedAmountMinorUnits, ')
          ..write('actualAmountMinorUnits: $actualAmountMinorUnits, ')
          ..write('actualSpendingDate: $actualSpendingDate, ')
          ..write('notes: $notes, ')
          ..write('createdAtMicros: $createdAtMicros, ')
          ..write('updatedAtMicros: $updatedAtMicros, ')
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
  late final $CalendarSourcesTable calendarSources = $CalendarSourcesTable(
    this,
  );
  late final $OccasionsTable occasions = $OccasionsTable(this);
  late final $MomentPlansTable momentPlans = $MomentPlansTable(this);
  late final $PlanMilestonesTable planMilestones = $PlanMilestonesTable(this);
  late final $PlanMilestoneEventsTable planMilestoneEvents =
      $PlanMilestoneEventsTable(this);
  late final $PlanStepsTable planSteps = $PlanStepsTable(this);
  late final $PlanMilestoneTaskAssociationsTable planMilestoneTaskAssociations =
      $PlanMilestoneTaskAssociationsTable(this);
  late final $PlanStepDependenciesTable planStepDependencies =
      $PlanStepDependenciesTable(this);
  late final $PlanStepScheduleRevisionsTable planStepScheduleRevisions =
      $PlanStepScheduleRevisionsTable(this);
  late final $ReminderDefinitionsTable reminderDefinitions =
      $ReminderDefinitionsTable(this);
  late final $ReminderOccurrencesTable reminderOccurrences =
      $ReminderOccurrencesTable(this);
  late final $ReminderOutcomeRevisionsTable reminderOutcomeRevisions =
      $ReminderOutcomeRevisionsTable(this);
  late final $CompletionIdempotencyTable completionIdempotency =
      $CompletionIdempotencyTable(this);
  late final $AvailabilityRulesTable availabilityRules =
      $AvailabilityRulesTable(this);
  late final $AvailabilityExceptionsTable availabilityExceptions =
      $AvailabilityExceptionsTable(this);
  late final $KnownCommitmentsTable knownCommitments = $KnownCommitmentsTable(
    this,
  );
  late final $PersonalGoalsTable personalGoals = $PersonalGoalsTable(this);
  late final $PlanBudgetsTable planBudgets = $PlanBudgetsTable(this);
  late final $PlanExpensesTable planExpenses = $PlanExpensesTable(this);
  late final Index idxActivityDefinitionsCategory = Index(
    'idx_activity_definitions_category',
    'CREATE INDEX idx_activity_definitions_category ON activity_definitions (category_code)',
  );
  late final Index idxActivityDefinitionsCareCategory = Index(
    'idx_activity_definitions_care_category',
    'CREATE INDEX idx_activity_definitions_care_category ON activity_definitions (care_category_code)',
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
  late final Index idxCalendarSourcesEnabledState = Index(
    'idx_calendar_sources_enabled_state',
    'CREATE INDEX idx_calendar_sources_enabled_state ON calendar_sources (enabled, state_code)',
  );
  late final Index idxOccasionsDate = Index(
    'idx_occasions_date',
    'CREATE INDEX idx_occasions_date ON occasions (date)',
  );
  late final Index idxMomentPlansStatus = Index(
    'idx_moment_plans_status',
    'CREATE INDEX idx_moment_plans_status ON moment_plans (status_code, anchor_date)',
  );
  late final Index idxPlanMilestonesPlanStatus = Index(
    'idx_plan_milestones_plan_status',
    'CREATE INDEX idx_plan_milestones_plan_status ON plan_milestones (plan_id, status_code)',
  );
  late final Index idxPlanMilestonesPlanDate = Index(
    'idx_plan_milestones_plan_date',
    'CREATE INDEX idx_plan_milestones_plan_date ON plan_milestones (plan_id, target_date)',
  );
  late final Index idxPlanMilestoneEventsMilestoneSequence = Index(
    'idx_plan_milestone_events_milestone_sequence',
    'CREATE INDEX idx_plan_milestone_events_milestone_sequence ON plan_milestone_events (milestone_id, sequence)',
  );
  late final Index idxPlanStepsPlanSequence = Index(
    'idx_plan_steps_plan_sequence',
    'CREATE INDEX idx_plan_steps_plan_sequence ON plan_steps (plan_id, sequence)',
  );
  late final Index idxPlanMilestoneTaskLinksMilestone = Index(
    'idx_plan_milestone_task_links_milestone',
    'CREATE INDEX idx_plan_milestone_task_links_milestone ON plan_milestone_task_links (plan_id, milestone_id)',
  );
  late final Index idxPlanMilestoneTaskLinksStep = Index(
    'idx_plan_milestone_task_links_step',
    'CREATE INDEX idx_plan_milestone_task_links_step ON plan_milestone_task_links (plan_id, step_id)',
  );
  late final Index idxPlanStepRevisionsStepSequence = Index(
    'idx_plan_step_revisions_step_sequence',
    'CREATE INDEX idx_plan_step_revisions_step_sequence ON plan_step_schedule_revisions (step_id, sequence)',
  );
  late final Index idxReminderDefinitionsEnabled = Index(
    'idx_reminder_definitions_enabled',
    'CREATE INDEX idx_reminder_definitions_enabled ON reminder_definitions (enabled, strategy_code)',
  );
  late final Index idxReminderDefinitionsOccasion = Index(
    'idx_reminder_definitions_occasion',
    'CREATE INDEX idx_reminder_definitions_occasion ON reminder_definitions (occasion_id)',
  );
  late final Index idxReminderOccurrencesDateState = Index(
    'idx_reminder_occurrences_date_state',
    'CREATE INDEX idx_reminder_occurrences_date_state ON reminder_occurrences (recurrence_date, delivery_state_code)',
  );
  late final Index idxReminderOccurrencesReminder = Index(
    'idx_reminder_occurrences_reminder',
    'CREATE INDEX idx_reminder_occurrences_reminder ON reminder_occurrences (reminder_id, recurrence_date)',
  );
  late final Index idxReminderOutcomesOccurrence = Index(
    'idx_reminder_outcomes_occurrence',
    'CREATE INDEX idx_reminder_outcomes_occurrence ON reminder_outcome_revisions (occurrence_id)',
  );
  late final Index idxAvailabilityRulesSubjectExpiry = Index(
    'idx_availability_rules_subject_expiry',
    'CREATE INDEX idx_availability_rules_subject_expiry ON availability_rules (subject_code, expires_on)',
  );
  late final Index idxAvailabilityExceptionsSubjectDate = Index(
    'idx_availability_exceptions_subject_date',
    'CREATE INDEX idx_availability_exceptions_subject_date ON availability_exceptions (subject_code, date)',
  );
  late final Index idxKnownCommitmentsSubjectDate = Index(
    'idx_known_commitments_subject_date',
    'CREATE INDEX idx_known_commitments_subject_date ON known_commitments (subject_code, date, end_date)',
  );
  late final Index idxPersonalGoalsStatusCategory = Index(
    'idx_personal_goals_status_category',
    'CREATE INDEX idx_personal_goals_status_category ON personal_goals (status_code, category_code)',
  );
  late final Index idxPersonalGoalsFrequency = Index(
    'idx_personal_goals_frequency',
    'CREATE INDEX idx_personal_goals_frequency ON personal_goals (frequency_code)',
  );
  late final Index idxPlanExpensesPlanCategory = Index(
    'idx_plan_expenses_plan_category',
    'CREATE INDEX idx_plan_expenses_plan_category ON plan_expenses (plan_id, category_code)',
  );
  late final Index idxPlanExpensesPlanUpdated = Index(
    'idx_plan_expenses_plan_updated',
    'CREATE INDEX idx_plan_expenses_plan_updated ON plan_expenses (plan_id, updated_at_micros)',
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
    calendarSources,
    occasions,
    momentPlans,
    planMilestones,
    planMilestoneEvents,
    planSteps,
    planMilestoneTaskAssociations,
    planStepDependencies,
    planStepScheduleRevisions,
    reminderDefinitions,
    reminderOccurrences,
    reminderOutcomeRevisions,
    completionIdempotency,
    availabilityRules,
    availabilityExceptions,
    knownCommitments,
    personalGoals,
    planBudgets,
    planExpenses,
    idxActivityDefinitionsCategory,
    idxActivityDefinitionsCareCategory,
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
    idxCalendarSourcesEnabledState,
    idxOccasionsDate,
    idxMomentPlansStatus,
    idxPlanMilestonesPlanStatus,
    idxPlanMilestonesPlanDate,
    idxPlanMilestoneEventsMilestoneSequence,
    idxPlanStepsPlanSequence,
    idxPlanMilestoneTaskLinksMilestone,
    idxPlanMilestoneTaskLinksStep,
    idxPlanStepRevisionsStepSequence,
    idxReminderDefinitionsEnabled,
    idxReminderDefinitionsOccasion,
    idxReminderOccurrencesDateState,
    idxReminderOccurrencesReminder,
    idxReminderOutcomesOccurrence,
    idxAvailabilityRulesSubjectExpiry,
    idxAvailabilityExceptionsSubjectDate,
    idxKnownCommitmentsSubjectDate,
    idxPersonalGoalsStatusCategory,
    idxPersonalGoalsFrequency,
    idxPlanExpensesPlanCategory,
    idxPlanExpensesPlanUpdated,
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
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'moment_plans',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('plan_milestones', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'plan_milestones',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('plan_milestone_events', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'moment_plans',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('plan_steps', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'recorded_actions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('plan_steps', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'moment_plans',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('plan_milestone_task_links', kind: UpdateKind.delete),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'plan_milestones',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('plan_milestone_task_links', kind: UpdateKind.delete),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'plan_steps',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('plan_milestone_task_links', kind: UpdateKind.delete),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'moment_plans',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('plan_step_dependencies', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'plan_steps',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('plan_step_dependencies', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'plan_steps',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('plan_step_dependencies', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'moment_plans',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('plan_step_schedule_revisions', kind: UpdateKind.delete),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'plan_steps',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('plan_step_schedule_revisions', kind: UpdateKind.delete),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'reminder_definitions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('reminder_occurrences', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'reminder_occurrences',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('reminder_outcome_revisions', kind: UpdateKind.delete),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'reminder_outcome_revisions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('reminder_outcome_revisions', kind: UpdateKind.delete),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'moment_plans',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('plan_budgets', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'moment_plans',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('plan_expenses', kind: UpdateKind.delete)],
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
      Value<String?> careCategoryCode,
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
      Value<String?> careCategoryCode,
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

  ColumnFilters<String> get careCategoryCode => $composableBuilder(
    column: $table.careCategoryCode,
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

  ColumnOrderings<String> get careCategoryCode => $composableBuilder(
    column: $table.careCategoryCode,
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

  GeneratedColumn<String> get careCategoryCode => $composableBuilder(
    column: $table.careCategoryCode,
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
                Value<String?> careCategoryCode = const Value.absent(),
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
                careCategoryCode: careCategoryCode,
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
                Value<String?> careCategoryCode = const Value.absent(),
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
                careCategoryCode: careCategoryCode,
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

  static MultiTypedResultKey<$PlanStepsTable, List<PlanStepRow>>
  _planStepsRefsTable(_$TogetherFoundationDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.planSteps,
        aliasName: 'recorded_actions__id__plan_steps__recorded_action_id',
      );

  $$PlanStepsTableProcessedTableManager get planStepsRefs {
    final manager = $$PlanStepsTableTableManager($_db, $_db.planSteps).filter(
      (f) => f.recordedActionId.id.sqlEquals($_itemColumn<String>('id')!),
    );

    final cache = $_typedResult.readTableOrNull(_planStepsRefsTable($_db));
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

  Expression<bool> planStepsRefs(
    Expression<bool> Function($$PlanStepsTableFilterComposer f) f,
  ) {
    final $$PlanStepsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planSteps,
      getReferencedColumn: (t) => t.recordedActionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanStepsTableFilterComposer(
            $db: $db,
            $table: $db.planSteps,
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

  Expression<T> planStepsRefs<T extends Object>(
    Expression<T> Function($$PlanStepsTableAnnotationComposer a) f,
  ) {
    final $$PlanStepsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planSteps,
      getReferencedColumn: (t) => t.recordedActionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanStepsTableAnnotationComposer(
            $db: $db,
            $table: $db.planSteps,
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
            bool planStepsRefs,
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
              ({
                correctionOfId = false,
                activitySnapshotsRefs = false,
                planStepsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (activitySnapshotsRefs) db.activitySnapshots,
                    if (planStepsRefs) db.planSteps,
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
                      if (planStepsRefs)
                        await $_getPrefetchedDataByColumns<
                          RecordedActionRow,
                          $RecordedActionsTable,
                          PlanStepRow,
                          $PlanStepsTable
                        >(
                          currentTable: table,
                          referencedTable: $$RecordedActionsTableReferences
                              ._planStepsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RecordedActionsTableReferences(
                                db,
                                table,
                                p0,
                              ).planStepsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'recorded_action_id',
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
      PrefetchHooks Function({
        bool correctionOfId,
        bool activitySnapshotsRefs,
        bool planStepsRefs,
      })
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
typedef $$CalendarSourcesTableCreateCompanionBuilder =
    CalendarSourcesCompanion Function({
      required String id,
      required String providerId,
      required String accountScope,
      required String providerCalendarId,
      required String displayName,
      required bool enabled,
      required String stateCode,
      Value<int?> lastSeenAtMicros,
      required String payloadJson,
      Value<int> rowid,
    });
typedef $$CalendarSourcesTableUpdateCompanionBuilder =
    CalendarSourcesCompanion Function({
      Value<String> id,
      Value<String> providerId,
      Value<String> accountScope,
      Value<String> providerCalendarId,
      Value<String> displayName,
      Value<bool> enabled,
      Value<String> stateCode,
      Value<int?> lastSeenAtMicros,
      Value<String> payloadJson,
      Value<int> rowid,
    });

final class $$CalendarSourcesTableReferences
    extends
        BaseReferences<
          _$TogetherFoundationDatabase,
          $CalendarSourcesTable,
          CalendarSourceRow
        > {
  $$CalendarSourcesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$OccasionsTable, List<OccasionRow>>
  _occasionsRefsTable(_$TogetherFoundationDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.occasions,
        aliasName: 'calendar_sources__id__occasions__source_id',
      );

  $$OccasionsTableProcessedTableManager get occasionsRefs {
    final manager = $$OccasionsTableTableManager(
      $_db,
      $_db.occasions,
    ).filter((f) => f.sourceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_occasionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CalendarSourcesTableFilterComposer
    extends Composer<_$TogetherFoundationDatabase, $CalendarSourcesTable> {
  $$CalendarSourcesTableFilterComposer({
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

  ColumnFilters<String> get providerId => $composableBuilder(
    column: $table.providerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountScope => $composableBuilder(
    column: $table.accountScope,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get providerCalendarId => $composableBuilder(
    column: $table.providerCalendarId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stateCode => $composableBuilder(
    column: $table.stateCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastSeenAtMicros => $composableBuilder(
    column: $table.lastSeenAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> occasionsRefs(
    Expression<bool> Function($$OccasionsTableFilterComposer f) f,
  ) {
    final $$OccasionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.occasions,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OccasionsTableFilterComposer(
            $db: $db,
            $table: $db.occasions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CalendarSourcesTableOrderingComposer
    extends Composer<_$TogetherFoundationDatabase, $CalendarSourcesTable> {
  $$CalendarSourcesTableOrderingComposer({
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

  ColumnOrderings<String> get providerId => $composableBuilder(
    column: $table.providerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountScope => $composableBuilder(
    column: $table.accountScope,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get providerCalendarId => $composableBuilder(
    column: $table.providerCalendarId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stateCode => $composableBuilder(
    column: $table.stateCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastSeenAtMicros => $composableBuilder(
    column: $table.lastSeenAtMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CalendarSourcesTableAnnotationComposer
    extends Composer<_$TogetherFoundationDatabase, $CalendarSourcesTable> {
  $$CalendarSourcesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get providerId => $composableBuilder(
    column: $table.providerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get accountScope => $composableBuilder(
    column: $table.accountScope,
    builder: (column) => column,
  );

  GeneratedColumn<String> get providerCalendarId => $composableBuilder(
    column: $table.providerCalendarId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<String> get stateCode =>
      $composableBuilder(column: $table.stateCode, builder: (column) => column);

  GeneratedColumn<int> get lastSeenAtMicros => $composableBuilder(
    column: $table.lastSeenAtMicros,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  Expression<T> occasionsRefs<T extends Object>(
    Expression<T> Function($$OccasionsTableAnnotationComposer a) f,
  ) {
    final $$OccasionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.occasions,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OccasionsTableAnnotationComposer(
            $db: $db,
            $table: $db.occasions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CalendarSourcesTableTableManager
    extends
        RootTableManager<
          _$TogetherFoundationDatabase,
          $CalendarSourcesTable,
          CalendarSourceRow,
          $$CalendarSourcesTableFilterComposer,
          $$CalendarSourcesTableOrderingComposer,
          $$CalendarSourcesTableAnnotationComposer,
          $$CalendarSourcesTableCreateCompanionBuilder,
          $$CalendarSourcesTableUpdateCompanionBuilder,
          (CalendarSourceRow, $$CalendarSourcesTableReferences),
          CalendarSourceRow,
          PrefetchHooks Function({bool occasionsRefs})
        > {
  $$CalendarSourcesTableTableManager(
    _$TogetherFoundationDatabase db,
    $CalendarSourcesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CalendarSourcesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CalendarSourcesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CalendarSourcesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> providerId = const Value.absent(),
                Value<String> accountScope = const Value.absent(),
                Value<String> providerCalendarId = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<String> stateCode = const Value.absent(),
                Value<int?> lastSeenAtMicros = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CalendarSourcesCompanion(
                id: id,
                providerId: providerId,
                accountScope: accountScope,
                providerCalendarId: providerCalendarId,
                displayName: displayName,
                enabled: enabled,
                stateCode: stateCode,
                lastSeenAtMicros: lastSeenAtMicros,
                payloadJson: payloadJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String providerId,
                required String accountScope,
                required String providerCalendarId,
                required String displayName,
                required bool enabled,
                required String stateCode,
                Value<int?> lastSeenAtMicros = const Value.absent(),
                required String payloadJson,
                Value<int> rowid = const Value.absent(),
              }) => CalendarSourcesCompanion.insert(
                id: id,
                providerId: providerId,
                accountScope: accountScope,
                providerCalendarId: providerCalendarId,
                displayName: displayName,
                enabled: enabled,
                stateCode: stateCode,
                lastSeenAtMicros: lastSeenAtMicros,
                payloadJson: payloadJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CalendarSourcesTable, CalendarSourceRow>(table),
                  $$CalendarSourcesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({occasionsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (occasionsRefs) db.occasions],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (occasionsRefs)
                    await $_getPrefetchedDataByColumns<
                      CalendarSourceRow,
                      $CalendarSourcesTable,
                      OccasionRow,
                      $OccasionsTable
                    >(
                      currentTable: table,
                      referencedTable: $$CalendarSourcesTableReferences
                          ._occasionsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$CalendarSourcesTableReferences(
                            db,
                            table,
                            p0,
                          ).occasionsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'source_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CalendarSourcesTableProcessedTableManager =
    ProcessedTableManager<
      _$TogetherFoundationDatabase,
      $CalendarSourcesTable,
      CalendarSourceRow,
      $$CalendarSourcesTableFilterComposer,
      $$CalendarSourcesTableOrderingComposer,
      $$CalendarSourcesTableAnnotationComposer,
      $$CalendarSourcesTableCreateCompanionBuilder,
      $$CalendarSourcesTableUpdateCompanionBuilder,
      (CalendarSourceRow, $$CalendarSourcesTableReferences),
      CalendarSourceRow,
      PrefetchHooks Function({bool occasionsRefs})
    >;
typedef $$OccasionsTableCreateCompanionBuilder = OccasionsCompanion Function({
  required String id,
  required String title,
  required String date,
  required String originCode,
  Value<String?> time,
  Value<String?> timeZoneId,
  Value<String?> sourceId,
  Value<String?> externalStableKey,
  required String payloadJson,
  Value<int> rowid,
});
typedef $$OccasionsTableUpdateCompanionBuilder = OccasionsCompanion Function({
  Value<String> id,
  Value<String> title,
  Value<String> date,
  Value<String> originCode,
  Value<String?> time,
  Value<String?> timeZoneId,
  Value<String?> sourceId,
  Value<String?> externalStableKey,
  Value<String> payloadJson,
  Value<int> rowid,
});

final class $$OccasionsTableReferences
    extends
        BaseReferences<
          _$TogetherFoundationDatabase,
          $OccasionsTable,
          OccasionRow
        > {
  $$OccasionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CalendarSourcesTable _sourceIdTable(
    _$TogetherFoundationDatabase db,
  ) => db.calendarSources.createAlias(
    'occasions__source_id__calendar_sources__id',
  );

  $$CalendarSourcesTableProcessedTableManager? get sourceId {
    final $_column = $_itemColumn<String>('source_id');
    if ($_column == null) return null;
    final manager = $$CalendarSourcesTableTableManager(
      $_db,
      $_db.calendarSources,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sourceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$MomentPlansTable, List<MomentPlanRow>>
  _momentPlansRefsTable(_$TogetherFoundationDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.momentPlans,
        aliasName: 'occasions__id__moment_plans__occasion_id',
      );

  $$MomentPlansTableProcessedTableManager get momentPlansRefs {
    final manager = $$MomentPlansTableTableManager(
      $_db,
      $_db.momentPlans,
    ).filter((f) => f.occasionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_momentPlansRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $ReminderDefinitionsTable,
    List<ReminderDefinitionRow>
  >
  _reminderDefinitionsRefsTable(_$TogetherFoundationDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.reminderDefinitions,
        aliasName: 'occasions__id__reminder_definitions__occasion_id',
      );

  $$ReminderDefinitionsTableProcessedTableManager get reminderDefinitionsRefs {
    final manager = $$ReminderDefinitionsTableTableManager(
      $_db,
      $_db.reminderDefinitions,
    ).filter((f) => f.occasionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _reminderDefinitionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$OccasionsTableFilterComposer
    extends Composer<_$TogetherFoundationDatabase, $OccasionsTable> {
  $$OccasionsTableFilterComposer({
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

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originCode => $composableBuilder(
    column: $table.originCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get time => $composableBuilder(
    column: $table.time,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeZoneId => $composableBuilder(
    column: $table.timeZoneId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get externalStableKey => $composableBuilder(
    column: $table.externalStableKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  $$CalendarSourcesTableFilterComposer get sourceId {
    final $$CalendarSourcesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.calendarSources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CalendarSourcesTableFilterComposer(
            $db: $db,
            $table: $db.calendarSources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> momentPlansRefs(
    Expression<bool> Function($$MomentPlansTableFilterComposer f) f,
  ) {
    final $$MomentPlansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.momentPlans,
      getReferencedColumn: (t) => t.occasionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MomentPlansTableFilterComposer(
            $db: $db,
            $table: $db.momentPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> reminderDefinitionsRefs(
    Expression<bool> Function($$ReminderDefinitionsTableFilterComposer f) f,
  ) {
    final $$ReminderDefinitionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reminderDefinitions,
      getReferencedColumn: (t) => t.occasionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReminderDefinitionsTableFilterComposer(
            $db: $db,
            $table: $db.reminderDefinitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$OccasionsTableOrderingComposer
    extends Composer<_$TogetherFoundationDatabase, $OccasionsTable> {
  $$OccasionsTableOrderingComposer({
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

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originCode => $composableBuilder(
    column: $table.originCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get time => $composableBuilder(
    column: $table.time,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeZoneId => $composableBuilder(
    column: $table.timeZoneId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get externalStableKey => $composableBuilder(
    column: $table.externalStableKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  $$CalendarSourcesTableOrderingComposer get sourceId {
    final $$CalendarSourcesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.calendarSources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CalendarSourcesTableOrderingComposer(
            $db: $db,
            $table: $db.calendarSources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OccasionsTableAnnotationComposer
    extends Composer<_$TogetherFoundationDatabase, $OccasionsTable> {
  $$OccasionsTableAnnotationComposer({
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

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get originCode => $composableBuilder(
    column: $table.originCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get time =>
      $composableBuilder(column: $table.time, builder: (column) => column);

  GeneratedColumn<String> get timeZoneId => $composableBuilder(
    column: $table.timeZoneId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get externalStableKey => $composableBuilder(
    column: $table.externalStableKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  $$CalendarSourcesTableAnnotationComposer get sourceId {
    final $$CalendarSourcesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.calendarSources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CalendarSourcesTableAnnotationComposer(
            $db: $db,
            $table: $db.calendarSources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> momentPlansRefs<T extends Object>(
    Expression<T> Function($$MomentPlansTableAnnotationComposer a) f,
  ) {
    final $$MomentPlansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.momentPlans,
      getReferencedColumn: (t) => t.occasionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MomentPlansTableAnnotationComposer(
            $db: $db,
            $table: $db.momentPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> reminderDefinitionsRefs<T extends Object>(
    Expression<T> Function($$ReminderDefinitionsTableAnnotationComposer a) f,
  ) {
    final $$ReminderDefinitionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.reminderDefinitions,
          getReferencedColumn: (t) => t.occasionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ReminderDefinitionsTableAnnotationComposer(
                $db: $db,
                $table: $db.reminderDefinitions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$OccasionsTableTableManager
    extends
        RootTableManager<
          _$TogetherFoundationDatabase,
          $OccasionsTable,
          OccasionRow,
          $$OccasionsTableFilterComposer,
          $$OccasionsTableOrderingComposer,
          $$OccasionsTableAnnotationComposer,
          $$OccasionsTableCreateCompanionBuilder,
          $$OccasionsTableUpdateCompanionBuilder,
          (OccasionRow, $$OccasionsTableReferences),
          OccasionRow,
          PrefetchHooks Function({
            bool sourceId,
            bool momentPlansRefs,
            bool reminderDefinitionsRefs,
          })
        > {
  $$OccasionsTableTableManager(
    _$TogetherFoundationDatabase db,
    $OccasionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OccasionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OccasionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OccasionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String> originCode = const Value.absent(),
                Value<String?> time = const Value.absent(),
                Value<String?> timeZoneId = const Value.absent(),
                Value<String?> sourceId = const Value.absent(),
                Value<String?> externalStableKey = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OccasionsCompanion(
                id: id,
                title: title,
                date: date,
                originCode: originCode,
                time: time,
                timeZoneId: timeZoneId,
                sourceId: sourceId,
                externalStableKey: externalStableKey,
                payloadJson: payloadJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String date,
                required String originCode,
                Value<String?> time = const Value.absent(),
                Value<String?> timeZoneId = const Value.absent(),
                Value<String?> sourceId = const Value.absent(),
                Value<String?> externalStableKey = const Value.absent(),
                required String payloadJson,
                Value<int> rowid = const Value.absent(),
              }) => OccasionsCompanion.insert(
                id: id,
                title: title,
                date: date,
                originCode: originCode,
                time: time,
                timeZoneId: timeZoneId,
                sourceId: sourceId,
                externalStableKey: externalStableKey,
                payloadJson: payloadJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OccasionsTable, OccasionRow>(table),
                  $$OccasionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                sourceId = false,
                momentPlansRefs = false,
                reminderDefinitionsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (momentPlansRefs) db.momentPlans,
                    if (reminderDefinitionsRefs) db.reminderDefinitions,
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
                        if (sourceId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.sourceId,
                            referencedTable: $$OccasionsTableReferences
                                ._sourceIdTable(db),
                            referencedColumn: $$OccasionsTableReferences
                                ._sourceIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (momentPlansRefs)
                        await $_getPrefetchedDataByColumns<
                          OccasionRow,
                          $OccasionsTable,
                          MomentPlanRow,
                          $MomentPlansTable
                        >(
                          currentTable: table,
                          referencedTable: $$OccasionsTableReferences
                              ._momentPlansRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$OccasionsTableReferences(
                                db,
                                table,
                                p0,
                              ).momentPlansRefs,
                          currentColumn: 'id',
                          referencedColumn: 'occasion_id',
                          typedResults: items,
                        ),
                      if (reminderDefinitionsRefs)
                        await $_getPrefetchedDataByColumns<
                          OccasionRow,
                          $OccasionsTable,
                          ReminderDefinitionRow,
                          $ReminderDefinitionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$OccasionsTableReferences
                              ._reminderDefinitionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$OccasionsTableReferences(
                                db,
                                table,
                                p0,
                              ).reminderDefinitionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'occasion_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$OccasionsTableProcessedTableManager =
    ProcessedTableManager<
      _$TogetherFoundationDatabase,
      $OccasionsTable,
      OccasionRow,
      $$OccasionsTableFilterComposer,
      $$OccasionsTableOrderingComposer,
      $$OccasionsTableAnnotationComposer,
      $$OccasionsTableCreateCompanionBuilder,
      $$OccasionsTableUpdateCompanionBuilder,
      (OccasionRow, $$OccasionsTableReferences),
      OccasionRow,
      PrefetchHooks Function({
        bool sourceId,
        bool momentPlansRefs,
        bool reminderDefinitionsRefs,
      })
    >;
typedef $$MomentPlansTableCreateCompanionBuilder =
    MomentPlansCompanion Function({
      required String id,
      required String title,
      required String statusCode,
      Value<String?> planTypeCode,
      Value<String?> specialPlanCategoryCode,
      required String anchorKindCode,
      Value<String?> anchorDate,
      Value<String?> anchorTime,
      Value<String?> anchorTimeZoneId,
      Value<String?> occasionId,
      required int createdAtMicros,
      required int modifiedAtMicros,
      required String payloadJson,
      Value<int> rowid,
    });
typedef $$MomentPlansTableUpdateCompanionBuilder =
    MomentPlansCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String> statusCode,
      Value<String?> planTypeCode,
      Value<String?> specialPlanCategoryCode,
      Value<String> anchorKindCode,
      Value<String?> anchorDate,
      Value<String?> anchorTime,
      Value<String?> anchorTimeZoneId,
      Value<String?> occasionId,
      Value<int> createdAtMicros,
      Value<int> modifiedAtMicros,
      Value<String> payloadJson,
      Value<int> rowid,
    });

final class $$MomentPlansTableReferences
    extends
        BaseReferences<
          _$TogetherFoundationDatabase,
          $MomentPlansTable,
          MomentPlanRow
        > {
  $$MomentPlansTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $OccasionsTable _occasionIdTable(_$TogetherFoundationDatabase db) =>
      db.occasions.createAlias('moment_plans__occasion_id__occasions__id');

  $$OccasionsTableProcessedTableManager? get occasionId {
    final $_column = $_itemColumn<String>('occasion_id');
    if ($_column == null) return null;
    final manager = $$OccasionsTableTableManager(
      $_db,
      $_db.occasions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_occasionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$PlanMilestonesTable, List<PlanMilestoneRow>>
  _planMilestonesRefsTable(_$TogetherFoundationDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.planMilestones,
        aliasName: 'moment_plans__id__plan_milestones__plan_id',
      );

  $$PlanMilestonesTableProcessedTableManager get planMilestonesRefs {
    final manager = $$PlanMilestonesTableTableManager(
      $_db,
      $_db.planMilestones,
    ).filter((f) => f.planId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_planMilestonesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PlanStepsTable, List<PlanStepRow>>
  _planStepsRefsTable(_$TogetherFoundationDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.planSteps,
        aliasName: 'moment_plans__id__plan_steps__plan_id',
      );

  $$PlanStepsTableProcessedTableManager get planStepsRefs {
    final manager = $$PlanStepsTableTableManager(
      $_db,
      $_db.planSteps,
    ).filter((f) => f.planId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_planStepsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $PlanMilestoneTaskAssociationsTable,
    List<PlanMilestoneTaskAssociationRow>
  >
  _planMilestoneTaskAssociationsRefsTable(_$TogetherFoundationDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.planMilestoneTaskAssociations,
        aliasName: 'moment_plans__id__plan_milestone_task_links__plan_id',
      );

  $$PlanMilestoneTaskAssociationsTableProcessedTableManager
  get planMilestoneTaskAssociationsRefs {
    final manager = $$PlanMilestoneTaskAssociationsTableTableManager(
      $_db,
      $_db.planMilestoneTaskAssociations,
    ).filter((f) => f.planId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _planMilestoneTaskAssociationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $PlanStepDependenciesTable,
    List<PlanStepDependencyRow>
  >
  _planStepDependenciesRefsTable(_$TogetherFoundationDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.planStepDependencies,
        aliasName: 'moment_plans__id__plan_step_dependencies__plan_id',
      );

  $$PlanStepDependenciesTableProcessedTableManager
  get planStepDependenciesRefs {
    final manager = $$PlanStepDependenciesTableTableManager(
      $_db,
      $_db.planStepDependencies,
    ).filter((f) => f.planId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _planStepDependenciesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $PlanStepScheduleRevisionsTable,
    List<PlanStepScheduleRevisionRow>
  >
  _planStepScheduleRevisionsRefsTable(_$TogetherFoundationDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.planStepScheduleRevisions,
        aliasName: 'moment_plans__id__plan_step_schedule_revisions__plan_id',
      );

  $$PlanStepScheduleRevisionsTableProcessedTableManager
  get planStepScheduleRevisionsRefs {
    final manager = $$PlanStepScheduleRevisionsTableTableManager(
      $_db,
      $_db.planStepScheduleRevisions,
    ).filter((f) => f.planId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _planStepScheduleRevisionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PlanBudgetsTable, List<PlanBudgetRow>>
  _planBudgetsRefsTable(_$TogetherFoundationDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.planBudgets,
        aliasName: 'moment_plans__id__plan_budgets__plan_id',
      );

  $$PlanBudgetsTableProcessedTableManager get planBudgetsRefs {
    final manager = $$PlanBudgetsTableTableManager(
      $_db,
      $_db.planBudgets,
    ).filter((f) => f.planId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_planBudgetsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PlanExpensesTable, List<PlanExpenseRow>>
  _planExpensesRefsTable(_$TogetherFoundationDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.planExpenses,
        aliasName: 'moment_plans__id__plan_expenses__plan_id',
      );

  $$PlanExpensesTableProcessedTableManager get planExpensesRefs {
    final manager = $$PlanExpensesTableTableManager(
      $_db,
      $_db.planExpenses,
    ).filter((f) => f.planId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_planExpensesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MomentPlansTableFilterComposer
    extends Composer<_$TogetherFoundationDatabase, $MomentPlansTable> {
  $$MomentPlansTableFilterComposer({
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

  ColumnFilters<String> get statusCode => $composableBuilder(
    column: $table.statusCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get planTypeCode => $composableBuilder(
    column: $table.planTypeCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get specialPlanCategoryCode => $composableBuilder(
    column: $table.specialPlanCategoryCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get anchorKindCode => $composableBuilder(
    column: $table.anchorKindCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get anchorDate => $composableBuilder(
    column: $table.anchorDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get anchorTime => $composableBuilder(
    column: $table.anchorTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get anchorTimeZoneId => $composableBuilder(
    column: $table.anchorTimeZoneId,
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

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  $$OccasionsTableFilterComposer get occasionId {
    final $$OccasionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.occasionId,
      referencedTable: $db.occasions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OccasionsTableFilterComposer(
            $db: $db,
            $table: $db.occasions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> planMilestonesRefs(
    Expression<bool> Function($$PlanMilestonesTableFilterComposer f) f,
  ) {
    final $$PlanMilestonesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planMilestones,
      getReferencedColumn: (t) => t.planId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanMilestonesTableFilterComposer(
            $db: $db,
            $table: $db.planMilestones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> planStepsRefs(
    Expression<bool> Function($$PlanStepsTableFilterComposer f) f,
  ) {
    final $$PlanStepsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planSteps,
      getReferencedColumn: (t) => t.planId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanStepsTableFilterComposer(
            $db: $db,
            $table: $db.planSteps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> planMilestoneTaskAssociationsRefs(
    Expression<bool> Function(
      $$PlanMilestoneTaskAssociationsTableFilterComposer f,
    )
    f,
  ) {
    final $$PlanMilestoneTaskAssociationsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.planMilestoneTaskAssociations,
          getReferencedColumn: (t) => t.planId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PlanMilestoneTaskAssociationsTableFilterComposer(
                $db: $db,
                $table: $db.planMilestoneTaskAssociations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> planStepDependenciesRefs(
    Expression<bool> Function($$PlanStepDependenciesTableFilterComposer f) f,
  ) {
    final $$PlanStepDependenciesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planStepDependencies,
      getReferencedColumn: (t) => t.planId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanStepDependenciesTableFilterComposer(
            $db: $db,
            $table: $db.planStepDependencies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> planStepScheduleRevisionsRefs(
    Expression<bool> Function($$PlanStepScheduleRevisionsTableFilterComposer f)
    f,
  ) {
    final $$PlanStepScheduleRevisionsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.planStepScheduleRevisions,
          getReferencedColumn: (t) => t.planId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PlanStepScheduleRevisionsTableFilterComposer(
                $db: $db,
                $table: $db.planStepScheduleRevisions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> planBudgetsRefs(
    Expression<bool> Function($$PlanBudgetsTableFilterComposer f) f,
  ) {
    final $$PlanBudgetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planBudgets,
      getReferencedColumn: (t) => t.planId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanBudgetsTableFilterComposer(
            $db: $db,
            $table: $db.planBudgets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> planExpensesRefs(
    Expression<bool> Function($$PlanExpensesTableFilterComposer f) f,
  ) {
    final $$PlanExpensesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planExpenses,
      getReferencedColumn: (t) => t.planId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanExpensesTableFilterComposer(
            $db: $db,
            $table: $db.planExpenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MomentPlansTableOrderingComposer
    extends Composer<_$TogetherFoundationDatabase, $MomentPlansTable> {
  $$MomentPlansTableOrderingComposer({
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

  ColumnOrderings<String> get statusCode => $composableBuilder(
    column: $table.statusCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get planTypeCode => $composableBuilder(
    column: $table.planTypeCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get specialPlanCategoryCode => $composableBuilder(
    column: $table.specialPlanCategoryCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get anchorKindCode => $composableBuilder(
    column: $table.anchorKindCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get anchorDate => $composableBuilder(
    column: $table.anchorDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get anchorTime => $composableBuilder(
    column: $table.anchorTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get anchorTimeZoneId => $composableBuilder(
    column: $table.anchorTimeZoneId,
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

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  $$OccasionsTableOrderingComposer get occasionId {
    final $$OccasionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.occasionId,
      referencedTable: $db.occasions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OccasionsTableOrderingComposer(
            $db: $db,
            $table: $db.occasions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MomentPlansTableAnnotationComposer
    extends Composer<_$TogetherFoundationDatabase, $MomentPlansTable> {
  $$MomentPlansTableAnnotationComposer({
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

  GeneratedColumn<String> get statusCode => $composableBuilder(
    column: $table.statusCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get planTypeCode => $composableBuilder(
    column: $table.planTypeCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get specialPlanCategoryCode => $composableBuilder(
    column: $table.specialPlanCategoryCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get anchorKindCode => $composableBuilder(
    column: $table.anchorKindCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get anchorDate => $composableBuilder(
    column: $table.anchorDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get anchorTime => $composableBuilder(
    column: $table.anchorTime,
    builder: (column) => column,
  );

  GeneratedColumn<String> get anchorTimeZoneId => $composableBuilder(
    column: $table.anchorTimeZoneId,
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

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  $$OccasionsTableAnnotationComposer get occasionId {
    final $$OccasionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.occasionId,
      referencedTable: $db.occasions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OccasionsTableAnnotationComposer(
            $db: $db,
            $table: $db.occasions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> planMilestonesRefs<T extends Object>(
    Expression<T> Function($$PlanMilestonesTableAnnotationComposer a) f,
  ) {
    final $$PlanMilestonesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planMilestones,
      getReferencedColumn: (t) => t.planId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanMilestonesTableAnnotationComposer(
            $db: $db,
            $table: $db.planMilestones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> planStepsRefs<T extends Object>(
    Expression<T> Function($$PlanStepsTableAnnotationComposer a) f,
  ) {
    final $$PlanStepsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planSteps,
      getReferencedColumn: (t) => t.planId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanStepsTableAnnotationComposer(
            $db: $db,
            $table: $db.planSteps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> planMilestoneTaskAssociationsRefs<T extends Object>(
    Expression<T> Function(
      $$PlanMilestoneTaskAssociationsTableAnnotationComposer a,
    )
    f,
  ) {
    final $$PlanMilestoneTaskAssociationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.planMilestoneTaskAssociations,
          getReferencedColumn: (t) => t.planId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PlanMilestoneTaskAssociationsTableAnnotationComposer(
                $db: $db,
                $table: $db.planMilestoneTaskAssociations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> planStepDependenciesRefs<T extends Object>(
    Expression<T> Function($$PlanStepDependenciesTableAnnotationComposer a) f,
  ) {
    final $$PlanStepDependenciesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.planStepDependencies,
          getReferencedColumn: (t) => t.planId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PlanStepDependenciesTableAnnotationComposer(
                $db: $db,
                $table: $db.planStepDependencies,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> planStepScheduleRevisionsRefs<T extends Object>(
    Expression<T> Function($$PlanStepScheduleRevisionsTableAnnotationComposer a)
    f,
  ) {
    final $$PlanStepScheduleRevisionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.planStepScheduleRevisions,
          getReferencedColumn: (t) => t.planId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PlanStepScheduleRevisionsTableAnnotationComposer(
                $db: $db,
                $table: $db.planStepScheduleRevisions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> planBudgetsRefs<T extends Object>(
    Expression<T> Function($$PlanBudgetsTableAnnotationComposer a) f,
  ) {
    final $$PlanBudgetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planBudgets,
      getReferencedColumn: (t) => t.planId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanBudgetsTableAnnotationComposer(
            $db: $db,
            $table: $db.planBudgets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> planExpensesRefs<T extends Object>(
    Expression<T> Function($$PlanExpensesTableAnnotationComposer a) f,
  ) {
    final $$PlanExpensesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planExpenses,
      getReferencedColumn: (t) => t.planId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanExpensesTableAnnotationComposer(
            $db: $db,
            $table: $db.planExpenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MomentPlansTableTableManager
    extends
        RootTableManager<
          _$TogetherFoundationDatabase,
          $MomentPlansTable,
          MomentPlanRow,
          $$MomentPlansTableFilterComposer,
          $$MomentPlansTableOrderingComposer,
          $$MomentPlansTableAnnotationComposer,
          $$MomentPlansTableCreateCompanionBuilder,
          $$MomentPlansTableUpdateCompanionBuilder,
          (MomentPlanRow, $$MomentPlansTableReferences),
          MomentPlanRow,
          PrefetchHooks Function({
            bool occasionId,
            bool planMilestonesRefs,
            bool planStepsRefs,
            bool planMilestoneTaskAssociationsRefs,
            bool planStepDependenciesRefs,
            bool planStepScheduleRevisionsRefs,
            bool planBudgetsRefs,
            bool planExpensesRefs,
          })
        > {
  $$MomentPlansTableTableManager(
    _$TogetherFoundationDatabase db,
    $MomentPlansTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MomentPlansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MomentPlansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MomentPlansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> statusCode = const Value.absent(),
                Value<String?> planTypeCode = const Value.absent(),
                Value<String?> specialPlanCategoryCode = const Value.absent(),
                Value<String> anchorKindCode = const Value.absent(),
                Value<String?> anchorDate = const Value.absent(),
                Value<String?> anchorTime = const Value.absent(),
                Value<String?> anchorTimeZoneId = const Value.absent(),
                Value<String?> occasionId = const Value.absent(),
                Value<int> createdAtMicros = const Value.absent(),
                Value<int> modifiedAtMicros = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MomentPlansCompanion(
                id: id,
                title: title,
                statusCode: statusCode,
                planTypeCode: planTypeCode,
                specialPlanCategoryCode: specialPlanCategoryCode,
                anchorKindCode: anchorKindCode,
                anchorDate: anchorDate,
                anchorTime: anchorTime,
                anchorTimeZoneId: anchorTimeZoneId,
                occasionId: occasionId,
                createdAtMicros: createdAtMicros,
                modifiedAtMicros: modifiedAtMicros,
                payloadJson: payloadJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String statusCode,
                Value<String?> planTypeCode = const Value.absent(),
                Value<String?> specialPlanCategoryCode = const Value.absent(),
                required String anchorKindCode,
                Value<String?> anchorDate = const Value.absent(),
                Value<String?> anchorTime = const Value.absent(),
                Value<String?> anchorTimeZoneId = const Value.absent(),
                Value<String?> occasionId = const Value.absent(),
                required int createdAtMicros,
                required int modifiedAtMicros,
                required String payloadJson,
                Value<int> rowid = const Value.absent(),
              }) => MomentPlansCompanion.insert(
                id: id,
                title: title,
                statusCode: statusCode,
                planTypeCode: planTypeCode,
                specialPlanCategoryCode: specialPlanCategoryCode,
                anchorKindCode: anchorKindCode,
                anchorDate: anchorDate,
                anchorTime: anchorTime,
                anchorTimeZoneId: anchorTimeZoneId,
                occasionId: occasionId,
                createdAtMicros: createdAtMicros,
                modifiedAtMicros: modifiedAtMicros,
                payloadJson: payloadJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MomentPlansTable, MomentPlanRow>(table),
                  $$MomentPlansTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                occasionId = false,
                planMilestonesRefs = false,
                planStepsRefs = false,
                planMilestoneTaskAssociationsRefs = false,
                planStepDependenciesRefs = false,
                planStepScheduleRevisionsRefs = false,
                planBudgetsRefs = false,
                planExpensesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (planMilestonesRefs) db.planMilestones,
                    if (planStepsRefs) db.planSteps,
                    if (planMilestoneTaskAssociationsRefs)
                      db.planMilestoneTaskAssociations,
                    if (planStepDependenciesRefs) db.planStepDependencies,
                    if (planStepScheduleRevisionsRefs)
                      db.planStepScheduleRevisions,
                    if (planBudgetsRefs) db.planBudgets,
                    if (planExpensesRefs) db.planExpenses,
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
                        if (occasionId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.occasionId,
                            referencedTable: $$MomentPlansTableReferences
                                ._occasionIdTable(db),
                            referencedColumn: $$MomentPlansTableReferences
                                ._occasionIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (planMilestonesRefs)
                        await $_getPrefetchedDataByColumns<
                          MomentPlanRow,
                          $MomentPlansTable,
                          PlanMilestoneRow,
                          $PlanMilestonesTable
                        >(
                          currentTable: table,
                          referencedTable: $$MomentPlansTableReferences
                              ._planMilestonesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MomentPlansTableReferences(
                                db,
                                table,
                                p0,
                              ).planMilestonesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'plan_id',
                          typedResults: items,
                        ),
                      if (planStepsRefs)
                        await $_getPrefetchedDataByColumns<
                          MomentPlanRow,
                          $MomentPlansTable,
                          PlanStepRow,
                          $PlanStepsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MomentPlansTableReferences
                              ._planStepsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MomentPlansTableReferences(
                                db,
                                table,
                                p0,
                              ).planStepsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'plan_id',
                          typedResults: items,
                        ),
                      if (planMilestoneTaskAssociationsRefs)
                        await $_getPrefetchedDataByColumns<
                          MomentPlanRow,
                          $MomentPlansTable,
                          PlanMilestoneTaskAssociationRow,
                          $PlanMilestoneTaskAssociationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MomentPlansTableReferences
                              ._planMilestoneTaskAssociationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MomentPlansTableReferences(
                                db,
                                table,
                                p0,
                              ).planMilestoneTaskAssociationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'plan_id',
                          typedResults: items,
                        ),
                      if (planStepDependenciesRefs)
                        await $_getPrefetchedDataByColumns<
                          MomentPlanRow,
                          $MomentPlansTable,
                          PlanStepDependencyRow,
                          $PlanStepDependenciesTable
                        >(
                          currentTable: table,
                          referencedTable: $$MomentPlansTableReferences
                              ._planStepDependenciesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MomentPlansTableReferences(
                                db,
                                table,
                                p0,
                              ).planStepDependenciesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'plan_id',
                          typedResults: items,
                        ),
                      if (planStepScheduleRevisionsRefs)
                        await $_getPrefetchedDataByColumns<
                          MomentPlanRow,
                          $MomentPlansTable,
                          PlanStepScheduleRevisionRow,
                          $PlanStepScheduleRevisionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MomentPlansTableReferences
                              ._planStepScheduleRevisionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MomentPlansTableReferences(
                                db,
                                table,
                                p0,
                              ).planStepScheduleRevisionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'plan_id',
                          typedResults: items,
                        ),
                      if (planBudgetsRefs)
                        await $_getPrefetchedDataByColumns<
                          MomentPlanRow,
                          $MomentPlansTable,
                          PlanBudgetRow,
                          $PlanBudgetsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MomentPlansTableReferences
                              ._planBudgetsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MomentPlansTableReferences(
                                db,
                                table,
                                p0,
                              ).planBudgetsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'plan_id',
                          typedResults: items,
                        ),
                      if (planExpensesRefs)
                        await $_getPrefetchedDataByColumns<
                          MomentPlanRow,
                          $MomentPlansTable,
                          PlanExpenseRow,
                          $PlanExpensesTable
                        >(
                          currentTable: table,
                          referencedTable: $$MomentPlansTableReferences
                              ._planExpensesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MomentPlansTableReferences(
                                db,
                                table,
                                p0,
                              ).planExpensesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'plan_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$MomentPlansTableProcessedTableManager =
    ProcessedTableManager<
      _$TogetherFoundationDatabase,
      $MomentPlansTable,
      MomentPlanRow,
      $$MomentPlansTableFilterComposer,
      $$MomentPlansTableOrderingComposer,
      $$MomentPlansTableAnnotationComposer,
      $$MomentPlansTableCreateCompanionBuilder,
      $$MomentPlansTableUpdateCompanionBuilder,
      (MomentPlanRow, $$MomentPlansTableReferences),
      MomentPlanRow,
      PrefetchHooks Function({
        bool occasionId,
        bool planMilestonesRefs,
        bool planStepsRefs,
        bool planMilestoneTaskAssociationsRefs,
        bool planStepDependenciesRefs,
        bool planStepScheduleRevisionsRefs,
        bool planBudgetsRefs,
        bool planExpensesRefs,
      })
    >;
typedef $$PlanMilestonesTableCreateCompanionBuilder =
    PlanMilestonesCompanion Function({
      required String id,
      required String planId,
      required String name,
      Value<String?> targetDate,
      Value<String?> notes,
      required String statusCode,
      required int createdAtMicros,
      required int updatedAtMicros,
      required String payloadJson,
      Value<int> rowid,
    });
typedef $$PlanMilestonesTableUpdateCompanionBuilder =
    PlanMilestonesCompanion Function({
      Value<String> id,
      Value<String> planId,
      Value<String> name,
      Value<String?> targetDate,
      Value<String?> notes,
      Value<String> statusCode,
      Value<int> createdAtMicros,
      Value<int> updatedAtMicros,
      Value<String> payloadJson,
      Value<int> rowid,
    });

final class $$PlanMilestonesTableReferences
    extends
        BaseReferences<
          _$TogetherFoundationDatabase,
          $PlanMilestonesTable,
          PlanMilestoneRow
        > {
  $$PlanMilestonesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MomentPlansTable _planIdTable(_$TogetherFoundationDatabase db) =>
      db.momentPlans.createAlias('plan_milestones__plan_id__moment_plans__id');

  $$MomentPlansTableProcessedTableManager get planId {
    final $_column = $_itemColumn<String>('plan_id')!;

    final manager = $$MomentPlansTableTableManager(
      $_db,
      $_db.momentPlans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_planIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $PlanMilestoneEventsTable,
    List<PlanMilestoneEventRow>
  >
  _planMilestoneEventsRefsTable(_$TogetherFoundationDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.planMilestoneEvents,
        aliasName: 'plan_milestones__id__plan_milestone_events__milestone_id',
      );

  $$PlanMilestoneEventsTableProcessedTableManager get planMilestoneEventsRefs {
    final manager = $$PlanMilestoneEventsTableTableManager(
      $_db,
      $_db.planMilestoneEvents,
    ).filter((f) => f.milestoneId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _planMilestoneEventsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $PlanMilestoneTaskAssociationsTable,
    List<PlanMilestoneTaskAssociationRow>
  >
  _planMilestoneTaskAssociationsRefsTable(_$TogetherFoundationDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.planMilestoneTaskAssociations,
        aliasName:
            'plan_milestones__id__plan_milestone_task_links__milestone_id',
      );

  $$PlanMilestoneTaskAssociationsTableProcessedTableManager
  get planMilestoneTaskAssociationsRefs {
    final manager = $$PlanMilestoneTaskAssociationsTableTableManager(
      $_db,
      $_db.planMilestoneTaskAssociations,
    ).filter((f) => f.milestoneId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _planMilestoneTaskAssociationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PlanMilestonesTableFilterComposer
    extends Composer<_$TogetherFoundationDatabase, $PlanMilestonesTable> {
  $$PlanMilestonesTableFilterComposer({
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

  ColumnFilters<String> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get statusCode => $composableBuilder(
    column: $table.statusCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMicros => $composableBuilder(
    column: $table.updatedAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  $$MomentPlansTableFilterComposer get planId {
    final $$MomentPlansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.momentPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MomentPlansTableFilterComposer(
            $db: $db,
            $table: $db.momentPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> planMilestoneEventsRefs(
    Expression<bool> Function($$PlanMilestoneEventsTableFilterComposer f) f,
  ) {
    final $$PlanMilestoneEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planMilestoneEvents,
      getReferencedColumn: (t) => t.milestoneId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanMilestoneEventsTableFilterComposer(
            $db: $db,
            $table: $db.planMilestoneEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> planMilestoneTaskAssociationsRefs(
    Expression<bool> Function(
      $$PlanMilestoneTaskAssociationsTableFilterComposer f,
    )
    f,
  ) {
    final $$PlanMilestoneTaskAssociationsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.planMilestoneTaskAssociations,
          getReferencedColumn: (t) => t.milestoneId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PlanMilestoneTaskAssociationsTableFilterComposer(
                $db: $db,
                $table: $db.planMilestoneTaskAssociations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$PlanMilestonesTableOrderingComposer
    extends Composer<_$TogetherFoundationDatabase, $PlanMilestonesTable> {
  $$PlanMilestonesTableOrderingComposer({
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

  ColumnOrderings<String> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get statusCode => $composableBuilder(
    column: $table.statusCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMicros => $composableBuilder(
    column: $table.updatedAtMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  $$MomentPlansTableOrderingComposer get planId {
    final $$MomentPlansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.momentPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MomentPlansTableOrderingComposer(
            $db: $db,
            $table: $db.momentPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlanMilestonesTableAnnotationComposer
    extends Composer<_$TogetherFoundationDatabase, $PlanMilestonesTable> {
  $$PlanMilestonesTableAnnotationComposer({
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

  GeneratedColumn<String> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get statusCode => $composableBuilder(
    column: $table.statusCode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMicros => $composableBuilder(
    column: $table.updatedAtMicros,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  $$MomentPlansTableAnnotationComposer get planId {
    final $$MomentPlansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.momentPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MomentPlansTableAnnotationComposer(
            $db: $db,
            $table: $db.momentPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> planMilestoneEventsRefs<T extends Object>(
    Expression<T> Function($$PlanMilestoneEventsTableAnnotationComposer a) f,
  ) {
    final $$PlanMilestoneEventsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.planMilestoneEvents,
          getReferencedColumn: (t) => t.milestoneId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PlanMilestoneEventsTableAnnotationComposer(
                $db: $db,
                $table: $db.planMilestoneEvents,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> planMilestoneTaskAssociationsRefs<T extends Object>(
    Expression<T> Function(
      $$PlanMilestoneTaskAssociationsTableAnnotationComposer a,
    )
    f,
  ) {
    final $$PlanMilestoneTaskAssociationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.planMilestoneTaskAssociations,
          getReferencedColumn: (t) => t.milestoneId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PlanMilestoneTaskAssociationsTableAnnotationComposer(
                $db: $db,
                $table: $db.planMilestoneTaskAssociations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$PlanMilestonesTableTableManager
    extends
        RootTableManager<
          _$TogetherFoundationDatabase,
          $PlanMilestonesTable,
          PlanMilestoneRow,
          $$PlanMilestonesTableFilterComposer,
          $$PlanMilestonesTableOrderingComposer,
          $$PlanMilestonesTableAnnotationComposer,
          $$PlanMilestonesTableCreateCompanionBuilder,
          $$PlanMilestonesTableUpdateCompanionBuilder,
          (PlanMilestoneRow, $$PlanMilestonesTableReferences),
          PlanMilestoneRow,
          PrefetchHooks Function({
            bool planId,
            bool planMilestoneEventsRefs,
            bool planMilestoneTaskAssociationsRefs,
          })
        > {
  $$PlanMilestonesTableTableManager(
    _$TogetherFoundationDatabase db,
    $PlanMilestonesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlanMilestonesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlanMilestonesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlanMilestonesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> planId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> targetDate = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String> statusCode = const Value.absent(),
                Value<int> createdAtMicros = const Value.absent(),
                Value<int> updatedAtMicros = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlanMilestonesCompanion(
                id: id,
                planId: planId,
                name: name,
                targetDate: targetDate,
                notes: notes,
                statusCode: statusCode,
                createdAtMicros: createdAtMicros,
                updatedAtMicros: updatedAtMicros,
                payloadJson: payloadJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String planId,
                required String name,
                Value<String?> targetDate = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                required String statusCode,
                required int createdAtMicros,
                required int updatedAtMicros,
                required String payloadJson,
                Value<int> rowid = const Value.absent(),
              }) => PlanMilestonesCompanion.insert(
                id: id,
                planId: planId,
                name: name,
                targetDate: targetDate,
                notes: notes,
                statusCode: statusCode,
                createdAtMicros: createdAtMicros,
                updatedAtMicros: updatedAtMicros,
                payloadJson: payloadJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlanMilestonesTable, PlanMilestoneRow>(table),
                  $$PlanMilestonesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                planId = false,
                planMilestoneEventsRefs = false,
                planMilestoneTaskAssociationsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (planMilestoneEventsRefs) db.planMilestoneEvents,
                    if (planMilestoneTaskAssociationsRefs)
                      db.planMilestoneTaskAssociations,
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
                        if (planId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.planId,
                            referencedTable: $$PlanMilestonesTableReferences
                                ._planIdTable(db),
                            referencedColumn: $$PlanMilestonesTableReferences
                                ._planIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (planMilestoneEventsRefs)
                        await $_getPrefetchedDataByColumns<
                          PlanMilestoneRow,
                          $PlanMilestonesTable,
                          PlanMilestoneEventRow,
                          $PlanMilestoneEventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PlanMilestonesTableReferences
                              ._planMilestoneEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PlanMilestonesTableReferences(
                                db,
                                table,
                                p0,
                              ).planMilestoneEventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'milestone_id',
                          typedResults: items,
                        ),
                      if (planMilestoneTaskAssociationsRefs)
                        await $_getPrefetchedDataByColumns<
                          PlanMilestoneRow,
                          $PlanMilestonesTable,
                          PlanMilestoneTaskAssociationRow,
                          $PlanMilestoneTaskAssociationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PlanMilestonesTableReferences
                              ._planMilestoneTaskAssociationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PlanMilestonesTableReferences(
                                db,
                                table,
                                p0,
                              ).planMilestoneTaskAssociationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'milestone_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PlanMilestonesTableProcessedTableManager =
    ProcessedTableManager<
      _$TogetherFoundationDatabase,
      $PlanMilestonesTable,
      PlanMilestoneRow,
      $$PlanMilestonesTableFilterComposer,
      $$PlanMilestonesTableOrderingComposer,
      $$PlanMilestonesTableAnnotationComposer,
      $$PlanMilestonesTableCreateCompanionBuilder,
      $$PlanMilestonesTableUpdateCompanionBuilder,
      (PlanMilestoneRow, $$PlanMilestonesTableReferences),
      PlanMilestoneRow,
      PrefetchHooks Function({
        bool planId,
        bool planMilestoneEventsRefs,
        bool planMilestoneTaskAssociationsRefs,
      })
    >;
typedef $$PlanMilestoneEventsTableCreateCompanionBuilder =
    PlanMilestoneEventsCompanion Function({
      required String id,
      required String milestoneId,
      required int sequence,
      required String typeCode,
      required int occurredAtMicros,
      required String payloadJson,
      Value<int> rowid,
    });
typedef $$PlanMilestoneEventsTableUpdateCompanionBuilder =
    PlanMilestoneEventsCompanion Function({
      Value<String> id,
      Value<String> milestoneId,
      Value<int> sequence,
      Value<String> typeCode,
      Value<int> occurredAtMicros,
      Value<String> payloadJson,
      Value<int> rowid,
    });

final class $$PlanMilestoneEventsTableReferences
    extends
        BaseReferences<
          _$TogetherFoundationDatabase,
          $PlanMilestoneEventsTable,
          PlanMilestoneEventRow
        > {
  $$PlanMilestoneEventsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PlanMilestonesTable _milestoneIdTable(
    _$TogetherFoundationDatabase db,
  ) => db.planMilestones.createAlias(
    'plan_milestone_events__milestone_id__plan_milestones__id',
  );

  $$PlanMilestonesTableProcessedTableManager get milestoneId {
    final $_column = $_itemColumn<String>('milestone_id')!;

    final manager = $$PlanMilestonesTableTableManager(
      $_db,
      $_db.planMilestones,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_milestoneIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PlanMilestoneEventsTableFilterComposer
    extends Composer<_$TogetherFoundationDatabase, $PlanMilestoneEventsTable> {
  $$PlanMilestoneEventsTableFilterComposer({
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

  ColumnFilters<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get typeCode => $composableBuilder(
    column: $table.typeCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get occurredAtMicros => $composableBuilder(
    column: $table.occurredAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  $$PlanMilestonesTableFilterComposer get milestoneId {
    final $$PlanMilestonesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.milestoneId,
      referencedTable: $db.planMilestones,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanMilestonesTableFilterComposer(
            $db: $db,
            $table: $db.planMilestones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlanMilestoneEventsTableOrderingComposer
    extends Composer<_$TogetherFoundationDatabase, $PlanMilestoneEventsTable> {
  $$PlanMilestoneEventsTableOrderingComposer({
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

  ColumnOrderings<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get typeCode => $composableBuilder(
    column: $table.typeCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get occurredAtMicros => $composableBuilder(
    column: $table.occurredAtMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  $$PlanMilestonesTableOrderingComposer get milestoneId {
    final $$PlanMilestonesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.milestoneId,
      referencedTable: $db.planMilestones,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanMilestonesTableOrderingComposer(
            $db: $db,
            $table: $db.planMilestones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlanMilestoneEventsTableAnnotationComposer
    extends Composer<_$TogetherFoundationDatabase, $PlanMilestoneEventsTable> {
  $$PlanMilestoneEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get sequence =>
      $composableBuilder(column: $table.sequence, builder: (column) => column);

  GeneratedColumn<String> get typeCode =>
      $composableBuilder(column: $table.typeCode, builder: (column) => column);

  GeneratedColumn<int> get occurredAtMicros => $composableBuilder(
    column: $table.occurredAtMicros,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  $$PlanMilestonesTableAnnotationComposer get milestoneId {
    final $$PlanMilestonesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.milestoneId,
      referencedTable: $db.planMilestones,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanMilestonesTableAnnotationComposer(
            $db: $db,
            $table: $db.planMilestones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlanMilestoneEventsTableTableManager
    extends
        RootTableManager<
          _$TogetherFoundationDatabase,
          $PlanMilestoneEventsTable,
          PlanMilestoneEventRow,
          $$PlanMilestoneEventsTableFilterComposer,
          $$PlanMilestoneEventsTableOrderingComposer,
          $$PlanMilestoneEventsTableAnnotationComposer,
          $$PlanMilestoneEventsTableCreateCompanionBuilder,
          $$PlanMilestoneEventsTableUpdateCompanionBuilder,
          (PlanMilestoneEventRow, $$PlanMilestoneEventsTableReferences),
          PlanMilestoneEventRow,
          PrefetchHooks Function({bool milestoneId})
        > {
  $$PlanMilestoneEventsTableTableManager(
    _$TogetherFoundationDatabase db,
    $PlanMilestoneEventsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlanMilestoneEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlanMilestoneEventsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PlanMilestoneEventsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> milestoneId = const Value.absent(),
                Value<int> sequence = const Value.absent(),
                Value<String> typeCode = const Value.absent(),
                Value<int> occurredAtMicros = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlanMilestoneEventsCompanion(
                id: id,
                milestoneId: milestoneId,
                sequence: sequence,
                typeCode: typeCode,
                occurredAtMicros: occurredAtMicros,
                payloadJson: payloadJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String milestoneId,
                required int sequence,
                required String typeCode,
                required int occurredAtMicros,
                required String payloadJson,
                Value<int> rowid = const Value.absent(),
              }) => PlanMilestoneEventsCompanion.insert(
                id: id,
                milestoneId: milestoneId,
                sequence: sequence,
                typeCode: typeCode,
                occurredAtMicros: occurredAtMicros,
                payloadJson: payloadJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlanMilestoneEventsTable, PlanMilestoneEventRow>(
                    table,
                  ),
                  $$PlanMilestoneEventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({milestoneId = false}) {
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
                    if (milestoneId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.milestoneId,
                        referencedTable: $$PlanMilestoneEventsTableReferences
                            ._milestoneIdTable(db),
                        referencedColumn: $$PlanMilestoneEventsTableReferences
                            ._milestoneIdTable(db)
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

typedef $$PlanMilestoneEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$TogetherFoundationDatabase,
      $PlanMilestoneEventsTable,
      PlanMilestoneEventRow,
      $$PlanMilestoneEventsTableFilterComposer,
      $$PlanMilestoneEventsTableOrderingComposer,
      $$PlanMilestoneEventsTableAnnotationComposer,
      $$PlanMilestoneEventsTableCreateCompanionBuilder,
      $$PlanMilestoneEventsTableUpdateCompanionBuilder,
      (PlanMilestoneEventRow, $$PlanMilestoneEventsTableReferences),
      PlanMilestoneEventRow,
      PrefetchHooks Function({bool milestoneId})
    >;
typedef $$PlanStepsTableCreateCompanionBuilder = PlanStepsCompanion Function({
  required String id,
  required String planId,
  required String title,
  required int sequence,
  required bool isRequired,
  required String statusCode,
  required bool requiredSkipApproved,
  Value<int?> relativeOffsetMinutes,
  Value<String?> recordedActionId,
  required String payloadJson,
  Value<int> rowid,
});
typedef $$PlanStepsTableUpdateCompanionBuilder = PlanStepsCompanion Function({
  Value<String> id,
  Value<String> planId,
  Value<String> title,
  Value<int> sequence,
  Value<bool> isRequired,
  Value<String> statusCode,
  Value<bool> requiredSkipApproved,
  Value<int?> relativeOffsetMinutes,
  Value<String?> recordedActionId,
  Value<String> payloadJson,
  Value<int> rowid,
});

final class $$PlanStepsTableReferences
    extends
        BaseReferences<
          _$TogetherFoundationDatabase,
          $PlanStepsTable,
          PlanStepRow
        > {
  $$PlanStepsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MomentPlansTable _planIdTable(_$TogetherFoundationDatabase db) =>
      db.momentPlans.createAlias('plan_steps__plan_id__moment_plans__id');

  $$MomentPlansTableProcessedTableManager get planId {
    final $_column = $_itemColumn<String>('plan_id')!;

    final manager = $$MomentPlansTableTableManager(
      $_db,
      $_db.momentPlans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_planIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $RecordedActionsTable _recordedActionIdTable(
    _$TogetherFoundationDatabase db,
  ) => db.recordedActions.createAlias(
    'plan_steps__recorded_action_id__recorded_actions__id',
  );

  $$RecordedActionsTableProcessedTableManager? get recordedActionId {
    final $_column = $_itemColumn<String>('recorded_action_id');
    if ($_column == null) return null;
    final manager = $$RecordedActionsTableTableManager(
      $_db,
      $_db.recordedActions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_recordedActionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $PlanMilestoneTaskAssociationsTable,
    List<PlanMilestoneTaskAssociationRow>
  >
  _planMilestoneTaskAssociationsRefsTable(_$TogetherFoundationDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.planMilestoneTaskAssociations,
        aliasName: 'plan_steps__id__plan_milestone_task_links__step_id',
      );

  $$PlanMilestoneTaskAssociationsTableProcessedTableManager
  get planMilestoneTaskAssociationsRefs {
    final manager = $$PlanMilestoneTaskAssociationsTableTableManager(
      $_db,
      $_db.planMilestoneTaskAssociations,
    ).filter((f) => f.stepId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _planMilestoneTaskAssociationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $PlanStepScheduleRevisionsTable,
    List<PlanStepScheduleRevisionRow>
  >
  _planStepScheduleRevisionsRefsTable(_$TogetherFoundationDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.planStepScheduleRevisions,
        aliasName: 'plan_steps__id__plan_step_schedule_revisions__step_id',
      );

  $$PlanStepScheduleRevisionsTableProcessedTableManager
  get planStepScheduleRevisionsRefs {
    final manager = $$PlanStepScheduleRevisionsTableTableManager(
      $_db,
      $_db.planStepScheduleRevisions,
    ).filter((f) => f.stepId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _planStepScheduleRevisionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PlanStepsTableFilterComposer
    extends Composer<_$TogetherFoundationDatabase, $PlanStepsTable> {
  $$PlanStepsTableFilterComposer({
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

  ColumnFilters<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isRequired => $composableBuilder(
    column: $table.isRequired,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get statusCode => $composableBuilder(
    column: $table.statusCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get requiredSkipApproved => $composableBuilder(
    column: $table.requiredSkipApproved,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get relativeOffsetMinutes => $composableBuilder(
    column: $table.relativeOffsetMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  $$MomentPlansTableFilterComposer get planId {
    final $$MomentPlansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.momentPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MomentPlansTableFilterComposer(
            $db: $db,
            $table: $db.momentPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RecordedActionsTableFilterComposer get recordedActionId {
    final $$RecordedActionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recordedActionId,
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

  Expression<bool> planMilestoneTaskAssociationsRefs(
    Expression<bool> Function(
      $$PlanMilestoneTaskAssociationsTableFilterComposer f,
    )
    f,
  ) {
    final $$PlanMilestoneTaskAssociationsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.planMilestoneTaskAssociations,
          getReferencedColumn: (t) => t.stepId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PlanMilestoneTaskAssociationsTableFilterComposer(
                $db: $db,
                $table: $db.planMilestoneTaskAssociations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> planStepScheduleRevisionsRefs(
    Expression<bool> Function($$PlanStepScheduleRevisionsTableFilterComposer f)
    f,
  ) {
    final $$PlanStepScheduleRevisionsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.planStepScheduleRevisions,
          getReferencedColumn: (t) => t.stepId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PlanStepScheduleRevisionsTableFilterComposer(
                $db: $db,
                $table: $db.planStepScheduleRevisions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$PlanStepsTableOrderingComposer
    extends Composer<_$TogetherFoundationDatabase, $PlanStepsTable> {
  $$PlanStepsTableOrderingComposer({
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

  ColumnOrderings<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isRequired => $composableBuilder(
    column: $table.isRequired,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get statusCode => $composableBuilder(
    column: $table.statusCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get requiredSkipApproved => $composableBuilder(
    column: $table.requiredSkipApproved,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get relativeOffsetMinutes => $composableBuilder(
    column: $table.relativeOffsetMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  $$MomentPlansTableOrderingComposer get planId {
    final $$MomentPlansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.momentPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MomentPlansTableOrderingComposer(
            $db: $db,
            $table: $db.momentPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RecordedActionsTableOrderingComposer get recordedActionId {
    final $$RecordedActionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recordedActionId,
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

class $$PlanStepsTableAnnotationComposer
    extends Composer<_$TogetherFoundationDatabase, $PlanStepsTable> {
  $$PlanStepsTableAnnotationComposer({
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

  GeneratedColumn<int> get sequence =>
      $composableBuilder(column: $table.sequence, builder: (column) => column);

  GeneratedColumn<bool> get isRequired => $composableBuilder(
    column: $table.isRequired,
    builder: (column) => column,
  );

  GeneratedColumn<String> get statusCode => $composableBuilder(
    column: $table.statusCode,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get requiredSkipApproved => $composableBuilder(
    column: $table.requiredSkipApproved,
    builder: (column) => column,
  );

  GeneratedColumn<int> get relativeOffsetMinutes => $composableBuilder(
    column: $table.relativeOffsetMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  $$MomentPlansTableAnnotationComposer get planId {
    final $$MomentPlansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.momentPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MomentPlansTableAnnotationComposer(
            $db: $db,
            $table: $db.momentPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RecordedActionsTableAnnotationComposer get recordedActionId {
    final $$RecordedActionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recordedActionId,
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

  Expression<T> planMilestoneTaskAssociationsRefs<T extends Object>(
    Expression<T> Function(
      $$PlanMilestoneTaskAssociationsTableAnnotationComposer a,
    )
    f,
  ) {
    final $$PlanMilestoneTaskAssociationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.planMilestoneTaskAssociations,
          getReferencedColumn: (t) => t.stepId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PlanMilestoneTaskAssociationsTableAnnotationComposer(
                $db: $db,
                $table: $db.planMilestoneTaskAssociations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> planStepScheduleRevisionsRefs<T extends Object>(
    Expression<T> Function($$PlanStepScheduleRevisionsTableAnnotationComposer a)
    f,
  ) {
    final $$PlanStepScheduleRevisionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.planStepScheduleRevisions,
          getReferencedColumn: (t) => t.stepId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PlanStepScheduleRevisionsTableAnnotationComposer(
                $db: $db,
                $table: $db.planStepScheduleRevisions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$PlanStepsTableTableManager
    extends
        RootTableManager<
          _$TogetherFoundationDatabase,
          $PlanStepsTable,
          PlanStepRow,
          $$PlanStepsTableFilterComposer,
          $$PlanStepsTableOrderingComposer,
          $$PlanStepsTableAnnotationComposer,
          $$PlanStepsTableCreateCompanionBuilder,
          $$PlanStepsTableUpdateCompanionBuilder,
          (PlanStepRow, $$PlanStepsTableReferences),
          PlanStepRow,
          PrefetchHooks Function({
            bool planId,
            bool recordedActionId,
            bool planMilestoneTaskAssociationsRefs,
            bool planStepScheduleRevisionsRefs,
          })
        > {
  $$PlanStepsTableTableManager(
    _$TogetherFoundationDatabase db,
    $PlanStepsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlanStepsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlanStepsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlanStepsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> planId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> sequence = const Value.absent(),
                Value<bool> isRequired = const Value.absent(),
                Value<String> statusCode = const Value.absent(),
                Value<bool> requiredSkipApproved = const Value.absent(),
                Value<int?> relativeOffsetMinutes = const Value.absent(),
                Value<String?> recordedActionId = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlanStepsCompanion(
                id: id,
                planId: planId,
                title: title,
                sequence: sequence,
                isRequired: isRequired,
                statusCode: statusCode,
                requiredSkipApproved: requiredSkipApproved,
                relativeOffsetMinutes: relativeOffsetMinutes,
                recordedActionId: recordedActionId,
                payloadJson: payloadJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String planId,
                required String title,
                required int sequence,
                required bool isRequired,
                required String statusCode,
                required bool requiredSkipApproved,
                Value<int?> relativeOffsetMinutes = const Value.absent(),
                Value<String?> recordedActionId = const Value.absent(),
                required String payloadJson,
                Value<int> rowid = const Value.absent(),
              }) => PlanStepsCompanion.insert(
                id: id,
                planId: planId,
                title: title,
                sequence: sequence,
                isRequired: isRequired,
                statusCode: statusCode,
                requiredSkipApproved: requiredSkipApproved,
                relativeOffsetMinutes: relativeOffsetMinutes,
                recordedActionId: recordedActionId,
                payloadJson: payloadJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlanStepsTable, PlanStepRow>(table),
                  $$PlanStepsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                planId = false,
                recordedActionId = false,
                planMilestoneTaskAssociationsRefs = false,
                planStepScheduleRevisionsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (planMilestoneTaskAssociationsRefs)
                      db.planMilestoneTaskAssociations,
                    if (planStepScheduleRevisionsRefs)
                      db.planStepScheduleRevisions,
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
                        if (planId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.planId,
                            referencedTable: $$PlanStepsTableReferences
                                ._planIdTable(db),
                            referencedColumn: $$PlanStepsTableReferences
                                ._planIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (recordedActionId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.recordedActionId,
                            referencedTable: $$PlanStepsTableReferences
                                ._recordedActionIdTable(db),
                            referencedColumn: $$PlanStepsTableReferences
                                ._recordedActionIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (planMilestoneTaskAssociationsRefs)
                        await $_getPrefetchedDataByColumns<
                          PlanStepRow,
                          $PlanStepsTable,
                          PlanMilestoneTaskAssociationRow,
                          $PlanMilestoneTaskAssociationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PlanStepsTableReferences
                              ._planMilestoneTaskAssociationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PlanStepsTableReferences(
                                db,
                                table,
                                p0,
                              ).planMilestoneTaskAssociationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'step_id',
                          typedResults: items,
                        ),
                      if (planStepScheduleRevisionsRefs)
                        await $_getPrefetchedDataByColumns<
                          PlanStepRow,
                          $PlanStepsTable,
                          PlanStepScheduleRevisionRow,
                          $PlanStepScheduleRevisionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PlanStepsTableReferences
                              ._planStepScheduleRevisionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PlanStepsTableReferences(
                                db,
                                table,
                                p0,
                              ).planStepScheduleRevisionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'step_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PlanStepsTableProcessedTableManager =
    ProcessedTableManager<
      _$TogetherFoundationDatabase,
      $PlanStepsTable,
      PlanStepRow,
      $$PlanStepsTableFilterComposer,
      $$PlanStepsTableOrderingComposer,
      $$PlanStepsTableAnnotationComposer,
      $$PlanStepsTableCreateCompanionBuilder,
      $$PlanStepsTableUpdateCompanionBuilder,
      (PlanStepRow, $$PlanStepsTableReferences),
      PlanStepRow,
      PrefetchHooks Function({
        bool planId,
        bool recordedActionId,
        bool planMilestoneTaskAssociationsRefs,
        bool planStepScheduleRevisionsRefs,
      })
    >;
typedef $$PlanMilestoneTaskAssociationsTableCreateCompanionBuilder =
    PlanMilestoneTaskAssociationsCompanion Function({
      required String planId,
      required String milestoneId,
      required String stepId,
      Value<int> rowid,
    });
typedef $$PlanMilestoneTaskAssociationsTableUpdateCompanionBuilder =
    PlanMilestoneTaskAssociationsCompanion Function({
      Value<String> planId,
      Value<String> milestoneId,
      Value<String> stepId,
      Value<int> rowid,
    });

final class $$PlanMilestoneTaskAssociationsTableReferences
    extends
        BaseReferences<
          _$TogetherFoundationDatabase,
          $PlanMilestoneTaskAssociationsTable,
          PlanMilestoneTaskAssociationRow
        > {
  $$PlanMilestoneTaskAssociationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MomentPlansTable _planIdTable(_$TogetherFoundationDatabase db) => db
      .momentPlans
      .createAlias('plan_milestone_task_links__plan_id__moment_plans__id');

  $$MomentPlansTableProcessedTableManager get planId {
    final $_column = $_itemColumn<String>('plan_id')!;

    final manager = $$MomentPlansTableTableManager(
      $_db,
      $_db.momentPlans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_planIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PlanMilestonesTable _milestoneIdTable(
    _$TogetherFoundationDatabase db,
  ) => db.planMilestones.createAlias(
    'plan_milestone_task_links__milestone_id__plan_milestones__id',
  );

  $$PlanMilestonesTableProcessedTableManager get milestoneId {
    final $_column = $_itemColumn<String>('milestone_id')!;

    final manager = $$PlanMilestonesTableTableManager(
      $_db,
      $_db.planMilestones,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_milestoneIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PlanStepsTable _stepIdTable(_$TogetherFoundationDatabase db) => db
      .planSteps
      .createAlias('plan_milestone_task_links__step_id__plan_steps__id');

  $$PlanStepsTableProcessedTableManager get stepId {
    final $_column = $_itemColumn<String>('step_id')!;

    final manager = $$PlanStepsTableTableManager(
      $_db,
      $_db.planSteps,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_stepIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PlanMilestoneTaskAssociationsTableFilterComposer
    extends
        Composer<
          _$TogetherFoundationDatabase,
          $PlanMilestoneTaskAssociationsTable
        > {
  $$PlanMilestoneTaskAssociationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$MomentPlansTableFilterComposer get planId {
    final $$MomentPlansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.momentPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MomentPlansTableFilterComposer(
            $db: $db,
            $table: $db.momentPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlanMilestonesTableFilterComposer get milestoneId {
    final $$PlanMilestonesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.milestoneId,
      referencedTable: $db.planMilestones,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanMilestonesTableFilterComposer(
            $db: $db,
            $table: $db.planMilestones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlanStepsTableFilterComposer get stepId {
    final $$PlanStepsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.stepId,
      referencedTable: $db.planSteps,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanStepsTableFilterComposer(
            $db: $db,
            $table: $db.planSteps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlanMilestoneTaskAssociationsTableOrderingComposer
    extends
        Composer<
          _$TogetherFoundationDatabase,
          $PlanMilestoneTaskAssociationsTable
        > {
  $$PlanMilestoneTaskAssociationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$MomentPlansTableOrderingComposer get planId {
    final $$MomentPlansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.momentPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MomentPlansTableOrderingComposer(
            $db: $db,
            $table: $db.momentPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlanMilestonesTableOrderingComposer get milestoneId {
    final $$PlanMilestonesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.milestoneId,
      referencedTable: $db.planMilestones,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanMilestonesTableOrderingComposer(
            $db: $db,
            $table: $db.planMilestones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlanStepsTableOrderingComposer get stepId {
    final $$PlanStepsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.stepId,
      referencedTable: $db.planSteps,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanStepsTableOrderingComposer(
            $db: $db,
            $table: $db.planSteps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlanMilestoneTaskAssociationsTableAnnotationComposer
    extends
        Composer<
          _$TogetherFoundationDatabase,
          $PlanMilestoneTaskAssociationsTable
        > {
  $$PlanMilestoneTaskAssociationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$MomentPlansTableAnnotationComposer get planId {
    final $$MomentPlansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.momentPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MomentPlansTableAnnotationComposer(
            $db: $db,
            $table: $db.momentPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlanMilestonesTableAnnotationComposer get milestoneId {
    final $$PlanMilestonesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.milestoneId,
      referencedTable: $db.planMilestones,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanMilestonesTableAnnotationComposer(
            $db: $db,
            $table: $db.planMilestones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlanStepsTableAnnotationComposer get stepId {
    final $$PlanStepsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.stepId,
      referencedTable: $db.planSteps,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanStepsTableAnnotationComposer(
            $db: $db,
            $table: $db.planSteps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlanMilestoneTaskAssociationsTableTableManager
    extends
        RootTableManager<
          _$TogetherFoundationDatabase,
          $PlanMilestoneTaskAssociationsTable,
          PlanMilestoneTaskAssociationRow,
          $$PlanMilestoneTaskAssociationsTableFilterComposer,
          $$PlanMilestoneTaskAssociationsTableOrderingComposer,
          $$PlanMilestoneTaskAssociationsTableAnnotationComposer,
          $$PlanMilestoneTaskAssociationsTableCreateCompanionBuilder,
          $$PlanMilestoneTaskAssociationsTableUpdateCompanionBuilder,
          (
            PlanMilestoneTaskAssociationRow,
            $$PlanMilestoneTaskAssociationsTableReferences,
          ),
          PlanMilestoneTaskAssociationRow,
          PrefetchHooks Function({bool planId, bool milestoneId, bool stepId})
        > {
  $$PlanMilestoneTaskAssociationsTableTableManager(
    _$TogetherFoundationDatabase db,
    $PlanMilestoneTaskAssociationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlanMilestoneTaskAssociationsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$PlanMilestoneTaskAssociationsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PlanMilestoneTaskAssociationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> planId = const Value.absent(),
                Value<String> milestoneId = const Value.absent(),
                Value<String> stepId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlanMilestoneTaskAssociationsCompanion(
                planId: planId,
                milestoneId: milestoneId,
                stepId: stepId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String planId,
                required String milestoneId,
                required String stepId,
                Value<int> rowid = const Value.absent(),
              }) => PlanMilestoneTaskAssociationsCompanion.insert(
                planId: planId,
                milestoneId: milestoneId,
                stepId: stepId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $PlanMilestoneTaskAssociationsTable,
                    PlanMilestoneTaskAssociationRow
                  >(table),
                  $$PlanMilestoneTaskAssociationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({planId = false, milestoneId = false, stepId = false}) {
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
                        if (planId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.planId,
                            referencedTable:
                                $$PlanMilestoneTaskAssociationsTableReferences
                                    ._planIdTable(db),
                            referencedColumn:
                                $$PlanMilestoneTaskAssociationsTableReferences
                                    ._planIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (milestoneId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.milestoneId,
                            referencedTable:
                                $$PlanMilestoneTaskAssociationsTableReferences
                                    ._milestoneIdTable(db),
                            referencedColumn:
                                $$PlanMilestoneTaskAssociationsTableReferences
                                    ._milestoneIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (stepId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.stepId,
                            referencedTable:
                                $$PlanMilestoneTaskAssociationsTableReferences
                                    ._stepIdTable(db),
                            referencedColumn:
                                $$PlanMilestoneTaskAssociationsTableReferences
                                    ._stepIdTable(db)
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

typedef $$PlanMilestoneTaskAssociationsTableProcessedTableManager =
    ProcessedTableManager<
      _$TogetherFoundationDatabase,
      $PlanMilestoneTaskAssociationsTable,
      PlanMilestoneTaskAssociationRow,
      $$PlanMilestoneTaskAssociationsTableFilterComposer,
      $$PlanMilestoneTaskAssociationsTableOrderingComposer,
      $$PlanMilestoneTaskAssociationsTableAnnotationComposer,
      $$PlanMilestoneTaskAssociationsTableCreateCompanionBuilder,
      $$PlanMilestoneTaskAssociationsTableUpdateCompanionBuilder,
      (
        PlanMilestoneTaskAssociationRow,
        $$PlanMilestoneTaskAssociationsTableReferences,
      ),
      PlanMilestoneTaskAssociationRow,
      PrefetchHooks Function({bool planId, bool milestoneId, bool stepId})
    >;
typedef $$PlanStepDependenciesTableCreateCompanionBuilder =
    PlanStepDependenciesCompanion Function({
      required String planId,
      required String prerequisiteStepId,
      required String dependentStepId,
      Value<int> rowid,
    });
typedef $$PlanStepDependenciesTableUpdateCompanionBuilder =
    PlanStepDependenciesCompanion Function({
      Value<String> planId,
      Value<String> prerequisiteStepId,
      Value<String> dependentStepId,
      Value<int> rowid,
    });

final class $$PlanStepDependenciesTableReferences
    extends
        BaseReferences<
          _$TogetherFoundationDatabase,
          $PlanStepDependenciesTable,
          PlanStepDependencyRow
        > {
  $$PlanStepDependenciesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MomentPlansTable _planIdTable(_$TogetherFoundationDatabase db) => db
      .momentPlans
      .createAlias('plan_step_dependencies__plan_id__moment_plans__id');

  $$MomentPlansTableProcessedTableManager get planId {
    final $_column = $_itemColumn<String>('plan_id')!;

    final manager = $$MomentPlansTableTableManager(
      $_db,
      $_db.momentPlans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_planIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PlanStepsTable _prerequisiteStepIdTable(
    _$TogetherFoundationDatabase db,
  ) => db.planSteps.createAlias(
    'plan_step_dependencies__prerequisite_step_id__plan_steps__id',
  );

  $$PlanStepsTableProcessedTableManager get prerequisiteStepId {
    final $_column = $_itemColumn<String>('prerequisite_step_id')!;

    final manager = $$PlanStepsTableTableManager(
      $_db,
      $_db.planSteps,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_prerequisiteStepIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PlanStepsTable _dependentStepIdTable(
    _$TogetherFoundationDatabase db,
  ) => db.planSteps.createAlias(
    'plan_step_dependencies__dependent_step_id__plan_steps__id',
  );

  $$PlanStepsTableProcessedTableManager get dependentStepId {
    final $_column = $_itemColumn<String>('dependent_step_id')!;

    final manager = $$PlanStepsTableTableManager(
      $_db,
      $_db.planSteps,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_dependentStepIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PlanStepDependenciesTableFilterComposer
    extends Composer<_$TogetherFoundationDatabase, $PlanStepDependenciesTable> {
  $$PlanStepDependenciesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$MomentPlansTableFilterComposer get planId {
    final $$MomentPlansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.momentPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MomentPlansTableFilterComposer(
            $db: $db,
            $table: $db.momentPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlanStepsTableFilterComposer get prerequisiteStepId {
    final $$PlanStepsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.prerequisiteStepId,
      referencedTable: $db.planSteps,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanStepsTableFilterComposer(
            $db: $db,
            $table: $db.planSteps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlanStepsTableFilterComposer get dependentStepId {
    final $$PlanStepsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dependentStepId,
      referencedTable: $db.planSteps,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanStepsTableFilterComposer(
            $db: $db,
            $table: $db.planSteps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlanStepDependenciesTableOrderingComposer
    extends Composer<_$TogetherFoundationDatabase, $PlanStepDependenciesTable> {
  $$PlanStepDependenciesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$MomentPlansTableOrderingComposer get planId {
    final $$MomentPlansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.momentPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MomentPlansTableOrderingComposer(
            $db: $db,
            $table: $db.momentPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlanStepsTableOrderingComposer get prerequisiteStepId {
    final $$PlanStepsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.prerequisiteStepId,
      referencedTable: $db.planSteps,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanStepsTableOrderingComposer(
            $db: $db,
            $table: $db.planSteps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlanStepsTableOrderingComposer get dependentStepId {
    final $$PlanStepsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dependentStepId,
      referencedTable: $db.planSteps,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanStepsTableOrderingComposer(
            $db: $db,
            $table: $db.planSteps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlanStepDependenciesTableAnnotationComposer
    extends Composer<_$TogetherFoundationDatabase, $PlanStepDependenciesTable> {
  $$PlanStepDependenciesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$MomentPlansTableAnnotationComposer get planId {
    final $$MomentPlansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.momentPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MomentPlansTableAnnotationComposer(
            $db: $db,
            $table: $db.momentPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlanStepsTableAnnotationComposer get prerequisiteStepId {
    final $$PlanStepsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.prerequisiteStepId,
      referencedTable: $db.planSteps,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanStepsTableAnnotationComposer(
            $db: $db,
            $table: $db.planSteps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlanStepsTableAnnotationComposer get dependentStepId {
    final $$PlanStepsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dependentStepId,
      referencedTable: $db.planSteps,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanStepsTableAnnotationComposer(
            $db: $db,
            $table: $db.planSteps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlanStepDependenciesTableTableManager
    extends
        RootTableManager<
          _$TogetherFoundationDatabase,
          $PlanStepDependenciesTable,
          PlanStepDependencyRow,
          $$PlanStepDependenciesTableFilterComposer,
          $$PlanStepDependenciesTableOrderingComposer,
          $$PlanStepDependenciesTableAnnotationComposer,
          $$PlanStepDependenciesTableCreateCompanionBuilder,
          $$PlanStepDependenciesTableUpdateCompanionBuilder,
          (PlanStepDependencyRow, $$PlanStepDependenciesTableReferences),
          PlanStepDependencyRow,
          PrefetchHooks Function({
            bool planId,
            bool prerequisiteStepId,
            bool dependentStepId,
          })
        > {
  $$PlanStepDependenciesTableTableManager(
    _$TogetherFoundationDatabase db,
    $PlanStepDependenciesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlanStepDependenciesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlanStepDependenciesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PlanStepDependenciesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> planId = const Value.absent(),
                Value<String> prerequisiteStepId = const Value.absent(),
                Value<String> dependentStepId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlanStepDependenciesCompanion(
                planId: planId,
                prerequisiteStepId: prerequisiteStepId,
                dependentStepId: dependentStepId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String planId,
                required String prerequisiteStepId,
                required String dependentStepId,
                Value<int> rowid = const Value.absent(),
              }) => PlanStepDependenciesCompanion.insert(
                planId: planId,
                prerequisiteStepId: prerequisiteStepId,
                dependentStepId: dependentStepId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $PlanStepDependenciesTable,
                    PlanStepDependencyRow
                  >(table),
                  $$PlanStepDependenciesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                planId = false,
                prerequisiteStepId = false,
                dependentStepId = false,
              }) {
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
                        if (planId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.planId,
                            referencedTable:
                                $$PlanStepDependenciesTableReferences
                                    ._planIdTable(db),
                            referencedColumn:
                                $$PlanStepDependenciesTableReferences
                                    ._planIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (prerequisiteStepId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.prerequisiteStepId,
                            referencedTable:
                                $$PlanStepDependenciesTableReferences
                                    ._prerequisiteStepIdTable(db),
                            referencedColumn:
                                $$PlanStepDependenciesTableReferences
                                    ._prerequisiteStepIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (dependentStepId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.dependentStepId,
                            referencedTable:
                                $$PlanStepDependenciesTableReferences
                                    ._dependentStepIdTable(db),
                            referencedColumn:
                                $$PlanStepDependenciesTableReferences
                                    ._dependentStepIdTable(db)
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

typedef $$PlanStepDependenciesTableProcessedTableManager =
    ProcessedTableManager<
      _$TogetherFoundationDatabase,
      $PlanStepDependenciesTable,
      PlanStepDependencyRow,
      $$PlanStepDependenciesTableFilterComposer,
      $$PlanStepDependenciesTableOrderingComposer,
      $$PlanStepDependenciesTableAnnotationComposer,
      $$PlanStepDependenciesTableCreateCompanionBuilder,
      $$PlanStepDependenciesTableUpdateCompanionBuilder,
      (PlanStepDependencyRow, $$PlanStepDependenciesTableReferences),
      PlanStepDependencyRow,
      PrefetchHooks Function({
        bool planId,
        bool prerequisiteStepId,
        bool dependentStepId,
      })
    >;
typedef $$PlanStepScheduleRevisionsTableCreateCompanionBuilder =
    PlanStepScheduleRevisionsCompanion Function({
      required String id,
      required String planId,
      required String stepId,
      required int sequence,
      required String payloadJson,
      Value<int> rowid,
    });
typedef $$PlanStepScheduleRevisionsTableUpdateCompanionBuilder =
    PlanStepScheduleRevisionsCompanion Function({
      Value<String> id,
      Value<String> planId,
      Value<String> stepId,
      Value<int> sequence,
      Value<String> payloadJson,
      Value<int> rowid,
    });

final class $$PlanStepScheduleRevisionsTableReferences
    extends
        BaseReferences<
          _$TogetherFoundationDatabase,
          $PlanStepScheduleRevisionsTable,
          PlanStepScheduleRevisionRow
        > {
  $$PlanStepScheduleRevisionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MomentPlansTable _planIdTable(_$TogetherFoundationDatabase db) => db
      .momentPlans
      .createAlias('plan_step_schedule_revisions__plan_id__moment_plans__id');

  $$MomentPlansTableProcessedTableManager get planId {
    final $_column = $_itemColumn<String>('plan_id')!;

    final manager = $$MomentPlansTableTableManager(
      $_db,
      $_db.momentPlans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_planIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PlanStepsTable _stepIdTable(_$TogetherFoundationDatabase db) => db
      .planSteps
      .createAlias('plan_step_schedule_revisions__step_id__plan_steps__id');

  $$PlanStepsTableProcessedTableManager get stepId {
    final $_column = $_itemColumn<String>('step_id')!;

    final manager = $$PlanStepsTableTableManager(
      $_db,
      $_db.planSteps,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_stepIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PlanStepScheduleRevisionsTableFilterComposer
    extends
        Composer<
          _$TogetherFoundationDatabase,
          $PlanStepScheduleRevisionsTable
        > {
  $$PlanStepScheduleRevisionsTableFilterComposer({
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

  ColumnFilters<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  $$MomentPlansTableFilterComposer get planId {
    final $$MomentPlansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.momentPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MomentPlansTableFilterComposer(
            $db: $db,
            $table: $db.momentPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlanStepsTableFilterComposer get stepId {
    final $$PlanStepsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.stepId,
      referencedTable: $db.planSteps,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanStepsTableFilterComposer(
            $db: $db,
            $table: $db.planSteps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlanStepScheduleRevisionsTableOrderingComposer
    extends
        Composer<
          _$TogetherFoundationDatabase,
          $PlanStepScheduleRevisionsTable
        > {
  $$PlanStepScheduleRevisionsTableOrderingComposer({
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

  ColumnOrderings<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  $$MomentPlansTableOrderingComposer get planId {
    final $$MomentPlansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.momentPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MomentPlansTableOrderingComposer(
            $db: $db,
            $table: $db.momentPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlanStepsTableOrderingComposer get stepId {
    final $$PlanStepsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.stepId,
      referencedTable: $db.planSteps,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanStepsTableOrderingComposer(
            $db: $db,
            $table: $db.planSteps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlanStepScheduleRevisionsTableAnnotationComposer
    extends
        Composer<
          _$TogetherFoundationDatabase,
          $PlanStepScheduleRevisionsTable
        > {
  $$PlanStepScheduleRevisionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get sequence =>
      $composableBuilder(column: $table.sequence, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  $$MomentPlansTableAnnotationComposer get planId {
    final $$MomentPlansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.momentPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MomentPlansTableAnnotationComposer(
            $db: $db,
            $table: $db.momentPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlanStepsTableAnnotationComposer get stepId {
    final $$PlanStepsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.stepId,
      referencedTable: $db.planSteps,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanStepsTableAnnotationComposer(
            $db: $db,
            $table: $db.planSteps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlanStepScheduleRevisionsTableTableManager
    extends
        RootTableManager<
          _$TogetherFoundationDatabase,
          $PlanStepScheduleRevisionsTable,
          PlanStepScheduleRevisionRow,
          $$PlanStepScheduleRevisionsTableFilterComposer,
          $$PlanStepScheduleRevisionsTableOrderingComposer,
          $$PlanStepScheduleRevisionsTableAnnotationComposer,
          $$PlanStepScheduleRevisionsTableCreateCompanionBuilder,
          $$PlanStepScheduleRevisionsTableUpdateCompanionBuilder,
          (
            PlanStepScheduleRevisionRow,
            $$PlanStepScheduleRevisionsTableReferences,
          ),
          PlanStepScheduleRevisionRow,
          PrefetchHooks Function({bool planId, bool stepId})
        > {
  $$PlanStepScheduleRevisionsTableTableManager(
    _$TogetherFoundationDatabase db,
    $PlanStepScheduleRevisionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlanStepScheduleRevisionsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$PlanStepScheduleRevisionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PlanStepScheduleRevisionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> planId = const Value.absent(),
                Value<String> stepId = const Value.absent(),
                Value<int> sequence = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlanStepScheduleRevisionsCompanion(
                id: id,
                planId: planId,
                stepId: stepId,
                sequence: sequence,
                payloadJson: payloadJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String planId,
                required String stepId,
                required int sequence,
                required String payloadJson,
                Value<int> rowid = const Value.absent(),
              }) => PlanStepScheduleRevisionsCompanion.insert(
                id: id,
                planId: planId,
                stepId: stepId,
                sequence: sequence,
                payloadJson: payloadJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $PlanStepScheduleRevisionsTable,
                    PlanStepScheduleRevisionRow
                  >(table),
                  $$PlanStepScheduleRevisionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({planId = false, stepId = false}) {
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
                    if (planId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.planId,
                        referencedTable:
                            $$PlanStepScheduleRevisionsTableReferences
                                ._planIdTable(db),
                        referencedColumn:
                            $$PlanStepScheduleRevisionsTableReferences
                                ._planIdTable(db)
                                .id,
                      ) as T;
                    }
                    if (stepId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.stepId,
                        referencedTable:
                            $$PlanStepScheduleRevisionsTableReferences
                                ._stepIdTable(db),
                        referencedColumn:
                            $$PlanStepScheduleRevisionsTableReferences
                                ._stepIdTable(db)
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

typedef $$PlanStepScheduleRevisionsTableProcessedTableManager =
    ProcessedTableManager<
      _$TogetherFoundationDatabase,
      $PlanStepScheduleRevisionsTable,
      PlanStepScheduleRevisionRow,
      $$PlanStepScheduleRevisionsTableFilterComposer,
      $$PlanStepScheduleRevisionsTableOrderingComposer,
      $$PlanStepScheduleRevisionsTableAnnotationComposer,
      $$PlanStepScheduleRevisionsTableCreateCompanionBuilder,
      $$PlanStepScheduleRevisionsTableUpdateCompanionBuilder,
      (PlanStepScheduleRevisionRow, $$PlanStepScheduleRevisionsTableReferences),
      PlanStepScheduleRevisionRow,
      PrefetchHooks Function({bool planId, bool stepId})
    >;
typedef $$ReminderDefinitionsTableCreateCompanionBuilder =
    ReminderDefinitionsCompanion Function({
      required String id,
      required String title,
      required String strategyCode,
      required String recurrenceCode,
      required String recurrenceAnchorDate,
      required bool enabled,
      Value<String?> occasionId,
      required int createdAtMicros,
      required int modifiedAtMicros,
      required String payloadJson,
      Value<int> rowid,
    });
typedef $$ReminderDefinitionsTableUpdateCompanionBuilder =
    ReminderDefinitionsCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String> strategyCode,
      Value<String> recurrenceCode,
      Value<String> recurrenceAnchorDate,
      Value<bool> enabled,
      Value<String?> occasionId,
      Value<int> createdAtMicros,
      Value<int> modifiedAtMicros,
      Value<String> payloadJson,
      Value<int> rowid,
    });

final class $$ReminderDefinitionsTableReferences
    extends
        BaseReferences<
          _$TogetherFoundationDatabase,
          $ReminderDefinitionsTable,
          ReminderDefinitionRow
        > {
  $$ReminderDefinitionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $OccasionsTable _occasionIdTable(_$TogetherFoundationDatabase db) => db
      .occasions
      .createAlias('reminder_definitions__occasion_id__occasions__id');

  $$OccasionsTableProcessedTableManager? get occasionId {
    final $_column = $_itemColumn<String>('occasion_id');
    if ($_column == null) return null;
    final manager = $$OccasionsTableTableManager(
      $_db,
      $_db.occasions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_occasionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $ReminderOccurrencesTable,
    List<ReminderOccurrenceRow>
  >
  _reminderOccurrencesRefsTable(_$TogetherFoundationDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.reminderOccurrences,
        aliasName:
            'reminder_definitions__id__reminder_occurrences__reminder_id',
      );

  $$ReminderOccurrencesTableProcessedTableManager get reminderOccurrencesRefs {
    final manager = $$ReminderOccurrencesTableTableManager(
      $_db,
      $_db.reminderOccurrences,
    ).filter((f) => f.reminderId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _reminderOccurrencesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ReminderDefinitionsTableFilterComposer
    extends Composer<_$TogetherFoundationDatabase, $ReminderDefinitionsTable> {
  $$ReminderDefinitionsTableFilterComposer({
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

  ColumnFilters<String> get strategyCode => $composableBuilder(
    column: $table.strategyCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recurrenceCode => $composableBuilder(
    column: $table.recurrenceCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recurrenceAnchorDate => $composableBuilder(
    column: $table.recurrenceAnchorDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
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

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  $$OccasionsTableFilterComposer get occasionId {
    final $$OccasionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.occasionId,
      referencedTable: $db.occasions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OccasionsTableFilterComposer(
            $db: $db,
            $table: $db.occasions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> reminderOccurrencesRefs(
    Expression<bool> Function($$ReminderOccurrencesTableFilterComposer f) f,
  ) {
    final $$ReminderOccurrencesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reminderOccurrences,
      getReferencedColumn: (t) => t.reminderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReminderOccurrencesTableFilterComposer(
            $db: $db,
            $table: $db.reminderOccurrences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ReminderDefinitionsTableOrderingComposer
    extends Composer<_$TogetherFoundationDatabase, $ReminderDefinitionsTable> {
  $$ReminderDefinitionsTableOrderingComposer({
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

  ColumnOrderings<String> get strategyCode => $composableBuilder(
    column: $table.strategyCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recurrenceCode => $composableBuilder(
    column: $table.recurrenceCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recurrenceAnchorDate => $composableBuilder(
    column: $table.recurrenceAnchorDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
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

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  $$OccasionsTableOrderingComposer get occasionId {
    final $$OccasionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.occasionId,
      referencedTable: $db.occasions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OccasionsTableOrderingComposer(
            $db: $db,
            $table: $db.occasions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReminderDefinitionsTableAnnotationComposer
    extends Composer<_$TogetherFoundationDatabase, $ReminderDefinitionsTable> {
  $$ReminderDefinitionsTableAnnotationComposer({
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

  GeneratedColumn<String> get strategyCode => $composableBuilder(
    column: $table.strategyCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get recurrenceCode => $composableBuilder(
    column: $table.recurrenceCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get recurrenceAnchorDate => $composableBuilder(
    column: $table.recurrenceAnchorDate,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => column,
  );

  GeneratedColumn<int> get modifiedAtMicros => $composableBuilder(
    column: $table.modifiedAtMicros,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  $$OccasionsTableAnnotationComposer get occasionId {
    final $$OccasionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.occasionId,
      referencedTable: $db.occasions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OccasionsTableAnnotationComposer(
            $db: $db,
            $table: $db.occasions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> reminderOccurrencesRefs<T extends Object>(
    Expression<T> Function($$ReminderOccurrencesTableAnnotationComposer a) f,
  ) {
    final $$ReminderOccurrencesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.reminderOccurrences,
          getReferencedColumn: (t) => t.reminderId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ReminderOccurrencesTableAnnotationComposer(
                $db: $db,
                $table: $db.reminderOccurrences,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ReminderDefinitionsTableTableManager
    extends
        RootTableManager<
          _$TogetherFoundationDatabase,
          $ReminderDefinitionsTable,
          ReminderDefinitionRow,
          $$ReminderDefinitionsTableFilterComposer,
          $$ReminderDefinitionsTableOrderingComposer,
          $$ReminderDefinitionsTableAnnotationComposer,
          $$ReminderDefinitionsTableCreateCompanionBuilder,
          $$ReminderDefinitionsTableUpdateCompanionBuilder,
          (ReminderDefinitionRow, $$ReminderDefinitionsTableReferences),
          ReminderDefinitionRow,
          PrefetchHooks Function({
            bool occasionId,
            bool reminderOccurrencesRefs,
          })
        > {
  $$ReminderDefinitionsTableTableManager(
    _$TogetherFoundationDatabase db,
    $ReminderDefinitionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReminderDefinitionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReminderDefinitionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ReminderDefinitionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> strategyCode = const Value.absent(),
                Value<String> recurrenceCode = const Value.absent(),
                Value<String> recurrenceAnchorDate = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<String?> occasionId = const Value.absent(),
                Value<int> createdAtMicros = const Value.absent(),
                Value<int> modifiedAtMicros = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReminderDefinitionsCompanion(
                id: id,
                title: title,
                strategyCode: strategyCode,
                recurrenceCode: recurrenceCode,
                recurrenceAnchorDate: recurrenceAnchorDate,
                enabled: enabled,
                occasionId: occasionId,
                createdAtMicros: createdAtMicros,
                modifiedAtMicros: modifiedAtMicros,
                payloadJson: payloadJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String strategyCode,
                required String recurrenceCode,
                required String recurrenceAnchorDate,
                required bool enabled,
                Value<String?> occasionId = const Value.absent(),
                required int createdAtMicros,
                required int modifiedAtMicros,
                required String payloadJson,
                Value<int> rowid = const Value.absent(),
              }) => ReminderDefinitionsCompanion.insert(
                id: id,
                title: title,
                strategyCode: strategyCode,
                recurrenceCode: recurrenceCode,
                recurrenceAnchorDate: recurrenceAnchorDate,
                enabled: enabled,
                occasionId: occasionId,
                createdAtMicros: createdAtMicros,
                modifiedAtMicros: modifiedAtMicros,
                payloadJson: payloadJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReminderDefinitionsTable, ReminderDefinitionRow>(
                    table,
                  ),
                  $$ReminderDefinitionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({occasionId = false, reminderOccurrencesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (reminderOccurrencesRefs) db.reminderOccurrences,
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
                        if (occasionId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.occasionId,
                            referencedTable:
                                $$ReminderDefinitionsTableReferences
                                    ._occasionIdTable(db),
                            referencedColumn:
                                $$ReminderDefinitionsTableReferences
                                    ._occasionIdTable(db)
                                    .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (reminderOccurrencesRefs)
                        await $_getPrefetchedDataByColumns<
                          ReminderDefinitionRow,
                          $ReminderDefinitionsTable,
                          ReminderOccurrenceRow,
                          $ReminderOccurrencesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ReminderDefinitionsTableReferences
                              ._reminderOccurrencesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ReminderDefinitionsTableReferences(
                                db,
                                table,
                                p0,
                              ).reminderOccurrencesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'reminder_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ReminderDefinitionsTableProcessedTableManager =
    ProcessedTableManager<
      _$TogetherFoundationDatabase,
      $ReminderDefinitionsTable,
      ReminderDefinitionRow,
      $$ReminderDefinitionsTableFilterComposer,
      $$ReminderDefinitionsTableOrderingComposer,
      $$ReminderDefinitionsTableAnnotationComposer,
      $$ReminderDefinitionsTableCreateCompanionBuilder,
      $$ReminderDefinitionsTableUpdateCompanionBuilder,
      (ReminderDefinitionRow, $$ReminderDefinitionsTableReferences),
      ReminderDefinitionRow,
      PrefetchHooks Function({bool occasionId, bool reminderOccurrencesRefs})
    >;
typedef $$ReminderOccurrencesTableCreateCompanionBuilder =
    ReminderOccurrencesCompanion Function({
      required String id,
      required String reminderId,
      required String recurrenceDate,
      required String stageId,
      Value<int?> notificationId,
      required String deliveryStateCode,
      required String payloadJson,
      Value<int> rowid,
    });
typedef $$ReminderOccurrencesTableUpdateCompanionBuilder =
    ReminderOccurrencesCompanion Function({
      Value<String> id,
      Value<String> reminderId,
      Value<String> recurrenceDate,
      Value<String> stageId,
      Value<int?> notificationId,
      Value<String> deliveryStateCode,
      Value<String> payloadJson,
      Value<int> rowid,
    });

final class $$ReminderOccurrencesTableReferences
    extends
        BaseReferences<
          _$TogetherFoundationDatabase,
          $ReminderOccurrencesTable,
          ReminderOccurrenceRow
        > {
  $$ReminderOccurrencesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ReminderDefinitionsTable _reminderIdTable(
    _$TogetherFoundationDatabase db,
  ) => db.reminderDefinitions.createAlias(
    'reminder_occurrences__reminder_id__reminder_definitions__id',
  );

  $$ReminderDefinitionsTableProcessedTableManager get reminderId {
    final $_column = $_itemColumn<String>('reminder_id')!;

    final manager = $$ReminderDefinitionsTableTableManager(
      $_db,
      $_db.reminderDefinitions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_reminderIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $ReminderOutcomeRevisionsTable,
    List<ReminderOutcomeRevisionRow>
  >
  _reminderOutcomeRevisionsRefsTable(
    _$TogetherFoundationDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.reminderOutcomeRevisions,
    aliasName:
        'reminder_occurrences__id__reminder_outcome_revisions__occurrence_id',
  );

  $$ReminderOutcomeRevisionsTableProcessedTableManager
  get reminderOutcomeRevisionsRefs {
    final manager = $$ReminderOutcomeRevisionsTableTableManager(
      $_db,
      $_db.reminderOutcomeRevisions,
    ).filter((f) => f.occurrenceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _reminderOutcomeRevisionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ReminderOccurrencesTableFilterComposer
    extends Composer<_$TogetherFoundationDatabase, $ReminderOccurrencesTable> {
  $$ReminderOccurrencesTableFilterComposer({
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

  ColumnFilters<String> get recurrenceDate => $composableBuilder(
    column: $table.recurrenceDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stageId => $composableBuilder(
    column: $table.stageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get notificationId => $composableBuilder(
    column: $table.notificationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deliveryStateCode => $composableBuilder(
    column: $table.deliveryStateCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  $$ReminderDefinitionsTableFilterComposer get reminderId {
    final $$ReminderDefinitionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reminderId,
      referencedTable: $db.reminderDefinitions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReminderDefinitionsTableFilterComposer(
            $db: $db,
            $table: $db.reminderDefinitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> reminderOutcomeRevisionsRefs(
    Expression<bool> Function($$ReminderOutcomeRevisionsTableFilterComposer f)
    f,
  ) {
    final $$ReminderOutcomeRevisionsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.reminderOutcomeRevisions,
          getReferencedColumn: (t) => t.occurrenceId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ReminderOutcomeRevisionsTableFilterComposer(
                $db: $db,
                $table: $db.reminderOutcomeRevisions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ReminderOccurrencesTableOrderingComposer
    extends Composer<_$TogetherFoundationDatabase, $ReminderOccurrencesTable> {
  $$ReminderOccurrencesTableOrderingComposer({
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

  ColumnOrderings<String> get recurrenceDate => $composableBuilder(
    column: $table.recurrenceDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stageId => $composableBuilder(
    column: $table.stageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get notificationId => $composableBuilder(
    column: $table.notificationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deliveryStateCode => $composableBuilder(
    column: $table.deliveryStateCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  $$ReminderDefinitionsTableOrderingComposer get reminderId {
    final $$ReminderDefinitionsTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.reminderId,
          referencedTable: $db.reminderDefinitions,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ReminderDefinitionsTableOrderingComposer(
                $db: $db,
                $table: $db.reminderDefinitions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$ReminderOccurrencesTableAnnotationComposer
    extends Composer<_$TogetherFoundationDatabase, $ReminderOccurrencesTable> {
  $$ReminderOccurrencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get recurrenceDate => $composableBuilder(
    column: $table.recurrenceDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get stageId =>
      $composableBuilder(column: $table.stageId, builder: (column) => column);

  GeneratedColumn<int> get notificationId => $composableBuilder(
    column: $table.notificationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deliveryStateCode => $composableBuilder(
    column: $table.deliveryStateCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  $$ReminderDefinitionsTableAnnotationComposer get reminderId {
    final $$ReminderDefinitionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.reminderId,
          referencedTable: $db.reminderDefinitions,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ReminderDefinitionsTableAnnotationComposer(
                $db: $db,
                $table: $db.reminderDefinitions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  Expression<T> reminderOutcomeRevisionsRefs<T extends Object>(
    Expression<T> Function($$ReminderOutcomeRevisionsTableAnnotationComposer a)
    f,
  ) {
    final $$ReminderOutcomeRevisionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.reminderOutcomeRevisions,
          getReferencedColumn: (t) => t.occurrenceId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ReminderOutcomeRevisionsTableAnnotationComposer(
                $db: $db,
                $table: $db.reminderOutcomeRevisions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ReminderOccurrencesTableTableManager
    extends
        RootTableManager<
          _$TogetherFoundationDatabase,
          $ReminderOccurrencesTable,
          ReminderOccurrenceRow,
          $$ReminderOccurrencesTableFilterComposer,
          $$ReminderOccurrencesTableOrderingComposer,
          $$ReminderOccurrencesTableAnnotationComposer,
          $$ReminderOccurrencesTableCreateCompanionBuilder,
          $$ReminderOccurrencesTableUpdateCompanionBuilder,
          (ReminderOccurrenceRow, $$ReminderOccurrencesTableReferences),
          ReminderOccurrenceRow,
          PrefetchHooks Function({
            bool reminderId,
            bool reminderOutcomeRevisionsRefs,
          })
        > {
  $$ReminderOccurrencesTableTableManager(
    _$TogetherFoundationDatabase db,
    $ReminderOccurrencesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReminderOccurrencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReminderOccurrencesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ReminderOccurrencesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> reminderId = const Value.absent(),
                Value<String> recurrenceDate = const Value.absent(),
                Value<String> stageId = const Value.absent(),
                Value<int?> notificationId = const Value.absent(),
                Value<String> deliveryStateCode = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReminderOccurrencesCompanion(
                id: id,
                reminderId: reminderId,
                recurrenceDate: recurrenceDate,
                stageId: stageId,
                notificationId: notificationId,
                deliveryStateCode: deliveryStateCode,
                payloadJson: payloadJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String reminderId,
                required String recurrenceDate,
                required String stageId,
                Value<int?> notificationId = const Value.absent(),
                required String deliveryStateCode,
                required String payloadJson,
                Value<int> rowid = const Value.absent(),
              }) => ReminderOccurrencesCompanion.insert(
                id: id,
                reminderId: reminderId,
                recurrenceDate: recurrenceDate,
                stageId: stageId,
                notificationId: notificationId,
                deliveryStateCode: deliveryStateCode,
                payloadJson: payloadJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReminderOccurrencesTable, ReminderOccurrenceRow>(
                    table,
                  ),
                  $$ReminderOccurrencesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({reminderId = false, reminderOutcomeRevisionsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (reminderOutcomeRevisionsRefs)
                      db.reminderOutcomeRevisions,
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
                        if (reminderId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.reminderId,
                            referencedTable:
                                $$ReminderOccurrencesTableReferences
                                    ._reminderIdTable(db),
                            referencedColumn:
                                $$ReminderOccurrencesTableReferences
                                    ._reminderIdTable(db)
                                    .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (reminderOutcomeRevisionsRefs)
                        await $_getPrefetchedDataByColumns<
                          ReminderOccurrenceRow,
                          $ReminderOccurrencesTable,
                          ReminderOutcomeRevisionRow,
                          $ReminderOutcomeRevisionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ReminderOccurrencesTableReferences
                              ._reminderOutcomeRevisionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ReminderOccurrencesTableReferences(
                                db,
                                table,
                                p0,
                              ).reminderOutcomeRevisionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'occurrence_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ReminderOccurrencesTableProcessedTableManager =
    ProcessedTableManager<
      _$TogetherFoundationDatabase,
      $ReminderOccurrencesTable,
      ReminderOccurrenceRow,
      $$ReminderOccurrencesTableFilterComposer,
      $$ReminderOccurrencesTableOrderingComposer,
      $$ReminderOccurrencesTableAnnotationComposer,
      $$ReminderOccurrencesTableCreateCompanionBuilder,
      $$ReminderOccurrencesTableUpdateCompanionBuilder,
      (ReminderOccurrenceRow, $$ReminderOccurrencesTableReferences),
      ReminderOccurrenceRow,
      PrefetchHooks Function({
        bool reminderId,
        bool reminderOutcomeRevisionsRefs,
      })
    >;
typedef $$ReminderOutcomeRevisionsTableCreateCompanionBuilder =
    ReminderOutcomeRevisionsCompanion Function({
      required String id,
      required String occurrenceId,
      required String outcomeCode,
      required int recordedAtMicros,
      Value<String?> correctsRevisionId,
      required String payloadJson,
      Value<int> rowid,
    });
typedef $$ReminderOutcomeRevisionsTableUpdateCompanionBuilder =
    ReminderOutcomeRevisionsCompanion Function({
      Value<String> id,
      Value<String> occurrenceId,
      Value<String> outcomeCode,
      Value<int> recordedAtMicros,
      Value<String?> correctsRevisionId,
      Value<String> payloadJson,
      Value<int> rowid,
    });

final class $$ReminderOutcomeRevisionsTableReferences
    extends
        BaseReferences<
          _$TogetherFoundationDatabase,
          $ReminderOutcomeRevisionsTable,
          ReminderOutcomeRevisionRow
        > {
  $$ReminderOutcomeRevisionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ReminderOccurrencesTable _occurrenceIdTable(
    _$TogetherFoundationDatabase db,
  ) => db.reminderOccurrences.createAlias(
    'reminder_outcome_revisions__occurrence_id__reminder_occurrences__id',
  );

  $$ReminderOccurrencesTableProcessedTableManager get occurrenceId {
    final $_column = $_itemColumn<String>('occurrence_id')!;

    final manager = $$ReminderOccurrencesTableTableManager(
      $_db,
      $_db.reminderOccurrences,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_occurrenceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ReminderOutcomeRevisionsTable _correctsRevisionIdTable(
    _$TogetherFoundationDatabase db,
  ) => db.reminderOutcomeRevisions.createAlias(
    'reminder_outcome_revisions__corrects_revision_id__reminder_outcome_revisions__id',
  );

  $$ReminderOutcomeRevisionsTableProcessedTableManager? get correctsRevisionId {
    final $_column = $_itemColumn<String>('corrects_revision_id');
    if ($_column == null) return null;
    final manager = $$ReminderOutcomeRevisionsTableTableManager(
      $_db,
      $_db.reminderOutcomeRevisions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_correctsRevisionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ReminderOutcomeRevisionsTableFilterComposer
    extends
        Composer<_$TogetherFoundationDatabase, $ReminderOutcomeRevisionsTable> {
  $$ReminderOutcomeRevisionsTableFilterComposer({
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

  ColumnFilters<String> get outcomeCode => $composableBuilder(
    column: $table.outcomeCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recordedAtMicros => $composableBuilder(
    column: $table.recordedAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  $$ReminderOccurrencesTableFilterComposer get occurrenceId {
    final $$ReminderOccurrencesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.occurrenceId,
      referencedTable: $db.reminderOccurrences,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReminderOccurrencesTableFilterComposer(
            $db: $db,
            $table: $db.reminderOccurrences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ReminderOutcomeRevisionsTableFilterComposer get correctsRevisionId {
    final $$ReminderOutcomeRevisionsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.correctsRevisionId,
          referencedTable: $db.reminderOutcomeRevisions,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ReminderOutcomeRevisionsTableFilterComposer(
                $db: $db,
                $table: $db.reminderOutcomeRevisions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$ReminderOutcomeRevisionsTableOrderingComposer
    extends
        Composer<_$TogetherFoundationDatabase, $ReminderOutcomeRevisionsTable> {
  $$ReminderOutcomeRevisionsTableOrderingComposer({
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

  ColumnOrderings<String> get outcomeCode => $composableBuilder(
    column: $table.outcomeCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recordedAtMicros => $composableBuilder(
    column: $table.recordedAtMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  $$ReminderOccurrencesTableOrderingComposer get occurrenceId {
    final $$ReminderOccurrencesTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.occurrenceId,
          referencedTable: $db.reminderOccurrences,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ReminderOccurrencesTableOrderingComposer(
                $db: $db,
                $table: $db.reminderOccurrences,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$ReminderOutcomeRevisionsTableOrderingComposer get correctsRevisionId {
    final $$ReminderOutcomeRevisionsTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.correctsRevisionId,
          referencedTable: $db.reminderOutcomeRevisions,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ReminderOutcomeRevisionsTableOrderingComposer(
                $db: $db,
                $table: $db.reminderOutcomeRevisions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$ReminderOutcomeRevisionsTableAnnotationComposer
    extends
        Composer<_$TogetherFoundationDatabase, $ReminderOutcomeRevisionsTable> {
  $$ReminderOutcomeRevisionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get outcomeCode => $composableBuilder(
    column: $table.outcomeCode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get recordedAtMicros => $composableBuilder(
    column: $table.recordedAtMicros,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  $$ReminderOccurrencesTableAnnotationComposer get occurrenceId {
    final $$ReminderOccurrencesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.occurrenceId,
          referencedTable: $db.reminderOccurrences,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ReminderOccurrencesTableAnnotationComposer(
                $db: $db,
                $table: $db.reminderOccurrences,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$ReminderOutcomeRevisionsTableAnnotationComposer get correctsRevisionId {
    final $$ReminderOutcomeRevisionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.correctsRevisionId,
          referencedTable: $db.reminderOutcomeRevisions,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ReminderOutcomeRevisionsTableAnnotationComposer(
                $db: $db,
                $table: $db.reminderOutcomeRevisions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$ReminderOutcomeRevisionsTableTableManager
    extends
        RootTableManager<
          _$TogetherFoundationDatabase,
          $ReminderOutcomeRevisionsTable,
          ReminderOutcomeRevisionRow,
          $$ReminderOutcomeRevisionsTableFilterComposer,
          $$ReminderOutcomeRevisionsTableOrderingComposer,
          $$ReminderOutcomeRevisionsTableAnnotationComposer,
          $$ReminderOutcomeRevisionsTableCreateCompanionBuilder,
          $$ReminderOutcomeRevisionsTableUpdateCompanionBuilder,
          (
            ReminderOutcomeRevisionRow,
            $$ReminderOutcomeRevisionsTableReferences,
          ),
          ReminderOutcomeRevisionRow,
          PrefetchHooks Function({bool occurrenceId, bool correctsRevisionId})
        > {
  $$ReminderOutcomeRevisionsTableTableManager(
    _$TogetherFoundationDatabase db,
    $ReminderOutcomeRevisionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReminderOutcomeRevisionsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ReminderOutcomeRevisionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ReminderOutcomeRevisionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> occurrenceId = const Value.absent(),
                Value<String> outcomeCode = const Value.absent(),
                Value<int> recordedAtMicros = const Value.absent(),
                Value<String?> correctsRevisionId = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReminderOutcomeRevisionsCompanion(
                id: id,
                occurrenceId: occurrenceId,
                outcomeCode: outcomeCode,
                recordedAtMicros: recordedAtMicros,
                correctsRevisionId: correctsRevisionId,
                payloadJson: payloadJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String occurrenceId,
                required String outcomeCode,
                required int recordedAtMicros,
                Value<String?> correctsRevisionId = const Value.absent(),
                required String payloadJson,
                Value<int> rowid = const Value.absent(),
              }) => ReminderOutcomeRevisionsCompanion.insert(
                id: id,
                occurrenceId: occurrenceId,
                outcomeCode: outcomeCode,
                recordedAtMicros: recordedAtMicros,
                correctsRevisionId: correctsRevisionId,
                payloadJson: payloadJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $ReminderOutcomeRevisionsTable,
                    ReminderOutcomeRevisionRow
                  >(table),
                  $$ReminderOutcomeRevisionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({occurrenceId = false, correctsRevisionId = false}) {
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
                        if (occurrenceId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.occurrenceId,
                            referencedTable:
                                $$ReminderOutcomeRevisionsTableReferences
                                    ._occurrenceIdTable(db),
                            referencedColumn:
                                $$ReminderOutcomeRevisionsTableReferences
                                    ._occurrenceIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (correctsRevisionId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.correctsRevisionId,
                            referencedTable:
                                $$ReminderOutcomeRevisionsTableReferences
                                    ._correctsRevisionIdTable(db),
                            referencedColumn:
                                $$ReminderOutcomeRevisionsTableReferences
                                    ._correctsRevisionIdTable(db)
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

typedef $$ReminderOutcomeRevisionsTableProcessedTableManager =
    ProcessedTableManager<
      _$TogetherFoundationDatabase,
      $ReminderOutcomeRevisionsTable,
      ReminderOutcomeRevisionRow,
      $$ReminderOutcomeRevisionsTableFilterComposer,
      $$ReminderOutcomeRevisionsTableOrderingComposer,
      $$ReminderOutcomeRevisionsTableAnnotationComposer,
      $$ReminderOutcomeRevisionsTableCreateCompanionBuilder,
      $$ReminderOutcomeRevisionsTableUpdateCompanionBuilder,
      (ReminderOutcomeRevisionRow, $$ReminderOutcomeRevisionsTableReferences),
      ReminderOutcomeRevisionRow,
      PrefetchHooks Function({bool occurrenceId, bool correctsRevisionId})
    >;
typedef $$CompletionIdempotencyTableCreateCompanionBuilder =
    CompletionIdempotencyCompanion Function({
      required String idempotencyKey,
      required String operationKind,
      required String aggregateId,
      required String childId,
      required String actionId,
      required int completedAtMicros,
      Value<String?> revisionId,
      Value<int> rowid,
    });
typedef $$CompletionIdempotencyTableUpdateCompanionBuilder =
    CompletionIdempotencyCompanion Function({
      Value<String> idempotencyKey,
      Value<String> operationKind,
      Value<String> aggregateId,
      Value<String> childId,
      Value<String> actionId,
      Value<int> completedAtMicros,
      Value<String?> revisionId,
      Value<int> rowid,
    });

class $$CompletionIdempotencyTableFilterComposer
    extends
        Composer<_$TogetherFoundationDatabase, $CompletionIdempotencyTable> {
  $$CompletionIdempotencyTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operationKind => $composableBuilder(
    column: $table.operationKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aggregateId => $composableBuilder(
    column: $table.aggregateId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get actionId => $composableBuilder(
    column: $table.actionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completedAtMicros => $composableBuilder(
    column: $table.completedAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get revisionId => $composableBuilder(
    column: $table.revisionId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CompletionIdempotencyTableOrderingComposer
    extends
        Composer<_$TogetherFoundationDatabase, $CompletionIdempotencyTable> {
  $$CompletionIdempotencyTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operationKind => $composableBuilder(
    column: $table.operationKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aggregateId => $composableBuilder(
    column: $table.aggregateId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actionId => $composableBuilder(
    column: $table.actionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completedAtMicros => $composableBuilder(
    column: $table.completedAtMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get revisionId => $composableBuilder(
    column: $table.revisionId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CompletionIdempotencyTableAnnotationComposer
    extends
        Composer<_$TogetherFoundationDatabase, $CompletionIdempotencyTable> {
  $$CompletionIdempotencyTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get operationKind => $composableBuilder(
    column: $table.operationKind,
    builder: (column) => column,
  );

  GeneratedColumn<String> get aggregateId => $composableBuilder(
    column: $table.aggregateId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get childId =>
      $composableBuilder(column: $table.childId, builder: (column) => column);

  GeneratedColumn<String> get actionId =>
      $composableBuilder(column: $table.actionId, builder: (column) => column);

  GeneratedColumn<int> get completedAtMicros => $composableBuilder(
    column: $table.completedAtMicros,
    builder: (column) => column,
  );

  GeneratedColumn<String> get revisionId => $composableBuilder(
    column: $table.revisionId,
    builder: (column) => column,
  );
}

class $$CompletionIdempotencyTableTableManager
    extends
        RootTableManager<
          _$TogetherFoundationDatabase,
          $CompletionIdempotencyTable,
          CompletionIdempotencyRow,
          $$CompletionIdempotencyTableFilterComposer,
          $$CompletionIdempotencyTableOrderingComposer,
          $$CompletionIdempotencyTableAnnotationComposer,
          $$CompletionIdempotencyTableCreateCompanionBuilder,
          $$CompletionIdempotencyTableUpdateCompanionBuilder,
          (
            CompletionIdempotencyRow,
            BaseReferences<
              _$TogetherFoundationDatabase,
              $CompletionIdempotencyTable,
              CompletionIdempotencyRow
            >,
          ),
          CompletionIdempotencyRow,
          PrefetchHooks Function()
        > {
  $$CompletionIdempotencyTableTableManager(
    _$TogetherFoundationDatabase db,
    $CompletionIdempotencyTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CompletionIdempotencyTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$CompletionIdempotencyTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CompletionIdempotencyTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> idempotencyKey = const Value.absent(),
                Value<String> operationKind = const Value.absent(),
                Value<String> aggregateId = const Value.absent(),
                Value<String> childId = const Value.absent(),
                Value<String> actionId = const Value.absent(),
                Value<int> completedAtMicros = const Value.absent(),
                Value<String?> revisionId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CompletionIdempotencyCompanion(
                idempotencyKey: idempotencyKey,
                operationKind: operationKind,
                aggregateId: aggregateId,
                childId: childId,
                actionId: actionId,
                completedAtMicros: completedAtMicros,
                revisionId: revisionId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String idempotencyKey,
                required String operationKind,
                required String aggregateId,
                required String childId,
                required String actionId,
                required int completedAtMicros,
                Value<String?> revisionId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CompletionIdempotencyCompanion.insert(
                idempotencyKey: idempotencyKey,
                operationKind: operationKind,
                aggregateId: aggregateId,
                childId: childId,
                actionId: actionId,
                completedAtMicros: completedAtMicros,
                revisionId: revisionId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $CompletionIdempotencyTable,
                    CompletionIdempotencyRow
                  >(table),
                  BaseReferences<
                    _$TogetherFoundationDatabase,
                    $CompletionIdempotencyTable,
                    CompletionIdempotencyRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CompletionIdempotencyTableProcessedTableManager =
    ProcessedTableManager<
      _$TogetherFoundationDatabase,
      $CompletionIdempotencyTable,
      CompletionIdempotencyRow,
      $$CompletionIdempotencyTableFilterComposer,
      $$CompletionIdempotencyTableOrderingComposer,
      $$CompletionIdempotencyTableAnnotationComposer,
      $$CompletionIdempotencyTableCreateCompanionBuilder,
      $$CompletionIdempotencyTableUpdateCompanionBuilder,
      (
        CompletionIdempotencyRow,
        BaseReferences<
          _$TogetherFoundationDatabase,
          $CompletionIdempotencyTable,
          CompletionIdempotencyRow
        >,
      ),
      CompletionIdempotencyRow,
      PrefetchHooks Function()
    >;
typedef $$AvailabilityRulesTableCreateCompanionBuilder =
    AvailabilityRulesCompanion Function({
      required String id,
      required String subjectCode,
      required String provenanceCode,
      Value<String?> effectiveFrom,
      Value<String?> expiresOn,
      required String payloadJson,
      Value<int> rowid,
    });
typedef $$AvailabilityRulesTableUpdateCompanionBuilder =
    AvailabilityRulesCompanion Function({
      Value<String> id,
      Value<String> subjectCode,
      Value<String> provenanceCode,
      Value<String?> effectiveFrom,
      Value<String?> expiresOn,
      Value<String> payloadJson,
      Value<int> rowid,
    });

class $$AvailabilityRulesTableFilterComposer
    extends Composer<_$TogetherFoundationDatabase, $AvailabilityRulesTable> {
  $$AvailabilityRulesTableFilterComposer({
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

  ColumnFilters<String> get subjectCode => $composableBuilder(
    column: $table.subjectCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get provenanceCode => $composableBuilder(
    column: $table.provenanceCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get effectiveFrom => $composableBuilder(
    column: $table.effectiveFrom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expiresOn => $composableBuilder(
    column: $table.expiresOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AvailabilityRulesTableOrderingComposer
    extends Composer<_$TogetherFoundationDatabase, $AvailabilityRulesTable> {
  $$AvailabilityRulesTableOrderingComposer({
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

  ColumnOrderings<String> get subjectCode => $composableBuilder(
    column: $table.subjectCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get provenanceCode => $composableBuilder(
    column: $table.provenanceCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get effectiveFrom => $composableBuilder(
    column: $table.effectiveFrom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expiresOn => $composableBuilder(
    column: $table.expiresOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AvailabilityRulesTableAnnotationComposer
    extends Composer<_$TogetherFoundationDatabase, $AvailabilityRulesTable> {
  $$AvailabilityRulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get subjectCode => $composableBuilder(
    column: $table.subjectCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get provenanceCode => $composableBuilder(
    column: $table.provenanceCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get effectiveFrom => $composableBuilder(
    column: $table.effectiveFrom,
    builder: (column) => column,
  );

  GeneratedColumn<String> get expiresOn =>
      $composableBuilder(column: $table.expiresOn, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );
}

class $$AvailabilityRulesTableTableManager
    extends
        RootTableManager<
          _$TogetherFoundationDatabase,
          $AvailabilityRulesTable,
          AvailabilityRuleRow,
          $$AvailabilityRulesTableFilterComposer,
          $$AvailabilityRulesTableOrderingComposer,
          $$AvailabilityRulesTableAnnotationComposer,
          $$AvailabilityRulesTableCreateCompanionBuilder,
          $$AvailabilityRulesTableUpdateCompanionBuilder,
          (
            AvailabilityRuleRow,
            BaseReferences<
              _$TogetherFoundationDatabase,
              $AvailabilityRulesTable,
              AvailabilityRuleRow
            >,
          ),
          AvailabilityRuleRow,
          PrefetchHooks Function()
        > {
  $$AvailabilityRulesTableTableManager(
    _$TogetherFoundationDatabase db,
    $AvailabilityRulesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AvailabilityRulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AvailabilityRulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AvailabilityRulesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> subjectCode = const Value.absent(),
                Value<String> provenanceCode = const Value.absent(),
                Value<String?> effectiveFrom = const Value.absent(),
                Value<String?> expiresOn = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AvailabilityRulesCompanion(
                id: id,
                subjectCode: subjectCode,
                provenanceCode: provenanceCode,
                effectiveFrom: effectiveFrom,
                expiresOn: expiresOn,
                payloadJson: payloadJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String subjectCode,
                required String provenanceCode,
                Value<String?> effectiveFrom = const Value.absent(),
                Value<String?> expiresOn = const Value.absent(),
                required String payloadJson,
                Value<int> rowid = const Value.absent(),
              }) => AvailabilityRulesCompanion.insert(
                id: id,
                subjectCode: subjectCode,
                provenanceCode: provenanceCode,
                effectiveFrom: effectiveFrom,
                expiresOn: expiresOn,
                payloadJson: payloadJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AvailabilityRulesTable, AvailabilityRuleRow>(
                    table,
                  ),
                  BaseReferences<
                    _$TogetherFoundationDatabase,
                    $AvailabilityRulesTable,
                    AvailabilityRuleRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AvailabilityRulesTableProcessedTableManager =
    ProcessedTableManager<
      _$TogetherFoundationDatabase,
      $AvailabilityRulesTable,
      AvailabilityRuleRow,
      $$AvailabilityRulesTableFilterComposer,
      $$AvailabilityRulesTableOrderingComposer,
      $$AvailabilityRulesTableAnnotationComposer,
      $$AvailabilityRulesTableCreateCompanionBuilder,
      $$AvailabilityRulesTableUpdateCompanionBuilder,
      (
        AvailabilityRuleRow,
        BaseReferences<
          _$TogetherFoundationDatabase,
          $AvailabilityRulesTable,
          AvailabilityRuleRow
        >,
      ),
      AvailabilityRuleRow,
      PrefetchHooks Function()
    >;
typedef $$AvailabilityExceptionsTableCreateCompanionBuilder =
    AvailabilityExceptionsCompanion Function({
      required String id,
      required String subjectCode,
      required String provenanceCode,
      required String date,
      Value<String?> expiresOn,
      required String payloadJson,
      Value<int> rowid,
    });
typedef $$AvailabilityExceptionsTableUpdateCompanionBuilder =
    AvailabilityExceptionsCompanion Function({
      Value<String> id,
      Value<String> subjectCode,
      Value<String> provenanceCode,
      Value<String> date,
      Value<String?> expiresOn,
      Value<String> payloadJson,
      Value<int> rowid,
    });

class $$AvailabilityExceptionsTableFilterComposer
    extends
        Composer<_$TogetherFoundationDatabase, $AvailabilityExceptionsTable> {
  $$AvailabilityExceptionsTableFilterComposer({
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

  ColumnFilters<String> get subjectCode => $composableBuilder(
    column: $table.subjectCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get provenanceCode => $composableBuilder(
    column: $table.provenanceCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expiresOn => $composableBuilder(
    column: $table.expiresOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AvailabilityExceptionsTableOrderingComposer
    extends
        Composer<_$TogetherFoundationDatabase, $AvailabilityExceptionsTable> {
  $$AvailabilityExceptionsTableOrderingComposer({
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

  ColumnOrderings<String> get subjectCode => $composableBuilder(
    column: $table.subjectCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get provenanceCode => $composableBuilder(
    column: $table.provenanceCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expiresOn => $composableBuilder(
    column: $table.expiresOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AvailabilityExceptionsTableAnnotationComposer
    extends
        Composer<_$TogetherFoundationDatabase, $AvailabilityExceptionsTable> {
  $$AvailabilityExceptionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get subjectCode => $composableBuilder(
    column: $table.subjectCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get provenanceCode => $composableBuilder(
    column: $table.provenanceCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get expiresOn =>
      $composableBuilder(column: $table.expiresOn, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );
}

class $$AvailabilityExceptionsTableTableManager
    extends
        RootTableManager<
          _$TogetherFoundationDatabase,
          $AvailabilityExceptionsTable,
          AvailabilityExceptionRow,
          $$AvailabilityExceptionsTableFilterComposer,
          $$AvailabilityExceptionsTableOrderingComposer,
          $$AvailabilityExceptionsTableAnnotationComposer,
          $$AvailabilityExceptionsTableCreateCompanionBuilder,
          $$AvailabilityExceptionsTableUpdateCompanionBuilder,
          (
            AvailabilityExceptionRow,
            BaseReferences<
              _$TogetherFoundationDatabase,
              $AvailabilityExceptionsTable,
              AvailabilityExceptionRow
            >,
          ),
          AvailabilityExceptionRow,
          PrefetchHooks Function()
        > {
  $$AvailabilityExceptionsTableTableManager(
    _$TogetherFoundationDatabase db,
    $AvailabilityExceptionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AvailabilityExceptionsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$AvailabilityExceptionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$AvailabilityExceptionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> subjectCode = const Value.absent(),
                Value<String> provenanceCode = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String?> expiresOn = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AvailabilityExceptionsCompanion(
                id: id,
                subjectCode: subjectCode,
                provenanceCode: provenanceCode,
                date: date,
                expiresOn: expiresOn,
                payloadJson: payloadJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String subjectCode,
                required String provenanceCode,
                required String date,
                Value<String?> expiresOn = const Value.absent(),
                required String payloadJson,
                Value<int> rowid = const Value.absent(),
              }) => AvailabilityExceptionsCompanion.insert(
                id: id,
                subjectCode: subjectCode,
                provenanceCode: provenanceCode,
                date: date,
                expiresOn: expiresOn,
                payloadJson: payloadJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $AvailabilityExceptionsTable,
                    AvailabilityExceptionRow
                  >(table),
                  BaseReferences<
                    _$TogetherFoundationDatabase,
                    $AvailabilityExceptionsTable,
                    AvailabilityExceptionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AvailabilityExceptionsTableProcessedTableManager =
    ProcessedTableManager<
      _$TogetherFoundationDatabase,
      $AvailabilityExceptionsTable,
      AvailabilityExceptionRow,
      $$AvailabilityExceptionsTableFilterComposer,
      $$AvailabilityExceptionsTableOrderingComposer,
      $$AvailabilityExceptionsTableAnnotationComposer,
      $$AvailabilityExceptionsTableCreateCompanionBuilder,
      $$AvailabilityExceptionsTableUpdateCompanionBuilder,
      (
        AvailabilityExceptionRow,
        BaseReferences<
          _$TogetherFoundationDatabase,
          $AvailabilityExceptionsTable,
          AvailabilityExceptionRow
        >,
      ),
      AvailabilityExceptionRow,
      PrefetchHooks Function()
    >;
typedef $$KnownCommitmentsTableCreateCompanionBuilder =
    KnownCommitmentsCompanion Function({
      required String id,
      required String subjectCode,
      required String provenanceCode,
      required String date,
      Value<String?> endDate,
      required String timeZoneId,
      Value<String?> expiresOn,
      required String payloadJson,
      Value<int> rowid,
    });
typedef $$KnownCommitmentsTableUpdateCompanionBuilder =
    KnownCommitmentsCompanion Function({
      Value<String> id,
      Value<String> subjectCode,
      Value<String> provenanceCode,
      Value<String> date,
      Value<String?> endDate,
      Value<String> timeZoneId,
      Value<String?> expiresOn,
      Value<String> payloadJson,
      Value<int> rowid,
    });

class $$KnownCommitmentsTableFilterComposer
    extends Composer<_$TogetherFoundationDatabase, $KnownCommitmentsTable> {
  $$KnownCommitmentsTableFilterComposer({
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

  ColumnFilters<String> get subjectCode => $composableBuilder(
    column: $table.subjectCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get provenanceCode => $composableBuilder(
    column: $table.provenanceCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeZoneId => $composableBuilder(
    column: $table.timeZoneId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expiresOn => $composableBuilder(
    column: $table.expiresOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KnownCommitmentsTableOrderingComposer
    extends Composer<_$TogetherFoundationDatabase, $KnownCommitmentsTable> {
  $$KnownCommitmentsTableOrderingComposer({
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

  ColumnOrderings<String> get subjectCode => $composableBuilder(
    column: $table.subjectCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get provenanceCode => $composableBuilder(
    column: $table.provenanceCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeZoneId => $composableBuilder(
    column: $table.timeZoneId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expiresOn => $composableBuilder(
    column: $table.expiresOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KnownCommitmentsTableAnnotationComposer
    extends Composer<_$TogetherFoundationDatabase, $KnownCommitmentsTable> {
  $$KnownCommitmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get subjectCode => $composableBuilder(
    column: $table.subjectCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get provenanceCode => $composableBuilder(
    column: $table.provenanceCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<String> get timeZoneId => $composableBuilder(
    column: $table.timeZoneId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get expiresOn =>
      $composableBuilder(column: $table.expiresOn, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );
}

class $$KnownCommitmentsTableTableManager
    extends
        RootTableManager<
          _$TogetherFoundationDatabase,
          $KnownCommitmentsTable,
          KnownCommitmentRow,
          $$KnownCommitmentsTableFilterComposer,
          $$KnownCommitmentsTableOrderingComposer,
          $$KnownCommitmentsTableAnnotationComposer,
          $$KnownCommitmentsTableCreateCompanionBuilder,
          $$KnownCommitmentsTableUpdateCompanionBuilder,
          (
            KnownCommitmentRow,
            BaseReferences<
              _$TogetherFoundationDatabase,
              $KnownCommitmentsTable,
              KnownCommitmentRow
            >,
          ),
          KnownCommitmentRow,
          PrefetchHooks Function()
        > {
  $$KnownCommitmentsTableTableManager(
    _$TogetherFoundationDatabase db,
    $KnownCommitmentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KnownCommitmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KnownCommitmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KnownCommitmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> subjectCode = const Value.absent(),
                Value<String> provenanceCode = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String?> endDate = const Value.absent(),
                Value<String> timeZoneId = const Value.absent(),
                Value<String?> expiresOn = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KnownCommitmentsCompanion(
                id: id,
                subjectCode: subjectCode,
                provenanceCode: provenanceCode,
                date: date,
                endDate: endDate,
                timeZoneId: timeZoneId,
                expiresOn: expiresOn,
                payloadJson: payloadJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String subjectCode,
                required String provenanceCode,
                required String date,
                Value<String?> endDate = const Value.absent(),
                required String timeZoneId,
                Value<String?> expiresOn = const Value.absent(),
                required String payloadJson,
                Value<int> rowid = const Value.absent(),
              }) => KnownCommitmentsCompanion.insert(
                id: id,
                subjectCode: subjectCode,
                provenanceCode: provenanceCode,
                date: date,
                endDate: endDate,
                timeZoneId: timeZoneId,
                expiresOn: expiresOn,
                payloadJson: payloadJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KnownCommitmentsTable, KnownCommitmentRow>(
                    table,
                  ),
                  BaseReferences<
                    _$TogetherFoundationDatabase,
                    $KnownCommitmentsTable,
                    KnownCommitmentRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KnownCommitmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$TogetherFoundationDatabase,
      $KnownCommitmentsTable,
      KnownCommitmentRow,
      $$KnownCommitmentsTableFilterComposer,
      $$KnownCommitmentsTableOrderingComposer,
      $$KnownCommitmentsTableAnnotationComposer,
      $$KnownCommitmentsTableCreateCompanionBuilder,
      $$KnownCommitmentsTableUpdateCompanionBuilder,
      (
        KnownCommitmentRow,
        BaseReferences<
          _$TogetherFoundationDatabase,
          $KnownCommitmentsTable,
          KnownCommitmentRow
        >,
      ),
      KnownCommitmentRow,
      PrefetchHooks Function()
    >;
typedef $$PersonalGoalsTableCreateCompanionBuilder =
    PersonalGoalsCompanion Function({
      required String id,
      required String title,
      Value<String?> categoryCode,
      required int targetCount,
      required String frequencyCode,
      required String statusCode,
      required int createdAtMicros,
      required String payloadJson,
      Value<int> rowid,
    });
typedef $$PersonalGoalsTableUpdateCompanionBuilder =
    PersonalGoalsCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String?> categoryCode,
      Value<int> targetCount,
      Value<String> frequencyCode,
      Value<String> statusCode,
      Value<int> createdAtMicros,
      Value<String> payloadJson,
      Value<int> rowid,
    });

class $$PersonalGoalsTableFilterComposer
    extends Composer<_$TogetherFoundationDatabase, $PersonalGoalsTable> {
  $$PersonalGoalsTableFilterComposer({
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

  ColumnFilters<String> get categoryCode => $composableBuilder(
    column: $table.categoryCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetCount => $composableBuilder(
    column: $table.targetCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get frequencyCode => $composableBuilder(
    column: $table.frequencyCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get statusCode => $composableBuilder(
    column: $table.statusCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PersonalGoalsTableOrderingComposer
    extends Composer<_$TogetherFoundationDatabase, $PersonalGoalsTable> {
  $$PersonalGoalsTableOrderingComposer({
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

  ColumnOrderings<String> get categoryCode => $composableBuilder(
    column: $table.categoryCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetCount => $composableBuilder(
    column: $table.targetCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get frequencyCode => $composableBuilder(
    column: $table.frequencyCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get statusCode => $composableBuilder(
    column: $table.statusCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PersonalGoalsTableAnnotationComposer
    extends Composer<_$TogetherFoundationDatabase, $PersonalGoalsTable> {
  $$PersonalGoalsTableAnnotationComposer({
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

  GeneratedColumn<String> get categoryCode => $composableBuilder(
    column: $table.categoryCode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get targetCount => $composableBuilder(
    column: $table.targetCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get frequencyCode => $composableBuilder(
    column: $table.frequencyCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get statusCode => $composableBuilder(
    column: $table.statusCode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );
}

class $$PersonalGoalsTableTableManager
    extends
        RootTableManager<
          _$TogetherFoundationDatabase,
          $PersonalGoalsTable,
          PersonalGoalRow,
          $$PersonalGoalsTableFilterComposer,
          $$PersonalGoalsTableOrderingComposer,
          $$PersonalGoalsTableAnnotationComposer,
          $$PersonalGoalsTableCreateCompanionBuilder,
          $$PersonalGoalsTableUpdateCompanionBuilder,
          (
            PersonalGoalRow,
            BaseReferences<
              _$TogetherFoundationDatabase,
              $PersonalGoalsTable,
              PersonalGoalRow
            >,
          ),
          PersonalGoalRow,
          PrefetchHooks Function()
        > {
  $$PersonalGoalsTableTableManager(
    _$TogetherFoundationDatabase db,
    $PersonalGoalsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PersonalGoalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PersonalGoalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PersonalGoalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> categoryCode = const Value.absent(),
                Value<int> targetCount = const Value.absent(),
                Value<String> frequencyCode = const Value.absent(),
                Value<String> statusCode = const Value.absent(),
                Value<int> createdAtMicros = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PersonalGoalsCompanion(
                id: id,
                title: title,
                categoryCode: categoryCode,
                targetCount: targetCount,
                frequencyCode: frequencyCode,
                statusCode: statusCode,
                createdAtMicros: createdAtMicros,
                payloadJson: payloadJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                Value<String?> categoryCode = const Value.absent(),
                required int targetCount,
                required String frequencyCode,
                required String statusCode,
                required int createdAtMicros,
                required String payloadJson,
                Value<int> rowid = const Value.absent(),
              }) => PersonalGoalsCompanion.insert(
                id: id,
                title: title,
                categoryCode: categoryCode,
                targetCount: targetCount,
                frequencyCode: frequencyCode,
                statusCode: statusCode,
                createdAtMicros: createdAtMicros,
                payloadJson: payloadJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PersonalGoalsTable, PersonalGoalRow>(table),
                  BaseReferences<
                    _$TogetherFoundationDatabase,
                    $PersonalGoalsTable,
                    PersonalGoalRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PersonalGoalsTableProcessedTableManager =
    ProcessedTableManager<
      _$TogetherFoundationDatabase,
      $PersonalGoalsTable,
      PersonalGoalRow,
      $$PersonalGoalsTableFilterComposer,
      $$PersonalGoalsTableOrderingComposer,
      $$PersonalGoalsTableAnnotationComposer,
      $$PersonalGoalsTableCreateCompanionBuilder,
      $$PersonalGoalsTableUpdateCompanionBuilder,
      (
        PersonalGoalRow,
        BaseReferences<
          _$TogetherFoundationDatabase,
          $PersonalGoalsTable,
          PersonalGoalRow
        >,
      ),
      PersonalGoalRow,
      PrefetchHooks Function()
    >;
typedef $$PlanBudgetsTableCreateCompanionBuilder =
    PlanBudgetsCompanion Function({
      required String planId,
      required String currencyCode,
      required int minorUnits,
      Value<int?> spendingLimitMinorUnits,
      required int createdAtMicros,
      required int updatedAtMicros,
      required String payloadJson,
      Value<int> rowid,
    });
typedef $$PlanBudgetsTableUpdateCompanionBuilder =
    PlanBudgetsCompanion Function({
      Value<String> planId,
      Value<String> currencyCode,
      Value<int> minorUnits,
      Value<int?> spendingLimitMinorUnits,
      Value<int> createdAtMicros,
      Value<int> updatedAtMicros,
      Value<String> payloadJson,
      Value<int> rowid,
    });

final class $$PlanBudgetsTableReferences
    extends
        BaseReferences<
          _$TogetherFoundationDatabase,
          $PlanBudgetsTable,
          PlanBudgetRow
        > {
  $$PlanBudgetsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MomentPlansTable _planIdTable(_$TogetherFoundationDatabase db) =>
      db.momentPlans.createAlias('plan_budgets__plan_id__moment_plans__id');

  $$MomentPlansTableProcessedTableManager get planId {
    final $_column = $_itemColumn<String>('plan_id')!;

    final manager = $$MomentPlansTableTableManager(
      $_db,
      $_db.momentPlans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_planIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PlanBudgetsTableFilterComposer
    extends Composer<_$TogetherFoundationDatabase, $PlanBudgetsTable> {
  $$PlanBudgetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get currencyCode => $composableBuilder(
    column: $table.currencyCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minorUnits => $composableBuilder(
    column: $table.minorUnits,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get spendingLimitMinorUnits => $composableBuilder(
    column: $table.spendingLimitMinorUnits,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMicros => $composableBuilder(
    column: $table.updatedAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  $$MomentPlansTableFilterComposer get planId {
    final $$MomentPlansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.momentPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MomentPlansTableFilterComposer(
            $db: $db,
            $table: $db.momentPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlanBudgetsTableOrderingComposer
    extends Composer<_$TogetherFoundationDatabase, $PlanBudgetsTable> {
  $$PlanBudgetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get currencyCode => $composableBuilder(
    column: $table.currencyCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minorUnits => $composableBuilder(
    column: $table.minorUnits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get spendingLimitMinorUnits => $composableBuilder(
    column: $table.spendingLimitMinorUnits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMicros => $composableBuilder(
    column: $table.updatedAtMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  $$MomentPlansTableOrderingComposer get planId {
    final $$MomentPlansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.momentPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MomentPlansTableOrderingComposer(
            $db: $db,
            $table: $db.momentPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlanBudgetsTableAnnotationComposer
    extends Composer<_$TogetherFoundationDatabase, $PlanBudgetsTable> {
  $$PlanBudgetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get currencyCode => $composableBuilder(
    column: $table.currencyCode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get minorUnits => $composableBuilder(
    column: $table.minorUnits,
    builder: (column) => column,
  );

  GeneratedColumn<int> get spendingLimitMinorUnits => $composableBuilder(
    column: $table.spendingLimitMinorUnits,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMicros => $composableBuilder(
    column: $table.updatedAtMicros,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  $$MomentPlansTableAnnotationComposer get planId {
    final $$MomentPlansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.momentPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MomentPlansTableAnnotationComposer(
            $db: $db,
            $table: $db.momentPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlanBudgetsTableTableManager
    extends
        RootTableManager<
          _$TogetherFoundationDatabase,
          $PlanBudgetsTable,
          PlanBudgetRow,
          $$PlanBudgetsTableFilterComposer,
          $$PlanBudgetsTableOrderingComposer,
          $$PlanBudgetsTableAnnotationComposer,
          $$PlanBudgetsTableCreateCompanionBuilder,
          $$PlanBudgetsTableUpdateCompanionBuilder,
          (PlanBudgetRow, $$PlanBudgetsTableReferences),
          PlanBudgetRow,
          PrefetchHooks Function({bool planId})
        > {
  $$PlanBudgetsTableTableManager(
    _$TogetherFoundationDatabase db,
    $PlanBudgetsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlanBudgetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlanBudgetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlanBudgetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> planId = const Value.absent(),
                Value<String> currencyCode = const Value.absent(),
                Value<int> minorUnits = const Value.absent(),
                Value<int?> spendingLimitMinorUnits = const Value.absent(),
                Value<int> createdAtMicros = const Value.absent(),
                Value<int> updatedAtMicros = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlanBudgetsCompanion(
                planId: planId,
                currencyCode: currencyCode,
                minorUnits: minorUnits,
                spendingLimitMinorUnits: spendingLimitMinorUnits,
                createdAtMicros: createdAtMicros,
                updatedAtMicros: updatedAtMicros,
                payloadJson: payloadJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String planId,
                required String currencyCode,
                required int minorUnits,
                Value<int?> spendingLimitMinorUnits = const Value.absent(),
                required int createdAtMicros,
                required int updatedAtMicros,
                required String payloadJson,
                Value<int> rowid = const Value.absent(),
              }) => PlanBudgetsCompanion.insert(
                planId: planId,
                currencyCode: currencyCode,
                minorUnits: minorUnits,
                spendingLimitMinorUnits: spendingLimitMinorUnits,
                createdAtMicros: createdAtMicros,
                updatedAtMicros: updatedAtMicros,
                payloadJson: payloadJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlanBudgetsTable, PlanBudgetRow>(table),
                  $$PlanBudgetsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({planId = false}) {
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
                    if (planId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.planId,
                        referencedTable: $$PlanBudgetsTableReferences
                            ._planIdTable(db),
                        referencedColumn: $$PlanBudgetsTableReferences
                            ._planIdTable(db)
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

typedef $$PlanBudgetsTableProcessedTableManager =
    ProcessedTableManager<
      _$TogetherFoundationDatabase,
      $PlanBudgetsTable,
      PlanBudgetRow,
      $$PlanBudgetsTableFilterComposer,
      $$PlanBudgetsTableOrderingComposer,
      $$PlanBudgetsTableAnnotationComposer,
      $$PlanBudgetsTableCreateCompanionBuilder,
      $$PlanBudgetsTableUpdateCompanionBuilder,
      (PlanBudgetRow, $$PlanBudgetsTableReferences),
      PlanBudgetRow,
      PrefetchHooks Function({bool planId})
    >;
typedef $$PlanExpensesTableCreateCompanionBuilder =
    PlanExpensesCompanion Function({
      required String id,
      required String planId,
      required String name,
      required String categoryCode,
      Value<int?> estimatedAmountMinorUnits,
      Value<int?> actualAmountMinorUnits,
      Value<String?> actualSpendingDate,
      Value<String?> notes,
      required int createdAtMicros,
      required int updatedAtMicros,
      required String payloadJson,
      Value<int> rowid,
    });
typedef $$PlanExpensesTableUpdateCompanionBuilder =
    PlanExpensesCompanion Function({
      Value<String> id,
      Value<String> planId,
      Value<String> name,
      Value<String> categoryCode,
      Value<int?> estimatedAmountMinorUnits,
      Value<int?> actualAmountMinorUnits,
      Value<String?> actualSpendingDate,
      Value<String?> notes,
      Value<int> createdAtMicros,
      Value<int> updatedAtMicros,
      Value<String> payloadJson,
      Value<int> rowid,
    });

final class $$PlanExpensesTableReferences
    extends
        BaseReferences<
          _$TogetherFoundationDatabase,
          $PlanExpensesTable,
          PlanExpenseRow
        > {
  $$PlanExpensesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MomentPlansTable _planIdTable(_$TogetherFoundationDatabase db) =>
      db.momentPlans.createAlias('plan_expenses__plan_id__moment_plans__id');

  $$MomentPlansTableProcessedTableManager get planId {
    final $_column = $_itemColumn<String>('plan_id')!;

    final manager = $$MomentPlansTableTableManager(
      $_db,
      $_db.momentPlans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_planIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PlanExpensesTableFilterComposer
    extends Composer<_$TogetherFoundationDatabase, $PlanExpensesTable> {
  $$PlanExpensesTableFilterComposer({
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

  ColumnFilters<int> get estimatedAmountMinorUnits => $composableBuilder(
    column: $table.estimatedAmountMinorUnits,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get actualAmountMinorUnits => $composableBuilder(
    column: $table.actualAmountMinorUnits,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get actualSpendingDate => $composableBuilder(
    column: $table.actualSpendingDate,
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

  ColumnFilters<int> get updatedAtMicros => $composableBuilder(
    column: $table.updatedAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  $$MomentPlansTableFilterComposer get planId {
    final $$MomentPlansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.momentPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MomentPlansTableFilterComposer(
            $db: $db,
            $table: $db.momentPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlanExpensesTableOrderingComposer
    extends Composer<_$TogetherFoundationDatabase, $PlanExpensesTable> {
  $$PlanExpensesTableOrderingComposer({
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

  ColumnOrderings<int> get estimatedAmountMinorUnits => $composableBuilder(
    column: $table.estimatedAmountMinorUnits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get actualAmountMinorUnits => $composableBuilder(
    column: $table.actualAmountMinorUnits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actualSpendingDate => $composableBuilder(
    column: $table.actualSpendingDate,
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

  ColumnOrderings<int> get updatedAtMicros => $composableBuilder(
    column: $table.updatedAtMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  $$MomentPlansTableOrderingComposer get planId {
    final $$MomentPlansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.momentPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MomentPlansTableOrderingComposer(
            $db: $db,
            $table: $db.momentPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlanExpensesTableAnnotationComposer
    extends Composer<_$TogetherFoundationDatabase, $PlanExpensesTable> {
  $$PlanExpensesTableAnnotationComposer({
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

  GeneratedColumn<int> get estimatedAmountMinorUnits => $composableBuilder(
    column: $table.estimatedAmountMinorUnits,
    builder: (column) => column,
  );

  GeneratedColumn<int> get actualAmountMinorUnits => $composableBuilder(
    column: $table.actualAmountMinorUnits,
    builder: (column) => column,
  );

  GeneratedColumn<String> get actualSpendingDate => $composableBuilder(
    column: $table.actualSpendingDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMicros => $composableBuilder(
    column: $table.updatedAtMicros,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  $$MomentPlansTableAnnotationComposer get planId {
    final $$MomentPlansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.momentPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MomentPlansTableAnnotationComposer(
            $db: $db,
            $table: $db.momentPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlanExpensesTableTableManager
    extends
        RootTableManager<
          _$TogetherFoundationDatabase,
          $PlanExpensesTable,
          PlanExpenseRow,
          $$PlanExpensesTableFilterComposer,
          $$PlanExpensesTableOrderingComposer,
          $$PlanExpensesTableAnnotationComposer,
          $$PlanExpensesTableCreateCompanionBuilder,
          $$PlanExpensesTableUpdateCompanionBuilder,
          (PlanExpenseRow, $$PlanExpensesTableReferences),
          PlanExpenseRow,
          PrefetchHooks Function({bool planId})
        > {
  $$PlanExpensesTableTableManager(
    _$TogetherFoundationDatabase db,
    $PlanExpensesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlanExpensesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlanExpensesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlanExpensesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> planId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> categoryCode = const Value.absent(),
                Value<int?> estimatedAmountMinorUnits = const Value.absent(),
                Value<int?> actualAmountMinorUnits = const Value.absent(),
                Value<String?> actualSpendingDate = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> createdAtMicros = const Value.absent(),
                Value<int> updatedAtMicros = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlanExpensesCompanion(
                id: id,
                planId: planId,
                name: name,
                categoryCode: categoryCode,
                estimatedAmountMinorUnits: estimatedAmountMinorUnits,
                actualAmountMinorUnits: actualAmountMinorUnits,
                actualSpendingDate: actualSpendingDate,
                notes: notes,
                createdAtMicros: createdAtMicros,
                updatedAtMicros: updatedAtMicros,
                payloadJson: payloadJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String planId,
                required String name,
                required String categoryCode,
                Value<int?> estimatedAmountMinorUnits = const Value.absent(),
                Value<int?> actualAmountMinorUnits = const Value.absent(),
                Value<String?> actualSpendingDate = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                required int createdAtMicros,
                required int updatedAtMicros,
                required String payloadJson,
                Value<int> rowid = const Value.absent(),
              }) => PlanExpensesCompanion.insert(
                id: id,
                planId: planId,
                name: name,
                categoryCode: categoryCode,
                estimatedAmountMinorUnits: estimatedAmountMinorUnits,
                actualAmountMinorUnits: actualAmountMinorUnits,
                actualSpendingDate: actualSpendingDate,
                notes: notes,
                createdAtMicros: createdAtMicros,
                updatedAtMicros: updatedAtMicros,
                payloadJson: payloadJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlanExpensesTable, PlanExpenseRow>(table),
                  $$PlanExpensesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({planId = false}) {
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
                    if (planId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.planId,
                        referencedTable: $$PlanExpensesTableReferences
                            ._planIdTable(db),
                        referencedColumn: $$PlanExpensesTableReferences
                            ._planIdTable(db)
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

typedef $$PlanExpensesTableProcessedTableManager =
    ProcessedTableManager<
      _$TogetherFoundationDatabase,
      $PlanExpensesTable,
      PlanExpenseRow,
      $$PlanExpensesTableFilterComposer,
      $$PlanExpensesTableOrderingComposer,
      $$PlanExpensesTableAnnotationComposer,
      $$PlanExpensesTableCreateCompanionBuilder,
      $$PlanExpensesTableUpdateCompanionBuilder,
      (PlanExpenseRow, $$PlanExpensesTableReferences),
      PlanExpenseRow,
      PrefetchHooks Function({bool planId})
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
  $$CalendarSourcesTableTableManager get calendarSources =>
      $$CalendarSourcesTableTableManager(_db, _db.calendarSources);
  $$OccasionsTableTableManager get occasions =>
      $$OccasionsTableTableManager(_db, _db.occasions);
  $$MomentPlansTableTableManager get momentPlans =>
      $$MomentPlansTableTableManager(_db, _db.momentPlans);
  $$PlanMilestonesTableTableManager get planMilestones =>
      $$PlanMilestonesTableTableManager(_db, _db.planMilestones);
  $$PlanMilestoneEventsTableTableManager get planMilestoneEvents =>
      $$PlanMilestoneEventsTableTableManager(_db, _db.planMilestoneEvents);
  $$PlanStepsTableTableManager get planSteps =>
      $$PlanStepsTableTableManager(_db, _db.planSteps);
  $$PlanMilestoneTaskAssociationsTableTableManager
  get planMilestoneTaskAssociations =>
      $$PlanMilestoneTaskAssociationsTableTableManager(
        _db,
        _db.planMilestoneTaskAssociations,
      );
  $$PlanStepDependenciesTableTableManager get planStepDependencies =>
      $$PlanStepDependenciesTableTableManager(_db, _db.planStepDependencies);
  $$PlanStepScheduleRevisionsTableTableManager get planStepScheduleRevisions =>
      $$PlanStepScheduleRevisionsTableTableManager(
        _db,
        _db.planStepScheduleRevisions,
      );
  $$ReminderDefinitionsTableTableManager get reminderDefinitions =>
      $$ReminderDefinitionsTableTableManager(_db, _db.reminderDefinitions);
  $$ReminderOccurrencesTableTableManager get reminderOccurrences =>
      $$ReminderOccurrencesTableTableManager(_db, _db.reminderOccurrences);
  $$ReminderOutcomeRevisionsTableTableManager get reminderOutcomeRevisions =>
      $$ReminderOutcomeRevisionsTableTableManager(
        _db,
        _db.reminderOutcomeRevisions,
      );
  $$CompletionIdempotencyTableTableManager get completionIdempotency =>
      $$CompletionIdempotencyTableTableManager(_db, _db.completionIdempotency);
  $$AvailabilityRulesTableTableManager get availabilityRules =>
      $$AvailabilityRulesTableTableManager(_db, _db.availabilityRules);
  $$AvailabilityExceptionsTableTableManager get availabilityExceptions =>
      $$AvailabilityExceptionsTableTableManager(
        _db,
        _db.availabilityExceptions,
      );
  $$KnownCommitmentsTableTableManager get knownCommitments =>
      $$KnownCommitmentsTableTableManager(_db, _db.knownCommitments);
  $$PersonalGoalsTableTableManager get personalGoals =>
      $$PersonalGoalsTableTableManager(_db, _db.personalGoals);
  $$PlanBudgetsTableTableManager get planBudgets =>
      $$PlanBudgetsTableTableManager(_db, _db.planBudgets);
  $$PlanExpensesTableTableManager get planExpenses =>
      $$PlanExpensesTableTableManager(_db, _db.planExpenses);
}
