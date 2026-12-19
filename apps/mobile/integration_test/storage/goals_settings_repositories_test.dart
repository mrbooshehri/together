import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:together/domain/activity_snapshot.dart';
import 'package:together/domain/insights_goals.dart';
import 'package:together/domain/insights_models.dart';
import 'package:together/domain/recorded_actions.dart';
import 'package:together/domain/repository_contracts.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/storage/activity_action_repositories.dart';
import 'package:together/storage/database_key_vault.dart';
import 'package:together/storage/database_lifecycle.dart';
import 'package:together/storage/database_providers.dart';
import 'package:together/storage/personal_goal_repository.dart';
import 'package:together/storage/repository_access.dart';
import 'package:together/storage/repository_providers.dart';
import 'package:together/storage/sqlcipher_database_opener.dart';
import 'package:together/storage/together_foundation_database.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late MethodChannelDatabaseKeyVault vault;
  late DatabaseLifecycleCoordinator coordinator;
  late TogetherFoundationDatabase database;
  late RepositoryAccessGuard guard;
  late DriftRecordedActionRepository actions;
  late PersonalGoalRepository goals;

  setUp(() async {
    final namespace =
        'c3-test-stage-35e-${Random.secure().nextInt(0x7fffffff).toRadixString(16)}';
    vault = MethodChannelDatabaseKeyVault.synthetic(namespace: namespace);
    coordinator = DatabaseLifecycleCoordinator(
      persistenceEnabled: true,
      keyVault: vault,
      opener: SqlCipherDatabaseOpener(),
    );
    final opened = await coordinator.initializeFresh(
      authorization: FreshDatabaseAuthorization.explicitUserApproval,
    );
    expect(opened.phase, DatabaseLifecyclePhase.ready);
    database = opened.database! as TogetherFoundationDatabase;
    guard = _readyGuard();
    actions = DriftRecordedActionRepository(database, guard);
    goals = DriftPersonalGoalRepository(database, guard, actions);
  });

  tearDown(() async {
    await coordinator.close();
    await vault.cleanupSynthetic();
  });

  test(
    'goal CRUD, status filtering and observation preserve identity',
    () async {
      final starting = _goal(1);
      final snapshots = <List<PersonalGoal>>[];
      final initial = Completer<void>();
      final changedEmission = Completer<void>();
      final subscription = goals.watchAll().listen((items) {
        snapshots.add(items);
        if (snapshots.length == 1) initial.complete();
        if (snapshots.length == 2) changedEmission.complete();
      });
      await initial.future;
      await goals.save(starting);
      await changedEmission.future;
      await subscription.cancel();
      expect(snapshots.first, isEmpty);
      expect(snapshots.last.single.id, starting.id);
      expect((await goals.findById(starting.id))?.title, starting.title);

      final edited = _goal(1, title: 'Edited title', target: 4);
      final editedSnapshots = goals.watchAll().take(2).toList();
      await goals.save(edited);
      final changed = await editedSnapshots;
      expect(changed.last.single.title, 'Edited title');
      expect(changed.last.single.createdAt, starting.createdAt);
      expect(
        (await goals
                .watch(PersonalGoalQuery(statuses: {PersonalGoalStatus.active}))
                .first)
            .map((value) => value.id),
        [edited.id],
      );

      final paused = _goal(2, status: PersonalGoalStatus.paused);
      await goals.save(paused);
      expect(
        (await goals
                .watch(PersonalGoalQuery(statuses: {PersonalGoalStatus.paused}))
                .first)
            .map((value) => value.id),
        [paused.id],
      );
      await goals.delete(edited.id);
      expect(await goals.findById(edited.id), isNull);
    },
  );

  test(
    'progress uses effective actions and updates after correction/deletion',
    () async {
      final goal = _goal(
        10,
        category: InsightsCategory.communication,
        createdAt: UtcInstant.fromDateTime(DateTime.utc(2026, 12, 3)),
      );
      await goals.save(goal);
      expect(
        (await goals.progressFor(
          goal.id,
          now: DateTime(2026, 12, 6, 12),
        ))!.actionCount,
        0,
      );

      final beforeGoal = _action(
        20,
        day: 2,
        category: 'insights.communication',
      );
      final root = _action(21, day: 4, category: 'unclassified.example');
      await actions.append(beforeGoal);
      await actions.append(root);
      expect(
        (await goals.progressFor(
          goal.id,
          now: DateTime(2026, 12, 6, 12),
        ))!.actionCount,
        0,
      );

      final corrected = root.corrected(
        id: _id(22),
        occurredAt: _instant(4),
        originalLocalDate: _date(4),
        timeZoneId: _zone,
        snapshot: ActivitySnapshot(
          activityName: root.snapshot.activityName,
          categoryCode: ActivityCategoryCode('insights.communication'),
          contextCodes: root.snapshot.contextCodes,
          estimatedDurationMinutes: null,
          requiresPreparation: false,
        ),
        categoryCode: ActivityCategoryCode('insights.communication'),
        origin: RecordedActionOrigin.selfInitiated,
      );
      await actions.append(corrected);
      expect(
        (await goals.progressFor(
          goal.id,
          now: DateTime(2026, 12, 6, 12),
        ))!.actionCount,
        1,
      );

      final progressSnapshots = <InsightsGoalProgress?>[];
      final initialProgress = Completer<void>();
      final changedProgress = Completer<void>();
      final progressSubscription = goals
          .watchProgress(goal.id, now: DateTime(2026, 12, 6, 12))
          .listen((progress) {
            progressSnapshots.add(progress);
            if (progressSnapshots.length == 1) initialProgress.complete();
            if (progressSnapshots.length == 2) changedProgress.complete();
          });
      await initialProgress.future;
      await actions.deleteCorrectionChain(root.id);
      await changedProgress.future;
      await progressSubscription.cancel();
      expect(progressSnapshots.first?.actionCount, 1);
      expect(progressSnapshots.last?.actionCount, 0);
    },
  );

  test(
    'paused goals and unavailable versus measured-zero progress stay distinct',
    () async {
      final active = _goal(30);
      final paused = _goal(31, status: PersonalGoalStatus.paused);
      await goals.save(active);
      await goals.save(paused);
      final measured = await goals.progressFor(
        active.id,
        now: DateTime(2026, 12, 6, 12),
      );
      final pausedResult = await goals.progressFor(
        paused.id,
        now: DateTime(2026, 12, 6, 12),
      );
      expect(measured?.actionCount, 0);
      expect(pausedResult?.actionCount, isNull);
      expect(pausedResult?.isPaused, isTrue);
    },
  );

  test('synthetic goal definitions reopen from encrypted storage', () async {
    final goal = _goal(
      35,
      title: 'Synthetic reopen goal',
      target: 5,
      status: PersonalGoalStatus.paused,
    );
    await goals.save(goal);
    await coordinator.close();
    coordinator = DatabaseLifecycleCoordinator(
      persistenceEnabled: true,
      keyVault: vault,
      opener: SqlCipherDatabaseOpener(),
    );
    final reopened = await coordinator.openExisting();
    expect(reopened.phase, DatabaseLifecyclePhase.ready);
    database = reopened.database! as TogetherFoundationDatabase;
    guard = _readyGuard();
    actions = DriftRecordedActionRepository(database, guard);
    goals = DriftPersonalGoalRepository(database, guard, actions);
    final restored = await goals.findById(goal.id);
    expect(restored?.title, goal.title);
    expect(restored?.targetCount, goal.targetCount);
    expect(restored?.status, PersonalGoalStatus.paused);
    expect(restored?.createdAt, goal.createdAt);
  });

  test(
    'v4 to current schema migration preserves actions and adds goals',
    () async {
      final action = _action(40, day: 6, category: 'insights.communication');
      await actions.append(action);
      await _dropPostV4FeatureSchema(database);
      await database.customStatement('PRAGMA user_version = 4');
      await coordinator.close();
      coordinator = DatabaseLifecycleCoordinator(
        persistenceEnabled: true,
        keyVault: vault,
        opener: SqlCipherDatabaseOpener(),
      );
      final reopened = await coordinator.openExisting();
      expect(reopened.phase, DatabaseLifecyclePhase.ready);
      database = reopened.database! as TogetherFoundationDatabase;
      guard = _readyGuard();
      actions = DriftRecordedActionRepository(database, guard);
      goals = DriftPersonalGoalRepository(database, guard, actions);
      expect(
        (await actions.queryEffective(
          RecordedActionQuery(
            dateRange: RepositoryDateRange(_date(6), _date(6)),
          ),
        )).single.id,
        action.id,
      );
      expect(
        (await database.customSelect('PRAGMA user_version').getSingle())
            .read<int>('user_version'),
        foundationSchemaVersion,
      );
      expect(await database.select(database.personalGoals).get(), isEmpty);
    },
  );

  test('v4 migration rolls back after an injected DDL failure', () async {
    final action = _action(41, day: 7, category: 'insights.communication');
    await actions.append(action);
    await _dropPostV4FeatureSchema(database);
    await database.customStatement(
      'CREATE TABLE migration_collision (id INTEGER PRIMARY KEY, code TEXT)',
    );
    await database.customStatement(
      'CREATE INDEX idx_personal_goals_status_category '
      'ON migration_collision(code)',
    );
    await database.customStatement('PRAGMA user_version = 4');

    await expectLater(
      database.migration.onUpgrade(
        database.createMigrator(),
        4,
        foundationSchemaVersion,
      ),
      throwsA(anything),
    );

    final tableNames = await database
        .customSelect(
          "SELECT name FROM sqlite_schema WHERE type = 'table' AND name = 'personal_goals'",
        )
        .get();
    expect(tableNames, isEmpty);
    expect(
      (await database.customSelect('PRAGMA user_version').getSingle())
          .read<int>('user_version'),
      4,
    );
    expect(
      (await actions.queryEffective(
        RecordedActionQuery(dateRange: RepositoryDateRange(_date(7), _date(7))),
      )).single.id,
      action.id,
    );

    await database.customStatement(
      'DROP INDEX idx_personal_goals_status_category',
    );
    await database.customStatement('DROP TABLE migration_collision');
    await database.migration.onUpgrade(
      database.createMigrator(),
      4,
      foundationSchemaVersion,
    );
    expect(
      (await database.customSelect('PRAGMA user_version').getSingle())
          .read<int>('user_version'),
      foundationSchemaVersion,
    );
    expect(await database.select(database.personalGoals).get(), isEmpty);
    expect(
      await database.customSelect('PRAGMA foreign_key_check').get(),
      isEmpty,
    );
  });

  test(
    'goal provider remains behind the closed production persistence gate',
    () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      expect(container.read(databasePersistenceGateProvider), isFalse);
      expect(() {
        try {
          container.read(personalGoalRepositoryProvider);
          fail('The disabled persistence gate must block the repository.');
        } on Object catch (error) {
          expect(error.toString(), contains('persistenceDisabled'));
        }
      }, returnsNormally);
    },
  );
}

