import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/application_state.dart';
import '../../app/shell_widgets.dart';
import '../../design_system/design_system.dart';
import '../../domain/repository_contracts.dart';
import '../../domain/saved_idea.dart';
import 'saved_idea_details_sheet.dart';
import 'saved_idea_form_sheet.dart';
import 'saved_idea_presentation.dart';
import 'saved_idea_providers.dart';

class SavedIdeasPage extends ConsumerStatefulWidget {
  const SavedIdeasPage({
    super.key,
    required this.application,
    required this.onBack,
    required this.onProfile,
    required this.bottomPadding,
  });

  final ApplicationSessions application;
  final VoidCallback onBack;
  final VoidCallback onProfile;
  final double bottomPadding;

  @override
  ConsumerState<SavedIdeasPage> createState() => _SavedIdeasPageState();
}

class _SavedIdeasPageState extends ConsumerState<SavedIdeasPage> {
  SavedIdeaType? _filter;
  bool _modalOpen = false;

  @override
  Widget build(BuildContext context) {
    final ideas = ref.watch(savedIdeasProvider(widget.application));
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          key: const ValueKey('saved-ideas-scroll'),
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
              'Saved ideas.',
              style: Theme.of(context).textTheme.displayLarge,
            ),
            const SizedBox(height: TogetherSpacing.x8),
            Text(
              'A few thoughts to come back to.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: TogetherSpacing.x32),
            ideas.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: TogetherSpacing.x48),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, stack) => _loadError(context),
              data: (items) => _collection(context, items),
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
          'Ideas could not be loaded',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: TogetherSpacing.x8),
        const Text('Try again in a moment.'),
        const SizedBox(height: TogetherSpacing.x16),
        TogetherButton(
          label: 'Try again',
          variant: TogetherButtonVariant.outlined,
          onPressed: () =>
              ref.invalidate(savedIdeasProvider(widget.application)),
        ),
      ],
    ),
  );

  Widget _collection(BuildContext context, List<SavedIdea> items) {
    final theme = Theme.of(context);
    final filtered = _filter == null
        ? items
        : items.where((idea) => idea.type == _filter).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text('Your ideas', style: theme.textTheme.headlineSmall),
            ),
            TogetherAddButton(
              key: const ValueKey('idea-add'),
              label: 'Add idea',
              onPressed: () => unawaited(_openForm()),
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
                key: const ValueKey('idea-filter-all'),
                label: 'All',
                selected: _filter == null,
                visualKey: const ValueKey('idea-filter-all-visual'),
                onPressed: () => setState(() => _filter = null),
              ),
              const SizedBox(width: TogetherSpacing.x8),
              for (final type in SavedIdeaType.values) ...[
                TogetherFilterPill(
                  key: ValueKey('idea-filter-${type.name}'),
                  label: savedIdeaTypeLabel(type),
                  selected: _filter == type,
                  visualKey: ValueKey('idea-filter-${type.name}-visual'),
                  onPressed: () => setState(() => _filter = type),
                ),
                if (type != SavedIdeaType.values.last)
                  const SizedBox(width: TogetherSpacing.x8),
              ],
            ],
          ),
        ),
        const SizedBox(height: TogetherSpacing.x16),
        if (items.isEmpty)
          _emptyState(context)
        else if (filtered.isEmpty)
          _filteredEmptyState(context)
        else
          for (final idea in filtered) ...[
            _ideaCard(context, idea),
            const SizedBox(height: TogetherSpacing.x12),
          ],
      ],
    );
  }

  Widget _emptyState(BuildContext context) => TogetherCard(
    key: const ValueKey('ideas-empty-state'),
    prominent: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: TogetherColors.cream.withValues(alpha: .55),
            borderRadius: BorderRadius.circular(TogetherRadius.medium),
          ),
          child: const Icon(Icons.lightbulb_outline_rounded, size: 28),
        ),
        const SizedBox(height: TogetherSpacing.x16),
        Text(
          'No ideas saved yet',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(color: TogetherColors.ink),
        ),
        const SizedBox(height: TogetherSpacing.x8),
        const Text(
          'Keep a thought here so you can find it when the time feels right.',
        ),
        const SizedBox(height: TogetherSpacing.x16),
        TogetherButton(
          key: const ValueKey('idea-add-first'),
          label: 'Add your first idea',
          leading: Icons.add_rounded,
          onPressed: () => unawaited(_openForm()),
        ),
      ],
    ),
  );

  Widget _filteredEmptyState(BuildContext context) => TogetherCard(
    key: const ValueKey('ideas-filtered-empty-state'),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'No ${savedIdeaTypeLabel(_filter!)} ideas yet',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: TogetherSpacing.x8),
        const Text('Choose another category or save a new idea.'),
        const SizedBox(height: TogetherSpacing.x16),
        TogetherButton(
          label: 'Add idea',
          leading: Icons.add_rounded,
          onPressed: () => unawaited(_openForm()),
        ),
      ],
    ),
  );

  Widget _ideaCard(BuildContext context, SavedIdea idea) => TogetherCard(
    key: ValueKey('idea-card-${idea.id}'),
    padding: const EdgeInsets.all(TogetherSpacing.x16),
    onTap: () => unawaited(_showDetails(idea)),
    semanticLabel: '${idea.title}, ${savedIdeaTypeLabel(idea.type)}',
    child: Row(
      children: [
        _categoryIcon(context, idea.type, size: 48),
        const SizedBox(width: TogetherSpacing.x12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(idea.title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: TogetherSpacing.x4),
              Text(
                savedIdeaTypeLabel(idea.type),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context)
                      .extension<TogetherPalette>()!
                      .secondaryText,
                ),
              ),
              if (idea.description != null) ...[
                const SizedBox(height: TogetherSpacing.x8),
                Text(
                  idea.description!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: TogetherSpacing.x8),
        Icon(
          Icons.chevron_right_rounded,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ],
    ),
  );

  Widget _categoryIcon(
    BuildContext context,
    SavedIdeaType type, {
    double size = 44,
  }) {
    final theme = Theme.of(context);
    final base = savedIdeaTypeColor(type);
    final surface = theme.brightness == Brightness.dark
        ? TogetherColors.darkSurface
        : theme.colorScheme.surface;
    final background = Color.alphaBlend(base.withValues(alpha: .28), surface);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(TogetherRadius.medium),
      ),
      alignment: Alignment.center,
      child: type == SavedIdeaType.activity
          ? Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(savedIdeaTypeIcon(type), size: 23),
                Positioned(
                  right: -5,
                  bottom: -3,
                  child: Icon(
                    Icons.favorite_rounded,
                    size: 12,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            )
          : Icon(savedIdeaTypeIcon(type), size: 23),
    );
  }

  Future<void> _openForm({SavedIdea? existing}) async {
    if (_modalOpen) return;
    _modalOpen = true;
    try {
      final saved = await showTogetherModal<bool>(
        context,
        (_) => SavedIdeaFormSheet(
          application: widget.application,
          existing: existing,
          initialType: existing?.type ?? _filter ?? SavedIdeaType.other,
        ),
        isDismissible: false,
        enableDrag: false,
      );
      if (!mounted || saved != true) return;
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(existing == null ? 'Idea saved' : 'Changes saved'),
        ),
      );
    } finally {
      _modalOpen = false;
    }
  }

  Future<void> _showDetails(SavedIdea idea) async {
    if (_modalOpen) return;
    _modalOpen = true;
    SavedIdeaDetailsAction? action;
    try {
      action = await showTogetherModal<SavedIdeaDetailsAction>(
        context,
        (_) => SavedIdeaDetailsSheet(idea: idea),
      );
    } finally {
      _modalOpen = false;
    }
    if (!mounted || action == null) return;
    if (action == SavedIdeaDetailsAction.edit) {
      await _openForm(existing: idea);
    } else {
      await _confirmDelete(idea);
    }
  }

  Future<void> _confirmDelete(SavedIdea idea) async {
    final confirmed = await showTogetherDialog<bool>(
      context,
      builder: (context) => AlertDialog(
        title: const Text('Delete idea?'),
        content: Text('Remove “${idea.title}” from Saved ideas?'),
        actions: [
          TextButton(
            key: const ValueKey('idea-delete-cancel'),
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            key: const ValueKey('idea-delete-confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    try {
      await ref
          .read(savedIdeaCommandsProvider(widget.application))
          .delete(idea.id);
    } on RepositoryFailure catch (failure) {
      if (mounted) _showMutationError(failure, deleting: true);
    } on Object {
      if (mounted) _showMutationError(null, deleting: true);
    }
  }

  void _showMutationError(
    RepositoryFailure? failure, {
    required bool deleting,
  }) {
    final message = switch (failure?.code) {
      RepositoryFailureCode.notFound => 'This idea is no longer available.',
      RepositoryFailureCode.persistenceDisabled =>
        'Saved ideas are unavailable right now.',
      _ =>
        deleting
            ? 'This idea could not be deleted. Try again.'
            : 'This idea could not be saved. Try again.',
    };
    ScaffoldMessenger.maybeOf(context)
        ?.showSnackBar(SnackBar(content: Text(message)));
  }
}
