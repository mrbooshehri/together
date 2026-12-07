import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../app/shell_widgets.dart';
import '../../design_system/design_system.dart';
import '../../domain/canonical_care_models.dart';
import '../../domain/value_types.dart';
import 'care_preferences_model.dart';

String categoryName(PreferenceCategory value) => switch (value) {
  PreferenceCategory.food => 'Food & drinks',
  PreferenceCategory.comfort => 'Comfort & relaxation',
  PreferenceCategory.practical => 'Practical help',
  PreferenceCategory.boundaries => 'Personal boundaries',
};
String categoryDescription(PreferenceCategory value) => switch (value) {
  PreferenceCategory.food => 'Favorite snacks, meals and drinks.',
  PreferenceCategory.comfort => 'Little things that bring comfort.',
  PreferenceCategory.practical => 'Ways to make her day easier.',
  PreferenceCategory.boundaries => 'Things to respect and remember.',
};
String typeName(PreferenceType value) => switch (value) {
  PreferenceType.like => 'Like',
  PreferenceType.dislike => 'Dislike',
  PreferenceType.boundary => 'Boundary',
};
String contextName(PreferenceContext value) => switch (value) {
  PreferenceContext.everyday => 'Everyday care',
  PreferenceContext.preparation => 'Period preparation',
  PreferenceContext.recordedPeriod => 'During a recorded period',
  PreferenceContext.anyTime => 'Any time',
};
IconData categoryIcon(PreferenceCategory value) => switch (value) {
  PreferenceCategory.food => Icons.local_cafe_outlined,
  PreferenceCategory.comfort => Icons.favorite_border,
  PreferenceCategory.practical => Icons.volunteer_activism_outlined,
  PreferenceCategory.boundaries => Icons.verified_user_outlined,
};
Color categoryColor(PreferenceCategory value) => switch (value) {
  PreferenceCategory.food => TogetherColors.cream,
  PreferenceCategory.comfort ||
  PreferenceCategory.boundaries => TogetherColors.sage,
  PreferenceCategory.practical => TogetherColors.blue,
};

class CarePreferences extends StatefulWidget {
  const CarePreferences({
    super.key,
    required this.items,
    required this.now,
    required this.onSave,
    required this.onDelete,
  });
  final List<CarePreference> items;
  final DateTime now;
  final Future<void> Function(CarePreference item, {required bool isNew})
  onSave;
  final Future<void> Function(String id) onDelete;
  @override
  State<CarePreferences> createState() => _CarePreferencesState();
}

class _CarePreferencesState extends State<CarePreferences> {
  PreferenceCategory? expanded;

