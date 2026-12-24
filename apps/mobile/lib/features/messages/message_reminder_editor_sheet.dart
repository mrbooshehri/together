import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/application_state.dart';
import '../../app/calendar_date_system_scope.dart';
import '../../app/shell_widgets.dart';
import '../../design_system/design_system.dart';
import '../../domain/message_reminder.dart';
import '../../domain/personal_message.dart';
import '../../domain/planning_models.dart';
import '../../domain/repository_contracts.dart';
import '../../domain/value_types.dart';
import '../insights/recorded_action_time_zone.dart';
import '../scheduling/scheduling_data_providers.dart';

class MessageReminderEditorSheet extends ConsumerStatefulWidget {
  const MessageReminderEditorSheet({
    super.key,
    required this.application,
    required this.message,
    this.existing,
  });

  final ApplicationSessions application;
  final PersonalMessage message;
  final MessageReminder? existing;

  @override
  ConsumerState<MessageReminderEditorSheet> createState() =>
      _MessageReminderEditorSheetState();
}

class _MessageReminderEditorSheetState
    extends ConsumerState<MessageReminderEditorSheet> {
  late MessageReminderScheduleKind _kind;
  late LocalDate _date;
  late LocalTime _time;
  UuidV4? _occasionId;
  late MessageReminderOffset _offset;
  bool _dirty = false;
  bool _saving = false;
  bool _allowPop = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    final now = ref.read(appClockProvider)();
    _kind = existing?.scheduleKind ?? MessageReminderScheduleKind.specificDate;
    _date = existing?.date ?? LocalDate(now.year, now.month, now.day);
    _time = existing?.time ?? LocalTime(now.hour, now.minute);
    _occasionId = existing?.occasionId;
    _offset = existing?.offset ?? MessageReminderOffset.onTheDay;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final insets = MediaQuery.viewInsetsOf(context).bottom;
    final timezone = ref.watch(localTimeZoneIdProvider);
    final occasions = ref.watch(planningOccasionsProvider(widget.application));
    final zoneLabel = timezone.when(
      data: (value) => value.value,
      loading: () => 'Loading device time zone…',
      error: (_, _) => 'Time zone unavailable',
    );
    return PopScope(
      canPop: _allowPop,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) unawaited(_requestClose());
      },
      child: AnimatedPadding(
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
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: SingleChildScrollView(
                      key: const ValueKey('message-reminder-editor-scroll'),
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            widget.existing == null
                                ? 'Add reminder'
                                : 'Edit reminder',
                            style: theme.textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.message.status == MessageStatus.draft
                                ? 'A moment to write'
                                : 'A moment to share',
                            style: theme.textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 20),
                          _label(context, 'Schedule method'),
                          const SizedBox(height: 8),
                          SegmentedButton<MessageReminderScheduleKind>(
                            segments: const [
                              ButtonSegment(
                                value: MessageReminderScheduleKind.specificDate,
                                label: Text('Specific date'),
                              ),
                              ButtonSegment(
                                value: MessageReminderScheduleKind
                                    .occasionRelative,
                                label: Text('Before an occasion'),
                              ),
                            ],
                            selected: {_kind},
                            onSelectionChanged: (values) => setState(() {
                              _kind = values.first;
                              _dirty = true;
                            }),
                          ),
                          const SizedBox(height: 16),
                          if (_kind == MessageReminderScheduleKind.specificDate)
                            _dateButton(
                              context,
                              'Date',
                              _date,
                              (value) => setState(() {
                                _date = value;
                                _dirty = true;
                              }),
                            )
                          else ...[
                            _label(context, 'Occasion'),
                            const SizedBox(height: 6),
                            occasions.when(
                              loading: () => const LinearProgressIndicator(),
                              error: (_, _) =>
                                  const Text('Occasions could not be loaded.'),
                              data: (items) => DropdownButtonFormField<UuidV4?>(
                                initialValue:
                                    items.any((item) => item.id == _occasionId)
                                    ? _occasionId
                                    : null,
                                isExpanded: true,
                                decoration: const InputDecoration(
                                  filled: true,
                                  hintText: 'Choose an occasion',
                                ),
                                items: [
                                  for (final item in items)
                                    DropdownMenuItem(
                                      value: item.id,
                                      child: Text(
                                        item.title,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                ],
                                onChanged: (value) => setState(() {
                                  _occasionId = value;
                                  _dirty = true;
                                }),
                              ),
                            ),
                            const SizedBox(height: 12),
                            _label(context, 'When'),
                            const SizedBox(height: 6),
                            DropdownButtonFormField<MessageReminderOffset>(
                              initialValue: _offset,
                              decoration: const InputDecoration(filled: true),
                              items: [
                                for (final value
                                    in MessageReminderOffset.values)
                                  DropdownMenuItem(
                                    value: value,
                                    child: Text(value.label),
                                  ),
                              ],
                              onChanged: (value) => setState(() {
                                if (value != null) _offset = value;
                                _dirty = true;
                              }),
                            ),
                            const SizedBox(height: 12),
                            _resolvedOccasionSummary(occasions),
                          ],
                          const SizedBox(height: 16),
                          _label(context, 'Local time · $zoneLabel'),
                          const SizedBox(height: 6),
                          OutlinedButton.icon(
                            key: const ValueKey('message-reminder-time'),
                            onPressed: () => _pickTime(context),
                            icon: const Icon(Icons.schedule_rounded),
                            label: Text(_time.toString()),
                          ),
                          const SizedBox(height: 16),
                          _scheduleSummary(occasions),
                          const SizedBox(height: 12),
                          Text(
                            'This reminder is stored on this device. Together will not send your message.',
                            style: theme.textTheme.bodySmall,
                          ),
                          if (_error != null) ...[
                            const SizedBox(height: 12),
                            Semantics(
                              liveRegion: true,
                              child: Text(
                                _error!,
                                style: TextStyle(
                                  color: theme.colorScheme.error,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  _footer(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(BuildContext context, String text) =>
      Text(text, style: Theme.of(context).textTheme.labelLarge);

  Widget _dateButton(
    BuildContext context,
    String label,
    LocalDate value,
    ValueChanged<LocalDate> onSelected,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _label(context, label),
      const SizedBox(height: 6),
      OutlinedButton.icon(
        key: const ValueKey('message-reminder-date'),
        onPressed: () async {
          final picked = await showTogetherDatePicker(
            context: context,
            initialDate: DateTime(value.year, value.month, value.day),
            firstDate: DateTime(2000),
            lastDate: DateTime(2100),
          );
          if (picked != null) {
            onSelected(LocalDate(picked.year, picked.month, picked.day));
          }
        },
        icon: const Icon(Icons.calendar_today_rounded),
        label: Text(
          context.formatCalendarDate(
            DateTime(value.year, value.month, value.day),
          ),
        ),
      ),
    ],
  );

  Future<void> _pickTime(BuildContext context) async {
    final value = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _time.hour, minute: _time.minute),
    );
    if (value != null && mounted) {
      setState(() {
        _time = LocalTime(value.hour, value.minute);
        _dirty = true;
      });
    }
  }

  Widget _resolvedOccasionSummary(
    AsyncValue<List<Occasion>> values,
  ) => values.maybeWhen(
    data: (items) {
      final occasion = items
          .where((item) => item.id == _occasionId)
          .firstOrNull;
      if (occasion == null) {
        return const Text(
          'Choose an available occasion to see its reminder date.',
        );
      }
      final date = MessageReminderOffset.values.contains(_offset)
          ? _subtract(occasion.date, _offset.daysBefore)
          : occasion.date;
      return Text(
        'Resolved date: ${context.formatCalendarDate(DateTime(date.year, date.month, date.day))}',
      );
    },
    orElse: () => const SizedBox.shrink(),
  );

  Widget _scheduleSummary(AsyncValue<List<Occasion>> occasions) {
    final date = _resolvedDate(occasions.asData?.value);
    if (date == null) {
      return const Text('Choose a date and time to see the schedule summary.');
    }
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(TogetherRadius.medium),
      ),
      child: Text(
        'Reminder configured for ${context.formatCalendarDate(DateTime(date.year, date.month, date.day))} at $_time.',
      ),
    );
  }

  LocalDate? _resolvedDate(List<Occasion>? occasions) {
    if (_kind == MessageReminderScheduleKind.specificDate) return _date;
    final occasion = occasions
        ?.where((item) => item.id == _occasionId)
        .firstOrNull;
    return occasion == null
        ? null
        : _subtract(occasion.date, _offset.daysBefore);
  }

  LocalDate _subtract(LocalDate date, int days) {
    final value = DateTime.utc(date.year, date.month, date.day - days);
    return LocalDate(value.year, value.month, value.day);
  }

  Widget _footer() => Padding(
    padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
    child: TogetherEditorActionFooter(
      secondaryKey: const ValueKey('message-reminder-cancel'),
      secondaryLabel: 'Cancel',
      onSecondary: _requestClose,
      primaryKey: const ValueKey('message-reminder-save'),
      primaryLabel: 'Save reminder',
      savingLabel: 'Saving…',
      onPrimary: _save,
      saving: _saving,
    ),
  );

  Future<void> _requestClose() async {
    if (_saving) return;
    if (_dirty) {
      final discard = await showTogetherDialog<bool>(
        context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Text('Discard reminder changes?'),
          content: const Text('Your unsaved schedule will be lost.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Keep editing'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Discard'),
            ),
          ],
        ),
      );
      if (discard != true) return;
    }
    _close(false);
  }

  Future<void> _save() async {
    final timezone = ref.read(localTimeZoneIdProvider).asData?.value;
    if (timezone == null) {
      setState(
        () => _error = 'The device time zone is unavailable. Try again later.',
      );
      return;
    }
    final occasions =
        ref.read(planningOccasionsProvider(widget.application)).asData?.value ??
        const <Occasion>[];
    final existing = widget.existing;
    final resolved = _resolvedDate(occasions);
    if (resolved == null) {
      setState(() => _error = 'Choose an available occasion.');
      return;
    }
    final schedule = DateTime(
      resolved.year,
      resolved.month,
      resolved.day,
      _time.hour,
      _time.minute,
    );
    if ((existing == null || existing.status == MessageReminderStatus.active) &&
        schedule.isBefore(ref.read(appClockProvider)())) {
      setState(() => _error = 'Choose a future date and time.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final now = UtcInstant.fromDateTime(ref.read(appClockProvider)());
    final reminder = _kind == MessageReminderScheduleKind.specificDate
        ? MessageReminder.specificDate(
            id: existing?.id ?? SecureUuidV4Generator().next(),
            messageId: widget.message.id,
            date: _date,
            time: _time,
            timeZoneId: timezone,
            createdAt: existing?.createdAt ?? now,
            modifiedAt: now,
            status: existing?.status ?? MessageReminderStatus.active,
          )
        : MessageReminder.occasionRelative(
            id: existing?.id ?? SecureUuidV4Generator().next(),
            messageId: widget.message.id,
            occasionId: _occasionId!,
            offset: _offset,
            time: _time,
            timeZoneId: timezone,
            createdAt: existing?.createdAt ?? now,
            modifiedAt: now,
            status: existing?.status ?? MessageReminderStatus.active,
          );
    try {
      final commands = ref.read(schedulingCommandsProvider(widget.application));
      if (existing == null) {
        await commands.saveMessageReminder(
          reminder,
          now: now,
          currentTimeZone: timezone,
        );
      } else {
        await commands.updateMessageReminder(
          reminder,
          now: now,
          currentTimeZone: timezone,
        );
      }
      final nowLocal = DateTime.now();
      final reconciliationKey = (
        widget.application,
        LocalDate(nowLocal.year, nowLocal.month, nowLocal.day),
        30,
      );
      ref.invalidate(
        reminderOccurrenceReconciliationProvider(reconciliationKey),
      );
      await ref.read(
        reminderOccurrenceReconciliationProvider(reconciliationKey).future,
      );
      if (mounted) _close(true);
    } on RepositoryFailure catch (failure) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = failure.code == RepositoryFailureCode.unsupportedOperation
              ? 'Message reminders are unavailable while persistent scheduling is enabled.'
              : 'The reminder could not be saved. Your schedule is still here.';
        });
      }
    } on Object {
      if (mounted) {
        setState(() {
          _saving = false;
          _error =
              'The reminder could not be saved. Your schedule is still here.';
        });
      }
    }
  }

  void _close(bool saved) {
    setState(() => _allowPop = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop(saved);
    });
  }
}
