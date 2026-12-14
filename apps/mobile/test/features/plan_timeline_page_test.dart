import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/application_state.dart';
import 'package:together/app/demo_configuration.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/domain/planning_models.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/scheduling/plan_timeline_page.dart';
import 'package:together/features/scheduling/scheduling_data_providers.dart';
import 'package:together/l10n/app_localizations.dart';
import 'package:together/storage/database_providers.dart';

void main() {
  final planId = UuidV4.parse('00000000-0000-4000-8000-000000000121');
  final taskId = UuidV4.parse('00000000-0000-4000-8000-000000000122');
  final milestoneId = UuidV4.parse('00000000-0000-4000-8000-000000000123');
  final at = UtcInstant.fromMicrosecondsSinceEpoch(1_800_000_000_000);

  MomentPlan plan({bool withTarget = true}) => MomentPlan(
    id: planId,
    title: 'A day to celebrate',
    planType: PlanType.special,
    specialPlanCategory: SpecialPlanCategory.celebration,
    scheduleAnchor: PlanScheduleAnchor.standalone(
      date: withTarget ? LocalDate(2026, 12, 20) : null,
    ),
    createdAt: at,
    modifiedAt: at,
  );

  ApplicationSessions app() => ApplicationSessions.create(
    clock: () => DateTime.utc(2026, 12, 14),
    demoSettings: const DemoSettings(),
  );

  final task = PlanStep(
    id: taskId,
    planId: planId,
    title: 'Choose a small surprise',
    isRequired: true,
    deadline: LocalDate(2026, 12, 14),
  );
  final milestone = PlanMilestone(
    id: milestoneId,
    planId: planId,
    name: 'Celebrate together',
    targetDate: null,
    notes: null,
    status: PlanMilestoneStatus.upcoming,
    createdAt: at,
    updatedAt: at,
  );

  Future<void> pumpTimeline(
    WidgetTester tester,
    ApplicationSessions app, {
    bool withTarget = true,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databasePersistenceGateProvider.overrideWithValue(false),
          planningStepsProvider.overrideWith(
            (ref, key) => Stream.value([task]),
          ),
          planningDependenciesProvider.overrideWith(
            (ref, key) => Stream.value(const []),
          ),
          planningMilestonesProvider.overrideWith(
            (ref, key) => Stream.value([milestone]),
          ),
        ],
        child: MaterialApp(
          theme: TogetherTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: PlanTimelinePage(
            application: app,
            plan: plan(withTarget: withTarget),
            onProfile: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('timeline shows dated entries, today and undated section', (
    tester,
  ) async {
    await pumpTimeline(tester, app());
    expect(find.text('Timeline'), findsOneWidget);
    expect(find.text('A day to celebrate'), findsWidgets);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Without a date'), findsOneWidget);
    expect(find.text('Choose a small surprise'), findsOneWidget);
    expect(find.text('Celebrate together'), findsOneWidget);
    expect(find.text('3 of 3 timeline entries'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'timeline filters show the right entry and filtered empty state',
    (tester) async {
      await pumpTimeline(tester, app(), withTarget: false);
      await tester.tap(
        find.byKey(const ValueKey('timeline-filter-milestones')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Choose a small surprise'), findsNothing);
      expect(find.text('Celebrate together'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('timeline-filter-planDate')));
      await tester.pumpAndSettle();
      expect(find.text('No entries match this filter.'), findsOneWidget);
      expect(find.text('0 of 2 timeline entries'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
