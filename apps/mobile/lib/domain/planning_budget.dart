import 'currency_catalog.dart';
import 'value_types.dart';

enum PlanExpenseCategory {
  gifts('gifts'),
  foodAndDining('food_dining'),
  flowersAndDecorations('flowers_decorations'),
  travelAndTransport('travel_transport'),
  accommodation('accommodation'),
  activities('activities'),
  venue('venue'),
  other('other');

  const PlanExpenseCategory(this.code);

  final String code;

  static PlanExpenseCategory parse(String code) => switch (code) {
    'gifts' => PlanExpenseCategory.gifts,
    'food_dining' => PlanExpenseCategory.foodAndDining,
    'flowers_decorations' => PlanExpenseCategory.flowersAndDecorations,
    'travel_transport' => PlanExpenseCategory.travelAndTransport,
    'accommodation' => PlanExpenseCategory.accommodation,
    'activities' => PlanExpenseCategory.activities,
    'venue' => PlanExpenseCategory.venue,
    'other' => PlanExpenseCategory.other,
    _ => throw FormatException('Unknown plan expense category: $code.'),
  };
}

/// A Special Plan's single configured currency and optional spending limit.
/// A null limit means no limit; zero is an explicit zero limit.
final class PlanBudget {
  static const serializationVersion = 1;

  PlanBudget({
    required this.planId,
    required String currencyCode,
    required this.spendingLimitMinorUnits,
    required this.createdAt,
    required this.updatedAt,
  }) : currencyCode = _currencyCode(currencyCode) {
    _validateAmount(spendingLimitMinorUnits, 'spendingLimitMinorUnits');
    if (updatedAt.compareTo(createdAt) < 0) {
      throw ArgumentError('Budget update cannot predate creation.');
    }
  }

  final UuidV4 planId;
  final String currencyCode;
  final int? spendingLimitMinorUnits;
  final UtcInstant createdAt;
  final UtcInstant updatedAt;

  PlanBudget edit({
    required String currencyCode,
    required int? spendingLimitMinorUnits,
    required UtcInstant at,
  }) {
    if (at.compareTo(updatedAt) < 0) {
      throw ArgumentError('Budget update time must be monotonic.');
    }
    return PlanBudget(
      planId: planId,
      currencyCode: currencyCode,
      spendingLimitMinorUnits: spendingLimitMinorUnits,
      createdAt: createdAt,
      updatedAt: at,
    );
  }
}

/// One expense, denominated in its owning plan budget's currency.
final class PlanExpense {
  static const serializationVersion = 1;

  PlanExpense({
    required this.id,
    required this.planId,
    required String name,
    required this.category,
    required this.estimatedAmountMinorUnits,
    required this.actualAmountMinorUnits,
    required this.actualSpendingDate,
    required String? notes,
    required this.createdAt,
    required this.updatedAt,
  }) : name = _required(name, 'name'),
       notes = _optional(notes) {
    _validateAmount(estimatedAmountMinorUnits, 'estimatedAmountMinorUnits');
    _validateAmount(actualAmountMinorUnits, 'actualAmountMinorUnits');
    if (estimatedAmountMinorUnits == null && actualAmountMinorUnits == null) {
      throw ArgumentError('An expense requires an estimate or actual amount.');
    }
    if (actualAmountMinorUnits == null && actualSpendingDate != null) {
      throw ArgumentError('A spending date requires an actual amount.');
    }
    if (updatedAt.compareTo(createdAt) < 0) {
      throw ArgumentError('Expense update cannot predate creation.');
    }
  }

  final UuidV4 id;
  final UuidV4 planId;
  final String name;
  final PlanExpenseCategory category;
  final int? estimatedAmountMinorUnits;
  final int? actualAmountMinorUnits;
  final LocalDate? actualSpendingDate;
  final String? notes;
  final UtcInstant createdAt;
  final UtcInstant updatedAt;

