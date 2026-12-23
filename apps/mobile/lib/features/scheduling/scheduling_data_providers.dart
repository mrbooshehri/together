import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/application_state.dart';
import '../care/cycle_data_providers.dart';
import '../../domain/availability_models.dart';
import '../../domain/calendar_source.dart';
import '../../domain/planning_models.dart';
import '../../domain/plan_inspiration_link.dart';
import '../../domain/planning_budget.dart';
import '../../domain/message_reminder.dart';
import '../../domain/reminder_models.dart';
import '../../domain/reminder_reconciliation.dart';
import '../../domain/repository_contracts.dart';
import '../../domain/value_types.dart';
import '../../storage/database_providers.dart';
import '../../storage/repository_providers.dart';
import 'scheduling_sessions.dart';
import 'reminder_notification_reconciliation.dart';
import 'reminder_notification_scheduler.dart';

final planningPlansProvider =
    StreamProvider.family<List<MomentPlan>, ApplicationSessions>((ref, app) {
      if (_useSession(ref, app)) {
        return app.scheduling.watchPlans(MomentPlanQuery());
      }
      return ref
          .watch(planningRepositoryProvider)
          .watchPlans(MomentPlanQuery());
    });

final planningInspirationLinksProvider =
    StreamProvider.family<
      List<PlanInspirationLink>,
      (ApplicationSessions, UuidV4)
    >((ref, key) {
      if (_useSession(ref, key.$1)) {
        return key.$1.scheduling.watchPlanInspirationLinks(key.$2);
      }
      return ref
          .watch(planningRepositoryProvider)
          .watchPlanInspirationLinks(key.$2);
    });

final planningStepsProvider =
    StreamProvider.family<List<PlanStep>, (ApplicationSessions, UuidV4)>((
      ref,
      key,
    ) {
      if (_useSession(ref, key.$1)) {
        return key.$1.scheduling.watchSteps(key.$2);
      }
      return ref.watch(planningRepositoryProvider).watchSteps(key.$2);
    });

final planningDependenciesProvider =
    StreamProvider.family<
      List<PlanStepDependency>,
      (ApplicationSessions, UuidV4)
    >((ref, key) {
      if (_useSession(ref, key.$1)) {
        return key.$1.scheduling.watchDependenciesForPlan(key.$2);
      }
      return ref
          .watch(planningRepositoryProvider)
          .watchDependenciesForPlan(key.$2);
    });

final planningMilestonesProvider =
    StreamProvider.family<List<PlanMilestone>, (ApplicationSessions, UuidV4)>((
      ref,
      key,
    ) {
      if (_useSession(ref, key.$1)) {
        return key.$1.scheduling.watchPlanMilestones(key.$2);
      }
      return ref.watch(planningRepositoryProvider).watchPlanMilestones(key.$2);
    });

final planningBudgetProvider =
    StreamProvider.family<PlanBudget?, (ApplicationSessions, UuidV4)>((
      ref,
      key,
    ) {
      if (_useSession(ref, key.$1)) {
        return key.$1.scheduling.watchPlanBudget(key.$2);
      }
      return ref.watch(planningRepositoryProvider).watchPlanBudget(key.$2);
    });

final planningExpensesProvider =
    StreamProvider.family<List<PlanExpense>, (ApplicationSessions, UuidV4)>((
      ref,
      key,
    ) {
      if (_useSession(ref, key.$1)) {
        return key.$1.scheduling.watchPlanExpenses(key.$2);
      }
      return ref.watch(planningRepositoryProvider).watchPlanExpenses(key.$2);
    });

final planningMilestoneEventsProvider =
    StreamProvider.family<
      List<PlanMilestoneEvent>,
      (ApplicationSessions, UuidV4)
    >((ref, key) {
      if (_useSession(ref, key.$1)) {
        return key.$1.scheduling.watchPlanMilestoneEvents(key.$2);
      }
      return ref
          .watch(planningRepositoryProvider)
          .watchPlanMilestoneEvents(key.$2);
    });

