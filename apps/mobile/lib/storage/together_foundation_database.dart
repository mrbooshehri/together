import 'package:drift/drift.dart';

import 'activity_action_tables.dart';
import 'care_idea_tables.dart';
import 'database_lifecycle.dart';
import 'scheduling_planning_tables.dart';
import 'personal_goal_tables.dart';
import 'message_treasury_tables.dart';

part 'together_foundation_database.g.dart';

/// Existing version-1 foundation databases migrate transactionally to the
/// first feature schema. New personal-data storage remains gate-controlled.
const foundationSchemaVersion = 15;

/// The metadata table itself keeps its original format while user_version
/// tracks later application schema revisions.
const foundationMetadataFormatVersion = 1;

@DriftDatabase(
  tables: [
    StorageMetadata,
    ActivityDefinitions,
    ActivityContexts,
    RecordedActions,
    ActivitySnapshots,
    PartnerPreferences,
    PartnerPreferenceContexts,
    CycleConsentEvents,
    CycleRecords,
    CycleTrackingSettings,
    CareInventoryItems,
    SavedIdeas,
    CalendarSources,
    Occasions,
    MomentPlans,
    PlanMilestones,
    PlanMilestoneEvents,
    PlanSteps,
    PlanMilestoneTaskAssociations,
    PlanStepDependencies,
    PlanStepScheduleRevisions,
    ReminderDefinitions,
    ReminderOccurrences,
    ReminderOutcomeRevisions,
    CompletionIdempotency,
    AvailabilityRules,
    AvailabilityExceptions,
    KnownCommitments,
    PersonalGoals,
    PlanBudgets,
    PlanExpenses,
    PlanInspirationLinks,
    MessageCategories,
    PersonalMessages,
    MessageReminders,
    MessageReminderOccurrences,
  ],
)
final class TogetherFoundationDatabase extends _$TogetherFoundationDatabase
    implements ManagedDatabase {
  TogetherFoundationDatabase(super.executor);

  @override
  int get schemaVersion => foundationSchemaVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await transaction(() async {
        await migrator.createAll();
        await customStatement(
          'INSERT INTO storage_metadata(singleton, format_version) VALUES (1, 1)',
        );
        await _createActivityContextTriggers();
        await _createCareIdeaTriggers();
        await _createSchedulingPlanningTriggers();
        await _createPlanMilestoneTriggers();
        await _createPlanMilestoneTaskAssociationTriggers();
        await _createPlanBudgetTriggers();
        await customStatement(
          'CREATE INDEX idx_moment_plans_type_status_date '
          'ON moment_plans(plan_type_code, status_code, anchor_date)',
        );
        await customStatement('PRAGMA user_version = $foundationSchemaVersion');
      });
    },
    onUpgrade: (migrator, from, to) async {
      if (from < 1 || from >= to || to != foundationSchemaVersion) {
        throw const DatabaseOpenException(
          DatabaseLifecycleFailureCode.unsupportedSchemaVersion,
        );
      }

      // The v9 plan status constraint requires a table rebuild. Disable FK
      // enforcement only for this connection during the atomic migration so
      // existing exclusively owned children are not cascaded by the rebuild.
      await customStatement('PRAGMA foreign_keys = OFF');
      try {
        // Drift does not wrap upgrade callbacks in a transaction. Keep all
        // domain tables, indexes, guards and the version transition atomic.
        await transaction(() async {
          if (from <= 1) {
            await _createVersionTwoSchema(migrator);
          }
          if (from <= 2) {
            await _createVersionThreeSchema(migrator);
          }
          if (from <= 3) {
            await _createVersionFourSchema(migrator);
          }
          if (from <= 4) {
            await _createVersionFiveSchema(migrator);
          }
          if (from <= 5) {
            await _createVersionSixSchema(migrator);
          }
          if (from <= 6) {
            await _createVersionSevenSchema(migrator);
          }
          if (from <= 7) {
            await _createVersionEightSchema(migrator);
          }
          if (from <= 8) {
            await _createVersionNineSchema();
          }
          if (from <= 9) {
            await _createVersionTenSchema(migrator);
          }
          if (from <= 10) {
            await _createVersionElevenSchema(migrator);
          }
          if (from <= 11) {
            await _createVersionTwelveSchema(migrator);
          }
          if (from <= 12) {
            await migrator.createTable(planInspirationLinks);
          }
          if (from <= 13) {
            await migrator.createTable(messageCategories);
            await migrator.createTable(personalMessages);
            await migrator.createIndex(idxPersonalMessagesStatusModified);
            await migrator.createIndex(idxPersonalMessagesOccasion);
          }
          if (from <= 14) {
            await migrator.createTable(messageReminders);
            await migrator.createIndex(idxMessageRemindersMessage);
            await migrator.createTable(messageReminderOccurrences);
            await migrator.createIndex(idxMessageReminderOccurrencesDate);
          }
          // The v10->v11 upgrade creates these guards after adding the
          // association table. Existing v11 databases already contain them;
          // recreating them here would make the v11->v12 migration fail.
          if (from <= 10) {
            await _createPlanMilestoneTaskAssociationTriggers();
          }
          await customStatement(
            'PRAGMA user_version = $foundationSchemaVersion',
          );
          final violations = await customSelect('PRAGMA foreign_key_check')
              .get();
          if (violations.isNotEmpty) {
            throw const DatabaseOpenException(
              DatabaseLifecycleFailureCode.inconsistentStorage,
            );
          }
        });
      } finally {
        await customStatement('PRAGMA foreign_keys = ON');
      }
    },
    beforeOpen: (_) async {
      await customStatement('PRAGMA foreign_keys = ON');
      final foreignKeys = await customSelect('PRAGMA foreign_keys').getSingle();
      if (foreignKeys.read<int>('foreign_keys') != 1) {
        throw const DatabaseOpenException(
          DatabaseLifecycleFailureCode.engineUnavailable,
        );
      }
      final result = await customSelect(
        'SELECT format_version FROM storage_metadata WHERE singleton = 1',
      ).get();
      if (result.length != 1 ||
          result.single.read<int>('format_version') !=
              foundationMetadataFormatVersion) {
        throw const DatabaseOpenException(
          DatabaseLifecycleFailureCode.inconsistentStorage,
        );
      }
    },
  );

  Future<void> _createActivityContextTriggers() async {
    await customStatement('''
      CREATE TRIGGER activity_context_any_time_insert_guard
      BEFORE INSERT ON activity_contexts
      WHEN NEW.context_code = 'care.any_time'
       AND EXISTS (
         SELECT 1 FROM activity_contexts
         WHERE activity_id = NEW.activity_id
           AND context_code <> 'care.any_time'
       )
      BEGIN
        SELECT RAISE(ABORT, 'activity_context_any_time_conflict');
      END
    ''');
    await customStatement('''
      CREATE TRIGGER activity_context_specific_insert_guard
      BEFORE INSERT ON activity_contexts
      WHEN NEW.context_code <> 'care.any_time'
       AND EXISTS (
         SELECT 1 FROM activity_contexts
         WHERE activity_id = NEW.activity_id
           AND context_code = 'care.any_time'
       )
      BEGIN
        SELECT RAISE(ABORT, 'activity_context_any_time_conflict');
      END
    ''');
    await customStatement('''
      CREATE TRIGGER activity_snapshot_immutable_update_guard
      BEFORE UPDATE ON activity_snapshots
      BEGIN
        SELECT RAISE(ABORT, 'activity_snapshot_immutable');
      END
    ''');
    await customStatement('''
      CREATE TRIGGER activity_snapshot_requires_action_guard
      BEFORE DELETE ON activity_snapshots
      WHEN EXISTS (
        SELECT 1 FROM recorded_actions WHERE id = OLD.action_id
      )
      BEGIN
        SELECT RAISE(ABORT, 'activity_snapshot_requires_action');
      END
    ''');
    await customStatement('''
      CREATE TRIGGER recorded_action_immutable_update_guard
      BEFORE UPDATE ON recorded_actions
      BEGIN
        SELECT RAISE(ABORT, 'recorded_action_immutable');
      END
    ''');
  }

  Future<void> _createVersionTwoSchema(Migrator migrator) async {
    await migrator.createTable(activityDefinitions);
    await migrator.createTable(activityContexts);
    await migrator.createTable(recordedActions);
    await migrator.createTable(activitySnapshots);
    await migrator.createIndex(idxActivityDefinitionsCategory);
    await migrator.createIndex(idxActivityContextsContext);
    await migrator.createIndex(idxRecordedActionsLocalDateCategory);
    await migrator.createIndex(idxRecordedActionsActivity);
    await _createActivityContextTriggers();
  }

  Future<void> _createVersionThreeSchema(Migrator migrator) async {
    await migrator.createTable(partnerPreferences);
    await migrator.createTable(partnerPreferenceContexts);
    await migrator.createTable(cycleConsentEvents);
    await migrator.createTable(cycleRecords);
    await migrator.createTable(cycleTrackingSettings);
    await migrator.createTable(careInventoryItems);
    await migrator.createTable(savedIdeas);
    await migrator.createIndex(idxPartnerPreferencesCategoryType);
    await migrator.createIndex(idxPartnerPreferencesExpiry);
    await migrator.createIndex(idxPartnerPreferenceContextsContext);
    await migrator.createIndex(idxCycleConsentEventsOccurred);
    await migrator.createIndex(idxCycleRecordsStartDate);
    await migrator.createIndex(idxCareInventoryCategory);
    await migrator.createIndex(idxCareInventoryExpiry);
    await migrator.createIndex(idxSavedIdeasType);
    await migrator.createIndex(idxSavedIdeasCategory);
    await _createCareIdeaTriggers();
  }

  Future<void> _createVersionFourSchema(Migrator migrator) async {
    // Parent tables precede child tables to keep foreign-key checks enabled.
    await migrator.createTable(calendarSources);
    await migrator.createTable(occasions);
    await migrator.createTable(momentPlans);
    await migrator.createTable(planSteps);
    await migrator.createTable(planStepDependencies);
    await migrator.createTable(planStepScheduleRevisions);
    await migrator.createTable(reminderDefinitions);
    await migrator.createTable(reminderOccurrences);
    await migrator.createTable(reminderOutcomeRevisions);
    await migrator.createTable(completionIdempotency);
    await migrator.createTable(availabilityRules);
    await migrator.createTable(availabilityExceptions);
    await migrator.createTable(knownCommitments);
    for (final statement in [
      'CREATE INDEX idx_calendar_sources_enabled_state ON calendar_sources(enabled, state_code)',
      'CREATE INDEX idx_occasions_date ON occasions(date)',
      'CREATE INDEX idx_moment_plans_status ON moment_plans(status_code, anchor_date)',
      'CREATE INDEX idx_plan_steps_plan_sequence ON plan_steps(plan_id, sequence)',
      'CREATE INDEX idx_plan_step_revisions_step_sequence ON plan_step_schedule_revisions(step_id, sequence)',
      'CREATE INDEX idx_reminder_definitions_enabled ON reminder_definitions(enabled, strategy_code)',
      'CREATE INDEX idx_reminder_definitions_occasion ON reminder_definitions(occasion_id)',
      'CREATE INDEX idx_reminder_occurrences_date_state ON reminder_occurrences(recurrence_date, delivery_state_code)',
      'CREATE INDEX idx_reminder_occurrences_reminder ON reminder_occurrences(reminder_id, recurrence_date)',
      'CREATE INDEX idx_reminder_outcomes_occurrence ON reminder_outcome_revisions(occurrence_id)',
      'CREATE INDEX idx_availability_rules_subject_expiry ON availability_rules(subject_code, expires_on)',
      'CREATE INDEX idx_availability_exceptions_subject_date ON availability_exceptions(subject_code, date)',
      'CREATE INDEX idx_known_commitments_subject_date ON known_commitments(subject_code, date, end_date)',
    ]) {
      await customStatement(statement);
    }
    await _createSchedulingPlanningTriggers();
  }

  Future<void> _createVersionFiveSchema(Migrator migrator) async {
    await migrator.createTable(personalGoals);
    await customStatement(
      'CREATE INDEX idx_personal_goals_status_category '
      'ON personal_goals(status_code, category_code)',
    );
    await customStatement(
      'CREATE INDEX idx_personal_goals_frequency '
      'ON personal_goals(frequency_code)',
    );
  }

  Future<void> _createVersionSixSchema(Migrator migrator) async {
    // Older supported schema paths create the activity table through the
    // current Drift table definition, so the additive column may already be
    // present when the sequential migration reaches v6.
    if (!await _hasColumn('activity_definitions', 'care_category_code')) {
      await migrator.addColumn(
        activityDefinitions,
        activityDefinitions.careCategoryCode,
      );
    }
    if (!await _hasIndex(
      'activity_definitions',
      'idx_activity_definitions_care_category',
    )) {
      await migrator.createIndex(idxActivityDefinitionsCareCategory);
    }
    // These values already encoded the specialized Care classification. Copy
    // only exact known codes; all other historical categories remain unchanged.
    await customStatement('''
      UPDATE activity_definitions
      SET care_category_code = category_code
      WHERE category_code IN (
        'care.comfort', 'care.practical_help', 'care.preparation',
        'care.quality_time', 'care.personal_gestures'
      )
    ''');
  }

  Future<void> _createVersionSevenSchema(Migrator migrator) async {
    // Rebuilding the table adds plan_type_code and loosens the old standalone
    // anchor CHECK so an undecided date can remain null. Existing rows are
    // copied as-is; no type or date is inferred. Preserve dependent rows around
    // Drift's table rebuild because SQLite's ON DELETE CASCADE would otherwise
    // remove steps, dependencies, and schedule revisions with the old parent.
    if (!await _hasColumn('moment_plans', 'plan_type_code')) {
      final steps = await customSelect('SELECT * FROM plan_steps').get();
      final dependencies = await customSelect(
        'SELECT * FROM plan_step_dependencies',
      ).get();
      final revisions = await customSelect(
        'SELECT * FROM plan_step_schedule_revisions',
      ).get();

      await customStatement('DELETE FROM plan_step_dependencies');
      await customStatement('DELETE FROM plan_step_schedule_revisions');
      await customStatement('DELETE FROM plan_steps');
      await migrator.alterTable(
        TableMigration(
          momentPlans,
          // This migration is defined for the pre-v8 table shape. Drift uses
          // the current table model while rebuilding, so the nullable v8
          // category column must also be excluded from the legacy SELECT and
          // initialized to NULL rather than read from an older row.
          newColumns: [
            momentPlans.planTypeCode,
            momentPlans.specialPlanCategoryCode,
          ],
        ),
      );

      for (final step in steps) {
        await customStatement(
          'INSERT INTO plan_steps (id, plan_id, title, sequence, is_required, '
          'status_code, required_skip_approved, relative_offset_minutes, '
          'recorded_action_id, payload_json) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
          [
            step.read<String>('id'),
            step.read<String>('plan_id'),
            step.read<String>('title'),
            step.read<int>('sequence'),
            step.read<int>('is_required'),
            step.read<String>('status_code'),
            step.read<int>('required_skip_approved'),
            step.readNullable<int>('relative_offset_minutes'),
            step.readNullable<String>('recorded_action_id'),
            step.read<String>('payload_json'),
          ],
        );
      }
      for (final dependency in dependencies) {
        await customStatement(
          'INSERT INTO plan_step_dependencies '
          '(plan_id, prerequisite_step_id, dependent_step_id) VALUES (?, ?, ?)',
          [
            dependency.read<String>('plan_id'),
            dependency.read<String>('prerequisite_step_id'),
            dependency.read<String>('dependent_step_id'),
          ],
        );
      }
      for (final revision in revisions) {
        await customStatement(
          'INSERT INTO plan_step_schedule_revisions '
          '(id, plan_id, step_id, sequence, payload_json) '
          'VALUES (?, ?, ?, ?, ?)',
          [
            revision.read<String>('id'),
            revision.read<String>('plan_id'),
            revision.read<String>('step_id'),
            revision.read<int>('sequence'),
            revision.read<String>('payload_json'),
          ],
        );
      }
    }
    if (!await _hasIndex('moment_plans', 'idx_moment_plans_type_status_date')) {
      await customStatement(
        'CREATE INDEX idx_moment_plans_type_status_date '
        'ON moment_plans(plan_type_code, status_code, anchor_date)',
      );
    }
  }

  Future<void> _createVersionEightSchema(Migrator migrator) async {
    if (!await _hasColumn('moment_plans', 'special_plan_category_code')) {
      await migrator.addColumn(
        momentPlans,
        momentPlans.specialPlanCategoryCode,
      );
    }
  }

  Future<void> _createVersionNineSchema() async {
    // This v10 ownership guard references moment_plans and must not survive
    // the v9 parent-table rebuild used by databases upgrading from v8 or less.
    await customStatement(
      'DROP TRIGGER IF EXISTS moment_plan_preserve_milestone_owner',
    );
    // Keep exclusively owned plan children around the parent-table rebuild.
    // SQLite may apply ON DELETE CASCADE as the old table is dropped even
    // while FK enforcement is disabled for this migration connection.
    final steps = await customSelect('SELECT * FROM plan_steps').get();
    final dependencies = await customSelect(
      'SELECT * FROM plan_step_dependencies',
    ).get();
    final revisions = await customSelect(
      'SELECT * FROM plan_step_schedule_revisions',
    ).get();
    await customStatement('DELETE FROM plan_step_dependencies');
    await customStatement('DELETE FROM plan_step_schedule_revisions');
    await customStatement('DELETE FROM plan_steps');

    await customStatement('''
      CREATE TABLE moment_plans_v9 (
        id TEXT NOT NULL,
        title TEXT NOT NULL,
        status_code TEXT NOT NULL,
        plan_type_code TEXT,
        special_plan_category_code TEXT,
        anchor_kind_code TEXT NOT NULL,
        anchor_date TEXT,
        anchor_time TEXT,
        anchor_time_zone_id TEXT,
        occasion_id TEXT,
        created_at_micros INTEGER NOT NULL,
        modified_at_micros INTEGER NOT NULL,
        payload_json TEXT NOT NULL,
        PRIMARY KEY (id),
        CHECK (length(id) = 36),
        CHECK (length(trim(title)) > 0),
        CHECK (status_code IN ('draft', 'planned', 'proposed', 'awaiting_approval', 'approved', 'active', 'review_required', 'completed', 'cancelled')),
        CHECK (plan_type_code IS NULL OR plan_type_code IN ('simple', 'special')),
        CHECK (special_plan_category_code IS NULL OR (special_plan_category_code IN ('celebration', 'anniversary', 'birthday', 'trip', 'surprise', 'other') AND plan_type_code = 'special')),
        CHECK (anchor_kind_code IN ('standalone', 'occasion')),
        CHECK ((anchor_kind_code = 'standalone' AND occasion_id IS NULL) OR (anchor_kind_code = 'occasion' AND occasion_id IS NOT NULL AND anchor_date IS NULL AND anchor_time IS NULL AND anchor_time_zone_id IS NULL)),
        CHECK ((anchor_time IS NULL) = (anchor_time_zone_id IS NULL)),
        CHECK (modified_at_micros >= created_at_micros),
        FOREIGN KEY (occasion_id) REFERENCES occasions(id) ON DELETE RESTRICT
      )
    ''');
    await customStatement('''
      INSERT INTO moment_plans_v9 (
        id, title, status_code, plan_type_code, special_plan_category_code,
        anchor_kind_code, anchor_date, anchor_time, anchor_time_zone_id,
        occasion_id, created_at_micros, modified_at_micros, payload_json
      ) SELECT
        id, title, status_code, plan_type_code, special_plan_category_code,
        anchor_kind_code, anchor_date, anchor_time, anchor_time_zone_id,
        occasion_id, created_at_micros, modified_at_micros, payload_json
      FROM moment_plans
    ''');
    await customStatement('DROP TABLE moment_plans');
    await customStatement('ALTER TABLE moment_plans_v9 RENAME TO moment_plans');
    await customStatement(
      'CREATE INDEX idx_moment_plans_status ON moment_plans(status_code, anchor_date)',
    );
    await customStatement(
      'CREATE INDEX idx_moment_plans_type_status_date '
      'ON moment_plans(plan_type_code, status_code, anchor_date)',
    );
    for (final step in steps) {
      await customStatement(
        'INSERT INTO plan_steps (id, plan_id, title, sequence, is_required, '
        'status_code, required_skip_approved, relative_offset_minutes, '
        'recorded_action_id, payload_json) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
        [
          step.read<String>('id'),
          step.read<String>('plan_id'),
          step.read<String>('title'),
          step.read<int>('sequence'),
          step.read<int>('is_required'),
          step.read<String>('status_code'),
          step.read<int>('required_skip_approved'),
          step.readNullable<int>('relative_offset_minutes'),
          step.readNullable<String>('recorded_action_id'),
          step.read<String>('payload_json'),
        ],
      );
    }
    for (final dependency in dependencies) {
      await customStatement(
        'INSERT INTO plan_step_dependencies '
        '(plan_id, prerequisite_step_id, dependent_step_id) VALUES (?, ?, ?)',
        [
          dependency.read<String>('plan_id'),
          dependency.read<String>('prerequisite_step_id'),
          dependency.read<String>('dependent_step_id'),
        ],
      );
    }
    for (final revision in revisions) {
      await customStatement(
        'INSERT INTO plan_step_schedule_revisions '
        '(id, plan_id, step_id, sequence, payload_json) '
        'VALUES (?, ?, ?, ?, ?)',
        [
          revision.read<String>('id'),
          revision.read<String>('plan_id'),
          revision.read<String>('step_id'),
          revision.read<int>('sequence'),
          revision.read<String>('payload_json'),
        ],
      );
    }
  }

  Future<void> _createVersionTenSchema(Migrator migrator) async {
    await migrator.createTable(planMilestones);
    await migrator.createTable(planMilestoneEvents);
    await _createPlanMilestoneTriggers();
  }

  Future<void> _createVersionElevenSchema(Migrator migrator) async {
    await migrator.createTable(planMilestoneTaskAssociations);
  }

  Future<void> _createVersionTwelveSchema(Migrator migrator) async {
    await migrator.createTable(planBudgets);
    await migrator.createTable(planExpenses);
    await _createPlanBudgetTriggers();
  }

  Future<void> _createPlanBudgetTriggers() async {
    await customStatement('''
      CREATE TRIGGER plan_budget_insert_guard
      BEFORE INSERT ON plan_budgets
      WHEN NOT EXISTS (
        SELECT 1 FROM moment_plans plan
        WHERE plan.id = NEW.plan_id
          AND plan.plan_type_code = 'special'
          AND plan.status_code NOT IN (
            'proposed', 'awaiting_approval', 'approved', 'completed', 'cancelled'
          )
      )
      BEGIN SELECT RAISE(ABORT, 'invalid_plan_budget_owner'); END
    ''');
    await customStatement('''
      CREATE TRIGGER plan_budget_update_guard
      BEFORE UPDATE ON plan_budgets
      WHEN NOT EXISTS (
        SELECT 1 FROM moment_plans plan
        WHERE plan.id = NEW.plan_id
          AND plan.plan_type_code = 'special'
          AND plan.status_code NOT IN (
            'proposed', 'awaiting_approval', 'approved', 'completed', 'cancelled'
          )
      ) OR (
        (NEW.currency_code <> OLD.currency_code OR NEW.minor_units <> OLD.minor_units)
        AND EXISTS (SELECT 1 FROM plan_expenses expense WHERE expense.plan_id = OLD.plan_id)
      )
      BEGIN SELECT RAISE(ABORT, 'invalid_plan_budget_update'); END
    ''');
    await customStatement('''
      CREATE TRIGGER plan_expense_insert_guard
      BEFORE INSERT ON plan_expenses
      WHEN NOT EXISTS (
        SELECT 1
        FROM moment_plans plan
        JOIN plan_budgets budget ON budget.plan_id = plan.id
        WHERE plan.id = NEW.plan_id
          AND plan.plan_type_code = 'special'
          AND plan.status_code NOT IN (
            'proposed', 'awaiting_approval', 'approved', 'completed', 'cancelled'
          )
      )
      BEGIN SELECT RAISE(ABORT, 'invalid_plan_expense_owner'); END
    ''');
    await customStatement('''
      CREATE TRIGGER plan_expense_update_guard
      BEFORE UPDATE ON plan_expenses
      WHEN NOT EXISTS (
        SELECT 1
        FROM moment_plans plan
        JOIN plan_budgets budget ON budget.plan_id = plan.id
        WHERE plan.id = NEW.plan_id
          AND plan.plan_type_code = 'special'
          AND plan.status_code NOT IN (
            'proposed', 'awaiting_approval', 'approved', 'completed', 'cancelled'
          )
      )
      BEGIN SELECT RAISE(ABORT, 'invalid_plan_expense_update'); END
    ''');
    await customStatement('''
      CREATE TRIGGER moment_plan_budget_type_guard
      BEFORE UPDATE OF plan_type_code ON moment_plans
      WHEN NEW.plan_type_code IS NOT 'special'
        AND EXISTS (SELECT 1 FROM plan_budgets budget WHERE budget.plan_id = OLD.id)
      BEGIN SELECT RAISE(ABORT, 'plan_budget_requires_special_plan'); END
    ''');
  }

  Future<void> _createPlanMilestoneTaskAssociationTriggers() async {
    await customStatement('''
      CREATE TRIGGER plan_milestone_task_link_insert_guard
      BEFORE INSERT ON plan_milestone_task_links
      WHEN NOT EXISTS (
        SELECT 1
        FROM moment_plans plan
        JOIN plan_milestones milestone ON milestone.id = NEW.milestone_id
        JOIN plan_steps step ON step.id = NEW.step_id
        WHERE plan.id = NEW.plan_id
          AND plan.plan_type_code = 'special'
          AND milestone.plan_id = NEW.plan_id
          AND step.plan_id = NEW.plan_id
          AND plan.status_code NOT IN (
            'proposed', 'awaiting_approval', 'approved', 'active', 'completed', 'cancelled'
          )
      )
      BEGIN SELECT RAISE(ABORT, 'invalid_plan_milestone_task_link'); END
    ''');
    await customStatement('''
      CREATE TRIGGER plan_milestone_task_link_update_guard
      BEFORE UPDATE ON plan_milestone_task_links
      WHEN NOT EXISTS (
        SELECT 1
        FROM moment_plans plan
        JOIN plan_milestones milestone ON milestone.id = NEW.milestone_id
        JOIN plan_steps step ON step.id = NEW.step_id
        WHERE plan.id = NEW.plan_id
          AND plan.plan_type_code = 'special'
          AND milestone.plan_id = NEW.plan_id
          AND step.plan_id = NEW.plan_id
          AND plan.status_code NOT IN (
            'proposed', 'awaiting_approval', 'approved', 'active', 'completed', 'cancelled'
          )
      )
      BEGIN SELECT RAISE(ABORT, 'invalid_plan_milestone_task_link'); END
    ''');
  }

  Future<void> _createPlanMilestoneTriggers() async {
    await customStatement('''
      CREATE TRIGGER moment_plan_preserve_milestone_owner
      BEFORE UPDATE OF plan_type_code ON moment_plans
      WHEN COALESCE(NEW.plan_type_code, '') <> 'special' AND EXISTS (
        SELECT 1 FROM plan_milestones WHERE plan_id = OLD.id
      )
      BEGIN SELECT RAISE(ABORT, 'plan_type_has_milestones'); END
    ''');
    await customStatement('''
      CREATE TRIGGER plan_milestone_special_owner_insert
      BEFORE INSERT ON plan_milestones
      WHEN COALESCE((SELECT plan_type_code FROM moment_plans WHERE id = NEW.plan_id), '') <> 'special'
      BEGIN SELECT RAISE(ABORT, 'milestone_requires_special_plan'); END
    ''');
    await customStatement('''
      CREATE TRIGGER plan_milestone_special_owner_update
      BEFORE UPDATE OF plan_id ON plan_milestones
      WHEN COALESCE((SELECT plan_type_code FROM moment_plans WHERE id = NEW.plan_id), '') <> 'special'
      BEGIN SELECT RAISE(ABORT, 'milestone_requires_special_plan'); END
    ''');
    await customStatement('''
      CREATE TRIGGER plan_milestone_event_transition_insert
      BEFORE INSERT ON plan_milestone_events
      WHEN NEW.sequence <> COALESCE((SELECT MAX(sequence) + 1 FROM plan_milestone_events WHERE milestone_id = NEW.milestone_id), 1)
        OR (NEW.type_code = 'reached' AND COALESCE((SELECT status_code FROM plan_milestones WHERE id = NEW.milestone_id), '') <> 'upcoming')
        OR (NEW.type_code = 'reopened' AND COALESCE((SELECT status_code FROM plan_milestones WHERE id = NEW.milestone_id), '') <> 'reached')
        OR NEW.occurred_at_micros < COALESCE((SELECT MAX(occurred_at_micros) FROM plan_milestone_events WHERE milestone_id = NEW.milestone_id), 0)
      BEGIN SELECT RAISE(ABORT, 'invalid_plan_milestone_event'); END
    ''');
    await customStatement('''
      CREATE TRIGGER plan_milestone_event_immutable_update
      BEFORE UPDATE ON plan_milestone_events
      BEGIN SELECT RAISE(ABORT, 'plan_milestone_events_are_append_only'); END
    ''');
    await customStatement('''
      CREATE TRIGGER plan_milestone_status_event_guard
      BEFORE UPDATE OF status_code ON plan_milestones
      WHEN NEW.status_code <> OLD.status_code AND NOT EXISTS (
        SELECT 1 FROM plan_milestone_events event
        WHERE event.milestone_id = OLD.id
          AND event.sequence = (SELECT MAX(sequence) FROM plan_milestone_events WHERE milestone_id = OLD.id)
          AND event.type_code = CASE NEW.status_code WHEN 'reached' THEN 'reached' ELSE 'reopened' END
          AND event.occurred_at_micros = NEW.updated_at_micros
      )
      BEGIN SELECT RAISE(ABORT, 'milestone_status_requires_event'); END
    ''');
  }

  Future<bool> _hasColumn(String table, String column) async {
    final columns = await customSelect('PRAGMA table_info($table)').get();
    return columns.any((row) => row.read<String>('name') == column);
  }

  Future<bool> _hasIndex(String table, String index) async {
    final indexes = await customSelect('PRAGMA index_list($table)').get();
    return indexes.any((row) => row.read<String>('name') == index);
  }

  Future<void> _createSchedulingPlanningTriggers() async {
    await customStatement('''
      CREATE TRIGGER plan_dependency_same_plan_insert
      BEFORE INSERT ON plan_step_dependencies
      WHEN (SELECT plan_id FROM plan_steps WHERE id = NEW.prerequisite_step_id) <> NEW.plan_id
        OR (SELECT plan_id FROM plan_steps WHERE id = NEW.dependent_step_id) <> NEW.plan_id
      BEGIN SELECT RAISE(ABORT, 'plan_dependency_cross_plan'); END
    ''');
    await customStatement('''
      CREATE TRIGGER plan_dependency_same_plan_update
      BEFORE UPDATE ON plan_step_dependencies
      WHEN (SELECT plan_id FROM plan_steps WHERE id = NEW.prerequisite_step_id) <> NEW.plan_id
        OR (SELECT plan_id FROM plan_steps WHERE id = NEW.dependent_step_id) <> NEW.plan_id
      BEGIN SELECT RAISE(ABORT, 'plan_dependency_cross_plan'); END
    ''');
    await customStatement('''
      CREATE TRIGGER plan_step_revision_same_plan_insert
      BEFORE INSERT ON plan_step_schedule_revisions
      WHEN (SELECT plan_id FROM plan_steps WHERE id = NEW.step_id) <> NEW.plan_id
      BEGIN SELECT RAISE(ABORT, 'plan_revision_cross_plan'); END
    ''');
    await customStatement('''
      CREATE TRIGGER reminder_outcome_same_occurrence_insert
      BEFORE INSERT ON reminder_outcome_revisions
      WHEN NEW.corrects_revision_id IS NOT NULL AND
        (SELECT occurrence_id FROM reminder_outcome_revisions
         WHERE id = NEW.corrects_revision_id) <> NEW.occurrence_id
      BEGIN SELECT RAISE(ABORT, 'reminder_outcome_cross_occurrence'); END
    ''');
    await customStatement('''
      CREATE TRIGGER reminder_outcome_single_root_insert
      BEFORE INSERT ON reminder_outcome_revisions
      WHEN NEW.corrects_revision_id IS NULL AND EXISTS (
        SELECT 1 FROM reminder_outcome_revisions WHERE occurrence_id = NEW.occurrence_id
      )
      BEGIN SELECT RAISE(ABORT, 'reminder_outcome_second_root'); END
    ''');
    await customStatement('''
      CREATE TRIGGER reminder_outcome_append_leaf_insert
      BEFORE INSERT ON reminder_outcome_revisions
      WHEN NEW.corrects_revision_id IS NOT NULL AND EXISTS (
        SELECT 1 FROM reminder_outcome_revisions child
        WHERE child.corrects_revision_id = NEW.corrects_revision_id
      )
      BEGIN SELECT RAISE(ABORT, 'reminder_outcome_not_leaf'); END
    ''');
    await customStatement('''
      CREATE TRIGGER reminder_outcome_immutable_update
      BEFORE UPDATE ON reminder_outcome_revisions
      BEGIN SELECT RAISE(ABORT, 'reminder_outcomes_are_append_only'); END
    ''');
    await customStatement('''
      CREATE TRIGGER plan_dependency_acyclic_insert
      BEFORE INSERT ON plan_step_dependencies
      WHEN EXISTS (
        WITH RECURSIVE reachable(step_id) AS (
          SELECT NEW.dependent_step_id
          UNION
          SELECT edge.dependent_step_id FROM plan_step_dependencies edge
          JOIN reachable ON edge.prerequisite_step_id = reachable.step_id
          WHERE edge.plan_id = NEW.plan_id
        )
        SELECT 1 FROM reachable WHERE step_id = NEW.prerequisite_step_id
      )
      BEGIN SELECT RAISE(ABORT, 'plan_dependency_cycle'); END
    ''');
  }

  Future<void> _createCareIdeaTriggers() async {
    await customStatement('''
      CREATE TRIGGER partner_preference_any_time_insert_guard
      BEFORE INSERT ON partner_preference_contexts
      WHEN (NEW.context_code = 'care.any_time' AND EXISTS (
        SELECT 1 FROM partner_preference_contexts
        WHERE preference_id = NEW.preference_id AND context_code <> 'care.any_time'
      )) OR (NEW.context_code <> 'care.any_time' AND EXISTS (
        SELECT 1 FROM partner_preference_contexts
        WHERE preference_id = NEW.preference_id AND context_code = 'care.any_time'
      ))
      BEGIN SELECT RAISE(ABORT, 'partner_preference_any_time_conflict'); END
    ''');
    await customStatement('''
      CREATE TRIGGER partner_preference_any_time_update_guard
      BEFORE UPDATE ON partner_preference_contexts
      WHEN (NEW.context_code = 'care.any_time' AND EXISTS (
        SELECT 1 FROM partner_preference_contexts
        WHERE preference_id = NEW.preference_id AND context_code <> 'care.any_time'
      )) OR (NEW.context_code <> 'care.any_time' AND EXISTS (
        SELECT 1 FROM partner_preference_contexts
        WHERE preference_id = NEW.preference_id AND context_code = 'care.any_time'
      ))
      BEGIN SELECT RAISE(ABORT, 'partner_preference_any_time_conflict'); END
    ''');
    await customStatement('''
      CREATE TRIGGER cycle_consent_sequence_guard
      BEFORE INSERT ON cycle_consent_events
      WHEN NEW.sequence <> COALESCE((SELECT MAX(sequence) + 1 FROM cycle_consent_events), 0)
      BEGIN SELECT RAISE(ABORT, 'cycle_consent_sequence_not_monotonic'); END
    ''');
    await customStatement('''
      CREATE TRIGGER cycle_consent_immutable_update_guard
      BEFORE UPDATE ON cycle_consent_events
      BEGIN SELECT RAISE(ABORT, 'cycle_consent_events_are_append_only'); END
    ''');
    await customStatement('''
      CREATE TRIGGER cycle_record_nonoverlap_insert_guard
      BEFORE INSERT ON cycle_records
      WHEN EXISTS (
        SELECT 1 FROM cycle_records existing
        WHERE existing.id <> NEW.id
          AND (NEW.end_date IS NULL OR existing.start_date <= NEW.end_date)
          AND (existing.end_date IS NULL OR NEW.start_date <= existing.end_date)
      )
      BEGIN SELECT RAISE(ABORT, 'cycle_records_overlap'); END
    ''');
    await customStatement('''
      CREATE TRIGGER cycle_record_nonoverlap_update_guard
      BEFORE UPDATE ON cycle_records
      WHEN EXISTS (
        SELECT 1 FROM cycle_records existing
        WHERE existing.id <> OLD.id
          AND (NEW.end_date IS NULL OR existing.start_date <= NEW.end_date)
          AND (existing.end_date IS NULL OR NEW.start_date <= existing.end_date)
      )
      BEGIN SELECT RAISE(ABORT, 'cycle_records_overlap'); END
    ''');
  }
}

/// Validates `PRAGMA user_version` before Drift can run any migration.
void validateExistingSchemaVersion(int version) {
  if (version > foundationSchemaVersion) {
    throw const DatabaseOpenException(
      DatabaseLifecycleFailureCode.unsupportedSchemaVersion,
    );
  }
  if (version < 1) {
    throw const DatabaseOpenException(
      DatabaseLifecycleFailureCode.inconsistentStorage,
    );
  }
}
