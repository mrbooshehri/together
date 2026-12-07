import 'value_types.dart';
import 'serialization_contract.dart';

/// A reusable activity definition shared across application domains.
///
/// The application uses session state while the persistence gate is closed;
/// authorized repository-backed ownership is provided separately.
/// Localized labels are presentation concerns; taxonomy values are stable codes.
final class ActivityDefinition {
  static const currentSerializationVersion = 2;

  factory ActivityDefinition({
    required UuidV4 id,
    required String name,
    required ActivityCategoryCode categoryCode,
    ActivityCategoryCode? careCategoryCode,
    Iterable<ActivityContextCode>? contextCodes,
    String? description,
    int? estimatedDurationMinutes,
    String? personalNotes,
    bool requiresPreparation = false,
    String? preparationNotes,
    bool planningAvailable = true,
    required UtcInstant createdAt,
    required UtcInstant modifiedAt,
  }) {
    final normalizedName = name.trim();
    final suppliedContexts = contextCodes ?? [ActivityContextCode.anyTime];
    final contextList = suppliedContexts.toList(growable: false);
    final normalizedContexts = Set<ActivityContextCode>.unmodifiable(
      contextList,
    );
    if (normalizedName.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Name must not be blank.');
    }
    if (estimatedDurationMinutes != null && estimatedDurationMinutes <= 0) {
      throw ArgumentError.value(
        estimatedDurationMinutes,
        'estimatedDurationMinutes',
        'Duration must be positive.',
      );
    }
    if (normalizedContexts.length != contextList.length) {
      throw ArgumentError('Applicable contexts must be unique.');
    }
    if (normalizedContexts.isEmpty) {
      throw ArgumentError('At least one applicable context is required.');
    }
    if (normalizedContexts.contains(ActivityContextCode.anyTime) &&
        normalizedContexts.length != 1) {
      throw ArgumentError(
        'The any-time context cannot be combined with specific contexts.',
      );
    }
    if (modifiedAt.compareTo(createdAt) < 0) {
      throw ArgumentError('Modification time cannot precede creation time.');
    }
    final general = ActivityGeneralCategory.tryParse(categoryCode);
    if (careCategoryCode != null &&
        CareActivityCategory.tryParse(careCategoryCode) == null) {
      throw ArgumentError.value(
        careCategoryCode,
        'careCategoryCode',
        'Care category must use a supported care.* code.',
      );
    }
    if (careCategoryCode != null &&
        general != null &&
        general != ActivityGeneralCategory.care) {
      throw ArgumentError(
        'A specialized Care category requires the general Care category.',
      );
    }
    return ActivityDefinition._(
      id: id,
      name: normalizedName,
      categoryCode: categoryCode,
      careCategoryCode: careCategoryCode,
      contextCodes: normalizedContexts,
      description: _normalizeOptionalText(description),
      estimatedDurationMinutes: estimatedDurationMinutes,
      personalNotes: _normalizeOptionalText(personalNotes),
      requiresPreparation: requiresPreparation,
      preparationNotes: requiresPreparation
          ? _normalizeOptionalText(preparationNotes)
          : null,
      planningAvailable: planningAvailable,
      createdAt: createdAt,
      modifiedAt: modifiedAt,
    );
  }

  const ActivityDefinition._({
    required this.id,
    required this.name,
    required this.categoryCode,
    required this.careCategoryCode,
    required this.contextCodes,
    required this.description,
    required this.estimatedDurationMinutes,
    required this.personalNotes,
    required this.requiresPreparation,
    required this.preparationNotes,
    required this.planningAvailable,
    required this.createdAt,
    required this.modifiedAt,
  });

  /// Constructs a new definition with injectable UUID generation and clock.
  factory ActivityDefinition.create({
    required String name,
    required ActivityGeneralCategory generalCategory,
    ActivityCategoryCode? careCategoryCode,
    Iterable<ActivityContextCode>? contextCodes,
    String? description,
    int? estimatedDurationMinutes,
    String? personalNotes,
    bool requiresPreparation = false,
    String? preparationNotes,
    bool planningAvailable = true,
    required UuidV4Generator idGenerator,
    required DateTime Function() clock,
  }) {
    if (careCategoryCode != null &&
        CareActivityCategory.tryParse(careCategoryCode) == null) {
      throw ArgumentError.value(careCategoryCode, 'careCategoryCode');
    }
    final instant = UtcInstant.fromDateTime(clock());
    return ActivityDefinition(
      id: idGenerator.next(),
      name: name,
      categoryCode: generalCategory.categoryCode,
      careCategoryCode: careCategoryCode,
      contextCodes: contextCodes,
      description: description,
      estimatedDurationMinutes: estimatedDurationMinutes,
      personalNotes: personalNotes,
      requiresPreparation: requiresPreparation,
      preparationNotes: preparationNotes,
      planningAvailable: planningAvailable,
      createdAt: instant,
      modifiedAt: instant,
    );
  }

