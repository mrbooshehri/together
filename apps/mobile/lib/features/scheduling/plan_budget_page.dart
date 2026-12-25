import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/application_state.dart';
import '../../app/calendar_date_system_scope.dart';
import '../../app/shell_widgets.dart';
import '../../design_system/design_system.dart';
import '../../domain/budget_money.dart';
import '../../domain/currency_catalog.dart';
import '../../domain/planning_budget.dart';
import '../../domain/planning_models.dart';
import '../../domain/repository_contracts.dart';
import '../../domain/value_types.dart';
import 'scheduling_data_providers.dart';

enum _ExpenseFilter { all, estimated, recorded }

/// Budget collection owned by the retained Planning navigation context.
final class PlanBudgetPage extends ConsumerStatefulWidget {
  const PlanBudgetPage({
    super.key,
    required this.application,
    required this.plan,
    required this.onProfile,
    required this.idGenerator,
  });

  final ApplicationSessions application;
  final MomentPlan plan;
  final VoidCallback onProfile;
  final UuidV4Generator idGenerator;

  @override
  ConsumerState<PlanBudgetPage> createState() => _PlanBudgetPageState();
}

class _PlanBudgetPageState extends ConsumerState<PlanBudgetPage> {
  _ExpenseFilter _filter = _ExpenseFilter.all;
  final bool _busy = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    final budget = ref.watch(
      planningBudgetProvider((widget.application, widget.plan.id)),
    );
    final expenses = ref.watch(
      planningExpensesProvider((widget.application, widget.plan.id)),
    );
    return Scaffold(
      body: SafeArea(
        child: ListView(
          key: const PageStorageKey<String>('special-plan-budget'),
          padding: EdgeInsetsDirectional.fromSTEB(
            24,
            12,
            24,
            MediaQuery.paddingOf(context).bottom + 24,
          ),
          children: [
            TogetherSecondaryPageHeader(
              onBack: () => Navigator.of(context).pop(),
              onProfile: widget.onProfile,
            ),
            const SizedBox(height: TogetherSpacing.x24),
            Text('Budget', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: TogetherSpacing.x4),
            Text(
              'Thoughtful moments, within your means.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: TogetherSpacing.x16),
            Text(
              widget.plan.title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: TogetherSpacing.x12),
            if (budget.isLoading || expenses.isLoading)
              const TogetherCard(
                child: TogetherLoadingState(label: 'Loading budget'),
              )
            else if (budget.hasError || expenses.hasError)
              const TogetherErrorState(
                title: 'Budget is unavailable.',
                message: 'Try again when Planning is available.',
              )
            else
              _content(budget.requireValue, expenses.requireValue),
            if (_error != null) ...[
              const SizedBox(height: TogetherSpacing.x12),
              Semantics(
                liveRegion: true,
                child: Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _content(PlanBudget? budget, List<PlanExpense> expenses) {
    final theme = Theme.of(context);
    final currency = budget == null
        ? null
        : CurrencyCatalog.find(budget.currencyCode)!;
    final summary = budget == null
        ? null
        : PlanBudgetSummary.calculate(budget, expenses);
    final shown =
        expenses
            .where(
              (item) => switch (_filter) {
                _ExpenseFilter.all => true,
                _ExpenseFilter.estimated =>
                  item.estimatedAmountMinorUnits != null,
                _ExpenseFilter.recorded => item.actualAmountMinorUnits != null,
              },
            )
            .toList()
          ..sort((a, b) {
            final byUpdate = b.updatedAt.compareTo(a.updatedAt);
            return byUpdate != 0 ? byUpdate : a.id.value.compareTo(b.id.value);
          });
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _summaryCard(budget, summary, currency),
        const SizedBox(height: TogetherSpacing.x12),
        TogetherButton(
          key: const ValueKey('edit-plan-budget'),
          label: budget == null ? 'Set up budget' : 'Edit budget',
          leading: Icons.tune_rounded,
          variant: TogetherButtonVariant.outlined,
          onPressed: _busy
              ? null
              : () => unawaited(_editBudget(budget, expenses)),
        ),
        if (budget != null) ...[
          const SizedBox(height: TogetherSpacing.x16),
          _financialLine(
            'Actual spending',
            formatMinorUnits(
              summary!.actualSpendingMinorUnits,
              currency!,
              _locale,
            ),
          ),
          _financialLine(
            'Remaining budget',
            budget.spendingLimitMinorUnits == null
                ? 'No spending limit'
                : formatMinorUnits(
                    summary.remainingBudgetMinorUnits!,
                    currency,
                    _locale,
                  ),
          ),
          _financialLine(
            'Total estimates',
            formatMinorUnits(
              summary.totalEstimatesMinorUnits,
              currency,
              _locale,
            ),
          ),
          _financialLine(
            'Projected total',
            formatMinorUnits(
              summary.projectedTotalMinorUnits,
              currency,
              _locale,
            ),
          ),
          if (summary.actualOverLimit)
            _advisory('Recorded spending is above the limit.'),
          if (summary.projectedOverLimit && !summary.actualOverLimit)
            _advisory('Current estimates project spending above the limit.'),
          const SizedBox(height: TogetherSpacing.x24),
          Text('Spending by category', style: theme.textTheme.titleLarge),
          const SizedBox(height: TogetherSpacing.x8),
          if (summary.actualByCategoryMinorUnits.isEmpty)
            const TogetherCard(
              child: Text('Recorded spending will appear here.'),
            )
          else
            TogetherCard(
              child: Column(
                children: [
                  for (final entry
                      in summary.actualByCategoryMinorUnits.entries)
                    _financialLine(
                      _categoryName(entry.key),
                      formatMinorUnits(entry.value, currency, _locale),
                    ),
                ],
              ),
            ),
        ],
        const SizedBox(height: TogetherSpacing.x24),
        Row(
          children: [
            Expanded(
              child: Text(
                'Expenses · ${shown.length} of ${expenses.length}',
                style: theme.textTheme.titleLarge,
              ),
            ),
            TogetherButton(
              key: const ValueKey('add-plan-expense'),
              label: 'Add expense',
              leading: Icons.add_rounded,
              variant: TogetherButtonVariant.secondary,
              onPressed: budget == null || _busy
                  ? null
                  : () => unawaited(_editExpense(budget)),
            ),
          ],
        ),
        const SizedBox(height: TogetherSpacing.x8),
        Wrap(
          spacing: TogetherSpacing.x8,
          children: [
            for (final filter in _ExpenseFilter.values)
              ChoiceChip(
                label: Text(switch (filter) {
                  _ExpenseFilter.all => 'All',
                  _ExpenseFilter.estimated => 'Estimated',
                  _ExpenseFilter.recorded => 'Recorded',
                }),
                selected: _filter == filter,
                onSelected: (_) => setState(() => _filter = filter),
              ),
          ],
        ),
        const SizedBox(height: TogetherSpacing.x12),
        if (budget == null)
          TogetherEmptyState(
            icon: Icons.account_balance_wallet_outlined,
            title: 'Set a currency to begin.',
            description:
                'You can track expenses without setting a spending limit.',
            action: TogetherResponsiveEmptyAction(
              label: 'Set up budget',
              leadingSymbol: TogetherSymbol.plus,
              onPressed: _busy
                  ? null
                  : () => unawaited(_editBudget(null, expenses)),
            ),
          )
        else if (expenses.isEmpty)
          const TogetherEmptyState(
            icon: Icons.receipt_long_outlined,
            title: 'No expenses yet.',
            description: 'Add an estimate or record an amount when you spend.',
          )
        else if (shown.isEmpty)
          const TogetherEmptyState(
            icon: Icons.filter_alt_off_rounded,
            title: 'No matching expenses.',
            description: 'Try another expense filter.',
          )
        else
          for (final expense in shown) ...[
            _expenseCard(expense, currency!),
            const SizedBox(height: TogetherSpacing.x8),
          ],
      ],
    );
  }

  String get _locale => Localizations.localeOf(context).toString();

  Widget _summaryCard(
    PlanBudget? budget,
    PlanBudgetSummary? summary,
    CurrencyMetadata? currency,
  ) {
    final amount = budget == null || summary == null
        ? 'Choose a currency to track spending.'
        : '${formatMinorUnits(summary.actualSpendingMinorUnits, currency!, _locale)} recorded'
              '${budget.spendingLimitMinorUnits == null ? '' : ' · ${formatMinorUnits(budget.spendingLimitMinorUnits!, currency, _locale)} limit'}';
    return TogetherGradientCard(
      key: const ValueKey('plan-budget-summary'),
      gradient: TogetherGradient.moments,
      child: Row(
        children: [
          Text(
            currency?.symbol ?? '¤',
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(color: TogetherColors.ink),
          ),
          const SizedBox(width: TogetherSpacing.x12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Budget',
                  style: Theme.of(context).textTheme.labelMedium
                      ?.copyWith(color: TogetherColors.ink),
                ),
                const SizedBox(height: TogetherSpacing.x4),
                Text(
                  amount,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(color: TogetherColors.ink),
                ),
                if (summary != null &&
                    budget?.spendingLimitMinorUnits != null) ...[
                  const SizedBox(height: TogetherSpacing.x8),
                  LinearProgressIndicator(
                    value:
                        summary.actualSpendingMinorUnits /
                        (budget!.spendingLimitMinorUnits == 0
                                ? 1
                                : budget.spendingLimitMinorUnits!)
                            .clamp(0, 1)
                            .toDouble(),
                    color: const Color(0xFFB9A8D8),
                    backgroundColor: Colors.white.withValues(alpha: .5),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _expenseCard(
    PlanExpense expense,
    CurrencyMetadata currency,
  ) => TogetherCard(
    child: InkWell(
      key: ValueKey('budget-expense-${expense.id.value}'),
      onTap: () => unawaited(_showExpenseDetails(expense, currency)),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: const Color(0xFFE9E3F3),
            child: Text(currency.symbol, textDirection: ui.TextDirection.ltr),
          ),
          const SizedBox(width: TogetherSpacing.x12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  expense.name,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(_categoryName(expense.category)),
                if (expense.estimatedAmountMinorUnits != null)
                  Text(
                    'Estimate · ${formatMinorUnits(expense.estimatedAmountMinorUnits!, currency, _locale)}',
                  ),
                if (expense.actualAmountMinorUnits != null)
                  Text(
                    'Recorded · ${formatMinorUnits(expense.actualAmountMinorUnits!, currency, _locale)}',
                  ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    ),
  );

  Widget _financialLine(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        Text(value),
      ],
    ),
  );

  Widget _advisory(String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: TogetherSpacing.x8),
    child: Text(text, style: Theme.of(context).textTheme.bodySmall),
  );

  Future<void> _editBudget(
    PlanBudget? existing,
    List<PlanExpense> expenses,
  ) async {
    final saved = await showTogetherModal<bool>(
      context,
      (_) => _BudgetEditorSheet(
        initial: existing,
        currencyLocked: existing != null && expenses.isNotEmpty,
        onSave: (currency, limit) async {
          final now = UtcInstant.fromDateTime(
            widget.application.clock().toUtc(),
          );
          final value = existing == null
              ? PlanBudget(
                  planId: widget.plan.id,
                  currencyCode: currency.code,
                  spendingLimitMinorUnits: limit,
                  createdAt: now,
                  updatedAt: now,
                )
              : existing.edit(
                  currencyCode: currency.code,
                  spendingLimitMinorUnits: limit,
                  at: now,
                );
          await ref
              .read(schedulingCommandsProvider(widget.application))
              .savePlanBudget(value);
        },
      ),
    );
    if (saved == true && mounted) setState(() => _error = null);
  }

  Future<void> _editExpense(PlanBudget budget, [PlanExpense? existing]) async {
    final saved = await showTogetherModal<bool>(
      context,
      (_) => _ExpenseEditorSheet(
        planId: widget.plan.id,
        currency: CurrencyCatalog.find(budget.currencyCode)!,
        locale: _locale,
        initial: existing,
        idGenerator: widget.idGenerator,
        now: () => UtcInstant.fromDateTime(widget.application.clock().toUtc()),
        onSave: (value) async {
          final commands = ref.read(
            schedulingCommandsProvider(widget.application),
          );
          if (existing == null) {
            await commands.createPlanExpense(value);
          } else {
            await commands.updatePlanExpense(value);
          }
        },
      ),
    );
    if (saved == true && mounted) setState(() => _error = null);
  }

  Future<void> _showExpenseDetails(
    PlanExpense expense,
    CurrencyMetadata currency,
  ) async {
    final action = await showTogetherModal<_ExpenseAction>(
      context,
      (_) => _ExpenseDetailsSheet(
        expense: expense,
        currency: currency,
        locale: _locale,
      ),
    );
    if (!mounted || action == null) return;
    if (action == _ExpenseAction.edit) {
      final budget = ref
          .read(planningBudgetProvider((widget.application, widget.plan.id)))
          .value;
      if (budget != null) await _editExpense(budget, expense);
    } else if (action == _ExpenseAction.delete) {
      final confirmed = await showTogetherDialog<bool>(
        context,
        builder: (context) => AlertDialog(
          title: const Text('Delete expense?'),
          content: const Text('This expense record will be removed.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete'),
            ),
          ],
        ),
      );
      if (confirmed == true) {
        try {
          await ref
              .read(schedulingCommandsProvider(widget.application))
              .deletePlanExpense(planId: widget.plan.id, expenseId: expense.id);
        } on RepositoryFailure {
          if (mounted) {
            setState(() => _error = 'The expense could not be deleted.');
          }
        }
      }
    }
  }
}

enum _ExpenseAction { edit, delete }

final class _BudgetEditorSheet extends StatefulWidget {
  const _BudgetEditorSheet({
    required this.initial,
    required this.currencyLocked,
    required this.onSave,
  });
  final PlanBudget? initial;
  final bool currencyLocked;
  final Future<void> Function(CurrencyMetadata currency, int? limit) onSave;
  @override
  State<_BudgetEditorSheet> createState() => _BudgetEditorSheetState();
}

class _BudgetEditorSheetState extends State<_BudgetEditorSheet> {
  late CurrencyMetadata? _currency = widget.initial == null
      ? null
      : CurrencyCatalog.find(widget.initial!.currencyCode);
  late final _limit = TextEditingController();
  late final _search = TextEditingController();
  String? _error;
  bool _busy = false;
  bool _showCurrencies = false;
  bool _allowPop = false;

  @override
  void initState() {
    super.initState();
    _search.addListener(_refreshSearch);
    if (widget.initial?.spendingLimitMinorUnits case final amount?) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _limit.text =
              formatMinorUnits(
                    amount,
                    CurrencyCatalog.find(widget.initial!.currencyCode)!,
                    Localizations.localeOf(context).toString(),
                  )
                  .replaceAll(
                    CurrencyCatalog.find(widget.initial!.currencyCode)!.symbol,
                    '',
                  )
                  .replaceAll('\u00a0', '')
                  .replaceAll('\u2068', '')
                  .replaceAll('\u2069', '')
                  .trim();
        }
      });
    }
  }

  void _refreshSearch() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _search.removeListener(_refreshSearch);
    _search.dispose();
    _limit.dispose();
    super.dispose();
  }

  Future<void> _close({required bool save}) async {
    if (_busy) return;
    if (!save) {
      if (_isDirty) {
        final discard = await showTogetherDialog<bool>(
          context,
          builder: (context) => AlertDialog(
            title: const Text('Discard changes?'),
            content: const Text('Your budget changes have not been saved.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Keep editing'),
              ),
              FilledButton(
                key: const ValueKey('discard-budget-changes'),
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Discard'),
              ),
            ],
          ),
        );
        if (discard != true) return;
      }
      await _dismiss(false);
      return;
    }
    if (_currency == null) {
      setState(() => _error = 'Choose a currency.');
      return;
    }
    int? limit;
    if (_limit.text.trim().isNotEmpty) {
      try {
        limit = parseMinorUnits(
          _limit.text,
          _currency!,
          Localizations.localeOf(context).toString(),
        );
      } on FormatException catch (error) {
        setState(() => _error = error.message);
        return;
      }
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.onSave(_currency!, limit);
      if (mounted) await _dismiss(true);
    } catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = 'Could not save budget. Your values are still here.';
        });
      }
    }
  }

  bool get _isDirty {
    final old = widget.initial;
    if (old == null) return _currency != null || _limit.text.trim().isNotEmpty;
    if (_currency?.code != old.currencyCode) return true;
    if (_limit.text.trim().isEmpty) return old.spendingLimitMinorUnits != null;
    try {
      return parseMinorUnits(
            _limit.text,
            _currency!,
            Localizations.localeOf(context).toString(),
          ) !=
          old.spendingLimitMinorUnits;
    } on FormatException {
      return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final query = _search.text.trim().toLowerCase();
    final currencies = CurrencyCatalog.all
        .where(
          (item) =>
              item.name.toLowerCase().contains(query) ||
              item.code.toLowerCase().contains(query) ||
              item.symbol.toLowerCase().contains(query),
        )
        .toList();
    return PopScope<bool>(
      canPop: _allowPop,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_close(save: false));
      },
      child: _SheetFrame(
        title: 'Budget settings',
        footer: Row(
          children: [
            Expanded(
              child: TogetherButton(
                label: 'Cancel',
                variant: TogetherButtonVariant.text,
                onPressed: _busy ? null : () => _close(save: false),
              ),
            ),
            const SizedBox(width: TogetherSpacing.x8),
            Expanded(
              child: TogetherButton(
                label: 'Save budget',
                loading: _busy,
                onPressed: _busy ? null : () => _close(save: true),
              ),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Currency', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: TogetherSpacing.x4),
            OutlinedButton(
              key: const ValueKey('budget-currency-picker'),
              onPressed: widget.currencyLocked
                  ? null
                  : () => setState(() => _showCurrencies = !_showCurrencies),
              child: Row(
                children: [
                  Text(
                    _currency?.symbol ?? '¤',
                    textDirection: ui.TextDirection.ltr,
                  ),
                  const SizedBox(width: TogetherSpacing.x8),
                  Expanded(
                    child: Text(
                      _currency == null
                          ? 'Choose currency'
                          : '${_currency!.name} · ${_currency!.code}',
                    ),
                  ),
                  if (_currency != null)
                    const Icon(Icons.check_circle_outline_rounded),
                  if (!widget.currencyLocked)
                    const Icon(Icons.expand_more_rounded),
                ],
              ),
            ),
            if (widget.currencyLocked)
              const Text(
                'Currency is locked while expenses exist. Delete all expenses before changing it.',
              ),
            if (_showCurrencies && !widget.currencyLocked) ...[
              const SizedBox(height: TogetherSpacing.x8),
              TogetherTextField(
                controller: _search,
                label: 'Search currency',
                hint: 'Name, code or symbol',
                leading: const Icon(Icons.search_rounded),
              ),
              const SizedBox(height: TogetherSpacing.x4),
              SizedBox(
                height: 220,
                child: ListView.builder(
                  itemCount: currencies.length,
                  itemBuilder: (context, index) {
                    final item = currencies[index];
                    return ListTile(
                      key: ValueKey('currency-option-${item.code}'),
                      dense: true,
                      leading: SizedBox(
                        width: 42,
                        child: Text(
                          item.symbol,
                          textDirection: ui.TextDirection.ltr,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      title: Text(item.name),
                      subtitle: Text(item.code),
                      trailing: _currency?.code == item.code
                          ? const Icon(Icons.check_rounded)
                          : null,
                      onTap: () => unawaited(_selectCurrency(item)),
                    );
                  },
                ),
              ),
            ],
            const SizedBox(height: TogetherSpacing.x16),
            TogetherTextField(
              controller: _limit,
              label: 'Spending limit (optional)',
              hint: _currency == null ? 'Select a currency first' : '0',
              helper: 'Leave blank for no limit. Zero is a valid limit.',
              enabled: _currency != null,
              leading: _currency == null
                  ? null
                  : Directionality(
                      textDirection: ui.TextDirection.ltr,
                      child: Center(child: Text(_currency!.symbol)),
                    ),
            ),
            if (_error != null) ...[
              const SizedBox(height: TogetherSpacing.x8),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _dismiss(bool result) async {
    if (!mounted) return;
    if (!_allowPop) setState(() => _allowPop = true);
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) Navigator.of(context).pop(result);
  }

  Future<void> _selectCurrency(CurrencyMetadata currency) async {
    if (_currency?.code == currency.code) {
      setState(() => _showCurrencies = false);
      return;
    }
    if (_limit.text.trim().isNotEmpty) {
      final clear = await showTogetherDialog<bool>(
        context,
        builder: (context) => AlertDialog(
          title: const Text('Change currency?'),
          content: const Text(
            'The current spending limit will be cleared. Amounts are never converted.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Clear and change'),
            ),
          ],
        ),
      );
      if (clear != true) return;
    }
    setState(() {
      _currency = currency;
      _showCurrencies = false;
      _search.clear();
      _limit.clear();
    });
  }
}

final class _ExpenseEditorSheet extends StatefulWidget {
  const _ExpenseEditorSheet({
    required this.planId,
    required this.currency,
    required this.locale,
    required this.initial,
    required this.idGenerator,
    required this.now,
    required this.onSave,
  });
  final UuidV4 planId;
  final CurrencyMetadata currency;
  final String locale;
  final PlanExpense? initial;
  final UuidV4Generator idGenerator;
  final UtcInstant Function() now;
  final Future<void> Function(PlanExpense value) onSave;
  @override
  State<_ExpenseEditorSheet> createState() => _ExpenseEditorSheetState();
}

class _ExpenseEditorSheetState extends State<_ExpenseEditorSheet> {
  late final _name = TextEditingController(text: widget.initial?.name);
  late final _estimate = TextEditingController();
  late final _actual = TextEditingController();
  late final _notes = TextEditingController(text: widget.initial?.notes);
  late PlanExpenseCategory _category =
      widget.initial?.category ?? PlanExpenseCategory.other;
  LocalDate? _date;
  bool _busy = false;
  String? _error;
  bool _allowPop = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    if (initial != null) {
      _date = initial.actualSpendingDate;
      _estimate.text = _amountText(initial.estimatedAmountMinorUnits);
      _actual.text = _amountText(initial.actualAmountMinorUnits);
    }
    _actual.addListener(_actualChanged);
  }

  void _actualChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _name.dispose();
    _estimate.dispose();
    _actual.removeListener(_actualChanged);
    _actual.dispose();
    _notes.dispose();
    super.dispose();
  }

  String _amountText(int? amount) => amount == null
      ? ''
      : formatMinorUnits(amount, widget.currency, widget.locale)
            .replaceAll(widget.currency.symbol, '')
            .replaceAll('\u2068', '')
            .replaceAll('\u2069', '')
            .trim();

  bool get _isDirty {
    final old = widget.initial;
    if (old == null) {
      return _name.text.trim().isNotEmpty ||
          _estimate.text.trim().isNotEmpty ||
          _actual.text.trim().isNotEmpty ||
          _notes.text.trim().isNotEmpty ||
          _date != null;
    }
    try {
      int? parse(String value) => value.trim().isEmpty
          ? null
          : parseMinorUnits(value, widget.currency, widget.locale);
      return _name.text.trim() != old.name ||
          _category != old.category ||
          parse(_estimate.text) != old.estimatedAmountMinorUnits ||
          parse(_actual.text) != old.actualAmountMinorUnits ||
          _date != old.actualSpendingDate ||
          (_notes.text.trim().isEmpty ? null : _notes.text.trim()) != old.notes;
    } on FormatException {
      return true;
    }
  }

  Future<void> _close({required bool save}) async {
    if (_busy) return;
    if (!save) {
      final dirty = _isDirty;
      if (dirty) {
        final discard = await showTogetherDialog<bool>(
          context,
          builder: (context) => AlertDialog(
            title: const Text('Discard changes?'),
            content: const Text('Your unsaved expense details will be lost.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Keep editing'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Discard'),
              ),
            ],
          ),
        );
        if (discard != true) return;
      }
      if (mounted) await _dismiss(false);
      return;
    }
    try {
      final name = _name.text.trim();
      if (name.isEmpty) throw const FormatException('Enter an expense name.');
      int? parse(String value) => value.trim().isEmpty
          ? null
          : parseMinorUnits(value, widget.currency, widget.locale);
      final estimate = parse(_estimate.text);
      final actual = parse(_actual.text);
      if (estimate == null && actual == null) {
        throw const FormatException('Enter an estimate or actual amount.');
      }
      if (actual == null && _date != null) {
        throw const FormatException(
          'A spending date requires an actual amount.',
        );
      }
      final now = widget.now();
      final old = widget.initial;
      final expense = old == null
          ? PlanExpense(
              id: widget.idGenerator.next(),
              planId: widget.planId,
              name: name,
              category: _category,
              estimatedAmountMinorUnits: estimate,
              actualAmountMinorUnits: actual,
              actualSpendingDate: actual == null ? null : _date,
              notes: _notes.text,
              createdAt: now,
              updatedAt: now,
            )
          : old.edit(
              name: name,
              category: _category,
              estimatedAmountMinorUnits: estimate,
              actualAmountMinorUnits: actual,
              actualSpendingDate: actual == null ? null : _date,
              notes: _notes.text,
              at: now,
            );
      setState(() {
        _busy = true;
        _error = null;
      });
      await widget.onSave(expense);
      if (mounted) await _dismiss(true);
    } on FormatException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = 'Could not save expense. Your entries are still here.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope<bool>(
    canPop: _allowPop,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) unawaited(_close(save: false));
    },
    child: _SheetFrame(
      title: widget.initial == null ? 'Add expense' : 'Edit expense',
      footer: Row(
        children: [
          Expanded(
            child: TogetherButton(
              label: 'Cancel',
              variant: TogetherButtonVariant.text,
              onPressed: _busy ? null : () => _close(save: false),
            ),
          ),
          const SizedBox(width: TogetherSpacing.x8),
          Expanded(
            child: TogetherButton(
              label: 'Save',
              loading: _busy,
              onPressed: _busy ? null : () => _close(save: true),
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TogetherTextField(
            controller: _name,
            label: 'Expense name',
            hint: 'What is it for?',
          ),
          const SizedBox(height: TogetherSpacing.x12),
          TogetherDropdownField<PlanExpenseCategory>(
            label: 'Category',
            value: _category,
            options: [
              for (final item in PlanExpenseCategory.values)
                TogetherDropdownOption(value: item, label: _categoryName(item)),
            ],
            onChanged: (value) =>
                setState(() => _category = value ?? _category),
            required: true,
          ),
          const SizedBox(height: TogetherSpacing.x12),
          TogetherTextField(
            controller: _estimate,
            label: 'Estimated amount (optional)',
            hint: widget.currency.code,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            leading: Directionality(
              textDirection: ui.TextDirection.ltr,
              child: Center(child: Text(widget.currency.symbol)),
            ),
          ),
          const SizedBox(height: TogetherSpacing.x12),
          TogetherTextField(
            controller: _actual,
            label: 'Actual amount (optional)',
            hint: widget.currency.code,
            helper:
                'Recording actual spending preserves your original estimate.',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            leading: Directionality(
              textDirection: ui.TextDirection.ltr,
              child: Center(child: Text(widget.currency.symbol)),
            ),
          ),
          if (_actual.text.trim().isNotEmpty) ...[
            const SizedBox(height: TogetherSpacing.x12),
            OutlinedButton.icon(
              onPressed: () => unawaited(_pickDate()),
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text(_date?.toJson() ?? 'Spending date (optional)'),
            ),
          ],
          const SizedBox(height: TogetherSpacing.x12),
          TogetherTextField(
            controller: _notes,
            label: 'Notes (optional)',
            maxLines: 3,
          ),
          if (_error != null) ...[
            const SizedBox(height: TogetherSpacing.x8),
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
        ],
      ),
    ),
  );

  Future<void> _dismiss(bool result) async {
    if (!mounted) return;
    if (!_allowPop) setState(() => _allowPop = true);
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) Navigator.of(context).pop(result);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final value = await showDatePicker(
      context: context,
      initialDate: _date == null
          ? now
          : DateTime(_date!.year, _date!.month, _date!.day),
      firstDate: DateTime(1900),
      lastDate: DateTime(2200),
    );
    if (value != null) {
      setState(() => _date = LocalDate(value.year, value.month, value.day));
    }
  }
}

final class _ExpenseDetailsSheet extends StatelessWidget {
  const _ExpenseDetailsSheet({
    required this.expense,
    required this.currency,
    required this.locale,
  });
  final PlanExpense expense;
  final CurrencyMetadata currency;
  final String locale;
  @override
  Widget build(BuildContext context) => _SheetFrame(
    title: expense.name,
    footer: Row(
      children: [
        Expanded(
          child: TogetherButton(
            label: 'Edit expense',
            onPressed: () => Navigator.pop(context, _ExpenseAction.edit),
          ),
        ),
        const SizedBox(width: TogetherSpacing.x8),
        Expanded(
          child: TogetherButton(
            label: 'Delete',
            variant: TogetherButtonVariant.text,
            onPressed: () => Navigator.pop(context, _ExpenseAction.delete),
          ),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TogetherPill(label: _categoryName(expense.category)),
        const SizedBox(height: TogetherSpacing.x12),
        if (expense.estimatedAmountMinorUnits != null)
          _financialLineStatic(
            context,
            'Estimate',
            formatMinorUnits(
              expense.estimatedAmountMinorUnits!,
              currency,
              locale,
            ),
          ),
        if (expense.actualAmountMinorUnits != null)
          _financialLineStatic(
            context,
            'Recorded',
            formatMinorUnits(expense.actualAmountMinorUnits!, currency, locale),
          ),
        if (expense.actualSpendingDate != null)
          _financialLineStatic(
            context,
            'Spending date',
            context.formatCalendarDate(
              DateTime(
                expense.actualSpendingDate!.year,
                expense.actualSpendingDate!.month,
                expense.actualSpendingDate!.day,
              ),
            ),
          ),
        if (expense.estimatedAmountMinorUnits != null &&
            expense.actualAmountMinorUnits != null)
          _financialLineStatic(
            context,
            'Difference (actual − estimate)',
            formatMinorUnits(
              (expense.actualAmountMinorUnits! -
                  expense.estimatedAmountMinorUnits!),
              currency,
              locale,
            ),
          ),
        if (expense.notes != null) ...[
          const SizedBox(height: TogetherSpacing.x12),
          Text(expense.notes!),
        ],
      ],
    ),
  );
}

Widget _financialLineStatic(BuildContext context, String label, String value) =>
    Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(value),
        ],
      ),
    );

String _categoryName(PlanExpenseCategory category) => switch (category) {
  PlanExpenseCategory.gifts => 'Gifts',
  PlanExpenseCategory.foodAndDining => 'Food & dining',
  PlanExpenseCategory.flowersAndDecorations => 'Flowers & decorations',
  PlanExpenseCategory.travelAndTransport => 'Travel & transport',
  PlanExpenseCategory.accommodation => 'Accommodation',
  PlanExpenseCategory.activities => 'Activities',
  PlanExpenseCategory.venue => 'Venue',
  PlanExpenseCategory.other => 'Other',
};

final class _SheetFrame extends StatelessWidget {
  const _SheetFrame({
    required this.title,
    required this.child,
    required this.footer,
  });
  final String title;
  final Widget child;
  final Widget footer;
  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final bottom = media.viewInsets.bottom;
    final sheetHeight = (media.size.height * .88 - bottom)
        .clamp(120.0, media.size.height * .88)
        .toDouble();
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: SizedBox(
        height: sheetHeight,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(24, 16, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).maybePop(false),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsetsDirectional.fromSTEB(24, 8, 24, 16),
                child: child,
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 12),
                child: footer,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
