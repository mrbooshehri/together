import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/application_state.dart';
import '../../app/shell_widgets.dart';
import '../../design_system/design_system.dart';
import '../../domain/personal_message.dart';
import '../../domain/repository_contracts.dart';
import '../../domain/value_types.dart';
import '../scheduling/scheduling_data_providers.dart';
import 'message_treasury_providers.dart';

class MessageTreasuryEditorSheet extends ConsumerStatefulWidget {
  const MessageTreasuryEditorSheet({
    super.key,
    required this.application,
    this.existing,
    this.initialCategory,
  });

  final ApplicationSessions application;
  final PersonalMessage? existing;
  final MessageCategory? initialCategory;

  @override
  ConsumerState<MessageTreasuryEditorSheet> createState() =>
      _MessageTreasuryEditorSheetState();
}

class _MessageTreasuryEditorSheetState
    extends ConsumerState<MessageTreasuryEditorSheet> {
  final _title = TextEditingController();
  final _body = TextEditingController();
  final _privateNote = TextEditingController();
  final _newCategory = TextEditingController();
  late MessageCategory _category;
  UuidV4? _occasionId;
  bool _additionalOpen = false;
  bool _preview = false;
  bool _dirty = false;
  bool _saving = false;
  bool _allowPop = false;
  bool _showNewCategory = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _title.text = existing?.title ?? '';
    _body.text = existing?.body ?? '';
    _privateNote.text = existing?.privateNote ?? '';
    _occasionId = existing?.occasionId;
    _category =
        existing?.category ??
        widget.initialCategory ??
        MessageCategory.builtIn(MessageBuiltInCategory.justBecause);
    for (final controller in [_title, _body, _privateNote]) {
      controller.addListener(_markDirty);
    }
  }

  void _markDirty() {
    _dirty = true;
    if (_error != null && mounted) setState(() => _error = null);
  }

  @override
  void dispose() {
    for (final controller in [_title, _body, _privateNote]) {
      controller.removeListener(_markDirty);
      controller.dispose();
    }
    _newCategory.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _allowPop,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) unawaited(_requestClose());
    },
    child: LayoutBuilder(
      builder: (context, constraints) {
        final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
        final theme = Theme.of(context);
        final surface = theme.brightness == Brightness.dark
            ? TogetherColors.darkCanvas
            : TogetherColors.canvas;
        InputDecoration fieldDecoration(String hint) => InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: surface,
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

        return AnimatedPadding(
          duration: const Duration(milliseconds: 150),
          padding: EdgeInsets.only(bottom: keyboardInset),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: (constraints.maxHeight - keyboardInset).clamp(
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
                      key: const ValueKey('message-editor-scroll'),
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        TogetherSpacing.x24,
                        0,
                        TogetherSpacing.x24,
                        TogetherSpacing.x8,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            widget.existing == null
                                ? 'Write a message'
                                : 'Edit your message',
                            style: theme.textTheme.headlineSmall,
                          ),
                          const SizedBox(height: TogetherSpacing.x8),
                          Text(
                            'A few words, in your own voice.',
                            style: theme.textTheme.bodyMedium,
                          ),
                          const SizedBox(height: TogetherSpacing.x24),
                          Text('Category', style: theme.textTheme.labelLarge),
                          const SizedBox(height: TogetherSpacing.x8),
                          _categoryGrid(theme),
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: TextButton.icon(
                              key: const ValueKey(
                                'message-add-category-toggle',
                              ),
                              onPressed: () => setState(
                                () => _showNewCategory = !_showNewCategory,
                              ),
                              icon: const Icon(Icons.add_rounded),
                              label: const Text('Add custom category'),
                            ),
                          ),
                          if (_showNewCategory) ...[
                            Text(
                              'New category',
                              style: theme.textTheme.labelLarge,
                            ),
                            const SizedBox(height: TogetherSpacing.x4),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    key: const ValueKey('message-new-category'),
                                    controller: _newCategory,
                                    textCapitalization:
                                        TextCapitalization.words,
                                    decoration: fieldDecoration(
                                      'Category name',
                                    ),
                                  ),
                                ),
                                const SizedBox(width: TogetherSpacing.x8),
                                IconButton.filledTonal(
                                  key: const ValueKey('message-add-category'),
                                  tooltip: 'Add category',
                                  onPressed: () => unawaited(_addCategory()),
                                  icon: const Icon(Icons.check_rounded),
                                  constraints: const BoxConstraints(
                                    minWidth: 48,
                                    minHeight: 48,
                                  ),
                                ),
                              ],
                            ),
                          ],
                          const SizedBox(height: TogetherSpacing.x12),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Title (optional)',
                                  style: theme.textTheme.labelLarge,
                                ),
                              ),
                              TextButton.icon(
                                key: const ValueKey('message-preview-toggle'),
                                onPressed: () =>
                                    setState(() => _preview = !_preview),
                                icon: Icon(
                                  _preview
                                      ? Icons.edit_outlined
                                      : Icons.visibility_outlined,
                                  size: 18,
                                ),
                                label: Text(_preview ? 'Edit' : 'Preview'),
                              ),
                            ],
                          ),
                          const SizedBox(height: TogetherSpacing.x4),
                          TextField(
                            key: const ValueKey('message-title-field'),
                            controller: _title,
                            textCapitalization: TextCapitalization.sentences,
                            textInputAction: TextInputAction.next,
                            decoration: fieldDecoration(
                              'A few words to find it later',
                            ),
                          ),
                          const SizedBox(height: TogetherSpacing.x16),
                          Text(
                            'Your message',
                            style: theme.textTheme.labelLarge,
                          ),
                          const SizedBox(height: TogetherSpacing.x4),
                          _preview
                              ? _messagePreview(context)
                              : TextField(
                                  key: const ValueKey('message-body-field'),
                                  controller: _body,
                                  textCapitalization:
                                      TextCapitalization.sentences,
                                  minLines: 5,
                                  maxLines: 10,
                                  decoration: fieldDecoration(
                                    'Write what you would like to say…',
                                  ),
                                ),
                          const SizedBox(height: TogetherSpacing.x8),
                          ExpansionTile(
                            key: const ValueKey('message-additional-details'),
                            initiallyExpanded: _additionalOpen,
                            onExpansionChanged: (value) => setState(() {
                              _additionalOpen = value;
                              if (value) _dirty = true;
                            }),
                            tilePadding: EdgeInsets.zero,
                            childrenPadding: EdgeInsets.zero,
                            title: const Text('Additional details'),
                            children: [
                              Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: Text(
                                  'Private note',
                                  style: theme.textTheme.labelLarge,
                                ),
                              ),
                              const SizedBox(height: TogetherSpacing.x4),
                              TextField(
                                key: const ValueKey('message-private-note'),
                                controller: _privateNote,
                                minLines: 2,
                                maxLines: 4,
                                decoration: fieldDecoration(
                                  'For your own context',
                                ),
                              ),
                              const SizedBox(height: TogetherSpacing.x16),
                              Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: Text(
                                  'Occasion (optional)',
                                  style: theme.textTheme.labelLarge,
                                ),
                              ),
                              const SizedBox(height: TogetherSpacing.x4),
                              _occasionSelector(fieldDecoration),
                              const SizedBox(height: TogetherSpacing.x12),
                            ],
                          ),
                          if (_error != null) ...[
                            const SizedBox(height: TogetherSpacing.x12),
                            Semantics(
                              liveRegion: true,
                              child: Text(
                                _error!,
                                key: const ValueKey('message-save-error'),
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
        );
      },
    ),
  );

  Widget _categoryGrid(ThemeData theme) {
    final categories =
        ref.watch(messageCategoriesProvider(widget.application)).value ??
        widget.application.messages.categories;
    return LayoutBuilder(
      builder: (context, constraints) {
        final tileWidth = (constraints.maxWidth - TogetherSpacing.x12) / 2;
        return Wrap(
          spacing: TogetherSpacing.x12,
          runSpacing: TogetherSpacing.x12,
          children: [
            for (final category in categories)
              SizedBox(width: tileWidth, child: _categoryTile(theme, category)),
          ],
        );
      },
    );
  }

  Widget _categoryTile(ThemeData theme, MessageCategory category) {
    final selected = category == _category;
    final base = switch (category.builtIn) {
      MessageBuiltInCategory.loveAffection => TogetherColors.insightsRomance,
      MessageBuiltInCategory.appreciation => TogetherColors.sage,
      MessageBuiltInCategory.encouragement => TogetherColors.blue,
      MessageBuiltInCategory.memories => TogetherColors.cream,
      MessageBuiltInCategory.justBecause => TogetherColors.insightsCare,
      null => TogetherColors.sage,
    };
    final surface = theme.brightness == Brightness.dark
        ? TogetherColors.darkSurface
        : theme.colorScheme.surface;
    final color = Color.alphaBlend(base.withValues(alpha: .24), surface);
    return Semantics(
      key: ValueKey('message-editor-category-${category.id}'),
      button: true,
      selected: selected,
      label: category.name,
      onTap: () => _selectCategory(category),
      child: ExcludeSemantics(
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _selectCategory(category),
            borderRadius: BorderRadius.circular(TogetherRadius.medium),
            child: AnimatedContainer(
              duration: TogetherMotion.fast,
              constraints: const BoxConstraints(minHeight: 68),
              padding: const EdgeInsets.all(TogetherSpacing.x12),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(TogetherRadius.medium),
                border: Border.all(
                  color: selected
                      ? theme.colorScheme.primary
                      : theme.extension<TogetherPalette>()!.border,
                  width: selected ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      category.name,
                      style: theme.textTheme.labelLarge,
                    ),
                  ),
                  Icon(
                    selected
                        ? Icons.check_circle_rounded
                        : Icons.circle_outlined,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _messagePreview(BuildContext context) => Container(
    key: const ValueKey('message-preview'),
    constraints: const BoxConstraints(minHeight: 128),
    width: double.infinity,
    padding: const EdgeInsets.all(TogetherSpacing.x16),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(TogetherRadius.medium),
    ),
    child: SelectableText(
      _body.text.isEmpty ? 'Your message will appear here.' : _body.text,
      style: Theme.of(context).textTheme.bodyLarge,
    ),
  );

  Widget _occasionSelector(InputDecoration Function(String) decoration) {
    final occasions = ref.watch(planningOccasionsProvider(widget.application));
    return occasions.when(
      loading: () => const LinearProgressIndicator(),
      error: (_, _) => const Text('Occasions are unavailable right now.'),
      data: (items) {
        final validId = items.any((occasion) => occasion.id == _occasionId)
            ? _occasionId
            : null;
        return DropdownButtonFormField<UuidV4?>(
          key: const ValueKey('message-occasion-selector'),
          initialValue: validId,
          isExpanded: true,
          decoration: decoration('No occasion'),
          items: [
            const DropdownMenuItem<UuidV4?>(
              value: null,
              child: Text('No occasion'),
            ),
            for (final occasion in items)
              DropdownMenuItem<UuidV4?>(
                value: occasion.id,
                child: Text(occasion.title, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (value) => setState(() {
            _occasionId = value;
            _dirty = true;
          }),
        );
      },
    );
  }

  Widget _footer() => Padding(
    key: const ValueKey('message-editor-footer'),
    padding: const EdgeInsets.fromLTRB(
      TogetherSpacing.x24,
      TogetherSpacing.x12,
      TogetherSpacing.x24,
      TogetherSpacing.x16,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                key: const ValueKey('message-cancel'),
                onPressed: _saving ? null : _requestClose,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                child: const Text('Cancel'),
              ),
            ),
            const SizedBox(width: TogetherSpacing.x12),
            Expanded(
              child: TextButton(
                key: const ValueKey('message-save-draft'),
                onPressed: _saving ? null : () => _save(MessageStatus.draft),
                style: TextButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                child: const Text('Save as draft'),
              ),
            ),
          ],
        ),
        const SizedBox(height: TogetherSpacing.x8),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            key: const ValueKey('message-save'),
            onPressed: _saving ? null : () => _save(MessageStatus.saved),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            child: Text(_saving ? 'Saving…' : 'Save message'),
          ),
        ),
      ],
    ),
  );

  void _selectCategory(MessageCategory category) => setState(() {
    _category = category;
    _dirty = true;
  });

  Future<void> _addCategory() async {
    try {
      final category = ref
          .read(messageTreasuryCommandsProvider(widget.application))
          .addCustomCategory(
            name: _newCategory.text,
            id: SecureUuidV4Generator().next(),
          );
      final savedCategory = await category;
      if (!mounted) return;
      setState(() {
        _category = savedCategory;
        _newCategory.clear();
        _showNewCategory = false;
        _dirty = true;
      });
    } on RepositoryFailure catch (failure) {
      if (!mounted) return;
      setState(
        () => _error = failure.code == RepositoryFailureCode.conflict
            ? 'A category with this name already exists.'
            : 'Enter a category name.',
      );
    } on ArgumentError {
      if (!mounted) return;
      setState(() => _error = 'Enter a category name.');
    }
  }

  Future<void> _requestClose() async {
    if (_saving) return;
    if (_dirty) {
      final discard = await showTogetherDialog<bool>(
        context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Text('Discard changes?'),
          content: const Text('Your unsaved message will be lost.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Keep writing'),
            ),
            TextButton(
              key: const ValueKey('message-discard'),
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

  void _close(bool saved) {
    setState(() => _allowPop = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop(saved);
    });
  }

  Future<void> _save(MessageStatus status) async {
    final title = _title.text.trim();
    final body = _body.text;
    final note = _privateNote.text.trim();
    if (status == MessageStatus.saved && body.trim().isEmpty) {
      setState(() => _error = 'Write your message before saving it.');
      return;
    }
    if (status == MessageStatus.draft &&
        title.isEmpty &&
        body.trim().isEmpty &&
        note.isEmpty) {
      setState(
        () => _error = 'Add a title, message, or private note to save a draft.',
      );
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final existing = widget.existing;
      final now = UtcInstant.fromDateTime(ref.read(appClockProvider)());
      final message = PersonalMessage(
        id: existing?.id ?? SecureUuidV4Generator().next(),
        title: title.isEmpty ? null : title,
        body: body,
        category: _category,
        privateNote: note.isEmpty ? null : note,
        occasionId: _occasionId,
        status: existing?.status == MessageStatus.archived
            ? MessageStatus.archived
            : status,
        createdAt: existing?.createdAt ?? now,
        modifiedAt: now,
        sentAt: existing?.sentAt,
        archivedFromStatus: existing?.archivedFromStatus,
      );
      await ref
          .read(messageTreasuryCommandsProvider(widget.application))
          .save(message, isNew: existing == null);
      if (mounted) _close(true);
    } on RepositoryFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _error = switch (failure.code) {
          RepositoryFailureCode.conflict => 'This message could not be saved because it changed elsewhere. Your writing is still here.',
          RepositoryFailureCode.notFound =>
            'This message is no longer available. Your writing is still here.',
          _ => 'Your message could not be saved. Your writing is still here; try again.',
        };
        _saving = false;
      });
    } on Object {
      if (!mounted) return;
      setState(() {
        _error = 'Your message could not be saved. Your writing is still here; try again.';
        _saving = false;
      });
    }
  }
}