final planningMilestoneTaskAssociationsProvider =
    StreamProvider.family<
      List<PlanMilestoneTaskAssociation>,
      (ApplicationSessions, UuidV4)
    >((ref, key) {
      if (_useSession(ref, key.$1)) {
        return key.$1.scheduling.watchPlanMilestoneTaskAssociations(key.$2);
      }
      return ref
          .watch(planningRepositoryProvider)
          .watchPlanMilestoneTaskAssociations(key.$2);
    });

final planningOccasionsProvider =
    StreamProvider.family<List<Occasion>, ApplicationSessions>((ref, app) {
      if (_useSession(ref, app)) {
        return app.scheduling.watchOccasions();
      }
      return ref.watch(planningRepositoryProvider).watchOccasions();
    });

final reminderDefinitionsProvider =
    StreamProvider.family<List<ReminderDefinition>, ApplicationSessions>((
      ref,
      app,
    ) {
      if (_useSession(ref, app)) {
        return app.scheduling.watchReminderDefinitions();
      }
      return ref.watch(reminderRepositoryProvider).watchDefinitions();
    });

final messageRemindersProvider =
    StreamProvider.family<List<MessageReminder>, (ApplicationSessions, UuidV4)>(
      (ref, key) {
        if (_useSession(ref, key.$1)) {
          return key.$1.scheduling.watchMessageReminders(key.$2);
        }
        return ref
            .watch(messageReminderRepositoryProvider)
            .watchForMessage(key.$2);
      },
    );

final reminderOccurrencesProvider =
    StreamProvider.family<
      List<ReminderOccurrence>,
      (ApplicationSessions, ReminderOccurrenceQuery)
    >((ref, key) {
      if (_useSession(ref, key.$1)) {
        return key.$1.scheduling.watchReminderOccurrences(key.$2);
      }
      return ref.watch(reminderRepositoryProvider).watchOccurrences(key.$2);
    });

final allMessageRemindersProvider =
    StreamProvider.family<List<MessageReminder>, ApplicationSessions>((
      ref,
      app,
    ) {
      if (_useSession(ref, app)) {
        return app.scheduling.watchAllMessageReminders();
      }
      return ref.watch(messageReminderRepositoryProvider).watchAll();
    });

/// Builds a bounded civil-day window of reminder occurrences for the shared
/// Reminders/Calendar schedule. It materializes pending occurrence records
/// only; it never schedules platform notifications.
final reminderOccurrenceReconciliationProvider =
    FutureProvider.family<
      ReminderOccurrenceReconciliationResult,
      (ApplicationSessions, LocalDate, int)
    >((ref, key) async {
      final application = key.$1;
      if (key.$3 < 1 || key.$3 > 366) {
        throw ArgumentError.value(key.$3, 'windowDays', 'Expected 1–366 days.');
      }
      final reminderState = ref.watch(reminderDefinitionsProvider(application));
      final occasionState = ref.watch(planningOccasionsProvider(application));
      final cycleState = ref.watch(cycleFeatureStateProvider(application.care));
      if (reminderState.hasError) throw reminderState.error!;
      if (occasionState.hasError) throw occasionState.error!;
      if (cycleState.hasError) throw cycleState.error!;
      if (reminderState.asData == null ||
          occasionState.asData == null ||
          cycleState.asData == null) {
        return ReminderOccurrenceReconciliationResult(
          created: const [],
          reactivated: const [],
          cancelled: const [],
        );
      }

      final start = key.$2;
      final end = reminderOccurrenceWindowEndInclusive(start, key.$3);
      final cycle = cycleState.asData!.value.session;
      final result = await ref
          .read(schedulingCommandsProvider(application))
          .reconcileOccurrenceWindow(
            startInclusive: start,
            endInclusive: end,
            cycleConsentGranted:
                cycle.enabled && cycle.consent && !cycle.hidden,
          );
      final query = ReminderOccurrenceQuery(
        dateRange: RepositoryDateRange(start, end),
      );
      final occurrences = _useSession(ref, application)
          ? await application.scheduling.watchReminderOccurrences(query).first
          : await ref
                .read(reminderRepositoryProvider)
                .watchOccurrences(query)
                .first;
      var scheduledOccurrences = occurrences;
      if (!_useSession(ref, application)) {
        final messageReminderRepository = ref.read(
          messageReminderRepositoryProvider,
        );
        final messageReminders = await messageReminderRepository
            .watchAll()
            .first;
        final occasions = occasionState.asData!.value;
        await messageReminderRepository.reconcile(
          reminders: messageReminders,
          occasionDates: {
            for (final occasion in occasions) occasion.id: occasion.date,
          },
          startInclusive: start,
          endInclusive: end,
          now: UtcInstant.fromDateTime(DateTime.now()),
        );
        scheduledOccurrences = [
          ...occurrences,
          ...await messageReminderRepository.occurrences(
            ReminderOccurrenceQuery(
              dateRange: RepositoryDateRange(
                LocalDate(1, 1, 1),
                LocalDate(9999, 12, 31),
              ),
            ),
          ),
        ];
      }
      await ref
          .read(reminderNotificationReconciliationProvider(application))
          .syncCurrent(scheduledOccurrences);
      return result;
    });

