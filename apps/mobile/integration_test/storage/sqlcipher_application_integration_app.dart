// Isolated application-boundary integration for C2. Each phase is one real
// Android process launch; no production notification path is touched.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:together/app/application_state.dart';
import 'package:together/app/demo_configuration.dart';
import 'package:together/domain/activity_snapshot.dart';
import 'package:together/domain/planning_models.dart';
import 'package:together/domain/personal_message.dart';
import 'package:together/domain/recorded_actions.dart';
import 'package:together/domain/reminder_models.dart';
import 'package:together/domain/repository_contracts.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/insights/recorded_action_providers.dart';
import 'package:together/features/messages/message_treasury_providers.dart';
import 'package:together/features/scheduling/scheduling_data_providers.dart';
import 'package:together/storage/database_key_vault.dart';
import 'package:together/storage/database_lifecycle.dart';
import 'package:together/storage/database_providers.dart';

const _namespace = 'c3-test-c2-provider-workflow-v1';
const _cleanupOnly = bool.fromEnvironment('C2_APP_CLEANUP_ONLY');
final _time = UtcInstant.fromMicrosecondsSinceEpoch(1_797_062_400_000_000);
final _date = LocalDate(2026, 12, 12);
final _zone = TimeZoneId.parse('Asia/Tehran');
UuidV4 _id(int n) =>
    UuidV4.parse('00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final vault = MethodChannelDatabaseKeyVault.synthetic(namespace: _namespace);
  final container = ProviderContainer(
    overrides: [
      databasePersistenceGateProvider.overrideWithValue(true),
      databaseKeyVaultProvider.overrideWithValue(vault),
      demoSettingsProvider.overrideWithValue(const DemoSettings()),
    ],
  );
  var status = 'C2_APP_INTEGRATION_STARTING';
  try {
    if (_cleanupOnly) {
      await vault.cleanupSynthetic();
      status = 'C2_APP_INTEGRATION_SYNTHETIC_NAMESPACE_CLEAN';
      debugPrint(status);
      runApp(
        MaterialApp(
          home: Scaffold(body: Center(child: Text(status))),
        ),
      );
      return;
    }
    debugPrint('C2_APP_BEFORE_EXISTING_CHECK');
    final lifecycle = container.read(databaseLifecycleProvider.notifier);
    final first = await vaultHasDatabase(vault);
    debugPrint('C2_APP_EXISTING_CHECK:$first');
    final opened = first
        ? await lifecycle.openExisting()
        : await lifecycle.initializeFresh(
            authorization: FreshDatabaseAuthorization.explicitUserApproval,
          );
    if (opened.phase != DatabaseLifecyclePhase.ready) {
      throw StateError('synthetic encrypted store did not open');
    }
    debugPrint('C2_APP_DATABASE_READY');
    final app = container.read(applicationSessionsProvider).sessions;
    debugPrint('C2_APP_SESSIONS_READY');
    final schedule = container.read(schedulingCommandsProvider(app));
    final messages = container.read(messageTreasuryCommandsProvider(app));
    final actions = container.read(recordedActionCommandsProvider(app));
    final plans = await _first(container, planningPlansProvider(app));
    debugPrint('C2_APP_PLANS_READ:${plans.length}');
    final storedMessage = (await _first(
      container,
      messagesProvider(app),
    )).where((m) => m.id == _id(303)).firstOrNull;
    debugPrint('C2_APP_MESSAGES_READ:${storedMessage != null}');

    if (storedMessage == null) {
      await schedule.saveOccasion(
        Occasion(id: _id(300), title: 'Synthetic occasion', date: _date),
      );
      debugPrint('C2_APP_OCCASION_SAVED');
      await schedule.savePlanAggregate(
        plan: MomentPlan(
          id: _id(301),
          title: 'Synthetic plan before edit',
          planType: PlanType.simple,
          scheduleAnchor: PlanScheduleAnchor.occasion(_id(300)),
          createdAt: _time,
          modifiedAt: _time,
        ),
        steps: [
          PlanStep(
            id: _id(302),
            planId: _id(301),
            title: 'Synthetic step before edit',
            isRequired: true,
          ),
        ],
        dependencies: const [],
      );
      debugPrint('C2_APP_PLAN_SAVED');
      await schedule.saveReminder(
        ReminderDefinition(
          id: _id(304),
          title: 'Synthetic reminder before edit',
          trigger: EventReminderTrigger(
            occasionId: _id(300),
            stages: [ReminderTriggerStage(id: 'primary', offsetMinutes: 30)],
          ),
          recurrence: ReminderRecurrenceRule.once(date: _date),
          createdAt: _time,
          modifiedAt: _time,
        ),
      );
      debugPrint('C2_APP_REMINDER_SAVED');
      await schedule.appendOccurrence(
        ReminderOccurrence(
          id: _id(305),
          reminderId: _id(304),
          recurrenceDate: _date,
          stageId: 'primary',
        ),
      );
      debugPrint('C2_APP_OCCURRENCE_SAVED');
      await messages.save(
        PersonalMessage(
          id: _id(303),
          title: 'Synthetic message before edit',
          body: 'Synthetic body.',
          category: MessageCategory.builtIn(
            MessageBuiltInCategory.appreciation,
          ),
          privateNote: null,
          occasionId: _id(300),
          status: MessageStatus.saved,
          createdAt: _time,
          modifiedAt: _time,
        ),
        isNew: true,
      );
      await actions.append(
        RecordedAction(
          id: _id(306),
          occurredAt: _time,
          originalLocalDate: _date,
          timeZoneId: _zone,
          snapshot: ActivitySnapshot(
            activityName: 'Synthetic action',
            categoryCode: ActivityCategoryCode.activityCare,
            contextCodes: [ActivityContextCode.anyTime],
            estimatedDurationMinutes: null,
            requiresPreparation: false,
          ),
          categoryCode: ActivityCategoryCode.activityCare,
          origin: RecordedActionOrigin.planned,
          planStepId: _id(302),
          reminderOccurrenceId: _id(305),
        ),
      );
      status = 'C2_APP_INTEGRATION_SEEDED_RESTART_REQUIRED';
    } else if (storedMessage.title == 'Synthetic message before edit') {
      final plan = plans.singleWhere((p) => p.id == _id(301));
      await schedule.savePlanAggregate(
        plan: MomentPlan(
          id: plan.id,
          title: 'Synthetic plan edited',
          description: 'Edited through application commands.',
          planType: plan.planType,
          scheduleAnchor: plan.scheduleAnchor,
          createdAt: plan.createdAt,
          modifiedAt: _time,
        ),
        steps: [
          PlanStep(
            id: _id(302),
            planId: _id(301),
            title: 'Synthetic step before edit',
            isRequired: true,
          ),
        ],
        dependencies: const [],
      );
      await schedule.saveReminder(
        ReminderDefinition(
          id: _id(304),
          title: 'Synthetic reminder edited',
          trigger: EventReminderTrigger(
            occasionId: _id(300),
            stages: [ReminderTriggerStage(id: 'primary', offsetMinutes: 45)],
          ),
          recurrence: ReminderRecurrenceRule.once(date: _date),
          createdAt: _time,
          modifiedAt: _time,
        ),
      );
      await messages.save(
        storedMessage.copyWith(
          title: 'Synthetic message edited',
          modifiedAt: _time,
        ),
        isNew: false,
      );
      status = 'C2_APP_INTEGRATION_EDITED_RESTART_REQUIRED';
    } else {
      final steps = await _first(
        container,
        planningStepsProvider((app, _id(301))),
      );
      final definitions = await _first(
        container,
        reminderDefinitionsProvider(app),
      );
      final occurrences = await _first(
        container,
        reminderOccurrencesProvider((
          app,
          ReminderOccurrenceQuery(dateRange: RepositoryDateRange(_date, _date)),
        )),
      );
      final history = (await _first(
        container,
        recordedActionHistoryProvider(app),
      )).history!;
      if (storedMessage.title != 'Synthetic message edited' ||
          plans.singleWhere((p) => p.id == _id(301)).title !=
              'Synthetic plan edited' ||
          steps.single.title != 'Synthetic step before edit' ||
          definitions.single.title != 'Synthetic reminder edited' ||
          !occurrences.any((o) => o.id == _id(305)) ||
          !history.effectiveActions.any(
            (a) =>
                a.id == _id(306) &&
                a.planStepId == _id(302) &&
                a.reminderOccurrenceId == _id(305),
          )) {
        throw StateError(
          'application provider recovery or canonical relationship check failed',
        );
      }
      await actions.deleteCorrectionChain(_id(306));
      await schedule.deletePlanAggregate(_id(301));
      await schedule.deleteReminderAndHistory(_id(304));
      await messages.delete(_id(303), _time);
      await schedule.deleteOccasion(_id(300), at: _time);
      container.invalidate(planningPlansProvider(app));
      container.invalidate(reminderDefinitionsProvider(app));
      container.invalidate(messagesProvider(app));
      container.invalidate(recordedActionHistoryProvider(app));
      final remainingPlans = await _first(
        container,
        planningPlansProvider(app),
        skipCachedValue: true,
      );
      final remainingReminders = await _first(
        container,
        reminderDefinitionsProvider(app),
        skipCachedValue: true,
      );
      final remainingMessages = await _first(
        container,
        messagesProvider(app),
        skipCachedValue: true,
      );
      final remainingActions = (await _first(
        container,
        recordedActionHistoryProvider(app),
        skipCachedValue: true,
      )).history!;
      final planRemains = remainingPlans.any((p) => p.id == _id(301));
      final reminderRemains = remainingReminders.any((r) => r.id == _id(304));
      final messageRemains = remainingMessages.any((m) => m.id == _id(303));
      final actionRemains = remainingActions.effectiveActions.any(
        (a) => a.id == _id(306),
      );
      debugPrint(
        'C2_APP_DELETE_READBACK:$planRemains,$reminderRemains,$messageRemains,$actionRemains',
      );
      if (planRemains || reminderRemains || messageRemains || actionRemains) {
        throw StateError(
          'application command deletion was not reflected by read providers',
        );
      }
      status = 'C2_APP_INTEGRATION_VERIFIED_AND_DELETED';
      debugPrint(status);
    }
  } catch (error) {
    debugPrint('C2_APP_INTEGRATION_ERROR:${error.runtimeType}');
    status = 'C2_APP_INTEGRATION_FAILED:${error.runtimeType}';
  } finally {
    container.dispose();
  }
  debugPrint(status);
  runApp(
    MaterialApp(
      home: Scaffold(
        body: Center(child: Text(status, key: const ValueKey('status'))),
      ),
    ),
  );
}

Future<bool> vaultHasDatabase(MethodChannelDatabaseKeyVault vault) async {
  try {
    final lease = await vault.retrieveExisting();
    lease.close();
    return true;
  } on DatabaseKeyVaultException catch (error) {
    if (error.code == DatabaseKeyVaultFailureCode.missingEnvelope) return false;
    rethrow;
  }
}

Future<T> _first<T>(
  ProviderContainer container,
  StreamProvider<T> provider, {
  bool skipCachedValue = false,
}) {
  final completer = Completer<T>();
  var firstNotification = true;
  final subscription = container.listen(provider, (_, next) {
    if (firstNotification) {
      firstNotification = false;
      if (skipCachedValue && next.hasValue) return;
    }
    if (next.hasError && !completer.isCompleted) {
      completer.completeError(next.error!, next.stackTrace);
    } else if (next.hasValue && !completer.isCompleted) {
      completer.complete(next.requireValue);
    }
  }, fireImmediately: true);
  return completer.future
      .timeout(const Duration(seconds: 8))
      .whenComplete(subscription.close);
}
