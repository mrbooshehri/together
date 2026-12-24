import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/application_state.dart';
import '../../app/calendar_date_system_scope.dart';
import '../../app/shell_widgets.dart';
import '../../design_system/design_system.dart';
import '../../domain/personal_message.dart';
import '../../domain/repository_contracts.dart';
import '../../domain/value_types.dart';
import '../insights/recorded_action_time_zone.dart';
import '../../domain/message_reminder.dart';
import '../../domain/planning_models.dart';
import '../scheduling/scheduling_data_providers.dart';
import 'message_sharing.dart';
import 'message_treasury_providers.dart';

enum MessageDetailsAction { edit, deleted, reminderEditor }

final class MessageDetailsResult {
  const MessageDetailsResult(this.action, {this.reminder});
  final MessageDetailsAction action;
  final MessageReminder? reminder;
}

class MessageDetailsSheet extends ConsumerStatefulWidget {
  const MessageDetailsSheet({
    super.key,
    required this.application,
    required this.message,
  });
  final ApplicationSessions application;
  final PersonalMessage message;

  @override
  ConsumerState<MessageDetailsSheet> createState() =>
      _MessageDetailsSheetState();
}

class _MessageDetailsSheetState extends ConsumerState<MessageDetailsSheet> {
  late PersonalMessage _message = widget.message;
  bool _privateOpen = false;
  bool _busy = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reminders = ref.watch(
      messageRemindersProvider((widget.application, _message.id)),
    );
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Message', style: theme.textTheme.headlineSmall),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: _busy ? null : () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(label: Text(_message.category.name)),
                Chip(label: Text(_message.status.label)),
                if (_message.sentAt != null)
                  const Chip(label: Text('Marked sent')),
              ],
            ),
            const SizedBox(height: 12),
            if (_message.title != null)
              Text(_message.title!, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              'Created ${context.formatCalendarDate(_message.createdAt.toDateTime())} · Modified ${context.formatCalendarDate(_message.modifiedAt.toDateTime())}',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: TogetherColors.cream.withValues(alpha: .55),
                borderRadius: BorderRadius.circular(TogetherRadius.medium),
              ),
              child: SelectableText(
                _message.body,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: TogetherColors.ink,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _copy,
                    icon: const Icon(Icons.copy_outlined),
                    label: const Text('Copy'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _share,
                    icon: const Icon(Icons.share_outlined),
                    label: const Text('Share'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _remindersSection(context, reminders),
            if (_message.privateNote != null)
              ExpansionTile(
                initiallyExpanded: _privateOpen,
                onExpansionChanged: (value) =>
                    setState(() => _privateOpen = value),
                title: const Text('Private note'),
                children: [
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(_message.privateNote!),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            if (_message.occasionId != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Related occasion is linked.',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _busy ? null : _edit,
              child: const Text('Edit message'),
            ),
            OutlinedButton(
              onPressed: _busy
                  ? null
                  : (_message.sentAt == null ? _markSent : _undoSent),
              child: Text(
                _message.sentAt == null ? 'Mark as sent' : 'Undo sent status',
              ),
            ),
            OutlinedButton(
              onPressed: _busy
                  ? null
                  : (_message.status == MessageStatus.archived
                        ? _restore
                        : _archive),
              child: Text(
                _message.status == MessageStatus.archived
                    ? 'Restore'
                    : 'Archive',
              ),
            ),
            TextButton(
              onPressed: _busy ? null : _delete,
              child: Text(
                'Delete',
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _remindersSection(
    BuildContext context,
    AsyncValue<List<MessageReminder>> reminders,
  ) {
    final theme = Theme.of(context);
    final occasions = ref.watch(planningOccasionsProvider(widget.application));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Reminders', style: theme.textTheme.titleLarge),
            ),
            reminders.maybeWhen(
              data: (items) => Text(
                '${items.where((item) => item.status == MessageReminderStatus.active).length} active',
                style: theme.textTheme.bodySmall,
              ),
              orElse: () => const SizedBox.shrink(),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          _message.status == MessageStatus.draft
              ? 'A moment to write'
              : 'A moment to share',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 8),
        TogetherAddButton(
          key: const ValueKey('message-reminder-add'),
          label: 'Add reminder',
          onPressed: _busy ? null : () => _editReminder(),
        ),
        const SizedBox(height: 8),
        reminders.when(
          loading: () => const LinearProgressIndicator(),
          error: (_, _) => const Text('Reminders could not be loaded.'),
          data: (items) => items.isEmpty
              ? const Text('No reminders for this message yet.')
              : occasions.when(
                  loading: () => const LinearProgressIndicator(),
                  error: (_, _) =>
                      const Text('Reminder dates are unavailable.'),
                  data: (occasionItems) => Column(
                    children: [
                      for (final reminder in items)
                        _reminderCard(context, reminder, occasionItems),
                    ],
                  ),
                ),
        ),
      ],
    );
  }

  Widget _reminderCard(
    BuildContext context,
    MessageReminder reminder,
    List<Occasion> occasions,
  ) {
    final active = reminder.status == MessageReminderStatus.active;
    return Card(
      key: ValueKey('message-reminder-${reminder.id.value}'),
      color: active
          ? Color.alphaBlend(
              TogetherColors.blue.withValues(alpha: .18),
              Theme.of(context).colorScheme.surface,
            )
          : Theme.of(context).colorScheme.surface,
      child: ExpansionTile(
        title: Text(_reminderSummary(reminder, occasions)),
        subtitle: Text(
          '${_message.status == MessageStatus.draft ? 'A moment to write' : 'A moment to share'} · ${_reminderStatus(reminder.status)}',
        ),
        children: [
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 4,
            children: [
              TextButton(
                onPressed: _busy
                    ? null
                    : () => _editReminder(existing: reminder),
                child: const Text('Edit'),
              ),
              if (reminder.status == MessageReminderStatus.active)
                TextButton(
                  onPressed: _busy
                      ? null
                      : () => _mutateReminder(reminder.pause(_now())),
                  child: const Text('Pause'),
                ),
              if (reminder.status == MessageReminderStatus.paused ||
                  reminder.status == MessageReminderStatus.suspended)
                TextButton(
                  onPressed: _busy ? null : () => _resumeReminder(reminder),
                  child: const Text('Resume'),
                ),
              if (reminder.isPending)
                TextButton(
                  onPressed: _busy ? null : () => _cancelReminder(reminder),
                  child: const Text('Cancel'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  String _reminderSummary(MessageReminder reminder, List<Occasion> occasions) {
    final occasion = reminder.occasionId == null
        ? null
        : occasions.where((item) => item.id == reminder.occasionId).firstOrNull;
    if (reminder.scheduleKind == MessageReminderScheduleKind.occasionRelative &&
        occasion == null) {
      return 'Occasion unavailable · ${reminder.time}';
    }
    final date =
        reminder.date ?? _subtract(occasion!.date, reminder.offset!.daysBefore);
    final time = reminder.resolvedTime;
    return '${context.formatCalendarDate(DateTime(date.year, date.month, date.day))} · ${time.toString()}';
  }

  LocalDate _subtract(LocalDate date, int days) {
    final result = DateTime.utc(date.year, date.month, date.day - days);
    return LocalDate(result.year, result.month, result.day);
  }

  String _reminderStatus(MessageReminderStatus status) => switch (status) {
    MessageReminderStatus.active => 'Configured · delivery not scheduled',
    MessageReminderStatus.paused => 'Paused',
    MessageReminderStatus.suspended => 'Suspended · occasion unavailable',
    MessageReminderStatus.cancelled => 'Cancelled',
    MessageReminderStatus.completed => 'Completed by your choice',
  };

  UtcInstant _now() => UtcInstant.fromDateTime(ref.read(appClockProvider)());

  void _editReminder({MessageReminder? existing}) {
    Navigator.pop(
      context,
      MessageDetailsResult(
        MessageDetailsAction.reminderEditor,
        reminder: existing,
      ),
    );
  }

  Future<void> _mutateReminder(MessageReminder reminder) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    TimeZoneId? timezone;
    if (reminder.status == MessageReminderStatus.active) {
      try {
        timezone = await ref.read(localTimeZoneIdProvider.future);
      } on Object {
        if (mounted) {
          setState(() {
            _busy = false;
            _error = 'The device time zone is unavailable.';
          });
        }
        return;
      }
    }
    try {
      await ref
          .read(schedulingCommandsProvider(widget.application))
          .updateMessageReminder(
            reminder,
            now: _now(),
            currentTimeZone: timezone ?? reminder.timeZoneId,
          );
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
      if (mounted) setState(() => _busy = false);
    } on RepositoryFailure {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = 'That reminder could not be updated.';
        });
      }
    }
  }

  Future<void> _resumeReminder(MessageReminder reminder) async {
    try {
      final occasions = await ref.read(
        planningOccasionsProvider(widget.application).future,
      );
      if (!mounted) return;
      final occasion = reminder.occasionId == null
          ? null
          : occasions
                .where((item) => item.id == reminder.occasionId)
                .firstOrNull;
      final date = reminder.resolveDate(occasion?.date);
      final scheduled = DateTime(
        date.year,
        date.month,
        date.day,
        reminder.time.hour,
        reminder.time.minute,
      );
      if (scheduled.isBefore(ref.read(appClockProvider)())) {
        setState(
          () => _error = 'Choose a future date before resuming this reminder.',
        );
        return;
      }
      await _mutateReminder(reminder.resume(_now()));
    } on StateError {
      if (mounted) {
        setState(
          () => _error = 'Choose an available occasion before resuming.',
        );
      }
    } on Object {
      if (mounted) {
        setState(() => _error = 'This reminder could not be resumed.');
      }
    }
  }

  Future<void> _cancelReminder(MessageReminder reminder) async {
    final confirmed = await showTogetherDialog<bool>(
      context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel this reminder?'),
        content: const Text('The message will stay in your collection.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep reminder'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cancel reminder'),
          ),
        ],
      ),
    );
    if (mounted && confirmed == true) {
      await _mutateReminder(reminder.cancel(_now()));
    }
  }

  Future<void> _copy() async {
    await copyMessageBody(_message.body);
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Message copied')));
    }
  }

  Future<void> _share() => shareMessageBody(_message.body);

  Future<void> _edit() async {
    if (mounted) {
      Navigator.pop(
        context,
        const MessageDetailsResult(MessageDetailsAction.edit),
      );
    }
  }

  Future<void> _markSent() async {
    final choice = await showTogetherDialog<bool>(
      context,
      builder: (context) => AlertDialog(
        title: const Text('Mark as sent?'),
        content: const Text(
          'This records your confirmation only. It does not verify delivery. What should happen to pending reminders?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Leave reminders'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Complete reminders'),
          ),
        ],
      ),
    );
    if (choice == null) return;
    await _mutate(
      (commands, now) =>
          commands.markSent(_message.id, now, completePendingReminders: choice),
    );
  }

  Future<void> _undoSent() =>
      _mutate((commands, now) => commands.undoSent(_message.id, now));
  Future<void> _archive() async {
    final pending = widget.application.scheduling.messageRemindersForMessage(
      _message.id,
    );
    final choice = await showTogetherDialog<String>(
      context,
      builder: (context) => AlertDialog(
        title: const Text('Archive this message?'),
        content: Text(
          pending.isEmpty
              ? 'The message will remain available in Archived.'
              : 'This message has ${pending.length} pending reminder${pending.length == 1 ? '' : 's'}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, null),
            child: const Text('Cancel'),
          ),
          if (pending.isNotEmpty)
            TextButton(
              onPressed: () => Navigator.pop(context, 'keep'),
              child: const Text('Keep reminders'),
            ),
          if (pending.isNotEmpty)
            TextButton(
              onPressed: () => Navigator.pop(context, 'cancel'),
              child: const Text('Cancel reminders'),
            ),
          if (pending.isEmpty)
            TextButton(
              onPressed: () => Navigator.pop(context, 'keep'),
              child: const Text('Archive'),
            ),
        ],
      ),
    );
    if (choice == null) return;
    await _mutate(
      (commands, now) => commands.archive(
        _message.id,
        now,
        cancelPendingReminders: choice == 'cancel',
      ),
    );
  }

  Future<void> _restore() =>
      _mutate((commands, now) => commands.restore(_message.id, now));

  Future<void> _mutate(
    Future<void> Function(MessageTreasuryCommands, UtcInstant) action,
  ) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final now = UtcInstant.fromDateTime(ref.read(appClockProvider)());
      await action(
        ref.read(messageTreasuryCommandsProvider(widget.application)),
        now,
      );
      final updated = widget.application.messages.findById(_message.id);
      if (updated != null && mounted) {
        setState(() {
          _message = updated;
          _busy = false;
        });
      }
    } on RepositoryFailure catch (failure) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = failure.code == RepositoryFailureCode.notFound
              ? 'This message is no longer available.'
              : 'That change could not be saved.';
        });
      }
    }
  }

  Future<void> _delete() async {
    final confirmed = await showTogetherDialog<bool>(
      context,
      builder: (context) => AlertDialog(
        title: const Text('Delete message?'),
        content: const Text(
          'This removes the message, its private note, and cancels its pending reminders in this session.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref
          .read(messageTreasuryCommandsProvider(widget.application))
          .delete(_message.id, _now());
      if (mounted) {
        Navigator.pop(
          context,
          const MessageDetailsResult(MessageDetailsAction.deleted),
        );
      }
    } on RepositoryFailure catch (_) {
      if (mounted) {
        setState(() => _error = 'This message could not be deleted.');
      }
    }
  }
}