  final UuidV4 id;
  final String name;

  /// General classification is carried by [categoryCode] for new records.
  /// Legacy category codes remain unchanged and resolve to null here.
  ActivityGeneralCategory? get generalCategory =>
      ActivityGeneralCategory.tryParse(categoryCode);

  /// Optional specialized Care category. Old Care codes remain readable from
  /// [categoryCode] until the additive schema-v6 migration copies them.
  final ActivityCategoryCode? careCategoryCode;

  CareActivityCategory? get careCategory =>
      CareActivityCategory.tryParse(careCategoryCode ?? categoryCode);

  /// Stable category code. Existing values retain their original meaning;
  /// newly created definitions use the `activity.*` code family.
  final ActivityCategoryCode categoryCode;
  final Set<ActivityContextCode> contextCodes;
  final String? description;
  final int? estimatedDurationMinutes;

  /// Existing Care-only notes remain available to that feature, but are not
  /// included in historical snapshots.
  final String? personalNotes;
  final bool requiresPreparation;

  /// Removed when [requiresPreparation] is false.
  final String? preparationNotes;
  final bool planningAvailable;
  final UtcInstant createdAt;
  final UtcInstant modifiedAt;

  ActivityDefinition copyWith({
    UuidV4? id,
    String? name,
    ActivityCategoryCode? categoryCode,
    ActivityCategoryCode? careCategoryCode,
    bool clearCareCategoryCode = false,
    Iterable<ActivityContextCode>? contextCodes,
    String? description,
    bool clearDescription = false,
    int? estimatedDurationMinutes,
    bool clearEstimatedDuration = false,
    String? personalNotes,
    bool clearPersonalNotes = false,
    bool? requiresPreparation,
    String? preparationNotes,
    bool clearPreparationNotes = false,
    bool? planningAvailable,
    UtcInstant? modifiedAt,
  }) => ActivityDefinition(
    id: id ?? this.id,
    name: name ?? this.name,
    categoryCode: categoryCode ?? this.categoryCode,
    careCategoryCode: clearCareCategoryCode
        ? null
        : careCategoryCode ?? this.careCategoryCode,
    contextCodes: contextCodes ?? this.contextCodes,
    description: clearDescription ? null : description ?? this.description,
    estimatedDurationMinutes: clearEstimatedDuration
        ? null
        : estimatedDurationMinutes ?? this.estimatedDurationMinutes,
    personalNotes: clearPersonalNotes
        ? null
        : personalNotes ?? this.personalNotes,
    requiresPreparation: requiresPreparation ?? this.requiresPreparation,
    preparationNotes: clearPreparationNotes
        ? null
        : preparationNotes ?? this.preparationNotes,
    planningAvailable: planningAvailable ?? this.planningAvailable,
    createdAt: createdAt,
    modifiedAt: modifiedAt ?? this.modifiedAt,
  );

  /// Rebuilds the value during a saved-record update while forcing its
  /// identity and original creation instant to remain stable.
  ActivityDefinition withUpdateMetadata({
    required UuidV4 id,
    required UtcInstant createdAt,
    required UtcInstant modifiedAt,
  }) => ActivityDefinition(
    id: id,
    name: name,
    categoryCode: categoryCode,
    careCategoryCode: careCategoryCode,
    contextCodes: contextCodes,
    description: description,
    estimatedDurationMinutes: estimatedDurationMinutes,
    personalNotes: personalNotes,
    requiresPreparation: requiresPreparation,
    preparationNotes: preparationNotes,
    planningAvailable: planningAvailable,
    createdAt: createdAt,
    modifiedAt: modifiedAt,
  );

  /// Makes a new independent definition while retaining the source values.
  /// The caller supplies its new identity and creation time explicitly.
  ActivityDefinition duplicateWith({
    required UuidV4 id,
    required UtcInstant createdAt,
    required UtcInstant modifiedAt,
  }) => ActivityDefinition(
    id: id,
    name: name,
    categoryCode: categoryCode,
    careCategoryCode: careCategoryCode,
    contextCodes: contextCodes,
    description: description,
    estimatedDurationMinutes: estimatedDurationMinutes,
    personalNotes: personalNotes,
    requiresPreparation: requiresPreparation,
    preparationNotes: preparationNotes,
    planningAvailable: planningAvailable,
    createdAt: createdAt,
    modifiedAt: modifiedAt,
  );