final reminderNotificationReconciliationProvider =
    Provider.family<ReminderNotificationReconciliation, ApplicationSessions>(
      (ref, application) => ReminderNotificationReconciliation(
        scheduler: ref.read(reminderNotificationSchedulerProvider),
        persistOccurrence: (occurrence) async {
          if (!_useSession(ref, application)) {
            final messageRepository = ref.read(
              messageReminderRepositoryProvider,
            );
            if (await messageRepository.findById(occurrence.reminderId) !=
                null) {
              await messageRepository.updateOccurrence(occurrence);
              return;
            }
          }
          await ref
              .read(schedulingCommandsProvider(application))
              .updateOccurrence(occurrence);
        },
      ),
    );

final reminderOutcomeHistoryProvider =
    StreamProvider.family<
      ReminderOutcomeHistory?,
      (ApplicationSessions, UuidV4)
    >((ref, key) async* {
      if (_useSession(ref, key.$1)) {
        yield await key.$1.scheduling.findOutcomeHistory(key.$2);
        await for (final _ in key.$1.scheduling.watchReminderDefinitions()) {
          yield await key.$1.scheduling.findOutcomeHistory(key.$2);
        }
      } else {
        final repository = ref.watch(reminderRepositoryProvider);
        final occurrence = await repository.findOccurrence(key.$2);
        if (occurrence == null) {
          yield null;
          return;
        }
        await for (final _ in repository.watchOccurrences(
          ReminderOccurrenceQuery(
            dateRange: RepositoryDateRange(
              occurrence.recurrenceDate,
              occurrence.recurrenceDate,
            ),
            reminderId: occurrence.reminderId,
          ),
        )) {
          yield await repository.findOutcomeHistory(key.$2);
        }
      }
    });

final availabilityConfigurationProvider =
    StreamProvider.family<AvailabilityRepositorySnapshot, ApplicationSessions>((
      ref,
      app,
    ) {
      if (_useSession(ref, app)) {
        return app.scheduling.watchAvailability();
      }
      return ref.watch(availabilityRepositoryProvider).watchConfiguration();
    });

final calendarSourceConfigurationsProvider =
    StreamProvider.family<
      List<CalendarSourceConfiguration>,
      ApplicationSessions
    >((ref, app) {
      if (_useSession(ref, app)) {
        return app.scheduling.watchCalendarSources();
      }
      return ref.watch(calendarSourceRepositoryProvider).watchAll();
    });

bool _useSession(Ref ref, ApplicationSessions app) {
  final demo = ref.watch(demoSettingsProvider);
  return !ref.watch(databasePersistenceGateProvider) ||
      demo.calendar ||
      demo.today ||
      demo.agenda ||
      app.demoSettings.calendar ||
      app.demoSettings.today ||
      app.demoSettings.agenda;
}

