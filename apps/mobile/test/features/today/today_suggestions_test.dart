import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/application_state.dart';
import 'package:together/app/demo_configuration.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/domain/activity_snapshot.dart';
import 'package:together/domain/planning_models.dart';
import 'package:together/domain/recorded_actions.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/today/today_page.dart';
import 'package:together/features/today/today_suggestions.dart';
import 'package:together/l10n/app_localizations.dart';
import 'package:together/storage/database_providers.dart';

void main() {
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
    expect(find.text('Earlier walk'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Recent shared tea')).dy,
      lessThan(tester.getTopLeft(find.text('Earlier walk')).dy),
    );
    expect(find.text('Jun 15, 2026'), findsOneWidget);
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

  testWidgets('Today explains and dismisses a saved upcoming occasion', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final app = ApplicationSessions.create(
      clock: () => DateTime(2026, 6, 15, 9),
      demoSettings: const DemoSettings(),
    );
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

    expect(find.text('A little thought'), findsOneWidget);
    expect(
      find.textContaining('Synthetic anniversary is coming up in 5 days.'),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Why this suggestion?'));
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
