import 'package:flutter_test/flutter_test.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/care/care_activity_library.dart';
import 'package:together/features/care/care_fixtures.dart';
import 'package:together/features/care/care_inventory.dart';
import 'package:together/features/care/care_preferences_model.dart';

import '../support/activity_definition_builder.dart';

void main() {
  final now = DateTime(2026, 12, 1, 10);

  test('uses the approved defaults and normalizes optional text', () {
    final activity = testActivityDefinition(
      id: 'tea',
      name: '  Make her favorite tea  ',
      personalNotes: '   ',
      preparationNotes: 'Should not be active',
    );

    expect(activity.name, 'Make her favorite tea');
    expect(activity.category, ActivityCategory.comfort);
    expect(activity.context, CareContext.anyTime);
    expect(activity.estimatedDurationMinutes, isNull);
    expect(activity.personalNotes, isNull);
    expect(activity.requiresPreparation, isFalse);
    expect(activity.preparationNotes, isNull);
    expect(activity.planningAvailable, isTrue);
    expect(activity.createdAt.toDateTime(), isA<DateTime>());
    expect(activity.modifiedAt, activity.createdAt);
  });

  test('rejects blank identity, blank names and invalid durations', () {
    expect(() => UuidV4.parse(' '), throwsFormatException);
    expect(
      () => testActivityDefinition(id: 'tea', name: '  '),
      throwsArgumentError,
    );
    expect(
      () => testActivityDefinition(
        id: 'tea',
        name: 'Tea',
        estimatedDurationMinutes: 0,
      ),
      throwsArgumentError,
    );
    expect(
      () => testActivityDefinition(
        id: 'tea',
        name: 'Tea',
        estimatedDurationMinutes: -1,
      ),
      throwsArgumentError,
    );
  });

  test('matches only active explicitly shared activity contexts', () {
    final everyday = testActivityDefinition(
      id: 'everyday-context',
      name: 'Everyday gesture',
      context: CareContext.everydayCare,
    );
    final everydayPreference = CarePreference(
      id: 'everyday-pref',
      title: 'Quiet time is welcome',
      category: PreferenceCategory.comfort,
      type: PreferenceType.like,
      context: PreferenceContext.everyday,
      duration: PreferenceDuration.untilChanged,
      createdAt: now,
      updatedAt: now,
    );
    final cyclePreference = CarePreference(
      id: 'cycle-pref',
      title: 'Prepare a warm pack',
      category: PreferenceCategory.comfort,
      type: PreferenceType.like,
      context: PreferenceContext.preparation,
      duration: PreferenceDuration.untilChanged,
      createdAt: now,
      updatedAt: now,
    );
    final expired = CarePreference(
      id: 'expired-pref',
      title: 'Temporary note',
      category: PreferenceCategory.practical,
      type: PreferenceType.dislike,
      context: PreferenceContext.everyday,
      duration: PreferenceDuration.temporary,
      expiresOn: DateTime(2026, 11, 30),
      createdAt: now,
      updatedAt: now,
    );

    expect(
      preferencesForCareActivity(
        activity: everyday,
        preferences: [everydayPreference, cyclePreference, expired],
        now: now,
      ),
      [everydayPreference],
    );
    expect(
      preferencesForCareActivity(
        activity: testActivityDefinition(
          id: 'prep-context',
          name: 'Preparation activity',
          context: CareContext.periodPreparation,
        ),
        preferences: [cyclePreference],
        now: now,
        allowCycleContexts: true,
      ),
      [cyclePreference],
    );
    expect(
      preferencesForCareActivity(
        activity: testActivityDefinition(
          id: 'prep-context-hidden',
          name: 'Preparation activity',
          context: CareContext.periodPreparation,
        ),
        preferences: [cyclePreference],
        now: now,
      ),
      isEmpty,
    );
  });

  test(
    'creation, editing and deletion preserve identity and creation time',
    () {
      final session = CareActivitySession();
      final createdAt = DateTime(2026, 11, 1);
      final activity = testActivityDefinition(
        id: 'dinner',
        name: 'Take care of dinner',
        createdAt: createdAt,
        lastModifiedAt: createdAt,
      );

      expect(session.create(activity, now: now), isNull);
      expect(session.totalCount, 1);
      expect(
        session.activities.single.createdAt.toDateTime(),
        createdAt.toUtc(),
      );

      final editedAt = now.add(const Duration(hours: 2));
      final edited = testActivityDefinition(
        id: 'dinner',
        name: 'Take care of dinner together',
        category: ActivityCategory.qualityTime,
        createdAt: DateTime(2000),
      );
      expect(session.update(edited, now: editedAt), isNull);
      expect(session.activities.single.id, activity.id);
      expect(
        session.activities.single.createdAt.toDateTime(),
        createdAt.toUtc(),
      );
      expect(
        session.activities.single.modifiedAt.toDateTime(),
        editedAt.toUtc(),
      );
      expect(session.activities.single.name, 'Take care of dinner together');

      expect(session.remove(activity.id.toString()), isTrue);
      expect(session.remove('missing'), isFalse);
      expect(session.totalCount, 0);
    },
  );

  test(
    'create rejects duplicate identifiers and update rejects missing items',
    () {
      final session = CareActivitySession(
        activities: [testActivityDefinition(id: 'tea', name: 'Make tea')],
      );

      expect(
        session.create(
          testActivityDefinition(id: 'tea', name: 'Another tea'),
          now: now,
        ),
        isNotNull,
      );
      expect(
        session.update(
          testActivityDefinition(id: 'missing', name: 'Missing'),
          now: now,
        ),
        isNotNull,
      );
      expect(session.totalCount, 1);
    },
  );

  test('pause and resume only change planning availability', () {
    final session = CareActivitySession(
      activities: [
        testActivityDefinition(
          id: 'prepare',
          name: 'Prepare essentials',
          category: ActivityCategory.preparation,
          context: CareContext.periodPreparation,
          estimatedDurationMinutes: 20,
          personalNotes: 'Fictional note',
          requiresPreparation: true,
          preparationNotes: 'Gather supplies',
          createdAt: DateTime(2026, 11, 1),
        ),
      ],
    );
    final before = session.activities.single;

    expect(
      session.setPlanningAvailable(before.id.toString(), false, now: now),
      isTrue,
    );
    final paused = session.activities.single;
    expect(paused.planningAvailable, isFalse);
    expect(paused.id, before.id);
    expect(paused.name, before.name);
    expect(paused.category, before.category);
    expect(paused.context, before.context);
    expect(paused.estimatedDurationMinutes, before.estimatedDurationMinutes);
    expect(paused.personalNotes, before.personalNotes);
    expect(paused.requiresPreparation, before.requiresPreparation);
    expect(paused.preparationNotes, before.preparationNotes);
    expect(paused.createdAt, before.createdAt);
    expect(paused.modifiedAt.toDateTime(), now.toUtc());

    expect(
      session.setPlanningAvailable(
        before.id.toString(),
        true,
        now: now.add(const Duration(days: 1)),
      ),
      isTrue,
    );
    expect(session.activities.single.planningAvailable, isTrue);
    expect(session.setPlanningAvailable('missing', false, now: now), isFalse);
  });

  test('duplicate draft has an independent id and is not inserted', () {
    final session = CareActivitySession(
      activities: [
        testActivityDefinition(
          id: 'quiet',
          name: 'Plan a quiet evening',
          category: ActivityCategory.qualityTime,
          createdAt: DateTime(2026, 10, 1),
        ),
      ],
    );
    final original = session.activities.single;

    final draft = session.duplicateDraft(
      original.id.toString(),
      newId: testActivityId('quiet-copy'),
      now: now,
    )!;
    expect(session.totalCount, 1);
    expect(draft.id.toString(), testActivityId('quiet-copy'));
    expect(draft.name, original.name);
    expect(draft.category, original.category);
    expect(draft.createdAt.toDateTime(), now.toUtc());

    final editedDraft = draft.copyWith(name: 'A new quiet evening');
    expect(original.name, 'Plan a quiet evening');
    expect(session.create(editedDraft, now: now), isNull);
    expect(session.totalCount, 2);
    expect(session.activities.first.name, original.name);
  });

  test('filters by category and reports total and available counts', () {
    final session = CareActivitySession(
      activities: [
        testActivityDefinition(id: 'tea', name: 'Make tea'),
        testActivityDefinition(
          id: 'dinner',
          name: 'Take care of dinner',
          category: ActivityCategory.practicalHelp,
        ),
        testActivityDefinition(
          id: 'quiet',
          name: 'Plan a quiet evening',
          category: ActivityCategory.qualityTime,
          planningAvailable: false,
        ),
      ],
    );

    expect(
      session
          .filterByCategory(ActivityCategory.comfort)
          .map((a) => a.id.toString()),
      [testActivityId('tea')],
    );
    expect(session.filterByCategory(null), hasLength(3));
    expect(session.totalCount, 3);
    expect(session.planningAvailableCount, 2);
  });

  test(
    'normal session is empty and demo fixtures stay in their own session',
    () {
      final normal = CareActivitySession();
      final demo = CareActivitySession(
        activities: careActivityDemoFixtures(now),
      );
      final cycleRecord = CycleRecord(
        id: 'cycle-record',
        start: DateTime(2026, 11, 1),
        end: DateTime(2026, 11, 4),
        createdAt: DateTime(2026, 11, 1),
        updatedAt: DateTime(2026, 11, 4),
        notes: 'Separate cycle note',
      );
      final cycle = CycleSession(
        enabled: true,
        consent: true,
        records: [cycleRecord],
      );
      final inventory = <InventoryItem>[
        const InventoryItem(
          id: 'inventory-item',
          name: 'Tea',
          category: InventoryCategory.food,
          quantity: 2,
          minimum: 1,
          unit: 'items',
        ),
      ];
      final preferences = <CarePreference>[
        CarePreference(
          id: 'preference',
          title: 'Favorite tea',
          category: PreferenceCategory.food,
          type: PreferenceType.like,
          context: PreferenceContext.anyTime,
          duration: PreferenceDuration.untilChanged,
          createdAt: now,
          updatedAt: now,
        ),
      ];

      expect(normal.activities, isEmpty);
      expect(demo.activities, hasLength(5));
      expect(
        demo.activities.map((activity) => activity.category).toSet(),
        containsAll(ActivityCategory.values),
      );
      expect(
        demo.activities.map((activity) => activity.context).toSet(),
        containsAll(CareContext.values),
      );
      expect(
        demo.activities.map((activity) => activity.name),
        contains('Make her favorite tea'),
      );
      expect(
        demo.activities.map((activity) => activity.name),
        contains('Take care of dinner'),
      );
      expect(
        demo.activities.map((activity) => activity.name),
        contains('Prepare her essentials'),
      );
      expect(
        demo.activities.map((activity) => activity.name),
        contains('Ask what would help'),
      );
      expect(
        demo.activities.map((activity) => activity.name),
        contains('Plan a quiet evening'),
      );

      expect(demo.remove(demo.activities.first.id.toString()), isTrue);
      expect(demo.totalCount, 4);
      expect(cycle.records, [cycleRecord]);
      expect(cycle.records.single.notes, 'Separate cycle note');
      expect(cycle.enabled, isTrue);
      expect(inventory, hasLength(1));
      expect(preferences, hasLength(1));
      expect(normal.activities, isEmpty);
    },
  );
}
