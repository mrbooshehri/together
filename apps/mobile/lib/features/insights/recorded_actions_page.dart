import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/application_state.dart';
import '../../app/calendar_date_system_scope.dart';
import '../../app/shell_widgets.dart';
import '../../design_system/design_system.dart';
import '../../domain/activity_definition.dart';
import '../../domain/activity_snapshot.dart';
import '../../domain/calendar_date_format.dart';
import '../../domain/recorded_actions.dart';
import '../../domain/value_types.dart';
import '../care/care_activity_providers.dart';
import 'recorded_action_providers.dart';
import 'recorded_action_time_zone.dart';

/// Local form draft for explicitly recording an action that has occurred.
final class RecordedActionCaptureSheet extends ConsumerStatefulWidget {
  const RecordedActionCaptureSheet({
    super.key,
    required this.application,
    this.correction,
  });

  final ApplicationSessions application;
  final RecordedAction? correction;

  @override
  ConsumerState<RecordedActionCaptureSheet> createState() =>
      _RecordedActionCaptureSheetState();
}

class _RecordedActionCaptureSheetState
    extends ConsumerState<RecordedActionCaptureSheet> {
  late final TextEditingController _notes = TextEditingController(
    text: widget.correction?.actionNotes ?? '',
  );
  late final TextEditingController _title = TextEditingController(
    text: widget.correction?.snapshot.activityName ?? '',
  );
  late ActivityGeneralCategory _category =
      ActivityGeneralCategory.tryParse(
        widget.correction?.categoryCode ??
            ActivityGeneralCategory.care.categoryCode,
      ) ??
      ActivityGeneralCategory.care;
  bool _alsoSaveToLibrary = false;
  late final DateTime _now = _asLocal(widget.application.clock());
  late LocalDate _date =
      widget.correction?.originalLocalDate ??
      LocalDate(_now.year, _now.month, _now.day);
  late LocalTime _time = LocalTime(_now.hour, _now.minute);
  UuidV4? _activityId;
  bool _dateChanged = false;
  bool _timeChanged = false;
  bool _dirty = false;
  bool _saving = false;
  bool _allowPop = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _notes.addListener(_markDirty);
    _title.addListener(_markDirty);
  }

  void _markDirty() => _dirty = true;

  @override
  void dispose() {
    _notes.removeListener(_markDirty);
    _notes.dispose();
    _title.removeListener(_markDirty);
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final definitions = ref.watch(
      careActivityDefinitionsProvider(widget.application.care.activities),
    );
    final zone = ref.watch(localTimeZoneIdProvider);
    final correctionFields = widget.correction == null
        ? null
        : ref.watch(recordedActionLocalTimeFieldsProvider(widget.correction!));
    final needsCurrentZone =
        widget.correction == null || _dateChanged || _timeChanged;
    final activities =
        definitions.asData?.value ?? const <ActivityDefinition>[];
    final correction = widget.correction;
    final originalFields = correctionFields?.asData?.value;
    final displayDate = _date;
    final displayTime = correction != null && !_timeChanged
        ? originalFields?.time ?? _time
        : _time;
    final selected = activities
        .where((activity) => activity.id == _activityId)
        .firstOrNull;
    final originalDefinition = activities
        .where((activity) => activity.id == correction?.activityDefinitionId)
        .firstOrNull;
    final value = selected ?? originalDefinition;
    final loading =
        (needsCurrentZone && zone.isLoading) ||
        (correctionFields?.isLoading ?? false);

    Widget? unavailable;
    if (needsCurrentZone && zone.hasError) {
      unavailable = _stateMessage(
        context,
        title: 'Time zone unavailable',
        description: 'The action was not saved because its local time zone could not be verified.',
        action: TogetherButton(
          label: 'Retry',
          onPressed: () => ref.invalidate(localTimeZoneIdProvider),
        ),
      );
    } else if (correction != null && correctionFields!.hasError) {
      unavailable = _stateMessage(
        context,
        title: 'Original time could not be resolved',
        description: 'The correction was not saved. The original action and its history are unchanged.',
        action: TogetherButton(
          label: 'Retry',
          onPressed: () =>
              ref.invalidate(recordedActionLocalTimeFieldsProvider(correction)),
        ),
      );
    } else if (loading) {
      unavailable = const TogetherLoadingState(
        label: 'Preparing the action form',
      );
    }

    final canSave = unavailable == null && _title.text.trim().isNotEmpty;
    final theme = Theme.of(context);
    final inputSurface = theme.brightness == Brightness.dark
        ? TogetherColors.darkCanvas
        : TogetherColors.canvas;
    InputDecoration decoration(String hint) => InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: inputSurface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: TogetherSpacing.x16,
        vertical: TogetherSpacing.x12,
      ),
    );
    Widget field(String label, Widget input) => Padding(
      padding: const EdgeInsets.only(bottom: TogetherSpacing.x16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label, style: theme.textTheme.labelLarge),
          const SizedBox(height: TogetherSpacing.x4),
          input,
        ],
      ),
    );

    final body =
        unavailable ??
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            field(
              'What did you do?',
              TextField(
                key: const ValueKey('recorded-action-title'),
                controller: _title,
                textCapitalization: TextCapitalization.sentences,
                onChanged: (_) => setState(_markDirty),
                decoration: decoration('Describe the action'),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: TogetherSpacing.x16),
              child: TogetherDropdownField<ActivityDefinition>(
                key: const ValueKey('recorded-action-activity'),
                label: 'Choose from Activity Library (optional)',
                value: value,
                hint: definitions.isLoading
                    ? 'Loading activities'
                    : 'No activity selected',
                options: [
                  for (final activity in activities)
                    TogetherDropdownOption(
                      value: activity,
                      label: activity.name,
                    ),
                ],
                onChanged: definitions.isLoading
                    ? null
                    : (activity) => setState(() {
                        _activityId = activity?.id;
                        if (activity != null) {
                          _title.text = activity.name;
                          _category = activity.generalCategory ?? _category;
                        }
                        _alsoSaveToLibrary = false;
                        _error = null;
                        _markDirty();
                      }),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: TogetherSpacing.x16),
              child: DropdownButtonFormField<ActivityGeneralCategory>(
                key: ValueKey('recorded-action-category-${_category.name}'),
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: [
                  for (final category in ActivityGeneralCategory.values)
                    DropdownMenuItem(
                      value: category,
                      child: Text(_categoryLabel(category)),
                    ),
                ],
                onChanged: value == null
                    ? (category) {
                        if (category != null) {
                          setState(() {
                            _category = category;
                            _markDirty();
                          });
                        }
                      }
                    : null,
              ),
            ),
            if (definitions.hasError)
              Padding(
                padding: const EdgeInsets.only(bottom: TogetherSpacing.x12),
                child: Text(
                  'Activity Library is unavailable. You can still record this action directly.',
                  style: theme.textTheme.bodySmall,
                ),
              ),
            if (value == null && correction == null)
              CheckboxListTile(
                key: const ValueKey('also-save-to-activity-library'),
                contentPadding: EdgeInsets.zero,
                value: _alsoSaveToLibrary,
                title: const Text('Also save to Activity Library'),
                onChanged: (selected) => setState(() {
                  _alsoSaveToLibrary = selected ?? false;
                  _markDirty();
                }),
              ),
            Padding(
              padding: const EdgeInsets.only(bottom: TogetherSpacing.x16),
              child: TogetherDateField(
                label: 'Action date',
                value: context.formatCalendarDate(
                  DateTime(
                    displayDate.year,
                    displayDate.month,
                    displayDate.day,
                  ),
                  style: CalendarDateFormatStyle.long,
                ),
                placeholder: 'Choose date',
                semanticLabel: 'Action date',
                onPressed: _chooseDate,
                required: true,
              ),
            ),
            field(
              'Action time',
              OutlinedButton.icon(
                key: const ValueKey('action-time'),
                onPressed: _chooseTime,
                icon: const Icon(Icons.schedule_outlined),
                label: Text(_timeLabel(context, displayTime)),
                style: OutlinedButton.styleFrom(
                  alignment: AlignmentDirectional.centerStart,
                  backgroundColor: inputSurface,
                  side: BorderSide.none,
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            Semantics(
              label: 'Action time zone',
              child: Padding(
                padding: const EdgeInsets.only(bottom: TogetherSpacing.x16),
                child: Text(
                  correction != null && !_dateChanged && !_timeChanged
                      ? 'Original time zone: ${correction.timeZoneId.value}'
                      : zone.asData == null
                      ? 'Device time zone unavailable'
                      : 'Device time zone: ${zone.requireValue.value}',
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ),
            field(
              'Action notes (optional)',
              TextField(
                key: const ValueKey('action-notes'),
                controller: _notes,
                onChanged: (_) => setState(_markDirty),
                minLines: 2,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                decoration: decoration('Add a note about what happened'),
              ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: TogetherSpacing.x16),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    _error!,
                    key: const ValueKey('action-save-error'),
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ),
              ),
          ],
        );

    return PopScope(
      canPop: _allowPop,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_requestClose());
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final media = MediaQuery.of(context);
          final keyboardInset = media.viewInsets.bottom;
          final viewportHeight = constraints.maxHeight.isFinite
              ? constraints.maxHeight.clamp(0, media.size.height).toDouble()
              : media.size.height;
          final availableHeight =
              (viewportHeight - media.padding.top - keyboardInset)
                  .clamp(0, double.infinity)
                  .toDouble();
          return AnimatedPadding(
            duration: const Duration(milliseconds: 150),
            padding: EdgeInsets.only(bottom: keyboardInset),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: availableHeight),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: SingleChildScrollView(
                        key: const ValueKey('action-form-scroll'),
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          TogetherSpacing.x24,
                          0,
                          TogetherSpacing.x24,
                          0,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              correction == null
                                  ? 'Log an action'
                                  : 'Correct action',
                              style: theme.textTheme.headlineSmall,
                            ),
                            const SizedBox(height: TogetherSpacing.x8),
                            Text(
                              correction == null
                                  ? 'Record something that has already happened.'
                                  : 'A correction adds a new version and keeps the earlier record in history.',
                              style: theme.textTheme.bodyMedium,
                            ),
                            const SizedBox(height: TogetherSpacing.x24),
                            body,
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      key: const ValueKey('action-form-footer'),
                      padding: const EdgeInsets.fromLTRB(
                        TogetherSpacing.x24,
                        TogetherSpacing.x16,
                        TogetherSpacing.x24,
                        TogetherSpacing.x16,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TogetherButton(
                              key: const ValueKey('cancel-action'),
                              label: 'Cancel',
                              variant: TogetherButtonVariant.secondary,
                              onPressed: _saving ? null : _requestClose,
                            ),
                          ),
                          const SizedBox(width: TogetherSpacing.x12),
                          Expanded(
                            child: TogetherButton(
                              key: const ValueKey('save-action'),
                              label: _saving
                                  ? 'Saving…'
                                  : correction == null
                                  ? 'Save action'
                                  : 'Save correction',
                              onPressed: _saving || !canSave
                                  ? null
                                  : () => _save(
                                      selected: selected,
                                      category: _category,
                                      alsoSaveToLibrary: _alsoSaveToLibrary,
                                      currentZone: zone.asData?.value,
                                    ),
                              fullWidth: true,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _stateMessage(
    BuildContext context, {
    required String title,
    required String description,
    required Widget action,
  }) => TogetherCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: TogetherSpacing.x8),
        Text(description),
        const SizedBox(height: TogetherSpacing.x16),
        action,
      ],
    ),
  );

  Future<void> _chooseDate() async {
    final initial = DateTime(_date.year, _date.month, _date.day);
    final selected = await showTogetherDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1),
      lastDate: DateTime(_now.year, _now.month, _now.day),
      currentDate: DateTime(_now.year, _now.month, _now.day),
      purposeLabel: 'Select action date',
    );
    if (selected == null || !mounted) return;
    setState(() {
      _date = LocalDate(selected.year, selected.month, selected.day);
      _dateChanged = true;
      _error = null;
      _markDirty();
    });
  }

  Future<void> _chooseTime() async {
    final originalTime = widget.correction == null || _timeChanged
        ? null
        : ref
              .read(recordedActionLocalTimeFieldsProvider(widget.correction!))
              .asData
              ?.value
              .time;
    final time = originalTime ?? _time;
    final selected = await showTogetherTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: time.hour, minute: time.minute),
      title: 'Select action time',
      initialPrecision: TogetherTimePrecision.exact,
    );
    if (selected == null || !mounted) return;
    setState(() {
      _time = LocalTime(selected.hour, selected.minute);
      _timeChanged = true;
      _error = null;
      _markDirty();
    });
  }

  Future<void> _requestClose() async {
    if (_saving || !mounted) return;
    if (!_dirty) {
      await _closeSheet();
      return;
    }
    final discard = await showTogetherConfirmation(
      context,
      title: 'Discard changes?',
      description: 'Unsaved changes will be lost.',
      safeLabel: 'Keep editing',
      confirmLabel: 'Discard',
      destructive: true,
      safeActionKey: const ValueKey('keep-action-editing'),
      confirmActionKey: const ValueKey('discard-action'),
    );
    if (discard == true) await _closeSheet();
  }

  Future<void> _closeSheet() async {
    if (!mounted) return;
    setState(() => _allowPop = true);
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) Navigator.of(context, rootNavigator: true).pop();
  }

  Future<void> _save({
    required ActivityDefinition? selected,
    required ActivityGeneralCategory category,
    required bool alsoSaveToLibrary,
    required TimeZoneId? currentZone,
  }) async {
    final correction = widget.correction;
    final title = _title.text.trim();
    if (title.isEmpty) {
      setState(() => _error = 'Enter what you did before saving.');
      return;
    }

    final sameOriginalMoment =
        correction != null && !_dateChanged && !_timeChanged;
    DateTime localMoment;
    TimeZoneId zone;
    LocalDate localDate;
    if (sameOriginalMoment) {
      localMoment = correction.occurredAt.toDateTime();
      zone = correction.timeZoneId;
      localDate = correction.originalLocalDate;
    } else {
      localMoment = DateTime(
        _date.year,
        _date.month,
        _date.day,
        _time.hour,
        _time.minute,
      );
      if (localMoment.year != _date.year ||
          localMoment.month != _date.month ||
          localMoment.day != _date.day ||
          localMoment.hour != _time.hour ||
          localMoment.minute != _time.minute) {
        setState(
          () => _error = 'That local time does not exist because of a clock change. Choose another time.',
        );
        return;
      }
      if (localMoment.isAfter(_now)) {
        setState(() => _error = 'An action cannot be recorded in the future.');
        return;
      }
      if (currentZone == null) {
        setState(
          () => _error = 'The device time zone could not be verified. The action was not saved.',
        );
        return;
      }
      zone = currentZone;
      localDate = _date;
    }

    ActivityDefinition? createdDefinition;
    if (correction == null && selected == null && alsoSaveToLibrary) {
      final instant = UtcInstant.fromDateTime(widget.application.clock());
      createdDefinition = ActivityDefinition(
        id: ref.read(recordedActionIdGeneratorProvider).next(),
        name: title,
        categoryCode: category.categoryCode,
        contextCodes: {ActivityContextCode.anyTime},
        estimatedDurationMinutes: null,
        requiresPreparation: false,
        planningAvailable: true,
        createdAt: instant,
        modifiedAt: instant,
      );
    }
    final keepOriginalSnapshot =
        correction != null &&
        selected == null &&
        title == correction.snapshot.activityName &&
        category.categoryCode == correction.categoryCode;
    final snapshot = keepOriginalSnapshot
        ? correction.snapshot
        : selected != null
        ? ActivitySnapshot.fromDefinition(selected)
        : ActivitySnapshot(
            activityName: title,
            categoryCode: category.categoryCode,
            contextCodes: {ActivityContextCode.anyTime},
            estimatedDurationMinutes: null,
            requiresPreparation: false,
          );
    final actionId = ref.read(recordedActionIdGeneratorProvider).next();
    final action = correction == null
        ? RecordedAction(
            id: actionId,
            occurredAt: UtcInstant.fromDateTime(localMoment),
            originalLocalDate: localDate,
            timeZoneId: zone,
            snapshot: snapshot,
            categoryCode: snapshot.categoryCode,
            origin: RecordedActionOrigin.selfInitiated,
            actionNotes: _notes.text,
            activityDefinitionId: createdDefinition?.id ?? selected?.id,
          )
        : correction.corrected(
            id: actionId,
            occurredAt: UtcInstant.fromDateTime(localMoment),
            originalLocalDate: localDate,
            timeZoneId: zone,
            snapshot: snapshot,
            categoryCode: snapshot.categoryCode,
            origin: correction.origin,
            actionNotes: _notes.text,
            activityDefinitionId:
                selected?.id ?? correction.activityDefinitionId,
            planStepId: correction.planStepId,
            reminderOccurrenceId: correction.reminderOccurrenceId,
          );

    setState(() {
      _saving = true;
      _error = null;
    });
    var librarySaved = false;
    try {
      if (createdDefinition != null) {
        await ref
            .read(
              careActivityCommandsProvider(widget.application.care.activities),
            )
            .save(createdDefinition, isNew: true);
        librarySaved = true;
      }
      await ref
          .read(recordedActionCommandsProvider(widget.application))
          .append(action);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            correction == null ? 'Action recorded.' : 'Correction saved.',
          ),
        ),
      );
      await _closeSheet();
    } on Object {
      if (librarySaved && createdDefinition != null) {
        try {
          await ref
              .read(
                careActivityCommandsProvider(
                  widget.application.care.activities,
                ),
              )
              .delete(createdDefinition.id);
        } on Object {
          // Keep the original error visible; a failed compensating removal is
          // surfaced by the follow-up message so a partial save is not hidden.
          if (mounted) {
            setState(
              () => _error = 'The action failed to save and the new Activity Library entry could not be removed.',
            );
          }
        }
      }
      if (!mounted) return;
      if (_error == null) {
        setState(() => _error = 'The action could not be saved. Try again.');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

String _categoryLabel(ActivityGeneralCategory category) => switch (category) {
  ActivityGeneralCategory.communication => 'Communication',
  ActivityGeneralCategory.romance => 'Romance',
  ActivityGeneralCategory.qualityTime => 'Quality time',
  ActivityGeneralCategory.care => 'Care',
  ActivityGeneralCategory.surprises => 'Surprises',
  ActivityGeneralCategory.occasionPreparation => 'Occasion preparation',
};

/// Displays effective action versions only. Correction history is available
/// from each action's details and remains separate from the normal list.
final class RecordedActionsPage extends ConsumerWidget {
  const RecordedActionsPage({
    super.key,
    required this.application,
    required this.onBack,
    required this.onProfile,
    required this.onCapture,
    required this.onCorrect,
    required this.bottomPadding,
  });

  final ApplicationSessions application;
  final VoidCallback onBack;
  final VoidCallback onProfile;
  final VoidCallback onCapture;
  final ValueChanged<RecordedAction> onCorrect;
  final double bottomPadding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(recordedActionHistoryProvider(application));
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsetsDirectional.fromSTEB(
            TogetherSpacing.x24,
            TogetherSpacing.x12,
            TogetherSpacing.x24,
            bottomPadding,
          ),
          children: [
            TogetherSecondaryPageHeader(onBack: onBack, onProfile: onProfile),
            const SizedBox(height: TogetherSpacing.x24),
            state.when(
              loading: () => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Action history',
                    style: Theme.of(context).textTheme.displayLarge,
                  ),
                  const SizedBox(height: TogetherSpacing.card),
                  const TogetherLoadingState(label: 'Loading action history'),
                ],
              ),
              error: (_, _) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Action history',
                    style: Theme.of(context).textTheme.displayLarge,
                  ),
                  const SizedBox(height: TogetherSpacing.card),
                  TogetherEmptyState(
                    icon: Icons.error_outline,
                    title: 'History could not be loaded',
                    description: 'Your action records have not been changed.',
                    action: TogetherButton(
                      label: 'Retry',
                      onPressed: () => ref.invalidate(
                        recordedActionHistoryProvider(application),
                      ),
                    ),
                  ),
                ],
              ),
              data: (snapshot) {
                final history = snapshot.history;
                final actions = [...?history?.effectiveActions]
                  ..sort((left, right) {
                    final byDate = right.occurredAt.compareTo(left.occurredAt);
                    return byDate != 0
                        ? byDate
                        : left.id.value.compareTo(right.id.value);
                  });
                if (actions.isEmpty) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Action history',
                        style: Theme.of(context).textTheme.displayLarge,
                      ),
                      const SizedBox(height: TogetherSpacing.card),
                      TogetherEmptyState(
                        icon: Icons.auto_awesome_outlined,
                        title: 'No actions recorded yet',
                        description: 'Actions you choose to log will appear in this history.',
                        action: TogetherResponsiveEmptyAction(
                          label: 'Log an action',
                          leadingSymbol: TogetherSymbol.plus,
                          onPressed: onCapture,
                        ),
                      ),
                    ],
                  );
                }
                final groups = <String, List<RecordedAction>>{};
                for (final action in actions) {
                  final date = action.originalLocalDate;
                  final key = '${date.year}-${date.month}-${date.day}';
                  groups.putIfAbsent(key, () => []).add(action);
                }
                final entries = groups.entries.toList()
                  ..sort((left, right) {
                    final leftAction = left.value.first;
                    final rightAction = right.value.first;
                    final dateOrder = rightAction.originalLocalDate.compareTo(
                      leftAction.originalLocalDate,
                    );
                    return dateOrder != 0
                        ? dateOrder
                        : rightAction.occurredAt.compareTo(
                            leftAction.occurredAt,
                          );
                  });
                final now = _asLocal(application.clock());
                final today = LocalDate(now.year, now.month, now.day);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Action history',
                      style: Theme.of(context).textTheme.displayLarge,
                    ),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TogetherContextualAction(
                        key: const ValueKey('action-history-log'),
                        label: 'Log an action',
                        icon: TogetherIconography.of(TogetherSymbol.plus),
                        onPressed: onCapture,
                      ),
                    ),
                    const SizedBox(height: TogetherSpacing.x16),
                    for (final entry in entries) ...[
                      Padding(
                        padding: const EdgeInsets.only(
                          bottom: TogetherSpacing.x8,
                        ),
                        child: Text(
                          entry.value.first.originalLocalDate == today
                              ? 'Today · ${context.formatCalendarDate(DateTime(today.year, today.month, today.day), style: CalendarDateFormatStyle.long)}'
                              : context.formatCalendarDate(
                                  DateTime(
                                    entry.value.first.originalLocalDate.year,
                                    entry.value.first.originalLocalDate.month,
                                    entry.value.first.originalLocalDate.day,
                                  ),
                                  style: CalendarDateFormatStyle.long,
                                ),
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                      TogetherCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: TogetherSpacing.x16,
                          vertical: TogetherSpacing.x8,
                        ),
                        child: Column(
                          children: [
                            for (
                              var index = 0;
                              index < entry.value.length;
                              index++
                            ) ...[
                              if (index > 0)
                                const Divider(height: TogetherSpacing.x16),
                              _ActionHistoryCard(
                                action: entry.value[index],
                                onTap: () =>
                                    _showDetails(context, entry.value[index]),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: TogetherSpacing.x16),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showDetails(BuildContext context, RecordedAction action) async {
    final result = await showTogetherModal<_ActionDetailResult>(
      context,
      (_) => _RecordedActionDetails(
        application: application,
        action: action,
        onCorrect: () => onCorrect(action),
      ),
    );
    if (result == _ActionDetailResult.deleted && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Action history deleted.')));
    }
  }
}

enum _ActionDetailResult { deleted, correct }

class _ActionHistoryCard extends ConsumerWidget {
  const _ActionHistoryCard({required this.action, required this.onTap});

  final RecordedAction action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = Localizations.localeOf(context).toString();
    final date = context.formatCalendarDate(
      DateTime(
        action.originalLocalDate.year,
        action.originalLocalDate.month,
        action.originalLocalDate.day,
      ),
      style: CalendarDateFormatStyle.long,
      locale: locale,
    );
    final time = ref.watch(recordedActionLocalTimeFieldsProvider(action));
    return Semantics(
      button: true,
      label: '${action.snapshot.activityName}, $date',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: ValueKey('recorded-action-${action.id.value}'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(TogetherRadius.small),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: TogetherSpacing.x8),
            child: Row(
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: 92,
                    minHeight: 42,
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(
                        TogetherRadius.medium,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: Center(
                        child: time.when(
                          loading: () => const SizedBox.square(
                            dimension: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          error: (_, _) => const Text('—'),
                          data: (fields) => Text(
                            _timeLabel(context, fields.time),
                            maxLines: 1,
                            softWrap: false,
                            style: Theme.of(context).textTheme.labelLarge
                                ?.copyWith(
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: TogetherSpacing.x12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        action.snapshot.activityName,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: TogetherSpacing.x8),
                Icon(
                  Icons.chevron_right,
                  size: 20,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RecordedActionDetails extends ConsumerStatefulWidget {
  const _RecordedActionDetails({
    required this.application,
    required this.action,
    required this.onCorrect,
  });

  final ApplicationSessions application;
  final RecordedAction action;
  final VoidCallback onCorrect;

  @override
  ConsumerState<_RecordedActionDetails> createState() =>
      _RecordedActionDetailsState();
}

class _RecordedActionDetailsState
    extends ConsumerState<_RecordedActionDetails> {
  late Future<RecordedActionHistory?> _history;

  @override
  void initState() {
    super.initState();
    _history = ref
        .read(recordedActionCommandsProvider(widget.application))
        .findCorrectionHistory(widget.action.id);
  }

  @override
  Widget build(BuildContext context) {
    final action = widget.action;
    final localFields = ref.watch(
      recordedActionLocalTimeFieldsProvider(action),
    );
    final locale = Localizations.localeOf(context).toString();
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.fromSTEB(24, 8, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              action.snapshot.activityName,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            TogetherCard(
              padding: const EdgeInsets.all(TogetherSpacing.x16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ActionDetailLine(
                    icon: Icons.calendar_today_outlined,
                    text: context.formatCalendarDate(
                      DateTime(
                        action.originalLocalDate.year,
                        action.originalLocalDate.month,
                        action.originalLocalDate.day,
                      ),
                      style: CalendarDateFormatStyle.long,
                      locale: locale,
                    ),
                  ),
                  const SizedBox(height: TogetherSpacing.x8),
                  localFields.when(
                    loading: () => const TogetherLoadingState(
                      label: 'Resolving original time',
                    ),
                    error: (_, _) => _ActionDetailLine(
                      icon: Icons.schedule_outlined,
                      text: 'Time unavailable · ${action.timeZoneId.value}',
                    ),
                    data: (fields) => _ActionDetailLine(
                      icon: Icons.schedule_outlined,
                      text:
                          '${_timeLabel(context, fields.time)} · ${action.timeZoneId.value}',
                    ),
                  ),
                ],
              ),
            ),
            if (action.actionNotes?.isNotEmpty == true) ...[
              const SizedBox(height: 12),
              Text(
                'Action note',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              Text(action.actionNotes!),
            ],
            const SizedBox(height: 20),
            FutureBuilder<RecordedActionHistory?>(
              future: _history,
              builder: (context, state) {
                if (state.hasError) return const Text('History unavailable.');
                if (!state.hasData) {
                  return const TogetherLoadingState(
                    label: 'Loading correction history',
                  );
                }
                final versions =
                    state.data?.actions ?? const <RecordedAction>[];
                return ExpansionTile(
                  key: const ValueKey('action-correction-history'),
                  tilePadding: EdgeInsets.zero,
                  childrenPadding: const EdgeInsets.only(
                    bottom: TogetherSpacing.x12,
                  ),
                  title: Text(
                    'Correction history',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  subtitle: Text(
                    '${versions.length} ${versions.length == 1 ? 'version' : 'versions'}',
                  ),
                  children: [
                    for (var index = 0; index < versions.length; index++) ...[
                      if (index > 0) const Divider(height: 16),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(versions[index].snapshot.activityName),
                        subtitle: Text(
                          '${context.formatCalendarDate(DateTime(versions[index].originalLocalDate.year, versions[index].originalLocalDate.month, versions[index].originalLocalDate.day), style: CalendarDateFormatStyle.long, locale: locale)}${versions[index].actionNotes?.isNotEmpty == true ? ' · ${versions[index].actionNotes}' : ''}',
                        ),
                        trailing: Text(
                          index == versions.length - 1 ? 'Current' : 'Prior',
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            TogetherButton(
              key: const ValueKey('correct-action'),
              label: 'Correct action',
              leading: Icons.edit_outlined,
              onPressed: _correct,
              fullWidth: true,
            ),
            const SizedBox(height: 8),
            TogetherButton(
              key: const ValueKey('delete-action-chain'),
              label: 'Delete action history',
              leading: Icons.delete_outline,
              variant: TogetherButtonVariant.text,
              onPressed: _confirmDelete,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _correct() async {
    final route = ModalRoute.of(context);
    final onCorrect = widget.onCorrect;
    Navigator.of(context).pop(_ActionDetailResult.correct);
    await route?.completed;
    onCorrect();
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showTogetherConfirmation(
      context,
      title: 'Delete action history?',
      description:
          'This removes this action and every correction in its history.',
      safeLabel: 'Keep history',
      confirmLabel: 'Delete history',
      destructive: true,
      confirmActionKey: const ValueKey('confirm-delete-action-chain'),
    );
    if (confirmed != true || !mounted) return;
    try {
      await ref
          .read(recordedActionCommandsProvider(widget.application))
          .deleteCorrectionChain(widget.action.id);
      if (mounted) Navigator.of(context).pop(_ActionDetailResult.deleted);
    } on Object {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Action history could not be deleted.')),
      );
    }
  }
}

final class _ActionDetailLine extends StatelessWidget {
  const _ActionDetailLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(
        icon,
        size: 18,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
      const SizedBox(width: TogetherSpacing.x8),
      Expanded(child: Text(text)),
    ],
  );
}

DateTime _asLocal(DateTime value) => value.isUtc ? value.toLocal() : value;

String _timeLabel(BuildContext context, LocalTime time) =>
    MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay(hour: time.hour, minute: time.minute));
