import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/application_state.dart';
import '../../app/shell_widgets.dart';
import '../../design_system/design_system.dart';
import '../../domain/repository_contracts.dart';
import '../../domain/saved_idea.dart';
import '../../domain/value_types.dart';
import 'saved_idea_presentation.dart';
import 'saved_idea_providers.dart';

class SavedIdeaFormSheet extends ConsumerStatefulWidget {
  const SavedIdeaFormSheet({
    super.key,
    required this.application,
    this.existing,
    this.initialType = SavedIdeaType.other,
  });

  final ApplicationSessions application;
  final SavedIdea? existing;
  final SavedIdeaType initialType;

  @override
  ConsumerState<SavedIdeaFormSheet> createState() => _SavedIdeaFormSheetState();
}

class _SavedIdeaFormSheetState extends ConsumerState<SavedIdeaFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.existing?.title ?? '');
  late final _notes = TextEditingController(
    text: widget.existing?.description ?? '',
  );
  late SavedIdeaType _type = widget.existing?.type ?? widget.initialType;
  String? _error;
  bool _dirty = false;
  bool _saving = false;
  bool _allowPop = false;

  @override
  void initState() {
    super.initState();
    _title.addListener(_markDirty);
    _notes.addListener(_markDirty);
  }

  void _markDirty() => _dirty = true;

  @override
  void dispose() {
    _title.removeListener(_markDirty);
    _notes.removeListener(_markDirty);
    _title.dispose();
    _notes.dispose();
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
        final theme = Theme.of(context);
        final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
        final fieldSurface = theme.brightness == Brightness.dark
            ? TogetherColors.darkCanvas
            : TogetherColors.canvas;
        InputDecoration decoration(String hint) => InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: fieldSurface,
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
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: SingleChildScrollView(
                        key: const ValueKey('idea-form-scroll'),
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
                              widget.existing == null
                                  ? 'What are you thinking?'
                                  : 'Edit your idea',
                              style: theme.textTheme.headlineSmall,
                            ),
                            const SizedBox(height: TogetherSpacing.x8),
                            Text(
                              'Save a little something for the future.',
                              style: theme.textTheme.bodyMedium,
                            ),
                            const SizedBox(height: TogetherSpacing.x24),
                            Text('Category', style: theme.textTheme.labelLarge),
                            const SizedBox(height: TogetherSpacing.x8),
                            _categoryGrid(theme),
                            const SizedBox(height: TogetherSpacing.x24),
                            Text(
                              'Idea title',
                              style: theme.textTheme.labelLarge,
                            ),
                            const SizedBox(height: TogetherSpacing.x4),
                            TextFormField(
                              key: const ValueKey('idea-title-field'),
                              controller: _title,
                              textCapitalization: TextCapitalization.sentences,
                              textInputAction: TextInputAction.next,
                              decoration: decoration(savedIdeaTitleHint(_type)),
                              validator: (value) =>
                                  value?.trim().isNotEmpty == true
                                  ? null
                                  : 'Enter an idea title.',
                            ),
                            const SizedBox(height: TogetherSpacing.x16),
                            Text(
                              'Personal notes',
                              style: theme.textTheme.labelLarge,
                            ),
                            const SizedBox(height: TogetherSpacing.x4),
                            TextFormField(
                              key: const ValueKey('idea-notes-field'),
                              controller: _notes,
                              textCapitalization: TextCapitalization.sentences,
                              minLines: 3,
                              maxLines: 5,
                              decoration: decoration(savedIdeaNotesHint(_type)),
                            ),
                            if (_error != null) ...[
                              const SizedBox(height: TogetherSpacing.x16),
                              Semantics(
                                liveRegion: true,
                                child: Text(
                                  _error!,
                                  key: const ValueKey('idea-save-error'),
                                  style: TextStyle(
                                    color: theme.colorScheme.error,
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: TogetherSpacing.x8),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      key: const ValueKey('idea-form-footer'),
                      padding: const EdgeInsets.fromLTRB(
                        TogetherSpacing.x24,
                        TogetherSpacing.x16,
                        TogetherSpacing.x24,
                        TogetherSpacing.x16,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              key: const ValueKey('idea-cancel'),
                              onPressed: _saving ? null : _requestClose,
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size.fromHeight(48),
                              ),
                              child: const Text('Cancel'),
                            ),
                          ),
                          const SizedBox(width: TogetherSpacing.x12),
                          Expanded(
                            child: FilledButton(
                              key: const ValueKey('idea-save'),
                              onPressed: _saving ? null : _save,
                              style: FilledButton.styleFrom(
                                minimumSize: const Size.fromHeight(48),
                              ),
                              child: Text(_saving ? 'Saving…' : 'Save idea'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    ),
  );

  Widget _categoryGrid(ThemeData theme) => LayoutBuilder(
    builder: (context, constraints) {
      final tileWidth = (constraints.maxWidth - TogetherSpacing.x12) / 2;
      return Wrap(
        spacing: TogetherSpacing.x12,
        runSpacing: TogetherSpacing.x12,
        children: [
          for (final type in SavedIdeaType.values)
            SizedBox(width: tileWidth, child: _categoryTile(theme, type)),
        ],
      );
    },
  );

  Widget _categoryTile(ThemeData theme, SavedIdeaType type) {
    final selected = _type == type;
    final base = savedIdeaTypeColor(type);
    final surface = theme.brightness == Brightness.dark
        ? TogetherColors.darkSurface
        : theme.colorScheme.surface;
    final tileColor = Color.alphaBlend(base.withValues(alpha: .24), surface);
    return Semantics(
      key: ValueKey('idea-category-${type.name}'),
      label: savedIdeaTypeLabel(type),
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      onTap: () => _selectType(type),
      child: ExcludeSemantics(
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _selectType(type),
            borderRadius: BorderRadius.circular(TogetherRadius.medium),
            child: AnimatedContainer(
              duration: TogetherMotion.fast,
              constraints: const BoxConstraints(minHeight: 76),
              padding: const EdgeInsets.all(TogetherSpacing.x12),
              decoration: BoxDecoration(
                color: tileColor,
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
                  _categoryIcon(type),
                  const SizedBox(width: TogetherSpacing.x8),
                  Expanded(
                    child: Text(
                      savedIdeaTypeLabel(type),
                      style: theme.textTheme.labelLarge,
                    ),
                  ),
                  Icon(
                    selected
                        ? Icons.check_circle_rounded
                        : Icons.circle_outlined,
                    key: selected
                        ? const ValueKey('idea-category-selected')
                        : null,
                    size: 20,
                    color: selected
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _selectType(SavedIdeaType type) {
    if (_type == type) return;
    setState(() {
      _type = type;
      _dirty = true;
      _error = null;
    });
  }

  Widget _categoryIcon(SavedIdeaType type) {
    final icon = savedIdeaTypeIcon(type);
    if (type != SavedIdeaType.activity) return Icon(icon, size: 22);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(icon, size: 22),
        const Positioned(
          right: -4,
          bottom: -3,
          child: Icon(Icons.favorite_rounded, size: 11),
        ),
      ],
    );
  }

  Future<void> _requestClose() async {
    if (_saving) return;
    if (_dirty) {
      final discard = await showTogetherDialog<bool>(
        context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Text('Discard changes?'),
          content: const Text('Your unsaved idea will be lost.'),
          actions: [
            TextButton(
              key: const ValueKey('idea-keep-editing'),
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Keep editing'),
            ),
            TextButton(
              key: const ValueKey('idea-discard'),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Discard'),
            ),
          ],
        ),
      );
      if (discard != true) return;
    }
    if (mounted) _closeSheet(false);
  }

  void _closeSheet(bool saved) {
    setState(() => _allowPop = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop(saved);
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final existing = widget.existing;
      final now = UtcInstant.fromDateTime(ref.read(appClockProvider)());
      final idea = SavedIdea(
        id: existing?.id ?? SecureUuidV4Generator().next(),
        title: _title.text,
        type: _type,
        description: _notes.text,
        categoryCode: existing?.categoryCode,
        createdAt: existing?.createdAt ?? now,
        modifiedAt: now,
      );
      await ref
          .read(savedIdeaCommandsProvider(widget.application))
          .save(idea, isNew: existing == null);
      if (!mounted) return;
      _closeSheet(true);
    } on RepositoryFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _error = switch (failure.code) {
          RepositoryFailureCode.conflict => 'This idea could not be saved because it changed elsewhere. Your draft is still here.',
          RepositoryFailureCode.notFound =>
            'This idea is no longer available. Your draft is still here.',
          _ => 'Your idea could not be saved. Your draft is still here; try again.',
        };
        _saving = false;
      });
    } on Object {
      if (!mounted) return;
      setState(() {
        _error = 'Your idea could not be saved. Your draft is still here; try again.';
        _saving = false;
      });
    }
  }
}
