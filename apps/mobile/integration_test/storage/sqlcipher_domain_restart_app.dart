// Synthetic-only end-to-end harness for proving repository records across
// real Android process termination. Run each phase as a separate app launch.
import 'package:flutter/material.dart';
import 'package:together/domain/activity_definition.dart';
import 'package:together/domain/activity_snapshot.dart';
import 'package:together/domain/inventory_item.dart';
import 'package:together/domain/planning_models.dart';
import 'package:together/domain/recorded_actions.dart';
import 'package:together/domain/reminder_models.dart';
import 'package:together/domain/repository_contracts.dart';
import 'package:together/domain/saved_idea.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/storage/activity_action_repositories.dart';
import 'package:together/storage/care_idea_repositories.dart';
import 'package:together/storage/database_key_vault.dart';
import 'package:together/storage/database_lifecycle.dart';
import 'package:together/storage/repository_access.dart';
import 'package:together/storage/scheduling_planning_repositories.dart';
import 'package:together/storage/sqlcipher_database_opener.dart';
import 'package:together/storage/together_foundation_database.dart';

const _phase = String.fromEnvironment('TOGETHER_SYNTHETIC_PERSISTENCE_PHASE');
const _namespace = 'c3-test-domain-restart';
const _atomicPhase = String.fromEnvironment(
  'TOGETHER_ATOMIC_INTERRUPTION_PHASE',
);
const _atomicNamespace = 'c3-test-atomic-process-interruption';
const _atomicSentinel = 'synthetic-atomic-restart-sentinel';
final _when = LocalDate(2026, 12, 12);
final _time = UtcInstant.fromMicrosecondsSinceEpoch(1_797_062_400_000_000);
final _zone = TimeZoneId.parse('Asia/Tehran');

