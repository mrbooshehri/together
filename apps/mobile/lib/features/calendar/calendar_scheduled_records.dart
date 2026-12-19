import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/application_state.dart';
import '../../domain/planning_models.dart';
import '../../domain/reminder_models.dart';
import '../../domain/reminder_reconciliation.dart';
import '../../domain/repository_contracts.dart';
import '../../domain/value_types.dart';
import '../scheduling/scheduling_data_providers.dart';
import 'calendar_category.dart';
import 'calendar_fixtures.dart';

/// A read-only view of scheduled Together records assembled from their
/// canonical session/repository owners. This projection stores no data.
final class CalendarScheduledRecords {
  CalendarScheduledRecords({
    required Iterable<MomentPlan> plans,
    required Iterable<CalendarEvent> events,
    required DateTime today,
  }) : plans = List.unmodifiable(plans),
       events = List.unmodifiable(
         [...events]..sort((a, b) {
           final byDate = compareCalendarEvents(a, b);
           return byDate != 0 ? byDate : (a.id ?? '').compareTo(b.id ?? '');
         }),
       ),
       today = DateUtils.dateOnly(today);

  final List<MomentPlan> plans;
  final List<CalendarEvent> events;
  final DateTime today;

  List<CalendarEvent> get todayEvents => events
      .where((event) => DateUtils.isSameDay(event.date, today))
      .toList(growable: false);

  List<CalendarEvent> get upcomingEvents => events
      .where(
        (event) =>
            event.eligibleForLookingAhead &&
            !DateUtils.dateOnly(event.date).isBefore(today),
      )
      .toList(growable: false);
}

/// Combines the existing reactive schedule owners for Calendar, Agenda and
/// Today. A failed source is kept distinct from a legitimately empty result.
final calendarScheduledRecordsProvider =
    Provider.family<AsyncValue<CalendarScheduledRecords>, ApplicationSessions>((
      ref,
      application,
    ) {
      final plansState = ref.watch(planningPlansProvider(application));
      final occasionsState = ref.watch(planningOccasionsProvider(application));
      final remindersState = ref.watch(
        reminderDefinitionsProvider(application),
      );
      if (plansState.hasError) {
        return AsyncError(plansState.error!, plansState.stackTrace!);
      }
      if (occasionsState.hasError) {
        return AsyncError(occasionsState.error!, occasionsState.stackTrace!);
      }
      if (remindersState.hasError) {
        return AsyncError(remindersState.error!, remindersState.stackTrace!);
      }
      final plans = plansState.asData?.value;
      final occasions = occasionsState.asData?.value;
      final reminders = remindersState.asData?.value;
      if (plans == null || occasions == null || reminders == null) {
        return const AsyncLoading();
      }

      final now = application.clock();
      final start = LocalDate(now.year, now.month, now.day);
      final reconciliationState = ref.watch(
        reminderOccurrenceReconciliationProvider((application, start, 366)),
      );
      if (reconciliationState.hasError) {
        return AsyncError(
          reconciliationState.error!,
          reconciliationState.stackTrace!,
        );
      }
      if (reconciliationState.isLoading) return const AsyncLoading();
      final occurrenceState = ref.watch(
        reminderOccurrencesProvider((
          application,
          ReminderOccurrenceQuery(
            dateRange: RepositoryDateRange(
              start,
              reminderOccurrenceWindowEndInclusive(start, 366),
            ),
          ),
        )),
      );
      if (occurrenceState.hasError) {
        return AsyncError(occurrenceState.error!, occurrenceState.stackTrace!);
      }
      final occurrences = occurrenceState.asData?.value;
      if (occurrences == null) return const AsyncLoading();

      final stepsByPlan = <UuidV4, List<PlanStep>>{};
      final milestonesByPlan = <UuidV4, List<PlanMilestone>>{};
      for (final plan in plans) {
        final stepsState = ref.watch(
          planningStepsProvider((application, plan.id)),
        );
        if (stepsState.hasError) {
          return AsyncError(stepsState.error!, stepsState.stackTrace!);
        }
        final steps = stepsState.asData?.value;
        if (steps == null) return const AsyncLoading();
        stepsByPlan[plan.id] = steps;

        if (plan.planType == PlanType.special) {
          final milestonesState = ref.watch(
            planningMilestonesProvider((application, plan.id)),
          );
          if (milestonesState.hasError) {
            return AsyncError(
              milestonesState.error!,
              milestonesState.stackTrace!,
            );
          }
          final milestones = milestonesState.asData?.value;
          if (milestones == null) return const AsyncLoading();
          milestonesByPlan[plan.id] = milestones;
        }
      }

      return AsyncData(
        projectCalendarScheduledRecords(
          plans: plans,
          occasions: occasions,
          stepsByPlan: stepsByPlan,
          milestonesByPlan: milestonesByPlan,
          reminders: reminders,
          reminderOccurrences: occurrences,
          today: now,
        ),
      );
    });

