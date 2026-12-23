import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/application_state.dart';
import '../../app/shell_widgets.dart';
import '../../design_system/design_system.dart';
import '../../domain/personal_message.dart';
import '../../domain/value_types.dart';
import 'message_treasury_editor_sheet.dart';
import 'message_details_sheet.dart';
import 'message_reminder_editor_sheet.dart';
import 'message_treasury_providers.dart';

class MessageTreasuryPage extends ConsumerStatefulWidget {
  const MessageTreasuryPage({
    super.key,
    required this.application,
    required this.onBack,
    required this.onProfile,
    required this.bottomPadding,
    this.initialMessageId,
  });

  final ApplicationSessions application;
  final VoidCallback onBack;
  final VoidCallback onProfile;
  final double bottomPadding;
  final UuidV4? initialMessageId;

  @override
  ConsumerState<MessageTreasuryPage> createState() =>
      _MessageTreasuryPageState();
}

class _MessageTreasuryPageState extends ConsumerState<MessageTreasuryPage> {
  final _search = TextEditingController();
  MessageCategory? _category;
  MessageStatus? _status;
  bool _modalOpen = false;
  bool _initialMessageOpened = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(messagesProvider(widget.application));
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
            TogetherSecondaryPageHeader(
              onBack: widget.onBack,
              onProfile: widget.onProfile,
            ),
            const SizedBox(height: TogetherSpacing.x24),
            Text(
              'Message Treasury',
              style: Theme.of(context).textTheme.displayLarge,
            ),
            const SizedBox(height: TogetherSpacing.x8),
            Text(
              'Your words, kept close.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: TogetherSpacing.x24),
            TextField(
              key: const ValueKey('message-search'),
              controller: _search,
              onChanged: (_) => setState(() {}),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search your messages',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        onPressed: () => setState(_search.clear),
                        icon: const Icon(Icons.close_rounded),
                      ),
                filled: true,
              ),
            ),
            const SizedBox(height: TogetherSpacing.x24),
            messages.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: TogetherSpacing.x48),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, _) => _loadError(context),
              data: (items) {
                final requested = widget.initialMessageId;
                if (!_initialMessageOpened && requested != null) {
                  final message = items
                      .where((item) => item.id == requested)
                      .firstOrNull;
                  if (message != null) {
                    _initialMessageOpened = true;
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) unawaited(_openDetails(message));
                    });
                  }
                }
                return _collection(context, items);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _loadError(BuildContext context) => TogetherCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Messages could not be loaded',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: TogetherSpacing.x8),
        const Text('Try again in a moment.'),
        const SizedBox(height: TogetherSpacing.x16),
        TogetherButton(
          label: 'Try again',
          variant: TogetherButtonVariant.outlined,
          onPressed: () => ref.invalidate(messagesProvider(widget.application)),
        ),
      ],
    ),
  );

  Widget _collection(BuildContext context, List<PersonalMessage> items) {
    final theme = Theme.of(context);
    final categories =
        ref.watch(messageCategoriesProvider(widget.application)).value ??
        _messageCategories(widget.application.messages.categories, items);
    final filtered = items.where((message) {
      final query = _search.text.trim().toLowerCase();
      final matchesQuery =
          query.isEmpty ||
          (message.title?.toLowerCase().contains(query) ?? false) ||
          message.body.toLowerCase().contains(query);
      return matchesQuery &&
          (_category == null || message.category == _category) &&
          (_status == null || message.status == _status);
    }).toList()..sort((a, b) => b.modifiedAt.compareTo(a.modifiedAt));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Your messages',
                style: theme.textTheme.headlineSmall,
              ),
            ),
            TogetherAddButton(
              key: const ValueKey('message-add'),
              label: 'Write a message',
              onPressed: () => unawaited(_openEditor()),
            ),
          ],
        ),
        const SizedBox(height: TogetherSpacing.x12),
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              TogetherFilterPill(
                key: const ValueKey('message-category-all'),
                label: 'All',
                selected: _category == null,
                onPressed: () => setState(() => _category = null),
              ),
              for (final category in categories) ...[
                const SizedBox(width: TogetherSpacing.x8),
                TogetherFilterPill(
                  key: ValueKey('message-category-${category.id}'),
                  label: category.name,
                  selected: category == _category,
                  onPressed: () => setState(() => _category = category),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: TogetherSpacing.x8),
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _statusPill('All', null),
              for (final status in MessageStatus.values) ...[
                const SizedBox(width: TogetherSpacing.x8),
                _statusPill(status.label, status),
              ],
            ],
          ),
        ),
        const SizedBox(height: TogetherSpacing.x16),
        if (items.isEmpty)
          _empty(context)
        else if (filtered.isEmpty)
          _noResults(context)
        else
          for (final message in filtered) ...[
            _messageCard(context, message),
            const SizedBox(height: TogetherSpacing.x12),
          ],
      ],
    );
  }

  Widget _statusPill(String label, MessageStatus? value) => TogetherFilterPill(
    key: ValueKey('message-status-${value?.name ?? 'all'}'),
    label: label,
    selected: _status == value,
    onPressed: () => setState(() => _status = value),
  );

  Widget _empty(BuildContext context) => TogetherCard(
    key: const ValueKey('messages-empty'),
    prominent: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.favorite_border_rounded, size: 32),
        const SizedBox(height: TogetherSpacing.x16),
        Text(
          'No messages yet',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(color: TogetherColors.ink),
        ),
        const SizedBox(height: TogetherSpacing.x8),
        const Text('Keep your own words here for a moment you choose.'),
        const SizedBox(height: TogetherSpacing.x16),
        TogetherButton(
          key: const ValueKey('message-first-add'),
          label: 'Write your first message',
          leading: Icons.add_rounded,
          onPressed: () => unawaited(_openEditor()),
        ),
      ],
    ),
  );

  Widget _noResults(BuildContext context) => TogetherCard(
    key: const ValueKey('messages-no-results'),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'No messages found',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: TogetherSpacing.x8),
        const Text('Try another search or choose a different filter.'),
        const SizedBox(height: TogetherSpacing.x12),
        TogetherButton(
          label: 'Clear filters',
          variant: TogetherButtonVariant.text,
          onPressed: () => setState(() {
            _search.clear();
            _category = null;
            _status = null;
          }),
        ),
      ],
    ),
  );

  Widget _messageCard(
    BuildContext context,
    PersonalMessage message,
  ) => TogetherCard(
    key: ValueKey('message-card-${message.id}'),
    padding: const EdgeInsets.all(TogetherSpacing.x16),
    onTap: () => unawaited(_openDetails(message)),
    semanticLabel:
        '${message.title ?? 'Untitled message'}, ${message.category.name}, ${message.status.label}',
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      message.title ?? 'Untitled message',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  Text(
                    message.status.label,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ],
              ),
              const SizedBox(height: TogetherSpacing.x4),
              Text(
                message.category.name,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: TogetherSpacing.x8),
              if (message.body.trim().isNotEmpty)
                Text(
                  message.body,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              const SizedBox(height: TogetherSpacing.x8),
              Text(
                'Updated ${_formatDate(message.modifiedAt.toDateTime())}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(width: TogetherSpacing.x8),
        const Icon(Icons.chevron_right_rounded),
      ],
    ),
  );

  String _formatDate(DateTime date) => '${date.month}/${date.day}/${date.year}';

  Future<void> _openEditor({PersonalMessage? existing}) async {
    if (_modalOpen) return;
    _modalOpen = true;
    try {
      final saved = await showTogetherModal<bool>(
        context,
        (_) => MessageTreasuryEditorSheet(
          application: widget.application,
          existing: existing,
          initialCategory: _category,
        ),
        isDismissible: false,
        enableDrag: false,
      );
      if (mounted && saved == true) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(
            content: Text(existing == null ? 'Message saved' : 'Changes saved'),
          ),
        );
      }
    } finally {
      _modalOpen = false;
    }
  }

  Future<void> _openDetails(PersonalMessage message) async {
    if (_modalOpen) return;
    _modalOpen = true;
    try {
      final result = await _showDetails(message);
      if (!mounted || result == null) return;
      if (result.action == MessageDetailsAction.reminderEditor) {
        final current = widget.application.messages.findById(message.id);
        if (current == null) return;
        await showTogetherModal<bool>(
          context,
          (_) => MessageReminderEditorSheet(
            application: widget.application,
            message: current,
            existing: result.reminder,
          ),
          isDismissible: false,
          enableDrag: false,
        );
        if (!mounted) return;
        final refreshed = widget.application.messages.findById(message.id);
        if (refreshed != null) await _showDetails(refreshed);
      } else if (result.action == MessageDetailsAction.edit) {
        // The details sheet has returned, so release its modal guard before
        // opening the editor, which uses the same guard.
        _modalOpen = false;
        await _openEditor(
          existing: widget.application.messages.findById(message.id) ?? message,
        );
      }
    } finally {
      _modalOpen = false;
    }
  }

  Future<MessageDetailsResult?> _showDetails(PersonalMessage message) =>
      showTogetherModal<MessageDetailsResult>(
        context,
        (_) => MessageDetailsSheet(
          application: widget.application,
          message: message,
        ),
      );
}

List<MessageCategory> _messageCategories(
  Iterable<MessageCategory> existing,
  Iterable<PersonalMessage> messages,
) {
  final byId = <String, MessageCategory>{
    for (final category in existing) category.id: category,
  };
  for (final message in messages) {
    byId.putIfAbsent(message.category.id, () => message.category);
  }
  return List.unmodifiable(byId.values);
}
