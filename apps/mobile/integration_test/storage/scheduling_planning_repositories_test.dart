import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:integration_test/integration_test.dart';
import 'package:drift/drift.dart' show Migrator, Variable;
import 'package:together/domain/activity_snapshot.dart';
import 'package:together/domain/activity_definition.dart';
import 'package:together/domain/availability_models.dart';
import 'package:together/domain/calendar_source.dart';
import 'package:together/domain/canonical_serializers.dart';
import 'package:together/domain/planning_models.dart';
import 'package:together/domain/plan_inspiration_link.dart';
import 'package:together/domain/planning_budget.dart';
import 'package:together/domain/recorded_actions.dart';
import 'package:together/domain/reminder_models.dart';
import 'package:together/domain/repository_contracts.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/storage/activity_action_repositories.dart';
import 'package:together/storage/database_key_vault.dart';
import 'package:together/storage/database_lifecycle.dart';
import 'package:together/storage/database_providers.dart';
import 'package:together/storage/repository_access.dart';
import 'package:together/storage/repository_providers.dart';
import 'package:together/storage/scheduling_planning_repositories.dart';
import 'package:together/storage/sqlcipher_database_opener.dart';
import 'package:together/storage/together_foundation_database.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late MethodChannelDatabaseKeyVault vault;
  late DatabaseLifecycleCoordinator coordinator;
  late TogetherFoundationDatabase database;
  late RepositoryAccessGuard guard;
  late DriftRecordedActionRepository actions;
  late DriftReminderRepository reminders;
  late DriftPlanningRepository planning;
  late DriftAvailabilityRepository availability;
  late DriftCalendarSourceRepository sources;

  setUp(() async {
    final namespace =
        'c3-test-stage-35d-${Random.secure().nextInt(0x7fffffff).toRadixString(16)}';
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
    guard = RepositoryAccessGuard(
      persistenceEnabled: () => true,
      lifecyclePhase: () => DatabaseLifecyclePhase.ready,
    );
    actions = DriftRecordedActionRepository(database, guard);
    reminders = DriftReminderRepository(database, guard, actions);
    planning = DriftPlanningRepository(database, guard, actions);
    availability = DriftAvailabilityRepository(database, guard);
    sources = DriftCalendarSourceRepository(database, guard);
  });

  tearDown(() async {
    await coordinator.close();
    await vault.cleanupSynthetic();
  });

  test(
    'plan inspiration links are independent and cascade only with plan',
    () async {
      final plan = MomentPlan(
        id: _id(930),
        title: 'Synthetic inspiration plan',
        planType: PlanType.special,
        specialPlanCategory: SpecialPlanCategory.celebration,
        scheduleAnchor: PlanScheduleAnchor.standalone(),
        createdAt: _instant(930),
        modifiedAt: _instant(930),
      );
      await planning.savePlanAggregate(
        plan: plan,
        steps: const [],
        dependencies: const [],
      );
      final link = PlanInspirationLink(
        id: _id(931),
        planId: plan.id,
        source: PlanInspirationSource.savedIdea,
        sourceId: _id(932),
        linkedAt: _instant(932),
      );
      await planning.addPlanInspirationLink(link);
      final restored =
          (await planning.watchPlanInspirationLinks(plan.id).first).single;
      expect(restored.id, link.id);
      expect(restored.planId, link.planId);
      expect(restored.source, link.source);
      expect(restored.sourceId, link.sourceId);
      expect(restored.linkedAt, link.linkedAt);
      await expectLater(
        planning.addPlanInspirationLink(link),
        throwsA(isA<RepositoryFailure>()),
      );
      await planning.deletePlanInspirationLink(
        planId: plan.id,
        linkId: link.id,
      );
      expect(await planning.watchPlanInspirationLinks(plan.id).first, isEmpty);
      await planning.addPlanInspirationLink(link);
      await planning.deletePlanAggregate(plan.id);
      expect(
        await database.select(database.planInspirationLinks).get(),
        isEmpty,
      );
    },
  );

  test('v9 to v10 migration failure rolls back every partial object', () async {
    final plan = MomentPlan(
      id: _id(950),
      title: 'Preserved synthetic plan',
      planType: PlanType.special,
      specialPlanCategory: SpecialPlanCategory.celebration,
      scheduleAnchor: PlanScheduleAnchor.standalone(),
      createdAt: _instant(950),
      modifiedAt: _instant(950),
    );
    final step = PlanStep(
      id: _id(951),
      planId: plan.id,
      title: 'Preserved synthetic task',
      isRequired: false,
      notes: 'Existing metadata',
      createdAt: _instant(951),
      updatedAt: _instant(951),
    );
    await planning.savePlanAggregate(
      plan: plan,
      steps: [step],
      dependencies: const [],
    );
    final originalPayload = (await (database.select(
      database.momentPlans,
    )..where((row) => row.id.equals(plan.id.value))).getSingle()).payloadJson;
    await _dropPlanMilestoneSchema(database);
    await database.customStatement('''
      CREATE TRIGGER plan_milestone_special_owner_insert
      BEFORE INSERT ON moment_plans BEGIN SELECT 1; END
    ''');
    await database.customStatement('PRAGMA user_version = 9');

    await expectLater(
      database.migration.onUpgrade(
        Migrator(database),
        9,
        foundationSchemaVersion,
      ),
      throwsA(anything),
    );

    expect(
      (await database.customSelect('PRAGMA user_version').getSingle())
          .read<int>('user_version'),
      9,
    );
    final partialTables = await database.customSelect('''
      SELECT name FROM sqlite_master
      WHERE type = 'table' AND name IN ('plan_milestones', 'plan_milestone_events')
    ''').get();
    expect(partialTables, isEmpty);
    final partialTriggers = await database.customSelect('''
      SELECT name FROM sqlite_master
      WHERE type = 'trigger' AND name IN (
        'moment_plan_preserve_milestone_owner',
        'plan_milestone_event_transition_insert'
      )
    ''').get();
    expect(partialTriggers, isEmpty);
    expect(
      (await (database.select(
        database.momentPlans,
      )..where((row) => row.id.equals(plan.id.value))).getSingle()).payloadJson,
      originalPayload,
    );
    expect((await planning.watchSteps(plan.id).first).single.notes, step.notes);
  });

  test(
    'schema v9 migration and encrypted milestone lifecycle round trip',
    () async {
      final planId = _id(960);
      final firstId = _id(961);
      final secondId = _id(962);
      final revision = PlanStepScheduleRevision(
        id: _id(963),
        planId: planId,
        stepId: firstId,
        sequence: 1,
        date: _date,
        time: null,
        timeZoneId: null,
        createdAt: _instant(963),
        reason: 'Synthetic schedule history',
      );
      final first = PlanStep(
        id: firstId,
        planId: planId,
        title: 'Choose a place',
        isRequired: true,
        sequence: 0,
        notes: 'Keep it quiet',
        scheduleRevisions: [revision],
      );
      final second = PlanStep(
        id: secondId,
        planId: planId,
        title: 'Set aside time',
        isRequired: false,
        sequence: 1,
      );
      final plan = MomentPlan(
        id: planId,
        title: 'Synthetic Special Plan',
        planType: PlanType.special,
        specialPlanCategory: SpecialPlanCategory.celebration,
        scheduleAnchor: PlanScheduleAnchor.standalone(date: _date),
        createdAt: _instant(960),
        modifiedAt: _instant(960),
      );
      await planning.savePlanAggregate(
        plan: plan,
        steps: [first, second],
        dependencies: [
          PlanStepDependency(
            planId: planId,
            prerequisiteStepId: firstId,
            dependentStepId: secondId,
          ),
        ],
      );
      final originalPlanPayload = (await (database.select(
        database.momentPlans,
      )..where((row) => row.id.equals(planId.value))).getSingle()).payloadJson;
      final originalStepPayloads =
          (await (database.select(
                database.planSteps,
              )..where((row) => row.planId.equals(planId.value))).get())
              .map((row) => row.payloadJson)
              .toList();
      final originalDependencies = await planning.dependenciesForPlan(planId);

      for (final trigger in [
        'moment_plan_preserve_milestone_owner',
        'plan_milestone_special_owner_insert',
        'plan_milestone_special_owner_update',
        'plan_milestone_event_transition_insert',
        'plan_milestone_event_immutable_update',
        'plan_milestone_status_event_guard',
        'plan_milestone_task_link_insert_guard',
        'plan_milestone_task_link_update_guard',
      ]) {
        await database.customStatement('DROP TRIGGER $trigger');
      }
      await database.customStatement('DROP TABLE plan_milestone_task_links');
      await database.customStatement('DROP TABLE plan_milestone_events');
      await database.customStatement('DROP TABLE plan_milestones');
      await _dropPlanBudgetSchema(database);
      await database.customStatement('PRAGMA user_version = 9');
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
      guard = RepositoryAccessGuard(
        persistenceEnabled: () => true,
        lifecyclePhase: () => DatabaseLifecyclePhase.ready,
      );
      actions = DriftRecordedActionRepository(database, guard);
      planning = DriftPlanningRepository(database, guard, actions);

      expect(foundationSchemaVersion, 14);
      expect((await planning.watchPlanMilestones(planId).first), isEmpty);
      expect(
        (await (database.select(
              database.momentPlans,
            )..where((row) => row.id.equals(planId.value))).getSingle())
            .payloadJson,
        originalPlanPayload,
      );
      expect(
        (await (database.select(
          database.planSteps,
        )..where((row) => row.planId.equals(planId.value))).get()).map(
          (row) => row.payloadJson,
        ),
        originalStepPayloads,
      );
      expect(await planning.dependenciesForPlan(planId), originalDependencies);
      expect(
        (await database.select(database.planStepScheduleRevisions).get())
            .length,
        1,
      );

      final milestoneId = _id(964);
      final at = _instant(970);
      final milestone = PlanMilestone(
        id: milestoneId,
        planId: planId,
        name: 'Choose a place together',
        targetDate: null,
        notes: 'Synthetic note',
        status: PlanMilestoneStatus.upcoming,
        createdAt: at,
        updatedAt: at,
      );
      await planning.createPlanMilestone(milestone);
      final reachedAt = _instant(971);
      await planning.reachPlanMilestone(
        planId: planId,
        milestoneId: milestoneId,
        eventId: _id(965),
        at: reachedAt,
      );
      await planning.reopenPlanMilestone(
        planId: planId,
        milestoneId: milestoneId,
        eventId: _id(966),
        at: reachedAt,
      );
      expect(
        await planning.watchPlanMilestoneEvents(milestoneId).first,
        hasLength(2),
      );

      await coordinator.close();
      coordinator = DatabaseLifecycleCoordinator(
        persistenceEnabled: true,
        keyVault: vault,
        opener: SqlCipherDatabaseOpener(),
      );
      final reopened = await coordinator.openExisting();
      expect(reopened.phase, DatabaseLifecyclePhase.ready);
      database = reopened.database! as TogetherFoundationDatabase;
      guard = RepositoryAccessGuard(
        persistenceEnabled: () => true,
        lifecyclePhase: () => DatabaseLifecyclePhase.ready,
      );
      actions = DriftRecordedActionRepository(database, guard);
      planning = DriftPlanningRepository(database, guard, actions);
      expect(
        (await planning.watchPlanMilestones(planId).first).single.status,
        PlanMilestoneStatus.upcoming,
      );
      final history = await planning
          .watchPlanMilestoneEvents(milestoneId)
          .first;
      expect(history.map((event) => event.sequence), [1, 2]);
      expect(history[0].occurredAt, reachedAt);
      expect(history[1].occurredAt, reachedAt);

      final wrongType = plan.reviseMaterially(
        planType: PlanType.simple,
        modifiedAt: _instant(980),
      );
      await expectLater(
        planning.savePlanAggregate(
          plan: wrongType,
          steps: [first, second],
          dependencies: originalDependencies,
        ),
        throwsA(isA<RepositoryFailure>()),
      );
      expect((await planning.findPlan(planId))?.planType, PlanType.special);

      await planning.deletePlanAggregate(planId);
      expect(await planning.findPlan(planId), isNull);
      expect(await planning.watchPlanMilestones(planId).first, isEmpty);
      expect(
        await planning.watchPlanMilestoneEvents(milestoneId).first,
        isEmpty,
      );
    },
  );

  test(
    'schema v6 through v12 preserves plans, task revisions and dependencies',
    () async {
      final planId = _id(901);
      final step = PlanStep(
        id: _id(902),
        planId: planId,
        title: 'Keep this step',
        isRequired: false,
      );
      final legacyPlan = MomentPlan(
        id: planId,
        title: 'Legacy plan without a type',
        planType: null,
        scheduleAnchor: PlanScheduleAnchor.standalone(date: _date),
        status: MomentPlanStatus.draft,
        createdAt: _instant(901),
        modifiedAt: _instant(901),
      );
      await planning.savePlanAggregate(
        plan: legacyPlan,
        steps: [step],
        dependencies: const [],
      );
      final originalStepRow = await (database.select(
        database.planSteps,
      )..where((row) => row.planId.equals(planId.value))).getSingle();
      expect(
        CanonicalDeserializer.planStep(
          (jsonDecode(originalStepRow.payloadJson) as Map)
              .cast<String, Object?>(),
        ).id,
        step.id,
      );

      await _dropPlanMilestoneSchema(database);

      final legacyPayload = Map<String, Object?>.of(
        legacyPlan.toCanonicalJson(),
      )..remove('planTypeCode');
      await database.customStatement('PRAGMA foreign_keys = OFF');
      expect(
        (await database.customSelect('PRAGMA foreign_keys').getSingle())
            .read<int>('foreign_keys'),
        0,
      );
      await database.customStatement('DROP TABLE moment_plans');
      await database.customStatement('''
      CREATE TABLE moment_plans (
        id TEXT NOT NULL PRIMARY KEY,
        title TEXT NOT NULL,
        status_code TEXT NOT NULL,
        anchor_kind_code TEXT NOT NULL,
        anchor_date TEXT,
        anchor_time TEXT,
        anchor_time_zone_id TEXT,
        occasion_id TEXT REFERENCES occasions(id) ON DELETE RESTRICT,
        created_at_micros INTEGER NOT NULL,
        modified_at_micros INTEGER NOT NULL,
        payload_json TEXT NOT NULL,
        CHECK (length(id) = 36),
        CHECK (length(trim(title)) > 0),
        CHECK (status_code IN ('draft', 'proposed', 'awaiting_approval', 'approved', 'active', 'review_required', 'completed', 'cancelled')),
        CHECK (anchor_kind_code IN ('standalone', 'occasion')),
        CHECK ((anchor_kind_code = 'standalone') = (anchor_date IS NOT NULL AND occasion_id IS NULL)),
        CHECK ((anchor_time IS NULL) = (anchor_time_zone_id IS NULL)),
        CHECK (modified_at_micros >= created_at_micros)
      )
    ''');
      await database.customStatement(
        'CREATE INDEX idx_moment_plans_status ON moment_plans(status_code, anchor_date)',
      );
      await database.customStatement(
        '''INSERT INTO moment_plans
         (id, title, status_code, anchor_kind_code, anchor_date, anchor_time,
          anchor_time_zone_id, occasion_id, created_at_micros,
          modified_at_micros, payload_json)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)''',
        [
          legacyPlan.id.value,
          legacyPlan.title,
          'draft',
          'standalone',
          _date.toString(),
          null,
          null,
          null,
          legacyPlan.createdAt.microsecondsSinceEpoch,
          legacyPlan.modifiedAt.microsecondsSinceEpoch,
          jsonEncode(legacyPayload),
        ],
      );
      await database.customStatement('PRAGMA foreign_keys = ON');
      expect(
        (await database.customSelect('PRAGMA foreign_keys').getSingle())
            .read<int>('foreign_keys'),
        1,
      );
      expect(
        (await database
                .customSelect('SELECT COUNT(*) AS count FROM plan_steps')
                .getSingle())
            .read<int>('count'),
        1,
      );
      await database.customStatement('PRAGMA user_version = 6');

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
      guard = RepositoryAccessGuard(
        persistenceEnabled: () => true,
        lifecyclePhase: () => DatabaseLifecyclePhase.ready,
      );
      actions = DriftRecordedActionRepository(database, guard);
      planning = DriftPlanningRepository(database, guard, actions);

      final migrated = await planning.findPlan(planId);
      expect(migrated?.title, legacyPlan.title);
      expect(migrated?.planType, isNull);
      expect(migrated?.scheduleAnchor.date, _date);
      final persistedStepRow = await (database.select(
        database.planSteps,
      )..where((row) => row.planId.equals(planId.value))).getSingle();
      expect(
        CanonicalDeserializer.planStep(
          (jsonDecode(persistedStepRow.payloadJson) as Map)
              .cast<String, Object?>(),
        ).id,
        step.id,
      );
      expect((await planning.watchSteps(planId).first).single.id, step.id);
      final typeColumn = await database
          .customSelect(
            'SELECT plan_type_code FROM moment_plans WHERE id = ?',
            variables: [Variable.withString(planId.value)],
          )
          .getSingle();
      expect(typeColumn.readNullable<String>('plan_type_code'), isNull);

      final undated = MomentPlan(
        id: _id(903),
        title: 'Date to be decided',
        planType: PlanType.simple,
        scheduleAnchor: PlanScheduleAnchor.standalone(),
        createdAt: _instant(903),
        modifiedAt: _instant(903),
      );
      await planning.savePlanAggregate(
        plan: undated,
        steps: [
          PlanStep(
            id: _id(904),
            planId: undated.id,
            title: 'Decide what to do',
            isRequired: false,
          ),
        ],
        dependencies: const [],
      );
      final storedUndated = await planning.findPlan(undated.id);
      expect(storedUndated?.planType, PlanType.simple);
      expect(storedUndated?.scheduleAnchor.date, isNull);
      expect(
        (await database.customSelect('PRAGMA user_version').getSingle())
            .read<int>('user_version'),
        13,
      );
    },
  );

  test(
    'schema v7 through v10 preserves plan graph and null category',
    () async {
      final planId = _id(910);
      final firstId = _id(911);
      final secondId = _id(912);
      final revision = PlanStepScheduleRevision(
        id: _id(913),
        planId: planId,
        stepId: firstId,
        sequence: 1,
        date: _date,
        time: null,
        timeZoneId: null,
        createdAt: _instant(913),
        reason: 'Synthetic original schedule',
      );
      final first = PlanStep(
        id: firstId,
        planId: planId,
        title: 'Prepare the place',
        isRequired: true,
        sequence: 0,
        scheduleRevisions: [revision],
      );
      final second = PlanStep(
        id: secondId,
        planId: planId,
        title: 'Set aside time',
        isRequired: false,
        sequence: 1,
      );
      final plan = MomentPlan(
        id: planId,
        title: 'Unclassified legacy celebration',
        planType: PlanType.special,
        specialPlanCategory: SpecialPlanCategory.celebration,
        scheduleAnchor: PlanScheduleAnchor.standalone(),
        createdAt: _instant(910),
        modifiedAt: _instant(910),
      );
      await planning.savePlanAggregate(
        plan: plan,
        steps: [first, second],
        dependencies: [
          PlanStepDependency(
            planId: planId,
            prerequisiteStepId: firstId,
            dependentStepId: secondId,
          ),
        ],
      );

      // Represent a valid schema-v7 record that had no category column or
      // category provenance. Its Special Plan type remains known.
      final oldPayload = Map<String, Object?>.of(plan.toCanonicalJson())
        ..['schemaVersion'] = 1
        ..remove('specialPlanCategoryCode');
      await database.customStatement(
        'UPDATE moment_plans SET special_plan_category_code = NULL, '
        'payload_json = ? WHERE id = ?',
        [jsonEncode(oldPayload), planId.value],
      );
      await _dropPlanMilestoneSchema(database);
      await database.customStatement(
        'ALTER TABLE moment_plans DROP COLUMN special_plan_category_code',
      );
      await database.customStatement('PRAGMA user_version = 7');
      await coordinator.close();

      coordinator = DatabaseLifecycleCoordinator(
        persistenceEnabled: true,
        keyVault: vault,
        opener: SqlCipherDatabaseOpener(),
      );
      final opened = await coordinator.openExisting();
      expect(opened.phase, DatabaseLifecyclePhase.ready);
      database = opened.database! as TogetherFoundationDatabase;
      guard = RepositoryAccessGuard(
        persistenceEnabled: () => true,
        lifecyclePhase: () => DatabaseLifecyclePhase.ready,
      );
      actions = DriftRecordedActionRepository(database, guard);
      planning = DriftPlanningRepository(database, guard, actions);

      expect(foundationSchemaVersion, 14);
      expect(
        (await database.customSelect('PRAGMA user_version').getSingle())
            .read<int>('user_version'),
        13,
      );
      expect(
        (await database
                .customSelect(
                  "SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'plan_milestones'",
                )
                .get())
            .length,
        1,
      );
      final migrated = await planning.findPlan(planId);
      expect(migrated?.planType, PlanType.special);
      expect(migrated?.specialPlanCategory, isNull);
      final steps = await planning.watchSteps(planId).first;
      expect(steps.map((step) => step.id), [firstId, secondId]);
      expect(steps.first.scheduleRevisionCount, 1);
      expect(await planning.dependenciesForPlan(planId), [
        PlanStepDependency(
          planId: planId,
          prerequisiteStepId: firstId,
          dependentStepId: secondId,
        ),
      ]);
      expect(
        (await database
                .customSelect(
                  'SELECT COUNT(*) AS count FROM plan_step_schedule_revisions',
                )
                .getSingle())
            .read<int>('count'),
        1,
      );
      final row = await database
          .customSelect(
            'SELECT special_plan_category_code FROM moment_plans WHERE id = ?',
            variables: [Variable.withString(planId.value)],
          )
          .getSingle();
      expect(row.readNullable<String>('special_plan_category_code'), isNull);
      final newlyPlanned = MomentPlan(
        id: _id(919),
        title: 'New planned state after migration',
        planType: PlanType.simple,
        scheduleAnchor: PlanScheduleAnchor.standalone(),
        status: MomentPlanStatus.planned,
        createdAt: _instant(919),
        modifiedAt: _instant(919),
      );
      await planning.savePlanAggregate(
        plan: newlyPlanned,
        steps: const [],
        dependencies: const [],
      );
      expect(
        (await planning.findPlan(newlyPlanned.id))?.status,
        MomentPlanStatus.planned,
      );

      final simple = MomentPlan(
        id: _id(914),
        title: 'Simple plan stays unclassified',
        planType: PlanType.simple,
        scheduleAnchor: PlanScheduleAnchor.standalone(),
        createdAt: _instant(914),
        modifiedAt: _instant(914),
      );
      await planning.savePlanAggregate(
        plan: simple,
        steps: const [],
        dependencies: const [],
      );
      await expectLater(
        database.customStatement(
          'UPDATE moment_plans SET special_plan_category_code = ? WHERE id = ?',
          ['birthday', simple.id.value],
        ),
        throwsA(anything),
      );
      final simpleRow = await database
          .customSelect(
            'SELECT special_plan_category_code FROM moment_plans WHERE id = ?',
            variables: [Variable.withString(simple.id.value)],
          )
          .getSingle();
      expect(
        simpleRow.readNullable<String>('special_plan_category_code'),
        isNull,
      );
    },
  );

  test(
    'reminders retain occurrence identity and outcome corrections',
    () async {
      final occasion = _occasion(1);
      await planning.saveOccasion(occasion);
      final definitions = [
        _reminder(
          10,
          EventReminderTrigger(
            occasionId: occasion.id,
            stages: [ReminderTriggerStage(id: 'prep', offsetMinutes: -60)],
          ),
        ),
        _reminder(
          11,
          HabitReminderTrigger(
            minimumIntervalDays: 3,
            maximumIntervalDays: 8,
            resetAfterRecordedAction: true,
          ),
        ),
        _reminder(
          12,
          SpontaneousReminderTrigger(
            minimumIntervalDays: 2,
            maximumIntervalDays: 10,
            eligibleContexts: const [],
          ),
        ),
        _reminder(
          13,
          ContextReminderTrigger(
            conditions: [
              ContextCondition(kind: ContextConditionKind.userAvailable),
            ],
          ),
        ),
      ];
      for (final definition in definitions) {
        await reminders.saveDefinition(definition);
        expect(await reminders.findDefinition(definition.id), isNotNull);
      }
      expect(await reminders.watchDefinitions().first, hasLength(4));
      final previous = definitions.first;
      final definitionChanges = reminders.watchDefinitions().take(2).toList();
      await reminders.saveDefinition(
        ReminderDefinition(
          id: previous.id,
          title: 'Updated synthetic reminder',
          trigger: previous.trigger,
          recurrence: previous.recurrence,
          enabled: previous.enabled,
          createdAt: previous.createdAt,
          modifiedAt: _instant(99),
        ),
      );
      final definitionSnapshots = await definitionChanges;
      expect(definitionSnapshots.first, hasLength(4));
      final changedDefinition = definitionSnapshots.last.singleWhere(
        (definition) => definition.id == previous.id,
      );
      expect(changedDefinition.title, 'Updated synthetic reminder');
      expect(changedDefinition.createdAt, previous.createdAt);

      final first = ReminderOccurrence(
        id: _id(20),
        reminderId: _id(11),
        recurrenceDate: _date,
        stageId: 'habit',
        notificationId: 55,
      );
      await reminders.appendOccurrence(first);
      final rescheduled = ReminderOccurrence(
        id: first.id,
        reminderId: first.reminderId,
        recurrenceDate: first.recurrenceDate,
        stageId: first.stageId,
        decision: _decision(),
        notificationId: first.notificationId,
        deliveryState: ReminderDeliveryState.scheduled,
      );
      await reminders.updateOccurrence(rescheduled);
      final stored = await reminders.findOccurrence(first.id);
      expect(stored?.logicalIdentity, first.logicalIdentity);
      expect(stored?.notificationId, 55);
      expect(stored?.decision?.selectedTime, LocalTime(14, 30));
      expect(
        (await reminders
                .watchOccurrences(
                  ReminderOccurrenceQuery(
                    dateRange: RepositoryDateRange(_date, _date),
                    reminderId: _id(11),
                  ),
                )
                .first)
            .map((item) => item.id),
        [first.id],
      );
      await expectLater(
        reminders.appendOccurrence(first),
        throwsA(isA<RepositoryFailure>()),
      );
      await expectLater(
        reminders.updateOccurrence(
          ReminderOccurrence(
            id: first.id,
            reminderId: _id(11),
            recurrenceDate: _date,
            stageId: 'habit',
            notificationId: 56,
            deliveryState: ReminderDeliveryState.scheduled,
          ),
        ),
        throwsA(isA<RepositoryFailure>()),
      );

      final root = ReminderOutcomeRevision(
        id: _id(21),
        occurrenceId: first.id,
        outcome: ReminderOutcome.unknown,
        recordedAt: _instant(21),
      );
      await reminders.appendOutcomeRevision(root);
      final correction = ReminderOutcomeRevision(
        id: _id(22),
        occurrenceId: first.id,
        outcome: ReminderOutcome.followedThrough,
        recordedAt: _instant(22),
        correctsRevisionId: root.id,
      );
      await reminders.appendOutcomeRevision(correction);
      final history = await reminders.findOutcomeHistory(first.id);
      expect(history?.revisions.map((revision) => revision.id), [
        root.id,
        correction.id,
      ]);
      expect(history?.effectiveOutcome, ReminderOutcome.followedThrough);
      await expectLater(
        reminders.appendOutcomeRevision(
          ReminderOutcomeRevision(
            id: _id(23),
            occurrenceId: first.id,
            outcome: ReminderOutcome.dismissed,
            recordedAt: _instant(23),
            correctsRevisionId: root.id,
          ),
        ),
        throwsA(isA<RepositoryFailure>()),
      );
    },
  );

  test('reminder complete-and-log is atomic and idempotent', () async {
    final definition = _reminder(
      30,
      HabitReminderTrigger(minimumIntervalDays: 1, maximumIntervalDays: 3),
    );
    await reminders.saveDefinition(definition);
    final occurrence = ReminderOccurrence(
      id: _id(31),
      reminderId: definition.id,
      recurrenceDate: _date,
      stageId: 'main',
      deliveryState: ReminderDeliveryState.delivered,
    );
    await reminders.appendOccurrence(occurrence);
    final command = CompleteReminderAndLogCommand(
      idempotencyKey: _id(32),
      occurrenceId: occurrence.id,
      completedAt: _instant(32),
      action: _action(33, reminderId: occurrence.id),
      outcomeRevision: ReminderOutcomeRevision(
        id: _id(34),
        occurrenceId: occurrence.id,
        outcome: ReminderOutcome.followedThrough,
        recordedAt: _instant(32),
      ),
    );
    await database.customStatement('''
      CREATE TRIGGER synthetic_reject_reminder_outcome
      BEFORE INSERT ON reminder_outcome_revisions
      BEGIN SELECT RAISE(ABORT, 'synthetic rollback check'); END
    ''');
    await expectLater(
      reminders.completeAndLog(command),
      throwsA(isA<RepositoryFailure>()),
    );
    expect(
      await actions.findEffectiveForAnyVersionId(command.action.id),
      isNull,
    );
    expect(await reminders.findOutcomeHistory(occurrence.id), isNull);
    await database.customStatement(
      'DROP TRIGGER synthetic_reject_reminder_outcome',
    );
    expect(
      await reminders.completeAndLog(command),
      CompleteAndLogResult.applied,
    );
    expect(
      await reminders.completeAndLog(command),
      CompleteAndLogResult.alreadyApplied,
    );
    expect(
      (await actions.queryEffective(
        RecordedActionQuery(dateRange: RepositoryDateRange(_date, _date)),
      )).where((item) => item.id == command.action.id),
      hasLength(1),
    );
    expect(
      (await reminders.findOutcomeHistory(occurrence.id))?.effectiveOutcome,
      ReminderOutcome.followedThrough,
    );
  });

  test('encrypted occurrence reconciliation is atomic, idempotent and consent gated', () async {
    final definition = ReminderDefinition(
      id: _id(40),
      title: 'Synthetic cycle preparation',
      trigger: ContextReminderTrigger(
        conditions: const [
          ContextCondition(
            kind: ContextConditionKind.carePreparation,
            requiresCycleConsent: true,
          ),
        ],
      ),
      recurrence: ReminderRecurrenceRule.once(date: _date),
      createdAt: _instant(40),
      modifiedAt: _instant(40),
    );
    await reminders.saveDefinition(definition);

    final withheld = await reminders.reconcileOccurrenceWindow(
      startInclusive: _date,
      endInclusive: _date,
      cycleConsentGranted: false,
    );
    expect(withheld.created, isEmpty);
    expect(withheld.cancelled, isEmpty);

    final granted = await reminders.reconcileOccurrenceWindow(
      startInclusive: _date,
      endInclusive: _date,
      cycleConsentGranted: true,
    );
    expect(granted.created, hasLength(1));
    expect(granted.created.single.deliveryState, ReminderDeliveryState.pending);
    final repeated = await reminders.reconcileOccurrenceWindow(
      startInclusive: _date,
      endInclusive: _date,
      cycleConsentGranted: true,
    );
    expect(repeated.created, isEmpty);

    final withdrawn = await reminders.reconcileOccurrenceWindow(
      startInclusive: _date,
      endInclusive: _date,
      cycleConsentGranted: false,
    );
    expect(withdrawn.cancelled, hasLength(1));
    expect(
      withdrawn.cancelled.single.deliveryState,
      ReminderDeliveryState.cancelled,
    );
    expect(
      (await reminders.findOccurrence(granted.created.single.id))
          ?.deliveryState,
      ReminderDeliveryState.cancelled,
    );
  });

  test('plans persist dependency graph and preserve completed steps', () async {
    final occasion = _occasion(40);
    await planning.saveOccasion(occasion);
    final planId = _id(41);
    await actions.append(_action(43, planStepId: _id(42)));
    final first = PlanStep(
      id: _id(42),
      planId: planId,
      title: 'Prepare',
      isRequired: true,
      sequence: 1,
      status: PlanStepStatus.completed,
      recordedActionId: _id(43),
    );
    final second = PlanStep(
      id: _id(44),
      planId: planId,
      title: 'Make time',
      isRequired: true,
      sequence: 2,
    );
    final plan = MomentPlan(
      id: planId,
      title: 'Synthetic anniversary',
      scheduleAnchor: PlanScheduleAnchor.occasion(occasion.id),
      planType: PlanType.special,
      specialPlanCategory: SpecialPlanCategory.anniversary,
      createdAt: _instant(41),
      modifiedAt: _instant(41),
      status: MomentPlanStatus.approved,
      approvedAt: _instant(41),
    );
    await planning.savePlanAggregate(
      plan: plan,
      steps: [first, second],
      dependencies: [
        PlanStepDependency(
          planId: planId,
          prerequisiteStepId: first.id,
          dependentStepId: second.id,
        ),
      ],
    );
    final watchedPlans = await planning.watchPlans(MomentPlanQuery()).first;
    expect(watchedPlans.map((stored) => stored.id), [plan.id]);
    expect(watchedPlans.single.title, plan.title);
    expect(watchedPlans.single.specialPlanCategory, plan.specialPlanCategory);
    expect(watchedPlans.single.planType, PlanType.special);
    expect((await planning.watchSteps(planId).first).map((s) => s.id), [
      first.id,
      second.id,
    ]);
    final dependencies = await planning.dependenciesForPlan(planId);
    expect(dependencies, hasLength(1));
    expect(dependencies.single.prerequisiteStepId, first.id);
    expect(dependencies.single.dependentStepId, second.id);

    final reviewed = plan.reviseMaterially(
      title: 'Reviewed anniversary',
      modifiedAt: _instant(46),
    );
    await planning.savePlanAggregate(
      plan: reviewed,
      steps: [first, second],
      dependencies: [
        PlanStepDependency(
          planId: planId,
          prerequisiteStepId: first.id,
          dependentStepId: second.id,
        ),
      ],
    );
    final steps = await planning.watchSteps(planId).first;
    expect(steps, hasLength(2));
    expect(steps.first.id, first.id);
    expect(steps.first.status, PlanStepStatus.completed);
    expect(steps.first.recordedActionId, first.recordedActionId);
    expect(steps.first.scheduleRevisionCount, 0);
    expect(steps.last.scheduleRevisionCount, 0);
    expect(await planning.dependenciesForPlan(planId), hasLength(1));
    expect(
      (await planning.findPlan(planId))?.status,
      MomentPlanStatus.reviewRequired,
    );
    await expectLater(
      planning.deleteOccasion(occasion.id),
      throwsA(isA<RepositoryFailure>()),
    );

    await database.customStatement('''
      CREATE TRIGGER test_plan_delete_rollback
      AFTER DELETE ON moment_plans
      BEGIN SELECT RAISE(ABORT, 'test_plan_delete_rollback'); END
    ''');
    await expectLater(
      planning.deletePlanAggregate(planId),
      throwsA(isA<RepositoryFailure>()),
    );
    expect(await planning.findPlan(planId), isNotNull);
    expect(await planning.watchSteps(planId).first, hasLength(2));
    await database.customStatement('DROP TRIGGER test_plan_delete_rollback');

    await planning.deletePlanAggregate(planId);
    expect(await planning.findPlan(planId), isNull);
    expect(await planning.watchSteps(planId).first, isEmpty);
    final preservedActions = await actions
        .watchEffective(
          RecordedActionQuery(dateRange: RepositoryDateRange(_date, _date)),
        )
        .first;
    final preservedAction = preservedActions.singleWhere(
      (item) => item.id == _id(43),
    );
    // Recorded-action linkage is historical and intentionally has no FK to
    // plan steps, so aggregate deletion preserves the original reference.
    expect(preservedAction.planStepId, _id(42));
    final remainingRevisions = await database
        .customSelect(
          'SELECT COUNT(*) AS value FROM plan_step_schedule_revisions WHERE plan_id = ?',
          variables: [Variable.withString(planId.value)],
        )
        .getSingle();
    expect(remainingRevisions.read<int>('value'), 0);
  });

  test(
    'encrypted task mutations round-trip metadata, dependencies and ordering',
    () async {
      final planId = _id(1200);
      final plan = MomentPlan(
        id: planId,
        title: 'Synthetic encrypted task acceptance',
        planType: PlanType.special,
        specialPlanCategory: SpecialPlanCategory.other,
        scheduleAnchor: PlanScheduleAnchor.standalone(),
        status: MomentPlanStatus.draft,
        createdAt: _instant(1200),
        modifiedAt: _instant(1200),
      );
      await planning.savePlanAggregate(
        plan: plan,
        steps: const [],
        dependencies: const [],
      );

      PlanStep newTask(int id, String title, {bool required = false}) =>
          PlanStep(
            id: _id(id),
            planId: planId,
            title: title,
            isRequired: required,
            notes: 'Synthetic note $id',
            priority: PlanStepPriority.normal,
            createdAt: _instant(id),
            updatedAt: _instant(id),
          );

      final first = await planning.createPlanStep(
        newTask(1201, 'Prepare a detail', required: true),
      );
      final second = await planning.createPlanStep(
        newTask(1202, 'Set aside time'),
      );
      final third = await planning.createPlanStep(
        newTask(1203, 'Choose a place'),
      );
      final eligibleDelete = await planning.createPlanStep(
        newTask(1204, 'Optional disposable task'),
      );
      final legacyTask = await planning.createPlanStep(
        newTask(1205, 'Legacy task payload'),
      );
      expect(
        [
          first.sequence,
          second.sequence,
          third.sequence,
          eligibleDelete.sequence,
          legacyTask.sequence,
        ],
        [0, 1, 2, 3, 4],
      );

      final edited = first.edit(
        title: 'Prepare a personal detail',
        notes: 'Updated synthetic note',
        isRequired: true,
        at: _instant(1210),
        priority: PlanStepPriority.high,
        deadline: LocalDate(2026, 12, 12),
      );
      final storedEdit = await planning.updatePlanStep(edited);
      expect(storedEdit.id, first.id);
      expect(storedEdit.createdAt, first.createdAt);
      expect(storedEdit.updatedAt, _instant(1210));
      expect(storedEdit.notes, 'Updated synthetic note');
      expect(storedEdit.priority, PlanStepPriority.high);
      expect(storedEdit.deadline, LocalDate(2026, 12, 12));

      final linkedSecond = await planning.savePlanStepAndDependencies(
        step: second,
        prerequisiteStepIds: [first.id],
      );
      expect(linkedSecond.id, second.id);
      expect(await planning.dependenciesForPlan(planId), [
        PlanStepDependency(
          planId: planId,
          prerequisiteStepId: first.id,
          dependentStepId: second.id,
        ),
      ]);

      // Replacing a prerequisite changes only this task's edge set.
      await planning.savePlanStepAndDependencies(
        step: linkedSecond,
        prerequisiteStepIds: [third.id],
      );
      expect(await planning.dependenciesForPlan(planId), [
        PlanStepDependency(
          planId: planId,
          prerequisiteStepId: third.id,
          dependentStepId: second.id,
        ),
      ]);

      // A graph cycle is rejected atomically; the previous edge remains.
      await expectLater(
        planning.savePlanStepAndDependencies(
          step: third,
          prerequisiteStepIds: [second.id],
        ),
        throwsA(isA<RepositoryFailure>()),
      );
      expect(await planning.dependenciesForPlan(planId), [
        PlanStepDependency(
          planId: planId,
          prerequisiteStepId: third.id,
          dependentStepId: second.id,
        ),
      ]);
      await expectLater(
        planning.completePlanStep(
          planId: planId,
          stepId: second.id,
          at: _instant(1211),
        ),
        throwsA(isA<RepositoryFailure>()),
      );

      // A storage failure after replacing dependency rows rolls back both the
      // task payload and the previous graph.
      await database.customStatement('''
        CREATE TRIGGER synthetic_reject_dependency_insert
        BEFORE INSERT ON plan_step_dependencies
        BEGIN SELECT RAISE(ABORT, 'synthetic dependency rollback'); END
      ''');
      await expectLater(
        planning.savePlanStepAndDependencies(
          step: second.edit(
            title: 'Must roll back',
            notes: 'Must remain old',
            isRequired: false,
            at: _instant(1212),
            priority: PlanStepPriority.low,
          ),
          prerequisiteStepIds: [first.id],
        ),
        throwsA(isA<RepositoryFailure>()),
      );
      await database.customStatement(
        'DROP TRIGGER synthetic_reject_dependency_insert',
      );
      final afterRollback = (await planning.watchSteps(planId).first)
          .singleWhere((step) => step.id == second.id);
      expect(afterRollback.title, 'Set aside time');
      expect(afterRollback.notes, 'Synthetic note 1202');
      expect(await planning.dependenciesForPlan(planId), [
        PlanStepDependency(
          planId: planId,
          prerequisiteStepId: third.id,
          dependentStepId: second.id,
        ),
      ]);

      // A date can be removed without changing priority or identity.
      final withoutDeadline = storedEdit.edit(
        title: storedEdit.title,
        notes: storedEdit.notes,
        isRequired: storedEdit.isRequired,
        at: _instant(1213),
        priority: storedEdit.priority,
        clearDeadline: true,
      );
      final storedWithoutDeadline = await planning.updatePlanStep(
        withoutDeadline,
      );
      expect(storedWithoutDeadline.deadline, isNull);
      expect(storedWithoutDeadline.priority, PlanStepPriority.high);
      expect(storedWithoutDeadline.id, first.id);

      // Reordering changes only presentation sequence and survives reopen.
      await planning.reorderPlanSteps(
        planId: planId,
        orderedStepIds: [
          third.id,
          second.id,
          first.id,
          eligibleDelete.id,
          legacyTask.id,
        ],
      );
      expect((await planning.watchSteps(planId).first).map((s) => s.id), [
        third.id,
        second.id,
        first.id,
        eligibleDelete.id,
        legacyTask.id,
      ]);

      // Deletion refuses tasks with relationships, but an unrelated open
      // task is deleted successfully.
      await expectLater(
        planning.deletePlanStep(planId: planId, stepId: third.id),
        throwsA(isA<RepositoryFailure>()),
      );
      await planning.deletePlanStep(planId: planId, stepId: eligibleDelete.id);
      expect(
        (await planning.watchSteps(planId).first).map((s) => s.id),
        isNot(contains(eligibleDelete.id)),
      );
      // Remove the edge before deleting its remaining endpoint.
      await planning.savePlanStepAndDependencies(
        step: afterRollback,
        prerequisiteStepIds: const [],
      );
      expect(await planning.dependenciesForPlan(planId), isEmpty);
      await planning.deletePlanStep(planId: planId, stepId: third.id);

      // Protected completion history survives reopening and cannot then be
      // deleted. The independent action reference remains in its repository.
      final protectedHistoryId = _id(1206);
      final actionId = _id(1214);
      await actions.append(_action(1214, planStepId: protectedHistoryId));
      final protectedHistory = PlanStep(
        id: protectedHistoryId,
        planId: planId,
        title: 'Task with protected history',
        isRequired: false,
        sequence: 5,
        status: PlanStepStatus.completed,
        recordedActionId: actionId,
        createdAt: _instant(1206),
        updatedAt: _instant(1215),
      );
      final stepsBeforeProtectedInsert = await planning
          .watchSteps(planId)
          .first;
      await planning.savePlanAggregate(
        plan: plan,
        steps: [...stepsBeforeProtectedInsert, protectedHistory],
        dependencies: const [],
      );
      await expectLater(
        planning.deletePlanStep(planId: planId, stepId: protectedHistory.id),
        throwsA(isA<RepositoryFailure>()),
      );
      await planning.reopenPlanStep(
        planId: planId,
        stepId: protectedHistory.id,
        at: _instant(1216),
      );
      await expectLater(
        planning.deletePlanStep(planId: planId, stepId: protectedHistory.id),
        throwsA(isA<RepositoryFailure>()),
      );
      expect(await actions.findEffectiveForAnyVersionId(actionId), isNotNull);

      // A legacy v1 task payload has no metadata or organization fields and
      // remains readable with canonical defaults after encrypted reopen.
      final legacyId = legacyTask.id;
      final legacyJson = Map<String, Object?>.of(legacyTask.toCanonicalJson())
        ..['schemaVersion'] = 1
        ..remove('notes')
        ..remove('priority')
        ..remove('deadline')
        ..remove('createdAtMicros')
        ..remove('updatedAtMicros')
        ..remove('hasCompletionHistory');
      await database.customStatement(
        'UPDATE plan_steps SET payload_json = ? WHERE id = ?',
        [jsonEncode(legacyJson), legacyId.value],
      );
      expect(
        (await planning.watchSteps(planId).first)
            .singleWhere((step) => step.id == legacyId)
            .priority,
        PlanStepPriority.normal,
      );

      final originalPathPlanId = plan.id;
      await coordinator.close();
      coordinator = DatabaseLifecycleCoordinator(
        persistenceEnabled: true,
        keyVault: vault,
        opener: SqlCipherDatabaseOpener(),
      );
      final reopened = await coordinator.openExisting();
      expect(reopened.phase, DatabaseLifecyclePhase.ready);
      database = reopened.database! as TogetherFoundationDatabase;
      guard = RepositoryAccessGuard(
        persistenceEnabled: () => true,
        lifecyclePhase: () => DatabaseLifecyclePhase.ready,
      );
      actions = DriftRecordedActionRepository(database, guard);
      planning = DriftPlanningRepository(database, guard, actions);

      expect((await planning.findPlan(originalPathPlanId))?.title, plan.title);
      final persisted = await planning.watchSteps(planId).first;
      expect(
        persisted.map((step) => step.id),
        containsAll([first.id, second.id, protectedHistory.id, legacyId]),
      );
      final legacyStored = persisted.singleWhere((step) => step.id == legacyId);
      expect(legacyStored.notes, isNull);
      expect(legacyStored.priority, PlanStepPriority.normal);
      expect(legacyStored.createdAt, isNull);
      expect(legacyStored.updatedAt, isNull);
      final firstStored = persisted.singleWhere((step) => step.id == first.id);
      expect(firstStored.title, 'Prepare a personal detail');
      expect(firstStored.notes, 'Updated synthetic note');
      expect(firstStored.priority, PlanStepPriority.high);
      expect(firstStored.deadline, isNull);
      final secondStored = persisted.singleWhere(
        (step) => step.id == second.id,
      );
      expect(secondStored.notes, 'Synthetic note 1202');
      expect(secondStored.status, PlanStepStatus.pending);
      final protectedStored = persisted.singleWhere(
        (step) => step.id == protectedHistory.id,
      );
      expect(protectedStored.status, PlanStepStatus.pending);
      expect(protectedStored.hasCompletionHistory, isTrue);
      expect(protectedStored.recordedActionId, actionId);
      expect(await actions.findEffectiveForAnyVersionId(actionId), isNotNull);
    },
  );

  test('empty Simple and Special plans complete only after explicit lifecycle transitions', () async {
    for (final entry in [
      (id: 47, type: PlanType.simple),
      (id: 48, type: PlanType.special),
    ]) {
      final plan = MomentPlan(
        id: _id(entry.id),
        title: 'Synthetic empty ${entry.type.name} plan',
        planType: entry.type,
        specialPlanCategory: entry.type == PlanType.special
            ? SpecialPlanCategory.other
            : null,
        scheduleAnchor: PlanScheduleAnchor.standalone(),
        status: MomentPlanStatus.draft,
        createdAt: _instant(entry.id),
        modifiedAt: _instant(entry.id),
      );
      await planning.savePlanAggregate(
        plan: plan,
        steps: const [],
        dependencies: const [],
      );

      final storedPlan = await planning.findPlan(plan.id);
      expect(storedPlan?.id, plan.id);
      expect(storedPlan?.planType, entry.type);
      expect(await planning.watchSteps(plan.id).first, isEmpty);
      expect(
        (await planning.findPlan(plan.id))?.status,
        MomentPlanStatus.draft,
      );
      final planned = plan.plan(at: _instant(entry.id + 1));
      await planning.savePlanAggregate(
        plan: planned,
        steps: const [],
        dependencies: const [],
      );
      final active = planned.activate(at: _instant(entry.id + 2));
      await planning.savePlanAggregate(
        plan: active,
        steps: const [],
        dependencies: const [],
      );
      expect(
        (await planning.findPlan(plan.id))?.status,
        MomentPlanStatus.active,
      );
      final completed = active.complete(
        at: _instant(entry.id + 3),
        stepGraph: PlanDependencyGraph(plan.id, const [], steps: const []),
      );
      await planning.savePlanAggregate(
        plan: completed,
        steps: const [],
        dependencies: const [],
      );
      expect(
        (await planning.findPlan(plan.id))?.status,
        MomentPlanStatus.completed,
      );
    }

    final invalidPlan = MomentPlan(
      id: _id(49),
      title: 'Invalid empty plan',
      planType: PlanType.simple,
      scheduleAnchor: PlanScheduleAnchor.standalone(),
      createdAt: _instant(49),
      modifiedAt: _instant(49),
    );
    await expectLater(
      planning.savePlanAggregate(
        plan: invalidPlan,
        steps: const [],
        dependencies: [
          PlanStepDependency(
            planId: invalidPlan.id,
            prerequisiteStepId: _id(50),
            dependentStepId: _id(51),
          ),
        ],
      ),
      throwsA(isA<RepositoryFailure>()),
    );
    expect(await planning.findPlan(invalidPlan.id), isNull);

    final missingCategory = MomentPlan(
      id: _id(56),
      title: 'New Special Plan without a category',
      planType: PlanType.special,
      scheduleAnchor: PlanScheduleAnchor.standalone(),
      createdAt: _instant(56),
      modifiedAt: _instant(56),
      allowLegacyUnclassifiedSpecialPlan: true,
    );
    await expectLater(
      planning.savePlanAggregate(
        plan: missingCategory,
        steps: const [],
        dependencies: const [],
      ),
      throwsA(
        isA<RepositoryFailure>().having(
          (failure) => failure.code,
          'code',
          RepositoryFailureCode.constraintViolation,
        ),
      ),
    );
    expect(await planning.findPlan(missingCategory.id), isNull);

    final emptyCompletedPlan = MomentPlan(
      id: _id(57),
      title: 'Cannot complete without checklist evidence',
      planType: PlanType.special,
      specialPlanCategory: SpecialPlanCategory.other,
      scheduleAnchor: PlanScheduleAnchor.standalone(),
      createdAt: _instant(57),
      modifiedAt: _instant(58),
      status: MomentPlanStatus.completed,
      completedAt: _instant(58),
    );
    await expectLater(
      planning.savePlanAggregate(
        plan: emptyCompletedPlan,
        steps: const [],
        dependencies: const [],
      ),
      throwsA(isA<RepositoryFailure>()),
    );
    expect(await planning.findPlan(emptyCompletedPlan.id), isNull);
  });

  test('plan completion and recorded action commit atomically once', () async {
    final planId = _id(50);
    final step = PlanStep(
      id: _id(51),
      planId: planId,
      title: 'Do it',
      isRequired: true,
    );
    final plan = MomentPlan(
      id: planId,
      title: 'Synthetic plan',
      planType: PlanType.simple,
      scheduleAnchor: PlanScheduleAnchor.standalone(date: _date),
      createdAt: _instant(50),
      modifiedAt: _instant(50),
      status: MomentPlanStatus.active,
    );
    await planning.savePlanAggregate(
      plan: plan,
      steps: [step],
      dependencies: [],
    );
    final command = CompleteAndLogCommand(
      idempotencyKey: _id(52),
      planId: planId,
      stepId: step.id,
      completedAt: _instant(53),
      action: _action(54, planStepId: step.id),
    );
    await database.customStatement('''
      CREATE TRIGGER synthetic_reject_plan_step_update
      BEFORE UPDATE OF payload_json ON plan_steps
      WHEN OLD.id = '${step.id.value}'
      BEGIN SELECT RAISE(ABORT, 'synthetic rollback check'); END
    ''');
    await expectLater(
      planning.completeAndLog(command),
      throwsA(isA<RepositoryFailure>()),
    );
    expect(
      await actions.findEffectiveForAnyVersionId(command.action.id),
      isNull,
    );
    expect(
      (await planning.watchSteps(planId).first).single.status,
      PlanStepStatus.pending,
    );
    await database.customStatement(
      'DROP TRIGGER synthetic_reject_plan_step_update',
    );
    expect(
      await planning.completeAndLog(command),
      CompleteAndLogResult.applied,
    );
    expect(
      await planning.completeAndLog(command),
      CompleteAndLogResult.alreadyApplied,
    );
    expect(
      (await planning.watchSteps(planId).first).single.status,
      PlanStepStatus.completed,
    );
    expect(
      (await actions.queryEffective(
        RecordedActionQuery(dateRange: RepositoryDateRange(_date, _date)),
      )).where((item) => item.id == command.action.id),
      hasLength(1),
    );
  });

  test(
    'availability preserves overnight, expiry and partner uncertainty inputs',
    () async {
      final rule = AvailabilityRule(
        id: _id(60),
        subject: AvailabilitySubject.partner,
        provenance: AvailabilityProvenance.partnerSharedManually,
        weekdays: [DateTime.monday],
        startTime: LocalTime(22, 0),
        endTime: LocalTime(2, 0),
        timeZoneId: _zone,
        isAvailable: true,
        expiresOn: LocalDate(2026, 12, 31),
      );
      final exception = AvailabilityException(
        id: _id(61),
        subject: AvailabilitySubject.partner,
        provenance: AvailabilityProvenance.partnerSharedManually,
        date: LocalDate(2026, 12, 7),
        isAvailable: false,
        startTime: LocalTime(0, 0),
        endTime: LocalTime(1, 0),
        expiresOn: LocalDate(2026, 12, 7),
      );
      final commitment = KnownCommitment(
        id: _id(62),
        subject: AvailabilitySubject.user,
        provenance: AvailabilityProvenance.userEntered,
        date: _date,
        startTime: LocalTime(23, 0),
        endTime: LocalTime(1, 0),
        timeZoneId: _zone,
      );
      await availability.saveRule(rule);
      await availability.saveException(exception);
      await availability.saveCommitment(commitment);
      final snapshot = await availability.loadConfiguration();
      expect(
        snapshot.rules.single.appliesAt(
          LocalDate(2026, 12, 8),
          LocalTime(1, 0),
        ),
        isTrue,
      );
      expect(
        snapshot.exceptions.single.appliesAt(
          LocalDate(2026, 12, 7),
          LocalTime(0, 30),
        ),
        isTrue,
      );
      expect(
        snapshot.commitments.single.effectiveEndDate,
        LocalDate(2026, 12, 7),
      );
      expect(
        AvailabilityResolver.resolve(
          AvailabilityQuery(
            subject: AvailabilitySubject.partner,
            date: _date,
            time: LocalTime(14, 0),
            rules: snapshot.rules,
          ),
        ),
        AvailabilityState.uncertain,
      );
      expect(
        (await availability.watchConfiguration().first).rules.single.id,
        rule.id,
      );
      await availability.deleteException(exception.id);
      expect((await availability.loadConfiguration()).exceptions, isEmpty);
    },
  );

  test(
    'calendar source rename preserves identity; disappearance stays disabled',
    () async {
      final source = CalendarSourceConfiguration(
        id: _id(70),
        providerId: 'android-provider',
        accountScope: 'synthetic-account',
        providerCalendarId: 'calendar-7',
        displayName: 'Example',
        enabled: true,
      );
      await sources.save(source);
      await sources.save(source.rename('Renamed'));
      expect((await sources.watchAll().first).single.displayName, 'Renamed');
      expect(
        (await sources.findById(source.id))?.providerScopedIdentity,
        source.providerScopedIdentity,
      );
      final reference = CalendarEventOccurrenceReference(
        sourceId: source.id,
        providerId: source.providerId,
        accountScope: source.accountScope,
        calendarId: source.providerCalendarId,
        eventId: 'synthetic-event-71',
        occurrenceKey: '2026-12-06T09:00',
      );
      final occasion = Occasion(
        id: _id(71),
        title: 'Synthetic linked event',
        date: _date,
        origin: OccasionOrigin.externalCalendar,
        externalReference: reference,
      );
      await planning.saveOccasion(occasion);
      expect(
        (await planning.findOccasion(occasion.id))
            ?.externalReference
            ?.stableKey,
        reference.stableKey,
      );
      final missing = (await sources.findById(source.id))!.markMissing();
      await sources.save(missing);
      await expectLater(
        sources.save(source),
        throwsA(isA<RepositoryFailure>()),
      );
      final rediscovered = missing.rediscover(
        displayName: 'Returned',
        scopedIdentity: source.providerScopedIdentity,
      );
      await sources.save(rediscovered);
      expect((await sources.findById(source.id))?.enabled, isFalse);
      await sources.save(rediscovered.confirmRediscovered(enable: true));
      expect((await sources.findById(source.id))?.enabled, isTrue);
    },
  );

  test(
    'v3 database upgrade preserves existing activities and actions',
    () async {
      await _dropPlanMilestoneSchema(database);
      final definition = ActivityDefinition(
        id: _id(79),
        name: 'Synthetic definition for migration',
        categoryCode: ActivityGeneralCategory.communication.categoryCode,
        contextCodes: [ActivityContextCode.anyTime],
        createdAt: _instant(79),
        modifiedAt: _instant(79),
      );
      final activityRepository = DriftActivityRepository(database, guard);
      await activityRepository.save(definition);
      final action = _action(80);
      await actions.append(action);
      for (final table in [
        'plan_step_dependencies',
        'plan_step_schedule_revisions',
        'plan_steps',
        'moment_plans',
        'reminder_outcome_revisions',
        'reminder_occurrences',
        'reminder_definitions',
        'occasions',
        'calendar_sources',
        'completion_idempotency',
        'availability_rules',
        'availability_exceptions',
        'known_commitments',
        'personal_goals',
      ]) {
        await database.customStatement('DROP TABLE $table');
      }
      await database.customStatement('PRAGMA user_version = 3');
      await coordinator.close();
      coordinator = DatabaseLifecycleCoordinator(
        persistenceEnabled: true,
        keyVault: vault,
        opener: SqlCipherDatabaseOpener(),
      );
      final reopened = await coordinator.openExisting();
      expect(reopened.phase, DatabaseLifecyclePhase.ready);
      database = reopened.database! as TogetherFoundationDatabase;
      guard = RepositoryAccessGuard(
        persistenceEnabled: () => true,
        lifecyclePhase: () => DatabaseLifecyclePhase.ready,
      );
      actions = DriftRecordedActionRepository(database, guard);
      reminders = DriftReminderRepository(database, guard, actions);
      planning = DriftPlanningRepository(database, guard, actions);
      availability = DriftAvailabilityRepository(database, guard);
      sources = DriftCalendarSourceRepository(database, guard);
      final migratedActivityRepository = DriftActivityRepository(
        database,
        guard,
      );
      expect(
        (await migratedActivityRepository.findById(definition.id))?.name,
        definition.name,
      );
      expect(
        (await actions.queryEffective(
          RecordedActionQuery(dateRange: RepositoryDateRange(_date, _date)),
        )).single.id,
        action.id,
      );
      expect(
        (await database.customSelect('PRAGMA user_version').getSingle())
            .read<int>('user_version'),
        foundationSchemaVersion,
      );
      final names = await database
          .customSelect("SELECT name FROM sqlite_schema WHERE type='table'")
          .get();
      expect(
        names.map((row) => row.read<String>('name')),
        containsAll([
          'calendar_sources',
          'occasions',
          'moment_plans',
          'plan_steps',
          'reminder_definitions',
          'reminder_occurrences',
          'reminder_outcome_revisions',
          'availability_rules',
          'availability_exceptions',
          'known_commitments',
        ]),
      );
    },
  );

  test('new repository providers remain behind the closed production gate', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(databasePersistenceGateProvider), isFalse);
    void expectBlocked(void Function() read) {
      expect(() {
        Object? caught;
        try {
          read();
        } on Object catch (error) {
          caught = error;
        }
        expect(caught?.toString(), contains('persistenceDisabled'));
      }, returnsNormally);
    }

    expectBlocked(() => container.read(reminderRepositoryProvider));
    expectBlocked(() => container.read(planningRepositoryProvider));
    expectBlocked(() => container.read(availabilityRepositoryProvider));
    expectBlocked(() => container.read(calendarSourceRepositoryProvider));
  });

  test(
    'encrypted milestone-task associations persist and reject invalid links',
    () async {
      final plan = MomentPlan(
        id: _id(1800),
        title: 'Linked synthetic plan',
        planType: PlanType.special,
        specialPlanCategory: SpecialPlanCategory.celebration,
        scheduleAnchor: PlanScheduleAnchor.standalone(),
        createdAt: _instant(1800),
        modifiedAt: _instant(1800),
      );
      final step = PlanStep(
        id: _id(1801),
        planId: plan.id,
        title: 'Prepare a detail',
        sequence: 0,
        isRequired: true,
        createdAt: _instant(1801),
        updatedAt: _instant(1801),
      );
      final secondStep = PlanStep(
        id: _id(1804),
        planId: plan.id,
        title: 'Choose a thoughtful detail',
        sequence: 1,
        isRequired: false,
        createdAt: _instant(1804),
        updatedAt: _instant(1804),
      );
      final milestone = PlanMilestone(
        id: _id(1802),
        planId: plan.id,
        name: 'Ready to celebrate',
        targetDate: null,
        notes: null,
        status: PlanMilestoneStatus.upcoming,
        createdAt: _instant(1802),
        updatedAt: _instant(1802),
      );
      final secondMilestone = PlanMilestone(
        id: _id(1805),
        planId: plan.id,
        name: 'Prepare together',
        targetDate: null,
        notes: null,
        status: PlanMilestoneStatus.upcoming,
        createdAt: _instant(1805),
        updatedAt: _instant(1805),
      );
      await planning.savePlanAggregate(
        plan: plan,
        steps: [step, secondStep],
        dependencies: const [],
      );
      await planning.createPlanMilestone(milestone);
      await planning.createPlanMilestone(secondMilestone);
      await planning.replaceMilestoneTasks(
        planId: plan.id,
        milestoneId: milestone.id,
        stepIds: [step.id, secondStep.id],
      );
      await planning.replaceStepMilestones(
        planId: plan.id,
        stepId: step.id,
        milestoneIds: [milestone.id, secondMilestone.id],
      );
      final expectedLinks = [
        PlanMilestoneTaskAssociation(
          planId: plan.id,
          milestoneId: milestone.id,
          stepId: step.id,
        ),
        PlanMilestoneTaskAssociation(
          planId: plan.id,
          milestoneId: milestone.id,
          stepId: secondStep.id,
        ),
        PlanMilestoneTaskAssociation(
          planId: plan.id,
          milestoneId: secondMilestone.id,
          stepId: step.id,
        ),
      ];
      expect(
        await planning.watchPlanMilestoneTaskAssociations(plan.id).first,
        expectedLinks,
      );
      await expectLater(
        planning.replaceMilestoneTasks(
          planId: plan.id,
          milestoneId: milestone.id,
          stepIds: [_id(1803)],
        ),
        throwsA(isA<RepositoryFailure>()),
      );
      expect(
        await planning.watchPlanMilestoneTaskAssociations(plan.id).first,
        expectedLinks,
      );
      await expectLater(
        database.customStatement(
          'INSERT INTO plan_milestone_task_links(plan_id, milestone_id, step_id) VALUES (?, ?, ?)',
          [
            Variable<String>(plan.id.value),
            Variable<String>(milestone.id.value),
            Variable<String>(step.id.value),
          ],
        ),
        throwsA(anything),
      );
      final otherPlan = MomentPlan(
        id: _id(1806),
        title: 'Other synthetic plan',
        planType: PlanType.special,
        specialPlanCategory: SpecialPlanCategory.other,
        scheduleAnchor: PlanScheduleAnchor.standalone(),
        createdAt: _instant(1806),
        modifiedAt: _instant(1806),
      );
      final foreignStep = PlanStep(
        id: _id(1807),
        planId: otherPlan.id,
        title: 'Other plan task',
        isRequired: true,
        createdAt: _instant(1807),
        updatedAt: _instant(1807),
      );
      await planning.savePlanAggregate(
        plan: otherPlan,
        steps: [foreignStep],
        dependencies: const [],
      );
      await expectLater(
        database.customStatement(
          'INSERT INTO plan_milestone_task_links(plan_id, milestone_id, step_id) VALUES (?, ?, ?)',
          [
            Variable<String>(plan.id.value),
            Variable<String>(milestone.id.value),
            Variable<String>(foreignStep.id.value),
          ],
        ),
        throwsA(anything),
      );
      await coordinator.close();
      coordinator = DatabaseLifecycleCoordinator(
        persistenceEnabled: true,
        keyVault: vault,
        opener: SqlCipherDatabaseOpener(),
      );
      final reopened = await coordinator.openExisting();
      expect(reopened.phase, DatabaseLifecyclePhase.ready);
      database = reopened.database! as TogetherFoundationDatabase;
      guard = RepositoryAccessGuard(
        persistenceEnabled: () => true,
        lifecyclePhase: () => DatabaseLifecyclePhase.ready,
      );
      actions = DriftRecordedActionRepository(database, guard);
      planning = DriftPlanningRepository(database, guard, actions);
      expect(
        await planning.watchPlanMilestoneTaskAssociations(plan.id).first,
        expectedLinks,
      );
      await planning.completePlanStep(
        planId: plan.id,
        stepId: secondStep.id,
        at: _instant(1818),
      );
      await expectLater(
        planning.deletePlanStep(planId: plan.id, stepId: secondStep.id),
        throwsA(isA<RepositoryFailure>()),
      );
      expect(
        await planning.watchPlanMilestoneTaskAssociations(plan.id).first,
        expectedLinks,
      );
      await planning.deletePlanMilestone(
        planId: plan.id,
        milestoneId: milestone.id,
      );
      expect(await planning.watchSteps(plan.id).first, hasLength(2));
      expect(await planning.watchPlanMilestoneTaskAssociations(plan.id).first, [
        PlanMilestoneTaskAssociation(
          planId: plan.id,
          milestoneId: secondMilestone.id,
          stepId: step.id,
        ),
      ]);
      await planning.deletePlanStep(planId: plan.id, stepId: step.id);
      expect(
        await planning.watchPlanMilestoneTaskAssociations(plan.id).first,
        isEmpty,
      );
      expect(
        (await planning.watchPlanMilestones(plan.id).first).single.id,
        secondMilestone.id,
      );
    },
  );

  test(
    'v10 to v11 migration preserves planning data and creates empty links',
    () async {
      final plan = MomentPlan(
        id: _id(1810),
        title: 'Migration synthetic plan',
        planType: PlanType.special,
        specialPlanCategory: SpecialPlanCategory.anniversary,
        scheduleAnchor: PlanScheduleAnchor.standalone(),
        createdAt: _instant(1810),
        modifiedAt: _instant(1810),
      );
      final step = PlanStep(
        id: _id(1811),
        planId: plan.id,
        title: 'Migration synthetic task',
        isRequired: true,
        notes: 'Preserved task metadata',
        createdAt: _instant(1811),
        updatedAt: _instant(1811),
      );
      final milestone = PlanMilestone(
        id: _id(1812),
        planId: plan.id,
        name: 'Migration synthetic milestone',
        targetDate: null,
        notes: 'Preserved milestone',
        status: PlanMilestoneStatus.upcoming,
        createdAt: _instant(1812),
        updatedAt: _instant(1812),
      );
      await planning.savePlanAggregate(
        plan: plan,
        steps: [step],
        dependencies: const [],
      );
      await planning.createPlanMilestone(milestone);
      await planning.reachPlanMilestone(
        planId: plan.id,
        milestoneId: milestone.id,
        eventId: _id(1813),
        at: _instant(1814),
      );
      await planning.reopenPlanMilestone(
        planId: plan.id,
        milestoneId: milestone.id,
        eventId: _id(1815),
        at: _instant(1816),
      );
      await _dropPlanMilestoneTaskAssociationSchema(database);
      await _dropPlanBudgetSchema(database);
      await database.customStatement('PRAGMA user_version = 10');
      await coordinator.close();
      coordinator = DatabaseLifecycleCoordinator(
        persistenceEnabled: true,
        keyVault: vault,
        opener: SqlCipherDatabaseOpener(),
      );
      final reopened = await coordinator.openExisting();
      expect(reopened.phase, DatabaseLifecyclePhase.ready);
      database = reopened.database! as TogetherFoundationDatabase;
      guard = RepositoryAccessGuard(
        persistenceEnabled: () => true,
        lifecyclePhase: () => DatabaseLifecyclePhase.ready,
      );
      actions = DriftRecordedActionRepository(database, guard);
      planning = DriftPlanningRepository(database, guard, actions);
      expect(
        (await planning.watchPlans(MomentPlanQuery()).first).single.title,
        plan.title,
      );
      expect(
        (await planning.watchSteps(plan.id).first).single.notes,
        step.notes,
      );
      expect(
        (await planning.watchPlanMilestones(plan.id).first).single.name,
        milestone.name,
      );
      expect(
        await planning.watchPlanMilestoneEvents(milestone.id).first,
        hasLength(2),
      );
      expect(
        await planning.watchPlanMilestoneTaskAssociations(plan.id).first,
        isEmpty,
      );
    },
  );

  test('v10 to v12 migration failure rolls back all additive schema', () async {
    final plan = MomentPlan(
      id: _id(1820),
      title: 'Rollback synthetic plan',
      planType: PlanType.special,
      specialPlanCategory: SpecialPlanCategory.other,
      scheduleAnchor: PlanScheduleAnchor.standalone(),
      createdAt: _instant(1820),
      modifiedAt: _instant(1820),
    );
    final milestone = PlanMilestone(
      id: _id(1821),
      planId: plan.id,
      name: 'Rollback synthetic milestone',
      targetDate: null,
      notes: null,
      status: PlanMilestoneStatus.upcoming,
      createdAt: _instant(1821),
      updatedAt: _instant(1821),
    );
    await planning.savePlanAggregate(
      plan: plan,
      steps: const [],
      dependencies: const [],
    );
    await planning.createPlanMilestone(milestone);
    await _dropPlanMilestoneTaskAssociationSchema(database);
    await _dropPlanBudgetSchema(database);
    await database.customStatement('''
      CREATE TRIGGER plan_milestone_task_link_insert_guard
      BEFORE INSERT ON moment_plans BEGIN SELECT 1; END
    ''');
    await database.customStatement('PRAGMA user_version = 10');
    await expectLater(
      database.migration.onUpgrade(
        Migrator(database),
        10,
        foundationSchemaVersion,
      ),
      throwsA(anything),
    );
    expect(
      (await database.customSelect('PRAGMA user_version').getSingle())
          .read<int>('user_version'),
      10,
    );
    expect(
      await database
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'plan_milestone_task_links'",
          )
          .get(),
      isEmpty,
    );
    expect(
      (await planning.watchPlans(MomentPlanQuery()).first).single.title,
      plan.title,
    );
    expect(
      (await planning.watchPlanMilestones(plan.id).first).single.id,
      milestone.id,
    );
  });

  test(
    'v11 to v12 migration preserves planning and encrypted budget round trips',
    () async {
      final plan = MomentPlan(
        id: _id(1830),
        title: 'Budget migration synthetic plan',
        planType: PlanType.special,
        specialPlanCategory: SpecialPlanCategory.celebration,
        scheduleAnchor: PlanScheduleAnchor.standalone(),
        createdAt: _instant(1830),
        modifiedAt: _instant(1830),
      );
      final firstStep = PlanStep(
        id: _id(1831),
        planId: plan.id,
        title: 'Choose a venue',
        isRequired: true,
        sequence: 0,
        notes: 'Preserve this metadata',
        createdAt: _instant(1831),
        updatedAt: _instant(1831),
      );
      final secondStep = PlanStep(
        id: _id(1832),
        planId: plan.id,
        title: 'Confirm the details',
        isRequired: false,
        sequence: 1,
        createdAt: _instant(1832),
        updatedAt: _instant(1832),
      );
      final milestone = PlanMilestone(
        id: _id(1833),
        planId: plan.id,
        name: 'The venue is ready',
        targetDate: _date,
        notes: 'Existing milestone history stays intact',
        status: PlanMilestoneStatus.upcoming,
        createdAt: _instant(1833),
        updatedAt: _instant(1833),
      );
      final dependency = PlanStepDependency(
        planId: plan.id,
        prerequisiteStepId: firstStep.id,
        dependentStepId: secondStep.id,
      );
      await planning.savePlanAggregate(
        plan: plan,
        steps: [firstStep, secondStep],
        dependencies: [dependency],
      );
      await planning.createPlanMilestone(milestone);
      await planning.reachPlanMilestone(
        planId: plan.id,
        milestoneId: milestone.id,
        eventId: _id(1834),
        at: _instant(1834),
      );
      await planning.replaceMilestoneTasks(
        planId: plan.id,
        milestoneId: milestone.id,
        stepIds: [firstStep.id],
      );
      final originalPlanPayload = (await (database.select(
        database.momentPlans,
      )..where((row) => row.id.equals(plan.id.value))).getSingle()).payloadJson;
      final originalStepPayloads =
          (await (database.select(
                database.planSteps,
              )..where((row) => row.planId.equals(plan.id.value))).get())
              .map((row) => row.payloadJson)
              .toList();
      final originalMilestonePayload =
          (await (database.select(
                database.planMilestones,
              )..where((row) => row.id.equals(milestone.id.value))).getSingle())
              .payloadJson;
      final originalEvents = await planning
          .watchPlanMilestoneEvents(milestone.id)
          .first;
      final originalLinks = await planning
          .watchPlanMilestoneTaskAssociations(plan.id)
          .first;

      await _dropPlanBudgetSchema(database);
      await database.customStatement('PRAGMA user_version = 11');
      await database.customStatement('''
      CREATE TRIGGER plan_budget_insert_guard
      BEFORE INSERT ON moment_plans BEGIN SELECT 1; END
    ''');
      await expectLater(
        database.migration.onUpgrade(
          Migrator(database),
          11,
          foundationSchemaVersion,
        ),
        throwsA(anything),
      );
      expect(
        (await database.customSelect('PRAGMA user_version').getSingle())
            .read<int>('user_version'),
        11,
      );
      expect(
        await database
            .customSelect(
              "SELECT name FROM sqlite_master WHERE type = 'table' AND name IN ('plan_budgets', 'plan_expenses')",
            )
            .get(),
        isEmpty,
      );
      expect(
        (await (database.select(
              database.momentPlans,
            )..where((row) => row.id.equals(plan.id.value))).getSingle())
            .payloadJson,
        originalPlanPayload,
      );
      await database.customStatement('DROP TRIGGER plan_budget_insert_guard');
      await database.migration.onUpgrade(
        Migrator(database),
        11,
        foundationSchemaVersion,
      );
      expect(
        (await database.customSelect('PRAGMA user_version').getSingle())
            .read<int>('user_version'),
        13,
      );
      expect(await planning.watchPlanBudget(plan.id).first, isNull);
      expect(await planning.watchPlanExpenses(plan.id).first, isEmpty);
      expect(
        (await (database.select(
              database.momentPlans,
            )..where((row) => row.id.equals(plan.id.value))).getSingle())
            .payloadJson,
        originalPlanPayload,
      );
      expect(
        (await (database.select(
          database.planSteps,
        )..where((row) => row.planId.equals(plan.id.value))).get()).map(
          (row) => row.payloadJson,
        ),
        originalStepPayloads,
      );
      expect(
        (await (database.select(
              database.planMilestones,
            )..where((row) => row.id.equals(milestone.id.value))).getSingle())
            .payloadJson,
        originalMilestonePayload,
      );
      expect(
        (await planning.watchPlanMilestoneEvents(milestone.id).first)
            .map((event) => event.toCanonicalJson())
            .toList(),
        originalEvents.map((event) => event.toCanonicalJson()).toList(),
      );
      expect(
        await planning.watchPlanMilestoneTaskAssociations(plan.id).first,
        originalLinks,
      );
      expect(await planning.dependenciesForPlan(plan.id), [dependency]);

      final budget = PlanBudget(
        planId: plan.id,
        currencyCode: 'IRR',
        spendingLimitMinorUnits: 0,
        createdAt: _instant(1835),
        updatedAt: _instant(1835),
      );
      await planning.savePlanBudget(budget);
      final expense = PlanExpense(
        id: _id(1835),
        planId: plan.id,
        name: 'Flowers',
        category: PlanExpenseCategory.flowersAndDecorations,
        // Larger than IEEE-754's exact integer range to prove encrypted
        // persistence does not round canonical minor-unit values.
        estimatedAmountMinorUnits: 9007199254740991,
        actualAmountMinorUnits: 0,
        actualSpendingDate: _date,
        notes: 'Recorded zero is distinct from unknown',
        createdAt: _instant(1835),
        updatedAt: _instant(1835),
      );
      await planning.createPlanExpense(expense);
      await expectLater(
        planning.savePlanBudget(
          budget.edit(
            currencyCode: 'USD',
            spendingLimitMinorUnits: null,
            at: _instant(1836),
          ),
        ),
        throwsA(isA<RepositoryFailure>()),
      );
      expect(
        (await planning.watchPlanExpenses(plan.id).first)
            .map((item) => item.toCanonicalJson())
            .toList(),
        [expense.toCanonicalJson()],
      );
      await coordinator.close();
      coordinator = DatabaseLifecycleCoordinator(
        persistenceEnabled: true,
        keyVault: vault,
        opener: SqlCipherDatabaseOpener(),
      );
      final reopened = await coordinator.openExisting();
      expect(reopened.phase, DatabaseLifecyclePhase.ready);
      database = reopened.database! as TogetherFoundationDatabase;
      guard = RepositoryAccessGuard(
        persistenceEnabled: () => true,
        lifecyclePhase: () => DatabaseLifecyclePhase.ready,
      );
      actions = DriftRecordedActionRepository(database, guard);
      planning = DriftPlanningRepository(database, guard, actions);
      expect(
        (await planning.watchPlanBudget(plan.id).first)?.toCanonicalJson(),
        budget.toCanonicalJson(),
      );
      expect(
        (await planning.watchPlanExpenses(plan.id).first)
            .map((item) => item.toCanonicalJson())
            .toList(),
        [expense.toCanonicalJson()],
      );
      await database.customStatement('''
        CREATE TRIGGER reject_plan_expense_delete
        BEFORE DELETE ON plan_expenses
        BEGIN SELECT RAISE(ABORT, 'injected_expense_delete_failure'); END
      ''');
      await expectLater(
        planning.deletePlanAggregate(plan.id),
        throwsA(anything),
      );
      expect(await planning.findPlan(plan.id), isNotNull);
      expect(await planning.watchPlanBudget(plan.id).first, isNotNull);
      expect(
        (await planning.watchPlanExpenses(plan.id).first)
            .map((item) => item.toCanonicalJson())
            .toList(),
        [expense.toCanonicalJson()],
      );
      await database.customStatement('DROP TRIGGER reject_plan_expense_delete');
      await planning.deletePlanAggregate(plan.id);
      expect(await planning.watchPlanBudget(plan.id).first, isNull);
      expect(await planning.watchPlanExpenses(plan.id).first, isEmpty);
    },
  );
}

