import 'dart:async';
import 'dart:math';

import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:together/domain/activity_snapshot.dart';
import 'package:together/domain/activity_definition.dart';
import 'package:together/domain/recorded_actions.dart';
import 'package:together/domain/repository_contracts.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/storage/activity_action_repositories.dart';
import 'package:together/storage/database_key_vault.dart';
import 'package:together/storage/database_lifecycle.dart';
import 'package:together/storage/repository_access.dart';
import 'package:together/storage/sqlcipher_database_opener.dart';
import 'package:together/storage/together_foundation_database.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late TogetherFoundationDatabase database;
  late RepositoryAccessGuard accessGuard;
  late DriftActivityRepository activities;
  late DriftRecordedActionRepository actions;
  late MethodChannelDatabaseKeyVault vault;
  late DatabaseLifecycleCoordinator coordinator;

  setUp(() async {
    final namespace =
        'c3-test-activity-actions-${Random.secure().nextInt(0x7fffffff).toRadixString(16)}';
    vault = MethodChannelDatabaseKeyVault.synthetic(namespace: namespace);
    coordinator = DatabaseLifecycleCoordinator(
      persistenceEnabled: true,
      keyVault: vault,
      opener: SqlCipherDatabaseOpener(),
    );
    final state = await coordinator.initializeFresh(
      authorization: FreshDatabaseAuthorization.explicitUserApproval,
    );
    expect(state.phase, DatabaseLifecyclePhase.ready);
    database = state.database! as TogetherFoundationDatabase;
    accessGuard = RepositoryAccessGuard(
      persistenceEnabled: () => true,
      lifecyclePhase: () => DatabaseLifecyclePhase.ready,
    );
    activities = DriftActivityRepository(database, accessGuard);
    actions = DriftRecordedActionRepository(database, accessGuard);
  });

  tearDown(() async {
    await coordinator.close();
    await vault.cleanupSynthetic();
  });

  test('activity CRUD preserves identity and creation time', () async {
    final original = _activity(1);
    await activities.save(original);
    expect(await activities.findById(original.id), original);

    final updated = original.copyWith(
      name: 'Updated activity',
      modifiedAt: _instant(20),
    );
    await activities.save(updated);
    final stored = await activities.findById(original.id);
    expect(stored?.id, original.id);
    expect(stored?.createdAt, original.createdAt);
    expect(stored?.modifiedAt, updated.modifiedAt);
    expect(stored?.name, 'Updated activity');

    await activities.deleteById(original.id);
    expect(await activities.findById(original.id), isNull);
  });

  test('encrypted activity and action rows survive database reopen', () async {
    final definition = _activity(11, name: 'Persisted synthetic activity');
    final action = _action(111, definition: definition);
    await activities.save(definition);
    await actions.append(action);

    await coordinator.close();
    coordinator = DatabaseLifecycleCoordinator(
      persistenceEnabled: true,
      keyVault: vault,
      opener: SqlCipherDatabaseOpener(),
    );
    final reopened = await coordinator.openExisting();
    expect(reopened.phase, DatabaseLifecyclePhase.ready);
    database = reopened.database! as TogetherFoundationDatabase;
    accessGuard = RepositoryAccessGuard(
      persistenceEnabled: () => true,
      lifecyclePhase: () => DatabaseLifecyclePhase.ready,
    );
    activities = DriftActivityRepository(database, accessGuard);
    actions = DriftRecordedActionRepository(database, accessGuard);

    expect(await activities.findById(definition.id), definition);
    expect(
      (await actions.findEffectiveForAnyVersionId(action.id))?.toJson(),
      action.toJson(),
    );
  });

  test(
    'context constraints and aggregate saves roll back atomically',
    () async {
      final original = _activity(
        12,
        name: 'Original synthetic activity',
        contexts: [ActivityContextCode.everydayCare],
      );
      await activities.save(original);
      await database.customStatement('''
      CREATE TRIGGER reject_period_context
      BEFORE INSERT ON activity_contexts
      WHEN NEW.context_code = 'care.period_preparation'
      BEGIN SELECT RAISE(ABORT, 'synthetic context rejection'); END
    ''');

      await expectLater(
        activities.save(
          original.copyWith(
            name: 'Partially rejected update',
            contextCodes: [ActivityContextCode.periodPreparation],
            modifiedAt: _instant(120),
          ),
        ),
        throwsA(
          isA<RepositoryFailure>().having(
            (failure) => failure.code,
            'code',
            RepositoryFailureCode.constraintViolation,
          ),
        ),
      );
      expect(await activities.findById(original.id), original);

      await expectLater(
        database.customStatement(
          'INSERT INTO activity_contexts(activity_id, context_code) VALUES (?, ?)',
          [original.id.value, ActivityContextCode.anyTime.value],
        ),
        throwsA(isA<Exception>()),
      );
      expect(await activities.findById(original.id), original);
    },
  );

  test(
    'activity query filters by category, contexts, and availability',
    () async {
      final everyday = _activity(
        2,
        name: 'Everyday',
        contexts: [ActivityContextCode.everydayCare],
      );
      final preparation = _activity(
        3,
        name: 'Preparation',
        contexts: [
          ActivityContextCode.periodPreparation,
          ActivityContextCode.everydayCare,
        ],
        planningAvailable: false,
      );
      await activities.save(everyday);
      await activities.save(preparation);

      final matched = await activities
          .watchDefinitions(
            ActivityDefinitionQuery(
              categoryCode: _generalCategory,
              careCategoryCode: _category,
              contexts: [ActivityContextCode.periodPreparation],
              planningAvailable: false,
            ),
          )
          .first;
      expect(matched, [preparation]);
      expect(matched.single.contextCodes, {
        ActivityContextCode.periodPreparation,
        ActivityContextCode.everydayCare,
      });
    },
  );

  test('definition observation emits initial and changed snapshots', () async {
    final iterator = StreamIterator(
      activities.watchDefinitions(ActivityDefinitionQuery()),
    );
    expect(await iterator.moveNext(), isTrue);
    expect(iterator.current, isEmpty);

    final activity = _activity(4);
    await activities.save(activity);
    expect(await iterator.moveNext(), isTrue);
    expect(iterator.current.single, activity);
    await iterator.cancel();
  });

  test('historical snapshots survive definition edit and deletion', () async {
    final definition = _activity(5, name: 'Original name');
    await activities.save(definition);
    final action = _action(50, definition: definition);
    await actions.append(action);

    await activities.save(
      definition.copyWith(name: 'New name', modifiedAt: _instant(30)),
    );
    await activities.deleteById(definition.id);

    final stored = await actions.findEffectiveForAnyVersionId(action.id);
    expect(stored?.snapshot.activityName, 'Original name');
    expect(stored?.activityDefinitionId, definition.id);
    expect(await activities.findById(definition.id), isNull);
  });

  test(
    'corrections are effective once and deleting any version deletes chain',
    () async {
      final definition = _activity(6);
      final root = _action(60, definition: definition);
      final correction = root.corrected(
        id: _id(61),
        occurredAt: _instant(61),
        originalLocalDate: LocalDate(2026, 12, 2),
        timeZoneId: _zone,
        snapshot: ActivitySnapshot.fromDefinition(
          definition.copyWith(name: 'Corrected snapshot'),
        ),
        categoryCode: definition.categoryCode,
        origin: RecordedActionOrigin.reminder,
        actionNotes: 'Corrected note',
      );
      await actions.append(root);
      await actions.append(correction);

      final range = RepositoryDateRange(
        LocalDate(2026, 12, 1),
        LocalDate(2026, 12, 31),
      );
      final effective = await actions.queryEffective(
        RecordedActionQuery(dateRange: range),
      );
      expect(effective.map((action) => action.toJson()).toList(), [
        correction.toJson(),
      ]);
      expect(
        (await actions.queryEffective(
          RecordedActionQuery(dateRange: range, includeCorrectedVersions: true),
        )).length,
        2,
      );
      expect(
        (await actions.findCorrectionHistory(root.id))?.effectiveActions
            .map((action) => action.toJson())
            .toList(),
        [correction.toJson()],
      );
      expect(
        (await actions.findEffectiveForAnyVersionId(root.id))?.toJson(),
        correction.toJson(),
      );

      await expectLater(
        actions.append(
          root.corrected(
            id: _id(62),
            occurredAt: _instant(62),
            originalLocalDate: LocalDate(2026, 12, 3),
            timeZoneId: _zone,
            snapshot: root.snapshot,
            categoryCode: root.categoryCode,
            origin: root.origin,
          ),
        ),
        throwsA(
          isA<RepositoryFailure>().having(
            (failure) => failure.code,
            'code',
            RepositoryFailureCode.conflict,
          ),
        ),
      );

      await actions.deleteCorrectionChain(correction.id);
      expect(await actions.findCorrectionHistory(root.id), isNull);
      expect(
        await actions.queryEffective(RecordedActionQuery(dateRange: range)),
        isEmpty,
      );
    },
  );

  test('recorded action observation emits synthetic action changes', () async {
    final iterator = StreamIterator(
      actions.watchEffective(
        RecordedActionQuery(
          dateRange: RepositoryDateRange(
            LocalDate(2026, 12, 1),
            LocalDate(2026, 12, 31),
          ),
        ),
      ),
    );
    expect(await iterator.moveNext(), isTrue);
    expect(iterator.current, isEmpty);

    final action = _action(75, definition: _activity(8));
    await actions.append(action);
    expect(await iterator.moveNext(), isTrue);
    expect(iterator.current.map((record) => record.toJson()).toList(), [
      action.toJson(),
    ]);
    await iterator.cancel();
  });

  test('encrypted schema-v5 upgrade preserves records and legacy meanings', () async {
    final definition = _activity(79, name: 'Schema migration synthetic')
        .copyWith(
          categoryCode: ActivityCategoryCode.activityRomance,
          clearCareCategoryCode: true,
        );
    final action = _action(790, definition: definition);
    await activities.save(definition);
    await actions.append(action);

    final legacyId = _id(791);
    await database.customStatement(
      '''INSERT INTO activity_definitions
         (id, name, category_code, description, estimated_duration_minutes,
          personal_notes, requires_preparation, preparation_notes,
          planning_available, created_at_micros, modified_at_micros,
          care_category_code)
         VALUES (?, ?, ?, NULL, NULL, NULL, 0, NULL, 1, ?, ?, NULL)''',
      [
        legacyId.value,
        'Legacy care classification',
        'care.comfort',
        _instant(791).microsecondsSinceEpoch,
        _instant(791).microsecondsSinceEpoch,
      ],
    );
    await database.customStatement(
      'INSERT INTO activity_contexts(activity_id, context_code) VALUES (?, ?)',
      [legacyId.value, ActivityContextCode.everydayCare.value],
    );

    await database.customStatement(
      'DROP INDEX idx_activity_definitions_care_category',
    );
    await database.customStatement(
      'ALTER TABLE activity_definitions DROP COLUMN care_category_code',
    );
    await _dropPostV5FeatureSchema(database);
    await database.customStatement('PRAGMA user_version = 5');
    await coordinator.close();

    coordinator = DatabaseLifecycleCoordinator(
      persistenceEnabled: true,
      keyVault: vault,
      opener: SqlCipherDatabaseOpener(),
    );
    final opened = await coordinator.openExisting();
    expect(
      opened.phase,
      DatabaseLifecyclePhase.ready,
      reason: opened.failure?.toString(),
    );
    database = opened.database! as TogetherFoundationDatabase;
    accessGuard = RepositoryAccessGuard(
      persistenceEnabled: () => true,
      lifecyclePhase: () => DatabaseLifecyclePhase.ready,
    );
    activities = DriftActivityRepository(database, accessGuard);
    actions = DriftRecordedActionRepository(database, accessGuard);

    expect(foundationSchemaVersion, 15);
    expect(
      (await database.customSelect('PRAGMA user_version').getSingle())
          .read<int>('user_version'),
      foundationSchemaVersion,
    );
    expect(await activities.findById(definition.id), definition);
    expect(
      (await actions.findEffectiveForAnyVersionId(action.id))?.toJson(),
      action.toJson(),
    );
    final legacy = await activities.findById(legacyId);
    expect(legacy?.generalCategory, isNull);
    expect(legacy?.categoryCode, ActivityCategoryCode.careComfort);
    expect(legacy?.careCategoryCode, ActivityCategoryCode.careComfort);
  });

  test(
    'persisted snapshot version errors are typed and preserve the record',
    () async {
      final action = _action(76, definition: _activity(9));
      await actions.append(action);
      await database.customStatement(
        'DROP TRIGGER activity_snapshot_immutable_update_guard',
      );
      await database.customStatement(
        'UPDATE activity_snapshots SET format_version = 99, payload_json = ? WHERE action_id = ?',
        [
          '{"formatVersion":99,"future":"preserved synthetic payload"}',
          action.id.value,
        ],
      );

      await expectLater(
        actions.findCorrectionHistory(action.id),
        throwsA(
          isA<RepositoryFailure>().having(
            (failure) => failure.code,
            'code',
            RepositoryFailureCode.unsupportedDataVersion,
          ),
        ),
      );
      expect(
        await database
            .customSelect(
              'SELECT payload_json FROM activity_snapshots WHERE action_id = ?',
              variables: [Variable.withString(action.id.value)],
            )
            .getSingle()
            .then((row) => row.read<String>('payload_json')),
        contains('future'),
      );
    },
  );

  test('snapshot insert failure rolls back the action row', () async {
    await database.customStatement('''
      CREATE TRIGGER reject_synthetic_snapshot
      BEFORE INSERT ON activity_snapshots
      BEGIN SELECT RAISE(ABORT, 'synthetic rollback'); END
    ''');
    final action = _action(70, definition: _activity(7));

    await expectLater(
      actions.append(action),
      throwsA(
        isA<RepositoryFailure>().having(
          (failure) => failure.code,
          'code',
          RepositoryFailureCode.constraintViolation,
        ),
      ),
    );
    expect(await actions.findCorrectionHistory(action.id), isNull);
  });

  test('recorded actions and snapshots reject in-place mutation', () async {
    final action = _action(77, definition: _activity(10));
    await actions.append(action);

    await expectLater(
      database.customStatement(
        'UPDATE recorded_actions SET action_notes = ? WHERE id = ?',
        ['mutated', action.id.value],
      ),
      throwsA(isA<Exception>()),
    );
    await expectLater(
      database.customStatement(
        'UPDATE activity_snapshots SET payload_json = ? WHERE action_id = ?',
        ['{}', action.id.value],
      ),
      throwsA(isA<Exception>()),
    );
    expect(
      (await actions.findEffectiveForAnyVersionId(action.id))?.toJson(),
      action.toJson(),
    );
  });

  test('effective queries fail if a historical snapshot is missing', () async {
    final action = _action(78, definition: _activity(13));
    await actions.append(action);
    await database.customStatement(
      'DROP TRIGGER activity_snapshot_requires_action_guard',
    );
    await database.customStatement(
      'DELETE FROM activity_snapshots WHERE action_id = ?',
      [action.id.value],
    );

    await expectLater(
      actions.queryEffective(
        RecordedActionQuery(
          dateRange: RepositoryDateRange(
            LocalDate(2026, 12, 1),
            LocalDate(2026, 12, 31),
          ),
        ),
      ),
      throwsA(
        isA<RepositoryFailure>().having(
          (failure) => failure.code,
          'code',
          RepositoryFailureCode.integrityFailure,
        ),
      ),
    );
  });

  test(
    'version 1 foundation schema migrates to the current domain schema',
    () async {
      await database.customStatement('PRAGMA foreign_keys = OFF');
      try {
        final triggers = await database
            .customSelect(
              "SELECT name FROM sqlite_schema WHERE type = 'trigger'",
            )
            .get();
        for (final row in triggers) {
          await database.customStatement(
            'DROP TRIGGER "${row.read<String>('name')}"',
          );
        }
        final tables = await database
            .customSelect(
              "SELECT name FROM sqlite_schema WHERE type = 'table' "
              "AND name NOT LIKE 'sqlite_%' AND name <> 'storage_metadata'",
            )
            .get();
        for (final row in tables) {
          await database.customStatement(
            'DROP TABLE "${row.read<String>('name')}"',
          );
        }
      } finally {
        await database.customStatement('PRAGMA foreign_keys = ON');
      }
      await database.customStatement('PRAGMA user_version = 1');
      await coordinator.close();

      coordinator = DatabaseLifecycleCoordinator(
        persistenceEnabled: true,
        keyVault: vault,
        opener: SqlCipherDatabaseOpener(),
      );
      final opened = await coordinator.openExisting();
      expect(
        opened.phase,
        DatabaseLifecyclePhase.ready,
        reason: opened.failure?.toString(),
      );
      database = opened.database! as TogetherFoundationDatabase;
      expect(
        (await database.customSelect('PRAGMA user_version').getSingle())
            .read<int>('user_version'),
        foundationSchemaVersion,
      );
      final names = await database
          .customSelect(
            "SELECT name FROM sqlite_schema WHERE type = 'table' AND name NOT LIKE 'sqlite_%'",
          )
          .get();
      expect(
        names.map((row) => row.read<String>('name')),
        containsAll([
          'storage_metadata',
          'activity_definitions',
          'activity_contexts',
          'recorded_actions',
          'activity_snapshots',
        ]),
      );
      final indexes = await database
          .customSelect(
            "SELECT name FROM sqlite_schema WHERE type = 'index' AND name NOT LIKE 'sqlite_%'",
          )
          .get();
      expect(
        indexes.map((row) => row.read<String>('name')),
        containsAll([
          'idx_activity_definitions_category',
          'idx_activity_definitions_care_category',
          'idx_activity_contexts_context',
          'idx_recorded_actions_local_date_category',
          'idx_recorded_actions_activity',
        ]),
      );
    },
  );
}

