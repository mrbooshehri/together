import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/application_state.dart';
import '../../app/shell_widgets.dart';
import '../../design_system/design_system.dart';
import '../../domain/activity_definition.dart';
import '../../domain/activity_snapshot.dart';
import '../../domain/recorded_actions.dart';
import '../../domain/value_types.dart';
import '../care/care_activity_providers.dart';
import 'recorded_action_providers.dart';
import 'recorded_action_time_zone.dart';

/// Local form draft for explicitly recording an action that has occurred.
final class RecordedActionCapturePage extends ConsumerStatefulWidget {
  const RecordedActionCapturePage({
    super.key,
    required this.application,
    required this.onBack,
    required this.onProfile,
    required this.bottomPadding,
    this.correction,
  });

  final ApplicationSessions application;
  final VoidCallback onBack;
  final VoidCallback onProfile;
  final double bottomPadding;
  final RecordedAction? correction;

  @override
  ConsumerState<RecordedActionCapturePage> createState() =>
      _RecordedActionCapturePageState();
}

class _RecordedActionCapturePageState
    extends ConsumerState<RecordedActionCapturePage> {
  late final TextEditingController _notes = TextEditingController(
    text: widget.correction?.actionNotes ?? '',
  );
  late final DateTime _now = _asLocal(widget.application.clock());
  late LocalDate _date =
      widget.correction?.originalLocalDate ??
      LocalDate(_now.year, _now.month, _now.day);
  late LocalTime _time = LocalTime(_now.hour, _now.minute);
  UuidV4? _activityId;
  bool _dateChanged = false;
  bool _timeChanged = false;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _notes.dispose();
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

    if (definitions.hasError) {
      return _statePage(
        context,
        title: 'Activities could not be loaded',
        description: 'Try again before recording an action.',
        action: TogetherButton(
          label: 'Retry',
          onPressed: () => ref.invalidate(
            careActivityDefinitionsProvider(widget.application.care.activities),
          ),
        ),
      );
    }
    if (needsCurrentZone && zone.hasError) {
      return _statePage(
        context,
        title: 'Time zone unavailable',
        description: 'The action was not saved because its local time zone could not be verified.',
        action: TogetherButton(
          label: 'Retry',
          onPressed: () => ref.invalidate(localTimeZoneIdProvider),
        ),
      );
    }
    if (widget.correction != null && correctionFields!.hasError) {
      return _statePage(
        context,
        title: 'Original time could not be resolved',
        description: 'The correction was not saved. The original action and its history are unchanged.',
        action: TogetherButton(
          label: 'Retry',
          onPressed: () => ref.invalidate(
            recordedActionLocalTimeFieldsProvider(widget.correction!),
          ),
        ),
      );
    }
    if (definitions.isLoading ||
        (needsCurrentZone && zone.isLoading) ||
        (correctionFields?.isLoading ?? false)) {
      return _statePage(
        context,
        title: widget.correction == null ? 'Log an action' : 'Correct action',
        description: 'Preparing the action form…',
        action: const TogetherLoadingState(label: 'Loading action details'),
      );
    }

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

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsetsDirectional.fromSTEB(
            TogetherSpacing.x24,
            TogetherSpacing.x12,
            TogetherSpacing.x24,
            widget.bottomPadding,
          ),
          children: [
            TogetherShellHeader(onProfile: widget.onProfile),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: widget.onBack,
                icon: const Icon(Icons.arrow_back),
                label: const Text('Back'),
              ),
            ),
            const SizedBox(height: TogetherSpacing.x8),
            Text(
              correction == null ? 'Log an action' : 'Correct action',
              style: Theme.of(context).textTheme.displayLarge,
            ),
            const SizedBox(height: TogetherSpacing.x8),
            Text(
              correction == null
                  ? 'Record something that has already happened.'
                  : 'A correction adds a new version and keeps the earlier record in history.',
            ),
            if (correction != null && originalDefinition == null) ...[
              const SizedBox(height: TogetherSpacing.x16),
              const TogetherCard(
                child: Text(
                  'The original activity is no longer available. Its saved historical snapshot will be preserved unless you select another activity.',
                ),
              ),
            ],
            const SizedBox(height: TogetherSpacing.x24),
            if (activities.isEmpty && correction == null)
              TogetherEmptyState(
                icon: Icons.auto_awesome_outlined,
                title: 'No activities available',
                description:
                    'Add an activity in Care before recording an action.',
                action: TogetherButton(
                  label: 'Back to Care',
                  onPressed: widget.onBack,
                ),
              )
            else ...[
              TogetherDropdownField<ActivityDefinition>(
                key: const ValueKey('recorded-action-activity'),
                label: 'Activity',
                value: value,
                hint: 'Choose an activity',
                required: correction == null,
                options: [
                  for (final activity in activities)
                    TogetherDropdownOption(
                      value: activity,
                      label: activity.name,
                    ),
                ],
                onChanged: (activity) => setState(() {
                  _activityId = activity?.id;
                  _error = null;
                }),
              ),
              if (correction != null &&
                  value == null &&
                  activities.isNotEmpty) ...[
                const SizedBox(height: TogetherSpacing.x8),
                Text(
                  'Leave this blank to preserve the original activity snapshot.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              const SizedBox(height: TogetherSpacing.card),
              TogetherDateField(
                label: 'Action date',
                value:
                    DateFormat.yMMMMd(
                      Localizations.localeOf(context).toString(),
                    ).format(
                      DateTime(
                        displayDate.year,
                        displayDate.month,
                        displayDate.day,
                      ),
                    ),
                placeholder: 'Choose date',
                semanticLabel: 'Action date',
                onPressed: _chooseDate,
                required: true,
              ),
              const SizedBox(height: TogetherSpacing.card),
              Text(
                'Action time',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: TogetherSpacing.x8),
              OutlinedButton.icon(
                key: const ValueKey('action-time'),
                onPressed: _chooseTime,
                icon: const Icon(Icons.schedule_outlined),
                label: Text(_timeLabel(context, displayTime)),
              ),
              const SizedBox(height: TogetherSpacing.x8),
              Semantics(
                label: 'Action time zone',
                child: Text(
                  correction != null && !_dateChanged && !_timeChanged
                      ? 'Original time zone: ${correction.timeZoneId.value}'
                      : zone.asData == null
                      ? 'Device time zone unavailable'
                      : 'Device time zone: ${zone.requireValue.value}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              const SizedBox(height: TogetherSpacing.card),
              TextField(
                key: const ValueKey('action-notes'),
                controller: _notes,
                minLines: 2,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Action notes (optional)',
                  hintText: 'Add a note about what happened',
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: TogetherSpacing.x12),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: TogetherSpacing.x24),
              TogetherButton(
                key: const ValueKey('save-action'),
                label: correction == null ? 'Save action' : 'Save correction',
                leading: Icons.check,
                fullWidth: true,
                loading: _saving,
                onPressed: activities.isEmpty && correction == null
                    ? null
                    : () => _save(
                        activities: activities,
                        selected: selected,
                        currentZone: zone.asData?.value,
                      ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _statePage(
    BuildContext context, {
    required String title,
    required String description,
    required Widget action,
  }) => Scaffold(
    body: SafeArea(
      child: ListView(
        padding: EdgeInsets.all(TogetherSpacing.x24),
        children: [
          Text(title, style: Theme.of(context).textTheme.headlineLarge),
          const SizedBox(height: TogetherSpacing.x12),
          Text(description),
          const SizedBox(height: TogetherSpacing.card),
          action,
          const SizedBox(height: TogetherSpacing.x12),
          TextButton(onPressed: widget.onBack, child: const Text('Back')),
        ],
      ),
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
    final selected = await showTimePicker(
      context: Navigator.of(context, rootNavigator: true).context,
      initialTime: TimeOfDay(hour: time.hour, minute: time.minute),
      useRootNavigator: true,
      helpText: 'Select action time',
    );
    if (selected == null || !mounted) return;
    setState(() {
      _time = LocalTime(selected.hour, selected.minute);
      _timeChanged = true;
      _error = null;
    });
  }

  Future<void> _save({
    required List<ActivityDefinition> activities,
    required ActivityDefinition? selected,
    required TimeZoneId? currentZone,
  }) async {
    final correction = widget.correction;
    final definition =
        selected ??
        (correction == null
            ? null
            : activities
                  .where((value) => value.id == correction.activityDefinitionId)
                  .firstOrNull);
    if (correction == null && definition == null) {
      setState(() => _error = 'Choose an activity before saving.');
      return;
    }
    if (correction != null &&
        definition == null &&
        activities.isNotEmpty &&
        _activityId != null) {
      setState(
        () => _error = 'Choose an available activity or clear the selection.',
      );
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

    final snapshot = correction != null && _activityId == null
        ? correction.snapshot
        : definition == null
        ? correction!.snapshot
        : ActivitySnapshot.fromDefinition(definition);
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
            activityDefinitionId: definition!.id,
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
                definition?.id ?? correction.activityDefinitionId,
            planStepId: correction.planStepId,
            reminderOccurrenceId: correction.reminderOccurrenceId,
          );

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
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
      widget.onBack();
    } on Object {
      if (!mounted) return;
      setState(() => _error = 'The action could not be saved. Try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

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
            TogetherShellHeader(onProfile: onProfile),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: onBack,
                icon: const Icon(Icons.arrow_back),
                label: const Text('Back'),
              ),
            ),
            Text(
              'Action history',
              style: Theme.of(context).textTheme.displayLarge,
            ),
            const SizedBox(height: TogetherSpacing.x8),
            const Text('Only the latest version of each action appears here.'),
            const SizedBox(height: TogetherSpacing.card),
            state.when(
              loading: () =>
                  const TogetherLoadingState(label: 'Loading action history'),
              error: (_, _) => TogetherEmptyState(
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
                  return TogetherEmptyState(
                    icon: Icons.auto_awesome_outlined,
                    title: 'No actions recorded yet',
                    description: 'Actions you choose to log will appear in this history.',
                    action: TogetherButton(
                      label: 'Log an action',
                      leading: Icons.add,
                      onPressed: onCapture,
                    ),
                  );
                }
                return Column(
                  children: [
                    for (final action in actions)
                      Padding(
                        padding: const EdgeInsets.only(
                          bottom: TogetherSpacing.x12,
                        ),
                        child: _ActionHistoryCard(
                          action: action,
                          onTap: () => _showDetails(context, action),
                        ),
                      ),
                    TogetherButton(
                      label: 'Log another action',
                      leading: Icons.add,
                      onPressed: onCapture,
                      fullWidth: true,
                    ),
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

enum _ActionDetailResult { deleted }

class _ActionHistoryCard extends ConsumerWidget {
  const _ActionHistoryCard({required this.action, required this.onTap});

  final RecordedAction action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = Localizations.localeOf(context).toString();
    final date = DateFormat.yMMMMd(locale).format(
      DateTime(
        action.originalLocalDate.year,
        action.originalLocalDate.month,
        action.originalLocalDate.day,
      ),
    );
    return TogetherCard(
      child: Semantics(
        button: true,
        label: '${action.snapshot.activityName}, $date',
        child: ListTile(
          key: ValueKey('recorded-action-${action.id.value}'),
          contentPadding: EdgeInsets.zero,
          title: Text(action.snapshot.activityName),
          subtitle: Text(
            action.actionNotes?.isNotEmpty == true
                ? '$date · ${action.actionNotes}'
                : date,
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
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
            Text(
              DateFormat.yMMMMd(locale).format(
                DateTime(
                  action.originalLocalDate.year,
                  action.originalLocalDate.month,
                  action.originalLocalDate.day,
                ),
              ),
            ),
            localFields.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: TogetherLoadingState(label: 'Resolving original time'),
              ),
              error: (_, _) =>
                  Text('Time unavailable · ${action.timeZoneId.value}'),
              data: (fields) => Text(
                '${_timeLabel(context, fields.time)} · ${action.timeZoneId.value}',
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
            Text(
              'Correction history',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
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
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var index = 0; index < versions.length; index++)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text(
                          '${index + 1}. ${versions[index].snapshot.activityName}'
                          '${versions[index].actionNotes?.isNotEmpty == true ? ' · ${versions[index].actionNotes}' : ''}'
                          '${index == versions.length - 1 ? ' · Current' : ''}',
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            TogetherButton(
              key: const ValueKey('correct-action'),
              label: 'Correct action',
              leading: Icons.edit_outlined,
              onPressed: () {
                Navigator.of(context).pop();
                widget.onCorrect();
              },
              fullWidth: true,
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              key: const ValueKey('delete-action-chain'),
              onPressed: _confirmDelete,
              icon: const Icon(Icons.delete_outline),
              label: const Text('Delete action history'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showTogetherDialog<bool>(
      context,
      builder: (context) => AlertDialog(
        title: const Text('Delete action history?'),
        content: const Text(
          'This removes this action and every correction in its history.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const ValueKey('confirm-delete-action-chain'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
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

DateTime _asLocal(DateTime value) => value.isUtc ? value.toLocal() : value;

String _timeLabel(BuildContext context, LocalTime time) =>
    MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay(hour: time.hour, minute: time.minute));
