import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/application_state.dart';
import 'package:together/app/demo_configuration.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/domain/planning_models.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/scheduling/plan_budget_page.dart';
import 'package:together/l10n/app_localizations.dart';
import 'package:together/storage/database_providers.dart';

void main() {
  testWidgets('currency search, IRR and expense create/edit retain identity', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final now = DateTime.utc(2026, 12, 14, 12);
    final application = ApplicationSessions.create(
      clock: () => now,
      demoSettings: const DemoSettings(),
    );
    final planId = _id(1);
    final plan = MomentPlan(
      id: planId,
      title: 'Synthetic celebration',
      planType: PlanType.special,
      specialPlanCategory: SpecialPlanCategory.celebration,
      scheduleAnchor: PlanScheduleAnchor.standalone(),
      createdAt: UtcInstant.fromDateTime(now),
      modifiedAt: UtcInstant.fromDateTime(now),
    );
    await application.scheduling.savePlanAggregate(
      plan: plan,
      steps: const [],
      dependencies: const [],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databasePersistenceGateProvider.overrideWithValue(false)],
        child: MaterialApp(
          theme: TogetherTheme.light(),
          darkTheme: TogetherTheme.dark(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: PlanBudgetPage(
            application: application,
            plan: plan,
            onProfile: () {},
            idGenerator: _FixedIds(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.text('Budget').first).style?.color,
      TogetherColors.ink,
    );
    await tester.ensureVisible(find.text('Set up budget').first);
    await tester.tap(find.text('Set up budget').first);
    await tester.pumpAndSettle();
    Future<void> chooseCurrency(String code) async {
      await tester.tap(find.byKey(const ValueKey('budget-currency-picker')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byWidgetPredicate(
          (widget) =>
              widget is TextField &&
              widget.decoration?.labelText == 'Search currency',
        ),
        code,
      );
      await tester.pumpAndSettle();
      final option = find.byKey(ValueKey('currency-option-$code'));
      expect(option, findsOneWidget);
      await tester.tap(option);
      await tester.pumpAndSettle();
    }

    await chooseCurrency('USD');
    await tester.tap(find.text('Save budget'));
    await tester.pumpAndSettle();
    expect(find.textContaining(r'$'), findsWidgets);

    await tester.tap(find.text('Edit budget'));
    await tester.pumpAndSettle();
    await chooseCurrency('IRR');
    await tester.tap(find.text('Save budget'));
    await tester.pumpAndSettle();
    expect(find.textContaining('﷼'), findsWidgets);

    final addExpense = find.byKey(const ValueKey('add-plan-expense'));
    await tester.ensureVisible(addExpense);
    await tester.tap(addExpense);
    await tester.pumpAndSettle();
    Future<void> enterField(String label, String value) async {
      final field = find.byWidgetPredicate(
        (widget) =>
            widget is TextField && widget.decoration?.labelText == label,
      );
      await tester.enterText(field, value);
      await tester.pump();
    }

    await enterField('Expense name', 'Flowers');
    await enterField('Estimated amount (optional)', '1,200.00');
    await enterField('Actual amount (optional)', '1,234.50');
    await tester.ensureVisible(find.text('Save').last);
    await tester.tap(find.text('Save').last);
    await tester.pumpAndSettle();
    final saved = await application.scheduling.watchPlanExpenses(planId).first;
    expect(saved, hasLength(1));
    expect(saved.single.estimatedAmountMinorUnits, 120000);
    expect(saved.single.actualAmountMinorUnits, 123450);
    expect(saved.single.actualSpendingDate, isNull);
    expect(find.textContaining('﷼'), findsWidgets);

    final expense = find.byKey(
      ValueKey('budget-expense-${saved.single.id.value}'),
    );
    await tester.ensureVisible(expense);
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(ValueKey('budget-expense-${saved.single.id.value}')),
    );
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Difference (actual − estimate)'),
      findsOneWidget,
    );
    await tester.tap(find.text('Edit expense'));
    await tester.pumpAndSettle();
    await enterField('Expense name', 'Flowers and a note');
    await tester.ensureVisible(find.text('Save').last);
    await tester.tap(find.text('Save').last);
    await tester.pumpAndSettle();
    final edited = await application.scheduling.watchPlanExpenses(planId).first;
    expect(edited.single.id, saved.single.id);
    expect(edited.single.createdAt, saved.single.createdAt);
    expect(edited.single.name, 'Flowers and a note');
  });
}

UuidV4 _id(int suffix) => UuidV4.parse(
  '00000000-0000-4000-8000-${suffix.toString().padLeft(12, '0')}',
);

final class _FixedIds implements UuidV4Generator {
  int _next = 100;

  @override
  UuidV4 next() => _id(_next++);
}
