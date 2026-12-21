// Synthetic-only end-to-end harness for proving repository records across
// real Android process termination. Run each phase as a separate app launch.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:together/domain/activity_definition.dart';
import 'package:together/domain/activity_snapshot.dart';
import 'package:together/domain/availability_models.dart';
import 'package:together/domain/calendar_source.dart';
import 'package:together/domain/canonical_care_models.dart';
import 'package:together/domain/insights_goals.dart';
import 'package:together/domain/inventory_item.dart';
import 'package:together/domain/planning_models.dart';
import 'package:together/domain/personal_message.dart';
import 'package:together/domain/plan_inspiration_link.dart';
import 'package:together/domain/recorded_actions.dart';
import 'package:together/domain/reminder_models.dart';
import 'package:together/domain/repository_contracts.dart';
import 'package:together/domain/saved_idea.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/messages/message_treasury_providers.dart';
import 'package:together/features/messages/message_treasury_session.dart';
import 'package:together/features/scheduling/scheduling_sessions.dart';
import 'package:together/storage/activity_action_repositories.dart';
import 'package:together/storage/care_idea_repositories.dart';
import 'package:together/storage/database_key_vault.dart';
import 'package:together/storage/database_lifecycle.dart';
import 'package:together/storage/message_treasury_repository.dart';
import 'package:together/storage/personal_goal_repository.dart';
import 'package:together/storage/portable_backup_service.dart';
import 'package:together/storage/repository_access.dart';
import 'package:together/storage/scheduling_planning_repositories.dart';
import 'package:together/storage/sqlcipher_database_opener.dart';
import 'package:together/storage/together_foundation_database.dart';

const _phase = String.fromEnvironment('TOGETHER_SYNTHETIC_PERSISTENCE_PHASE');
const _namespace = 'c3-test-domain-restart';
const _c2Phase = String.fromEnvironment('C2_INTEGRATED_LIFECYCLE_PHASE');
const _c2Namespace = 'c3-test-c2-integrated-data-lifecycle-v1';
const _atomicPhase = String.fromEnvironment(
  'TOGETHER_ATOMIC_INTERRUPTION_PHASE',
);
const _atomicNamespace = 'c3-test-atomic-process-interruption';
const _atomicSentinel = 'synthetic-atomic-restart-sentinel';
const _portableRecoveryPhase = String.fromEnvironment(
  'TOGETHER_PORTABLE_RECOVERY_PHASE',
);
const _portableRecoveryNamespace = 'c3-test-portable-recovery-target';
const _portableRecoverySourceNamespace = 'c3-test-portable-recovery-source';
const _portableRecoveryPassphrase = 'synthetic portable recovery passphrase';
final _when = LocalDate(2026, 12, 12);
final _time = UtcInstant.fromMicrosecondsSinceEpoch(1_797_062_400_000_000);
final _zone = TimeZoneId.parse('Asia/Tehran');
UtcInstant _after(Duration duration) =>
    UtcInstant.fromDateTime(_time.toDateTime().add(duration));

