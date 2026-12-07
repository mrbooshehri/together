import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;

import '../domain/activity_definition.dart';
import '../domain/activity_snapshot.dart';
import '../domain/recorded_actions.dart';
import '../domain/repository_contracts.dart';
import '../domain/value_types.dart';
import 'repository_access.dart';
import 'together_foundation_database.dart';

/// Drift-backed implementation of the single shared activity library.
/// Contextual Care views query this same definition set.
final class DriftActivityRepository implements ActivityRepository {
  DriftActivityRepository(this.database, this.accessGuard);

  final TogetherFoundationDatabase database;
  final RepositoryAccessGuard accessGuard;

  @override
  Future<ActivityDefinition?> findById(UuidV4 id) =>
      _guarded(accessGuard, () async {
        final row = await (database.select(
          database.activityDefinitions,
        )..where((table) => table.id.equals(id.value))).getSingleOrNull();
        if (row == null) return null;
        final contextRows = await (database.select(
          database.activityContexts,
        )..where((table) => table.activityId.equals(id.value))).get();
        return _definitionFromValues(
          row,
          contextRows.map((context) => context.contextCode),
        );
      });

  @override
  Stream<List<ActivityDefinition>> watchDefinitions(
    ActivityDefinitionQuery query,
  ) {
    accessGuard.ensureReady();
    final joined = database.select(database.activityDefinitions).join([
      innerJoin(
        database.activityContexts,
        database.activityContexts.activityId.equalsExp(
          database.activityDefinitions.id,
        ),
      ),
    ]);
    if (query.categoryCode != null) {
      joined.where(
        database.activityDefinitions.categoryCode.equals(
          query.categoryCode!.value,
        ),
      );
    }
    if (query.careCategoryCode != null) {
      joined.where(
        database.activityDefinitions.careCategoryCode.equals(
          query.careCategoryCode!.value,
        ),
      );
    }
    if (query.planningAvailable != null) {
      joined.where(
        database.activityDefinitions.planningAvailable.equals(
          query.planningAvailable!,
        ),
      );
    }
    if (query.contexts.isNotEmpty) {
      final matchingActivityIds = database.selectOnly(database.activityContexts)
        ..addColumns([database.activityContexts.activityId]);
      matchingActivityIds.where(
        database.activityContexts.contextCode.isIn(
          query.contexts.map((context) => context.value),
        ),
      );
      joined.where(
        database.activityDefinitions.id.isInQuery(matchingActivityIds),
      );
    }
    joined.orderBy([
      OrderingTerm.asc(database.activityDefinitions.name),
      OrderingTerm.asc(database.activityDefinitions.id),
      OrderingTerm.asc(database.activityContexts.contextCode),
    ]);

    return _safeStream(
      accessGuard,
      joined.watch(),
      (rows) => _groupDefinitions(rows),
    );
  }

  @override
  Future<void> save(
    ActivityDefinition activity,
  ) => _guarded(accessGuard, () async {
    await database.transaction(() async {
      final existing =
          await (database.select(database.activityDefinitions)
                ..where((table) => table.id.equals(activity.id.value)))
              .getSingleOrNull();

      if (existing == null && activity.generalCategory == null) {
        throw const RepositoryFailure(
          RepositoryFailureCode.constraintViolation,
        );
      }

      final value = existing == null
          ? activity
          : _prepareUpdate(activity, existing);
      await database
          .into(database.activityDefinitions)
          .insertOnConflictUpdate(
            ActivityDefinitionsCompanion(
              id: Value(value.id.value),
              name: Value(value.name),
              categoryCode: Value(value.categoryCode.value),
              careCategoryCode: Value(value.careCategoryCode?.value),
              description: Value(value.description),
              estimatedDurationMinutes: Value(value.estimatedDurationMinutes),
              personalNotes: Value(value.personalNotes),
              requiresPreparation: Value(value.requiresPreparation),
              preparationNotes: Value(value.preparationNotes),
              planningAvailable: Value(value.planningAvailable),
              createdAtMicros: Value(value.createdAt.microsecondsSinceEpoch),
              modifiedAtMicros: Value(value.modifiedAt.microsecondsSinceEpoch),
            ),
          );

      await (database.delete(
        database.activityContexts,
      )..where((table) => table.activityId.equals(value.id.value))).go();
      await database.batch((batch) {
        batch.insertAll(
          database.activityContexts,
          value.contextCodes
              .map(
                (context) => ActivityContextsCompanion.insert(
                  activityId: value.id.value,
                  contextCode: context.value,
                ),
              )
              .toList(growable: false),
        );
      });
    });
  });

