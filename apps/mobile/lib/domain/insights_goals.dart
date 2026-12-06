import 'dart:async';

import 'insights_models.dart';
import 'recorded_actions.dart';
import 'value_types.dart';
import 'serialization_contract.dart';

enum InsightsGoalFrequency {
  weekly('weekly'),
  monthly('monthly');

  const InsightsGoalFrequency(this.code);
  final String code;
  static InsightsGoalFrequency fromCode(Object? code) => values.firstWhere(
    (value) => value.code == code,
    orElse: () => throw FormatException('Unknown goal frequency code: $code.'),
  );
}

enum PersonalGoalStatus {
  active('active'),
  paused('paused');

  const PersonalGoalStatus(this.code);
  final String code;
  static PersonalGoalStatus fromCode(Object? code) => values.firstWhere(
    (value) => value.code == code,
    orElse: () => throw FormatException('Unknown goal status code: $code.'),
  );
}

/// Optional record of a goal's explicit completion, separate from its live
/// progress and from recorded action history.
final class PersonalGoalCompletionMetadata {
  PersonalGoalCompletionMetadata({required this.completedAt, String? note})
    : note = _optionalText(note);

  final UtcInstant completedAt;
  final String? note;
}

/// A session-only personal goal definition. A null [category] applies to any
/// explicitly logged action; category-specific goals only match classified
/// actions in that exact category.
final class PersonalGoal {
  PersonalGoal({
    required this.id,
    required String title,
    required this.targetCount,
    required this.frequency,
    required this.createdAt,
    String? description,
    this.category,
    this.status = PersonalGoalStatus.active,
    this.completionMetadata,
  }) : title = _requiredText(title, 'title'),
       description = _optionalText(description) {
    if (targetCount <= 0) {
      throw ArgumentError.value(targetCount, 'targetCount');
    }
  }

  final UuidV4 id;
  final String title;
  final String? description;
  final InsightsCategory? category;
  final int targetCount;
  final InsightsGoalFrequency frequency;
  final UtcInstant createdAt;
  final PersonalGoalStatus status;
  final PersonalGoalCompletionMetadata? completionMetadata;

  Map<String, Object?> toJson() => {
    'schemaVersion': SerializationContract.currentVersion,
    'id': id.toJson(),
    'title': title,
    'description': description,
    'category': category?.code,
    'targetCount': targetCount,
    'frequency': frequency.code,
    'createdAtMicros': createdAt.toJson(),
    'status': status.code,
    'completion': completionMetadata == null
        ? null
        : {
            'completedAtMicros': completionMetadata!.completedAt.toJson(),
            'note': completionMetadata!.note,
          },
  };

  factory PersonalGoal.fromJson(Map<String, Object?> json) {
    SerializationContract.requireVersion(
      json,
      entity: 'PersonalGoal',
      supportedVersion: SerializationContract.currentVersion,
    );
    final title = json['title'];
    final description = json['description'];
    final targetCount = json['targetCount'];
    if (title is! String ||
        (description != null && description is! String) ||
        targetCount is! int) {
      throw const FormatException('Invalid personal goal fields.');
    }
    final frequency = InsightsGoalFrequency.fromCode(json['frequency']);
    final status = PersonalGoalStatus.fromCode(json['status']);
    final categoryCode = json['category'];
    final completionValue = json['completion'];
    PersonalGoalCompletionMetadata? completion;
    if (completionValue != null) {
      if (completionValue is! Map) {
        throw const FormatException('Invalid goal completion metadata.');
      }
      final completedAt = completionValue['completedAtMicros'];
      final note = completionValue['note'];
      if (completedAt is! int || (note != null && note is! String)) {
        throw const FormatException('Invalid goal completion fields.');
      }
      completion = PersonalGoalCompletionMetadata(
        completedAt: UtcInstant.fromJson(completedAt),
        note: note as String?,
      );
    }
    return PersonalGoal(
      id: UuidV4.fromJson(json['id']),
      title: title,
      description: description as String?,
      category: categoryCode == null
          ? null
          : InsightsCategory.fromCode(categoryCode),
      targetCount: targetCount,
      frequency: frequency,
      createdAt: UtcInstant.fromJson(json['createdAtMicros']),
      status: status,
      completionMetadata: completion,
    );
  }
}

/// In-memory owner for personal goal definitions. Nothing is persisted.
final class PersonalGoalSession {
  PersonalGoalSession({Iterable<PersonalGoal> goals = const []})
    : _goals = _validated(goals);

  List<PersonalGoal> _goals;
  final Set<void Function(List<PersonalGoal>)> _listeners = {};

  List<PersonalGoal> get goals => List.unmodifiable(_goals);

  Stream<List<PersonalGoal>> watch() => Stream.multi((output) {
    void listener(List<PersonalGoal> value) => output.add(value);
    _listeners.add(listener);
    output.onCancel = () => _listeners.remove(listener);
    output.add(goals);
  });

  /// Replaces the session snapshot while rejecting duplicate stable IDs.
  void replaceGoals(Iterable<PersonalGoal> goals) {
    _goals = _validated(goals);
    final snapshot = this.goals;
    for (final listener in List.of(_listeners)) {
      listener(snapshot);
    }
  }

  static List<PersonalGoal> _validated(Iterable<PersonalGoal> goals) {
    final snapshot = List<PersonalGoal>.of(goals);
    final ids = <UuidV4>{};
    for (final goal in snapshot) {
      if (!ids.add(goal.id)) {
        throw ArgumentError('Goal IDs must be unique within a session.');
      }
    }
    return snapshot;
  }
}