final schedulingCommandsProvider =
    Provider.family<SchedulingCommands, ApplicationSessions>((ref, app) {
      final useSession = _useSession(ref, app);
      return SchedulingCommands(
        session: app.scheduling,
        messageExists: (id) => app.messages.findById(id) != null,
        planningRepository: useSession
            ? null
            : () => ref.read(planningRepositoryProvider),
        reminderRepository: useSession
            ? null
            : () => ref.read(reminderRepositoryProvider),
        messageReminderRepository: useSession
            ? null
            : () => ref.read(messageReminderRepositoryProvider),
        notificationScheduler: ref.read(reminderNotificationSchedulerProvider),
        availabilityRepository: useSession
            ? null
            : () => ref.read(availabilityRepositoryProvider),
        calendarSourceRepository: useSession
            ? null
            : () => ref.read(calendarSourceRepositoryProvider),
      );
    });

/// Application command boundary for existing scheduling repositories.
/// UI drafts remain widget-owned; no fixtures are accepted or migrated here.
final class SchedulingCommands {
  const SchedulingCommands({
    required this.session,
    required this.messageExists,
    required this.planningRepository,
    required this.reminderRepository,
    this.messageReminderRepository,
    this.notificationScheduler,
    required this.availabilityRepository,
    required this.calendarSourceRepository,
  });

  final SchedulingApplicationSession session;
  final bool Function(UuidV4 id) messageExists;
  final PlanningRepository Function()? planningRepository;
  final ReminderRepository Function()? reminderRepository;
  final MessageReminderRepository Function()? messageReminderRepository;
  final ReminderNotificationScheduler? notificationScheduler;
  final AvailabilityRepository Function()? availabilityRepository;
  final CalendarSourceRepository Function()? calendarSourceRepository;

  Future<void> savePlanAggregate({
    required MomentPlan plan,
    required List<PlanStep> steps,
    required List<PlanStepDependency> dependencies,
  }) async {
    final repository = planningRepository?.call();
    if (repository == null) {
      return session.savePlanAggregate(
        plan: plan,
        steps: steps,
        dependencies: dependencies,
      );
    }
    await repository.savePlanAggregate(
      plan: plan,
      steps: steps,
      dependencies: dependencies,
    );
  }

  Future<void> deletePlanAggregate(UuidV4 planId) async {
    final repository = planningRepository?.call();
    if (repository == null) {
      return session.deletePlanAggregate(planId);
    }
    await repository.deletePlanAggregate(planId);
  }

  Future<void> savePlanBudget(PlanBudget budget) async {
    final repository = planningRepository?.call();
    if (repository == null) {
      return session.savePlanBudget(budget);
    }
    await repository.savePlanBudget(budget);
  }

  Future<void> addPlanInspirationLink(PlanInspirationLink link) async {
    final repository = planningRepository?.call();
    if (repository == null) {
      return session.addPlanInspirationLink(link);
    }
    await repository.addPlanInspirationLink(link);
  }

  Future<void> deletePlanInspirationLink({
    required UuidV4 planId,
    required UuidV4 linkId,
  }) async {
    final repository = planningRepository?.call();
    if (repository == null) {
      return session.deletePlanInspirationLink(planId: planId, linkId: linkId);
    }
    await repository.deletePlanInspirationLink(planId: planId, linkId: linkId);
  }

  Future<PlanExpense> createPlanExpense(PlanExpense expense) async {
    final repository = planningRepository?.call();
    if (repository == null) {
      return session.createPlanExpense(expense);
    }
    return repository.createPlanExpense(expense);
  }

  Future<PlanExpense> updatePlanExpense(PlanExpense expense) async {
    final repository = planningRepository?.call();
    if (repository == null) {
      return session.updatePlanExpense(expense);
    }
    return repository.updatePlanExpense(expense);
  }

  Future<void> deletePlanExpense({
    required UuidV4 planId,
    required UuidV4 expenseId,
  }) async {
    final repository = planningRepository?.call();
    if (repository == null) {
      return session.deletePlanExpense(planId: planId, expenseId: expenseId);
    }
    await repository.deletePlanExpense(planId: planId, expenseId: expenseId);
  }