  @override
  Future<void> deleteById(UuidV4 id) => _guarded(accessGuard, () async {
    await database.transaction(() async {
      final existing = await (database.select(
        database.activityDefinitions,
      )..where((table) => table.id.equals(id.value))).getSingleOrNull();
      if (existing == null) {
        throw const RepositoryFailure(RepositoryFailureCode.notFound);
      }
      // The action's activityDefinitionId is intentionally a historical
      // reference without a FK. Its immutable snapshot remains authoritative.
      await (database.delete(
        database.activityDefinitions,
      )..where((table) => table.id.equals(id.value))).go();
    });
  });

  ActivityDefinition _prepareUpdate(
    ActivityDefinition incoming,
    ActivityDefinitionRow existing,
  ) {
    if (incoming.modifiedAt.microsecondsSinceEpoch <
        existing.modifiedAtMicros) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    return incoming.withUpdateMetadata(
      id: UuidV4.fromJson(existing.id),
      createdAt: UtcInstant.fromJson(existing.createdAtMicros),
      modifiedAt: incoming.modifiedAt,
    );
  }

  ActivityDefinition _definitionFromValues(
    ActivityDefinitionRow row,
    Iterable<String> contextCodes,
  ) => ActivityDefinition(
    id: UuidV4.fromJson(row.id),
    name: row.name,
    categoryCode: ActivityCategoryCode.fromJson(row.categoryCode),
    careCategoryCode: row.careCategoryCode == null
        ? null
        : ActivityCategoryCode.fromJson(row.careCategoryCode!),
    contextCodes: contextCodes.map(ActivityContextCode.fromJson),
    description: row.description,
    estimatedDurationMinutes: row.estimatedDurationMinutes,
    personalNotes: row.personalNotes,
    requiresPreparation: row.requiresPreparation,
    preparationNotes: row.preparationNotes,
    planningAvailable: row.planningAvailable,
    createdAt: UtcInstant.fromJson(row.createdAtMicros),
    modifiedAt: UtcInstant.fromJson(row.modifiedAtMicros),
  );

  List<ActivityDefinition> _groupDefinitions(List<TypedResult> rows) {
    final grouped = <String, (ActivityDefinitionRow, Set<String>)>{};
    for (final result in rows) {
      final definition = result.readTable(database.activityDefinitions);
      final context = result.readTable(database.activityContexts);
      final entry = grouped.putIfAbsent(
        definition.id,
        () => (definition, <String>{}),
      );
      entry.$2.add(context.contextCode);
    }
    return List.unmodifiable(
      grouped.values.map((entry) => _definitionFromValues(entry.$1, entry.$2)),
    );
  }
}

/// Drift-backed append-only store for recorded actions and immutable snapshot
/// payloads. Corrections add a new row; only terminal versions are effective.
final class DriftRecordedActionRepository implements RecordedActionRepository {
  DriftRecordedActionRepository(this.database, this.accessGuard);

  final TogetherFoundationDatabase database;
  final RepositoryAccessGuard accessGuard;

  @override
  Future<RecordedAction?> findEffectiveForAnyVersionId(UuidV4 actionId) =>
      _guarded(accessGuard, () async {
        final ids = await _correctionChainIds(actionId);
        if (ids == null) return null;
        return _loadActions(ids).then((actions) => actions.last);
      });

  @override
  Future<RecordedActionHistory?> findCorrectionHistory(UuidV4 actionId) =>
      _guarded(accessGuard, () async {
        final ids = await _correctionChainIds(actionId);
        if (ids == null) return null;
        return RecordedActionHistory(await _loadActions(ids));
      });

  @override
  Future<List<RecordedAction>> queryEffective(RecordedActionQuery query) =>
      _guarded(accessGuard, () => _query(query));

  @override
  Stream<List<RecordedAction>> watchEffective(RecordedActionQuery query) {
    accessGuard.ensureReady();
    final sql = _actionQuerySql(query);
    final variables = _actionQueryVariables(query);
    return _safeStream(
      accessGuard,
      database
          .customSelect(
            sql,
            variables: variables,
            readsFrom: {database.recordedActions, database.activitySnapshots},
          )
          .watch(),
      (rows) => List.unmodifiable(rows.map(_actionFromRow)),
    );
  }

