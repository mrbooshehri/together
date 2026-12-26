import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/application_state.dart';
import 'package:together/app/demo_configuration.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/domain/activity_snapshot.dart';
import 'package:together/domain/activity_definition.dart';
import 'package:together/domain/availability_models.dart';
import 'package:together/domain/canonical_care_models.dart';
import 'package:together/domain/planning_models.dart';
import 'package:together/domain/recorded_actions.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/agenda/agenda_data.dart';
import 'package:together/features/calendar/calendar_category.dart';
import 'package:together/features/calendar/calendar_fixtures.dart';
import 'package:together/features/today/today_page.dart';
import 'package:together/features/today/today_suggestions.dart';
import 'package:together/features/care/care_preferences_model.dart';
import 'package:together/l10n/app_localizations.dart';
import 'package:together/storage/database_providers.dart';

import '../../design_system/test_font_loader.dart';

void main() {
  setUpAll(loadTogetherTestFonts);
  testWidgets('Today empty schedule uses the shared horizontal card heading', (
    tester,
  ) async {
    final app = ApplicationSessions.create(
      clock: () => DateTime(2026, 6, 15, 9),
      demoSettings: const DemoSettings(),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databasePersistenceGateProvider.overrideWithValue(false),
          onboardingSettingsStorageProvider.overrideWithValue(
            _OnboardingStorage()..completed = true,
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: TogetherTheme.light(),
          home: TodayPage(
            onProfile: () {},
            onCalendar: () {},
            onInsights: () {},
            onPlanning: () {},
            bottomPadding: 24,
            clock: app.clock,
            sessions: app,
            demoSettings: const DemoSettings(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final title = find.text('Nothing scheduled for today.');
    await tester.ensureVisible(title);
    await tester.pumpAndSettle();
    final icon = find.byIcon(Icons.calendar_today_outlined);
    final row = find.ancestor(of: title, matching: find.byType(Row)).first;
    expect(find.descendant(of: row, matching: icon), findsOneWidget);
    expect(tester.getCenter(icon).dy, closeTo(tester.getCenter(title).dy, 2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Today completion is not reported as a recorded action', (
    tester,
  ) async {
    final app = ApplicationSessions.create(
      clock: () => DateTime(2026, 6, 15, 9),
      demoSettings: const DemoSettings(today: true),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databasePersistenceGateProvider.overrideWithValue(false),
          onboardingSettingsStorageProvider.overrideWithValue(
            _OnboardingStorage()..completed = true,
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: TogetherTheme.light(),
          home: TodayPage(
            onProfile: () {},
            onCalendar: () {},
            onInsights: () {},
            onPlanning: () {},
            bottomPadding: 24,
            clock: app.clock,
            sessions: app,
            demoSettings: const DemoSettings(today: true),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Done'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(find.text('Marked complete.'), findsNWidgets(2));
    expect(find.text('A little moment recorded.'), findsNothing);
    expect(app.recordedActions.history, isNull);
  });

  testWidgets('Today agenda uses time-led canonical records', (tester) async {
    final app = ApplicationSessions.create(
      clock: () => DateTime(2026, 6, 15, 9),
      demoSettings: const DemoSettings(),
    );
    final agenda = AgendaSession(
      items: [
        AgendaItem(
          CalendarEvent(
            title: 'Synthetic all-day occasion',
            date: DateTime(2026, 6, 15),
            category: CalendarCategory.occasion,
            source: 'Together occasions',
          ),
        ),
        AgendaItem(
          CalendarEvent(
            title: 'Synthetic timed plan',
            date: DateTime(2026, 6, 15),
            time: const TimeOfDay(hour: 19, minute: 0),
            endTime: const TimeOfDay(hour: 20, minute: 0),
            category: CalendarCategory.plan,
            source: 'Together activities',
            actionable: true,
          ),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databasePersistenceGateProvider.overrideWithValue(false),
          onboardingSettingsStorageProvider.overrideWithValue(
            _OnboardingStorage()..completed = true,
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: TogetherTheme.light(),
          home: TodayPage(
            onProfile: () {},
            onCalendar: () {},
            onInsights: () {},
            onPlanning: () {},
            bottomPadding: 24,
            clock: app.clock,
            sessions: app,
            agendaSession: agenda,
            demoSettings: const DemoSettings(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Synthetic timed plan'));
    await tester.pumpAndSettle();

    expect(find.text('All day'), findsOneWidget);
    expect(find.text('7:00 PM – 8:00 PM'), findsOneWidget);
    expect(find.text('Synthetic all-day occasion'), findsOneWidget);
    expect(find.text('Synthetic timed plan'), findsOneWidget);
    final card = find
        .ancestor(
          of: find.text('Synthetic timed plan'),
          matching: find.byType(TogetherCard),
        )
        .first;
    expect(
      find.descendant(
        of: card,
        matching: find.byIcon(Icons.check_circle_outline),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Complete Synthetic timed plan'));
    await tester.pumpAndSettle();
    expect(agenda.isCompleted(agenda.items.last.id), isTrue);
    expect(app.recordedActions.history, isNull);
  });

  testWidgets('Today agenda cards fit supported widths and 2x text', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 1100);
    tester.platformDispatcher.textScaleFactorTestValue = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    for (final width in [320.0, 360.0, 393.0, 430.0, 600.0]) {
      for (final scale in [1.0, 2.0]) {
        tester.view.physicalSize = Size(width, 1100);
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        final app = ApplicationSessions.create(
          clock: () => DateTime(2026, 6, 15, 9),
          demoSettings: const DemoSettings(),
        );
        final agenda = AgendaSession(
          items: [
            AgendaItem(
              CalendarEvent(
                id: 'responsive-all-day',
                title: 'A thoughtful anniversary',
                date: DateTime(2026, 6, 15),
                category: CalendarCategory.occasion,
                source: 'Together occasions',
              ),
            ),
            AgendaItem(
              CalendarEvent(
                id: 'responsive-timed',
                title: 'Dinner together',
                date: DateTime(2026, 6, 15),
                time: const TimeOfDay(hour: 19, minute: 0),
                endTime: const TimeOfDay(hour: 20, minute: 0),
                category: CalendarCategory.plan,
                source: 'Together plans',
                actionable: true,
              ),
            ),
          ],
        );
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databasePersistenceGateProvider.overrideWithValue(false),
              onboardingSettingsStorageProvider.overrideWithValue(
                _OnboardingStorage()..completed = true,
              ),
            ],
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme: TogetherTheme.light(),
              home: TodayPage(
                onProfile: () {},
                onCalendar: () {},
                onInsights: () {},
                onPlanning: () {},
                bottomPadding: 24,
                clock: app.clock,
                sessions: app,
                agendaSession: agenda,
                demoSettings: const DemoSettings(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('Dinner together'),
          120,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(find.text('A thoughtful anniversary'), findsOneWidget);
        expect(find.text('Dinner together'), findsOneWidget);
        expect(
          tester
              .getSize(
                find.byKey(const ValueKey('today-agenda-responsive-all-day')),
              )
              .width,
          closeTo(width - 48, .1),
        );
        expect(
          tester
              .getSize(
                find.byKey(
                  const ValueKey('today-agenda-time-responsive-timed'),
                ),
              )
              .width,
          lessThanOrEqualTo(128),
        );
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets('first-run orientation is skippable and keeps Today usable', (
    tester,
  ) async {
    final storage = _OnboardingStorage();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onboardingSettingsStorageProvider.overrideWithValue(storage),
          databasePersistenceGateProvider.overrideWithValue(false),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: TogetherTheme.light(),
          home: TodayPage(
            onProfile: () {},
            onCalendar: () {},
            onInsights: () {},
            onPlanning: () {},
            bottomPadding: 24,
            clock: () => DateTime(2026, 6, 15, 9),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('today-first-run-orientation')),
      findsOneWidget,
    );
    expect(find.textContaining('Content is session-only;'), findsOneWidget);
    expect(find.textContaining('Together can ask Android'), findsOneWidget);
    expect(
      tester
          .widget<SwitchListTile>(
            find.byKey(const ValueKey('onboarding-application-lock-toggle')),
          )
          .value,
      isTrue,
    );
    expect(find.text('Make the little things count.'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('today-first-run-start')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('today-first-run-orientation')),
      findsNothing,
    );
    expect(storage.completed, isTrue);
    expect(find.text('Make the little things count.'), findsOneWidget);
  });

  testWidgets('Today shows recent canonical recorded moments', (tester) async {
    final app = ApplicationSessions.create(
      clock: () => DateTime(2026, 6, 15, 9),
      demoSettings: const DemoSettings(),
    );
    ActivitySnapshot snapshot(String name) => ActivitySnapshot(
      activityName: name,
      categoryCode: ActivityCategoryCode.careComfort,
      contextCodes: [ActivityContextCode.anyTime],
      estimatedDurationMinutes: null,
      requiresPreparation: false,
    );
    for (final (id, name, day) in [
      ('00000000-0000-4000-8000-000000000201', 'Earlier walk', 13),
      ('00000000-0000-4000-8000-000000000202', 'Recent shared tea', 15),
      ('00000000-0000-4000-8000-000000000203', 'Thoughtful message', 15),
    ]) {
      final activity = snapshot(name);
      app.recordedActions.append(
        RecordedAction(
          id: UuidV4.parse(id),
          occurredAt: UtcInstant.fromDateTime(DateTime.utc(2026, 6, day, 9)),
          originalLocalDate: LocalDate(2026, 6, day),
          timeZoneId: TimeZoneId.parse('Asia/Tehran'),
          snapshot: activity,
          categoryCode: activity.categoryCode,
          origin: RecordedActionOrigin.selfInitiated,
        ),
      );
    }

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databasePersistenceGateProvider.overrideWithValue(false),
          onboardingSettingsStorageProvider.overrideWithValue(
            _OnboardingStorage()..completed = true,
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: TogetherTheme.light(),
          home: TodayPage(
            onProfile: () {},
            onCalendar: () {},
            onInsights: () {},
            onPlanning: () {},
            bottomPadding: 24,
            clock: app.clock,
            sessions: app,
            demoSettings: const DemoSettings(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Recent shared tea'),
      240,
      scrollable: scrollable,
    );
    expect(find.text('Recent shared tea'), findsOneWidget);
    expect(find.text('Thoughtful message'), findsOneWidget);
    expect(find.text('Earlier walk'), findsOneWidget);
    expect(find.textContaining('gestures'), findsNothing);
    expect(find.byKey(const ValueKey('today-recent-moments')), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Recent shared tea')).dy,
      lessThan(tester.getTopLeft(find.text('Earlier walk')).dy),
    );
    expect(find.text('Today'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('today-journal-date-2026-6-15')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('today-journal-date-2026-6-13')),
      findsOneWidget,
    );
  });

  test('occasion thought is bounded and ordered deterministically', () {
    final later = _occasion('00000000-0000-4000-8000-000000000002', 5);
    final firstTie = _occasion('00000000-0000-4000-8000-000000000001', 3);
    final secondTie = _occasion('00000000-0000-4000-8000-000000000003', 3);

    final thought = upcomingOccasionThought(
      occasions: [later, secondTie, firstTie],
      now: DateTime(2026, 6, 15, 23, 59),
    );

    expect(thought?.occasionId, firstTie.id);
    expect(thought?.daysUntil, 3);
    expect(
      upcomingOccasionThought(
        occasions: [_occasion('00000000-0000-4000-8000-000000000004', 8)],
        now: DateTime(2026, 6, 15),
      ),
      isNull,
    );
  });

  test('saved activity thought respects explicit contexts and constraints', () {
    ActivityDefinition activity(int suffix, ActivityContextCode context) =>
        ActivityDefinition(
          id: UuidV4.parse(
            '00000000-0000-4000-8000-${suffix.toString().padLeft(12, '0')}',
          ),
          name: 'Synthetic activity $suffix',
          categoryCode: ActivityCategoryCode.activityCare,
          careCategoryCode: ActivityCategoryCode.careComfort,
          contextCodes: [context],
          createdAt: UtcInstant.fromMicrosecondsSinceEpoch(1),
          modifiedAt: UtcInstant.fromMicrosecondsSinceEpoch(1),
        );
    CarePreference preference(
      String id,
      PreferenceType type,
      PreferenceContext context, {
      PreferenceProvenance provenance = PreferenceProvenance.explicit,
    }) => CarePreference(
      id: id,
      title: 'Synthetic preference',
      category: PreferenceCategory.comfort,
      type: type,
      context: context,
      duration: PreferenceDuration.untilChanged,
      createdAt: DateTime(2026, 6, 1),
      updatedAt: DateTime(2026, 6, 1),
      provenance: provenance,
    );

    final everyday = activity(1, ActivityContextCode.everydayCare);
    final preparation = activity(2, ActivityContextCode.periodPreparation);
    expect(
      savedActivityThought(
        activities: [everyday, preparation],
        preferences: [
          preference(
            'like-everyday',
            PreferenceType.like,
            PreferenceContext.everyday,
          ),
          preference(
            'boundary-preparation',
            PreferenceType.boundary,
            PreferenceContext.preparation,
          ),
        ],
        now: DateTime(2026, 6, 15),
      ),
      same(everyday),
    );
    expect(
      savedActivityThought(
        activities: [preparation],
        preferences: [
          preference(
            'like-cycle',
            PreferenceType.like,
            PreferenceContext.preparation,
          ),
        ],
        now: DateTime(2026, 6, 15),
        allowCycleContexts: false,
      ),
      isNull,
    );
    expect(
      savedActivityThought(
        activities: [preparation],
        preferences: [
          preference(
            'like-cycle',
            PreferenceType.like,
            PreferenceContext.preparation,
          ),
        ],
        now: DateTime(2026, 6, 15),
        allowCycleContexts: true,
      ),
      same(preparation),
    );
    expect(
      savedActivityThought(
        activities: [everyday],
        preferences: [
          preference(
            'unknown-legacy-like',
            PreferenceType.like,
            PreferenceContext.everyday,
            provenance: PreferenceProvenance.unknownLegacy,
          ),
        ],
        now: DateTime(2026, 6, 15),
      ),
      isNull,
    );
  });

  test('only an explicit full-day user exception blocks a day thought', () {
    final date = LocalDate(2026, 6, 15);
    final unavailable = AvailabilityException(
      id: UuidV4.parse('00000000-0000-4000-8000-000000000401'),
      subject: AvailabilitySubject.user,
      provenance: AvailabilityProvenance.userEntered,
      date: date,
      isAvailable: false,
    );
    final timedBusy = AvailabilityException(
      id: UuidV4.parse('00000000-0000-4000-8000-000000000402'),
      subject: AvailabilitySubject.user,
      provenance: AvailabilityProvenance.userEntered,
      date: date,
      startTime: LocalTime(14, 0),
      endTime: LocalTime(15, 0),
      isAvailable: false,
    );

    expect(
      userMarkedUnavailableAllDay(exceptions: [unavailable], date: date),
      isTrue,
    );
    expect(
      userMarkedUnavailableAllDay(exceptions: [timedBusy], date: date),
      isFalse,
    );
    expect(
      userMarkedUnavailableAllDay(exceptions: const [], date: date),
      isFalse,
    );
  });

  testWidgets('Today explains and dismisses a relevant saved activity', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final app = ApplicationSessions.create(
      clock: () => DateTime(2026, 6, 15, 9),
      demoSettings: const DemoSettings(),
    );
    final activity = ActivityDefinition(
      id: UuidV4.parse('00000000-0000-4000-8000-000000000301'),
      name: 'Synthetic evening walk',
      categoryCode: ActivityCategoryCode.activityCare,
      careCategoryCode: ActivityCategoryCode.careComfort,
      contextCodes: [ActivityContextCode.everydayCare],
      createdAt: UtcInstant.fromMicrosecondsSinceEpoch(1),
      modifiedAt: UtcInstant.fromMicrosecondsSinceEpoch(1),
    );
    app.care.activities.create(activity, now: app.clock());
    app.care.preferences.add(
      CarePreference(
        id: 'synthetic-like',
        title: 'Enjoys quiet walks',
        category: PreferenceCategory.comfort,
        type: PreferenceType.like,
        context: PreferenceContext.everyday,
        duration: PreferenceDuration.untilChanged,
        createdAt: app.clock(),
        updatedAt: app.clock(),
        provenance: PreferenceProvenance.explicit,
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databasePersistenceGateProvider.overrideWithValue(false),
          onboardingSettingsStorageProvider.overrideWithValue(
            _OnboardingStorage()..completed = true,
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: TogetherTheme.light(),
          home: TodayPage(
            onProfile: () {},
            onCalendar: () {},
            onInsights: () {},
            onPlanning: () {},
            bottomPadding: 24,
            clock: app.clock,
            sessions: app,
            demoSettings: const DemoSettings(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('A saved activity may be relevant.'), findsOneWidget);
    expect(
      find.textContaining('You saved “Synthetic evening walk”'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.text('Why this suggestion?'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Why this suggestion?'));
    await tester.pumpAndSettle();
    expect(find.textContaining('matches an active Like'), findsOneWidget);
    expect(find.textContaining('does not assume availability'), findsOneWidget);
    Navigator.of(tester.element(find.textContaining('matches an active Like')))
        .pop();
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -240));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Not now'));
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, 600));
    await tester.pumpAndSettle();
    expect(find.text('A saved activity may be relevant.'), findsNothing);
    expect(find.text('Nothing urgent.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Today explains and dismisses a saved upcoming occasion', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.physicalSize = const Size(390, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final app = ApplicationSessions.create(
      clock: () => DateTime(2026, 6, 15, 9),
      demoSettings: const DemoSettings(),
    );
    var openedCalendar = false;
    final occasion = Occasion(
      id: UuidV4.parse('00000000-0000-4000-8000-000000000111'),
      title: 'Synthetic anniversary',
      date: LocalDate(2026, 6, 20),
    );
    await app.scheduling.saveOccasion(occasion);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databasePersistenceGateProvider.overrideWithValue(false),
          onboardingSettingsStorageProvider.overrideWithValue(
            _OnboardingStorage()..completed = true,
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: TogetherTheme.light(),
          home: TodayPage(
            onProfile: () {},
            onCalendar: () => openedCalendar = true,
            onInsights: () {},
            onPlanning: () {},
            bottomPadding: 24,
            clock: app.clock,
            sessions: app,
            demoSettings: const DemoSettings(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final upcomingCard = find.byKey(
      const ValueKey('calendar-event-card-semantics'),
    );
    expect(upcomingCard, findsOneWidget);
    await tester.ensureVisible(upcomingCard);
    await tester.tap(upcomingCard);
    await tester.pumpAndSettle();
    expect(openedCalendar, isTrue);
    expect(find.text('A little thought'), findsNothing);
    expect(find.text('Why this suggestion?'), findsOneWidget);
    expect(
      find.textContaining('Synthetic anniversary is coming up in 5 days.'),
      findsOneWidget,
    );
    final reminderCard = find.ancestor(
      of: find.textContaining('Synthetic anniversary is coming up in 5 days.'),
      matching: find.byType(TogetherCard),
    );
    expect(reminderCard, findsOneWidget);
    expect(
      find.descendant(
        of: reminderCard,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Material &&
              widget.color == TogetherColors.todayReminderLight,
        ),
      ),
      findsOneWidget,
    );
    final leadingIcon = find.descendant(
      of: reminderCard,
      matching: find.byIcon(
        TogetherIconography.of(TogetherSymbol.calendarHeart),
      ),
    );
    expect(leadingIcon, findsOneWidget);
    expect(
      tester.getRect(leadingIcon).top,
      closeTo(tester.getRect(find.text('An occasion is coming up.')).top, 1),
    );
    await tester.scrollUntilVisible(
      find.text('Why this suggestion?'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Why this suggestion?'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('based only on an occasion you saved'),
      findsOneWidget,
    );
    expect(
      find.textContaining('does not assume you are available'),
      findsOneWidget,
    );
    Navigator.of(
      tester.element(
        find.textContaining('based only on an occasion you saved'),
      ),
    ).pop();
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Not now'));
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, 600));
    await tester.pumpAndSettle();
    expect(find.text('A little thought'), findsNothing);
    expect(find.text('Nothing urgent.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Today date and occasion wording roll over and refresh on resume',
    (tester) async {
      tester.view.physicalSize = const Size(390, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var now = DateTime(2026, 12, 24, 23, 59, 59);
      final app = ApplicationSessions.create(
        clock: () => now,
        demoSettings: const DemoSettings(),
      );
      await app.scheduling.saveOccasion(
        Occasion(
          id: UuidV4.parse('00000000-0000-4000-8000-000000000221'),
          title: 'Synthetic next-day occasion',
          date: LocalDate(2026, 12, 25),
        ),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databasePersistenceGateProvider.overrideWithValue(false),
            onboardingSettingsStorageProvider.overrideWithValue(
              _OnboardingStorage()..completed = true,
            ),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: TogetherTheme.light(),
            home: TodayPage(
              onProfile: () {},
              onCalendar: () {},
              onInsights: () {},
              onPlanning: () {},
              bottomPadding: 24,
              clock: () => now,
              sessions: app,
              demoSettings: const DemoSettings(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('today-date-tile')),
          matching: find.text('24'),
        ),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        find.text('An occasion is coming up.'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.textContaining('is coming up tomorrow.'), findsOneWidget);

      now = DateTime(2026, 12, 25, 0, 0, 1);
      await tester.pump(const Duration(seconds: 2));
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('today-date-tile')),
          matching: find.text('25'),
        ),
        findsOneWidget,
      );
      expect(find.textContaining('is coming up today.'), findsOneWidget);

      now = DateTime(2026, 12, 26, 8);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('today-date-tile')),
          matching: find.text('26'),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Today shows canonical records in the agenda section', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final app = ApplicationSessions.create(
      clock: () => DateTime(2026, 6, 15, 9),
      demoSettings: const DemoSettings(),
    );
    await app.scheduling.saveOccasion(
      Occasion(
        id: UuidV4.parse('00000000-0000-4000-8000-000000000112'),
        title: 'Synthetic today occasion',
        date: LocalDate(2026, 6, 15),
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databasePersistenceGateProvider.overrideWithValue(false),
          onboardingSettingsStorageProvider.overrideWithValue(
            _OnboardingStorage()..completed = true,
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: TogetherTheme.light(),
          home: TodayPage(
            onProfile: () {},
            onCalendar: () {},
            onInsights: () {},
            onPlanning: () {},
            bottomPadding: 24,
            clock: app.clock,
            sessions: app,
            demoSettings: const DemoSettings(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('today-your-day')),
      250,
      scrollable: find.byType(Scrollable).first,
    );

    final todayCard = find.byKey(const ValueKey('today-your-day'));
    expect(todayCard, findsOneWidget);
    expect(
      find.descendant(
        of: todayCard,
        matching: find.text('Synthetic today occasion'),
      ),
      findsOneWidget,
    );
    expect(find.text('Nothing scheduled for today.'), findsNothing);
    expect(find.text('Your day'), findsOneWidget);
    final pageChildKeys = tester.allElements
        .map((element) => element.widget.key)
        .whereType<ValueKey<String>>()
        .map((key) => key.value)
        .toList();
    int sectionIndex(String key) => pageChildKeys.indexOf(key);
    final scheduleIndex = sectionIndex('today-day-first-section');
    final featuredIndex = sectionIndex('today-featured-section');
    final lookingAheadIndex = sectionIndex('today-looking-ahead-section');
    final plansIndex = sectionIndex('today-plans-entry');
    final recentIndex = sectionIndex('today-recent-moments-section');
    expect(scheduleIndex, greaterThanOrEqualTo(0));
    expect(featuredIndex, greaterThan(scheduleIndex));
    expect(lookingAheadIndex, greaterThan(featuredIndex));
    expect(plansIndex, greaterThan(lookingAheadIndex));
    expect(recentIndex, greaterThan(plansIndex));
    expect(tester.takeException(), isNull);
  });
}

Occasion _occasion(String id, int dayOffset) => Occasion(
  id: UuidV4.parse(id),
  title: 'Synthetic occasion',
  date: LocalDate(2026, 6, 15 + dayOffset),
);

final class _OnboardingStorage implements OnboardingSettingsStorage {
  bool completed = false;

  @override
  Future<bool> readCompleted() async => completed;

  @override
  Future<void> writeCompleted(bool value) async => completed = value;
}