  Future<PlanMilestone> createPlanMilestone(PlanMilestone milestone) async {
    final repository = planningRepository?.call();
    if (repository == null) {
      return session.createPlanMilestone(milestone);
    }
    return repository.createPlanMilestone(milestone);
  }

  Future<PlanMilestone> updatePlanMilestone(PlanMilestone milestone) async {
    final repository = planningRepository?.call();
    if (repository == null) {
      return session.updatePlanMilestone(milestone);
    }
    return repository.updatePlanMilestone(milestone);
  }

  Future<PlanMilestone> reachPlanMilestone({
    required UuidV4 planId,
    required UuidV4 milestoneId,
    required UuidV4 eventId,
    required UtcInstant at,
  }) async {
    final repository = planningRepository?.call();
    if (repository == null) {
      return session.reachPlanMilestone(
        planId: planId,
        milestoneId: milestoneId,
        eventId: eventId,
        at: at,
      );
    }
    return repository.reachPlanMilestone(
      planId: planId,
      milestoneId: milestoneId,
      eventId: eventId,
      at: at,
    );
  }

  Future<PlanMilestone> reopenPlanMilestone({
    required UuidV4 planId,
    required UuidV4 milestoneId,
    required UuidV4 eventId,
    required UtcInstant at,
  }) async {
    final repository = planningRepository?.call();
    if (repository == null) {
      return session.reopenPlanMilestone(
        planId: planId,
        milestoneId: milestoneId,
        eventId: eventId,
        at: at,
      );
    }
    return repository.reopenPlanMilestone(
      planId: planId,
      milestoneId: milestoneId,
      eventId: eventId,
      at: at,
    );
  }

  Future<void> deletePlanMilestone({
    required UuidV4 planId,
    required UuidV4 milestoneId,
  }) async {
    final repository = planningRepository?.call();
    if (repository == null) {
      return session.deletePlanMilestone(
        planId: planId,
        milestoneId: milestoneId,
      );
    }
    await repository.deletePlanMilestone(
      planId: planId,
      milestoneId: milestoneId,
    );
  }

  Future<void> replaceMilestoneTasks({
    required UuidV4 planId,
    required UuidV4 milestoneId,
    required List<UuidV4> stepIds,
  }) async {
    final repository = planningRepository?.call();
    if (repository == null) {
      return session.replaceMilestoneTasks(
        planId: planId,
        milestoneId: milestoneId,
        stepIds: stepIds,
      );
    }
    await repository.replaceMilestoneTasks(
      planId: planId,
      milestoneId: milestoneId,
      stepIds: stepIds,
    );
  }

  Future<void> replaceStepMilestones({
    required UuidV4 planId,
    required UuidV4 stepId,
    required List<UuidV4> milestoneIds,
  }) async {
    final repository = planningRepository?.call();
    if (repository == null) {
      return session.replaceStepMilestones(
        planId: planId,
        stepId: stepId,
        milestoneIds: milestoneIds,
      );
    }
    await repository.replaceStepMilestones(
      planId: planId,
      stepId: stepId,
      milestoneIds: milestoneIds,
    );
  }

  Future<List<PlanStepDependency>> dependenciesForPlan(UuidV4 planId) async {
    final repository = planningRepository?.call();
    if (repository == null) {
      return session.dependenciesForPlan(planId);
    }
    return repository.dependenciesForPlan(planId);
  }

  Stream<List<PlanStepDependency>> watchDependenciesForPlan(UuidV4 planId) {
    final repository = planningRepository?.call();
    if (repository == null) {
      return session.watchDependenciesForPlan(planId);
    }
    return repository.watchDependenciesForPlan(planId);
  }

  Future<PlanStep> savePlanStepAndDependencies({
    required PlanStep step,
    required List<UuidV4> prerequisiteStepIds,
  }) async {
    final repository = planningRepository?.call();
    if (repository == null) {
      return session.savePlanStepAndDependencies(
        step: step,
        prerequisiteStepIds: prerequisiteStepIds,
      );
    }
    return repository.savePlanStepAndDependencies(
      step: step,
      prerequisiteStepIds: prerequisiteStepIds,
    );
  }