  @override
  Future<void> append(RecordedAction action) => _guarded(accessGuard, () async {
    await database.transaction(() async {
      final duplicate = await (database.select(
        database.recordedActions,
      )..where((row) => row.id.equals(action.id.value))).getSingleOrNull();
      if (duplicate != null) {
        throw const RepositoryFailure(RepositoryFailureCode.conflict);
      }

      final parentId = action.correctionOfId;
      if (parentId != null) {
        final parent = await (database.select(
          database.recordedActions,
        )..where((row) => row.id.equals(parentId.value))).getSingleOrNull();
        if (parent == null) {
          throw const RepositoryFailure(RepositoryFailureCode.notFound);
        }
        final existingChild =
            await (database.select(database.recordedActions)
                  ..where((row) => row.correctionOfId.equals(parentId.value)))
                .getSingleOrNull();
        if (existingChild != null) {
          throw const RepositoryFailure(RepositoryFailureCode.conflict);
        }
      }

      await database
          .into(database.recordedActions)
          .insert(
            RecordedActionsCompanion.insert(
              id: action.id.value,
              occurredAtMicros: action.occurredAt.microsecondsSinceEpoch,
              originalLocalDate: action.originalLocalDate.toJson(),
              timeZoneId: action.timeZoneId.value,
              categoryCode: action.categoryCode.value,
              originCode: action.origin.code,
              actionNotes: Value(action.actionNotes),
              activityDefinitionId: Value(action.activityDefinitionId?.value),
              planStepId: Value(action.planStepId?.value),
              reminderOccurrenceId: Value(action.reminderOccurrenceId?.value),
              correctionOfId: Value(action.correctionOfId?.value),
            ),
          );
      await database
          .into(database.activitySnapshots)
          .insert(
            ActivitySnapshotsCompanion.insert(
              actionId: action.id.value,
              formatVersion: action.snapshot.formatVersion,
              payloadJson: jsonEncode(action.snapshot.toJson()),
            ),
          );
    });
  });

  @override
  Future<void> deleteCorrectionChain(UuidV4 anyVersionId) =>
      _guarded(accessGuard, () async {
        await database.transaction(() async {
          final ids = await _correctionChainIds(anyVersionId);
          if (ids == null) {
            throw const RepositoryFailure(RepositoryFailureCode.notFound);
          }
          // Resolve the root by following the already validated parent links.
          final relationRows = await database
              .select(database.recordedActions)
              .get();
          final parents = {
            for (final row in relationRows) row.id: row.correctionOfId,
          };
          var root = anyVersionId.value;
          final visited = <String>{};
          while (parents[root] != null) {
            if (!visited.add(root)) {
              throw const RepositoryFailure(
                RepositoryFailureCode.integrityFailure,
              );
            }
            root = parents[root]!;
          }
          await (database.delete(
            database.recordedActions,
          )..where((row) => row.id.equals(root))).go();
        });
      });

  Future<List<RecordedAction>> _query(RecordedActionQuery query) async {
    final rows = await database
        .customSelect(
          _actionQuerySql(query),
          variables: _actionQueryVariables(query),
          readsFrom: {database.recordedActions, database.activitySnapshots},
        )
        .get();
    return List.unmodifiable(rows.map(_actionFromRow));
  }

  String _actionQuerySql(RecordedActionQuery query) {
    final clauses = <String>[
      'a.original_local_date >= ?',
      'a.original_local_date <= ?',
    ];
    if (query.categoryCode != null) clauses.add('a.category_code = ?');
    if (!query.includeCorrectedVersions) {
      clauses.add('''NOT EXISTS (
        SELECT 1 FROM recorded_actions child
        WHERE child.correction_of_id = a.id
      )''');
    }
    return '''
      SELECT a.id, a.occurred_at_micros, a.original_local_date, a.time_zone_id,
             a.category_code, a.origin_code, a.action_notes,
             a.activity_definition_id, a.plan_step_id, a.reminder_occurrence_id,
             a.correction_of_id,
             s.format_version AS snapshot_format_version,
             s.payload_json AS snapshot_payload_json
      FROM recorded_actions a
      LEFT JOIN activity_snapshots s ON s.action_id = a.id
      WHERE ${clauses.join(' AND ')}
      ORDER BY a.occurred_at_micros ASC, a.id ASC
    ''';
  }