  PlanExpense edit({
    required String name,
    required PlanExpenseCategory category,
    required int? estimatedAmountMinorUnits,
    required int? actualAmountMinorUnits,
    required LocalDate? actualSpendingDate,
    required String? notes,
    required UtcInstant at,
  }) {
    if (at.compareTo(updatedAt) < 0) {
      throw ArgumentError('Expense update time must be monotonic.');
    }
    return PlanExpense(
      id: id,
      planId: planId,
      name: name,
      category: category,
      estimatedAmountMinorUnits: estimatedAmountMinorUnits,
      actualAmountMinorUnits: actualAmountMinorUnits,
      actualSpendingDate: actualSpendingDate,
      notes: notes,
      createdAt: createdAt,
      updatedAt: at,
    );
  }
}

/// Financial values derived from a budget and its canonical expense records.
final class PlanBudgetSummary {
  PlanBudgetSummary._({
    required this.totalEstimatesMinorUnits,
    required this.actualSpendingMinorUnits,
    required this.outstandingEstimatesMinorUnits,
    required this.projectedTotalMinorUnits,
    required this.remainingBudgetMinorUnits,
    required this.projectedRemainingBudgetMinorUnits,
    required this.actualByCategoryMinorUnits,
  });

  factory PlanBudgetSummary.calculate(
    PlanBudget budget,
    Iterable<PlanExpense> expenses,
  ) {
    var estimates = 0;
    var actual = 0;
    var outstanding = 0;
    final byCategory = <PlanExpenseCategory, int>{};
    for (final expense in expenses) {
      if (expense.planId != budget.planId) {
        throw ArgumentError('Expense does not belong to this budget.');
      }
      final estimate = expense.estimatedAmountMinorUnits;
      final spent = expense.actualAmountMinorUnits;
      if (estimate != null) estimates = _checkedAdd(estimates, estimate);
      if (spent != null) {
        actual = _checkedAdd(actual, spent);
        byCategory[expense.category] = _checkedAdd(
          byCategory[expense.category] ?? 0,
          spent,
        );
      } else {
        outstanding = _checkedAdd(outstanding, estimate!);
      }
    }
    final projected = _checkedAdd(actual, outstanding);
    final limit = budget.spendingLimitMinorUnits;
    return PlanBudgetSummary._(
      totalEstimatesMinorUnits: estimates,
      actualSpendingMinorUnits: actual,
      outstandingEstimatesMinorUnits: outstanding,
      projectedTotalMinorUnits: projected,
      remainingBudgetMinorUnits: limit == null ? null : limit - actual,
      projectedRemainingBudgetMinorUnits: limit == null
          ? null
          : limit - projected,
      actualByCategoryMinorUnits: Map.unmodifiable(byCategory),
    );
  }

  final int totalEstimatesMinorUnits;
  final int actualSpendingMinorUnits;
  final int outstandingEstimatesMinorUnits;
  final int projectedTotalMinorUnits;
  final int? remainingBudgetMinorUnits;
  final int? projectedRemainingBudgetMinorUnits;
  final Map<PlanExpenseCategory, int> actualByCategoryMinorUnits;

  bool get actualOverLimit =>
      remainingBudgetMinorUnits != null && remainingBudgetMinorUnits! < 0;
  bool get projectedOverLimit =>
      projectedRemainingBudgetMinorUnits != null &&
      projectedRemainingBudgetMinorUnits! < 0;
}

const int maxMinorAmount = 0x7fffffffffffffff;

void _validateAmount(int? amount, String field) {
  if (amount != null && (amount < 0 || amount > maxMinorAmount)) {
    throw ArgumentError.value(amount, field, 'Amount is outside int64 range.');
  }
}

int _checkedAdd(int left, int right) {
  if (right < 0 || left > maxMinorAmount - right) {
    throw ArgumentError('Budget aggregate exceeds int64 range.');
  }
  return left + right;
}

String _currencyCode(String value) {
  if (CurrencyCatalog.find(value) == null) {
    throw ArgumentError.value(value, 'currencyCode', 'Unsupported ISO code.');
  }
  return value;
}

String _required(String value, String field) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) throw ArgumentError.value(value, field, 'Required.');
  return trimmed;
}

String? _optional(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}