  Future<PlanStep> createPlanStep(PlanStep step) async {
    final repository = planningRepository?.call();
    if (repository == null) return session.createPlanStep(step);
    return repository.createPlanStep(step);
  }

  Future<PlanStep> updatePlanStep(PlanStep step) async {
    final repository = planningRepository?.call();
    if (repository == null) return session.updatePlanStep(step);
    return repository.updatePlanStep(step);
  }

  Future<void> reorderPlanSteps({
    required UuidV4 planId,
    required List<UuidV4> orderedStepIds,
  }) async {
    final repository = planningRepository?.call();
    if (repository == null) {
      return session.reorderPlanSteps(
        planId: planId,
        orderedStepIds: orderedStepIds,
      );
    }
    await repository.reorderPlanSteps(
      planId: planId,
      orderedStepIds: orderedStepIds,
    );
  }

  Future<PlanStep> completePlanStep({
    required UuidV4 planId,
    required UuidV4 stepId,
    required UtcInstant at,
  }) async {
    final repository = planningRepository?.call();
    if (repository == null) {
      return session.completePlanStep(planId: planId, stepId: stepId, at: at);
    }
    return repository.completePlanStep(planId: planId, stepId: stepId, at: at);
  }

  Future<PlanStep> startPlanStep({
    required UuidV4 planId,
    required UuidV4 stepId,
    required UtcInstant at,
  }) async {
    final repository = planningRepository?.call();
    if (repository == null) {
      return session.startPlanStep(planId: planId, stepId: stepId, at: at);
    }
    return repository.startPlanStep(planId: planId, stepId: stepId, at: at);
  }

  Future<PlanStep> reopenPlanStep({
    required UuidV4 planId,
    required UuidV4 stepId,
    required UtcInstant at,
  }) async {
    final repository = planningRepository?.call();
    if (repository == null) {
      return session.reopenPlanStep(planId: planId, stepId: stepId, at: at);
    }
    return repository.reopenPlanStep(planId: planId, stepId: stepId, at: at);
  }

  Future<void> deletePlanStep({
    required UuidV4 planId,
    required UuidV4 stepId,
  }) async {
    final repository = planningRepository?.call();
    if (repository == null) {
      return session.deletePlanStep(planId: planId, stepId: stepId);
    }
    await repository.deletePlanStep(planId: planId, stepId: stepId);
  }

  Future<void> saveOccasion(Occasion occasion) async {
    final repository = planningRepository?.call();
    if (repository == null) return session.saveOccasion(occasion);
    await repository.saveOccasion(occasion);
  }

  Future<void> deleteOccasion(UuidV4 id, {required UtcInstant at}) async {
    final repository = planningRepository?.call();
    if (repository == null) return session.deleteOccasion(id, at: at);
    final messageRepository = messageReminderRepository?.call();
    final linked = messageRepository == null
        ? const <MessageReminder>[]
        : (await messageRepository.watchAll().first)
              .where((reminder) => reminder.occasionId == id)
              .toList(growable: false);
    if (messageRepository != null) {
      await _cancelMessageOccurrences(messageRepository, linked);
    }
    await repository.deleteOccasion(id);
    if (messageRepository != null) {
      await messageRepository.suspendForOccasion(id, at);
    }
  }

  Future<void> saveReminder(ReminderDefinition reminder) async {
    final repository = reminderRepository?.call();
    if (repository == null) return session.saveReminder(reminder);
    await repository.saveDefinition(reminder);
  }

  Future<void> saveMessageReminder(
    MessageReminder reminder, {
    required UtcInstant now,
    required TimeZoneId currentTimeZone,
  }) async {
    final repository = messageReminderRepository?.call();
    if (repository == null && !messageExists(reminder.messageId)) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
    if (repository != null) {
      await _validatePersistentMessageReminder(reminder, now, currentTimeZone);
      return repository.save(reminder, isNew: true);
    }
    await session.saveMessageReminder(
      reminder,
      now: now,
      currentTimeZone: currentTimeZone,
    );
  }