  List<Variable> _actionQueryVariables(RecordedActionQuery query) => [
    Variable.withString(query.dateRange.startInclusive.toJson()),
    Variable.withString(query.dateRange.endInclusive.toJson()),
    if (query.categoryCode != null)
      Variable.withString(query.categoryCode!.value),
  ];

  Future<List<String>?> _correctionChainIds(UuidV4 anyVersionId) async {
    final rows = await database.select(database.recordedActions).get();
    final byId = {for (final row in rows) row.id: row.correctionOfId};
    if (!byId.containsKey(anyVersionId.value)) return null;

    var root = anyVersionId.value;
    final visited = <String>{};
    while (byId[root] != null) {
      if (!visited.add(root)) {
        throw const RepositoryFailure(RepositoryFailureCode.integrityFailure);
      }
      root = byId[root]!;
    }

    final childByParent = <String, String>{};
    for (final row in rows) {
      final parent = row.correctionOfId;
      if (parent != null && childByParent.containsKey(parent)) {
        throw const RepositoryFailure(RepositoryFailureCode.integrityFailure);
      }
      if (parent != null) childByParent[parent] = row.id;
    }

    final chain = <String>[];
    var current = root;
    final chainIds = <String>{};
    while (true) {
      if (!chainIds.add(current)) {
        throw const RepositoryFailure(RepositoryFailureCode.integrityFailure);
      }
      chain.add(current);
      final child = childByParent[current];
      if (child == null) return chain;
      current = child;
    }
  }

  Future<List<RecordedAction>> _loadActions(List<String> ids) async {
    final query = database.select(database.recordedActions).join([
      innerJoin(
        database.activitySnapshots,
        database.activitySnapshots.actionId.equalsExp(
          database.recordedActions.id,
        ),
      ),
    ])..where(database.recordedActions.id.isIn(ids));
    final rows = await query.get();
    final byId = <String, RecordedAction>{};
    for (final row in rows) {
      final actionRow = row.readTable(database.recordedActions);
      final snapshotRow = row.readTable(database.activitySnapshots);
      byId[actionRow.id] = _actionFromRows(actionRow, snapshotRow);
    }
    return List.unmodifiable(
      ids.map((id) {
        final action = byId[id];
        if (action == null) {
          throw const RepositoryFailure(RepositoryFailureCode.integrityFailure);
        }
        return action;
      }),
    );
  }

  RecordedAction _actionFromRow(QueryRow row) {
    final payload = row.readNullable<String>('snapshot_payload_json');
    final snapshotVersion = row.readNullable<int>('snapshot_format_version');
    if (payload == null || snapshotVersion == null) {
      throw const RepositoryFailure(RepositoryFailureCode.integrityFailure);
    }
    final rawSnapshot = jsonDecode(payload);
    if (rawSnapshot is! Map) {
      throw const FormatException('Stored action snapshot must be an object.');
    }
    final snapshotJson = rawSnapshot.map(
      (key, value) => MapEntry(key as String, value),
    );
    if (snapshotJson['formatVersion'] != snapshotVersion) {
      throw const FormatException('Stored action snapshot version mismatch.');
    }
    final snapshot = ActivitySnapshot.fromJson(snapshotJson);
    return RecordedAction(
      id: UuidV4.fromJson(row.read<String>('id')),
      occurredAt: UtcInstant.fromJson(row.read<int>('occurred_at_micros')),
      originalLocalDate: LocalDate.fromJson(
        row.read<String>('original_local_date'),
      ),
      timeZoneId: TimeZoneId.fromJson(row.read<String>('time_zone_id')),
      snapshot: snapshot,
      categoryCode: ActivityCategoryCode.fromJson(
        row.read<String>('category_code'),
      ),
      origin: RecordedActionOrigin.fromCode(row.read<String>('origin_code')),
      actionNotes: row.readNullable<String>('action_notes'),
      activityDefinitionId: _nullableId(
        row.readNullable<String>('activity_definition_id'),
      ),
      planStepId: _nullableId(row.readNullable<String>('plan_step_id')),
      reminderOccurrenceId: _nullableId(
        row.readNullable<String>('reminder_occurrence_id'),
      ),
      correctionOfId: _nullableId(row.readNullable<String>('correction_of_id')),
    );
  }