final _date = LocalDate(2026, 12, 6);
final _zone = TimeZoneId.parse('Asia/Tehran');

UuidV4 _id(int value) => UuidV4.parse(
  '00000000-0000-4000-8000-${value.toString().padLeft(12, '0')}',
);

Future<void> _dropPlanMilestoneSchema(
  TogetherFoundationDatabase database,
) async {
  await _dropPlanBudgetSchema(database);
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
  ]) {
    await database.customStatement('DROP TRIGGER IF EXISTS $trigger');
  }
  await database.customStatement(
    'DROP TABLE IF EXISTS plan_milestone_task_links',
  );
  await database.customStatement('DROP TABLE IF EXISTS plan_milestone_events');
  await database.customStatement('DROP TABLE IF EXISTS plan_milestones');
}

Future<void> _dropPlanMilestoneTaskAssociationSchema(
  TogetherFoundationDatabase database,
) async {
  for (final trigger in [
    'plan_milestone_task_link_insert_guard',
    'plan_milestone_task_link_update_guard',
  ]) {
    await database.customStatement('DROP TRIGGER IF EXISTS $trigger');
  }
  await database.customStatement(
    'DROP TABLE IF EXISTS plan_milestone_task_links',
  );
}

Future<void> _dropPlanBudgetSchema(TogetherFoundationDatabase database) async {
  for (final trigger in [
    'plan_budget_insert_guard',
    'plan_budget_update_guard',
    'plan_expense_insert_guard',
    'plan_expense_update_guard',
    'moment_plan_budget_type_guard',
  ]) {
    await database.customStatement('DROP TRIGGER IF EXISTS $trigger');
  }
  await database.customStatement('DROP TABLE IF EXISTS plan_expenses');
  await database.customStatement('DROP TABLE IF EXISTS plan_budgets');
}

