import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/application_state.dart';
import '../../app/calendar_date_system_scope.dart';
import '../../app/shell_widgets.dart';
import '../../design_system/design_system.dart';
import '../../domain/canonical_care_models.dart'
    show PreferenceAuthor, PreferenceProvenance;
import '../../domain/value_types.dart';
import '../care/care_personal_data_providers.dart';
import '../care/care_preferences_model.dart';

enum AboutHerCategory {
  favorites('favorites', 'Favorites', Icons.favorite_border_rounded),
  likes('likes', 'Likes & dislikes', Icons.thumb_up_alt_outlined),
  interests('interests', 'Interests & wishes', Icons.auto_awesome_outlined),
  details('details', 'Personal details', Icons.person_outline_rounded),
  boundaries('boundaries', 'Boundaries', Icons.verified_user_outlined);

  const AboutHerCategory(this.code, this.label, this.icon);
  final String code;
  final String label;
  final IconData icon;

  ActivityCategoryCode get categoryCode => switch (this) {
    favorites => ActivityCategoryCode.aboutHerFavorites,
    likes => ActivityCategoryCode.aboutHerLikes,
    interests => ActivityCategoryCode.aboutHerInterests,
    details => ActivityCategoryCode.aboutHerDetails,
    boundaries => ActivityCategoryCode.aboutHerBoundaries,
  };

  static AboutHerCategory forItem(CarePreference item) {
    final code = item.canonicalCategoryCode?.value;
    if (code != null && code.startsWith('about.')) {
      return AboutHerCategory.values.firstWhere(
        (category) => code == 'about.${category.code}',
        orElse: () => item.type == PreferenceType.boundary ? boundaries : likes,
      );
    }
    return item.type == PreferenceType.boundary ? boundaries : likes;
  }
}

/// Shared canonical PartnerPreference collection used by About her and the
/// contextual Care shortcut. It deliberately adds no second repository.
final class AboutHerCollectionPage extends ConsumerStatefulWidget {
  const AboutHerCollectionPage({
    super.key,
    required this.sessions,
    required this.category,
    required this.onBack,
    required this.onProfile,
    required this.bottomPadding,
  });

  final ApplicationSessions sessions;
  final AboutHerCategory category;
  final VoidCallback onBack;
  final VoidCallback onProfile;
  final double bottomPadding;

  @override
  ConsumerState<AboutHerCollectionPage> createState() =>
      _AboutHerCollectionPageState();
}