  RecordedAction _actionFromRows(
    RecordedActionRow action,
    ActivitySnapshotRow snapshot,
  ) {
    final rawSnapshot = jsonDecode(snapshot.payloadJson);
    if (rawSnapshot is! Map) {
      throw const FormatException('Stored action snapshot must be an object.');
    }
    final snapshotJson = rawSnapshot.map(
      (key, value) => MapEntry(key as String, value),
    );
    if (snapshotJson['formatVersion'] != snapshot.formatVersion) {
      throw const FormatException('Stored action snapshot version mismatch.');
    }
    return RecordedAction(
      id: UuidV4.fromJson(action.id),
      occurredAt: UtcInstant.fromJson(action.occurredAtMicros),
      originalLocalDate: LocalDate.fromJson(action.originalLocalDate),
      timeZoneId: TimeZoneId.fromJson(action.timeZoneId),
      snapshot: ActivitySnapshot.fromJson(snapshotJson),
      categoryCode: ActivityCategoryCode.fromJson(action.categoryCode),
      origin: RecordedActionOrigin.fromCode(action.originCode),
      actionNotes: action.actionNotes,
      activityDefinitionId: _nullableId(action.activityDefinitionId),
      planStepId: _nullableId(action.planStepId),
      reminderOccurrenceId: _nullableId(action.reminderOccurrenceId),
      correctionOfId: _nullableId(action.correctionOfId),
    );
  }
}

UuidV4? _nullableId(String? value) =>
    value == null ? null : UuidV4.fromJson(value);

Future<T> _guarded<T>(
  RepositoryAccessGuard accessGuard,
  Future<T> Function() operation,
) async {
  accessGuard.ensureReady();
  try {
    return await operation();
  } on RepositoryFailure {
    rethrow;
  } on SqliteException catch (error) {
    throw _classifySqliteFailure(error);
  } on UnsupportedActivitySnapshotVersion {
    throw const RepositoryFailure(RepositoryFailureCode.unsupportedDataVersion);
  } on FormatException {
    throw const RepositoryFailure(RepositoryFailureCode.integrityFailure);
  } on TypeError {
    throw const RepositoryFailure(RepositoryFailureCode.integrityFailure);
  } on ArgumentError {
    throw const RepositoryFailure(RepositoryFailureCode.integrityFailure);
  } on Object {
    // Unknown adapter/platform failures stay typed and sanitized; raw SQLite,
    // paths, values, and provider exception text never cross the contract.
    throw const RepositoryFailure(RepositoryFailureCode.storageNotReady);
  }
}

Stream<R> _safeStream<S, R>(
  RepositoryAccessGuard accessGuard,
  Stream<S> source,
  R Function(S) map,
) => source.transform(
  StreamTransformer<S, R>.fromHandlers(
    handleData: (value, sink) {
      try {
        accessGuard.ensureReady();
        sink.add(map(value));
      } on Object catch (error, stackTrace) {
        sink.addError(_safeRepositoryError(error), stackTrace);
      }
    },
    handleError: (error, stackTrace, sink) =>
        sink.addError(_safeRepositoryError(error), stackTrace),
  ),
);

Object _safeRepositoryError(Object error) {
  if (error is RepositoryFailure) return error;
  if (error is SqliteException) return _classifySqliteFailure(error);
  if (error is UnsupportedActivitySnapshotVersion) {
    return const RepositoryFailure(
      RepositoryFailureCode.unsupportedDataVersion,
    );
  }
  if (error is FormatException ||
      error is TypeError ||
      error is ArgumentError) {
    return const RepositoryFailure(RepositoryFailureCode.integrityFailure);
  }
  return const RepositoryFailure(RepositoryFailureCode.storageNotReady);
}

RepositoryFailure _classifySqliteFailure(SqliteException error) =>
    switch (error.resultCode) {
      19 => const RepositoryFailure(RepositoryFailureCode.constraintViolation),
      5 || 6 => const RepositoryFailure(
        RepositoryFailureCode.temporarilyUnavailable,
      ),
      11 ||
      26 => const RepositoryFailure(RepositoryFailureCode.integrityFailure),
      _ => const RepositoryFailure(RepositoryFailureCode.storageNotReady),
    };