/// Pure adapter from canonical records to the existing calendar presentation
/// model. Days/times remain local civil values and are never guessed for
/// undated records.
CalendarScheduledRecords projectCalendarScheduledRecords({
  required Iterable<MomentPlan> plans,
  required Iterable<Occasion> occasions,
  required Map<UuidV4, List<PlanStep>> stepsByPlan,
  required Map<UuidV4, List<PlanMilestone>> milestonesByPlan,
  Iterable<ReminderDefinition> reminders = const [],
  Iterable<ReminderOccurrence> reminderOccurrences = const [],
  required DateTime today,
}) {
  final planValues = plans.toList(growable: false);
  final occasionValues = occasions.toList(growable: false);
  final occasionsById = {for (final item in occasionValues) item.id: item};
  final remindersById = {for (final item in reminders) item.id: item};
  final events = <CalendarEvent>[
    for (final occasion in occasionValues)
      _calendarEvent(
        id: 'occasion:${occasion.id.value}',
        title: occasion.title,
        date: _dateTime(occasion.date, occasion.time),
        time: _timeOfDay(occasion.time),
        category: CalendarCategory.occasion,
        eligibleForLookingAhead: !DateTime(
          occasion.date.year,
          occasion.date.month,
          occasion.date.day,
        ).isBefore(DateUtils.dateOnly(today)),
      ),
    for (final plan in planValues)
      if (plan.status != MomentPlanStatus.draft)
        if (_planTarget(plan, occasionsById) case final target?)
          _calendarEvent(
            id: 'plan:${plan.id.value}',
            title: plan.title,
            date: target.$1,
            time: target.$2,
            category: CalendarCategory.plan,
            notes: 'Plan · ${_label(plan.status.name)}',
            eligibleForLookingAhead:
                plan.status != MomentPlanStatus.completed &&
                plan.status != MomentPlanStatus.cancelled,
          ),
    for (final plan in planValues)
      for (final step in stepsByPlan[plan.id] ?? const <PlanStep>[])
        if (_stepTarget(step) case final target?)
          _calendarEvent(
            id: 'task:${step.id.value}',
            title: step.title,
            date: target.$1,
            time: target.$2,
            category: CalendarCategory.plan,
            notes:
                'Preparation for ${plan.title} · ${_label(step.status.name)}',
            eligibleForLookingAhead:
                (step.status == PlanStepStatus.pending ||
                    step.status == PlanStepStatus.inProgress) &&
                plan.status != MomentPlanStatus.completed &&
                plan.status != MomentPlanStatus.cancelled,
          ),
    for (final plan in planValues)
      for (final milestone
          in milestonesByPlan[plan.id] ?? const <PlanMilestone>[])
        if (milestone.targetDate case final date?)
          _calendarEvent(
            id: 'milestone:${milestone.id.value}',
            title: milestone.name,
            date: _dateTime(date, null),
            category: CalendarCategory.plan,
            notes: 'Milestone for ${plan.title} · ${milestone.status.code}',
            eligibleForLookingAhead:
                milestone.status == PlanMilestoneStatus.upcoming &&
                plan.status != MomentPlanStatus.completed &&
                plan.status != MomentPlanStatus.cancelled,
          ),
    for (final occurrence in reminderOccurrences)
      if (occurrence.deliveryState == ReminderDeliveryState.pending ||
          occurrence.deliveryState == ReminderDeliveryState.scheduled)
        if (remindersById[occurrence.reminderId] case final reminder?)
          if (reminderOccurrenceTarget(occurrence, reminder, occasionsById)
              case final target?)
            _calendarEvent(
              id: 'reminder:${occurrence.id.value}',
              title: reminder.title,
              date: target.$1,
              time: target.$2,
              category: CalendarCategory.reminder,
              notes: _reminderNote(occurrence, reminder, occasionsById),
              eligibleForLookingAhead: !DateUtils.dateOnly(target.$1)
                  .isBefore(DateUtils.dateOnly(today)),
            ),
  ];
  return CalendarScheduledRecords(
    plans: planValues,
    events: events,
    today: today,
  );
}

