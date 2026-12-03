import 'activity_snapshot.dart';
import 'value_types.dart';
import 'serialization_contract.dart';

/// How the action came to be recorded. Stable string codes are used for
/// serialization; enum ordinals are never persisted.
enum RecordedActionOrigin {
  selfInitiated('self_initiated'),
  suggested('suggested'),
  reminder('reminder'),
  planned('planned'),
  unknown('unknown');

  const RecordedActionOrigin(this.code);
  final String code;

  static RecordedActionOrigin fromCode(Object? value) => values.firstWhere(
    (origin) => origin.code == value,
    orElse: () => throw FormatException('Unknown action origin: $value.'),
  );
}

/// An immutable record of an action that actually occurred. Definition text
/// is captured in [snapshot]; only explicitly entered [actionNotes] are kept.
final class RecordedAction {
  factory RecordedAction({
    required UuidV4 id,
    required UtcInstant occurredAt,
    required LocalDate originalLocalDate,
    required TimeZoneId timeZoneId,
    required ActivitySnapshot snapshot,
    required ActivityCategoryCode categoryCode,
    required RecordedActionOrigin origin,
    String? actionNotes,
    UuidV4? activityDefinitionId,
    UuidV4? planStepId,
    UuidV4? reminderOccurrenceId,
    UuidV4? correctionOfId,
  }) {
    if (id == correctionOfId) {
      throw ArgumentError('An action cannot correct itself.');
    }
    if (snapshot.categoryCode != categoryCode) {
      throw ArgumentError(
        'Action category must match its historical snapshot.',
      );
    }
    return RecordedAction._(
      id: id,
      occurredAt: occurredAt,
      originalLocalDate: originalLocalDate,
      timeZoneId: timeZoneId,
      snapshot: snapshot,
      categoryCode: categoryCode,
      origin: origin,
      actionNotes: _optionalText(actionNotes),
      activityDefinitionId: activityDefinitionId,
      planStepId: planStepId,
      reminderOccurrenceId: reminderOccurrenceId,
      correctionOfId: correctionOfId,
    );
  }

  const RecordedAction._({
    required this.id,
    required this.occurredAt,
    required this.originalLocalDate,
    required this.timeZoneId,
    required this.snapshot,
    required this.categoryCode,
    required this.origin,
    required this.actionNotes,
    required this.activityDefinitionId,
    required this.planStepId,
    required this.reminderOccurrenceId,
    required this.correctionOfId,
  });

  final UuidV4 id;
  final UtcInstant occurredAt;
  final LocalDate originalLocalDate;
  final TimeZoneId timeZoneId;
  final ActivitySnapshot snapshot;
  final ActivityCategoryCode categoryCode;
  final RecordedActionOrigin origin;
  final String? actionNotes;
  final UuidV4? activityDefinitionId;
  final UuidV4? planStepId;
  final UuidV4? reminderOccurrenceId;

  /// Parent action replaced by this correction. Corrections append a new
  /// version; prior records are retained and never edited in place.
  final UuidV4? correctionOfId;

  RecordedAction corrected({
    required UuidV4 id,
    required UtcInstant occurredAt,
    required LocalDate originalLocalDate,
    required TimeZoneId timeZoneId,
    required ActivitySnapshot snapshot,
    required ActivityCategoryCode categoryCode,
    required RecordedActionOrigin origin,
    String? actionNotes,
    UuidV4? activityDefinitionId,
    UuidV4? planStepId,
    UuidV4? reminderOccurrenceId,
  }) => RecordedAction(
    id: id,
    occurredAt: occurredAt,
    originalLocalDate: originalLocalDate,
    timeZoneId: timeZoneId,
    snapshot: snapshot,
    categoryCode: categoryCode,
    origin: origin,
    actionNotes: actionNotes,
    activityDefinitionId: activityDefinitionId,
    planStepId: planStepId,
    reminderOccurrenceId: reminderOccurrenceId,
    correctionOfId: this.id,
  );

  Map<String, Object?> toJson() => {
    'schemaVersion': SerializationContract.currentVersion,
    'id': id.toJson(),
    'occurredAtMicros': occurredAt.toJson(),
    'originalLocalDate': originalLocalDate.toJson(),
    'timeZoneId': timeZoneId.toJson(),
    'snapshot': snapshot.toJson(),
    'categoryCode': categoryCode.toJson(),
    'origin': origin.code,
    'actionNotes': actionNotes,
    'activityDefinitionId': activityDefinitionId?.toJson(),
    'planStepId': planStepId?.toJson(),
    'reminderOccurrenceId': reminderOccurrenceId?.toJson(),
    'correctionOfId': correctionOfId?.toJson(),
  };

  factory RecordedAction.fromJson(Map<String, Object?> json) {
    SerializationContract.requireVersion(
      json,
      entity: 'RecordedAction',
      supportedVersion: SerializationContract.currentVersion,
    );
    return RecordedAction(
      id: UuidV4.fromJson(json['id']),
      occurredAt: UtcInstant.fromJson(json['occurredAtMicros']),
      originalLocalDate: LocalDate.fromJson(json['originalLocalDate']),
      timeZoneId: TimeZoneId.fromJson(json['timeZoneId']),
      snapshot: ActivitySnapshot.fromJson(
        _objectMap(json['snapshot'], 'snapshot'),
      ),
      categoryCode: ActivityCategoryCode.fromJson(json['categoryCode']),
      origin: RecordedActionOrigin.fromCode(json['origin']),
      actionNotes: _nullableString(json['actionNotes'], 'actionNotes'),
      activityDefinitionId: _nullableUuid(json['activityDefinitionId']),
      planStepId: _nullableUuid(json['planStepId']),
      reminderOccurrenceId: _nullableUuid(json['reminderOccurrenceId']),
      correctionOfId: _nullableUuid(json['correctionOfId']),
    );
  }
}

