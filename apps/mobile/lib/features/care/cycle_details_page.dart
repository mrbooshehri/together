import 'package:flutter/material.dart';

import '../../app/calendar_date_system_scope.dart';
import '../../app/shell_widgets.dart';
import 'cycle_calendar_history.dart';

import '../../design_system/design_system.dart';
import '../../domain/calendar_date_format.dart';
import '../../domain/value_types.dart';
import 'care_fixtures.dart';
import 'cycle_settings_page.dart';
import 'cycle_data_providers.dart';

/// Secondary cycle page; the caller owns the session and the overview card.
class CycleDetailsPage extends StatefulWidget {
  const CycleDetailsPage({
    super.key,
    required this.session,
    this.clock,
    required this.summary,
    required this.onChange,
    this.commands,
  });
  final CycleSession session;
  final DateTime Function()? clock;
  final Widget Function(VoidCallback onVisibility) summary;
  final VoidCallback onChange;
  final CycleDataCommands? commands;

  @override
  State<CycleDetailsPage> createState() => _CycleDetailsPageState();
}

class _CycleDetailsPageState extends State<CycleDetailsPage> {
  bool history = false;

  Future<void> _recordPeriod({
    CycleRecord? existing,
    bool completing = false,
  }) async {
    if (!widget.session.enabled || !widget.session.consent) return;
    final result = await showTogetherModal<CycleRecord>(
      context,
      (_) => _CycleRecordForm(
        existing: existing,
        clock: widget.clock ?? DateTime.now,
        completing: completing,
        onSave: widget.commands?.saveRecord,
      ),
    );
    if (!mounted || result == null) return;
    try {
      final commands = widget.commands;
      if (commands == null) {
        final error = widget.session.save(
          result,
          (widget.clock ?? DateTime.now)(),
        );
        if (error != null) throw CycleCommandValidationFailure(error);
      }
    } on Object catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is CycleCommandValidationFailure
                ? error.message
                : 'The period record could not be saved.',
          ),
        ),
      );
      return;
    }
    setState(() {});
    widget.onChange();
  }

  Future<void> _recordDetails(CycleRecord record) async {
    final action = await showTogetherModal<String>(
      context,
      (_) => _CycleRecordDetails(record: record, session: widget.session),
    );
    if (!mounted) return;
    if (action == 'edit') {
      await _recordPeriod(existing: record);
    } else if (action == 'delete') {
      final confirmed = await showTogetherDialog<bool>(
        context,
        builder: (context) => AlertDialog(
          title: const Text('Delete period record?'),
          content: Text(
            'Delete the record starting ${context.formatCalendarDate(record.start, locale: Localizations.localeOf(context).toString())}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              child: const Text('Delete'),
            ),
          ],
        ),
      );
      if (confirmed == true) {
        try {
          if (widget.commands == null) {
            widget.session.delete(record.id);
          } else {
            await widget.commands!.deleteRecord(record.id);
          }
        } on Object {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('The period record could not be deleted.'),
            ),
          );
          return;
        }
        setState(() {});
        widget.onChange();
      }
    }
  }

  void _openSettings() {
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        builder: (_) => CycleSettingsPage(
          session: widget.session,
          commands: widget.commands,
          onChange: () {
            if (mounted) setState(() {});
            widget.onChange();
          },
        ),
      ),
    );
  }

  void toggleVisibility() {
    final commands = widget.commands;
    if (commands == null) {
      setState(() => widget.session.hidden = !widget.session.hidden);
      widget.onChange();
      return;
    }
    commands
        .setSettings(privacyConcealed: !widget.session.hidden)
        .then((_) {
          if (!mounted) return;
          setState(() {});
          widget.onChange();
        })
        .catchError((Object _) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Cycle settings could not be saved.')),
          );
        });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ongoingRecord = widget.session.records
        .where((record) => record.end == null)
        .firstOrNull;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(24, 12, 24, 24),
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: 'Back',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back),
                ),
                Expanded(
                  child: Text('together.', style: theme.textTheme.titleLarge),
                ),
                IconButton(
                  tooltip: 'Cycle settings',
                  onPressed: _openSettings,
                  icon: const Icon(Icons.settings_outlined),
                ),
                IconButton(
                  tooltip: widget.session.hidden
                      ? 'Show cycle information'
                      : 'Hide cycle information',
                  onPressed: toggleVisibility,
                  icon: Icon(
                    widget.session.hidden
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text('Cycle details.', style: theme.textTheme.displayLarge),
            const SizedBox(height: 8),
            const Text('A little preparation goes a long way.'),
            const SizedBox(height: 24),
            TogetherSegmentedControl<bool>(
              semanticLabel: 'Cycle details section',
              selected: history,
              segments: const [
                TogetherSegmentOption(value: false, label: 'Overview'),
                TogetherSegmentOption(value: true, label: 'History'),
              ],
              onSelected: (value) => setState(() => history = value),
            ),
            const SizedBox(height: 24),
            if (widget.session.hidden ||
                !widget.session.enabled ||
                !widget.session.consent)
              widget.summary(toggleVisibility)
            else if (!history) ...[
              widget.summary(toggleVisibility),
              const SizedBox(height: 24),
              CycleCalendar(session: widget.session, clock: widget.clock),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => ongoingRecord == null
                      ? _recordPeriod()
                      : _recordPeriod(
                          existing: ongoingRecord,
                          completing: true,
                        ),
                  icon: Icon(ongoingRecord == null ? Icons.add : Icons.check),
                  label: Text(
                    ongoingRecord == null
                        ? 'Record period'
                        : 'Record period end',
                  ),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    shape: const StadiumBorder(),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              CycleInformation(
                session: widget.session,
                onHistory: () => setState(() => history = true),
              ),
            ] else
              CycleHistory(
                session: widget.session,
                onEdit: (record) => _recordPeriod(existing: record),
                onOpen: _recordDetails,
              ),
            const SizedBox(height: 24),
            Text(
              'For personal care planning only. Not intended for medical or fertility decisions.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.extension<TogetherPalette>()!.secondaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CycleRecordForm extends StatefulWidget {
  const _CycleRecordForm({
    required this.clock,
    this.onSave,
    this.existing,
    this.completing = false,
  });
  final DateTime Function() clock;
  final Future<void> Function(CycleRecord record)? onSave;
  final CycleRecord? existing;
  final bool completing;
  @override
  State<_CycleRecordForm> createState() => _CycleRecordFormState();
}

class _CycleRecordFormState extends State<_CycleRecordForm> {
  late final String _id =
      widget.existing?.id ?? SecureUuidV4Generator().next().value;
  late DateTime _start = widget.existing?.start ?? widget.clock();
  late DateTime? _end = widget.existing?.end;
  late bool _ongoing = widget.completing ? false : _end == null;
  late final TextEditingController _notes = TextEditingController(
    text: widget.existing?.notes ?? '',
  );
  Future<DateTime?> _pick(
    DateTime value, {
    required String purposeLabel,
    DateTime? firstDate,
  }) => showTogetherDatePicker(
    context: context,
    initialDate: value,
    currentDate: widget.clock(),
    firstDate: firstDate ?? DateTime(1900),
    lastDate: widget.clock(),
    purposeLabel: purposeLabel,
  );
  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = widget.clock();
    final theme = Theme.of(context);
    final input = theme.brightness == Brightness.dark
        ? TogetherColors.darkCanvas
        : TogetherColors.canvas;
    Widget dateField(
      String label,
      DateTime? value,
      VoidCallback onTap, {
      String emptyLabel = '',
    }) => TogetherDateField(
      label: label,
      value: value == null
          ? null
          : context.formatCalendarDate(
              value,
              style: CalendarDateFormatStyle.long,
              locale: Localizations.localeOf(context).toString(),
            ),
      placeholder: emptyLabel,
      onPressed: onTap,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final inset = MediaQuery.viewInsetsOf(context).bottom;
        return AnimatedPadding(
          duration: const Duration(milliseconds: 150),
          padding: EdgeInsets.only(bottom: inset),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: (constraints.maxHeight - inset).clamp(
                0,
                double.infinity,
              ),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.existing == null
                                ? 'Record a period.'
                                : widget.completing
                                ? 'Record period end.'
                                : 'Edit period record.',
                            style: theme.textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.completing
                                ? 'Choose the date the period ended.'
                                : 'Record dates she has shared with you.',
                          ),
                          const SizedBox(height: 20),
                          if (widget.completing) ...[
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: const Color(0xffe7f0f7),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Recorded start',
                                    style: theme.textTheme.labelMedium
                                        ?.copyWith(
                                          color: const Color(0xff526a7c),
                                        ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    context.formatCalendarDate(
                                      widget.existing!.start,
                                      style: CalendarDateFormatStyle.long,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ] else ...[
                            dateField('Start date', _start, () async {
                              final d = await _pick(
                                _start,
                                purposeLabel: 'Select start date',
                              );
                              if (d != null) setState(() => _start = d);
                            }),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: input,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Still ongoing',
                                          style: theme.textTheme.titleSmall,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Record the end date later.',
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                                color: theme
                                                    .extension<
                                                      TogetherPalette
                                                    >()!
                                                    .secondaryText,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Switch(
                                    value: _ongoing,
                                    activeTrackColor: TogetherColors.sage,
                                    onChanged: (v) => setState(() {
                                      _ongoing = v;
                                      if (v) _end = null;
                                    }),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          if (widget.completing || !_ongoing) ...[
                            const SizedBox(height: 16),
                            dateField('End date', _end, () async {
                              final d = await _pick(
                                _end ?? now,
                                purposeLabel: 'Select end date',
                                firstDate: _start,
                              );
                              if (d != null) setState(() => _end = d);
                            }, emptyLabel: 'Choose an end date'),
                          ],
                          const SizedBox(height: 16),
                          const Text('Notes (optional)'),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _notes,
                            minLines: 3,
                            maxLines: 5,
                            decoration: InputDecoration(
                              hintText: 'Add a note',
                              filled: true,
                              fillColor: input,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Only record information she has shared and agreed to have recorded.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme
                                  .extension<TogetherPalette>()!
                                  .secondaryText,
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ),
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Cancel'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton(
                              onPressed: () async {
                                if ((widget.completing || !_ongoing) &&
                                    _end == null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Choose an end date.'),
                                    ),
                                  );
                                  return;
                                }
                                final result = CycleRecord(
                                  id: _id,
                                  start: widget.completing
                                      ? widget.existing!.start
                                      : _start,
                                  end: widget.completing
                                      ? _end
                                      : _ongoing
                                      ? null
                                      : _end,
                                  notes: _notes.text.trim().isEmpty
                                      ? null
                                      : _notes.text.trim(),
                                  createdAt: widget.existing?.createdAt ?? now,
                                  updatedAt: now,
                                );
                                final onSave = widget.onSave;
                                if (onSave == null) {
                                  Navigator.pop(context, result);
                                  return;
                                }
                                try {
                                  await onSave(result);
                                  if (context.mounted) {
                                    Navigator.pop(context, result);
                                  }
                                } on Object {
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'The period record could not be saved.',
                                      ),
                                    ),
                                  );
                                }
                              },
                              child: const Text('Save record'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CycleRecordDetails extends StatelessWidget {
  const _CycleRecordDetails({required this.record, required this.session});

  final CycleRecord record;
  final CycleSession session;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final ordered = session.calculations.records;
    final index = ordered.indexWhere((item) => item.id == record.id);
    final cycleLength = index > 0
        ? calendarDaysBetween(ordered[index - 1].start, record.start)
        : null;

    Widget metadataRow(IconData icon, String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 20,
            color: theme.extension<TogetherPalette>()!.secondaryText,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.extension<TogetherPalette>()!.secondaryText,
                  ),
                ),
                Text(
                  value,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    final rows = <Widget>[
      metadataRow(
        Icons.event_outlined,
        'Start date',
        context.formatCalendarDate(record.start, locale: locale),
      ),
      metadataRow(
        Icons.event_available_outlined,
        'End date',
        record.end == null
            ? 'Ongoing'
            : context.formatCalendarDate(record.end!, locale: locale),
      ),
      metadataRow(
        Icons.schedule_outlined,
        'Period duration',
        record.durationDays == null
            ? 'Ongoing'
            : '${record.durationDays} ${record.durationDays == 1 ? 'day' : 'days'}',
      ),
      if (cycleLength != null)
        metadataRow(
          Icons.sync_alt_outlined,
          'Cycle length',
          '$cycleLength ${cycleLength == 1 ? 'day' : 'days'}',
        ),
    ];

    return Material(
      color: theme.colorScheme.surface,
      child: SafeArea(
        top: false,
        child: SizedBox(
          width: double.infinity,
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xffbcd3e9),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.calendar_today_outlined,
                                  size: 18,
                                  color: TogetherColors.ink,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Recorded period',
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: TogetherColors.ink,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Close',
                        style: IconButton.styleFrom(
                          backgroundColor:
                              theme.colorScheme.surfaceContainerHighest,
                        ),
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    context.formatCalendarDate(
                      record.start,
                      style: CalendarDateFormatStyle.monthYear,
                      locale: locale,
                    ),
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      children: [
                        for (var i = 0; i < rows.length; i++) ...[
                          if (i > 0) const Divider(height: 1),
                          rows[i],
                        ],
                      ],
                    ),
                  ),
                  if (record.notes?.trim().isNotEmpty == true) ...[
                    const SizedBox(height: 16),
                    Text('Notes', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 6),
                    Text(record.notes!),
                  ],
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    key: const ValueKey('edit-cycle-record'),
                    onPressed: () => Navigator.pop(context, 'edit'),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit record'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                  ),
                  TextButton.icon(
                    key: const ValueKey('delete-cycle-record'),
                    onPressed: () => Navigator.pop(context, 'delete'),
                    style: TextButton.styleFrom(
                      foregroundColor: theme.colorScheme.error,
                      minimumSize: const Size.fromHeight(48),
                    ),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Delete record'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
