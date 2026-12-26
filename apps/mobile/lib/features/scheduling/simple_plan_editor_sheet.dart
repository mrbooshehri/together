import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/application_state.dart';
import '../../app/calendar_date_system_scope.dart';
import '../../app/shell_widgets.dart';
import '../../design_system/design_system.dart';
import '../../domain/planning_models.dart';
import '../../domain/calendar_date_format.dart';
import '../../domain/repository_contracts.dart';
import '../../domain/value_types.dart';
import '../insights/recorded_action_time_zone.dart';
import 'scheduling_data_providers.dart';

/// Session/repository-backed editor for the first Simple Plan workflow.
final class SimplePlanEditorSheet extends ConsumerStatefulWidget {
  const SimplePlanEditorSheet({
    super.key,
    required this.application,
    this.idGenerator,
    this.initialPlan,
    this.initialSteps = const [],
    this.initialDependencies = const [],
    this.pageMode = false,
    this.onProfile,
  });

  final ApplicationSessions application;
  final UuidV4Generator? idGenerator;
  final MomentPlan? initialPlan;
  final List<PlanStep> initialSteps;
  final List<PlanStepDependency> initialDependencies;
  final bool pageMode;
  final VoidCallback? onProfile;

  @override
  ConsumerState<SimplePlanEditorSheet> createState() =>
      _SimplePlanEditorSheetState();
}