final class _AboutHerCollectionPageState
    extends ConsumerState<AboutHerCollectionPage> {
  final _search = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final care = widget.sessions.care;
    final values = ref.watch(aboutHerPreferenceItemsProvider(care));
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          key: PageStorageKey('about-her-${widget.category.code}'),
          padding: EdgeInsetsDirectional.fromSTEB(
            24,
            12,
            24,
            widget.bottomPadding,
          ),
          children: [
            TogetherSecondaryPageHeader(
              onBack: widget.onBack,
              onProfile: widget.onProfile,
            ),
            const SizedBox(height: TogetherSpacing.x24),
            Text(
              widget.category.label,
              style: Theme.of(context).textTheme.displayLarge,
            ),
            const SizedBox(height: TogetherSpacing.x8),
            const Text('Only details she has chosen to share appear here.'),
            const SizedBox(height: TogetherSpacing.x16),
            TextField(
              key: const ValueKey('about-her-search'),
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: 'Search ${widget.category.label.toLowerCase()}',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        onPressed: () => setState(_search.clear),
                        icon: const Icon(Icons.close_rounded),
                      ),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: TogetherSpacing.x12),
            values.when(
              loading: () =>
                  const TogetherLoadingState(label: 'Loading saved details'),
              error: (_, _) => const TogetherEmptyState(
                icon: Icons.cloud_off_outlined,
                title: 'Details are unavailable.',
                description: 'Existing records have not been changed.',
              ),
              data: (items) {
                final query = _search.text.trim().toLowerCase();
                final filtered =
                    items.where((item) {
                      if (AboutHerCategory.forItem(item) != widget.category) {
                        return false;
                      }
                      return query.isEmpty ||
                          item.title.toLowerCase().contains(query) ||
                          (item.notes?.toLowerCase().contains(query) ?? false);
                    }).toList()..sort(
                      (a, b) => a.title.toLowerCase().compareTo(
                        b.title.toLowerCase(),
                      ),
                    );
                if (filtered.isEmpty) {
                  final globallyEmpty =
                      query.isEmpty &&
                      items
                          .where(
                            (item) =>
                                AboutHerCategory.forItem(item) ==
                                widget.category,
                          )
                          .isEmpty;
                  return TogetherEmptyState(
                    icon: query.isEmpty
                        ? widget.category.icon
                        : Icons.search_off_rounded,
                    title: query.isEmpty
                        ? 'Nothing saved here yet.'
                        : 'No matching details.',
                    description: query.isEmpty
                        ? 'Add only something she has willingly shared.'
                        : 'Try a different search or clear the search field.',
                    action: globallyEmpty
                        ? TogetherButton(
                            key: const ValueKey('about-her-add-first'),
                            label: 'Add first detail',
                            leadingSymbol: TogetherSymbol.plus,
                            fullWidth: true,
                            onPressed: () => _edit(),
                          )
                        : TextButton(
                            onPressed: () => setState(_search.clear),
                            child: const Text('Clear search'),
                          ),
                  );
                }
                return Column(
                  children: [
                    TogetherResponsiveActionHeader(
                      title: 'Saved details',
                      actionLabel: 'Add detail',
                      actionKey: const ValueKey('about-her-add-detail'),
                      onAction: () => _edit(),
                    ),
                    const SizedBox(height: TogetherSpacing.x12),
                    for (final item in filtered) ...[
                      TogetherCard(
                        onTap: () => _details(item),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item.title,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium,
                                  ),
                                ),
                                const Icon(Icons.chevron_right_rounded),
                              ],
                            ),
                            if (item.notes?.isNotEmpty == true) ...[
                              const SizedBox(height: 4),
                              Text(item.notes!),
                            ],
                            const SizedBox(height: 4),
                            Text(
                              '${_typeLabel(item.type)}${item.isExpired(widget.sessions.clock())
                                  ? ' · Expired'
                                  : item.duration == PreferenceDuration.temporary
                                  ? ' · Temporary'
                                  : ''}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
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

  String _typeLabel(PreferenceType type) => switch (type) {
    PreferenceType.like => 'Like',
    PreferenceType.dislike => 'Dislike',
    PreferenceType.boundary => 'Boundary',
  };

  Future<void> _details(CarePreference item) async {
    final action = await showTogetherModal<String>(
      context,
      (_) => _AboutHerDetails(item: item, now: widget.sessions.clock()),
    );
    if (!mounted) return;
    if (action == 'edit') {
      await _edit(existing: item);
      return;
    }
    if (action == 'delete') {
      final confirmed = await showTogetherDialog<bool>(
        context,
        builder: (context) => AlertDialog(
          title: const Text('Delete this detail?'),
          content: Text('Remove “${item.title}” from About her?'),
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
      if (confirmed == true) {
        try {
          await ref
              .read(carePersonalDataCommandsProvider(widget.sessions.care))
              .deletePreference(item.id);
          ref.read(applicationSessionsProvider.notifier).refresh();
        } catch (_) {
          if (mounted) setState(() => _error = 'Could not delete this detail.');
        }
      }
    }
  }

  Future<void> _edit({CarePreference? existing}) async {
    final category = existing == null
        ? widget.category
        : AboutHerCategory.forItem(existing);
    final result = await showTogetherModal<bool>(
      context,
      (_) => AboutHerPreferenceEditorSheet(
        existing: existing,
        category: category,
        now: widget.sessions.clock(),
        onSave: (value) async {
          await ref
              .read(carePersonalDataCommandsProvider(widget.sessions.care))
              .savePreference(value, isNew: existing == null);
          ref.read(applicationSessionsProvider.notifier).refresh();
        },
      ),
      isDismissible: false,
      enableDrag: false,
    );
    if (result == true && mounted) setState(() => _error = null);
  }
}

final class _AboutHerDetails extends StatelessWidget {
  const _AboutHerDetails({required this.item, required this.now});
  final CarePreference item;
  final DateTime now;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(item.title, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(
          '${AboutHerCategory.forItem(item).label} · ${item.isExpired(now)
              ? 'Expired'
              : item.duration == PreferenceDuration.temporary
              ? 'Temporary'
              : 'No expiry set'}',
        ),
        if (item.notes?.isNotEmpty == true) ...[
          const SizedBox(height: 12),
          Text(item.notes!),
        ],
        if (item.expiresOn != null) ...[
          const SizedBox(height: 8),
          Text('Expires ${context.formatCalendarDate(item.expiresOn!)}'),
        ],
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextButton(
                onPressed: () => Navigator.pop(context, 'delete'),
                child: const Text('Delete'),
              ),
            ),
            Expanded(
              child: TogetherButton(
                label: 'Edit',
                onPressed: () => Navigator.pop(context, 'edit'),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

final class AboutHerPreferenceEditorSheet extends StatefulWidget {
  const AboutHerPreferenceEditorSheet({
    super.key,
    required this.category,
    required this.now,
    required this.onSave,
    this.existing,
  });
  final AboutHerCategory category;
  final DateTime now;
  final CarePreference? existing;
  final Future<void> Function(CarePreference value) onSave;
  @override
  State<AboutHerPreferenceEditorSheet> createState() => _AboutHerEditorState();
}

final class _AboutHerEditorState extends State<AboutHerPreferenceEditorSheet> {
  late final _title = TextEditingController(text: widget.existing?.title ?? '');
  late final _notes = TextEditingController(text: widget.existing?.notes ?? '');
  late PreferenceType _type =
      widget.existing?.type ??
      (widget.category == AboutHerCategory.boundaries
          ? PreferenceType.boundary
          : PreferenceType.like);
  late PreferenceContext _context =
      widget.existing?.context ?? PreferenceContext.anyTime;
  DateTime? _expiry;
  late bool _temporary =
      widget.existing?.duration == PreferenceDuration.temporary;
  bool _dirty = false, _saving = false, _allowPop = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _expiry = widget.existing?.expiresOn;
    _title.addListener(_markDirty);
    _notes.addListener(_markDirty);
  }

  void _markDirty() => _dirty = true;
  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _close([bool? saved]) async {
    if (saved != true && _dirty) {
      final discard = await showTogetherDialog<bool>(
        context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Text('Discard changes?'),
          content: const Text('Your unsaved detail will be lost.'),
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
    if (!mounted) return;
    setState(() => _allowPop = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.pop(context, saved == true);
    });
  }

  Future<void> _save() async {
    if (_saving || _title.text.trim().isEmpty) {
      setState(() => _error = 'Enter a name to save this detail.');
      return;
    }
    if (_temporary && _expiry == null) {
      setState(
        () => _error = 'Choose an expiration date or turn off temporary.',
      );
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final old = widget.existing;
    final value = CarePreference(
      id: old?.id ?? SecureUuidV4Generator().next().value,
      title: _title.text.trim(),
      category: old?.category ?? PreferenceCategory.practical,
      canonicalCategoryCode: widget.category.categoryCode,
      type: widget.category == AboutHerCategory.boundaries
          ? PreferenceType.boundary
          : _type,
      context: _context,
      contexts: old != null && old.context == _context
          ? old.contexts
          : {_context},
      otherContextCodes: old != null && old.context == _context
          ? old.otherContextCodes
          : const [],
      duration: _temporary
          ? PreferenceDuration.temporary
          : PreferenceDuration.untilChanged,
      expiresOn: _temporary
          ? DateTime(_expiry!.year, _expiry!.month, _expiry!.day)
          : null,
      notes: _notes.text.trim(),
      authoredBy: old?.authoredBy ?? PreferenceAuthor.user,
      provenance: old?.provenance ?? PreferenceProvenance.explicit,
      createdAt: old?.createdAt ?? widget.now,
      updatedAt: widget.now,
    );
    try {
      await widget.onSave(value);
      await _close(true);
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = 'Could not save this detail. Your edits are still here.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _allowPop,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) unawaited(_close());
    },
    child: LayoutBuilder(
      builder: (context, constraints) {
        final inset = MediaQuery.viewInsetsOf(context).bottom;
        return AnimatedPadding(
          duration: const Duration(milliseconds: 150),
          padding: EdgeInsets.only(bottom: inset),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: constraints.maxHeight),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.existing == null
                              ? 'Remember something'
                              : 'Edit detail',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Close',
                        onPressed: () => _close(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    children: [
                      Text(
                        widget.category.label,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        key: const ValueKey('about-her-title'),
                        controller: _title,
                        autofocus: true,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          labelText: 'Detail',
                          hintText: 'What did she share?',
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        key: const ValueKey('about-her-notes'),
                        controller: _notes,
                        minLines: 2,
                        maxLines: 5,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          labelText: 'Notes (optional)',
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (widget.category == AboutHerCategory.likes ||
                          widget.category == AboutHerCategory.interests)
                        DropdownButtonFormField<PreferenceType>(
                          initialValue: _type,
                          decoration: const InputDecoration(
                            labelText: 'How to remember it',
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: PreferenceType.like,
                              child: Text('Like / favorite'),
                            ),
                            DropdownMenuItem(
                              value: PreferenceType.dislike,
                              child: Text('Dislike'),
                            ),
                          ],
                          onChanged: (value) =>
                              setState(() => _type = value ?? _type),
                        ),
                      if (widget.category == AboutHerCategory.likes ||
                          widget.category == AboutHerCategory.interests)
                        const SizedBox(height: TogetherSpacing.x16),
                      DropdownButtonFormField<PreferenceContext>(
                        initialValue: _context,
                        decoration: const InputDecoration(labelText: 'Context'),
                        items: const [
                          DropdownMenuItem(
                            value: PreferenceContext.anyTime,
                            child: Text('Any time'),
                          ),
                          DropdownMenuItem(
                            value: PreferenceContext.everyday,
                            child: Text('Everyday care'),
                          ),
                          DropdownMenuItem(
                            value: PreferenceContext.preparation,
                            child: Text('Preparation'),
                          ),
                        ],
                        onChanged: (value) =>
                            setState(() => _context = value ?? _context),
                      ),
                      SwitchListTile(
                        title: const Text('Temporary detail'),
                        subtitle: const Text('Set an expiration date'),
                        value: _temporary,
                        onChanged: (value) => setState(() {
                          _dirty = true;
                          _temporary = value;
                        }),
                      ),
                      if (_temporary)
                        TextButton.icon(
                          onPressed: () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate: _expiry ?? widget.now,
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                            );
                            if (date != null) {
                              setState(() {
                                _dirty = true;
                                _expiry = date;
                              });
                            }
                          },
                          icon: const Icon(Icons.calendar_today_outlined),
                          label: Text(
                            _expiry == null
                                ? 'Choose expiration date'
                                : context.formatCalendarDate(_expiry!),
                          ),
                        ),
                      if (_error != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            _error!,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: _saving ? null : () => _close(),
                            child: const Text('Cancel'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TogetherButton(
                            key: const ValueKey('about-her-save'),
                            label: _saving ? 'Saving…' : 'Save',
                            onPressed: _saving ? null : _save,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