UtcInstant _instant(int value) =>
    UtcInstant.fromMicrosecondsSinceEpoch(value * 1000);

Occasion _occasion(int value) =>
    Occasion(id: _id(value), title: 'Synthetic occasion $value', date: _date);

ReminderDefinition _reminder(int value, ReminderTrigger trigger) =>
    ReminderDefinition(
      id: _id(value),
      title: 'Synthetic reminder $value',
      trigger: trigger,
      recurrence: ReminderRecurrenceRule.once(date: _date),
      createdAt: _instant(value),
      modifiedAt: _instant(value),
    );

ReminderSchedulingDecision _decision() => ReminderSchedulingDecision(
  selectedDate: _date,
  selectedTime: LocalTime(14, 30),
  timeZoneId: _zone,
  decidedAt: _instant(1),
  inputFingerprint: 'synthetic-v1',
);

RecordedAction _action(int value, {UuidV4? planStepId, UuidV4? reminderId}) {
  final snapshot = ActivitySnapshot(
    activityName: 'Synthetic action $value',
    categoryCode: ActivityCategoryCode('insights.communication'),
    contextCodes: [ActivityContextCode.anyTime],
    estimatedDurationMinutes: null,
    requiresPreparation: false,
  );
  return RecordedAction(
    id: _id(value),
    occurredAt: _instant(value),
    originalLocalDate: _date,
    timeZoneId: _zone,
    snapshot: snapshot,
    categoryCode: snapshot.categoryCode,
    origin: reminderId == null
        ? RecordedActionOrigin.planned
        : RecordedActionOrigin.reminder,
    planStepId: planStepId,
    reminderOccurrenceId: reminderId,
  );
}