RepositoryAccessGuard _readyGuard() => RepositoryAccessGuard(
  persistenceEnabled: () => true,
  lifecyclePhase: () => DatabaseLifecyclePhase.ready,
);

PersonalGoal _goal(
  int id, {
  String title = 'Synthetic goal',
  int target = 3,
  InsightsCategory? category,
  PersonalGoalStatus status = PersonalGoalStatus.active,
  UtcInstant? createdAt,
}) => PersonalGoal(
  id: _id(id),
  title: title,
  targetCount: target,
  frequency: InsightsGoalFrequency.weekly,
  category: category,
  status: status,
  createdAt: createdAt ?? UtcInstant.fromMicrosecondsSinceEpoch(1),
);

RecordedAction _action(
  int id, {
  int year = 2026,
  int month = 12,
  required int day,
  required String category,
}) {
  final snapshot = ActivitySnapshot(
    activityName: 'Synthetic action $id',
    categoryCode: ActivityCategoryCode(category),
    contextCodes: [ActivityContextCode.anyTime],
    estimatedDurationMinutes: null,
    requiresPreparation: false,
  );
  return RecordedAction(
    id: _id(id),
    occurredAt: UtcInstant.fromDateTime(DateTime.utc(year, month, day, 9)),
    originalLocalDate: LocalDate(year, month, day),
    timeZoneId: _zone,
    snapshot: snapshot,
    categoryCode: snapshot.categoryCode,
    origin: RecordedActionOrigin.selfInitiated,
  );
}

Future<void> _dropPostV4FeatureSchema(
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
    'plan_expenses',
    'plan_budgets',
    'plan_milestone_task_links',
    'plan_milestone_events',
    'plan_milestones',
    'plan_inspiration_links',
    'personal_goals',
  ]) {
    await database.customStatement('DROP TABLE IF EXISTS $table');
  }
}

UuidV4 _id(int value) => UuidV4.parse(
  '00000000-0000-4000-8000-${value.toString().padLeft(12, '0')}',
);
LocalDate _date(int day) => LocalDate(2026, 12, day);
final _zone = TimeZoneId.parse('Asia/Tehran');
UtcInstant _instant(int day) =>
    UtcInstant.fromDateTime(DateTime.utc(2026, 12, day, 9));
