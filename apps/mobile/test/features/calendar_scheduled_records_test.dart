import 'package:flutter_test/flutter_test.dart';
import 'package:together/domain/planning_models.dart';
import 'package:together/domain/reminder_models.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/calendar/calendar_category.dart';
import 'package:together/features/calendar/calendar_scheduled_records.dart';

void main() {
  final now = DateTime(2026, 12, 17, 9);

  test(
    'projects canonical dated records once and keeps undated plans absent',
    () {
      final plan = _plan(1, 'Winter trip', date: LocalDate(2026, 12, 20));
      final undated = _plan(2, 'Someday', date: null);
      final occasion = Occasion(
        id: _id(3),
        title: 'Anniversary',
        date: LocalDate(2026, 12, 24),
      );
      final linkedPlan = _plan(
        4,
        'Anniversary dinner',
        anchor: PlanScheduleAnchor.occasion(occasion.id),
      );
      final step = PlanStep(
        id: _id(5),
        planId: plan.id,
        title: 'Book a table',
        isRequired: true,
        deadline: LocalDate(2026, 12, 19),
      );
      final milestone = PlanMilestone(
        id: _id(6),
        planId: plan.id,
        name: 'Choose a place',
        targetDate: LocalDate(2026, 12, 18),
        notes: null,
        status: PlanMilestoneStatus.upcoming,
        createdAt: _instant,
        updatedAt: _instant,
      );

      final result = projectCalendarScheduledRecords(
        plans: [plan, undated, linkedPlan],
        occasions: [occasion],
        stepsByPlan: {
          plan.id: [step],
        },
        milestonesByPlan: {
          plan.id: [milestone],
        },
        today: now,
      );

      expect(result.plans, [plan, undated, linkedPlan]);
      expect(result.events.map((event) => event.id), [
        'milestone:${milestone.id.value}',
        'task:${step.id.value}',
        'plan:${plan.id.value}',
        'occasion:${occasion.id.value}',
        'plan:${linkedPlan.id.value}',
      ]);
      expect(result.events.map((event) => event.id).toSet().length, 5);
      expect(result.events.first.category, CalendarCategory.plan);
      expect(result.events.first.actionable, isFalse);
      expect(result.events.where((event) => event.title == 'Someday'), isEmpty);
      expect(
        result.events
            .singleWhere((event) => event.title == 'Anniversary dinner')
            .date,
        DateTime(2026, 12, 24),
      );
    },
  );

  test('Looking ahead excludes terminal and unavailable records', () {
    final upcoming = _plan(11, 'Upcoming', date: LocalDate(2026, 12, 18));
    final completed = _plan(
      12,
      'Completed',
      date: LocalDate(2026, 12, 19),
      status: MomentPlanStatus.completed,
    );
    final cancelled = _plan(
      13,
      'Cancelled',
      date: LocalDate(2026, 12, 20),
      status: MomentPlanStatus.cancelled,
    );
    final draft = _plan(
      14,
      'Draft',
      date: LocalDate(2026, 12, 21),
      status: MomentPlanStatus.draft,
    );
    final pastOccasion = Occasion(
      id: _id(15),
      title: 'Past occasion',
      date: LocalDate(2026, 12, 16),
    );
    final result = projectCalendarScheduledRecords(
      plans: [upcoming, completed, cancelled, draft],
      occasions: [pastOccasion],
      stepsByPlan: const {},
      milestonesByPlan: const {},
      today: now,
    );

    expect(result.upcomingEvents.map((event) => event.title), ['Upcoming']);
    expect(result.events.map((event) => event.title), contains('Completed'));
    expect(result.events.map((event) => event.title), isNot(contains('Draft')));
    expect(
      result.events.map((event) => event.title),
      contains('Past occasion'),
    );
  });

  test('today includes today, while upcoming keeps local civil dates', () {
    final todayPlan = _plan(21, 'Today', date: LocalDate(2026, 12, 17));
    final result = projectCalendarScheduledRecords(
      plans: [todayPlan],
      occasions: const [],
      stepsByPlan: const {},
      milestonesByPlan: const {},
      today: now,
    );

    expect(result.todayEvents.single.date, DateTime(2026, 12, 17));
    expect(result.upcomingEvents.single.date, DateTime(2026, 12, 17));
  });

  test('projects event preparation at its local relative stage date', () {
    final occasion = Occasion(
      id: _id(31),
      title: 'Anniversary',
      date: LocalDate(2026, 12, 24),
      time: LocalTime(10, 0),
      timeZoneId: TimeZoneId.parse('Asia/Tehran'),
    );
    final reminder = ReminderDefinition(
      id: _id(32),
      title: 'Prepare for anniversary',
      trigger: EventReminderTrigger(
        occasionId: occasion.id,
        stages: [ReminderTriggerStage(id: 'one_day', offsetMinutes: -1440)],
      ),
      recurrence: ReminderRecurrenceRule.once(date: occasion.date),
      createdAt: _instant,
      modifiedAt: _instant,
    );
    final occurrence = ReminderOccurrence(
      id: _id(33),
      reminderId: reminder.id,
      recurrenceDate: occasion.date,
      stageId: 'one_day',
    );

    final result = projectCalendarScheduledRecords(
      plans: const [],
      occasions: [occasion],
      stepsByPlan: const {},
      milestonesByPlan: const {},
      reminders: [reminder],
      reminderOccurrences: [occurrence],
      today: now,
    );

    final event = result.events.singleWhere(
      (item) => item.category == CalendarCategory.reminder,
    );
    expect(event.id, 'reminder:${occurrence.id.value}');
    expect(event.category, CalendarCategory.reminder);
    expect(event.date, DateTime(2026, 12, 23, 10));
    expect(event.time?.hour, 10);
    expect(event.notes, contains('Preparation for Anniversary'));
    expect(event.notes, contains('Delivery not scheduled'));
    expect(event.actionable, isFalse);
  });

  test('all-day occasion preparation stays date-only', () {
    final occasion = Occasion(
      id: _id(41),
      title: 'All-day anniversary',
      date: LocalDate(2026, 12, 24),
    );
    final reminder = ReminderDefinition(
      id: _id(42),
      title: 'Prepare for anniversary',
      trigger: EventReminderTrigger(
        occasionId: occasion.id,
        stages: [ReminderTriggerStage(id: 'one_day', offsetMinutes: -1440)],
      ),
      recurrence: ReminderRecurrenceRule.once(date: occasion.date),
      createdAt: _instant,
      modifiedAt: _instant,
    );
    final occurrence = ReminderOccurrence(
      id: _id(43),
      reminderId: reminder.id,
      recurrenceDate: occasion.date,
      stageId: 'one_day',
    );

    final result = projectCalendarScheduledRecords(
      plans: const [],
      occasions: [occasion],
      stepsByPlan: const {},
      milestonesByPlan: const {},
      reminders: [reminder],
      reminderOccurrences: [occurrence],
      today: now,
    );

    final event = result.events.singleWhere(
      (item) => item.category == CalendarCategory.reminder,
    );
    expect(event.date, DateTime(2026, 12, 23));
    expect(event.time, isNull);
  });
}

MomentPlan _plan(
  int suffix,
  String title, {
  LocalDate? date,
  PlanScheduleAnchor? anchor,
  MomentPlanStatus status = MomentPlanStatus.planned,
}) => MomentPlan(
  id: _id(suffix),
  title: title,
  planType: PlanType.simple,
  scheduleAnchor: anchor ?? PlanScheduleAnchor.standalone(date: date),
  status: status,
  createdAt: _instant,
  modifiedAt: _instant,
);

final _instant = UtcInstant.fromMicrosecondsSinceEpoch(1_800_000_000_000);

UuidV4 _id(int suffix) => UuidV4.parse(
  '00000000-0000-4000-8000-${suffix.toString().padLeft(12, '0')}',
);
