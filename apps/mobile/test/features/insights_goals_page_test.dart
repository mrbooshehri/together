import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/application_state.dart';
import 'package:together/app/demo_configuration.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/domain/activity_snapshot.dart';
import 'package:together/domain/insights_goals.dart';
import 'package:together/domain/insights_models.dart';
import 'package:together/domain/recorded_actions.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/insights/insights_page.dart';
import 'package:together/features/insights/recorded_action_providers.dart';
import 'package:together/storage/database_providers.dart';
import 'package:together/l10n/app_localizations.dart';

void main() {
  final now = DateTime(2026, 12, 9, 15);

  PersonalGoal goal({
    required String id,
    required String title,
    int target = 2,
    InsightsGoalFrequency frequency = InsightsGoalFrequency.weekly,
    InsightsCategory? category = InsightsCategory.care,
    PersonalGoalStatus status = PersonalGoalStatus.active,
  }) => PersonalGoal(
    id: _goalId(id),
    title: title,
    targetCount: target,
    frequency: frequency,
    category: category,
    createdAt: UtcInstant.fromDateTime(DateTime(2026, 1, 1)),
    status: status,
  );

  List<InsightActionRecord> twoCareActions() => [
    InsightActionRecord(
      id: 'care-1',
      occurredAt: DateTime(2026, 12, 1),
      category: InsightsCategory.care,
    ),
    InsightActionRecord(
      id: 'care-2',
      occurredAt: DateTime(2026, 12, 8),
      category: InsightsCategory.care,
    ),
  ];

  testWidgets(
    'Insights shows aggregate goal progress without individual management',
    (tester) async {
      var manageGoalsOpened = false;
      final goals = PersonalGoalSession(
        goals: [
          goal(id: 'one', title: 'Make time for care', target: 1),
          goal(
            id: 'two',
            title: 'Check in together',
            target: 3,
            frequency: InsightsGoalFrequency.monthly,
          ),
          goal(id: 'three', title: 'Create a quiet moment', target: 3),
          goal(id: 'four', title: 'Keep another habit'),
          goal(
            id: 'paused',
            title: 'A paused goal',
            status: PersonalGoalStatus.paused,
          ),
        ],
      );
      await tester.pumpWidget(
        _app(
          InsightsPage(
            onProfile: _noop,
            bottomPadding: 160,
            clock: () => now,
            actionHistory: twoCareActions(),
            reminderHistory: const [],
            goalSession: goals,
            onManageGoals: () {
              manageGoalsOpened = true;
            },
          ),
        ),
      );
      await _reveal(
        tester,
        find.byKey(const ValueKey('insights-goals-aggregate-label')),
      );
      expect(find.text('1 of 4 active goal targets reached.'), findsOneWidget);
      expect(find.text('Make time for care'), findsNothing);
      expect(find.text('Check in together'), findsNothing);
      expect(find.text('Create a quiet moment'), findsNothing);
      expect(find.text('Keep another habit'), findsNothing);
      expect(find.text('A paused goal'), findsNothing);
      expect(
        find.byKey(const ValueKey('insights-goals-aggregate-progress')),
        findsOneWidget,
      );
      final manageGoals = find.byKey(const ValueKey('insights-manage-goals'));
      expect(
        find.ancestor(
          of: manageGoals,
          matching: find.byKey(const ValueKey('insights-goals-card')),
        ),
        findsOneWidget,
      );
      await tester.tap(manageGoals);
      expect(manageGoalsOpened, isTrue);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('empty goals do not show a setup prompt in Insights', (
    tester,
  ) async {
    var manageGoalsOpened = false;
    await tester.pumpWidget(
      _app(
        InsightsPage(
          onProfile: _noop,
          bottomPadding: 160,
          clock: () => now,
          goalSession: PersonalGoalSession(),
          onManageGoals: () => manageGoalsOpened = true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Start small.'), findsNothing);
    expect(
      find.text(
        'Choose a thoughtful habit you would like to make more room for.',
      ),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('insights-view-goals-empty')),
      findsNothing,
    );
    expect(find.text('Your goals are paused.'), findsNothing);
    expect(find.text('View goals'), findsNothing);
    expect(find.byKey(const ValueKey('insights-goals-card')), findsNothing);
    expect(manageGoalsOpened, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('all-paused goals are distinct from an empty list', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        InsightsPage(
          onProfile: _noop,
          bottomPadding: 160,
          clock: () => now,
          goalSession: PersonalGoalSession(
            goals: [
              goal(
                id: 'paused-only',
                title: 'An intentional pause',
                status: PersonalGoalStatus.paused,
              ),
            ],
          ),
        ),
      ),
    );
    await _reveal(
      tester,
      find.text('1 paused goal; no active targets to measure.'),
    );
    expect(find.text('An intentional pause'), findsNothing);
    expect(
      find.text('1 paused goal; no active targets to measure.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('unavailable history shows aggregate unavailable state', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        InsightsPage(
          onProfile: _noop,
          bottomPadding: 160,
          clock: () => now,
          goalSession: PersonalGoalSession(
            goals: [goal(id: 'unavailable', title: 'Keep making room')],
          ),
        ),
      ),
    );
    await _reveal(tester, find.text('Goal progress is unavailable right now.'));
    expect(find.text('Keep making room'), findsNothing);
    expect(
      find.text('Goal progress is unavailable right now.'),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('insights-goals-aggregate-progress')),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('goal window is independent of selected dashboard period', (
    tester,
  ) async {
    final actions = twoCareActions();
    final pageScrollable = find
        .descendant(
          of: find.byKey(const ValueKey('insights-page-scroll')),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.pumpWidget(
      _app(
        InsightsPage(
          onProfile: _noop,
          bottomPadding: 160,
          clock: () => now,
          actionHistory: actions,
          reminderHistory: const [],
          goalSession: PersonalGoalSession(
            goals: [
              goal(
                id: 'monthly',
                title: 'Make time together',
                target: 3,
                frequency: InsightsGoalFrequency.monthly,
              ),
            ],
          ),
        ),
      ),
    );
    await _reveal(
      tester,
      find.byKey(const ValueKey('insights-goals-aggregate-label')),
    );
    expect(find.text('0 of 1 active goal targets reached.'), findsOneWidget);
    tester.state<ScrollableState>(pageScrollable).position.jumpTo(0);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('insights-period-week')));
    await tester.pumpAndSettle();
    await _reveal(
      tester,
      find.byKey(const ValueKey('insights-goals-aggregate-label')),
    );
    expect(find.text('0 of 1 active goal targets reached.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'goal progress reacts to canonical action corrections and deletion',
    (tester) async {
      final app = ApplicationSessions.create(
        clock: () => now,
        demoSettings: const DemoSettings(),
      );
      app.goals.replaceGoals([
        goal(id: 'reactive', title: 'Make time for care', target: 1),
      ]);
      final history = StreamController<RecordedActionHistorySnapshot>.broadcast(
        sync: true,
      );
      addTearDown(history.close);
      final providers = ProviderScope(
        overrides: [
          databasePersistenceGateProvider.overrideWithValue(false),
          demoSettingsProvider.overrideWithValue(const DemoSettings()),
          recordedActionHistoryProvider(app)
              .overrideWith((ref) => history.stream),
        ],
        child: _app(
          InsightsPage(
            onProfile: _noop,
            bottomPadding: 160,
            clock: () => now,
            sessions: app,
            goalSession: app.goals,
          ),
        ),
      );
      await tester.pumpWidget(providers);
      history.add(
        RecordedActionHistorySnapshot(
          RecordedActionHistory([_canonicalAction()]),
        ),
      );
      await tester.pumpAndSettle();
      await _reveal(
        tester,
        find.byKey(const ValueKey('insights-goals-aggregate-label')),
      );
      expect(find.text('1 of 1 active goal targets reached.'), findsOneWidget);

      final root = _canonicalAction();
      final correction = root.corrected(
        id: _goalId('reactive-correction'),
        occurredAt: UtcInstant.fromDateTime(DateTime.utc(2026, 12, 8, 12)),
        originalLocalDate: LocalDate(2026, 12, 8),
        timeZoneId: TimeZoneId.parse('Asia/Tehran'),
        snapshot: ActivitySnapshot(
          activityName: 'Updated activity',
          categoryCode: ActivityCategoryCode('insights.communication'),
          contextCodes: [ActivityContextCode.anyTime],
          estimatedDurationMinutes: null,
          requiresPreparation: false,
        ),
        categoryCode: ActivityCategoryCode('insights.communication'),
        origin: RecordedActionOrigin.selfInitiated,
      );
      history.add(
        RecordedActionHistorySnapshot(
          RecordedActionHistory([root, correction]),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('0 of 1 active goal targets reached.'), findsOneWidget);

      history.add(RecordedActionHistorySnapshot(RecordedActionHistory([])));
      await tester.pumpAndSettle();
      expect(find.text('0 of 1 active goal targets reached.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('goal card adapts in dark RTL at narrow width and 2x text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      _app(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 1200),
            textScaler: TextScaler.linear(2),
          ),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: InsightsPage(
              onProfile: _noop,
              bottomPadding: 180,
              clock: () => now,
              actionHistory: twoCareActions(),
              reminderHistory: const [],
              goalSession: PersonalGoalSession(
                goals: [goal(id: 'rtl', title: 'Make a thoughtful habit')],
              ),
            ),
          ),
        ),
        dark: true,
      ),
    );
    await _reveal(
      tester,
      find.byKey(const ValueKey('insights-goals-aggregate-label')),
    );
    expect(find.text('At your own pace.'), findsNothing);
    expect(find.text('Make a thoughtful habit'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

UuidV4 _goalId(String label) {
  var hash = 2166136261;
  for (final unit in label.codeUnits) {
    hash = ((hash ^ unit) * 16777619) & 0xffffffff;
  }
  return UuidV4.parse(
    '00000000-0000-4000-8000-${hash.toString().padLeft(12, '0')}',
  );
}

Future<void> _reveal(WidgetTester tester, Finder finder) async {
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(
    finder,
    350,
    scrollable: find
        .descendant(
          of: find.byKey(const ValueKey('insights-page-scroll')),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

Widget _app(Widget child, {bool dark = false}) => MaterialApp(
  theme: TogetherTheme.light(),
  darkTheme: TogetherTheme.dark(),
  themeMode: dark ? ThemeMode.dark : ThemeMode.light,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: child,
);

RecordedAction _canonicalAction() => RecordedAction(
  id: _goalId('reactive-action'),
  occurredAt: UtcInstant.fromDateTime(DateTime.utc(2026, 12, 8, 12)),
  originalLocalDate: LocalDate(2026, 12, 8),
  timeZoneId: TimeZoneId.parse('Asia/Tehran'),
  snapshot: ActivitySnapshot(
    activityName: 'Make tea',
    categoryCode: ActivityCategoryCode.careComfort,
    contextCodes: [ActivityContextCode.anyTime],
    estimatedDurationMinutes: null,
    requiresPreparation: false,
  ),
  categoryCode: ActivityCategoryCode.careComfort,
  origin: RecordedActionOrigin.selfInitiated,
);

void _noop() {}