final _category = ActivityCategoryCode.careQualityTime;
final _generalCategory = ActivityCategoryCode.activityCare;
final _zone = TimeZoneId.parse('America/New_York');

UuidV4 _id(int value) => UuidV4.parse(
  '00000000-0000-4000-8000-${value.toString().padLeft(12, '0')}',
);

Future<void> _dropPostV5FeatureSchema(
  TogetherFoundationDatabase database,
) async {
  for (final trigger in [
    'moment_plan_preserve_milestone_owner',
    'plan_milestone_special_owner_insert',
    'plan_milestone_special_owner_update',
    'plan_milestone_event_transition_insert',
    'plan_milestone_event_immutable_update',
    'plan_milestone_status_event_guard',
    'plan_milestone_task_link_insert_guard',
    'plan_milestone_task_link_update_guard',
    'plan_milestone_task_link_plan_type_guard',
    'plan_budget_insert_guard',
    'plan_budget_update_guard',
    'plan_expense_insert_guard',
    'plan_expense_update_guard',
    'moment_plan_budget_type_guard',
  ]) {
    await database.customStatement('DROP TRIGGER IF EXISTS $trigger');
  }
  for (final table in [
    'message_categories',
    'personal_messages',
    'plan_expenses',
    'plan_budgets',
    'plan_milestone_task_links',
    'plan_milestone_events',
    'plan_milestones',
    'plan_inspiration_links',
  ]) {
    await database.customStatement('DROP TABLE IF EXISTS $table');
  }
}

