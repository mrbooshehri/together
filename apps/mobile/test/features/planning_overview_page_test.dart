import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/application_state.dart';
import 'package:together/app/demo_configuration.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/domain/planning_models.dart';
import 'package:together/domain/repository_contracts.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/scheduling/planning_overview_page.dart';
import 'package:together/l10n/app_localizations.dart';
import 'package:together/storage/database_providers.dart';

void main() {
  testWidgets('empty collection and type selection do not create a plan', (
    tester,
  ) async {
    final application = _application();
    await tester.pumpWidget(_app(application));
    await tester.pumpAndSettle();

    expect(find.text('Every moment starts somewhere.'), findsOneWidget);
    expect(find.text('Create your first plan'), findsOneWidget);
    expect(find.text('No plans match this filter.'), findsNothing);

    await tester.tap(find.text('New plan'));
    await tester.pumpAndSettle();
    expect(find.text('Simple plan'), findsOneWidget);
    expect(find.text('Special plan'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('plan-type-simple')));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Choosing a type does not create a plan.'),
      findsOneWidget,
    );
    expect(
      await application.scheduling.watchPlans(MomentPlanQuery()).first,
      isEmpty,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('collection filters preserve type, lifecycle and date meaning', (
    tester,
  ) async {
    final application = _application();
    await _save(
      application,
      _plan(
        1,
        title: 'A little walk',
        type: PlanType.simple,
        status: MomentPlanStatus.active,
        date: LocalDate(2026, 12, 12),
      ),
    );
    await _save(
      application,
      _plan(
        2,
        title: 'A future celebration',
        type: PlanType.special,
        status: MomentPlanStatus.draft,
      ),
    );
    await _save(
      application,
      _plan(
        3,
        title: 'An older unclassified plan',
        status: MomentPlanStatus.proposed,
        date: LocalDate(2026, 12, 20),
      ),
    );

    await tester.pumpWidget(_app(application));
    await tester.pumpAndSettle();
    expect(find.text('3'), findsOneWidget);
    expect(find.text('A little walk'), findsOneWidget);
    expect(find.text('A future celebration'), findsOneWidget);
    expect(find.text('An older unclassified plan'), findsOneWidget);
    expect(find.text('Dec 12, 2026'), findsOneWidget);
    expect(find.text('Date not decided'), findsOneWidget);
    expect(find.text('Plan type not recorded'), findsOneWidget);
    expect(find.text('In progress'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('planning-filter-simple')));
    await tester.pumpAndSettle();
    expect(find.text('A little walk'), findsOneWidget);
    expect(find.text('A future celebration'), findsNothing);
    expect(find.text('An older unclassified plan'), findsNothing);

    final specialFilter = find.byKey(const ValueKey('planning-filter-special'));
    await tester.ensureVisible(specialFilter);
    await tester.tap(specialFilter);
    await tester.pumpAndSettle();
    expect(find.text('A future celebration'), findsOneWidget);
    expect(find.text('A little walk'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('planning-filter-drafts')));
    await tester.pumpAndSettle();
    expect(find.text('A future celebration'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('planning-filter-simple')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('A little walk'));
    await tester.pumpAndSettle();
    expect(find.text('A little walk'), findsNWidgets(2));
    expect(find.text('New plan'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('small dark layout adapts to large text', (tester) async {
    final application = _application();
    final plan = _plan(
      4,
      title: 'Unclassified',
      status: MomentPlanStatus.proposed,
    );
    await _save(application, plan);
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(_app(application, dark: true, textScale: 1.8));
    await tester.pumpAndSettle();
    expect(find.text('Planning'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.drag(
      find.byKey(const PageStorageKey<String>('planning-overview')),
      const Offset(0, -800),
    );
    await tester.pumpAndSettle();
    final specialFilter = find.byKey(const ValueKey('planning-filter-special'));
    await tester.ensureVisible(specialFilter);
    await tester.tap(specialFilter);
    await tester.pumpAndSettle();
    expect(find.text('No plans match this filter.'), findsOneWidget);
    expect(find.text('Every moment starts somewhere.'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

Widget _app(
  ApplicationSessions application, {
  bool dark = false,
  double textScale = 1,
}) => ProviderScope(
  overrides: [databasePersistenceGateProvider.overrideWithValue(false)],
  child: MaterialApp(
    theme: TogetherTheme.light(),
    darkTheme: TogetherTheme.dark(),
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
    home: PlanningOverviewPage(
      application: application,
      onBack: () {},
      onProfile: () {},
    ),
  ),
);

ApplicationSessions _application() => ApplicationSessions.create(
  clock: () => DateTime.utc(2026, 12, 1),
  demoSettings: const DemoSettings(),
);

MomentPlan _plan(
  int suffix, {
  required String title,
  PlanType? type,
  required MomentPlanStatus status,
  LocalDate? date,
}) => MomentPlan(
  id: _id(suffix),
  title: title,
  planType: type,
  scheduleAnchor: PlanScheduleAnchor.standalone(date: date),
  status: status,
  createdAt: UtcInstant.fromMicrosecondsSinceEpoch(1_800_000_000_000),
  modifiedAt: UtcInstant.fromMicrosecondsSinceEpoch(1_800_000_000_000),
);

Future<void> _save(ApplicationSessions application, MomentPlan plan) =>
    application.scheduling.savePlanAggregate(
      plan: plan,
      steps: [
        PlanStep(
          id: _id(
            100000 + int.parse(plan.id.toString().substring(24), radix: 16),
          ),
          planId: plan.id,
          title: 'Synthetic planning step',
          isRequired: true,
        ),
      ],
      dependencies: const [],
    );

UuidV4 _id(int suffix) => UuidV4.parse(
  '00000000-0000-4000-8000-${suffix.toString().padLeft(12, '0')}',
);
