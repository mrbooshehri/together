import 'package:flutter/material.dart';

import '../../app/shell_widgets.dart';
import '../../design_system/design_system.dart';
import '../../domain/activity_definition.dart';
import '../../domain/value_types.dart';
import '../../l10n/app_localizations.dart';
import 'care_activity_library.dart';

typedef CareActivitySave = Future<void> Function(
  ActivityDefinition activity, {
  required bool isNew,
});

/// Local form state for a reusable Care activity definition.
class CareActivityForm extends StatefulWidget {
  const CareActivityForm({
    super.key,
    required this.onSave,
    required this.existingIds,
    this.activity,
    this.duplicateDraft,
    this.initialCategory,
    this.generalLibrary = false,
  });

  final CareActivitySave onSave;
  final Set<UuidV4> existingIds;
  final ActivityDefinition? activity;
  final ActivityDefinition? duplicateDraft;
  final ActivityCategory? initialCategory;
  final bool generalLibrary;

  @override
  State<CareActivityForm> createState() => _CareActivityFormState();
}

class _CareActivityFormState extends State<CareActivityForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _duration;
  late final TextEditingController _notes;
  late final TextEditingController _preparationNotes;
  late ActivityCategory _category;
  late Set<CareContext> _contexts;
  late bool _requiresPreparation;
  late bool _planningAvailable;
  bool _dirty = false;
  bool _canPop = false;
  bool _saving = false;
  String? _saveError;

  @override
  void initState() {
    super.initState();
    final activity = widget.activity ?? widget.duplicateDraft;
    _name = TextEditingController(text: activity?.name ?? '');
    _duration = TextEditingController(
      text: activity?.estimatedDurationMinutes?.toString() ?? '',
    );
    _notes = TextEditingController(text: activity?.personalNotes ?? '');
    _preparationNotes = TextEditingController(
      text: activity?.preparationNotes ?? '',
    );
    _category =
        activity?.category ??
        widget.initialCategory ??
        ActivityCategory.comfort;
    _contexts = activity == null
        ? {CareContext.anyTime}
        : activity.contextCodes
              .map(
                (code) => CareContext.values.firstWhere(
                  (value) => contextCodeForCare(value) == code,
                ),
              )
              .toSet();
    _requiresPreparation = activity?.requiresPreparation ?? false;
    _planningAvailable = activity?.planningAvailable ?? true;
    for (final controller in [_name, _duration, _notes, _preparationNotes]) {
      controller.addListener(_markDirty);
    }
  }

  void _markDirty() {
    _dirty = true;
    if (_saveError != null) setState(() => _saveError = null);
  }

  void _toggleContext(CareContext context) {
    setState(() {
      if (context == CareContext.anyTime) {
        _contexts = {CareContext.anyTime};
      } else {
        final next = Set<CareContext>.of(_contexts)
          ..remove(CareContext.anyTime);
        if (!next.add(context)) {
          if (next.length > 1) next.remove(context);
        }
        _contexts = next.isEmpty ? {context} : next;
      }
      _dirty = true;
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _duration.dispose();
    _notes.dispose();
    _preparationNotes.dispose();
    super.dispose();
  }

  Future<void> _requestClose() async {
    if (_dirty) {
      final strings = AppLocalizations.of(context)!;
      final discard = await showTogetherDialog<bool>(
        context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: Text(strings.careActivityDiscardTitle),
          content: Text(strings.careActivityDiscardDescription),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(strings.careActivityKeepEditing),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(strings.careActivityDiscard),
            ),
          ],
        ),
      );
      if (discard != true) return;
    }
    if (!mounted) return;
    setState(() => _canPop = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context, rootNavigator: true).pop();
    });
  }

  String _newId() {
    final generator = SecureUuidV4Generator();
    var candidate = generator.next().toString();
    while (widget.existingIds.contains(UuidV4.parse(candidate))) {
      candidate = generator.next().toString();
    }
    return candidate;
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    final now = DateTime.now();
    final existing = widget.activity;
    final durationText = _duration.text.trim();
    final draft = createCareActivityDefinition(
      id:
          existing?.id.toString() ??
          widget.duplicateDraft?.id.toString() ??
          _newId(),
      name: _name.text.trim(),
      category: _category,
      contexts: _contexts,
      estimatedDurationMinutes: durationText.isEmpty
          ? null
          : int.parse(durationText),
      personalNotes: _notes.text,
      requiresPreparation: _requiresPreparation,
      preparationNotes: _requiresPreparation ? _preparationNotes.text : null,
      planningAvailable: _planningAvailable,
      createdAt:
          existing?.createdAt.toDateTime() ??
          widget.duplicateDraft?.createdAt.toDateTime() ??
          now,
      lastModifiedAt: now,
    );
    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      await widget.onSave(draft, isNew: existing == null);
    } catch (_) {
      setState(() {
        _saving = false;
        _saveError = AppLocalizations.of(context)!.careActivitySaveError;
      });
      return;
    }
    _dirty = false;
    setState(() => _canPop = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context, rootNavigator: true).pop(draft);
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    final inputColor = dark ? TogetherColors.darkCanvas : TogetherColors.canvas;
    final titleStyle = theme.textTheme.headlineSmall;

    InputDecoration inputDecoration(String hint) => InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: inputColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: theme.colorScheme.primary, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );

    Widget field(String label, Widget input) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label, style: theme.textTheme.labelLarge),
          const SizedBox(height: 6),
          input,
        ],
      ),
    );

    return PopScope(
      canPop: _canPop,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _requestClose();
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
              child: Material(
                color: theme.colorScheme.surface,
                surfaceTintColor: Colors.transparent,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(30),
                ),
                clipBehavior: Clip.antiAlias,
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: SingleChildScrollView(
                          key: const ValueKey('care-activity-form-scroll'),
                          padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                widget.generalLibrary
                                    ? widget.activity == null
                                          ? strings.generalActivityAddTitle
                                          : strings.generalActivityEditTitle
                                    : widget.activity == null
                                    ? strings.careActivityAddTitle
                                    : strings.careActivityEditTitle,
                                style: titleStyle,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                strings.careActivityAddSubtitle,
                                style: theme.textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 20),
                              field(
                                strings.careActivityNameLabel,
                                TextFormField(
                                  key: const ValueKey('activity-name-field'),
                                  controller: _name,
                                  textCapitalization:
                                      TextCapitalization.sentences,
                                  decoration: inputDecoration(
                                    strings.careActivityNameHint,
                                  ),
                                  validator: (value) =>
                                      value == null || value.trim().isEmpty
                                      ? strings.careActivityNameRequired
                                      : null,
                                ),
                              ),
                              _fieldHeading(
                                context,
                                strings.careActivityCategoryLabel,
                              ),
                              for (final category in ActivityCategory.values)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: _ActivityOption(
                                    key: ValueKey(
                                      'activity-category-option-${category.name}',
                                    ),
                                    label: _categoryLabel(strings, category),
                                    selected: _category == category,
                                    onTap: () => setState(() {
                                      _category = category;
                                      _dirty = true;
                                    }),
                                  ),
                                ),
                              const SizedBox(height: 8),
                              _fieldHeading(
                                context,
                                strings.careActivityContextLabel,
                              ),
                              for (final value in CareContext.values)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: _ActivityOption(
                                    key: ValueKey(
                                      'activity-context-option-${value.name}',
                                    ),
                                    label: _contextLabel(strings, value),
                                    selected: _contexts.contains(value),
                                    multiSelect: true,
                                    onTap: () => _toggleContext(value),
                                  ),
                                ),
                              const SizedBox(height: 8),
                              field(
                                strings.careActivityDurationLabel,
                                TextFormField(
                                  key: const ValueKey(
                                    'activity-duration-field',
                                  ),
                                  controller: _duration,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: false,
                                        signed: false,
                                      ),
                                  decoration: inputDecoration(
                                    strings.careActivityDurationHint,
                                  ),
                                  validator: (value) {
                                    final text = value?.trim() ?? '';
                                    if (text.isEmpty) return null;
                                    final minutes = int.tryParse(text);
                                    return minutes == null || minutes <= 0
                                        ? strings.careActivityDurationInvalid
                                        : null;
                                  },
                                ),
                              ),
                              field(
                                strings.careActivityNotesLabel,
                                TextFormField(
                                  key: const ValueKey('activity-notes-field'),
                                  controller: _notes,
                                  minLines: 3,
                                  maxLines: 5,
                                  textCapitalization:
                                      TextCapitalization.sentences,
                                  decoration: inputDecoration(
                                    strings.careActivityNotesHint,
                                  ),
                                ),
                              ),
                              _ActivitySwitchCard(
                                switchKey: const ValueKey(
                                  'activity-preparation-switch',
                                ),
                                title: strings.careActivityPreparationTitle,
                                description:
                                    strings.careActivityPreparationDescription,
                                value: _requiresPreparation,
                                onChanged: (value) => setState(() {
                                  _requiresPreparation = value;
                                  _dirty = true;
                                }),
                              ),
                              if (_requiresPreparation) ...[
                                const SizedBox(height: 12),
                                field(
                                  strings.careActivityPreparationNotesLabel,
                                  TextFormField(
                                    key: const ValueKey(
                                      'activity-preparation-notes-field',
                                    ),
                                    controller: _preparationNotes,
                                    minLines: 2,
                                    maxLines: 4,
                                    textCapitalization:
                                        TextCapitalization.sentences,
                                    decoration: inputDecoration(
                                      strings.careActivityPreparationNotesHint,
                                    ),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 12),
                              _ActivitySwitchCard(
                                switchKey: const ValueKey(
                                  'activity-availability-switch',
                                ),
                                title: strings.careActivityPlanningTitle,
                                description:
                                    strings.careActivityPlanningDescription,
                                value: _planningAvailable,
                                onChanged: (value) => setState(() {
                                  _planningAvailable = value;
                                  _dirty = true;
                                }),
                              ),
                              if (_saveError != null) ...[
                                const SizedBox(height: 12),
                                Text(
                                  _saveError!,
                                  style: TextStyle(
                                    color: theme.colorScheme.error,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 16),
                            ],
                          ),
                        ),
                      ),
                      _ActivityFormFooter(
                        saving: _saving,
                        onCancel: _requestClose,
                        onSave: _save,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Widget _fieldHeading(BuildContext context, String label) => Padding(
  padding: const EdgeInsets.only(bottom: 8),
  child: Text(label, style: Theme.of(context).textTheme.labelLarge),
);

class _ActivityOption extends StatelessWidget {
  const _ActivityOption({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.multiSelect = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool multiSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final background = selected
        ? (theme.brightness == Brightness.dark
              ? const Color(0xFF3A5140)
              : TogetherColors.sage)
        : theme.colorScheme.surfaceContainerHighest;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
              child: Row(
                children: [
                  Icon(
                    multiSelect
                        ? selected
                              ? Icons.check_box_rounded
                              : Icons.check_box_outline_blank_rounded
                        : selected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_unchecked_rounded,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(label)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ActivitySwitchCard extends StatelessWidget {
  const _ActivitySwitchCard({
    required this.switchKey,
    required this.title,
    required this.description,
    required this.value,
    required this.onChanged,
  });

  final Key switchKey;
  final String title;
  final String description;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsetsDirectional.only(
        start: 14,
        top: 8,
        bottom: 8,
        end: 4,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleSmall),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.extension<TogetherPalette>()!.secondaryText,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            key: switchKey,
            value: value,
            onChanged: onChanged,
            thumbColor: WidgetStatePropertyAll(
              dark ? TogetherColors.darkInk : Colors.white,
            ),
            trackColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.disabled)) {
                return dark
                    ? TogetherColors.darkBorder
                    : const Color(0xFFD5D9D3);
              }
              if (states.contains(WidgetState.selected)) {
                return dark ? const Color(0xFF729879) : const Color(0xFF83AD8B);
              }
              return dark ? const Color(0xFF59645B) : const Color(0xFFBFC5BD);
            }),
            trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
          ),
        ],
      ),
    );
  }
}

