import 'activity_definition.dart';
import 'value_types.dart';

/// A versioned, immutable copy of the reusable activity details needed for
/// historical display and analytics. Free-text notes are intentionally omitted.
final class ActivitySnapshot {
  static const currentFormatVersion = 2;

  factory ActivitySnapshot({
    required String activityName,
    required ActivityCategoryCode categoryCode,
    required Iterable<ActivityContextCode> contextCodes,
    required int? estimatedDurationMinutes,
    required bool requiresPreparation,
    ActivityCategoryCode? careCategoryCode,
    int formatVersion = currentFormatVersion,
  }) {
    final normalizedName = activityName.trim();
    final contextList = contextCodes.toList(growable: false);
    final immutableContexts = Set<ActivityContextCode>.unmodifiable(
      contextList,
    );
    if (formatVersion != 1 && formatVersion != currentFormatVersion) {
      throw UnsupportedActivitySnapshotVersion(formatVersion, const {});
    }
    if (formatVersion == 1 && careCategoryCode != null) {
      throw ArgumentError('Version-one snapshots cannot contain Care fields.');
    }
    if (careCategoryCode != null &&
        CareActivityCategory.tryParse(careCategoryCode) == null) {
      throw ArgumentError.value(careCategoryCode, 'careCategoryCode');
    }
    if (normalizedName.isEmpty) {
      throw ArgumentError('Snapshot activity name must not be blank.');
    }
    if (estimatedDurationMinutes != null && estimatedDurationMinutes <= 0) {
      throw ArgumentError.value(
        estimatedDurationMinutes,
        'estimatedDurationMinutes',
      );
    }
    final generalCategory = ActivityGeneralCategory.tryParse(categoryCode);
    if (careCategoryCode != null &&
        generalCategory != null &&
        generalCategory != ActivityGeneralCategory.care) {
      throw ArgumentError(
        'A specialized Care snapshot category requires general Care.',
      );
    }
    if (immutableContexts.length != contextList.length) {
      throw ArgumentError('Snapshot contexts must be unique.');
    }
    if (immutableContexts.isEmpty) {
      throw ArgumentError('At least one snapshot context is required.');
    }
    if (immutableContexts.contains(ActivityContextCode.anyTime) &&
        immutableContexts.length != 1) {
      throw ArgumentError(
        'The any-time context cannot be combined with specific contexts.',
      );
    }
    return ActivitySnapshot._(
      activityName: normalizedName,
      categoryCode: categoryCode,
      contextCodes: immutableContexts,
      estimatedDurationMinutes: estimatedDurationMinutes,
      requiresPreparation: requiresPreparation,
      careCategoryCode: careCategoryCode,
      formatVersion: formatVersion,
    );
  }

  const ActivitySnapshot._({
    required this.activityName,
    required this.categoryCode,
    required this.contextCodes,
    required this.estimatedDurationMinutes,
    required this.requiresPreparation,
    required this.careCategoryCode,
    required this.formatVersion,
  });

  factory ActivitySnapshot.fromDefinition(ActivityDefinition definition) =>
      ActivitySnapshot(
        activityName: definition.name,
        categoryCode: definition.categoryCode,
        contextCodes: definition.contextCodes,
        estimatedDurationMinutes: definition.estimatedDurationMinutes,
        requiresPreparation: definition.requiresPreparation,
        careCategoryCode:
            definition.careCategoryCode ??
            (definition.generalCategory == null
                ? definition.careCategory?.categoryCode
                : null),
      );

  final int formatVersion;
  final String activityName;
  final ActivityCategoryCode categoryCode;
  final ActivityCategoryCode? careCategoryCode;
  final Set<ActivityContextCode> contextCodes;
  final int? estimatedDurationMinutes;
  final bool requiresPreparation;

  Map<String, Object?> toJson() => {
    'formatVersion': formatVersion,
    'activityName': activityName,
    'categoryCode': categoryCode.toJson(),
    'careCategoryCode': careCategoryCode?.toJson(),
    'contextCodes': contextCodes.map((context) => context.toJson()).toList()
      ..sort(),
    'estimatedDurationMinutes': estimatedDurationMinutes,
    'requiresPreparation': requiresPreparation,
  };

  factory ActivitySnapshot.fromJson(Map<String, Object?> json) {
    final version = json['formatVersion'];
    if (version is! int) {
      throw const FormatException('Snapshot formatVersion must be an integer.');
    }
    if (version != 1 && version != currentFormatVersion) {
      throw UnsupportedActivitySnapshotVersion(version, json);
    }
    if (version == currentFormatVersion &&
        !json.containsKey('careCategoryCode')) {
      throw const FormatException(
        'Snapshot careCategoryCode must be present in version 2.',
      );
    }
    final contexts = json['contextCodes'];
    if (contexts is! List<Object?>) {
      throw const FormatException('Snapshot contextCodes must be a list.');
    }
    final duration = json['estimatedDurationMinutes'];
    if (duration != null && duration is! int) {
      throw const FormatException(
        'Snapshot duration must be an integer or null.',
      );
    }
    final preparation = json['requiresPreparation'];
    if (preparation is! bool) {
      throw const FormatException(
        'Snapshot preparation flag must be a boolean.',
      );
    }
    final name = json['activityName'];
    if (name is! String) {
      throw const FormatException('Snapshot name must be a string.');
    }
    return ActivitySnapshot(
      formatVersion: version,
      activityName: name,
      categoryCode: ActivityCategoryCode.fromJson(json['categoryCode']),
      careCategoryCode: version == 1 || json['careCategoryCode'] == null
          ? null
          : ActivityCategoryCode.fromJson(json['careCategoryCode']),
      contextCodes: contexts.map(ActivityContextCode.fromJson),
      estimatedDurationMinutes: duration as int?,
      requiresPreparation: preparation,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ActivitySnapshot &&
      formatVersion == other.formatVersion &&
      activityName == other.activityName &&
      categoryCode == other.categoryCode &&
      careCategoryCode == other.careCategoryCode &&
      _sameSet(contextCodes, other.contextCodes) &&
      estimatedDurationMinutes == other.estimatedDurationMinutes &&
      requiresPreparation == other.requiresPreparation;

  @override
  int get hashCode => Object.hash(
    formatVersion,
    activityName,
    categoryCode,
    careCategoryCode,
    Object.hashAll(
      contextCodes.map((context) => context.value).toList()..sort(),
    ),
    estimatedDurationMinutes,
    requiresPreparation,
  );
}

bool _sameSet<T>(Set<T> a, Set<T> b) =>
    a.length == b.length && a.containsAll(b);

/// Explicitly retains the unsupported payload so callers can preserve it
/// during forward-compatible recovery rather than silently discarding it.
final class UnsupportedActivitySnapshotVersion implements Exception {
  UnsupportedActivitySnapshotVersion(
    this.version,
    Map<String, Object?> rawSnapshot,
  ) : rawSnapshot = _freezeMap(rawSnapshot);

  final int version;
  final Map<String, Object?> rawSnapshot;

  @override
  String toString() => 'Unsupported activity snapshot version $version.';
}

Map<String, Object?> _freezeMap(Map<String, Object?> source) =>
    Map.unmodifiable(
      source.map((key, value) => MapEntry(key, _freezeValue(value))),
    );

Object? _freezeValue(Object? value) => switch (value) {
  Map<String, Object?> map => _freezeMap(map),
  List<Object?> list => List<Object?>.unmodifiable(list.map(_freezeValue)),
  _ => value,
};