(DateTime, TimeOfDay?)? reminderOccurrenceTarget(
  ReminderOccurrence occurrence,
  ReminderDefinition reminder,
  Map<UuidV4, Occasion> occasions,
) {
  final decision = occurrence.decision;
  if (decision != null) {
    return (
      _dateTime(decision.selectedDate, decision.selectedTime),
      _timeOfDay(decision.selectedTime),
    );
  }
  if (reminder.trigger case final EventReminderTrigger trigger) {
    final occasion = occasions[trigger.occasionId];
    final stage = trigger.stages
        .where((item) => item.id == occurrence.stageId)
        .firstOrNull;
    if (occasion == null || stage == null) return null;
    if (occasion.time == null && stage.offsetMinutes % 1440 != 0) {
      return null;
    }
    final base = DateTime.utc(
      occasion.date.year,
      occasion.date.month,
      occasion.date.day,
      occasion.time?.hour ?? 0,
      occasion.time?.minute ?? 0,
    );
    final target = base.add(Duration(minutes: stage.offsetMinutes));
    return (
      DateTime(
        target.year,
        target.month,
        target.day,
        target.hour,
        target.minute,
      ),
      occasion.time == null
          ? null
          : TimeOfDay(hour: target.hour, minute: target.minute),
    );
  }
  return (_dateTime(occurrence.recurrenceDate, null), null);
}

String _reminderNote(
  ReminderOccurrence occurrence,
  ReminderDefinition reminder,
  Map<UuidV4, Occasion> occasions,
) {
  final stage = occurrence.stageId.replaceAll('_', ' ');
  if (reminder.trigger case final EventReminderTrigger trigger) {
    final occasion = occasions[trigger.occasionId];
    if (occasion != null) {
      return 'Preparation for ${occasion.title} · $stage · Delivery not scheduled';
    }
  }
  return 'Reminder · $stage · Delivery not scheduled';
}

(DateTime, TimeOfDay?)? _planTarget(
  MomentPlan plan,
  Map<UuidV4, Occasion> occasions,
) {
  final anchor = plan.scheduleAnchor;
  final date = anchor.kind == PlanAnchorKind.occasion
      ? occasions[anchor.occasionId]?.date
      : anchor.date;
  if (date == null) return null;
  final time = anchor.kind == PlanAnchorKind.occasion
      ? occasions[anchor.occasionId]?.time
      : anchor.time;
  return (_dateTime(date, time), _timeOfDay(time));
}

(DateTime, TimeOfDay?)? _stepTarget(PlanStep step) {
  final revision = step.scheduleRevisions.isEmpty
      ? null
      : step.scheduleRevisions.last;
  final date = revision?.date ?? step.deadline;
  if (date == null) return null;
  final time = revision?.time;
  return (_dateTime(date, time), _timeOfDay(time));
}

CalendarEvent _calendarEvent({
  required String id,
  required String title,
  required DateTime date,
  required CalendarCategory category,
  required bool eligibleForLookingAhead,
  TimeOfDay? time,
  String? notes,
}) => CalendarEvent(
  id: id,
  title: title,
  date: date,
  time: time,
  category: category,
  source: 'Together activities',
  notes: notes,
  actionable: false,
  eligibleForLookingAhead: eligibleForLookingAhead,
);

DateTime _dateTime(LocalDate date, LocalTime? time) => DateTime(
  date.year,
  date.month,
  date.day,
  time?.hour ?? 0,
  time?.minute ?? 0,
);

TimeOfDay? _timeOfDay(LocalTime? time) =>
    time == null ? null : TimeOfDay(hour: time.hour, minute: time.minute);

String _label(String value) => value
    .replaceAllMapped(RegExp(r'([A-Z])'), (match) => ' ${match[1]}')
    .replaceAll('_', ' ')
    .trim();