  Future<void> updateMessageReminder(
    MessageReminder reminder, {
    required UtcInstant now,
    required TimeZoneId currentTimeZone,
  }) async {
    final repository = messageReminderRepository?.call();
    if (repository == null && !messageExists(reminder.messageId)) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
    if (repository != null) {
      await _validatePersistentMessageReminder(reminder, now, currentTimeZone);
      return repository.save(reminder, isNew: false);
    }
    await session.updateMessageReminder(
      reminder,
      now: now,
      currentTimeZone: currentTimeZone,
    );
  }

  Future<void> cancelMessageReminders(UuidV4 messageId, UtcInstant at) async {
    final repository = messageReminderRepository?.call();
    if (repository != null) {
      final values = await repository.watchForMessage(messageId).first;
      await _cancelMessageOccurrences(repository, values);
      for (final value in values.where((value) => value.isPending)) {
        await repository.save(value.cancel(at), isNew: false);
      }
      return;
    }
    await session.cancelMessageReminders(messageId, at);
  }

  Future<void> completeMessageReminders(UuidV4 messageId, UtcInstant at) async {
    final repository = messageReminderRepository?.call();
    if (repository != null) {
      final values = await repository.watchForMessage(messageId).first;
      await _cancelMessageOccurrences(repository, values);
      for (final value in values.where((value) => value.isPending)) {
        await repository.save(value.complete(at), isNew: false);
      }
      return;
    }
    await session.completeMessageReminders(messageId, at);
  }

  Future<void> _cancelMessageOccurrences(
    MessageReminderRepository repository,
    List<MessageReminder> reminders,
  ) async {
    final scheduler = notificationScheduler;
    if (scheduler == null || reminders.isEmpty) return;
    final ids = reminders.map((reminder) => reminder.id).toSet();
    final occurrences = await repository.occurrences(
      ReminderOccurrenceQuery(
        dateRange: RepositoryDateRange(
          LocalDate(1, 1, 1),
          LocalDate(9999, 12, 31),
        ),
      ),
    );
    for (final occurrence in occurrences.where(
      (occurrence) => ids.contains(occurrence.reminderId),
    )) {
      final notificationId = occurrence.notificationId;
      if (notificationId != null) await scheduler.cancel(notificationId);
    }
  }

  Future<void> _validatePersistentMessageReminder(
    MessageReminder reminder,
    UtcInstant now,
    TimeZoneId currentTimeZone,
  ) async {
    if (reminder.status != MessageReminderStatus.active) return;
    if (reminder.timeZoneId.value != currentTimeZone.value) {
      throw const RepositoryFailure(
        RepositoryFailureCode.temporarilyUnavailable,
      );
    }
    LocalDate? occasionDate;
    if (reminder.occasionId case final occasionId?) {
      final repository = planningRepository?.call();
      if (repository == null) {
        throw const RepositoryFailure(RepositoryFailureCode.storageNotReady);
      }
      final occasions = await repository.watchOccasions().first;
      final occasion = occasions
          .where((value) => value.id == occasionId)
          .firstOrNull;
      if (occasion == null) {
        throw const RepositoryFailure(RepositoryFailureCode.notFound);
      }
      occasionDate = occasion.date;
    }
    final date = reminder.resolveDate(occasionDate);
    final target = DateTime(
      date.year,
      date.month,
      date.day,
      reminder.time.hour,
      reminder.time.minute,
    );
    if (!target.isAfter(now.toDateTime().toLocal())) {
      throw const RepositoryFailure(RepositoryFailureCode.constraintViolation);
    }
  }

  Future<void> disableReminder(UuidV4 id) async {
    final repository = reminderRepository?.call();
    if (repository == null) return session.disableReminder(id);
    await repository.disableDefinition(id);
  }

  Future<void> appendOccurrence(ReminderOccurrence occurrence) async {
    final repository = reminderRepository?.call();
    if (repository == null) return session.appendOccurrence(occurrence);
    await repository.appendOccurrence(occurrence);
  }