UtcInstant _instant(int seconds) => UtcInstant.fromMicrosecondsSinceEpoch(
  seconds * Duration.microsecondsPerSecond,
);

ActivityDefinition _activity(
  int id, {
  String name = 'Shared activity',
  List<ActivityContextCode>? contexts,
  bool planningAvailable = true,
}) => ActivityDefinition(
  id: _id(id),
  name: name,
  categoryCode: _generalCategory,
  careCategoryCode: _category,
  contextCodes: contexts ?? [ActivityContextCode.everydayCare],
  description: 'Synthetic definition description',
  estimatedDurationMinutes: 20,
  personalNotes: 'Synthetic definition note',
  requiresPreparation: true,
  preparationNotes: 'Synthetic preparation note',
  planningAvailable: planningAvailable,
  createdAt: _instant(id),
  modifiedAt: _instant(id),
);

RecordedAction _action(int id, {required ActivityDefinition definition}) =>
    RecordedAction(
      id: _id(id),
      occurredAt: _instant(id),
      originalLocalDate: LocalDate(2026, 12, 1),
      timeZoneId: _zone,
      snapshot: ActivitySnapshot.fromDefinition(definition),
      categoryCode: definition.categoryCode,
      origin: RecordedActionOrigin.selfInitiated,
      actionNotes: 'Synthetic explicit action note',
      activityDefinitionId: definition.id,
    );
