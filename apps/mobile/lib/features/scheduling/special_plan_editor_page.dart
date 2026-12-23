import 'dart:async';

import 'dart:ui' show SemanticsValidationResult;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/application_state.dart';
import '../../app/shell_widgets.dart';
import '../../design_system/design_system.dart';
import '../../domain/planning_models.dart';
import '../../domain/repository_contracts.dart';
import '../../domain/value_types.dart';
import 'scheduling_data_providers.dart';

final class SpecialPlanEditorPage extends ConsumerStatefulWidget {
  const SpecialPlanEditorPage({
    super.key,
    required this.application,
    required this.onBack,
    required this.onProfile,
    this.idGenerator,
    this.initialPlan,
    this.initialSteps = const [],
    this.initialDependencies = const [],
  });

  final ApplicationSessions application;
  final VoidCallback onBack;
  final VoidCallback onProfile;
  final UuidV4Generator? idGenerator;
  final MomentPlan? initialPlan;
  final List<PlanStep> initialSteps;
  final List<PlanStepDependency> initialDependencies;

  @override
  ConsumerState<SpecialPlanEditorPage> createState() =>
      _SpecialPlanEditorPageState();
}

final class _SpecialPlanEditorPageState
    extends ConsumerState<SpecialPlanEditorPage> {
  final _name = TextEditingController();
  final _description = TextEditingController();
  bool _dateEnabled = false;
  LocalDate? _date;
  SpecialPlanCategory? _category;
  String? _nameError;
  String? _categoryError;
  String? _dateError;
  String? _saveError;
  bool _dirty = false;
  bool _saving = false;
  bool _allowPop = false;
  late final UuidV4Generator _ids =
      widget.idGenerator ?? SecureUuidV4Generator();

  @override
  void initState() {
    super.initState();
    final plan = widget.initialPlan;
    if (plan == null) return;
    _name.text = plan.title;
    _description.text = plan.description ?? '';
    _category = plan.specialPlanCategory;
    _dateEnabled =
        plan.scheduleAnchor.kind == PlanAnchorKind.standalone &&
        plan.scheduleAnchor.date != null;
    _date = plan.scheduleAnchor.date;
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasValidationErrors = _nameError != null || _categoryError != null;
    return PopScope<MomentPlan>(
      canPop: _allowPop,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_requestClose());
      },
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(24, 12, 24, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TogetherSecondaryPageHeader(
                  onBack: _requestClose,
                  onProfile: widget.onProfile,
                ),
                const SizedBox(height: TogetherSpacing.x16),
                Expanded(
                  child: ListView(
                    key: const PageStorageKey<String>('special-plan-editor'),
                    padding: const EdgeInsets.only(bottom: TogetherSpacing.x16),
                    children: [
                      TogetherGradientCard(
                        gradient: TogetherGradient.moments,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.celebration_outlined, size: 28),
                            const SizedBox(height: TogetherSpacing.x12),
                            Text(
                              widget.initialPlan == null
                                  ? 'Make it memorable.'
                                  : 'Edit special plan.',
                              style: theme.textTheme.headlineSmall,
                            ),
                            const SizedBox(height: TogetherSpacing.x8),
                            Text(
                              'Some moments deserve a little more thought.',
                              style: theme.textTheme.bodyLarge,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: TogetherSpacing.x24),
                      Text(
                        'What are you planning?',
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: TogetherSpacing.x12),
                      _categoryTiles(context),
                      const SizedBox(height: TogetherSpacing.x24),
                      _fieldLabel(context, 'Plan name', required: true),
                      const SizedBox(height: TogetherSpacing.x8),
                      Semantics(
                        key: const ValueKey('special-plan-name-semantics'),
                        hint: _nameError,
                        validationResult: _nameError == null
                            ? SemanticsValidationResult.none
                            : SemanticsValidationResult.invalid,
                        child: TextField(
                          key: const ValueKey('special-plan-name'),
                          controller: _name,
                          enabled: !_saving,
                          textCapitalization: TextCapitalization.sentences,
                          textInputAction: TextInputAction.next,
                          onChanged: (_) => setState(() {
                            _dirty = true;
                            _nameError = null;
                            _saveError = null;
                          }),
                          decoration: InputDecoration(
                            hintText: 'e.g. Celebrate a special day',
                          ),
                        ),
                      ),
                      const SizedBox(height: TogetherSpacing.x16),
                      _fieldLabel(context, 'Description'),
                      const SizedBox(height: TogetherSpacing.x8),
                      TextField(
                        key: const ValueKey('special-plan-description'),
                        controller: _description,
                        enabled: !_saving,
                        minLines: 2,
                        maxLines: 5,
                        textCapitalization: TextCapitalization.sentences,
                        onChanged: (_) => setState(() {
                          _dirty = true;
                          _saveError = null;
                        }),
                        decoration: const InputDecoration(
                          hintText: 'Add a little more detail (optional)',
                        ),
                      ),
                      const SizedBox(height: TogetherSpacing.x16),
                      if (widget.initialPlan?.scheduleAnchor.kind ==
                          PlanAnchorKind.occasion)
                        const Text(
                          'The date is managed by its linked occasion.',
                        )
                      else ...[
                        SwitchListTile.adaptive(
                          key: const ValueKey('special-plan-date-toggle'),
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Add a target date'),
                          value: _dateEnabled,
                          onChanged: _saving ? null : _toggleDate,
                        ),
                        if (_dateEnabled) ...[
                          TogetherDateField(
                            key: const ValueKey('special-plan-date'),
                            label: 'Target date',
                            value: _date == null
                                ? null
                                : DateFormat.yMMMMd().format(
                                    DateTime(
                                      _date!.year,
                                      _date!.month,
                                      _date!.day,
                                    ),
                                  ),
                            placeholder: 'Choose a date',
                            error: _dateError,
                            onPressed: _saving ? null : _chooseDate,
                          ),
                          const SizedBox(height: TogetherSpacing.x16),
                        ],
                      ],
                      Container(
                        padding: const EdgeInsets.all(TogetherSpacing.card),
                        decoration: BoxDecoration(
                          color: TogetherColors.cream.withValues(
                            alpha: theme.brightness == Brightness.dark
                                ? 0.22
                                : 0.5,
                          ),
                          borderRadius: BorderRadius.circular(
                            TogetherRadius.large,
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.spa_outlined),
                            const SizedBox(width: TogetherSpacing.x12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'One thing at a time.',
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: TogetherSpacing.x4),
                                  const Text(
                                    'Start with the moment. You can add preparation details when you are ready.',
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_saveError != null) ...[
                        const SizedBox(height: TogetherSpacing.x16),
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            _saveError!,
                            style: TextStyle(color: theme.colorScheme.error),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (hasValidationErrors)
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (_nameError != null)
                            Semantics(
                              key: const ValueKey(
                                'special-plan-name-error-semantics',
                              ),
                              container: true,
                              excludeSemantics: true,
                              liveRegion: true,
                              label: 'Plan name error: $_nameError',
                              child: Text(
                                _nameError!,
                                key: const ValueKey('special-plan-name-error'),
                                style: TextStyle(
                                  color: theme.colorScheme.error,
                                ),
                              ),
                            ),
                          if (_categoryError != null) ...[
                            const SizedBox(height: TogetherSpacing.x4),
                            Semantics(
                              key: const ValueKey(
                                'special-plan-category-error-semantics',
                              ),
                              container: true,
                              excludeSemantics: true,
                              liveRegion: true,
                              label: 'Plan category error: $_categoryError',
                              child: Text(
                                _categoryError!,
                                key: const ValueKey(
                                  'special-plan-category-error',
                                ),
                                style: TextStyle(
                                  color: theme.colorScheme.error,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  )
                else
                  const SizedBox(height: TogetherSpacing.x8),
                Row(
                  children: [
                    Expanded(
                      child: TogetherButton(
                        key: const ValueKey('special-plan-cancel'),
                        label: 'Cancel',
                        variant: TogetherButtonVariant.outlined,
                        fullWidth: true,
                        onPressed: _saving ? null : _requestClose,
                      ),
                    ),
                    const SizedBox(width: TogetherSpacing.x12),
                    Expanded(
                      child: TogetherButton(
                        key: const ValueKey('special-plan-save'),
                        label: widget.initialPlan == null
                            ? 'Create special plan'
                            : 'Save changes',
                        fullWidth: true,
                        loading: _saving,
                        onPressed: _saving ? null : _save,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _categoryTiles(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = constraints.maxWidth >= 600 ? 3 : 2;
      final gap = TogetherSpacing.x12;
      final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final category in SpecialPlanCategory.values)
            SizedBox(
              width: width,
              child: _SpecialCategoryTile(
                category: category,
                selected: _category == category,
                onTap: _saving
                    ? null
                    : () => setState(() {
                        _category = category;
                        _categoryError = null;
                        _dirty = true;
                        _saveError = null;
                      }),
              ),
            ),
        ],
      );
    },
  );

  Widget _fieldLabel(
    BuildContext context,
    String value, {
    bool required = false,
  }) => Text.rich(
    TextSpan(
      text: value,
      children: [
        if (required)
          TextSpan(
            text: ' *',
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
      ],
    ),
    style: Theme.of(context).textTheme.labelLarge,
  );

  void _toggleDate(bool value) => setState(() {
    _dateEnabled = value;
    _date = null;
    _dateError = null;
    _dirty = true;
  });

  Future<void> _chooseDate() async {
    final now = widget.application.clock();
    final selected = await showTogetherDatePicker(
      context: context,
      initialDate: _date == null
          ? DateTime(now.year, now.month, now.day)
          : DateTime(_date!.year, _date!.month, _date!.day),
      firstDate: DateTime(1, 1, 1),
      lastDate: DateTime(9999, 12, 31),
      currentDate: DateTime(now.year, now.month, now.day),
      purposeLabel: 'Select plan target date',
    );
    if (selected == null || !mounted) return;
    setState(() {
      _date = LocalDate(selected.year, selected.month, selected.day);
      _dateError = null;
      _dirty = true;
      _saveError = null;
    });
  }

  bool _validate() {
    final nameError = _name.text.trim().isEmpty ? 'Enter a plan name.' : null;
    final categoryError = _category == null && widget.initialPlan == null
        ? 'Choose a plan category.'
        : null;
    final dateError = _dateEnabled && _date == null
        ? 'Choose a target date.'
        : null;
    setState(() {
      _nameError = nameError;
      _categoryError = categoryError;
      _dateError = dateError;
    });
    return nameError == null && categoryError == null && dateError == null;
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _saveError = null;
    });
    if (!_validate()) {
      setState(() => _saving = false);
      return;
    }
    final now = UtcInstant.fromDateTime(widget.application.clock());
    final existingPlan = widget.initialPlan;
    final description = _description.text.trim();
    final scheduleAnchor =
        existingPlan?.scheduleAnchor.kind == PlanAnchorKind.occasion
        ? existingPlan!.scheduleAnchor
        : PlanScheduleAnchor.standalone(date: _date);
    final plan = existingPlan == null
        ? MomentPlan(
            id: _ids.next(),
            title: _name.text.trim(),
            description: description.isEmpty ? null : description,
            scheduleAnchor: scheduleAnchor,
            planType: PlanType.special,
            specialPlanCategory: _category!,
            status: MomentPlanStatus.draft,
            createdAt: now,
            modifiedAt: now,
          )
        : existingPlan.reviseMaterially(
            title: _name.text.trim(),
            description: description.isEmpty ? null : description,
            clearDescription: description.isEmpty,
            scheduleAnchor: scheduleAnchor,
            specialPlanCategory: _category,
            modifiedAt: now,
          );
    try {
      await ref
          .read(schedulingCommandsProvider(widget.application))
          .savePlanAggregate(
            plan: plan,
            steps: existingPlan == null ? const [] : widget.initialSteps,
            dependencies: existingPlan == null
                ? const []
                : widget.initialDependencies,
          );
      if (!mounted) return;
      _dirty = false;
      await _dismiss(plan);
    } on RepositoryFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _saveError = switch (failure.code) {
          RepositoryFailureCode.persistenceDisabled =>
            'Planning is not available right now. Your draft is still here.',
          RepositoryFailureCode.storageNotReady ||
          RepositoryFailureCode.temporarilyUnavailable =>
            'Planning is temporarily unavailable. Try saving again.',
          RepositoryFailureCode.conflict ||
          RepositoryFailureCode.constraintViolation =>
            'This plan could not be saved. Review the details and try again.',
          _ => 'The plan could not be saved. Your draft is still here.',
        };
      });
    } catch (_) {
      if (mounted) {
        setState(
          () => _saveError =
              'The plan could not be saved. Your draft is still here.',
        );
      }
    } finally {
      if (mounted && !_allowPop) setState(() => _saving = false);
    }
  }

  Future<void> _requestClose() async {
    if (_saving || !mounted) return;
    if (!_dirty) {
      await _dismiss();
      return;
    }
    final discard = await showTogetherDialog<bool>(
      context,
      builder: (context) => AlertDialog(
        title: const Text('Discard special plan?'),
        content: const Text('Your unsaved plan will be lost.'),
        actions: [
          TextButton(
            key: const ValueKey('keep-special-plan-editing'),
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            key: const ValueKey('discard-special-plan'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (discard == true && mounted) await _dismiss();
  }

  Future<void> _dismiss([MomentPlan? result]) async {
    if (!mounted) return;
    if (!_allowPop) setState(() => _allowPop = true);
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) Navigator.of(context).pop(result);
  }
}

final class _SpecialCategoryTile extends StatelessWidget {
  const _SpecialCategoryTile({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final SpecialPlanCategory category;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = _categoryLabel(category);
    return Semantics(
      key: ValueKey('special-plan-category-${category.code}'),
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(TogetherRadius.large),
          child: Container(
            constraints: const BoxConstraints(minHeight: 80),
            padding: const EdgeInsets.all(TogetherSpacing.x12),
            decoration: BoxDecoration(
              color: selected
                  ? TogetherColors.cream.withValues(
                      alpha: theme.brightness == Brightness.dark ? 0.45 : 0.8,
                    )
                  : theme.colorScheme.surfaceContainerHighest.withValues(
                      alpha: 0.55,
                    ),
              borderRadius: BorderRadius.circular(TogetherRadius.large),
              border: Border.all(
                color: selected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.outlineVariant,
                width: selected ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                Icon(_categoryIcon(category), size: 24),
                const SizedBox(width: TogetherSpacing.x8),
                Expanded(child: Text(label, style: theme.textTheme.labelLarge)),
                Icon(
                  selected ? Icons.check_circle_rounded : Icons.circle_outlined,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String _categoryLabel(SpecialPlanCategory category) => switch (category) {
  SpecialPlanCategory.celebration => 'Celebration',
  SpecialPlanCategory.anniversary => 'Anniversary',
  SpecialPlanCategory.birthday => 'Birthday',
  SpecialPlanCategory.trip => 'Trip',
  SpecialPlanCategory.surprise => 'Surprise',
  SpecialPlanCategory.other => 'Other',
};

IconData _categoryIcon(SpecialPlanCategory category) => switch (category) {
  SpecialPlanCategory.celebration => Icons.celebration_outlined,
  SpecialPlanCategory.anniversary => Icons.favorite_outline_rounded,
  SpecialPlanCategory.birthday => Icons.cake_outlined,
  SpecialPlanCategory.trip => Icons.luggage_outlined,
  SpecialPlanCategory.surprise => Icons.redeem_outlined,
  SpecialPlanCategory.other => Icons.auto_awesome_outlined,
};
