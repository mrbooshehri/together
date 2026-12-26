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
import 'package:together/features/insights/personal_goals_page.dart';
import 'package:together/features/insights/recorded_action_providers.dart';
import 'package:together/l10n/app_localizations.dart';
import 'package:together/storage/database_providers.dart';

void main() {
  final now = DateTime.utc(2026, 12, 6, 10);

  ApplicationSessions app() => ApplicationSessions.create(
    clock: () => now,
    demoSettings: const DemoSettings(),
  );

  testWidgets('empty state creates a session goal with validated fields', (
    tester,
  ) async {
    final application = app();
    await tester.pumpWidget(_app(application));
    await tester.pumpAndSettle();

    expect(find.text('No goals yet.'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('goals-create')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('goal-title-field')),
      'Make time for a walk',
    );
    await tester.enterText(
      find.byKey(const ValueKey('goal-target-field')),
      '2',
    );
    await _scrollTo(tester, find.byKey(const ValueKey('goal-save')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('goal-save')));
    await tester.pumpAndSettle();

    expect(application.goals.goals, hasLength(1));
    expect(application.goals.goals.single.title, 'Make time for a walk');
    expect(application.goals.goals.single.targetCount, 2);
    expect(
      application.goals.goals.single.createdAt.microsecondsSinceEpoch,
      now.microsecondsSinceEpoch,
    );
    expect(find.text('Make time for a walk'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'create form is a modal sheet with a fixed Cancel and Save footer',
    (tester) async {
      final application = app();
      await tester.pumpWidget(_app(application));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('goals-create')));
      await tester.pumpAndSettle();

      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.byKey(const ValueKey('goal-form-footer')), findsOneWidget);
      expect(find.byKey(const ValueKey('goal-cancel')), findsOneWidget);
      expect(find.byKey(const ValueKey('goal-save')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('goal-cancel')));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      expect(application.goals.goals, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('goal target labels and helper follow the selected period', (
    tester,
  ) async {
    final application = app();
    await tester.pumpWidget(_app(application));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('goals-create')));
    await tester.pumpAndSettle();

    expect(find.text('Target actions per week'), findsOneWidget);
    expect(
      find.text('How many actions would you like to record each week?'),
      findsNothing,
    );
    expect(
      tester.getTopLeft(find.text('Reporting period')).dy,
      lessThan(tester.getTopLeft(find.text('Target actions per week')).dy),
    );
    await tester.tap(find.text('Monthly').last);
    await tester.pumpAndSettle();

    expect(find.text('Target actions per month'), findsOneWidget);
    expect(
      find.text('How many actions would you like to record each month?'),
      findsNothing,
    );
    expect(
      tester
          .widget<TextFormField>(
            find.byKey(const ValueKey('goal-target-field')),
          )
          .controller!
          .text,
      '2',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('goal details displays available zero history distinctly', (
    tester,
  ) async {
    final application = app();
    final goal = _goal('A zero action goal', id: _id(12));
    application.goals.replaceGoals([goal]);
    final action = _action(_id(13), ActivityCategoryCode.careComfort);
    application.recordedActions.append(action);
    application.recordedActions.deleteCorrectionChain(action.id);
    await tester.pumpWidget(_app(application));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('goal-card-${goal.id}')));
    await tester.pumpAndSettle();

    expect(find.text('0 of 2 actions this week'), findsOneWidget);
    expect(find.text('No recorded actions yet.'), findsOneWidget);
    expect(find.textContaining('history is not available'), findsNothing);
    expect(find.byKey(const ValueKey('goal-details-config')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('goal details shows recent eligible recorded actions', (
    tester,
  ) async {
    final application = app();
    final goal = _goal('A goal with an action', id: _id(15));
    application.goals.replaceGoals([goal]);
    application.recordedActions.append(
      _action(_id(16), ActivityCategoryCode.careComfort),
    );
    await tester.pumpWidget(_app(application));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('goal-card-${goal.id}')));
    await tester.pumpAndSettle();

    expect(find.text('Recent recorded actions'), findsOneWidget);
    expect(find.text('Take a walk'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('goal details explains when action history is unavailable', (
    tester,
  ) async {
    final application = app();
    final goal = _goal('An unmeasured goal', id: _id(14));
    application.goals.replaceGoals([goal]);
    await tester.pumpWidget(_app(application, unavailableHistory: true));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('goal-card-${goal.id}')));
    await tester.pumpAndSettle();

    expect(find.text('Progress cannot currently be measured.'), findsOneWidget);
    expect(find.text('No recorded actions yet.'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dirty form protects input from Cancel and system Back', (
    tester,
  ) async {
    final application = app();
    await tester.pumpWidget(_app(application));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('goals-create')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('goal-title-field')),
      'Preserve this draft',
    );

    await tester.tap(find.byKey(const ValueKey('goal-cancel')));
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('goal-keep-editing')));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(
      tester
          .widget<TextFormField>(find.byKey(const ValueKey('goal-title-field')))
          .controller!
          .text,
      'Preserve this draft',
    );

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('goal-discard')));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
    expect(application.goals.goals, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('form footer stays visible while keyboard reduces sheet height', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final application = app();
    await tester.pumpWidget(_app(application));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('goals-create')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('goal-title-field')),
      'Keyboard draft',
    );
    tester.view.viewInsets = const FakeViewPadding(bottom: 280);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('goal-category-field')),
    );
    await tester.pumpAndSettle();

    final footer = tester.getRect(
      find.byKey(const ValueKey('goal-form-footer')),
    );
    expect(footer.bottom, lessThanOrEqualTo(720));
    expect(find.byKey(const ValueKey('goal-save')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('editing preserves stable identity and creation time', (
    tester,
  ) async {
    final application = app();
    final original = _goal('Edit me', id: _id(1));
    application.goals.replaceGoals([original]);
    await tester.pumpWidget(_app(application));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(ValueKey('goal-card-${original.id}')));
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.byKey(const ValueKey('goal-edit')));
    await tester.tap(find.byKey(const ValueKey('goal-edit')));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('goal-title-field')),
      'A more thoughtful goal',
    );
    await _scrollTo(tester, find.byKey(const ValueKey('goal-save')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('goal-save')));
    await tester.pumpAndSettle();

    expect(application.goals.goals.single.id, original.id);
    expect(application.goals.goals.single.createdAt, original.createdAt);
    expect(application.goals.goals.single.title, 'A more thoughtful goal');
    expect(tester.takeException(), isNull);
  });

  testWidgets('completion is explicit and deletion requires confirmation', (
    tester,
  ) async {
    final application = app();
    final goal = _goal('A completed goal', id: _id(2));
    application.goals.replaceGoals([goal]);
    await tester.pumpWidget(_app(application));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(ValueKey('goal-card-${goal.id}')));
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.byKey(const ValueKey('goal-mark-complete')));
    await tester.tap(find.byKey(const ValueKey('goal-mark-complete')));
    await tester.pumpAndSettle();
    expect(application.goals.goals.single.completionMetadata, isNotNull);
    await tester.drag(find.byType(ListView).last, const Offset(0, 1200));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('goal-secondary-actions')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('goal-secondary-actions')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('goal-delete')));
    await tester.pumpAndSettle();
    expect(application.goals.goals, hasLength(1));
    expect(find.text('Delete this goal?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('goal-confirm-delete')));
    await tester.pumpAndSettle();

    expect(application.goals.goals, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('active and completed goals have separate views', (tester) async {
    final application = app();
    final goal = _goal('Move between lists', id: _id(5));
    application.goals.replaceGoals([goal]);
    await tester.pumpWidget(_app(application));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('goal-card-${goal.id}')));
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.byKey(const ValueKey('goal-mark-complete')));
    await tester.tap(find.byKey(const ValueKey('goal-mark-complete')));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).last, const Offset(0, 1200));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('goals-filter-completed')));
    await tester.pumpAndSettle();
    expect(find.byKey(ValueKey('goal-card-${goal.id}')), findsOneWidget);
    expect(find.text('No completed goals'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('progress follows effective action corrections and deletion', (
    tester,
  ) async {
    final application = app();
    final goal = _goal('Count only current actions', id: _id(6));
    application.goals.replaceGoals([goal]);
    final original = _action(_id(7), ActivityCategoryCode.careComfort);
    application.recordedActions.append(original);
    await tester.pumpWidget(_app(application));
    await tester.pumpAndSettle();
    expect(find.textContaining('1 of 2 actions'), findsOneWidget);

    final correction = original.corrected(
      id: _id(8),
      occurredAt: UtcInstant.fromDateTime(now),
      originalLocalDate: LocalDate(2026, 12, 6),
      timeZoneId: TimeZoneId.parse('Asia/Tehran'),
      snapshot: ActivitySnapshot(
        activityName: 'A different activity',
        categoryCode: ActivityCategoryCode('insights.communication'),
        contextCodes: [ActivityContextCode.anyTime],
        estimatedDurationMinutes: null,
        requiresPreparation: false,
      ),
      categoryCode: ActivityCategoryCode('insights.communication'),
      origin: RecordedActionOrigin.selfInitiated,
    );
    application.recordedActions.append(correction);
    await tester.pumpAndSettle();
    expect(find.textContaining('0 of 2 actions'), findsOneWidget);

    application.recordedActions.deleteCorrectionChain(original.id);
    await tester.pumpAndSettle();
    expect(find.textContaining('0 of 2 actions'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('draft remains visible when duplicate creation fails', (
    tester,
  ) async {
    final application = app();
    final existing = _goal('Existing', id: _id(3));
    application.goals.replaceGoals([existing]);
    await tester.pumpWidget(
      _app(application, idGenerator: _FixedGenerator(existing.id)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('goals-create')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('goal-title-field')),
      'Keep this draft',
    );
    await _scrollTo(tester, find.byKey(const ValueKey('goal-save')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('goal-save')));
    await tester.pumpAndSettle();

    expect(find.text('Keep this draft'), findsOneWidget);
    expect(find.textContaining('already exists'), findsOneWidget);
    expect(application.goals.goals, hasLength(1));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'screen remains usable at narrow width and 2x text in dark mode',
    (tester) async {
      tester.view.physicalSize = const Size(320, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final application = app();
      application.goals.replaceGoals([
        _goal('A thoughtful weekly goal', id: _id(4)),
      ]);
      await tester.pumpWidget(
        _app(
          application,
          dark: true,
          media: const MediaQueryData(
            size: Size(320, 1000),
            textScaler: TextScaler.linear(2),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('A thoughtful weekly goal'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}

Widget _app(
  ApplicationSessions application, {
  bool dark = false,
  MediaQueryData? media,
  UuidV4Generator? idGenerator,
  bool unavailableHistory = false,
}) => ProviderScope(
  overrides: [
    databasePersistenceGateProvider.overrideWithValue(false),
    demoSettingsProvider.overrideWithValue(const DemoSettings()),
    appClockProvider.overrideWithValue(application.clock),
    if (idGenerator != null)
      personalGoalIdGeneratorProvider.overrideWithValue(idGenerator),
    if (unavailableHistory)
      recordedActionHistoryProvider.overrideWith(
        (ref, application) => Stream.error(StateError('synthetic unavailable')),
      ),
  ],
  child: MaterialApp(
    theme: TogetherTheme.light(),
    darkTheme: TogetherTheme.dark(),
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Builder(
      builder: (context) => MediaQuery(
        data: media ?? MediaQuery.of(context),
        child: PersonalGoalsPage(
          application: application,
          onBack: () => Navigator.of(context).maybePop(),
          onProfile: () {},
          bottomPadding: 32,
        ),
      ),
    ),
  ),
);

PersonalGoal _goal(String title, {required UuidV4 id}) => PersonalGoal(
  id: id,
  title: title,
  targetCount: 2,
  frequency: InsightsGoalFrequency.weekly,
  category: InsightsCategory.care,
  createdAt: UtcInstant.fromDateTime(DateTime.utc(2026, 1, 1)),
);

Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  final goalFormScroll = find.byKey(const ValueKey('goal-form-scroll'));
  final goalFormScrollable = find.descendant(
    of: goalFormScroll,
    matching: find.byType(Scrollable),
  );
  await tester.scrollUntilVisible(
    finder,
    250,
    scrollable: goalFormScrollable.evaluate().isNotEmpty
        ? goalFormScrollable.first
        : find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}

UuidV4 _id(int value) => UuidV4.parse(
  '00000000-0000-4000-8000-${value.toString().padLeft(12, '0')}',
);

final class _FixedGenerator implements UuidV4Generator {
  const _FixedGenerator(this.value);
  final UuidV4 value;

  @override
  UuidV4 next() => value;
}

RecordedAction _action(UuidV4 id, ActivityCategoryCode category) =>
    RecordedAction(
      id: id,
      occurredAt: UtcInstant.fromDateTime(DateTime.utc(2026, 12, 6, 10)),
      originalLocalDate: LocalDate(2026, 12, 6),
      timeZoneId: TimeZoneId.parse('Asia/Tehran'),
      snapshot: ActivitySnapshot(
        activityName: 'Take a walk',
        categoryCode: category,
        contextCodes: [ActivityContextCode.anyTime],
        estimatedDurationMinutes: null,
        requiresPreparation: false,
      ),
      categoryCode: category,
      origin: RecordedActionOrigin.selfInitiated,
    );