/// An immutable in-memory correction-chain validator, not a history store.
/// Only terminal versions are effective; analytics adapters must consume
/// [effectiveActions], never every retained correction version.
final class RecordedActionHistory {
  RecordedActionHistory(Iterable<RecordedAction> actions)
    : actions = List.unmodifiable(actions) {
    final byId = <UuidV4, RecordedAction>{};
    final childByParent = <UuidV4, UuidV4>{};
    for (final action in this.actions) {
      if (byId.containsKey(action.id)) {
        throw ArgumentError('Recorded action IDs must be unique.');
      }
      byId[action.id] = action;
      final parent = action.correctionOfId;
      if (parent != null && childByParent.containsKey(parent)) {
        throw ArgumentError('Correction chains cannot branch.');
      }
      if (parent != null) childByParent[parent] = action.id;
    }
    for (final action in this.actions) {
      final parent = action.correctionOfId;
      if (parent != null && !byId.containsKey(parent)) {
        throw ArgumentError('Correction parent must be present in history.');
      }
    }
    _validateAcyclic(byId);
    _byId = Map.unmodifiable(byId);
    _childByParent = Map.unmodifiable(childByParent);
  }

  final List<RecordedAction> actions;
  late final Map<UuidV4, RecordedAction> _byId;
  late final Map<UuidV4, UuidV4> _childByParent;

  Map<String, Object?> toJson() => {
    'schemaVersion': SerializationContract.currentVersion,
    'actions': actions.map((action) => action.toJson()).toList(),
  };

  factory RecordedActionHistory.fromJson(Map<String, Object?> json) {
    SerializationContract.requireVersion(
      json,
      entity: 'RecordedActionHistory',
      supportedVersion: SerializationContract.currentVersion,
    );
    final values = json['actions'];
    if (values is! List) {
      throw const FormatException(
        'RecordedActionHistory actions must be a list.',
      );
    }
    return RecordedActionHistory(
      values.map((value) {
        if (value is! Map) {
          throw const FormatException('Recorded action must be an object.');
        }
        return RecordedAction.fromJson(_objectMap(value, 'action'));
      }),
    );
  }

  List<RecordedAction> get effectiveActions => List.unmodifiable(
    actions.where((action) => !_childByParent.containsKey(action.id)),
  );

  List<RecordedAction> get correctedVersions => List.unmodifiable(
    actions.where((action) => _childByParent.containsKey(action.id)),
  );

  RecordedActionHistory appendCorrection(RecordedAction correction) {
    final parentId = correction.correctionOfId;
    if (parentId == null || !_byId.containsKey(parentId)) {
      throw ArgumentError('Correction must reference an existing action.');
    }
    if (_childByParent.containsKey(parentId)) {
      throw ArgumentError('Only the effective action can be corrected.');
    }
    return RecordedActionHistory([...actions, correction]);
  }

  /// Removes the entire chain containing [anyVersionId], so deleting a
  /// corrected action cannot reveal a superseded version to analytics.
  RecordedActionHistory deleteChainFor(UuidV4 anyVersionId) {
    if (!_byId.containsKey(anyVersionId)) return this;
    var root = _byId[anyVersionId]!;
    while (root.correctionOfId != null) {
      final parent = root.correctionOfId!;
      root = _byId[parent]!;
    }
    final chainIds = <UuidV4>{root.id};
    var cursor = root.id;
    while (_childByParent.containsKey(cursor)) {
      final next = _childByParent[cursor]!;
      chainIds.add(next);
      cursor = next;
    }
    return RecordedActionHistory(
      actions.where((action) => !chainIds.contains(action.id)),
    );
  }

  static void _validateAcyclic(Map<UuidV4, RecordedAction> byId) {
    for (final start in byId.keys) {
      final visited = <UuidV4>{};
      var current = start;
      while (byId[current]?.correctionOfId != null) {
        if (!visited.add(current)) {
          throw ArgumentError('Correction history cannot contain cycles.');
        }
        current = byId[current]!.correctionOfId!;
      }
      if (!visited.add(current)) {
        throw ArgumentError('Correction history cannot contain cycles.');
      }
    }
  }
}

String? _optionalText(String? value) {
  final text = value?.trim();
  return text == null || text.isEmpty ? null : text;
}

String? _nullableString(Object? value, String field) {
  if (value != null && value is! String) {
    throw FormatException('$field must be a string or null.');
  }
  return value as String?;
}

UuidV4? _nullableUuid(Object? value) =>
    value == null ? null : UuidV4.fromJson(value);

Map<String, Object?> _objectMap(Object? value, String field) {
  if (value is! Map) throw FormatException('$field must be an object.');
  return value.map((key, item) {
    if (key is! String) throw FormatException('$field keys must be strings.');
    return MapEntry(key, item);
  });
}