UuidV4 _id(int n) =>
    UuidV4.parse('00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final vault = MethodChannelDatabaseKeyVault.synthetic(namespace: _namespace);
  var status = 'SYNTHETIC_PERSISTENCE_INVALID_PHASE';
  if (_atomicPhase.isNotEmpty) {
    status = await _runAtomicInterruptionPhase(_atomicPhase);
  } else if (_phase == 'cleanup') {
    await vault.cleanupSynthetic();
    status = 'SYNTHETIC_PERSISTENCE_CLEAN';
  } else {
    var operation = 'open';
    final coordinator = DatabaseLifecycleCoordinator(
      persistenceEnabled: true,
      keyVault: vault,
      opener: SqlCipherDatabaseOpener(),
    );
    try {
      final state = _phase == 'seed'
          ? await coordinator.initializeFresh(
              authorization: FreshDatabaseAuthorization.explicitUserApproval,
            )
          : await coordinator.openExisting();
      if (state.phase != DatabaseLifecyclePhase.ready) {
        operation = 'database_${state.failure?.code.name ?? 'unknown'}';
        throw StateError('Synthetic database did not open');
      }
      final db = state.database! as TogetherFoundationDatabase;
      final access = RepositoryAccessGuard(
        persistenceEnabled: () => true,
        lifecyclePhase: () => coordinator.state.phase,
      );
      final activities = DriftActivityRepository(db, access);
      final actions = DriftRecordedActionRepository(db, access);
      final planning = DriftPlanningRepository(db, access, actions);
      final reminders = DriftReminderRepository(db, access, actions);
      final inventory = DriftCareInventoryRepository(db, access);
      final ideas = DriftSavedIdeaRepository(db, access);
      final activityId = _id(100);
      final actionId = _id(101);
      final planId = _id(110);
      final occasionId = _id(111);
      final reminderId = _id(120);
      final inventoryId = _id(130);
      final ideaId = _id(140);
      final deletedIdeaId = _id(141);
      final activity = ActivityDefinition(
        id: activityId,
        name: 'Synthetic shared activity',
        categoryCode: ActivityCategoryCode.activityCare,
        careCategoryCode: ActivityCategoryCode.careQualityTime,
        contextCodes: [ActivityContextCode.anyTime],
        createdAt: _time,
        modifiedAt: _time,
      );

      if (_phase == 'seed') {
        operation = 'seed_activity';
        await activities.save(activity);
        operation = 'seed_action';
        await actions.append(
          RecordedAction(
            id: actionId,
            occurredAt: _time,
            originalLocalDate: _when,
            timeZoneId: _zone,
            snapshot: ActivitySnapshot.fromDefinition(activity),
            categoryCode: activity.categoryCode,
            origin: RecordedActionOrigin.selfInitiated,
            activityDefinitionId: activityId,
          ),
        );
        operation = 'seed_occasion';
        await planning.saveOccasion(
          Occasion(id: occasionId, title: 'Synthetic occasion', date: _when),
        );
        operation = 'seed_plan';
        await planning.savePlanAggregate(
          plan: MomentPlan(
            id: planId,
            title: 'Synthetic plan before edit',
            planType: PlanType.simple,
            scheduleAnchor: PlanScheduleAnchor.standalone(date: _when),
            createdAt: _time,
            modifiedAt: _time,
          ),
          steps: const [],
          dependencies: const [],
        );
        operation = 'seed_reminder';
        await reminders.saveDefinition(
          ReminderDefinition(
            id: reminderId,
            title: 'Synthetic reminder before edit',
            trigger: SpontaneousReminderTrigger(
              minimumIntervalDays: 2,
              maximumIntervalDays: 10,
              eligibleContexts: const [],
            ),
            recurrence: ReminderRecurrenceRule.once(date: _when),
            createdAt: _time,
            modifiedAt: _time,
          ),
        );
        operation = 'seed_care_inventory';
        await inventory.save(
          InventoryItem(
            id: inventoryId,
            name: 'Synthetic care supply',
            categoryCode: ActivityCategoryCode('care.quality_time'),
            quantity: 2,
            minimumQuantity: 1,
            unitCode: 'custom.synthetic',
            createdAt: _time,
            modifiedAt: _time,
          ),
        );
        operation = 'seed_idea';
        await ideas.save(
          SavedIdea(
            id: ideaId,
            title: 'Synthetic saved idea before edit',
            type: SavedIdeaType.activity,
            createdAt: _time,
            modifiedAt: _time,
          ),
        );
        operation = 'seed_delete_candidate';
        await ideas.save(
          SavedIdea(
            id: deletedIdeaId,
            title: 'Synthetic idea to delete',
            createdAt: _time,
            modifiedAt: _time,
          ),
        );
        status = 'SYNTHETIC_PERSISTENCE_SEED_PASS';
      } else if (_phase == 'edit') {
        operation = 'read_before_edit';
        final foundPlan = await planning.findPlan(planId);
        final foundReminder = await reminders.findDefinition(reminderId);
        final foundItem = await inventory.findById(inventoryId);
        final foundIdea = await ideas.findById(ideaId);
        if (foundPlan == null ||
            foundReminder == null ||
            foundItem == null ||
            foundIdea == null) {
          throw StateError('Seed records absent before edit');
        }
        operation = 'edit_plan';
        await planning.savePlanAggregate(
          plan: MomentPlan(
            id: planId,
            title: 'Synthetic plan after edit',
            planType: foundPlan.planType,
            scheduleAnchor: foundPlan.scheduleAnchor,
            createdAt: foundPlan.createdAt,
            modifiedAt: _time,
          ),
          steps: const [],
          dependencies: const [],
        );
        operation = 'edit_reminder';
        await reminders.saveDefinition(
          ReminderDefinition(
            id: reminderId,
            title: 'Synthetic reminder after edit',
            trigger: foundReminder.trigger,
            recurrence: foundReminder.recurrence,
            enabled: foundReminder.enabled,
            createdAt: foundReminder.createdAt,
            modifiedAt: _time,
          ),
        );
        operation = 'edit_care_inventory';
        await inventory.save(
          foundItem.copyWith(quantity: 5, modifiedAt: _time),
        );
        operation = 'edit_idea';
        await ideas.save(
          SavedIdea(
            id: ideaId,
            title: 'Synthetic saved idea after edit',
            type: foundIdea.type,
            createdAt: foundIdea.createdAt,
            modifiedAt: _time,
          ),
        );
        operation = 'delete_idea';
        await ideas.delete(deletedIdeaId);
        status = 'SYNTHETIC_PERSISTENCE_EDIT_DELETE_PASS';
      } else if (_phase == 'verify') {
        operation = 'verify_records';
        final foundAction = await actions.findEffectiveForAnyVersionId(
          actionId,
        );
        final foundOccasion = await planning.findOccasion(occasionId);
        final foundPlan = await planning.findPlan(planId);
        final foundReminder = await reminders.findDefinition(reminderId);
        final foundItem = await inventory.findById(inventoryId);
        final foundIdea = await ideas.findById(ideaId);
        if (await activities.findById(activityId) == null ||
            foundAction == null ||
            foundOccasion == null ||
            foundPlan?.title != 'Synthetic plan after edit' ||
            foundReminder?.title != 'Synthetic reminder after edit' ||
            foundItem?.quantity != 5 ||
            foundIdea?.title != 'Synthetic saved idea after edit' ||
            await ideas.findById(deletedIdeaId) != null) {
          throw StateError('Persisted synthetic domain records mismatch');
        }
        status = 'SYNTHETIC_PERSISTENCE_RELAUNCH_PASS';
      }
      await coordinator.close();
      if (_phase == 'verify') {
        await vault.cleanupSynthetic();
      }
    } on RepositoryFailure catch (error) {
      status = 'SYNTHETIC_PERSISTENCE_FAILURE_${operation}_${error.code.name}';
      await coordinator.close();
    } on Object catch (error) {
      // Emit only the failure type, never record values or storage material.
      status =
          'SYNTHETIC_PERSISTENCE_FAILURE_${operation}_${error.runtimeType}';
      await coordinator.close();
    }
  }
  debugPrint(status);
  runApp(
    MaterialApp(
      home: Scaffold(body: Center(child: Text(status))),
    ),
  );
}