UuidV4 _id(int n) =>
    UuidV4.parse('00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final vault = MethodChannelDatabaseKeyVault.synthetic(namespace: _namespace);
  var status = 'SYNTHETIC_PERSISTENCE_INVALID_PHASE';
  if (_c2Phase.isNotEmpty) {
    status = await _runC2LifecyclePhase(_c2Phase);
  } else if (_atomicPhase.isNotEmpty) {
    status = await _runAtomicInterruptionPhase(_atomicPhase);
  } else if (_portableRecoveryPhase.isNotEmpty) {
    status = await _runPortableRecoveryPhase(_portableRecoveryPhase);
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
      final messages = DriftMessageTreasuryRepository(db, access);
      final activityId = _id(100);
      final actionId = _id(101);
      final planId = _id(110);
      final occasionId = _id(111);
      final reminderId = _id(120);
      final inventoryId = _id(130);
      final ideaId = _id(140);
      final deletedIdeaId = _id(141);
      final messageId = _id(150);
      final draftId = _id(151);
      final deletedMessageId = _id(152);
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
        await MessageTreasuryCommands(
          MessageTreasurySession(),
          SchedulingApplicationSession(),
          repository: () => messages,
        ).addCustomCategory(name: 'Tender', id: _id(153));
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
            title: 'Synthetic special plan before edit',
            planType: PlanType.special,
            specialPlanCategory: SpecialPlanCategory.celebration,
            scheduleAnchor: PlanScheduleAnchor.standalone(date: _when),
            createdAt: _time,
            modifiedAt: _time,
          ),
          steps: const [],
          dependencies: const [],
        );
        await messages.save(
          PersonalMessage(
            id: messageId,
            title: 'Synthetic message before edit',
            body: 'Synthetic message content before edit.',
            category: MessageCategory.custom(id: _id(153), name: 'Tender'),
            privateNote: 'Synthetic private note.',
            occasionId: occasionId,
            status: MessageStatus.saved,
            createdAt: _time,
            modifiedAt: _time,
          ),
          isNew: true,
        );
        await messages.save(
          PersonalMessage(
            id: draftId,
            title: 'Synthetic private draft',
            body: '',
            category: MessageCategory.builtIn(
              MessageBuiltInCategory.justBecause,
            ),
            privateNote: null,
            occasionId: null,
            status: MessageStatus.draft,
            createdAt: _time,
            modifiedAt: _time,
          ),
          isNew: true,
        );
        await messages.save(
          PersonalMessage(
            id: deletedMessageId,
            title: null,
            body: 'Synthetic message to delete.',
            category: MessageCategory.builtIn(
              MessageBuiltInCategory.appreciation,
            ),
            privateNote: null,
            occasionId: null,
            status: MessageStatus.saved,
            createdAt: _time,
            modifiedAt: _time,
          ),
          isNew: true,
        );
        await planning.addPlanInspirationLink(
          PlanInspirationLink(
            id: _id(154),
            planId: planId,
            source: PlanInspirationSource.message,
            sourceId: messageId,
            linkedAt: _time,
          ),
        );
        await planning.addPlanInspirationLink(
          PlanInspirationLink(
            id: _id(155),
            planId: planId,
            source: PlanInspirationSource.message,
            sourceId: deletedMessageId,
            linkedAt: _time,
          ),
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
            specialPlanCategory: foundPlan.specialPlanCategory,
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
        operation = 'edit_message';
        final foundMessage = await messages.findById(messageId);
        if (foundMessage == null) {
          throw StateError('Message absent before edit');
        }
        final messageCommands = MessageTreasuryCommands(
          MessageTreasurySession(),
          SchedulingApplicationSession(),
          repository: () => messages,
        );
        await messageCommands.save(
          foundMessage.copyWith(
            title: 'Synthetic message after edit',
            body: 'Synthetic message content after edit.',
            privateNote: 'Edited synthetic private note.',
            modifiedAt: _after(const Duration(minutes: 5)),
          ),
          isNew: false,
        );
        await messageCommands.markSent(
          messageId,
          _after(const Duration(minutes: 6)),
          completePendingReminders: false,
        );
        await messageCommands.undoSent(
          messageId,
          _after(const Duration(minutes: 6, seconds: 30)),
        );
        await messageCommands.markSent(
          messageId,
          _after(const Duration(minutes: 6, seconds: 45)),
          completePendingReminders: false,
        );
        await messageCommands.archive(
          messageId,
          _after(const Duration(minutes: 7)),
          cancelPendingReminders: false,
        );
        await messageCommands.restore(
          messageId,
          _after(const Duration(minutes: 7, seconds: 30)),
        );
        await messageCommands.archive(
          messageId,
          _after(const Duration(minutes: 8)),
          cancelPendingReminders: false,
        );
        await messageCommands.delete(
          deletedMessageId,
          _after(const Duration(minutes: 9)),
        );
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
        final foundMessage = await messages.findById(messageId);
        final foundDraft = await messages.findById(draftId);
        final inspirationLinks = await planning
            .watchPlanInspirationLinks(planId)
            .first;
        if (await activities.findById(activityId) == null ||
            foundAction == null ||
            foundOccasion == null ||
            foundPlan?.title != 'Synthetic plan after edit' ||
            foundReminder?.title != 'Synthetic reminder after edit' ||
            foundItem?.quantity != 5 ||
            foundIdea?.title != 'Synthetic saved idea after edit' ||
            await ideas.findById(deletedIdeaId) != null ||
            foundMessage?.id != messageId ||
            foundMessage?.title != 'Synthetic message after edit' ||
            foundMessage?.body != 'Synthetic message content after edit.' ||
            foundMessage?.privateNote != 'Edited synthetic private note.' ||
            foundMessage?.category.id != _id(153).value ||
            foundMessage?.category.name != 'Tender' ||
            foundMessage?.createdAt != _time ||
            foundMessage?.status != MessageStatus.archived ||
            foundMessage?.sentAt !=
                _after(const Duration(minutes: 6, seconds: 45)) ||
            foundMessage?.archivedFromStatus != MessageStatus.saved ||
            foundDraft?.status != MessageStatus.draft ||
            foundDraft?.title != 'Synthetic private draft' ||
            await messages.findById(deletedMessageId) != null ||
            inspirationLinks.length != 2 ||
            !inspirationLinks.any((link) => link.sourceId == messageId) ||
            !inspirationLinks.any(
              (link) => link.sourceId == deletedMessageId,
            )) {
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

Future<String> _runC2LifecyclePhase(String phase) async {
  final vault = MethodChannelDatabaseKeyVault.synthetic(
    namespace: _c2Namespace,
  );
  if (phase == 'cleanup') {
    await vault.cleanupSynthetic();
    return 'C2_LIFECYCLE_CLEANUP_PASS';
  }

  var operation = 'open';
  final coordinator = DatabaseLifecycleCoordinator(
    persistenceEnabled: true,
    keyVault: vault,
    opener: SqlCipherDatabaseOpener(),
  );
  try {
    final state = phase == 'seed'
        ? await coordinator.initializeFresh(
            authorization: FreshDatabaseAuthorization.explicitUserApproval,
          )
        : await coordinator.openExisting();
    if (state.phase != DatabaseLifecyclePhase.ready) {
      throw StateError('Synthetic database did not open');
    }
    final database = state.database! as TogetherFoundationDatabase;
    final access = RepositoryAccessGuard(
      persistenceEnabled: () => true,
      lifecyclePhase: () => coordinator.state.phase,
    );
    final activities = DriftActivityRepository(database, access);
    final actions = DriftRecordedActionRepository(database, access);
    final partners = DriftPartnerPreferenceRepository(database, access);
    final cycles = DriftCycleDataRepository(database, access);
    final inventory = DriftCareInventoryRepository(database, access);
    final ideas = DriftSavedIdeaRepository(database, access);
    final reminders = DriftReminderRepository(database, access, actions);
    final planning = DriftPlanningRepository(database, access, actions);
    final availability = DriftAvailabilityRepository(database, access);
    final sources = DriftCalendarSourceRepository(database, access);
    final goals = DriftPersonalGoalRepository(database, access, actions);
    final messages = DriftMessageTreasuryRepository(database, access);

    final activityId = _id(201);
    final actionId = _id(202);
    final deletedActionId = _id(203);
    final preferenceId = _id(210);
    final consentGrantId = _id(220);
    final consentWithdrawalId = _id(221);
    final cycleRecordId = _id(222);
    final inventoryId = _id(230);
    final deletedInventoryId = _id(231);
    final ideaId = _id(240);
    final deletedIdeaId = _id(241);
    final reminderId = _id(250);
    final deletedReminderId = _id(251);
    final occurrenceId = _id(252);
    final deletedOccurrenceId = _id(253);
    final planId = _id(260);
    final deletedPlanId = _id(261);
    final occasionId = _id(262);
    final deletedOccasionId = _id(263);
    final ruleId = _id(270);
    final deletedRuleId = _id(271);
    final exceptionId = _id(272);
    final deletedExceptionId = _id(273);
    final commitmentId = _id(274);
    final deletedCommitmentId = _id(275);
    final sourceId = _id(280);
    final goalId = _id(290);
    final deletedGoalId = _id(291);
    final messageId = _id(300);
    final deletedMessageId = _id(301);
    final customCategoryId = _id(302);

    final activity = ActivityDefinition(
      id: activityId,
      name: 'C2 synthetic shared activity',
      categoryCode: ActivityCategoryCode.activityCare,
      careCategoryCode: ActivityCategoryCode.careQualityTime,
      contextCodes: [ActivityContextCode.anyTime],
      createdAt: _time,
      modifiedAt: _time,
    );
    final keptPlan = MomentPlan(
      id: planId,
      title: 'C2 synthetic retained plan',
      planType: PlanType.special,
      specialPlanCategory: SpecialPlanCategory.celebration,
      scheduleAnchor: PlanScheduleAnchor.standalone(date: _when),
      createdAt: _time,
      modifiedAt: _time,
    );

    if (phase == 'seed') {
      operation = 'seed_plan';
      await planning.savePlanAggregate(
        plan: keptPlan,
        steps: const [],
        dependencies: const [],
      );
      await planning.savePlanAggregate(
        plan: MomentPlan(
          id: deletedPlanId,
          title: 'C2 synthetic plan to delete',
          planType: PlanType.simple,
          scheduleAnchor: PlanScheduleAnchor.standalone(date: _when),
          createdAt: _time,
          modifiedAt: _time,
        ),
        steps: const [],
        dependencies: const [],
      );
      await planning.saveOccasion(
        Occasion(
          id: occasionId,
          title: 'C2 synthetic retained occasion',
          date: _when,
        ),
      );
      await planning.saveOccasion(
        Occasion(
          id: deletedOccasionId,
          title: 'C2 synthetic occasion to delete',
          date: _when,
        ),
      );
      await activities.save(activity);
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
      await actions.append(
        RecordedAction(
          id: deletedActionId,
          occurredAt: _after(const Duration(minutes: 1)),
          originalLocalDate: _when,
          timeZoneId: _zone,
          snapshot: ActivitySnapshot.fromDefinition(activity),
          categoryCode: activity.categoryCode,
          origin: RecordedActionOrigin.selfInitiated,
          activityDefinitionId: activityId,
        ),
      );
      await actions.append(
        RecordedAction(
          id: _id(204),
          occurredAt: _after(const Duration(minutes: 2)),
          originalLocalDate: _when,
          timeZoneId: _zone,
          snapshot: ActivitySnapshot.fromDefinition(activity),
          categoryCode: activity.categoryCode,
          origin: RecordedActionOrigin.selfInitiated,
          activityDefinitionId: activityId,
          correctionOfId: deletedActionId,
        ),
      );

      operation = 'seed_partner_preferences';
      await partners.save(
        PartnerPreference(
          id: preferenceId,
          title: 'C2 synthetic preference',
          type: PartnerPreferenceType.like,
          categoryCode: ActivityCategoryCode.careQualityTime,
          contextCodes: [ActivityContextCode.everydayCare],
          authoredBy: PreferenceAuthor.user,
          provenance: PreferenceProvenance.explicit,
          createdAt: _time,
          modifiedAt: _time,
        ),
      );
      await partners.save(
        PartnerPreference(
          id: _id(211),
          title: 'C2 synthetic independent preference',
          type: PartnerPreferenceType.boundary,
          categoryCode: ActivityCategoryCode.careComfort,
          contextCodes: [ActivityContextCode.anyTime],
          authoredBy: PreferenceAuthor.user,
          provenance: PreferenceProvenance.explicit,
          createdAt: _time,
          modifiedAt: _time,
        ),
      );

      operation = 'seed_cycle';
      await cycles.appendConsentGrant(
        CycleConsentEvent(
          id: consentGrantId,
          action: CycleConsentAction.granted,
          occurredAt: _time,
          sequence: 0,
          consentVersion: 'c2-synthetic-v1',
          provenance: ConsentProvenance.explicitAgreement,
        ),
      );
      await cycles.saveTrackingSettings(
        CycleTrackingSettings(trackingEnabled: true, privacyConcealed: true),
      );
      await cycles.saveRecord(
        CycleRecord(
          id: cycleRecordId,
          startDate: _when,
          endDate: LocalDate(2026, 12, 14),
          consentEventId: consentGrantId,
          notes: 'C2 synthetic Cycle note',
          createdAt: _time,
          modifiedAt: _time,
        ),
      );

      operation = 'seed_inventory_ideas';
      await inventory.save(
        InventoryItem(
          id: inventoryId,
          name: 'C2 synthetic retained inventory',
          categoryCode: ActivityCategoryCode('care.quality_time'),
          quantity: 3,
          minimumQuantity: 1,
          unitCode: 'custom.synthetic',
          createdAt: _time,
          modifiedAt: _time,
        ),
      );
      await inventory.save(
        InventoryItem(
          id: deletedInventoryId,
          name: 'C2 synthetic inventory to delete',
          categoryCode: ActivityCategoryCode('care.quality_time'),
          quantity: 1,
          minimumQuantity: 0,
          unitCode: 'custom.synthetic',
          createdAt: _time,
          modifiedAt: _time,
        ),
      );
      await ideas.save(
        SavedIdea(
          id: ideaId,
          title: 'C2 synthetic retained idea',
          type: SavedIdeaType.activity,
          createdAt: _time,
          modifiedAt: _time,
        ),
      );
      await ideas.save(
        SavedIdea(
          id: deletedIdeaId,
          title: 'C2 synthetic idea to delete',
          type: SavedIdeaType.activity,
          createdAt: _time,
          modifiedAt: _time,
        ),
      );

      operation = 'seed_reminders';
      final trigger = HabitReminderTrigger(
        minimumIntervalDays: 2,
        maximumIntervalDays: 10,
      );
      for (final id in [reminderId, deletedReminderId]) {
        await reminders.saveDefinition(
          ReminderDefinition(
            id: id,
            title: id == reminderId
                ? 'C2 synthetic retained reminder'
                : 'C2 synthetic reminder to delete',
            trigger: trigger,
            recurrence: ReminderRecurrenceRule.once(date: _when),
            createdAt: _time,
            modifiedAt: _time,
          ),
        );
      }
      await reminders.appendOccurrence(
        ReminderOccurrence(
          id: occurrenceId,
          reminderId: reminderId,
          recurrenceDate: _when,
          stageId: 'main',
        ),
      );
      await reminders.appendOutcomeRevision(
        ReminderOutcomeRevision(
          id: _id(254),
          occurrenceId: occurrenceId,
          outcome: ReminderOutcome.followedThrough,
          recordedAt: _time,
        ),
      );
      await reminders.appendOccurrence(
        ReminderOccurrence(
          id: deletedOccurrenceId,
          reminderId: deletedReminderId,
          recurrenceDate: _when,
          stageId: 'main',
        ),
      );
      await reminders.appendOutcomeRevision(
        ReminderOutcomeRevision(
          id: _id(255),
          occurrenceId: deletedOccurrenceId,
          outcome: ReminderOutcome.notFollowedThrough,
          recordedAt: _time,
        ),
      );

      operation = 'seed_availability_calendar_goal';
      await availability.saveRule(
        AvailabilityRule(
          id: ruleId,
          subject: AvailabilitySubject.user,
          provenance: AvailabilityProvenance.userEntered,
          weekdays: const [DateTime.monday],
          startTime: LocalTime(9, 0),
          endTime: LocalTime(17, 0),
          timeZoneId: _zone,
        ),
      );
      await availability.saveRule(
        AvailabilityRule(
          id: deletedRuleId,
          subject: AvailabilitySubject.user,
          provenance: AvailabilityProvenance.userEntered,
          weekdays: const [DateTime.tuesday],
          startTime: LocalTime(9, 0),
          endTime: LocalTime(17, 0),
          timeZoneId: _zone,
        ),
      );
      await availability.saveException(
        AvailabilityException(
          id: exceptionId,
          subject: AvailabilitySubject.user,
          provenance: AvailabilityProvenance.userEntered,
          date: _when,
          isAvailable: false,
        ),
      );
      await availability.saveException(
        AvailabilityException(
          id: deletedExceptionId,
          subject: AvailabilitySubject.user,
          provenance: AvailabilityProvenance.userEntered,
          date: _when,
          isAvailable: false,
          startTime: LocalTime(10, 0),
          endTime: LocalTime(11, 0),
        ),
      );
      await availability.saveCommitment(
        KnownCommitment(
          id: commitmentId,
          subject: AvailabilitySubject.user,
          provenance: AvailabilityProvenance.userEntered,
          date: _when,
          startTime: LocalTime(12, 0),
          endTime: LocalTime(13, 0),
          timeZoneId: _zone,
        ),
      );
      await availability.saveCommitment(
        KnownCommitment(
          id: deletedCommitmentId,
          subject: AvailabilitySubject.user,
          provenance: AvailabilityProvenance.userEntered,
          date: _when,
          startTime: LocalTime(14, 0),
          endTime: LocalTime(15, 0),
          timeZoneId: _zone,
        ),
      );
      await sources.save(
        CalendarSourceConfiguration(
          id: sourceId,
          providerId: 'synthetic-provider',
          accountScope: 'synthetic-account',
          providerCalendarId: 'synthetic-calendar',
          displayName: 'C2 synthetic calendar source',
          enabled: true,
        ),
      );
      await goals.save(
        PersonalGoal(
          id: goalId,
          title: 'C2 synthetic retained goal',
          targetCount: 2,
          frequency: InsightsGoalFrequency.weekly,
          createdAt: _time,
        ),
      );
      await goals.save(
        PersonalGoal(
          id: deletedGoalId,
          title: 'C2 synthetic goal to delete',
          targetCount: 1,
          frequency: InsightsGoalFrequency.monthly,
          createdAt: _time,
        ),
      );

      operation = 'seed_messages';
      await messages.saveCustomCategory(
        MessageCategory.custom(id: customCategoryId, name: 'C2 synthetic'),
      );
      await messages.save(
        PersonalMessage(
          id: messageId,
          title: 'C2 synthetic retained message',
          body: 'C2 synthetic message body',
          category: MessageCategory.custom(
            id: customCategoryId,
            name: 'C2 synthetic',
          ),
          privateNote: 'C2 synthetic private note',
          occasionId: null,
          status: MessageStatus.saved,
          createdAt: _time,
          modifiedAt: _time,
        ),
        isNew: true,
      );
      await messages.save(
        PersonalMessage(
          id: deletedMessageId,
          title: 'C2 synthetic message to delete',
          body: 'C2 synthetic message body to delete',
          category: MessageCategory.builtIn(
            MessageBuiltInCategory.appreciation,
          ),
          privateNote: null,
          occasionId: null,
          status: MessageStatus.saved,
          createdAt: _time,
          modifiedAt: _time,
        ),
        isNew: true,
      );
      await planning.addPlanInspirationLink(
        PlanInspirationLink(
          id: _id(303),
          planId: planId,
          source: PlanInspirationSource.message,
          sourceId: deletedMessageId,
          linkedAt: _time,
        ),
      );
      await _assertC2ForeignKeys(database, operation);
      return 'C2_LIFECYCLE_SEED_PASS';
    }

    if (phase == 'mutate') {
      operation = 'delete_action_chain';
      await actions.deleteCorrectionChain(_id(204));
      await _assertC2ForeignKeys(database, operation);
      operation = 'delete_activity_definition';
      await activities.deleteById(activityId);
      await _assertC2ForeignKeys(database, operation);
      operation = 'delete_partner_preference';
      await partners.delete(preferenceId);
      await _assertC2ForeignKeys(database, operation);

      operation = 'withdraw_cycle_consent';
      await cycles.withdrawConsent(
        CycleConsentEvent(
          id: consentWithdrawalId,
          action: CycleConsentAction.withdrawn,
          occurredAt: _after(const Duration(minutes: 1)),
          sequence: 1,
        ),
      );
      final withdrawnCycle = await cycles.load();
      if (withdrawnCycle.settings.trackingEnabled ||
          withdrawnCycle.records.single.id != cycleRecordId ||
          withdrawnCycle.records.single.consentEventId != consentGrantId ||
          !withdrawnCycle.records.single.wasRecordedUnder(
            withdrawnCycle.consentHistory,
          )) {
        throw StateError('Synthetic Cycle withdrawal mismatch');
      }
      await _assertC2ForeignKeys(database, operation);
      operation = 'delete_cycle_history';
      await cycles.deleteCycleHistory();
      final historyDeletedCycle = await cycles.load();
      if (historyDeletedCycle.records.isNotEmpty ||
          historyDeletedCycle.consentHistory.ordered.length != 2 ||
          historyDeletedCycle.settings.trackingEnabled ||
          !historyDeletedCycle.settings.privacyConcealed) {
        throw StateError('Synthetic Cycle history deletion mismatch');
      }
      await _assertC2ForeignKeys(database, operation);

      operation = 'delete_inventory_item';
      await inventory.delete(deletedInventoryId);
      await _assertC2ForeignKeys(database, operation);
      operation = 'retain_inventory_item';
      await inventory.save(
        InventoryItem(
          id: inventoryId,
          name: 'C2 synthetic retained inventory',
          categoryCode: ActivityCategoryCode('care.quality_time'),
          quantity: 5,
          minimumQuantity: 1,
          unitCode: 'custom.synthetic',
          createdAt: _time,
          modifiedAt: _after(const Duration(minutes: 2)),
        ),
      );
      await _assertC2ForeignKeys(database, operation);
      operation = 'delete_saved_idea';
      await ideas.delete(deletedIdeaId);
      await _assertC2ForeignKeys(database, operation);

      operation = 'retain_reminder_history';
      await reminders.disableDefinition(reminderId);
      await _assertC2ForeignKeys(database, operation);
      operation = 'delete_reminder_history';
      await reminders.deleteReminderAndHistory(deletedReminderId);
      await _assertC2ForeignKeys(database, operation);

      operation = 'delete_plan_and_occasion';
      await planning.deletePlanAggregate(deletedPlanId);
      await _assertC2ForeignKeys(database, operation);
      operation = 'delete_occasion';
      await planning.deleteOccasion(deletedOccasionId);
      await _assertC2ForeignKeys(database, operation);

      operation = 'delete_availability_inputs';
      await availability.deleteRule(deletedRuleId);
      await _assertC2ForeignKeys(database, operation);
      await availability.deleteException(deletedExceptionId);
      await _assertC2ForeignKeys(database, operation);
      await availability.deleteCommitment(deletedCommitmentId);
      await _assertC2ForeignKeys(database, operation);
      operation = 'mark_calendar_source_removed';
      await sources.markRemoved(sourceId);
      await _assertC2ForeignKeys(database, operation);

      operation = 'delete_personal_goal';
      await goals.delete(deletedGoalId);
      await _assertC2ForeignKeys(database, operation);
      operation = 'delete_personal_message';
      await messages.delete(deletedMessageId);
      await _assertC2ForeignKeys(database, operation);
      return 'C2_LIFECYCLE_MUTATE_PASS';
    }

    if (phase == 'verify') {
      operation = 'verify_restart_state';
      final action = await actions.findEffectiveForAnyVersionId(actionId);
      final history = await actions.findCorrectionHistory(actionId);
      final cycle = await cycles.load();
      final retainedInventory = await inventory.findById(inventoryId);
      final idea = await ideas.findById(ideaId);
      final reminder = await reminders.findDefinition(reminderId);
      final retainedOccurrence = await reminders.findOccurrence(occurrenceId);
      final retainedOutcome = await reminders.findOutcomeHistory(occurrenceId);
      final availabilityState = await availability.loadConfiguration();
      final source = await sources.findById(sourceId);
      final retainedGoal = await goals.findById(goalId);
      final categoryRows = await messages.watchCustomCategories().first;
      final planLinks = await planning.watchPlanInspirationLinks(planId).first;
      final retainedPreference = await partners.findById(_id(211));
      if (action == null ||
          action.snapshot.activityName != 'C2 synthetic shared activity' ||
          action.activityDefinitionId != activityId ||
          history == null ||
          await actions.findEffectiveForAnyVersionId(deletedActionId) != null ||
          await actions.findEffectiveForAnyVersionId(_id(204)) != null ||
          await activities.findById(activityId) != null ||
          await partners.findById(preferenceId) != null ||
          retainedPreference?.title != 'C2 synthetic independent preference' ||
          cycle.records.isNotEmpty ||
          cycle.consentHistory.ordered.length != 2 ||
          cycle.settings.trackingEnabled ||
          !cycle.settings.privacyConcealed ||
          retainedInventory?.quantity != 5 ||
          await inventory.findById(deletedInventoryId) != null ||
          idea == null ||
          await ideas.findById(deletedIdeaId) != null ||
          reminder?.enabled != false ||
          retainedOccurrence == null ||
          retainedOutcome?.revisions.single.outcome !=
              ReminderOutcome.followedThrough ||
          await reminders.findDefinition(deletedReminderId) != null ||
          await reminders.findOccurrence(deletedOccurrenceId) != null ||
          await reminders.findOutcomeHistory(deletedOccurrenceId) != null ||
          await planning.findPlan(planId) == null ||
          await planning.findPlan(deletedPlanId) != null ||
          await planning.findOccasion(occasionId) == null ||
          await planning.findOccasion(deletedOccasionId) != null ||
          availabilityState.rules.length != 1 ||
          availabilityState.rules.single.id != ruleId ||
          availabilityState.exceptions.length != 1 ||
          availabilityState.exceptions.single.id != exceptionId ||
          availabilityState.commitments.length != 1 ||
          availabilityState.commitments.single.id != commitmentId ||
          source?.state != CalendarSourceState.removed ||
          source?.enabled != false ||
          retainedGoal == null ||
          await goals.findById(deletedGoalId) != null ||
          await messages.findById(messageId) == null ||
          await messages.findById(deletedMessageId) != null ||
          !categoryRows
              .map((value) => value.id)
              .contains(customCategoryId.value) ||
          planLinks.length != 1 ||
          planLinks.single.sourceId != deletedMessageId) {
        throw StateError('Synthetic lifecycle state mismatch');
      }
      await _assertC2ForeignKeys(database, operation);

      operation = 'delete_all_cycle_data';
      await cycles.appendConsentGrant(
        CycleConsentEvent(
          id: _id(223),
          action: CycleConsentAction.granted,
          occurredAt: _after(const Duration(minutes: 2)),
          sequence: 2,
          consentVersion: 'c2-synthetic-v2',
          provenance: ConsentProvenance.explicitAgreement,
        ),
      );
      await cycles.saveTrackingSettings(
        CycleTrackingSettings(trackingEnabled: true, privacyConcealed: true),
      );
      await cycles.saveRecord(
        CycleRecord(
          id: _id(224),
          startDate: LocalDate(2026, 12, 15),
          consentEventId: _id(223),
          createdAt: _after(const Duration(minutes: 3)),
          modifiedAt: _after(const Duration(minutes: 3)),
        ),
      );
      await cycles.deleteAllCycleData();
      final clearedCycle = await cycles.load();
      if (clearedCycle.records.isNotEmpty ||
          clearedCycle.consentHistory.ordered.isNotEmpty ||
          clearedCycle.settings.trackingEnabled ||
          clearedCycle.settings.privacyConcealed) {
        throw StateError('Synthetic full Cycle deletion mismatch');
      }
      await _assertC2ForeignKeys(database, operation);

      final lease = await vault.retrieveExisting();
      final databasePath = lease.databasePath;
      lease.close();
      final artifacts = <String>[
        databasePath,
        '$databasePath-wal',
        '$databasePath-shm',
        '$databasePath-journal',
        '$databasePath-mj',
        '${File(databasePath).parent.path}/database-key-envelope.v1',
        '${File(databasePath).parent.path}/database-key-envelope.v1.bak',
        '${File(databasePath).parent.path}/database-key-envelope.v1.new',
      ];
      await coordinator.close();
      await vault.cleanupSynthetic();
      if (artifacts.any((path) => File(path).existsSync()) ||
          File(databasePath).parent.existsSync()) {
        throw StateError('Synthetic lifecycle artifacts remain after cleanup');
      }
      return 'C2_LIFECYCLE_RESTART_CLEANUP_PASS';
    }

    throw StateError('Unknown synthetic lifecycle phase');
  } on RepositoryFailure catch (error) {
    await coordinator.close();
    return 'C2_LIFECYCLE_FAILURE_${operation}_${error.code.name}';
  } on DatabaseKeyVaultException catch (error) {
    await coordinator.close();
    return 'C2_LIFECYCLE_FAILURE_${operation}_${error.code.name}';
  } on DatabaseOpenException catch (error) {
    await coordinator.close();
    return 'C2_LIFECYCLE_FAILURE_${operation}_${error.failureCode.name}';
  } on Object catch (error) {
    await coordinator.close();
    return 'C2_LIFECYCLE_FAILURE_${operation}_${error.runtimeType}';
  }
}

Future<void> _assertC2ForeignKeys(
  TogetherFoundationDatabase database,
  String operation,
) async {
  final violations = await database
      .customSelect('PRAGMA foreign_key_check')
      .get();
  if (violations.isNotEmpty) {
    throw StateError('Synthetic referential integrity failed after $operation');
  }
}

Future<String> _runPortableRecoveryPhase(String phase) async {
  final targetVault = MethodChannelDatabaseKeyVault.synthetic(
    namespace: _portableRecoveryNamespace,
  );
  final sourceVault = MethodChannelDatabaseKeyVault.synthetic(
    namespace: _portableRecoverySourceNamespace,
  );
  final opener = SqlCipherDatabaseOpener();
  final target = DatabaseLifecycleCoordinator(
    persistenceEnabled: true,
    keyVault: targetVault,
    opener: opener,
  );
  final source = DatabaseLifecycleCoordinator(
    persistenceEnabled: true,
    keyVault: sourceVault,
    opener: opener,
  );

  try {
    if (phase == 'prepare') {
      await targetVault.cleanupSynthetic();
      await sourceVault.cleanupSynthetic();
      final targetState = await target.initializeFresh(
        authorization: FreshDatabaseAuthorization.explicitUserApproval,
      );
      final sourceState = await source.initializeFresh(
        authorization: FreshDatabaseAuthorization.explicitUserApproval,
      );
      if (targetState.phase != DatabaseLifecyclePhase.ready ||
          sourceState.phase != DatabaseLifecyclePhase.ready) {
        return 'SYNTHETIC_PORTABLE_RECOVERY_FAILURE_INITIALIZE';
      }
      final targetDatabase =
          targetState.database! as TogetherFoundationDatabase;
      final sourceDatabase =
          sourceState.database! as TogetherFoundationDatabase;
      await _seedPortableRecoveryFixture(
        targetDatabase,
        idBase: 820,
        recordTitle: 'synthetic preserved target record',
      );
      await _seedPortableRecoveryFixture(
        sourceDatabase,
        idBase: 810,
        recordTitle: 'synthetic staged source record',
      );

      final sourceService = PortableBackupService(
        persistenceEnabled: true,
        lifecycleState: () => source.state,
        closeDatabase: source.close,
        openExisting: source.openExisting,
        keyVault: sourceVault,
        opener: opener,
      );
      final archive = await sourceService.createBackup(
        _portableRecoveryPassphrase,
      );
      await target.close();
      final targetLease = await targetVault.retrieveExisting();
      final databasePath = targetLease.databasePath;
      try {
        await opener.stagePortableRestore(
          archive,
          _portableRecoveryPassphrase,
          targetLease,
          '$databasePath.restore-new',
          '$databasePath.restore-source-process-test',
        );
      } finally {
        targetLease.close();
        archive.fillRange(0, archive.length, 0);
      }
      await source.close();
      await File(databasePath).rename('$databasePath.restore-old');
      if (!await File('$databasePath.restore-new').exists()) {
        return 'SYNTHETIC_PORTABLE_RECOVERY_FAILURE_STAGE_MISSING';
      }
      await sourceVault.cleanupSynthetic();
      return 'SYNTHETIC_PORTABLE_RECOVERY_READY';
    }

    if (phase == 'verify') {
      final lease = await targetVault.retrieveExisting();
      final databasePath = lease.databasePath;
      lease.close();
      final state = await target.openExisting();
      if (state.phase != DatabaseLifecyclePhase.ready) {
        return 'SYNTHETIC_PORTABLE_RECOVERY_FAILURE_OPEN';
      }
      final database = state.database! as TogetherFoundationDatabase;
      final record = await database
          .customSelect(
            "SELECT title FROM synthetic_backup_recovery_probe WHERE id = 'preserved'",
          )
          .getSingle();
      final planning = DriftPlanningRepository(
        database,
        RepositoryAccessGuard(
          persistenceEnabled: () => true,
          lifecyclePhase: () => target.state.phase,
        ),
        DriftRecordedActionRepository(
          database,
          RepositoryAccessGuard(
            persistenceEnabled: () => true,
            lifecyclePhase: () => target.state.phase,
          ),
        ),
      );
      final messageRepository = DriftMessageTreasuryRepository(
        database,
        RepositoryAccessGuard(
          persistenceEnabled: () => true,
          lifecyclePhase: () => target.state.phase,
        ),
      );
      final links = await planning.watchPlanInspirationLinks(_id(820)).first;
      final plan = await planning.findPlan(_id(820));
      final message = await messageRepository.findById(_id(821));
      final recovered =
          record.read<String>('title') == 'synthetic preserved target record' &&
          plan?.title == 'synthetic target linked plan' &&
          message?.body == 'synthetic target linked message' &&
          links.length == 1 &&
          links.single.sourceId == _id(821);
      final oldBackup = File('$databasePath.restore-old');
      final stagedBackup = File('$databasePath.restore-new');
      await target.close();
      if (!recovered ||
          await oldBackup.exists() ||
          await stagedBackup.exists()) {
        return 'SYNTHETIC_PORTABLE_RECOVERY_FAILURE_VERIFY';
      }
      await targetVault.cleanupSynthetic();
      await sourceVault.cleanupSynthetic();
      return 'SYNTHETIC_PORTABLE_RECOVERY_PASS';
    }
    return 'SYNTHETIC_PORTABLE_RECOVERY_INVALID_PHASE';
  } on Object catch (error) {
    await target.close();
    await source.close();
    return 'SYNTHETIC_PORTABLE_RECOVERY_FAILURE_${error.runtimeType}';
  } finally {
    await target.close();
    await source.close();
  }
}

Future<void> _seedPortableRecoveryFixture(
  TogetherFoundationDatabase database, {
  required int idBase,
  required String recordTitle,
}) async {
  final access = RepositoryAccessGuard(
    persistenceEnabled: () => true,
    lifecyclePhase: () => DatabaseLifecyclePhase.ready,
  );
  final actions = DriftRecordedActionRepository(database, access);
  final planning = DriftPlanningRepository(database, access, actions);
  final messages = DriftMessageTreasuryRepository(database, access);
  final planId = _id(idBase);
  final messageId = _id(idBase + 1);
  await database.customStatement(
    'CREATE TABLE synthetic_backup_recovery_probe('
    'id TEXT PRIMARY KEY, title TEXT NOT NULL)',
  );
  await database.customStatement(
    'INSERT INTO synthetic_backup_recovery_probe VALUES (?, ?)',
    <Object?>[idBase == 820 ? 'preserved' : 'replacement', recordTitle],
  );
  await planning.savePlanAggregate(
    plan: MomentPlan(
      id: planId,
      title: idBase == 820
          ? 'synthetic target linked plan'
          : 'synthetic source linked plan',
      planType: PlanType.special,
      specialPlanCategory: SpecialPlanCategory.celebration,
      scheduleAnchor: PlanScheduleAnchor.standalone(date: _when),
      createdAt: _time,
      modifiedAt: _time,
    ),
    steps: const [],
    dependencies: const [],
  );
  await messages.save(
    PersonalMessage(
      id: messageId,
      title: 'Synthetic linked message',
      body: idBase == 820
          ? 'synthetic target linked message'
          : 'synthetic source linked message',
      category: MessageCategory.builtIn(MessageBuiltInCategory.justBecause),
      privateNote: null,
      occasionId: null,
      status: MessageStatus.saved,
      createdAt: _time,
      modifiedAt: _time,
    ),
    isNew: true,
  );
  await planning.addPlanInspirationLink(
    PlanInspirationLink(
      id: _id(idBase + 2),
      planId: planId,
      source: PlanInspirationSource.message,
      sourceId: messageId,
      linkedAt: _time,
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
