import 'insights_models.dart';

enum InsightsGoalFrequency { weekly, monthly }

enum PersonalGoalStatus { active, paused }

/// Optional record of a goal's explicit completion, separate from its live
/// progress and from recorded action history.
final class PersonalGoalCompletionMetadata {
  PersonalGoalCompletionMetadata({
    required this.completedAt,
    required this.recordedActionCount,
  }) {
    if (recordedActionCount < 0) {
      throw ArgumentError.value(recordedActionCount, 'recordedActionCount');
    }
  }

  final DateTime completedAt;
  final int recordedActionCount;
}

/// A session-only personal goal definition. A null [category] applies to any
/// explicitly logged action; category-specific goals only match classified
/// actions in that exact category.
final class PersonalGoal {
  PersonalGoal({
    required String id,
    required String title,
    required this.targetCount,
    required this.frequency,
    required this.createdAt,
    String? description,
    this.category,
    this.status = PersonalGoalStatus.active,
    this.completionMetadata,
  }) : id = _requiredText(id, 'id'),
       title = _requiredText(title, 'title'),
       description = _optionalText(description) {
    if (targetCount <= 0) {
      throw ArgumentError.value(targetCount, 'targetCount');
    }
  }

  final String id;
  final String title;
  final String? description;
  final InsightsCategory? category;
  final int targetCount;
  final InsightsGoalFrequency frequency;
  final DateTime createdAt;
  final PersonalGoalStatus status;
  final PersonalGoalCompletionMetadata? completionMetadata;
}

/// In-memory owner for personal goal definitions. Nothing is persisted.
final class PersonalGoalSession {
  PersonalGoalSession({Iterable<PersonalGoal> goals = const []})
    : _goals = _validated(goals);

  List<PersonalGoal> _goals;

  List<PersonalGoal> get goals => List.unmodifiable(_goals);

  /// Replaces the session snapshot while rejecting duplicate stable IDs.
  void replaceGoals(Iterable<PersonalGoal> goals) {
    _goals = _validated(goals);
  }

  static List<PersonalGoal> _validated(Iterable<PersonalGoal> goals) {
    final snapshot = List<PersonalGoal>.of(goals);
    final ids = <String>{};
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
}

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
