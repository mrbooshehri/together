import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:together/app/application_state.dart';
import 'package:together/app/demo_configuration.dart';
import 'package:together/domain/calendar_source.dart';
import 'package:together/domain/availability_models.dart';
import 'package:together/domain/planning_models.dart';
import 'package:together/domain/planning_budget.dart';
import 'package:together/domain/reminder_models.dart';
import 'package:together/domain/reminder_reconciliation.dart';
import 'package:together/domain/repository_contracts.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/features/calendar_page.dart';
import 'package:together/l10n/app_localizations.dart';
import 'package:together/features/scheduling/scheduling_data_providers.dart';
import 'package:together/storage/database_providers.dart';
import 'package:together/storage/repository_providers.dart';

void main() {
  ApplicationSessions app([DemoSettings demo = const DemoSettings()]) =>
      ApplicationSessions.create(
        clock: () => DateTime.utc(2026, 12, 6),
        demoSettings: demo,
      );

  CalendarSourceConfiguration source({bool enabled = false}) =>
      CalendarSourceConfiguration(
        id: UuidV4.parse('00000000-0000-4000-8000-000000000101'),
        providerId: 'android.calendar',
        accountScope: 'account-a',
        providerCalendarId: 'calendar-7',
        displayName: 'Family',
        enabled: enabled,
      );

  UuidV4 id(int suffix) => UuidV4.parse(
    '00000000-0000-4000-8000-${suffix.toString().padLeft(12, '0')}',
  );
  UtcInstant instant(int second) =>
      UtcInstant.fromMicrosecondsSinceEpoch(second * 1000000);

  test('closed gate keeps source configuration in its app session', () async {
    final application = app();
    final container = ProviderContainer(
      overrides: [
        databasePersistenceGateProvider.overrideWithValue(false),
        calendarSourceRepositoryProvider.overrideWith(
          (_) => throw StateError('repository must remain closed'),
        ),
      ],
    );
    addTearDown(container.dispose);

    final first = Completer<List<CalendarSourceConfiguration>>();
    final subscription = container.listen(
      calendarSourceConfigurationsProvider(application),
      (_, next) => next.whenData((value) {
        if (value.isNotEmpty && !first.isCompleted) first.complete(value);
      }),
      fireImmediately: true,
    );
    addTearDown(subscription.close);

    await container
        .read(schedulingCommandsProvider(application))
        .saveCalendarSource(source());

    expect(
      (await first.future.timeout(const Duration(seconds: 2))).single.enabled,
      isFalse,
    );
  });

  test(
    'budget and expense providers observe the shared session repository path',
    () async {
      final application = app();
      final planId = id(700);
      final start = instant(100);
      final container = ProviderContainer(
        overrides: [databasePersistenceGateProvider.overrideWithValue(false)],
      );
      addTearDown(container.dispose);
      await application.scheduling.savePlanAggregate(
        plan: MomentPlan(
          id: planId,
          title: 'A small synthetic plan',
          planType: PlanType.special,
          specialPlanCategory: SpecialPlanCategory.celebration,
          scheduleAnchor: PlanScheduleAnchor.standalone(),
          status: MomentPlanStatus.draft,
          createdAt: start,
          modifiedAt: start,
        ),
        steps: const [],
        dependencies: const [],
      );
      final budgetValue = Completer<PlanBudget>();
      final expenseValue = Completer<List<PlanExpense>>();
      final budgetSubscription = container.listen(
        planningBudgetProvider((application, planId)),
        (_, next) => next.whenData((value) {
          if (value != null && !budgetValue.isCompleted) {
            budgetValue.complete(value);
          }
        }),
        fireImmediately: true,
      );
      addTearDown(budgetSubscription.close);
      final expenseSubscription = container.listen(
        planningExpensesProvider((application, planId)),
        (_, next) => next.whenData((values) {
          if (values.isNotEmpty && !expenseValue.isCompleted) {
            expenseValue.complete(values);
          }
        }),
        fireImmediately: true,
      );
      addTearDown(expenseSubscription.close);

      final commands = container.read(schedulingCommandsProvider(application));
      final budget = PlanBudget(
        planId: planId,
        currencyCode: 'USD',
        spendingLimitMinorUnits: null,
        createdAt: start,
        updatedAt: start,
      );
      await commands.savePlanBudget(budget);
      final expense = PlanExpense(
        id: id(701),
        planId: planId,
        name: 'Dinner',
        category: PlanExpenseCategory.foodAndDining,
        estimatedAmountMinorUnits: 2500,
        actualAmountMinorUnits: null,
        actualSpendingDate: null,
        notes: null,
        createdAt: start,
        updatedAt: start,
      );
      await commands.createPlanExpense(expense);
      expect(
        await budgetValue.future.timeout(const Duration(seconds: 2)),
        budget,
      );
      expect(
        (await expenseValue.future.timeout(const Duration(seconds: 2))).single,
        expense,
      );
    },
  );

  test(
    'demo calendar examples do not populate canonical source settings',
    () async {
      final application = app(const DemoSettings(calendar: true));
      final container = ProviderContainer(
        overrides: [databasePersistenceGateProvider.overrideWithValue(false)],
      );
      addTearDown(container.dispose);

      final value = Completer<List<CalendarSourceConfiguration>>();
      final subscription = container.listen(
        calendarSourceConfigurationsProvider(application),
        (_, next) => next.whenData((items) {
          if (!value.isCompleted) value.complete(items);
        }),
        fireImmediately: true,
      );
      addTearDown(subscription.close);

      expect(await value.future.timeout(const Duration(seconds: 2)), isEmpty);
    },
  );

  test(
    'enabled repository path reads and updates canonical source records',
    () async {
      final application = app();
      final repository = _MemoryCalendarSourceRepository([source()]);
      final container = ProviderContainer(
        overrides: [
          databasePersistenceGateProvider.overrideWithValue(true),
          calendarSourceRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);

      final enabled = Completer<List<CalendarSourceConfiguration>>();
      final subscription = container.listen(
        calendarSourceConfigurationsProvider(application),
        (_, next) => next.whenData((items) {
          if (items.length == 1 &&
              items.single.enabled &&
              !enabled.isCompleted) {
            enabled.complete(items);
          }
        }),
        fireImmediately: true,
      );
      addTearDown(subscription.close);

      final commands = container.read(schedulingCommandsProvider(application));
      await commands.setCalendarSourceEnabled(source().id, true);

      expect(
        (await enabled.future.timeout(const Duration(seconds: 2)))
            .single
            .enabled,
        isTrue,
      );
      expect(repository.sources.single.enabled, isTrue);
    },
  );

  testWidgets('Calendar source sheet updates the shared app session', (
    tester,
  ) async {
    final application = app();
    await application.scheduling.saveCalendarSource(source());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databasePersistenceGateProvider.overrideWithValue(false)],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: TogetherTheme.light(),
          home: CalendarPage(
            onProfile: () {},
            bottomPadding: 160,
            clock: () => DateTime(2026, 12, 6),
            sessions: application,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(CalendarPage), findsOneWidget);
    expect(find.byType(Scrollable), findsWidgets);
    tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position
        .jumpTo(5000);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Calendar sources'));
    await tester.pumpAndSettle();
    final sourceSwitch = find.byKey(
      ValueKey('calendar-source-${source().id.value}'),
    );
    expect(sourceSwitch, findsOneWidget);
    await tester.tap(sourceSwitch);
    await tester.pumpAndSettle();

    expect(
      (await application.scheduling.findCalendarSource(source().id))?.enabled,
      isTrue,
    );
    expect(find.text('2 of 2 calendars visible'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test(
    'closed-gate session stores empty Simple and Special plan aggregates',
    () async {
      final application = app();
      final container = ProviderContainer(
        overrides: [databasePersistenceGateProvider.overrideWithValue(false)],
      );
      addTearDown(container.dispose);
      final commands = container.read(schedulingCommandsProvider(application));

      for (final entry in [
        (id: 280, type: PlanType.simple),
        (id: 281, type: PlanType.special),
      ]) {
        final plan = MomentPlan(
          id: id(entry.id),
          title: '${entry.type.name} plan without checklist',
          planType: entry.type,
          specialPlanCategory: entry.type == PlanType.special
              ? SpecialPlanCategory.other
              : null,
          scheduleAnchor: PlanScheduleAnchor.standalone(),
          createdAt: instant(1),
          modifiedAt: instant(1),
        );
        await commands.savePlanAggregate(
          plan: plan,
          steps: const [],
          dependencies: const [],
        );
        expect(await application.scheduling.findPlan(plan.id), plan);
        expect(await application.scheduling.watchSteps(plan.id).first, isEmpty);
        expect(plan.status, MomentPlanStatus.draft);
      }

      final invalidPlan = MomentPlan(
        id: id(282),
        title: 'Invalid empty graph',
        planType: PlanType.simple,
        scheduleAnchor: PlanScheduleAnchor.standalone(),
        createdAt: instant(1),
        modifiedAt: instant(1),
      );
      await expectLater(
        commands.savePlanAggregate(
          plan: invalidPlan,
          steps: const [],
          dependencies: [
            PlanStepDependency(
              planId: invalidPlan.id,
              prerequisiteStepId: id(283),
              dependentStepId: id(284),
            ),
          ],
        ),
        throwsA(isA<RepositoryFailure>()),
      );
      expect(await application.scheduling.findPlan(invalidPlan.id), isNull);

      final emptyDraftPlan = MomentPlan(
        id: id(285),
        title: 'Explicitly complete an empty plan',
        planType: PlanType.simple,
        scheduleAnchor: PlanScheduleAnchor.standalone(),
        createdAt: instant(1),
        modifiedAt: instant(1),
      );
      await commands.savePlanAggregate(
        plan: emptyDraftPlan,
        steps: const [],
        dependencies: const [],
      );
      expect(
        (await application.scheduling.findPlan(emptyDraftPlan.id))?.status,
        MomentPlanStatus.draft,
      );
      final planned = emptyDraftPlan.plan(at: instant(2));
      await commands.savePlanAggregate(
        plan: planned,
        steps: const [],
        dependencies: const [],
      );
      expect(
        (await application.scheduling.findPlan(planned.id))?.status,
        MomentPlanStatus.planned,
      );
      final active = planned.activate(at: instant(3));
      await commands.savePlanAggregate(
        plan: active,
        steps: const [],
        dependencies: const [],
      );
      final completed = active.complete(
        at: instant(4),
        stepGraph: PlanDependencyGraph(active.id, const [], steps: const []),
      );
      await commands.savePlanAggregate(
        plan: completed,
        steps: const [],
        dependencies: const [],
      );
      expect(
        (await application.scheduling.findPlan(completed.id))?.status,
        MomentPlanStatus.completed,
      );
      final reopened = completed.reopen(at: instant(5));
      await commands.savePlanAggregate(
        plan: reopened,
        steps: const [],
        dependencies: const [],
      );
      expect(
        (await application.scheduling.findPlan(reopened.id))?.status,
        MomentPlanStatus.planned,
      );
      expect(
        (await application.scheduling.findPlan(reopened.id))?.completedAt,
        isNull,
      );

      await commands.deletePlanAggregate(reopened.id);
      expect(await application.scheduling.findPlan(reopened.id), isNull);
      await expectLater(
        commands.deletePlanAggregate(reopened.id),
        throwsA(isA<RepositoryFailure>()),
      );
    },
  );

  test(
    'closed-gate session commands enforce plan review and dependencies',
    () async {
      final application = app();
      final container = ProviderContainer(
        overrides: [databasePersistenceGateProvider.overrideWithValue(false)],
      );
      addTearDown(container.dispose);
      final commands = container.read(schedulingCommandsProvider(application));
      final planId = id(201);
      final prerequisiteId = id(202);
      final dependentId = id(203);
      final anchor = PlanScheduleAnchor.standalone(
        date: LocalDate(2026, 12, 20),
      );
      final plan = MomentPlan(
        id: planId,
        title: 'Anniversary preparation',
        planType: PlanType.special,
        specialPlanCategory: SpecialPlanCategory.anniversary,
        scheduleAnchor: anchor,
        createdAt: instant(1),
        modifiedAt: instant(1),
      );
      final steps = [
        PlanStep(
          id: prerequisiteId,
          planId: planId,
          title: 'Choose a card',
          isRequired: true,
        ),
        PlanStep(
          id: dependentId,
          planId: planId,
          title: 'Prepare the message',
          isRequired: true,
        ),
      ];
      final dependency = PlanStepDependency(
        planId: planId,
        prerequisiteStepId: prerequisiteId,
        dependentStepId: dependentId,
      );
      await commands.savePlanAggregate(
        plan: plan,
        steps: steps,
        dependencies: [dependency],
      );
      final plans = await application.scheduling
          .watchPlans(MomentPlanQuery())
          .first;
      expect(plans.single.title, 'Anniversary preparation');
      expect(() => plans.clear(), throwsUnsupportedError);

      await expectLater(
        commands.savePlanAggregate(
          plan: plan,
          steps: steps,
          dependencies: [
            dependency,
            PlanStepDependency(
              planId: planId,
              prerequisiteStepId: dependentId,
              dependentStepId: prerequisiteId,
            ),
          ],
        ),
        throwsA(isA<RepositoryFailure>()),
      );

      final proposed = MomentPlan(
        id: planId,
        title: plan.title,
        planType: plan.planType,
        specialPlanCategory: plan.specialPlanCategory,
        scheduleAnchor: anchor,
        status: MomentPlanStatus.proposed,
        createdAt: plan.createdAt,
        modifiedAt: instant(2),
      );
      await commands.savePlanAggregate(
        plan: proposed,
        steps: steps,
        dependencies: [dependency],
      );
      final approved = MomentPlan(
        id: planId,
        title: plan.title,
        planType: plan.planType,
        specialPlanCategory: plan.specialPlanCategory,
        scheduleAnchor: anchor,
        status: MomentPlanStatus.approved,
        createdAt: plan.createdAt,
        modifiedAt: instant(3),
        approvedAt: instant(3),
      );
      await commands.savePlanAggregate(
        plan: approved,
        steps: steps,
        dependencies: [dependency],
      );
      await expectLater(
        commands.savePlanAggregate(
          plan: MomentPlan(
            id: planId,
            title: 'Changed approved plan',
            planType: plan.planType,
            specialPlanCategory: plan.specialPlanCategory,
            scheduleAnchor: anchor,
            status: MomentPlanStatus.approved,
            createdAt: plan.createdAt,
            modifiedAt: instant(4),
            approvedAt: instant(3),
          ),
          steps: steps,
          dependencies: [dependency],
        ),
        throwsA(isA<RepositoryFailure>()),
      );
      await commands.savePlanAggregate(
        plan: approved.reviseMaterially(
          title: 'Changed approved plan',
          modifiedAt: instant(4),
        ),
        steps: steps,
        dependencies: [dependency],
      );
      expect(
        (await application.scheduling.findPlan(planId))?.status,
        MomentPlanStatus.reviewRequired,
      );
      await commands.deletePlanAggregate(planId);
      expect(await application.scheduling.findPlan(planId), isNull);
      expect(await application.scheduling.watchSteps(planId).first, isEmpty);
      expect(await application.scheduling.dependenciesForPlan(planId), isEmpty);
    },
  );

  test(
    'closed-gate reminder and availability commands keep domain identity',
    () async {
      final application = app();
      final container = ProviderContainer(
        overrides: [databasePersistenceGateProvider.overrideWithValue(false)],
      );
      addTearDown(container.dispose);
      final commands = container.read(schedulingCommandsProvider(application));
      final reminderId = id(301);
      final createdAt = instant(1);
      final definition = ReminderDefinition(
        id: reminderId,
        title: 'A monthly reminder',
        trigger: HabitReminderTrigger(
          minimumIntervalDays: 20,
          maximumIntervalDays: 40,
        ),
        recurrence: ReminderRecurrenceRule.monthly(
          anchorDate: LocalDate(2026, 1, 31),
        ),
        createdAt: createdAt,
        modifiedAt: createdAt,
      );
      await commands.saveReminder(definition);
      await commands.saveReminder(
        ReminderDefinition(
          id: reminderId,
          title: 'Updated monthly reminder',
          trigger: definition.trigger,
          recurrence: definition.recurrence,
          createdAt: instant(2),
          modifiedAt: instant(2),
        ),
      );
      expect(
        (await application.scheduling.findReminder(reminderId))?.createdAt,
        createdAt,
      );

      final occurrence = ReminderOccurrence(
        id: id(302),
        reminderId: reminderId,
        recurrenceDate: LocalDate(2026, 2, 28),
        stageId: 'default',
      );
      await commands.appendOccurrence(occurrence);
      await commands.updateOccurrence(
        occurrence.transitionDeliveryTo(ReminderDeliveryState.scheduled),
      );
      final occurrenceAfterSchedule = await application.scheduling
          .findOccurrence(occurrence.id);
      expect(
        occurrenceAfterSchedule?.logicalIdentity,
        occurrence.logicalIdentity,
      );

      final unknown = ReminderOutcomeRevision(
        id: id(303),
        occurrenceId: occurrence.id,
        outcome: ReminderOutcome.unknown,
        recordedAt: instant(3),
      );
      await commands.appendReminderOutcome(unknown);
      final corrected = ReminderOutcomeRevision(
        id: id(304),
        occurrenceId: occurrence.id,
        outcome: ReminderOutcome.followedThrough,
        recordedAt: instant(4),
        correctsRevisionId: unknown.id,
      );
      await commands.appendReminderOutcome(corrected);
      expect(
        (await application.scheduling.findOutcomeHistory(occurrence.id))
            ?.effectiveRevision
            ?.outcome,
        ReminderOutcome.followedThrough,
      );

      final availability = AvailabilityRule(
        id: id(305),
        subject: AvailabilitySubject.user,
        provenance: AvailabilityProvenance.userEntered,
        weekdays: const {DateTime.monday},
        startTime: LocalTime(22, 0),
        endTime: LocalTime(6, 0),
        timeZoneId: TimeZoneId.parse('Asia/Tehran'),
      );
      await commands.saveAvailabilityRule(availability);
      final snapshot = await application.scheduling.watchAvailability().first;
      expect(snapshot.rules.single.id, availability.id);
      expect(
        availability.appliesAt(LocalDate(2026, 12, 8), LocalTime(2, 0)),
        isTrue,
      );
    },
  );

  test(
    'session reconciliation is idempotent and cancels future work safely',
    () async {
      final application = app();
      final container = ProviderContainer(
        overrides: [databasePersistenceGateProvider.overrideWithValue(false)],
      );
      addTearDown(container.dispose);
      final commands = container.read(schedulingCommandsProvider(application));
      final reminder = ReminderDefinition(
        id: id(401),
        title: 'Synthetic daily reminder',
        trigger: HabitReminderTrigger(
          minimumIntervalDays: 1,
          maximumIntervalDays: 1,
        ),
        recurrence: ReminderRecurrenceRule.daily(
          anchorDate: LocalDate(2026, 12, 1),
        ),
        createdAt: instant(1),
        modifiedAt: instant(1),
      );
      await commands.saveReminder(reminder);

      final first = await commands.reconcileOccurrenceWindow(
        startInclusive: LocalDate(2026, 12, 2),
        endInclusive: LocalDate(2026, 12, 3),
        cycleConsentGranted: false,
      );
      expect(first.created, hasLength(2));
      expect(first.cancelled, isEmpty);
      expect(
        first.created.every(
          (item) => item.deliveryState == ReminderDeliveryState.pending,
        ),
        isTrue,
      );

      final repeated = await commands.reconcileOccurrenceWindow(
        startInclusive: LocalDate(2026, 12, 2),
        endInclusive: LocalDate(2026, 12, 3),
        cycleConsentGranted: false,
      );
      expect(repeated.created, isEmpty);
      expect(repeated.cancelled, isEmpty);

      await commands.disableReminder(reminder.id);
      final disabled = await commands.reconcileOccurrenceWindow(
        startInclusive: LocalDate(2026, 12, 2),
        endInclusive: LocalDate(2026, 12, 3),
        cycleConsentGranted: false,
      );
      expect(disabled.created, isEmpty);
      expect(disabled.cancelled, hasLength(2));
      expect(
        disabled.cancelled.every(
          (item) => item.deliveryState == ReminderDeliveryState.cancelled,
        ),
        isTrue,
      );

      await commands.saveReminder(
        ReminderDefinition(
          id: reminder.id,
          title: reminder.title,
          trigger: reminder.trigger,
          recurrence: reminder.recurrence,
          createdAt: reminder.createdAt,
          modifiedAt: reminder.modifiedAt,
          enabled: true,
        ),
      );
      final reenabled = await commands.reconcileOccurrenceWindow(
        startInclusive: LocalDate(2026, 12, 2),
        endInclusive: LocalDate(2026, 12, 3),
        cycleConsentGranted: false,
      );
      expect(reenabled.created, isEmpty);
      expect(reenabled.reactivated, hasLength(2));
      expect(
        reenabled.reactivated.map((item) => item.id).toSet(),
        disabled.cancelled.map((item) => item.id).toSet(),
      );
      expect(
        reenabled.reactivated.every(
          (item) => item.deliveryState == ReminderDeliveryState.pending,
        ),
        isTrue,
      );
    },
  );

  test(
    'cycle concealment cancels consent-dependent reminder occurrences',
    () async {
      final application = app();
      application.care.cycle.enableWithConsent(true);
      final reminderId = id(490);
      await application.scheduling.saveReminder(
        ReminderDefinition(
          id: reminderId,
          title: 'Synthetic care preparation reminder',
          trigger: ContextReminderTrigger(
            conditions: const [
              ContextCondition(
                kind: ContextConditionKind.carePreparation,
                requiresCycleConsent: true,
              ),
            ],
          ),
          recurrence: ReminderRecurrenceRule.once(date: LocalDate(2026, 12, 8)),
          createdAt: instant(1),
          modifiedAt: instant(1),
        ),
      );
      const windowDays = 30;
      final start = LocalDate(2026, 12, 6);
      final end = reminderOccurrenceWindowEndInclusive(start, windowDays);
      bool cycleAllowed() =>
          application.care.cycle.enabled &&
          application.care.cycle.consent &&
          !application.care.cycle.hidden;
      final first = application.scheduling.reconcileOccurrenceWindow(
        startInclusive: start,
        endInclusive: end,
        cycleConsentGranted: cycleAllowed(),
      );
      expect(first.created, hasLength(1));
      expect(first.created.single.deliveryState, ReminderDeliveryState.pending);

      application.care.cycle.updateSettings(concealed: true);
      final afterConcealment = application.scheduling.reconcileOccurrenceWindow(
        startInclusive: start,
        endInclusive: end,
        cycleConsentGranted: cycleAllowed(),
      );
      expect(afterConcealment.cancelled, hasLength(1));
      final occurrences = await application.scheduling
          .watchReminderOccurrences(
            ReminderOccurrenceQuery(dateRange: RepositoryDateRange(start, end)),
          )
          .first;
      expect(occurrences, hasLength(1));
      expect(occurrences.single.deliveryState, ReminderDeliveryState.cancelled);
      expect(occurrences.single.id, first.created.single.id);
    },
  );

  test(
    'occasion date changes reconcile linked preparation occurrences',
    () async {
      final application = app();
      final container = ProviderContainer(
        overrides: [databasePersistenceGateProvider.overrideWithValue(false)],
      );
      addTearDown(container.dispose);
      final commands = container.read(schedulingCommandsProvider(application));
      final occasion = Occasion(
        id: id(411),
        title: 'Synthetic anniversary',
        date: LocalDate(2026, 12, 10),
      );
      await commands.saveOccasion(occasion);
      final reminder = ReminderDefinition(
        id: id(412),
        title: 'Prepare for anniversary',
        trigger: EventReminderTrigger(
          occasionId: occasion.id,
          stages: [ReminderTriggerStage(id: 'lead', offsetMinutes: -1440)],
        ),
        recurrence: ReminderRecurrenceRule.once(date: occasion.date),
        createdAt: instant(1),
        modifiedAt: instant(1),
      );
      await commands.saveReminder(reminder);

      final first = await commands.reconcileOccurrenceWindow(
        startInclusive: LocalDate(2026, 12, 1),
        endInclusive: LocalDate(2026, 12, 31),
        cycleConsentGranted: false,
      );
      final prior = first.created.single;
      expect(prior.recurrenceDate, occasion.date);

      await commands.saveOccasion(
        Occasion(
          id: occasion.id,
          title: occasion.title,
          date: LocalDate(2026, 12, 20),
        ),
      );
      final moved = await commands.reconcileOccurrenceWindow(
        startInclusive: LocalDate(2026, 12, 1),
        endInclusive: LocalDate(2026, 12, 31),
        cycleConsentGranted: false,
      );
      expect(moved.created, hasLength(1));
      expect(moved.created.single.recurrenceDate, LocalDate(2026, 12, 20));
      expect(moved.cancelled, hasLength(1));
      expect(moved.cancelled.single.id, prior.id);
    },
  );
}

final class _MemoryCalendarSourceRepository
    implements CalendarSourceRepository {
  _MemoryCalendarSourceRepository(Iterable<CalendarSourceConfiguration> initial)
    : sources = List.of(initial);

  final List<CalendarSourceConfiguration> sources;
  final _changes = StreamController<void>.broadcast(sync: true);

  @override
  Future<CalendarSourceConfiguration?> findById(UuidV4 id) async =>
      sources.where((source) => source.id == id).firstOrNull;

  @override
  Stream<List<CalendarSourceConfiguration>> watchAll() =>
      Stream.multi((output) {
        output.add(List.unmodifiable(sources));
        final subscription = _changes.stream.listen(
          (_) => output.add(List.unmodifiable(sources)),
        );
        output.onCancel = subscription.cancel;
      });

  @override
  Future<void> save(CalendarSourceConfiguration source) async {
    final index = sources.indexWhere((value) => value.id == source.id);
    if (index < 0) {
      sources.add(source);
    } else {
      sources[index] = source;
    }
    _changes.add(null);
  }

  @override
  Future<void> markRemoved(UuidV4 id) async {
    final index = sources.indexWhere((value) => value.id == id);
    if (index < 0) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
    sources[index] = sources[index].markRemoved();
    _changes.add(null);
  }
}