Future<String> _runAtomicInterruptionPhase(String phase) async {
  final vault = MethodChannelDatabaseKeyVault.synthetic(
    namespace: _atomicNamespace,
  );
  if (phase.startsWith('interrupt-')) {
    try {
      await vault.leaveSyntheticEnvelopeWriteAt(
        stage: phase.substring('interrupt-'.length),
      );
      return 'SYNTHETIC_ATOMIC_INTERRUPTION_READY';
    } on Object catch (error) {
      return 'SYNTHETIC_ATOMIC_INTERRUPTION_FAILURE_${error.runtimeType}';
    }
  }

  final coordinator = DatabaseLifecycleCoordinator(
    persistenceEnabled: true,
    keyVault: vault,
    opener: SqlCipherDatabaseOpener(),
  );
  var status = 'SYNTHETIC_ATOMIC_INTERRUPTION_INVALID_PHASE';
  try {
    final state = phase == 'seed'
        ? await coordinator.initializeFresh(
            authorization: FreshDatabaseAuthorization.explicitUserApproval,
          )
        : await coordinator.openExisting();
    if (state.phase != DatabaseLifecyclePhase.ready) {
      return 'SYNTHETIC_ATOMIC_INTERRUPTION_FAILURE_${state.failure?.code.name ?? 'unknown'}';
    }
    final database = state.database! as TogetherFoundationDatabase;
    if (phase == 'seed') {
      await database.customStatement(
        'CREATE TABLE atomic_restart_probe (value TEXT NOT NULL)',
      );
      await database.customStatement(
        'INSERT INTO atomic_restart_probe(value) VALUES (?)',
        <Object?>[_atomicSentinel],
      );
      status = 'SYNTHETIC_ATOMIC_INTERRUPTION_SEEDED';
    } else if (phase == 'verify') {
      final row = await database
          .customSelect('SELECT value FROM atomic_restart_probe')
          .getSingle();
      if (row.read<String>('value') != _atomicSentinel) {
        throw StateError('Synthetic interrupted database record mismatch');
      }
      status = 'SYNTHETIC_ATOMIC_INTERRUPTION_RECOVERED';
    }
  } on Object catch (error) {
    status = 'SYNTHETIC_ATOMIC_INTERRUPTION_FAILURE_${error.runtimeType}';
  } finally {
    await coordinator.close();
    if (phase == 'verify') await vault.cleanupSynthetic();
  }
  return status;
}