  Map<String, Object?> toJson() => {
    'schemaVersion': currentSerializationVersion,
    'id': id.toJson(),
    'name': name,
    'categoryCode': categoryCode.toJson(),
    'careCategoryCode': careCategoryCode?.toJson(),
    'contextCodes': contextCodes.map((code) => code.toJson()).toList()..sort(),
    'description': description,
    'estimatedDurationMinutes': estimatedDurationMinutes,
    'personalNotes': personalNotes,
    'requiresPreparation': requiresPreparation,
    'preparationNotes': preparationNotes,
    'planningAvailable': planningAvailable,
    'createdAt': createdAt.toJson(),
    'modifiedAt': modifiedAt.toJson(),
  };

  factory ActivityDefinition.fromJson(Map<String, Object?> json) {
    final version = json['schemaVersion'];
    if (version is! int) {
      throw const FormatException(
        'ActivityDefinition schemaVersion must be an integer.',
      );
    }
    if (version != 1 && version != currentSerializationVersion) {
      throw UnsupportedEntityVersion(
        entity: 'ActivityDefinition',
        version: version,
        rawPayload: json,
      );
    }
    if (version == currentSerializationVersion &&
        !json.containsKey('careCategoryCode')) {
      throw const FormatException(
        'ActivityDefinition careCategoryCode must be present in version 2.',
      );
    }
    final contexts = json['contextCodes'];
    if (contexts is! List<Object?>) {
      throw const FormatException('contextCodes must be a list.');
    }
    return ActivityDefinition(
      id: UuidV4.fromJson(json['id']),
      name: _requiredString(json['name'], 'name'),
      categoryCode: ActivityCategoryCode.fromJson(json['categoryCode']),
      careCategoryCode: version == 1
          ? null
          : _optionalCategoryCode(json['careCategoryCode']),
      contextCodes: contexts.map(ActivityContextCode.fromJson),
      description: _optionalString(json['description'], 'description'),
      estimatedDurationMinutes: _optionalInt(
        json['estimatedDurationMinutes'],
        'estimatedDurationMinutes',
      ),
      personalNotes: _optionalString(json['personalNotes'], 'personalNotes'),
      requiresPreparation: _requiredBool(
        json['requiresPreparation'],
        'requiresPreparation',
      ),
      preparationNotes: _optionalString(
        json['preparationNotes'],
        'preparationNotes',
      ),
      planningAvailable: _requiredBool(
        json['planningAvailable'],
        'planningAvailable',
      ),
      createdAt: UtcInstant.fromJson(json['createdAt']),
      modifiedAt: UtcInstant.fromJson(json['modifiedAt']),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ActivityDefinition &&
      id == other.id &&
      name == other.name &&
      categoryCode == other.categoryCode &&
      careCategoryCode == other.careCategoryCode &&
      _setEquals(contextCodes, other.contextCodes) &&
      description == other.description &&
      estimatedDurationMinutes == other.estimatedDurationMinutes &&
      personalNotes == other.personalNotes &&
      requiresPreparation == other.requiresPreparation &&
      preparationNotes == other.preparationNotes &&
      planningAvailable == other.planningAvailable &&
      createdAt == other.createdAt &&
      modifiedAt == other.modifiedAt;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    categoryCode,
    careCategoryCode,
    Object.hashAll(contextCodes.map((code) => code.value).toList()..sort()),
    description,
    estimatedDurationMinutes,
    personalNotes,
    requiresPreparation,
    preparationNotes,
    planningAvailable,
    createdAt,
    modifiedAt,
  );
}

String? _normalizeOptionalText(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}

String _requiredString(Object? value, String field) {
  if (value is! String) throw FormatException('$field must be a string.');
  return value;
}

String? _optionalString(Object? value, String field) {
  if (value == null || value is String) return value as String?;
  throw FormatException('$field must be a string or null.');
}

int? _optionalInt(Object? value, String field) {
  if (value == null || value is int) return value as int?;
  throw FormatException('$field must be an integer or null.');
}

ActivityCategoryCode? _optionalCategoryCode(Object? value) =>
    value == null ? null : ActivityCategoryCode.fromJson(value);

bool _requiredBool(Object? value, String field) {
  if (value is bool) return value;
  throw FormatException('$field must be a boolean.');
}

bool _setEquals<T>(Set<T> left, Set<T> right) =>
    left.length == right.length && left.containsAll(right);