class _ActivityFormFooter extends StatelessWidget {
  const _ActivityFormFooter({
    required this.saving,
    required this.onCancel,
    required this.onSave,
  });

  final bool saving;
  final VoidCallback onCancel;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Padding(
      key: const ValueKey('activity-form-footer'),
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final stacked =
              constraints.maxWidth < 360 ||
              MediaQuery.textScalerOf(context).scale(14) > 18;
          final cancel = OutlinedButton(
            onPressed: saving ? null : onCancel,
            child: Text(strings.careActivityCancel),
          );
          final save = FilledButton(
            onPressed: saving ? null : onSave,
            child: Text(strings.careActivitySave),
          );
          if (stacked) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [cancel, const SizedBox(height: 8), save],
            );
          }
          return Row(
            children: [
              Expanded(child: cancel),
              const SizedBox(width: 12),
              Expanded(child: save),
            ],
          );
        },
      ),
    );
  }
}

String _categoryLabel(AppLocalizations strings, ActivityCategory category) =>
    switch (category) {
      ActivityCategory.comfort => strings.careActivityComfort,
      ActivityCategory.practicalHelp => strings.careActivityPracticalHelp,
      ActivityCategory.preparation => strings.careActivityPreparation,
      ActivityCategory.qualityTime => strings.careActivityQualityTime,
      ActivityCategory.personalGestures => strings.careActivityPersonalGestures,
    };

String _contextLabel(AppLocalizations strings, CareContext context) =>
    switch (context) {
      CareContext.anyTime => strings.careActivityContextAnyTime,
      CareContext.everydayCare => strings.careActivityContextEveryday,
      CareContext.periodPreparation => strings.careActivityContextPreparation,
      CareContext.duringRecordedPeriod =>
        strings.careActivityContextRecordedPeriod,
    };
