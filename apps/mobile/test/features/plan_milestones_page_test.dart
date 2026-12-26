import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/application_state.dart';
import 'package:together/app/demo_configuration.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/domain/planning_models.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/scheduling/plan_details_page.dart';
import 'package:together/features/scheduling/scheduling_data_providers.dart';
import 'package:together/l10n/app_localizations.dart';
import 'package:together/storage/database_providers.dart';

void main() {
  final planId = _id(301);
  final now = UtcInstant.fromMicrosecondsSinceEpoch(1_800_000_000_000);
  final taskId = _id(302);

  testWidgets(
    'Special Plan milestones create, reach, reopen, edit and delete',
    (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final app = ApplicationSessions.create(
        clock: () => DateTime.utc(2027, 1, 5, 12),
        demoSettings: const DemoSettings(),
      );
      final plan = MomentPlan(
        id: planId,
        title: 'A celebration',
        planType: PlanType.special,
        specialPlanCategory: SpecialPlanCategory.celebration,
        scheduleAnchor: PlanScheduleAnchor.standalone(),
        createdAt: now,
        modifiedAt: now,
      );
      final task = PlanStep(
        id: taskId,
        planId: planId,
        title: 'Prepare one small surprise',
        isRequired: true,
        createdAt: now,
        updatedAt: now,
      );
      await app.scheduling.savePlanAggregate(
        plan: plan,
        steps: [task],
        dependencies: const [],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databasePersistenceGateProvider.overrideWithValue(false),
            planningPlansProvider.overrideWith(
              (ref, _) => Stream.value([plan]),
            ),
            planningDependenciesProvider.overrideWith(
              (ref, _) => Stream.value([]),
            ),
          ],
          child: MaterialApp(
            theme: TogetherTheme.dark(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: PlanDetailsPage(
              application: app,
              planId: planId,
              onProfile: () {},
              idGenerator: _FixedIds(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('special-plan-milestones')),
        findsOneWidget,
      );
      final summary = find.byKey(const ValueKey('special-plan-milestones'));
      final summaryTitle = tester.widget<Text>(
        find.descendant(of: summary, matching: find.text('Milestones')),
      );
      expect(
        summaryTitle.style?.color,
        TogetherTheme.dark().textTheme.titleMedium?.color,
      );

      await tester.ensureVisible(summary);
      await tester.tap(summary);
      await tester.pumpAndSettle();
      expect(find.text('Milestones'), findsWidgets);
      expect(find.text('No milestones yet.'), findsOneWidget);
      final pageSummaryTitle = tester.widget<Text>(
        find.text('Milestones').last,
      );
      expect(pageSummaryTitle.style?.color, TogetherColors.ink);

      await tester.tap(find.byKey(const ValueKey('add-milestone')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('milestone-name')),
        'Choose a place together',
      );
      await tester.tap(find.text('Save milestone'));
      await tester.pumpAndSettle();
      expect(find.text('Choose a place together'), findsOneWidget);
      expect(find.text('Date not decided'), findsOneWidget);
      final milestoneTrack = TogetherColors.ink.withValues(alpha: 0.14);
      expect(
        tester
            .widget<CircularProgressIndicator>(
              find.byKey(const ValueKey('milestone-page-progress')),
            )
            .backgroundColor,
        milestoneTrack,
      );
      await tester.tap(find.text('Choose a place together'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Manage linked tasks'));
      await tester.pumpAndSettle();
      expect(find.text('Prepare one small surprise'), findsOneWidget);
      await tester.tap(find.textContaining('Prepare one small surprise'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save links'));
      await tester.pumpAndSettle();
      expect(
        (await app.scheduling.watchPlanMilestoneTaskAssociations(planId).first)
            .length,
        1,
      );
      await tester.tap(find.text('Choose a place together'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('0 of 1 preparation tasks completed'), findsOneWidget);
      await tester.tap(find.textContaining('Prepare one small surprise'));
      await tester.pumpAndSettle();
      expect(find.text('Prepare one small surprise'), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Choose a place together'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mark as reached'));
      await tester.pumpAndSettle();
      expect(find.text('Some preparation is unfinished'), findsOneWidget);
      await tester.tap(find.text('Mark as reached').last);
      await tester.pumpAndSettle();
      expect(find.text('1 of 1 reached'), findsOneWidget);

      await tester.tap(find.text('Choose a place together'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reopen milestone'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Choose a place together'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Previously reached'), findsOneWidget);
      await tester.tap(find.text('Edit milestone'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('milestone-name')),
        'Choose a place for dinner',
      );
      await tester.tap(find.text('Save milestone'));
      await tester.pumpAndSettle();
      expect(find.text('Choose a place for dinner'), findsOneWidget);

      await tester.tap(find.text('Choose a place for dinner'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete milestone'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('confirm-delete-milestone')));
      await tester.pumpAndSettle();
      expect(find.text('No milestones yet.'), findsOneWidget);
    },
  );
}

UuidV4 _id(int value) => UuidV4.parse(
  '00000000-0000-4000-8000-${value.toString().padLeft(12, '0')}',
);

final class _FixedIds implements UuidV4Generator {
  var _next = 400;

  @override
  UuidV4 next() => _id(_next++);
}