  Future<ReminderOccurrenceReconciliationResult> reconcileOccurrenceWindow({
    required LocalDate startInclusive,
    required LocalDate endInclusive,
    required bool cycleConsentGranted,
  }) async {
    final repository = reminderRepository?.call();
    if (repository == null) {
      return session.reconcileOccurrenceWindow(
        startInclusive: startInclusive,
        endInclusive: endInclusive,
        cycleConsentGranted: cycleConsentGranted,
      );
    }
    return repository.reconcileOccurrenceWindow(
      startInclusive: startInclusive,
      endInclusive: endInclusive,
      cycleConsentGranted: cycleConsentGranted,
    );
  }

  Future<void> updateOccurrence(ReminderOccurrence occurrence) async {
    final repository = reminderRepository?.call();
    if (repository == null) return session.updateOccurrence(occurrence);
    await repository.updateOccurrence(occurrence);
  }

  Future<void> appendReminderOutcome(ReminderOutcomeRevision revision) async {
    final repository = reminderRepository?.call();
    if (repository == null) return session.appendOutcome(revision);
    await repository.appendOutcomeRevision(revision);
  }

  Future<void> deleteReminderAndHistory(UuidV4 id) async {
    final repository = reminderRepository?.call();
    if (repository == null) return session.deleteReminderAndHistory(id);
    await repository.deleteReminderAndHistory(id);
  }

  Future<void> saveAvailabilityRule(AvailabilityRule value) async {
    final repository = availabilityRepository?.call();
    if (repository == null) return session.saveAvailabilityRule(value);
    await repository.saveRule(value);
  }

  Future<void> deleteAvailabilityRule(UuidV4 id) async {
    final repository = availabilityRepository?.call();
    if (repository == null) return session.deleteAvailabilityRule(id);
    await repository.deleteRule(id);
  }

  Future<void> saveAvailabilityException(AvailabilityException value) async {
    final repository = availabilityRepository?.call();
    if (repository == null) return session.saveAvailabilityException(value);
    await repository.saveException(value);
  }

  Future<void> deleteAvailabilityException(UuidV4 id) async {
    final repository = availabilityRepository?.call();
    if (repository == null) return session.deleteAvailabilityException(id);
    await repository.deleteException(id);
  }

  Future<void> saveCommitment(KnownCommitment value) async {
    final repository = availabilityRepository?.call();
    if (repository == null) return session.saveCommitment(value);
    await repository.saveCommitment(value);
  }

  Future<void> deleteCommitment(UuidV4 id) async {
    final repository = availabilityRepository?.call();
    if (repository == null) return session.deleteCommitment(id);
    await repository.deleteCommitment(id);
  }

  Future<void> saveCalendarSource(CalendarSourceConfiguration source) async {
    final repository = calendarSourceRepository?.call();
    if (repository == null) return session.saveCalendarSource(source);
    await repository.save(source);
  }

  Future<void> setCalendarSourceEnabled(UuidV4 id, bool enabled) async {
    final repository = calendarSourceRepository?.call();
    if (repository == null) {
      return session.setCalendarSourceEnabled(id, enabled);
    }
    final source = await repository.findById(id);
    if (source == null) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
    await repository.save(source.setEnabled(enabled));
  }

  Future<void> removeCalendarSource(UuidV4 id) async {
    final repository = calendarSourceRepository?.call();
    if (repository == null) return session.removeCalendarSource(id);
    await repository.markRemoved(id);
  }

  Future<CompleteAndLogResult> completeAndLogPlanStep(
    CompleteAndLogCommand command,
  ) async {
    final repository = planningRepository?.call();
    if (repository == null) {
      throw const RepositoryFailure(RepositoryFailureCode.unsupportedOperation);
    }
    return repository.completeAndLog(command);
  }

  Future<CompleteAndLogResult> completeReminder(
    CompleteReminderAndLogCommand command,
  ) async {
    final repository = reminderRepository?.call();
    if (repository == null) {
      throw const RepositoryFailure(RepositoryFailureCode.unsupportedOperation);
    }
    return repository.completeAndLog(command);
  }
}