final class _SimplePlanEditorSheetState
    extends ConsumerState<SimplePlanEditorSheet> {
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final List<TextEditingController> _taskControllers = [];
  bool _dirty = false;
  bool _saving = false;
  bool _allowPop = false;
  bool _dateEnabled = false;
  bool _timeEnabled = false;
  LocalDate? _date;
  LocalTime? _time;
  String? _nameError;
  String? _dateError;
  String? _timeError;
  final Map<int, String> _taskErrors = {};
  String? _error;
  late final UuidV4Generator _ids =
      widget.idGenerator ?? SecureUuidV4Generator();

  @override
  void initState() {
    super.initState();
    final plan = widget.initialPlan;
    if (plan == null) return;
    _nameController.text = plan.title;
    _descriptionController.text = plan.description ?? '';
    _dateEnabled =
        plan.scheduleAnchor.kind == PlanAnchorKind.standalone &&
        plan.scheduleAnchor.date != null;
    _date = plan.scheduleAnchor.date;
    _time = plan.scheduleAnchor.time;
    _timeEnabled = _time != null;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    for (final controller in _taskControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final insets = widget.pageMode
        ? 0.0
        : MediaQuery.viewInsetsOf(context).bottom;
    final editorBody = AnimatedPadding(
      duration: const Duration(milliseconds: 150),
      padding: EdgeInsets.only(bottom: insets),
      child: LayoutBuilder(
        builder: (context, constraints) => ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: (constraints.maxHeight - insets).clamp(
              0,
              double.infinity,
            ),
          ),
          child: SafeArea(
            top: widget.pageMode,
            child: Column(
              mainAxisSize: widget.pageMode
                  ? MainAxisSize.max
                  : MainAxisSize.min,
              children: [
                if (widget.pageMode) ...[
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      TogetherSpacing.x24,
                      TogetherSpacing.x12,
                      TogetherSpacing.x24,
                      0,
                    ),
                    child: TogetherSecondaryPageHeader(
                      onBack: _requestClose,
                      onProfile: widget.onProfile,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      TogetherSpacing.x24,
                      TogetherSpacing.x8,
                      TogetherSpacing.x24,
                      TogetherSpacing.x16,
                    ),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.initialPlan == null
                                ? 'New plan'
                                : 'Edit plan',
                            style: theme.textTheme.headlineLarge,
                          ),
                          Text(
                            'Simple plan',
                            style: theme.textTheme.titleMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                Flexible(
                  child: SingleChildScrollView(
                    key: const ValueKey('simple-plan-editor-scroll'),
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      TogetherSpacing.x24,
                      0,
                      TogetherSpacing.x24,
                      TogetherSpacing.x12,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (!widget.pageMode) ...[
                          Text(
                            widget.initialPlan == null
                                ? 'Plan a little moment'
                                : 'Edit plan',
                            style: theme.textTheme.headlineSmall,
                          ),
                          const SizedBox(height: TogetherSpacing.x8),
                          Text(
                            'Make something ordinary feel special.',
                            style: theme.textTheme.bodyMedium,
                          ),
                          const SizedBox(height: TogetherSpacing.x24),
                        ],
                        _fieldLabel(context, 'Plan name', required: true),
                        const SizedBox(height: TogetherSpacing.x8),
                        TextField(
                          key: const ValueKey('simple-plan-name'),
                          controller: _nameController,
                          enabled: !_saving,
                          textCapitalization: TextCapitalization.sentences,
                          textInputAction: TextInputAction.next,
                          onChanged: (_) => _markDirty(clearNameError: true),
                          decoration: InputDecoration(
                            hintText: 'e.g. Take a walk together',
                            errorText: _nameError,
                          ),
                        ),
                        const SizedBox(height: TogetherSpacing.x16),
                        _fieldLabel(context, 'Description'),
                        const SizedBox(height: TogetherSpacing.x8),
                        TextField(
                          key: const ValueKey('simple-plan-description'),
                          controller: _descriptionController,
                          enabled: !_saving,
                          minLines: 2,
                          maxLines: 5,
                          textCapitalization: TextCapitalization.sentences,
                          onChanged: (_) => _markDirty(),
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
                          TogetherDateField(
                            key: const ValueKey('simple-plan-date'),
                            label: 'Target date',
                            value: !_dateEnabled || _date == null
                                ? 'Not decided'
                                : context.formatCalendarDate(
                                    DateTime(
                                      _date!.year,
                                      _date!.month,
                                      _date!.day,
                                    ),
                                    style: CalendarDateFormatStyle.long,
                                  ),
                            placeholder: 'Not decided',
                            error: _dateError,
                            onPressed: _saving ? null : _chooseDate,
                            onClear: !_dateEnabled
                                ? null
                                : () => _toggleDate(false),
                          ),
                          if (_dateEnabled) ...[
                            SwitchListTile.adaptive(
                              key: const ValueKey('simple-plan-time-toggle'),
                              contentPadding: EdgeInsets.zero,
                              title: const Text('Add a specific time'),
                              value: _timeEnabled,
                              onChanged: _date == null || _saving
                                  ? null
                                  : _toggleTime,
                            ),
                            if (_timeEnabled) _timeField(context),
                          ],
                        ],
                        const SizedBox(height: TogetherSpacing.x16),
                        if (widget.initialPlan == null) ...[
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Preparation checklist',
                                  style: theme.textTheme.titleMedium,
                                ),
                              ),
                              TextButton.icon(
                                key: const ValueKey('simple-plan-add-task'),
                                onPressed: _saving ? null : _addTask,
                                icon: const Icon(Icons.add_rounded),
                                label: const Text('Add task'),
                              ),
                            ],
                          ),
                          if (_taskControllers.isEmpty)
                            Text(
                              'Add optional tasks to help you prepare.',
                              style: theme.textTheme.bodySmall,
                            ),
                          for (
                            var index = 0;
                            index < _taskControllers.length;
                            index++
                          ) ...[
                            const SizedBox(height: TogetherSpacing.x8),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: TextField(
                                    key: ValueKey('simple-plan-task-$index'),
                                    controller: _taskControllers[index],
                                    enabled: !_saving,
                                    textCapitalization:
                                        TextCapitalization.sentences,
                                    onChanged: (_) => setState(() {
                                      _dirty = true;
                                      _taskErrors.remove(index);
                                    }),
                                    decoration: InputDecoration(
                                      labelText:
                                          'Preparation task ${index + 1}',
                                      hintText: 'e.g. Choose a nearby trail',
                                      errorText: _taskErrors[index],
                                    ),
                                  ),
                                ),
                                IconButton(
                                  key: ValueKey(
                                    'simple-plan-remove-task-$index',
                                  ),
                                  tooltip: 'Remove task ${index + 1}',
                                  onPressed: _saving
                                      ? null
                                      : () => _removeTask(index),
                                  icon: const Icon(Icons.delete_outline),
                                ),
                              ],
                            ),
                          ],
                        ] else ...[
                          Text(
                            'Preparation checklist',
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: TogetherSpacing.x8),
                          if (widget.initialSteps.isEmpty)
                            Text(
                              'No preparation tasks yet.',
                              style: theme.textTheme.bodySmall,
                            )
                          else
                            for (final step in widget.initialSteps)
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: const Icon(
                                  Icons.radio_button_unchecked_rounded,
                                ),
                                title: Text(step.title),
                              ),
                        ],
                        if (_error != null) ...[
                          const SizedBox(height: TogetherSpacing.x16),
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              _error!,
                              style: TextStyle(color: theme.colorScheme.error),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                Padding(
                  key: const ValueKey('simple-plan-editor-footer'),
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    TogetherSpacing.x24,
                    TogetherSpacing.x12,
                    TogetherSpacing.x24,
                    TogetherSpacing.x16,
                  ),
                  child: TogetherEditorActionFooter(
                    secondaryKey: const ValueKey('simple-plan-cancel'),
                    secondaryLabel: 'Cancel',
                    onSecondary: _requestClose,
                    primaryKey: const ValueKey('simple-plan-save'),
                    primaryLabel: widget.initialPlan == null
                        ? 'Save plan'
                        : 'Save changes',
                    onPrimary: _save,
                    saving: _saving,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return PopScope<MomentPlan>(
      canPop: _allowPop,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_requestClose());
      },
      child: widget.pageMode
          ? Scaffold(resizeToAvoidBottomInset: true, body: editorBody)
          : editorBody,
    );
  }

  Widget _fieldLabel(
    BuildContext context,
    String text, {
    bool required = false,
  }) => Text.rich(
    TextSpan(
      text: text,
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

  Widget _timeField(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _fieldLabel(context, 'Specific time', required: true),
      const SizedBox(height: TogetherSpacing.x8),
      OutlinedButton.icon(
        key: const ValueKey('simple-plan-time'),
        onPressed: _saving ? null : _chooseTime,
        icon: const Icon(Icons.schedule_rounded),
        label: Text(_time?.toString() ?? 'Choose a time'),
      ),
      if (_timeError != null) ...[
        const SizedBox(height: TogetherSpacing.x4),
        Text(
          _timeError!,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      ],
    ],
  );

  void _markDirty({bool clearNameError = false}) => setState(() {
    _dirty = true;
    _error = null;
    if (clearNameError) _nameError = null;
  });

  void _toggleDate(bool enabled) => setState(() {
    _dateEnabled = enabled;
    _date = null;
    _timeEnabled = false;
    _time = null;
    _dateError = null;
    _timeError = null;
    _dirty = true;
  });

  void _toggleTime(bool enabled) => setState(() {
    _timeEnabled = enabled;
    _time = null;
    _timeError = null;
    _dirty = true;
  });

  Future<void> _chooseDate() async {
    final now = widget.application.clock();
    final initial = _date == null
        ? DateTime(now.year, now.month, now.day)
        : DateTime(_date!.year, _date!.month, _date!.day);
    final selected = await showTogetherDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1, 1, 1),
      lastDate: DateTime(9999, 12, 31),
      currentDate: DateTime(now.year, now.month, now.day),
      purposeLabel: 'Select plan target date',
    );
    if (selected == null || !mounted) return;
    setState(() {
      _dateEnabled = true;
      _date = LocalDate(selected.year, selected.month, selected.day);
      _dateError = null;
      _timeError = null;
      _error = null;
      _dirty = true;
    });
  }

  Future<void> _chooseTime() async {
    final selected = await showTogetherTimePicker(
      context: context,
      initialTime: _time == null
          ? const TimeOfDay(hour: 12, minute: 0)
          : TimeOfDay(hour: _time!.hour, minute: _time!.minute),
      title: 'Select plan time',
      initialPrecision: TogetherTimePrecision.exact,
    );
    if (selected == null || !mounted) return;
    setState(() {
      _time = LocalTime(selected.hour, selected.minute);
      _timeError = null;
      _error = null;
      _dirty = true;
    });
  }

  void _addTask() {
    setState(() {
      _taskControllers.add(TextEditingController());
      _dirty = true;
    });
  }

  void _removeTask(int index) {
    setState(() {
      _taskControllers.removeAt(index).dispose();
      _taskErrors.clear();
      _dirty = true;
    });
  }

  bool _validate() {
    final taskErrors = <int, String>{};
    for (var index = 0; index < _taskControllers.length; index++) {
      if (_taskControllers[index].text.trim().isEmpty) {
        taskErrors[index] = 'Enter a task or remove this row.';
      }
    }
    final nameError = _nameController.text.trim().isEmpty
        ? 'Enter a plan name.'
        : null;
    final dateError = _dateEnabled && _date == null
        ? 'Choose a target date.'
        : null;
    final timeError = _timeEnabled && _time == null
        ? 'Choose a specific time.'
        : null;
    setState(() {
      _nameError = nameError;
      _dateError = dateError;
      _timeError = timeError;
      _taskErrors
        ..clear()
        ..addAll(taskErrors);
    });
    return nameError == null &&
        dateError == null &&
        timeError == null &&
        taskErrors.isEmpty;
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    if (!_validate()) {
      setState(() => _saving = false);
      return;
    }

    final existingPlan = widget.initialPlan;
    TimeZoneId? timeZoneId = _time == null
        ? null
        : existingPlan?.scheduleAnchor.timeZoneId;
    if (_time != null && timeZoneId == null) {
      try {
        timeZoneId = await ref.read(localTimeZoneIdProvider.future);
      } catch (_) {
        if (!mounted) return;
        setState(() {
          _error = 'The device time zone is unavailable. Try again.';
          _saving = false;
        });
        return;
      }
    }

    final now = widget.application.clock();
    final timestamp = UtcInstant.fromDateTime(now);
    final planId = existingPlan?.id ?? _ids.next();
    final description = _descriptionController.text.trim();
    final scheduleAnchor =
        existingPlan?.scheduleAnchor.kind == PlanAnchorKind.occasion
        ? existingPlan!.scheduleAnchor
        : PlanScheduleAnchor.standalone(
            date: _date,
            time: _time,
            timeZoneId: timeZoneId,
          );
    final plan = existingPlan == null
        ? MomentPlan(
            id: planId,
            title: _nameController.text.trim(),
            description: description.isEmpty ? null : description,
            scheduleAnchor: scheduleAnchor,
            planType: PlanType.simple,
            status: MomentPlanStatus.draft,
            createdAt: timestamp,
            modifiedAt: timestamp,
          )
        : existingPlan.reviseMaterially(
            title: _nameController.text.trim(),
            description: description.isEmpty ? null : description,
            clearDescription: description.isEmpty,
            scheduleAnchor: scheduleAnchor,
            modifiedAt: timestamp,
          );
    final steps = existingPlan != null
        ? widget.initialSteps
        : [
            for (var index = 0; index < _taskControllers.length; index++)
              PlanStep(
                id: _ids.next(),
                planId: planId,
                title: _taskControllers[index].text.trim(),
                isRequired: false,
                sequence: index,
                createdAt: timestamp,
                updatedAt: timestamp,
              ),
          ];

    try {
      await ref
          .read(schedulingCommandsProvider(widget.application))
          .savePlanAggregate(
            plan: plan,
            steps: steps,
            dependencies: existingPlan == null
                ? const []
                : widget.initialDependencies,
          );
      if (!mounted) return;
      setState(() {
        _dirty = false;
      });
      await _dismiss(plan);
    } on RepositoryFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _error = switch (failure.code) {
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
      if (!mounted) return;
      setState(
        () => _error = 'The plan could not be saved. Your draft is still here.',
      );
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
    final discard = await showTogetherConfirmation(
      context,
      title: 'Discard changes?',
      description: 'Unsaved changes will be lost.',
      safeLabel: 'Keep editing',
      confirmLabel: 'Discard',
      destructive: true,
      safeActionKey: const ValueKey('keep-simple-plan-editing'),
      confirmActionKey: const ValueKey('discard-simple-plan'),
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
