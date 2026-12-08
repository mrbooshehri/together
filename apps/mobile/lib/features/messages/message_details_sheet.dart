import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/application_state.dart';
import '../../app/shell_widgets.dart';
import '../../design_system/design_system.dart';
import '../../domain/personal_message.dart';
import '../../domain/repository_contracts.dart';
import '../../domain/value_types.dart';
import 'message_sharing.dart';
import 'message_treasury_providers.dart';

enum MessageDetailsAction { edit, deleted }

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
              'Created ${_formatDate(_message.createdAt.toDateTime())} · Modified ${_formatDate(_message.modifiedAt.toDateTime())}',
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

  String _formatDate(DateTime date) => '${date.month}/${date.day}/${date.year}';

  Future<void> _copy() async {
    await copyMessageBody(_message.body);
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Message copied')));
    }
  }

  Future<void> _share() => shareMessageBody(_message.body);

  Future<void> _edit() async {
    if (mounted) Navigator.pop(context, MessageDetailsAction.edit);
  }

  Future<void> _markSent() async {
    final confirmed = await showTogetherDialog<bool>(
      context,
      builder: (context) => AlertDialog(
        title: const Text('Mark as sent?'),
        content: const Text(
          'This records your confirmation only. It does not verify delivery.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Mark as sent'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _mutate((commands, now) => commands.markSent(_message.id, now));
  }

  Future<void> _undoSent() =>
      _mutate((commands, now) => commands.undoSent(_message.id, now));
  Future<void> _archive() =>
      _mutate((commands, now) => commands.archive(_message.id, now));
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
          'This removes the message and its private note from this session.',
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
          .delete(_message.id);
      if (mounted) Navigator.pop(context, MessageDetailsAction.deleted);
    } on RepositoryFailure catch (_) {
      if (mounted) {
        setState(() => _error = 'This message could not be deleted.');
      }
    }
  }
}