/// Calculation result for a goal's own current local calendar window.
/// [actionCount] is null when history is unavailable or the goal is paused;
/// a measured zero is represented by 0.
final class InsightsGoalProgress {
  const InsightsGoalProgress({
    required this.window,
    required this.targetCount,
    required this.actionCount,
    required this.isPaused,
  });

  final InsightsDateRange window;
  final int targetCount;
  final int? actionCount;
  final bool isPaused;

  bool get targetReached => actionCount != null && actionCount! >= targetCount;

  /// The visual progress fraction is capped, while [actionCount] remains the
  /// actual recorded count even when the target has been exceeded.
  double? get ratio =>
      actionCount == null ? null : (actionCount! / targetCount).clamp(0.0, 1.0);
}

abstract final class InsightsGoalCalculator {
  static InsightsGoalProgress calculate({
    required PersonalGoal goal,
    required Iterable<InsightActionRecord>? actions,
    required DateTime now,
  }) {
    final today = _dateOnly(now);
    final start = switch (goal.frequency) {
      InsightsGoalFrequency.weekly => today.subtract(
        Duration(days: today.weekday - DateTime.monday),
      ),
      InsightsGoalFrequency.monthly => DateTime(today.year, today.month),
    };
    final end = switch (goal.frequency) {
      InsightsGoalFrequency.weekly => start.add(const Duration(days: 6)),
      InsightsGoalFrequency.monthly => DateTime(today.year, today.month + 1, 0),
    };
    final window = InsightsDateRange(start, end);
    if (goal.status == PersonalGoalStatus.paused || actions == null) {
      return InsightsGoalProgress(
        window: window,
        targetCount: goal.targetCount,
        actionCount: null,
        isPaused: goal.status == PersonalGoalStatus.paused,
      );
    }

    final seen = <String>{};
    var count = 0;
    for (final action in actions) {
      if (!seen.add(action.id)) continue;
      if (UtcInstant.fromDateTime(action.occurredAt).compareTo(goal.createdAt) <
          0) {
        continue;
      }
      final occurred = action.occurredAt.isUtc
          ? action.occurredAt.toLocal()
          : action.occurredAt;
      final day = DateTime(occurred.year, occurred.month, occurred.day);
      if (day.isBefore(start) || day.isAfter(today)) continue;
      if (goal.category != null && action.category != goal.category) continue;
      count++;
    }

    return InsightsGoalProgress(
      window: window,
      targetCount: goal.targetCount,
      actionCount: count,
      isPaused: false,
    );
  }

  /// Calculates from canonical history. Pass only effective versions from
  /// [RecordedActionHistory.effectiveActions]; correction ancestors are never
  /// counted. Null history means unavailable, while an empty iterable is zero.
  static InsightsGoalProgress calculateRecorded({
    required PersonalGoal goal,
    required RecordedActionHistory? history,
    required DateTime now,
  }) => calculateEffectiveRecorded(
    goal: goal,
    actions: history?.effectiveActions,
    now: now,
  );

  /// Calculates from a repository query that already contains only effective
  /// RecordedAction versions. Null means history is unavailable; an empty
  /// iterable means history is available and measured at zero.
  static InsightsGoalProgress calculateEffectiveRecorded({
    required PersonalGoal goal,
    required Iterable<RecordedAction>? actions,
    required DateTime now,
  }) {
    final date = _dateOnly(now);
    final window = windowFor(goal: goal, now: now);
    if (goal.status == PersonalGoalStatus.paused || actions == null) {
      return InsightsGoalProgress(
        window: window,
        targetCount: goal.targetCount,
        actionCount: null,
        isPaused: goal.status == PersonalGoalStatus.paused,
      );
    }
    final ids = <UuidV4>{};
    var count = 0;
    final today = LocalDate(date.year, date.month, date.day);
    for (final action in actions) {
      if (!ids.add(action.id) ||
          action.occurredAt.compareTo(goal.createdAt) < 0) {
        continue;
      }
      final day = action.originalLocalDate;
      if (day.compareTo(today) > 0 ||
          day.compareTo(_localDate(window.start)) < 0 ||
          day.compareTo(_localDate(window.end)) > 0) {
        continue;
      }
      if (goal.category != null &&
          insightsCategoryFor(action.categoryCode) != goal.category) {
        continue;
      }
      count++;
    }
    return InsightsGoalProgress(
      window: window,
      targetCount: goal.targetCount,
      actionCount: count,
      isPaused: false,
    );
  }

  /// The goal's own current local calendar window, independent of dashboard
  /// reporting-period selection.
  static InsightsDateRange windowFor({
    required PersonalGoal goal,
    required DateTime now,
  }) {
    final date = _dateOnly(now);
    final start = switch (goal.frequency) {
      InsightsGoalFrequency.weekly => date.subtract(
        Duration(days: date.weekday - DateTime.monday),
      ),
      InsightsGoalFrequency.monthly => DateTime(date.year, date.month),
    };
    final end = switch (goal.frequency) {
      InsightsGoalFrequency.weekly => start.add(const Duration(days: 6)),
      InsightsGoalFrequency.monthly => DateTime(date.year, date.month + 1, 0),
    };
    return InsightsDateRange(start, end);
  }
}

LocalDate _localDate(DateTime value) =>
    LocalDate(value.year, value.month, value.day);

String _requiredText(String value, String name) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) throw ArgumentError('$name must not be blank.');
  return trimmed;
}

String? _optionalText(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}

DateTime _dateOnly(DateTime value) {
  final local = value.isUtc ? value.toLocal() : value;
  return DateTime(local.year, local.month, local.day);
}
