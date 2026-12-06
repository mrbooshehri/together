import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;

import '../domain/insights_goals.dart';
import '../domain/repository_contracts.dart';
import '../domain/value_types.dart';
import 'activity_action_repositories.dart';
import 'repository_access.dart';
import 'together_foundation_database.dart';

/// Drift persistence for goal definitions. Progress is calculated on demand
/// from the shared action repository and is never stored in the goal table.
final class DriftPersonalGoalRepository implements PersonalGoalRepository {
  DriftPersonalGoalRepository(this.database, this.accessGuard, this.actions);

  final TogetherFoundationDatabase database;
  final RepositoryAccessGuard accessGuard;
  final DriftRecordedActionRepository actions;

  @override
  Future<PersonalGoal?> findById(UuidV4 id) => _guarded(() async {
    final row = await (database.select(
      database.personalGoals,
    )..where((table) => table.id.equals(id.value))).getSingleOrNull();
    return row == null ? null : _decode(row.payloadJson);
  });

  @override
  Stream<List<PersonalGoal>> watchAll() => watch(PersonalGoalQuery());

  @override
  Stream<List<PersonalGoal>> watch(PersonalGoalQuery query) {
    accessGuard.ensureReady();
    return _safeAsyncStream(
      database.select(database.personalGoals).watch(),
      (_) => _query(query),
    );
  }

  Future<List<PersonalGoal>> _query(PersonalGoalQuery query) async {
    final rows = await database.select(database.personalGoals).get();
    final goals = rows.map((row) => _decode(row.payloadJson)).where((goal) {
      if (query.statuses.isNotEmpty && !query.statuses.contains(goal.status)) {
        return false;
      }
      if (query.category != null && goal.category != query.category) {
        return false;
      }
      if (query.frequency != null && goal.frequency != query.frequency) {
        return false;
      }
      return true;
    }).toList()..sort(_compareGoals);
    return List.unmodifiable(goals);
  }

  @override
  Future<void> save(PersonalGoal goal) => _guarded(() async {
    await database.transaction(() async {
      final previous = await (database.select(
        database.personalGoals,
      )..where((row) => row.id.equals(goal.id.value))).getSingleOrNull();
      final value = previous == null
          ? goal
          : _withCreationPreserved(goal, _decode(previous.payloadJson));
      await database
          .into(database.personalGoals)
          .insertOnConflictUpdate(_companion(value));
    });
  });

  @override
  Future<void> delete(UuidV4 id) => _guarded(() async {
    final count = await (database.delete(
      database.personalGoals,
    )..where((row) => row.id.equals(id.value))).go();
    if (count == 0) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
  });

  @override
  Future<InsightsGoalProgress?> progressFor(
    UuidV4 id, {
    required DateTime now,
  }) => _guarded(() => _calculateProgress(id, now));

  @override
  Stream<InsightsGoalProgress?> watchProgress(
    UuidV4 id, {
    required DateTime now,
  }) {
    accessGuard.ensureReady();
    final changes = database
        .customSelect(
          'SELECT (SELECT COUNT(*) FROM personal_goals) + '
          '(SELECT COUNT(*) FROM recorded_actions) AS revision',
          readsFrom: {database.personalGoals, database.recordedActions},
        )
        .watch();
    return _safeAsyncStream(changes, (_) => _calculateProgress(id, now));
  }

  Future<InsightsGoalProgress?> _calculateProgress(
    UuidV4 id,
    DateTime now,
  ) async {
    final goal = await findById(id);
    if (goal == null) return null;
    final window = InsightsGoalCalculator.windowFor(goal: goal, now: now);
    final effective = await actions.queryEffective(
      RecordedActionQuery(
        dateRange: RepositoryDateRange(
          LocalDate(window.start.year, window.start.month, window.start.day),
          LocalDate(window.end.year, window.end.month, window.end.day),
        ),
      ),
    );
    return InsightsGoalCalculator.calculateEffectiveRecorded(
      goal: goal,
      actions: effective,
      now: now,
    );
  }

  PersonalGoalsCompanion _companion(PersonalGoal goal) =>
      PersonalGoalsCompanion.insert(
        id: goal.id.value,
        title: goal.title,
        categoryCode: Value(goal.category?.code),
        targetCount: goal.targetCount,
        frequencyCode: goal.frequency.code,
        statusCode: goal.status.code,
        createdAtMicros: goal.createdAt.microsecondsSinceEpoch,
        payloadJson: jsonEncode(goal.toJson()),
      );

  PersonalGoal _decode(String payload) =>
      PersonalGoal.fromJson(jsonDecode(payload) as Map<String, Object?>);

  PersonalGoal _withCreationPreserved(
    PersonalGoal incoming,
    PersonalGoal existing,
  ) => PersonalGoal(
    id: existing.id,
    title: incoming.title,
    description: incoming.description,
    category: incoming.category,
    targetCount: incoming.targetCount,
    frequency: incoming.frequency,
    createdAt: existing.createdAt,
    status: incoming.status,
    completionMetadata: incoming.completionMetadata,
  );

  int _compareGoals(PersonalGoal a, PersonalGoal b) {
    final byCreated = a.createdAt.compareTo(b.createdAt);
    return byCreated != 0 ? byCreated : a.id.value.compareTo(b.id.value);
  }

  Future<T> _guarded<T>(Future<T> Function() operation) async {
    accessGuard.ensureReady();
    try {
      return await operation();
    } on RepositoryFailure {
      rethrow;
    } on SqliteException catch (error) {
      throw _classifySqliteFailure(error);
    } on FormatException {
      throw const RepositoryFailure(RepositoryFailureCode.integrityFailure);
    } on TypeError {
      throw const RepositoryFailure(RepositoryFailureCode.integrityFailure);
    } on ArgumentError {
      throw const RepositoryFailure(RepositoryFailureCode.integrityFailure);
    } on Object {
      throw const RepositoryFailure(RepositoryFailureCode.storageNotReady);
    }
  }

  Stream<R> _safeAsyncStream<S, R>(
    Stream<S> source,
    Future<R> Function(S) map,
  ) async* {
    try {
      await for (final value in source) {
        try {
          accessGuard.ensureReady();
          yield await map(value);
        } on Object catch (error) {
          throw _safeError(error);
        }
      }
    } on Object catch (error) {
      throw _safeError(error);
    }
  }

  Object _safeError(Object error) {
    if (error is RepositoryFailure) return error;
    if (error is SqliteException) return _classifySqliteFailure(error);
    if (error is FormatException ||
        error is TypeError ||
        error is ArgumentError) {
      return const RepositoryFailure(RepositoryFailureCode.integrityFailure);
    }
    return const RepositoryFailure(RepositoryFailureCode.storageNotReady);
  }

  RepositoryFailure _classifySqliteFailure(
    SqliteException error,
  ) => switch (error.resultCode) {
    19 => const RepositoryFailure(RepositoryFailureCode.constraintViolation),
    5 ||
    6 => const RepositoryFailure(RepositoryFailureCode.temporarilyUnavailable),
    11 || 26 => const RepositoryFailure(RepositoryFailureCode.integrityFailure),
    _ => const RepositoryFailure(RepositoryFailureCode.storageNotReady),
  };
}