  void _showPreferenceMutationError(BuildContext context) {
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      const SnackBar(content: Text('Could not update this preference.')),
    );
  }

  Future<void> form({
    CarePreference? item,
    PreferenceCategory? category,
  }) async {
    final result = await showTogetherModal<CarePreference>(
      context,
      (_) => _PreferenceForm(
        now: widget.now,
        item: item,
        initialCategory: category,
        onSave: (value) => widget.onSave(value, isNew: item == null),
      ),
      isDismissible: false,
      enableDrag: false,
    );
    if (!mounted || result == null) return;
    setState(() => expanded = result.category);
  }

  Future<void> details(CarePreference item) async {
    final choice = await showTogetherModal<String>(
      context,
      (_) => _PreferenceDetails(item: item, now: widget.now),
    );
    if (!mounted) return;
    if (choice == 'edit') {
      await form(item: item);
    } else if (choice == 'delete') {
      final confirmed = await showTogetherDialog<bool>(
        context,
        builder: (context) => AlertDialog(
          title: const Text('Delete preference?'),
          content: Text('Remove ${item.title}?'),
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
          await widget.onDelete(item.id);
        } catch (_) {
          if (mounted) _showPreferenceMutationError(context);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final count = activePreferenceCount(widget.items, widget.now);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TogetherGradientCard(
          gradient: TogetherGradient.care,
          child: DefaultTextStyle.merge(
            style: const TextStyle(color: TogetherColors.ink),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Row(
                  children: [
                    Expanded(child: Text('Her preferences')),
                    Icon(
                      Icons.volunteer_activism_outlined,
                      color: TogetherColors.ink,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  "It's the little things.",
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: TogetherColors.ink,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.items.isEmpty ? 'Remember what she shares with you.' : 'Remember what she shares with you, and make your care more personal.',
                ),
                const Divider(height: 28),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '$count active ${count == 1 ? 'preference' : 'preferences'}',
                      ),
                    ),
                    const Icon(
                      Icons.bookmark_border,
                      color: TogetherColors.ink,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        LayoutBuilder(
          builder: (context, constraints) {
            final title = Text(
              'What matters to her.',
              style: theme.textTheme.headlineSmall,
            );
            final add = TogetherAddButton(
              label: 'Add preference',
              onPressed: () => form(),
            );
            if (constraints.maxWidth < 390 ||
                MediaQuery.textScalerOf(context).scale(14) > 18) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  title,
                  Align(alignment: AlignmentDirectional.centerEnd, child: add),
                ],
              );
            }
            return Row(
              children: [
                Expanded(child: title),
                add,
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        if (widget.items.isEmpty)
          TogetherEmptyState(
            icon: Icons.bookmark_add_outlined,
            title: 'Nothing saved yet.',
            description: 'Start with a favorite snack, a comforting gesture or something she asked you to remember.',
            action: FilledButton(
              onPressed: () => form(),
              child: const Text('Add first preference'),
            ),
          ),
        if (widget.items.isEmpty) const SizedBox(height: 12),
        for (final category in PreferenceCategory.values) ...[
          _category(context, category),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 8),
        Text(
          'Remember only what she willingly shares. Preferences can change over time.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.extension<TogetherPalette>()!.secondaryText,
          ),
        ),
      ],
    );
  }

  Widget _category(BuildContext context, PreferenceCategory category) {
    final theme = Theme.of(context);
    final items = widget.items
        .where((item) => item.category == category)
        .toList();
    final count = activePreferenceCount(items, widget.now);
    final open = expanded == category;
    return TogetherCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () => setState(() => expanded = open ? null : category),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: categoryColor(category),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    categoryIcon(category),
                    color: TogetherColors.ink,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        categoryName(category),
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(
                        categoryDescription(category),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme
                              .extension<TogetherPalette>()!
                              .secondaryText,
                        ),
                      ),
                      Text(
                        '$count active · ${items.length} saved',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Icon(open ? Icons.expand_less : Icons.expand_more),
              ],
            ),
          ),
          if (open) ...[
            const Divider(height: 24),
            for (final item in items) ...[
              Material(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => details(item),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(item.title, style: theme.textTheme.titleMedium),
                        if (item.notes?.isNotEmpty == true) Text(item.notes!),
                        Text(
                          '${typeName(item.type)}${item.isExpired(widget.now)
                              ? ' · Expired · Historical'
                              : item.duration == PreferenceDuration.temporary
                              ? ' · Temporary'
                              : ''}',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TogetherAddButton(
                label: 'Add preference',
                onPressed: () => form(category: category),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PreferenceDetails extends StatelessWidget {
  const _PreferenceDetails({required this.item, required this.now});
  final CarePreference item;
  final DateTime now;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final date = DateFormat.yMMMd(Localizations.localeOf(context).toString());
    final muted = theme.extension<TogetherPalette>()!.secondaryText;
    Widget row(IconData icon, String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: muted),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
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
      row(
        Icons.tune_outlined,
        'Applies to',
        [
          ...item.contexts.map(contextName),
          ...item.otherContextCodes.map((code) => code.value),
        ].join(', '),
      ),
      row(
        Icons.schedule_outlined,
        'Duration',
        item.duration == PreferenceDuration.temporary
            ? 'Temporary'
            : 'Until changed',
      ),
      if (item.expiresOn != null)
        row(
          Icons.event_outlined,
          'Expires',
          '${date.format(item.expiresOn!)} · ${item.isExpired(now) ? 'Expired' : 'Active'}',
        ),
      row(Icons.update_outlined, 'Last updated', date.format(item.updatedAt)),
    ];
    return Material(
      color: theme.colorScheme.surface,
      child: SafeArea(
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
                              color: categoryColor(item.category),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  categoryIcon(item.category),
                                  size: 18,
                                  color: TogetherColors.ink,
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    categoryName(item.category),
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      color: TogetherColors.ink,
                                    ),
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
                    item.title,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        typeName(item.type),
                        style: theme.textTheme.labelLarge,
                      ),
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
                  if (item.notes?.isNotEmpty == true) ...[
                    const SizedBox(height: 16),
                    Text('Notes', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 6),
                    Text(item.notes!),
                  ],
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: () => Navigator.pop(context, 'edit'),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit preference'),
                  ),
                  TextButton.icon(
                    onPressed: () => Navigator.pop(context, 'delete'),
                    style: TextButton.styleFrom(
                      foregroundColor: theme.colorScheme.error,
                    ),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Delete preference'),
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

class _PreferenceForm extends StatefulWidget {
  const _PreferenceForm({
    required this.now,
    required this.onSave,
    this.item,
    this.initialCategory,
  });
  final DateTime now;
  final Future<void> Function(CarePreference item) onSave;
  final CarePreference? item;
  final PreferenceCategory? initialCategory;
  @override
  State<_PreferenceForm> createState() => _PreferenceFormState();
}

class _PreferenceFormState extends State<_PreferenceForm> {
  final key = GlobalKey<FormState>();
  late final TextEditingController title, notes;
  late PreferenceCategory category;
  late PreferenceType type;
  late PreferenceContext applicability;
  late PreferenceDuration duration;
  DateTime? expiry;
  bool dirty = false, canLeave = false, expiryError = false;
  bool saving = false;
  String? saveError;
  @override
  void initState() {
    super.initState();
    final item = widget.item;
    title = TextEditingController(text: item?.title ?? '');
    notes = TextEditingController(text: item?.notes ?? '');
    category =
        item?.category ?? widget.initialCategory ?? PreferenceCategory.food;
    type =
        item?.type ??
        (category == PreferenceCategory.boundaries
            ? PreferenceType.boundary
            : PreferenceType.like);
    applicability = item?.context ?? PreferenceContext.anyTime;
    duration = item?.duration ?? PreferenceDuration.untilChanged;
    expiry = item?.expiresOn;
    title.addListener(changed);
    notes.addListener(changed);
  }

  void changed() {
    dirty = true;
  }

  @override
  void dispose() {
    title.dispose();
    notes.dispose();
    super.dispose();
  }

  Future<void> leave([CarePreference? result]) async {
    if (result == null && dirty) {
      final discard = await showTogetherDialog<bool>(
        context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Text('Discard changes?'),
          content: const Text('Your unsaved changes will be lost.'),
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
    setState(() => canLeave = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.pop(context, result);
    });
  }

  Future<void> save() async {
    if (saving) return;
    final today = DateTime(widget.now.year, widget.now.month, widget.now.day);
    final invalid =
        duration == PreferenceDuration.temporary &&
        (expiry == null || (widget.item == null && expiry!.isBefore(today)));
    setState(() => expiryError = invalid);
    if (!key.currentState!.validate() || invalid) return;
    final existing = widget.item;
    final id = existing?.id ?? SecureUuidV4Generator().next().value;
    final contextUnchanged =
        existing != null && applicability == existing.context;
    final value = CarePreference(
      id: id,
      title: title.text.trim(),
      category: category,
      canonicalCategoryCode: existing?.category == category
          ? existing?.canonicalCategoryCode
          : null,
      type: type,
      context: applicability,
      contexts: contextUnchanged ? existing.contexts : {applicability},
      otherContextCodes: contextUnchanged
          ? existing.otherContextCodes
          : const [],
      duration: duration,
      expiresOn: duration == PreferenceDuration.temporary ? expiry : null,
      notes: notes.text.trim(),
      authoredBy: existing?.authoredBy ?? PreferenceAuthor.unknown,
      provenance: existing?.provenance ?? PreferenceProvenance.explicit,
      createdAt: existing?.createdAt ?? widget.now,
      updatedAt: widget.now,
    );
    setState(() {
      saving = true;
      saveError = null;
    });
    try {
      await widget.onSave(value);
    } catch (_) {
      if (mounted) {
        setState(() {
          saving = false;
          saveError =
              'Could not save this preference. Your edits are still here.';
        });
      }
      return;
    }
    await leave(value);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final input = theme.brightness == Brightness.dark
        ? TogetherColors.darkCanvas
        : TogetherColors.canvas;
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    final formatter = DateFormat.yMMMd(
      Localizations.localeOf(context).toString(),
    );
    InputDecoration decoration(String hint) => InputDecoration(
      hintText: hint,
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
    );
    Widget field(String label, Widget child) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label, style: theme.textTheme.labelLarge),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
    return PopScope(
      canPop: canLeave,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) leave();
      },
      child: LayoutBuilder(
        builder: (context, constraints) => AnimatedPadding(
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
              child: Form(
                key: key,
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
                              widget.item == null
                                  ? 'Remember something.'
                                  : 'Edit preference.',
                              style: theme.textTheme.headlineSmall,
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Save a little detail that matters to her.',
                            ),
                            const SizedBox(height: 20),
                            field(
                              'Preference title',
                              TextFormField(
                                key: const ValueKey('preference-title'),
                                controller: title,
                                decoration: decoration('Preference title'),
                                validator: (value) =>
                                    value == null || value.trim().isEmpty
                                    ? 'Enter a preference title'
                                    : null,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: TogetherDropdownField<PreferenceCategory>(
                                label: 'Category',
                                value: category,
                                options: [
                                  for (final value in PreferenceCategory.values)
                                    TogetherDropdownOption(
                                      value: value,
                                      label: categoryName(value),
                                    ),
                                ],
                                onChanged: (value) => setState(() {
                                  category = value!;
                                  dirty = true;
                                }),
                              ),
                            ),
                            if (saveError != null)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Text(
                                  saveError!,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.error,
                                  ),
                                ),
                              ),
                            field(
                              'Preference type',
                              TogetherSegmentedControl<PreferenceType>(
                                semanticLabel: 'Preference type',
                                selected: type,
                                segments: const [
                                  TogetherSegmentOption(
                                    value: PreferenceType.like,
                                    label: 'Likes',
                                  ),
                                  TogetherSegmentOption(
                                    value: PreferenceType.dislike,
                                    label: 'Dislikes',
                                  ),
                                  TogetherSegmentOption(
                                    value: PreferenceType.boundary,
                                    label: 'Boundary',
                                  ),
                                ],
                                onSelected: (value) => setState(() {
                                  type = value;
                                  dirty = true;
                                }),
                              ),
                            ),
                            field(
                              'Notes (optional)',
                              TextFormField(
                                controller: notes,
                                minLines: 3,
                                maxLines: 5,
                                decoration: decoration('Notes'),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: TogetherDropdownField<PreferenceContext>(
                                label: 'Applies to',
                                value: applicability,
                                options: [
                                  for (final value in PreferenceContext.values)
                                    TogetherDropdownOption(
                                      value: value,
                                      label: contextName(value),
                                    ),
                                ],
                                onChanged: (value) => setState(() {
                                  applicability = value!;
                                  dirty = true;
                                }),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: TogetherDropdownField<PreferenceDuration>(
                                label: 'Duration',
                                value: duration,
                                options: const [
                                  TogetherDropdownOption(
                                    value: PreferenceDuration.untilChanged,
                                    label: 'Until changed',
                                  ),
                                  TogetherDropdownOption(
                                    value: PreferenceDuration.temporary,
                                    label: 'Temporary',
                                  ),
                                ],
                                onChanged: (value) => setState(() {
                                  duration = value!;
                                  if (duration ==
                                      PreferenceDuration.untilChanged) {
                                    expiry = null;
                                  }
                                  dirty = true;
                                }),
                              ),
                            ),
                            if (duration == PreferenceDuration.temporary) ...[
                              Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: TogetherDateField(
                                  label: 'Expiration date',
                                  value: expiry == null
                                      ? null
                                      : formatter.format(expiry!),
                                  placeholder: 'Select expiration date',
                                  error: expiryError
                                      ? 'Select a valid expiration date'
                                      : null,
                                  onPressed: () async {
                                    final today = DateTime(
                                      widget.now.year,
                                      widget.now.month,
                                      widget.now.day,
                                    );
                                    final selected =
                                        await showTogetherDatePicker(
                                          context: context,
                                          initialDate: expiry ?? today,
                                          currentDate: today,
                                          firstDate: widget.item == null
                                              ? today
                                              : DateTime(1900),
                                          lastDate: DateTime(2200),
                                          purposeLabel:
                                              'Select expiration date',
                                        );
                                    if (selected != null) {
                                      setState(() {
                                        expiry = selected;
                                        dirty = true;
                                        expiryError = false;
                                      });
                                    }
                                  },
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => leave(),
                              child: const Text('Cancel'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton(
                              onPressed: saving ? null : save,
                              child: Text(
                                saving ? 'Saving…' : 'Save preference',
                              ),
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
        ),
      ),
    );
  }
}
