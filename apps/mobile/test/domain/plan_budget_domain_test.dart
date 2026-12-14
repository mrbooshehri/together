import 'package:flutter_test/flutter_test.dart';
import 'package:together/domain/budget_money.dart';
import 'package:together/domain/canonical_serializers.dart';
import 'package:together/domain/currency_catalog.dart';
import 'package:together/domain/planning_budget.dart';
import 'package:together/domain/value_types.dart';

void main() {
  const planId = '123e4567-e89b-42d3-a456-426614174000';
  const firstExpenseId = '223e4567-e89b-42d3-a456-426614174000';
  const secondExpenseId = '323e4567-e89b-42d3-a456-426614174000';
  const thirdExpenseId = '423e4567-e89b-42d3-a456-426614174000';
  final createdAt = UtcInstant.fromMicrosecondsSinceEpoch(100);

  PlanExpense expense({
    required String id,
    required PlanExpenseCategory category,
    int? estimate,
    int? actual,
  }) => PlanExpense(
    id: UuidV4.parse(id),
    planId: UuidV4.parse(planId),
    name: 'Expense',
    category: category,
    estimatedAmountMinorUnits: estimate,
    actualAmountMinorUnits: actual,
    actualSpendingDate: actual == null ? null : LocalDate(2026, 12, 14),
    notes: null,
    createdAt: createdAt,
    updatedAt: createdAt,
  );

  test('catalog includes ISO currencies, precision and common symbols', () {
    expect(CurrencyCatalog.all.length, greaterThan(150));
    expect(CurrencyCatalog.find('IRR')?.symbol, '﷼');
    expect(CurrencyCatalog.find('USD')?.symbol, r'$');
    expect(CurrencyCatalog.find('AED')?.symbol, 'د.إ');
    expect(CurrencyCatalog.find('SAR')?.symbol, 'ر.س');
    expect(CurrencyCatalog.find('JPY')?.minorUnits, 0);
    expect(CurrencyCatalog.find('BHD')?.minorUnits, 3);
    expect(CurrencyCatalog.find('CLF')?.minorUnits, 4);
  });

  test(
    'localized input converts to exact minor units without floating point',
    () {
      final usd = CurrencyCatalog.find('USD')!;
      expect(parseMinorUnits('1,234.56', usd, 'en_US'), 123456);
      expect(
        parseMinorUnits('۱۲۳۴', CurrencyCatalog.find('IRR')!, 'fa'),
        123400,
      );
      expect(
        parseMinorUnits('1.234', CurrencyCatalog.find('BHD')!, 'en_US'),
        1234,
      );
      expect(
        () => parseMinorUnits('1.001', usd, 'en_US'),
        throwsFormatException,
      );
      expect(
        () => parseMinorUnits('-1.00', usd, 'en_US'),
        throwsFormatException,
      );
      expect(
        () => parseMinorUnits('92233720368547758.08', usd, 'en_US'),
        throwsFormatException,
      );
    },
  );

  test('exact formatting preserves currency symbol and RTL digits', () {
    final irr = CurrencyCatalog.find('IRR')!;
    final formatted = formatMinorUnits(123400, irr, 'fa');
    expect(formatted, contains('﷼'));
    expect(formatted, contains('۱٬۲۳۴٫۰۰'));
    final usd = formatMinorUnits(123456, CurrencyCatalog.find('USD')!, 'en_US');
    expect(usd, contains(r'$'));
    expect(usd, contains('1,234.56'));
    expect(
      formatMinorUnits(4, CurrencyCatalog.find('JPY')!, 'en_US'),
      contains('¥\u00a04'),
    );
  });

  test('budget preserves no limit separately from an explicit zero limit', () {
    final withoutLimit = PlanBudget(
      planId: UuidV4.parse(planId),
      currencyCode: 'IRR',
      spendingLimitMinorUnits: null,
      createdAt: createdAt,
      updatedAt: createdAt,
    );
    final zeroLimit = withoutLimit.edit(
      currencyCode: 'IRR',
      spendingLimitMinorUnits: 0,
      at: UtcInstant.fromMicrosecondsSinceEpoch(101),
    );
    expect(withoutLimit.spendingLimitMinorUnits, isNull);
    expect(zeroLimit.spendingLimitMinorUnits, 0);
    expect(
      () => withoutLimit.edit(
        currencyCode: 'XXX',
        spendingLimitMinorUnits: null,
        at: UtcInstant.fromMicrosecondsSinceEpoch(101),
      ),
      throwsArgumentError,
    );
  });

  test(
    'versioned serialization preserves nullable and explicit zero amounts',
    () {
      final budget = PlanBudget(
        planId: UuidV4.parse(planId),
        currencyCode: 'USD',
        spendingLimitMinorUnits: 0,
        createdAt: createdAt,
        updatedAt: createdAt,
      );
      final expenseValue = expense(
        id: firstExpenseId,
        category: PlanExpenseCategory.other,
        estimate: null,
        actual: 0,
      );
      final restoredBudget = CanonicalDeserializer.planBudget(
        budget.toCanonicalJson(),
      );
      final restoredExpense = CanonicalDeserializer.planExpense(
        expenseValue.toCanonicalJson(),
      );
      expect(restoredBudget.spendingLimitMinorUnits, 0);
      expect(restoredExpense.estimatedAmountMinorUnits, isNull);
      expect(restoredExpense.actualAmountMinorUnits, 0);
    },
  );

  test('summary actuals replace estimates and explicit zero is recorded', () {
    final budget = PlanBudget(
      planId: UuidV4.parse(planId),
      currencyCode: 'USD',
      spendingLimitMinorUnits: 1000,
      createdAt: createdAt,
      updatedAt: createdAt,
    );
    final summary = PlanBudgetSummary.calculate(budget, [
      expense(
        id: firstExpenseId,
        category: PlanExpenseCategory.gifts,
        estimate: 1000,
        actual: 600,
      ),
      expense(
        id: secondExpenseId,
        category: PlanExpenseCategory.foodAndDining,
        estimate: 500,
      ),
      expense(
        id: thirdExpenseId,
        category: PlanExpenseCategory.gifts,
        estimate: 0,
        actual: 0,
      ),
    ]);
    expect(summary.totalEstimatesMinorUnits, 1500);
    expect(summary.actualSpendingMinorUnits, 600);
    expect(summary.outstandingEstimatesMinorUnits, 500);
    expect(summary.projectedTotalMinorUnits, 1100);
    expect(summary.remainingBudgetMinorUnits, 400);
    expect(summary.projectedRemainingBudgetMinorUnits, -100);
    expect(summary.projectedOverLimit, isTrue);
    expect(summary.actualByCategoryMinorUnits[PlanExpenseCategory.gifts], 600);
  });

  test('expenses require a value and local spending date requires actual', () {
    expect(
      () => expense(id: firstExpenseId, category: PlanExpenseCategory.other),
      throwsArgumentError,
    );
    expect(
      () => PlanExpense(
        id: UuidV4.parse(firstExpenseId),
        planId: UuidV4.parse(planId),
        name: 'Expense',
        category: PlanExpenseCategory.other,
        estimatedAmountMinorUnits: 100,
        actualAmountMinorUnits: null,
        actualSpendingDate: LocalDate(2026, 12, 14),
        notes: null,
        createdAt: createdAt,
        updatedAt: createdAt,
      ),
      throwsArgumentError,
    );
  });

  test('aggregate calculations reject int64 overflow', () {
    final budget = PlanBudget(
      planId: UuidV4.parse(planId),
      currencyCode: 'USD',
      spendingLimitMinorUnits: null,
      createdAt: createdAt,
      updatedAt: createdAt,
    );
    expect(
      () => PlanBudgetSummary.calculate(budget, [
        expense(
          id: firstExpenseId,
          category: PlanExpenseCategory.other,
          actual: maxMinorAmount,
        ),
        expense(
          id: secondExpenseId,
          category: PlanExpenseCategory.other,
          actual: 1,
        ),
      ]),
      throwsArgumentError,
    );
  });
}
