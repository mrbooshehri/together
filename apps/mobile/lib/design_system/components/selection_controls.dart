import 'package:flutter/material.dart';

import '../modal.dart';
import '../tokens/tokens.dart';
import '../theme/together_theme.dart';
import 'components.dart'
    show
        TogetherButton,
        TogetherButtonVariant,
        TogetherSymbol,
        TogetherTextField;

/// A selection option whose stable [id] is independent from its presentation.
@immutable
class TogetherSelectionOption {
  const TogetherSelectionOption({
    required this.id,
    required this.label,
    this.description,
    this.icon,
    this.enabled = true,
    this.searchTerms = const [],
  });

  final String id;
  final String label;
  final String? description;
  final IconData? icon;
  final bool enabled;
  final List<String> searchTerms;
}

enum TogetherSelectionPresentation {
  adaptive,
  chips,
  rows,
  sheet,
  searchableSheet,
}

@immutable
class TogetherSingleSelectionResult {
  const TogetherSingleSelectionResult(this.id);

  final String? id;
}

/// Compact immediate single selection for short option lists.
class TogetherInlineSingleSelection extends StatelessWidget {
  const TogetherInlineSingleSelection({
    super.key,
    required this.options,
    required this.selectedId,
    required this.onChanged,
    this.required = false,
    this.enabled = true,
    this.error,
    this.semanticLabel,
    this.validator,
    this.onValidationError,
  });

  final List<TogetherSelectionOption> options;
  final String? selectedId;
  final ValueChanged<String?> onChanged;
  final bool required;
  final bool enabled;
  final String? error;
  final String? semanticLabel;
  final String? Function(String? id)? validator;
  final ValueChanged<String>? onValidationError;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Wrap(
        spacing: TogetherSpacing.x8,
        runSpacing: TogetherSpacing.x8,
        children: [
          for (final option in options)
            _SelectionPill(
              option: option,
              selected: option.id == selectedId,
              enabled: enabled && (option.enabled || option.id == selectedId),
              semanticLabel: semanticLabel,
              onPressed: () {
                final next = option.id == selectedId && !required
                    ? null
                    : option.id;
                final validationError =
                    validator?.call(next) ??
                    (required && next == null ? 'Choose an option.' : null);
                if (validationError != null) {
                  onValidationError?.call(validationError);
                } else {
                  onChanged(next);
                }
              },
            ),
        ],
      ),
      if (error != null) ...[
        const SizedBox(height: TogetherSpacing.x8),
        _SelectionError(error: error!),
      ],
    ],
  );
}

/// Compact immediate multiple selection for short categorical lists.
class TogetherInlineMultiSelection extends StatelessWidget {
  const TogetherInlineMultiSelection({
    super.key,
    required this.options,
    required this.selectedIds,
    required this.onChanged,
    this.minimumSelection = 0,
    this.maximumSelection,
    this.validator,
    this.enabled = true,
    this.error,
    this.semanticLabel,
    this.onValidationError,
  });

  final List<TogetherSelectionOption> options;
  final Set<String> selectedIds;
  final ValueChanged<Set<String>> onChanged;
  final int minimumSelection;
  final int? maximumSelection;
  final String? Function(Set<String> ids)? validator;
  final bool enabled;
  final String? error;
  final String? semanticLabel;
  final ValueChanged<String>? onValidationError;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Wrap(
        spacing: TogetherSpacing.x8,
        runSpacing: TogetherSpacing.x8,
        children: [
          for (final option in options)
            _SelectionPill(
              option: option,
              selected: selectedIds.contains(option.id),
              enabled:
                  enabled &&
                  (option.enabled || selectedIds.contains(option.id)) &&
                  (selectedIds.contains(option.id) ||
                      maximumSelection == null ||
                      selectedIds.length < maximumSelection!),
              semanticLabel: semanticLabel,
              onPressed: () {
                final next = Set<String>.of(selectedIds);
                if (!next.add(option.id)) {
                  if (next.length <= minimumSelection) {
                    onValidationError?.call(
                      'Select at least $minimumSelection options.',
                    );
                    return;
                  }
                  next.remove(option.id);
                }
                final validationError = validator?.call(next);
                if (validationError != null) {
                  onValidationError?.call(validationError);
                } else {
                  onChanged(Set.unmodifiable(next));
                }
              },
            ),
        ],
      ),
      if (error != null) ...[
        const SizedBox(height: TogetherSpacing.x8),
        _SelectionError(error: error!),
      ],
    ],
  );
}

/// Chooses chips, compact rows or a selection field using both available
/// width and option content. The resolved presentation is rebuilt only when
/// the surrounding layout changes; open sheets retain their own interaction.
class TogetherAdaptiveSingleSelection extends StatelessWidget {
  const TogetherAdaptiveSingleSelection({
    super.key,
    required this.label,
    required this.options,
    required this.selectedId,
    required this.onChanged,
    this.presentation = TogetherSelectionPresentation.adaptive,
    this.required = false,
    this.enabled = true,
    this.searchEnabled,
    this.error,
    this.placeholder = 'Choose an option',
    this.title,
    this.semanticLabel,
    this.validator,
    this.onValidationError,
  });

  final String label;
  final List<TogetherSelectionOption> options;
  final String? selectedId;
  final ValueChanged<String?> onChanged;
  final TogetherSelectionPresentation presentation;
  final bool required;
  final bool enabled;
  final bool? searchEnabled;
  final String? error;
  final String placeholder;
  final String? title;
  final String? semanticLabel;
  final String? Function(String? id)? validator;
  final ValueChanged<String>? onValidationError;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final resolved = _resolvePresentation(
        context,
        constraints.maxWidth,
        options,
        presentation,
        searchEnabled,
      );
      if (resolved == TogetherSelectionPresentation.chips) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _FieldLabel(label: label, required: required),
            const SizedBox(height: TogetherSpacing.x8),
            TogetherInlineSingleSelection(
              options: options,
              selectedId: selectedId,
              onChanged: onChanged,
              required: required,
              enabled: enabled,
              error: error,
              semanticLabel: semanticLabel ?? label,
              validator: validator,
              onValidationError: onValidationError,
            ),
          ],
        );
      }
      if (resolved == TogetherSelectionPresentation.rows) {
        return _InlineSelectionRows(
          label: label,
          options: options,
          selectedId: selectedId,
          onChanged: onChanged,
          required: required,
          enabled: enabled,
          error: error,
          semanticLabel: semanticLabel,
          allowClear: !required,
          validator: validator,
          onValidationError: onValidationError,
        );
      }
      return TogetherSingleSelectionField(
        label: label,
        options: options,
        selectedId: selectedId,
        onChanged: onChanged,
        placeholder: placeholder,
        title: title ?? label,
        required: required,
        enabled: enabled,
        allowClear: !required,
        searchEnabled:
            searchEnabled ??
            resolved == TogetherSelectionPresentation.searchableSheet,
        error: error,
        semanticLabel: semanticLabel,
        validator: validator,
      );
    },
  );
}

/// Outlined selection field backed by a provisional single-selection sheet.
class TogetherSingleSelectionField extends StatelessWidget {
  const TogetherSingleSelectionField({
    super.key,
    required this.label,
    required this.options,
    required this.selectedId,
    required this.onChanged,
    required this.placeholder,
    this.title,
    this.required = false,
    this.enabled = true,
    this.allowClear = true,
    this.searchEnabled = false,
    this.error,
    this.semanticLabel,
    this.validator,
    this.unavailableLabel = 'Unavailable selection',
  });

  final String label;
  final List<TogetherSelectionOption> options;
  final String? selectedId;
  final ValueChanged<String?> onChanged;
  final String placeholder;
  final String? title;
  final bool required;
  final bool enabled;
  final bool allowClear;
  final bool searchEnabled;
  final String? error;
  final String? semanticLabel;
  final String? Function(String? id)? validator;
  final String unavailableLabel;

  Future<void> _open(BuildContext context) async {
    final result = await showTogetherSingleSelectionSheet(
      context: context,
      options: options,
      selectedId: selectedId,
      title: title ?? label,
      required: required,
      allowClear: allowClear && !required,
      searchEnabled: searchEnabled,
      validator: validator,
      unavailableLabel: unavailableLabel,
    );
    if (result != null) onChanged(result.id);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<TogetherPalette>()!;
    final option = _optionById(options, selectedId);
    final labelText =
        option?.label ?? (selectedId == null ? placeholder : unavailableLabel);
    final active = enabled;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FieldLabel(label: label, required: required),
        const SizedBox(height: TogetherSpacing.x8),
        Semantics(
          label: semanticLabel ?? label,
          value: labelText,
          hint: error,
          button: true,
          enabled: active,
          child: Material(
            color: theme.brightness == Brightness.dark
                ? TogetherColors.darkCanvas
                : TogetherColors.canvas,
            borderRadius: BorderRadius.circular(TogetherRadius.small),
            child: InkWell(
              key: ValueKey(
                'together-selection-field-${semanticLabel ?? label}',
              ),
              onTap: active ? () => _open(context) : null,
              borderRadius: BorderRadius.circular(TogetherRadius.small),
              child: InputDecorator(
                isEmpty: selectedId == null,
                decoration: InputDecoration(
                  enabled: active,
                  errorText: error,
                  filled: true,
                  fillColor: Colors.transparent,
                  contentPadding: const EdgeInsetsDirectional.fromSTEB(
                    TogetherSpacing.x16,
                    TogetherSpacing.x12,
                    TogetherSpacing.x12,
                    TogetherSpacing.x12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(TogetherRadius.small),
                    borderSide: BorderSide(color: palette.controlOutline),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(TogetherRadius.small),
                    borderSide: BorderSide(color: palette.controlOutline),
                  ),
                  disabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(TogetherRadius.small),
                    borderSide: BorderSide(color: palette.border),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(TogetherRadius.small),
                    borderSide: BorderSide(color: theme.colorScheme.error),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        labelText,
                        softWrap: true,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: selectedId == null
                              ? palette.secondaryText
                              : theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                    if (allowClear && !required && selectedId != null)
                      IconButton(
                        tooltip: 'Clear selection',
                        constraints: const BoxConstraints(
                          minWidth: 48,
                          minHeight: 48,
                        ),
                        onPressed: active ? () => onChanged(null) : null,
                        icon: const Icon(Icons.close),
                      ),
                    Icon(
                      Icons.keyboard_arrow_down,
                      color: active
                          ? palette.secondaryText
                          : palette.secondaryText.withValues(alpha: .6),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Provisional multi-selection field with a searchable, confirmable sheet.
class TogetherMultiSelectionField extends StatelessWidget {
  const TogetherMultiSelectionField({
    super.key,
    required this.label,
    required this.options,
    required this.selectedIds,
    required this.onChanged,
    required this.placeholder,
    this.title,
    this.enabled = true,
    this.searchEnabled = false,
    this.minimumSelection = 0,
    this.maximumSelection,
    this.validator,
    this.allowClearAll = true,
    this.error,
    this.semanticLabel,
    this.unavailableSelectionLabels = const {},
  });

  final String label;
  final List<TogetherSelectionOption> options;
  final Set<String> selectedIds;
  final ValueChanged<Set<String>> onChanged;
  final String placeholder;
  final String? title;
  final bool enabled;
  final bool searchEnabled;
  final int minimumSelection;
  final int? maximumSelection;
  final String? Function(Set<String>)? validator;
  final bool allowClearAll;
  final String? error;
  final String? semanticLabel;
  final Map<String, String> unavailableSelectionLabels;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<TogetherPalette>()!;
    final selectedOptions = options
        .where((option) => selectedIds.contains(option.id))
        .map((option) => option.label)
        .toList();
    final missing = selectedIds
        .where((id) => _optionById(options, id) == null)
        .map((id) => unavailableSelectionLabels[id] ?? id)
        .toList();
    final summary = [...selectedOptions, ...missing].join(', ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FieldLabel(label: label, required: minimumSelection > 0),
        const SizedBox(height: TogetherSpacing.x8),
        Semantics(
          label: semanticLabel ?? label,
          value: selectedIds.isEmpty ? placeholder : summary,
          hint: error,
          button: true,
          enabled: enabled,
          child: Material(
            color: theme.brightness == Brightness.dark
                ? TogetherColors.darkCanvas
                : TogetherColors.canvas,
            borderRadius: BorderRadius.circular(TogetherRadius.small),
            child: InkWell(
              key: ValueKey(
                'together-multi-selection-field-${semanticLabel ?? label}',
              ),
              onTap: enabled
                  ? () async {
                      final result = await showTogetherMultiSelectionSheet(
                        context: context,
                        options: options,
                        selectedIds: selectedIds,
                        title: title ?? label,
                        searchEnabled: searchEnabled,
                        minimumSelection: minimumSelection,
                        maximumSelection: maximumSelection,
                        validator: validator,
                        allowClearAll: allowClearAll,
                        unavailableSelectionLabels: unavailableSelectionLabels,
                      );
                      if (result != null) onChanged(result);
                    }
                  : null,
              borderRadius: BorderRadius.circular(TogetherRadius.small),
              child: InputDecorator(
                isEmpty: selectedIds.isEmpty,
                decoration: InputDecoration(
                  enabled: enabled,
                  errorText: error,
                  filled: true,
                  fillColor: Colors.transparent,
                  contentPadding: const EdgeInsetsDirectional.fromSTEB(
                    TogetherSpacing.x16,
                    TogetherSpacing.x12,
                    TogetherSpacing.x16,
                    TogetherSpacing.x12,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(TogetherRadius.small),
                    borderSide: BorderSide(color: palette.controlOutline),
                  ),
                  disabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(TogetherRadius.small),
                    borderSide: BorderSide(color: palette.border),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(TogetherRadius.small),
                    borderSide: BorderSide(color: palette.controlOutline),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        selectedIds.isEmpty ? placeholder : summary,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: selectedIds.isEmpty
                              ? palette.secondaryText
                              : theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.keyboard_arrow_down,
                      color: palette.secondaryText,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

Future<TogetherSingleSelectionResult?> showTogetherSingleSelectionSheet({
  required BuildContext context,
  required List<TogetherSelectionOption> options,
  required String? selectedId,
  required String title,
  bool required = false,
  bool allowClear = true,
  bool searchEnabled = false,
  String selectLabel = 'Select',
  String cancelLabel = 'Cancel',
  String clearLabel = 'Clear selection',
  String searchLabel = 'Search',
  String emptyTitle = 'No options available',
  String noResultsTitle = 'No matching options',
  String unavailableLabel = 'Unavailable selection',
  String? Function(String? id)? validator,
}) {
  _assertUniqueIds(options);
  return showTogetherModal<TogetherSingleSelectionResult>(
    context,
    (_) => _SingleSelectionSheet(
      options: options,
      initialId: selectedId,
      title: title,
      required: required,
      allowClear: allowClear && !required,
      searchEnabled: searchEnabled,
      selectLabel: selectLabel,
      cancelLabel: cancelLabel,
      clearLabel: clearLabel,
      searchLabel: searchLabel,
      emptyTitle: emptyTitle,
      noResultsTitle: noResultsTitle,
      unavailableLabel: unavailableLabel,
      validator: validator,
    ),
  );
}

Future<Set<String>?> showTogetherMultiSelectionSheet({
  required BuildContext context,
  required List<TogetherSelectionOption> options,
  required Set<String> selectedIds,
  required String title,
  bool searchEnabled = false,
  int minimumSelection = 0,
  int? maximumSelection,
  String? Function(Set<String> ids)? validator,
  bool allowClearAll = true,
  String applyLabel = 'Apply',
  String cancelLabel = 'Cancel',
  String clearAllLabel = 'Clear all',
  String searchLabel = 'Search',
  String emptyTitle = 'No options available',
  String noResultsTitle = 'No matching options',
  Map<String, String> unavailableSelectionLabels = const {},
}) {
  _assertUniqueIds(options);
  assert(minimumSelection >= 0);
  assert(maximumSelection == null || maximumSelection >= minimumSelection);
  return showTogetherModal<Set<String>>(
    context,
    (_) => _MultiSelectionSheet(
      options: options,
      initialIds: selectedIds,
      title: title,
      searchEnabled: searchEnabled,
      minimumSelection: minimumSelection,
      maximumSelection: maximumSelection,
      validator: validator,
      allowClearAll: allowClearAll,
      applyLabel: applyLabel,
      cancelLabel: cancelLabel,
      clearAllLabel: clearAllLabel,
      searchLabel: searchLabel,
      emptyTitle: emptyTitle,
      noResultsTitle: noResultsTitle,
      unavailableSelectionLabels: unavailableSelectionLabels,
    ),
  );
}

class _SingleSelectionSheet extends StatefulWidget {
  const _SingleSelectionSheet({
    required this.options,
    required this.initialId,
    required this.title,
    required this.required,
    required this.allowClear,
    required this.searchEnabled,
    required this.selectLabel,
    required this.cancelLabel,
    required this.clearLabel,
    required this.searchLabel,
    required this.emptyTitle,
    required this.noResultsTitle,
    required this.unavailableLabel,
    required this.validator,
  });
  final List<TogetherSelectionOption> options;
  final String? initialId;
  final String title;
  final bool required;
  final bool allowClear;
  final bool searchEnabled;
  final String selectLabel;
  final String cancelLabel;
  final String clearLabel;
  final String searchLabel;
  final String emptyTitle;
  final String noResultsTitle;
  final String unavailableLabel;
  final String? Function(String? id)? validator;

  @override
  State<_SingleSelectionSheet> createState() => _SingleSelectionSheetState();
}

class _SingleSelectionSheetState extends State<_SingleSelectionSheet> {
  late String? _selectedId = widget.initialId;
  final _searchController = TextEditingController();
  String? _error;
  bool _confirming = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _confirm() {
    if (_confirming) return;
    final error =
        widget.validator?.call(_selectedId) ??
        (widget.required && _selectedId == null ? 'Choose an option.' : null);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    setState(() => _confirming = true);
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).pop(TogetherSingleSelectionResult(_selectedId));
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();
    final filtered = widget.options
        .where((option) {
          if (query.isEmpty) return true;
          return <String>[
            option.id,
            option.label,
            ...option.searchTerms,
          ].any((value) => value.toLowerCase().contains(query));
        })
        .toList(growable: false);
    final selectedOption = _optionById(widget.options, _selectedId);
    final availableHeight = MediaQuery.sizeOf(context).height * .9;
    final needsList =
        filtered.isNotEmpty ||
        (widget.initialId != null && selectedOption == null);
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: availableHeight),
      child: AnimatedPadding(
        duration: const Duration(milliseconds: 150),
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(24, 8, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(widget.title, style: Theme.of(context).textTheme.titleLarge),
              if (widget.searchEnabled) ...[
                const SizedBox(height: 12),
                _SelectionSearchField(
                  controller: _searchController,
                  label: widget.searchLabel,
                  onChanged: () => setState(() {}),
                ),
              ],
              if (needsList)
                Flexible(
                  fit: FlexFit.loose,
                  child: ListView.builder(
                    shrinkWrap: true,
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    itemCount:
                        filtered.length +
                        (widget.initialId != null && selectedOption == null
                            ? 1
                            : 0),
                    itemBuilder: (context, index) {
                      if (widget.initialId != null &&
                          selectedOption == null &&
                          index == 0) {
                        return _SelectionRow(
                          option: TogetherSelectionOption(
                            id: widget.initialId!,
                            label: widget.unavailableLabel,
                            description:
                                'This saved choice is no longer available.',
                            enabled: false,
                          ),
                          selected: _selectedId == widget.initialId,
                          enabled: false,
                          onTap: () {},
                        );
                      }
                      final option =
                          filtered[index -
                              (widget.initialId != null &&
                                      selectedOption == null
                                  ? 1
                                  : 0)];
                      return _SelectionRow(
                        option: option,
                        selected: option.id == _selectedId,
                        enabled: option.enabled || option.id == _selectedId,
                        onTap: () => setState(() {
                          _selectedId = option.id;
                          _error = null;
                        }),
                      );
                    },
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: _SelectionEmpty(
                    title: widget.options.isEmpty
                        ? widget.emptyTitle
                        : widget.noResultsTitle,
                  ),
                ),
              if (widget.allowClear)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: () => setState(() {
                      _selectedId = null;
                      _error = null;
                    }),
                    icon: const Icon(Icons.clear),
                    label: Text(widget.clearLabel),
                  ),
                ),
              if (_error != null) _SelectionError(error: _error!),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TogetherButton(
                      label: widget.cancelLabel,
                      variant: TogetherButtonVariant.tertiary,
                      onPressed: _confirming
                          ? null
                          : () => Navigator.pop(context),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TogetherButton(
                      label: widget.selectLabel,
                      onPressed: _confirming ? null : _confirm,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MultiSelectionSheet extends StatefulWidget {
  const _MultiSelectionSheet({
    required this.options,
    required this.initialIds,
    required this.title,
    required this.searchEnabled,
    required this.minimumSelection,
    required this.maximumSelection,
    required this.validator,
    required this.allowClearAll,
    required this.applyLabel,
    required this.cancelLabel,
    required this.clearAllLabel,
    required this.searchLabel,
    required this.emptyTitle,
    required this.noResultsTitle,
    required this.unavailableSelectionLabels,
  });
  final List<TogetherSelectionOption> options;
  final Set<String> initialIds;
  final String title;
  final bool searchEnabled;
  final int minimumSelection;
  final int? maximumSelection;
  final String? Function(Set<String>)? validator;
  final bool allowClearAll;
  final String applyLabel;
  final String cancelLabel;
  final String clearAllLabel;
  final String searchLabel;
  final String emptyTitle;
  final String noResultsTitle;
  final Map<String, String> unavailableSelectionLabels;

  @override
  State<_MultiSelectionSheet> createState() => _MultiSelectionSheetState();
}

class _MultiSelectionSheetState extends State<_MultiSelectionSheet> {
  late final Set<String> _selected = Set.of(widget.initialIds);
  final _searchController = TextEditingController();
  String? _error;
  bool _confirming = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String? get _validationError {
    if (_selected.length < widget.minimumSelection) {
      return 'Select at least ${widget.minimumSelection} options.';
    }
    if (widget.maximumSelection != null &&
        _selected.length > widget.maximumSelection!) {
      return 'Select no more than ${widget.maximumSelection} options.';
    }
    return widget.validator?.call(Set.unmodifiable(_selected));
  }

  void _toggle(TogetherSelectionOption option) {
    if (!option.enabled && !_selected.contains(option.id)) return;
    final next = Set<String>.of(_selected);
    if (!next.add(option.id)) {
      next.remove(option.id);
    } else if (widget.maximumSelection != null &&
        next.length > widget.maximumSelection!) {
      return;
    }
    setState(() {
      _selected
        ..clear()
        ..addAll(next);
      _error = null;
    });
  }

  void _clearAll() {
    final retainedDisabled = _selected.where((id) {
      final option = _optionById(widget.options, id);
      return option == null || !option.enabled;
    });
    setState(() {
      _selected
        ..clear()
        ..addAll(retainedDisabled);
      _error = null;
    });
  }

  void _apply() {
    if (_confirming) return;
    final error = _validationError;
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    setState(() => _confirming = true);
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).pop(Set.unmodifiable(_selected));
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();
    final filtered = widget.options
        .where((option) {
          if (query.isEmpty) return true;
          return <String>[
            option.id,
            option.label,
            ...option.searchTerms,
          ].any((value) => value.toLowerCase().contains(query));
        })
        .toList(growable: false);
    final unavailable = _selected
        .where((id) => _optionById(widget.options, id) == null)
        .toList(growable: false);
    final hasRows = filtered.isNotEmpty || unavailable.isNotEmpty;
    final selectedError = _validationError;
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * .9,
      ),
      child: AnimatedPadding(
        duration: const Duration(milliseconds: 150),
        padding: EdgeInsets.only(bottom: keyboardInset),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(24, 8, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  Semantics(
                    label: 'Selected options',
                    value: '${_selected.length}',
                    child: Text('${_selected.length} selected'),
                  ),
                ],
              ),
              if (widget.searchEnabled) ...[
                const SizedBox(height: 12),
                _SelectionSearchField(
                  controller: _searchController,
                  label: widget.searchLabel,
                  onChanged: () => setState(() {}),
                ),
              ],
              if (hasRows)
                Flexible(
                  fit: FlexFit.loose,
                  child: ListView.separated(
                    shrinkWrap: true,
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    itemCount: filtered.length + unavailable.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: TogetherSpacing.x4),
                    itemBuilder: (context, index) {
                      if (index < unavailable.length) {
                        final id = unavailable[index];
                        return _SelectionRow(
                          option: TogetherSelectionOption(
                            id: id,
                            label: widget.unavailableSelectionLabels[id] ?? id,
                            description:
                                'This saved choice is no longer available.',
                            enabled: false,
                          ),
                          selected: true,
                          enabled: true,
                          checkbox: true,
                          onTap: () => setState(() => _selected.remove(id)),
                        );
                      }
                      final option = filtered[index - unavailable.length];
                      final selected = _selected.contains(option.id);
                      return _SelectionRow(
                        option: option,
                        selected: selected,
                        enabled: option.enabled || selected,
                        checkbox: true,
                        onTap: () => _toggle(option),
                      );
                    },
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: _SelectionEmpty(
                    title: widget.options.isEmpty
                        ? widget.emptyTitle
                        : widget.noResultsTitle,
                  ),
                ),
              if (widget.allowClearAll &&
                  _selected.any(
                    (id) => _optionById(widget.options, id)?.enabled ?? true,
                  ))
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: _clearAll,
                    icon: const Icon(Icons.clear_all),
                    label: Text(widget.clearAllLabel),
                  ),
                ),
              if (_error != null || selectedError != null)
                _SelectionError(error: _error ?? selectedError!),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TogetherButton(
                      label: widget.cancelLabel,
                      variant: TogetherButtonVariant.tertiary,
                      onPressed: _confirming
                          ? null
                          : () => Navigator.pop(context),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TogetherButton(
                      label: widget.applyLabel,
                      onPressed: _confirming || selectedError != null
                          ? null
                          : _apply,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SelectionPill extends StatelessWidget {
  const _SelectionPill({
    required this.option,
    required this.selected,
    required this.enabled,
    required this.onPressed,
    this.semanticLabel,
  });
  final TogetherSelectionOption option;
  final bool selected;
  final bool enabled;
  final VoidCallback onPressed;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = selected ? TogetherColors.sage : theme.colorScheme.surface;
    final foreground = selected
        ? TogetherColors.ink
        : theme.colorScheme.onSurface;
    return Semantics(
      key: ValueKey('together-selection-option-${option.id}'),
      label: option.label,
      hint: option.description ?? semanticLabel,
      button: true,
      selected: selected,
      enabled: enabled,
      inMutuallyExclusiveGroup: true,
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(TogetherRadius.pill),
        child: InkWell(
          onTap: enabled ? onPressed : null,
          borderRadius: BorderRadius.circular(TogetherRadius.pill),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: TogetherSpacing.x16,
                vertical: TogetherSpacing.x8,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (option.icon != null) ...[
                    Icon(option.icon, size: 18, color: foreground),
                    const SizedBox(width: TogetherSpacing.x8),
                  ],
                  Flexible(
                    child: Text(
                      option.label,
                      softWrap: true,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: enabled ? foreground : theme.disabledColor,
                      ),
                    ),
                  ),
                  if (selected) ...[
                    const SizedBox(width: TogetherSpacing.x8),
                    Icon(Icons.check, size: 18, color: foreground),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SelectionSearchField extends StatelessWidget {
  const _SelectionSearchField({
    required this.controller,
    required this.label,
    required this.onChanged,
  });
  final TextEditingController controller;
  final String label;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _FieldLabel(label: label, required: false),
      const SizedBox(height: TogetherSpacing.x8),
      Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: TogetherTextField(
              controller: controller,
              hint: '$label options',
              semanticIcon: TogetherSymbol.search,
              textInputAction: TextInputAction.search,
              onChanged: (_) => onChanged(),
            ),
          ),
          if (controller.text.isNotEmpty)
            IconButton(
              tooltip: 'Clear search',
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              onPressed: () {
                controller.clear();
                onChanged();
              },
              icon: const Icon(Icons.close),
            ),
        ],
      ),
    ],
  );
}

class _InlineSelectionRows extends StatelessWidget {
  const _InlineSelectionRows({
    required this.label,
    required this.options,
    required this.selectedId,
    required this.onChanged,
    required this.required,
    required this.enabled,
    required this.error,
    required this.semanticLabel,
    required this.allowClear,
    required this.validator,
    required this.onValidationError,
  });
  final String label;
  final List<TogetherSelectionOption> options;
  final String? selectedId;
  final ValueChanged<String?> onChanged;
  final bool required;
  final bool enabled;
  final String? error;
  final String? semanticLabel;
  final bool allowClear;
  final String? Function(String? id)? validator;
  final ValueChanged<String>? onValidationError;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _FieldLabel(label: label, required: required),
      for (var index = 0; index < options.length; index++) ...[
        if (index > 0) const SizedBox(height: TogetherSpacing.x4),
        _SelectionRow(
          option: options[index],
          selected: selectedId == options[index].id,
          enabled:
              enabled &&
              (options[index].enabled || selectedId == options[index].id),
          onTap: () {
            final next = allowClear && selectedId == options[index].id
                ? null
                : options[index].id;
            final validationError =
                validator?.call(next) ??
                (required && next == null ? 'Choose an option.' : null);
            if (validationError != null) {
              onValidationError?.call(validationError);
            } else {
              onChanged(next);
            }
          },
          semanticLabel: semanticLabel,
        ),
      ],
      if (error != null) _SelectionError(error: error!),
    ],
  );
}

class _SelectionRow extends StatelessWidget {
  const _SelectionRow({
    required this.option,
    required this.selected,
    required this.enabled,
    required this.onTap,
    this.checkbox = false,
    this.semanticLabel,
  });
  final TogetherSelectionOption option;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;
  final bool checkbox;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<TogetherPalette>()!;
    final unavailable = !option.enabled;
    final selectedAvailable = selected && !unavailable;
    final foreground = unavailable
        ? palette.secondaryText
        : selectedAvailable
        ? TogetherColors.ink
        : theme.colorScheme.onSurface;
    final rowColor = unavailable
        ? theme.colorScheme.surfaceContainerHighest
        : selectedAvailable
        ? TogetherColors.sage
        : Colors.transparent;
    return Semantics(
      key: ValueKey('together-selection-option-${option.id}'),
      label: option.label,
      value: option.description,
      hint: semanticLabel,
      selected: selected,
      enabled: enabled,
      button: true,
      child: Material(
        color: rowColor,
        borderRadius: BorderRadius.circular(TogetherRadius.small),
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(TogetherRadius.small),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              child: Row(
                children: [
                  if (checkbox)
                    _SelectionCheck(
                      key: ValueKey('together-selection-checkbox-${option.id}'),
                      checked: selected,
                      optionEnabled: option.enabled,
                    )
                  else if (option.icon != null)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 12),
                      child: Icon(option.icon, size: 20, color: foreground),
                    ),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          option.label,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: foreground,
                            fontWeight: selectedAvailable
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                        if (option.description != null)
                          Text(
                            option.description!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: palette.secondaryText,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (!checkbox && selected)
                    const Icon(Icons.check_circle, color: TogetherColors.ink),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SelectionCheck extends StatelessWidget {
  const _SelectionCheck({
    super.key,
    required this.checked,
    required this.optionEnabled,
  });
  final bool checked;
  final bool optionEnabled;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(end: 12),
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        // A selected row is already sage. Use the neutral surface in its
        // checkbox so the control remains visibly distinct from that row.
        color: checked
            ? Theme.of(context).colorScheme.surface
            : Colors.transparent,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: Theme.of(context).extension<TogetherPalette>()!.controlOutline,
          width: 1.5,
        ),
      ),
      child: checked
          ? Icon(
              Icons.check,
              size: 18,
              color: optionEnabled
                  ? Theme.of(context).colorScheme.onSurface
                  : Theme.of(context)
                        .extension<TogetherPalette>()!
                        .secondaryText,
            )
          : null,
    ),
  );
}

class _SelectionError extends StatelessWidget {
  const _SelectionError({required this.error});
  final String error;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Text(
      error,
      style: Theme.of(context).textTheme.bodySmall
          ?.copyWith(color: Theme.of(context).colorScheme.error),
    ),
  );
}

class _SelectionEmpty extends StatelessWidget {
  const _SelectionEmpty({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) =>
      Center(child: Text(title, style: Theme.of(context).textTheme.bodyMedium));
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label, required this.required});
  final String label;
  final bool required;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      text: label,
      children: [
        if (required)
          TextSpan(
            text: ' *',
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
      ],
    ),
    style: Theme.of(context).textTheme.labelLarge,
  );
}

TogetherSelectionPresentation _resolvePresentation(
  BuildContext context,
  double width,
  List<TogetherSelectionOption> options,
  TogetherSelectionPresentation requested,
  bool? searchEnabled,
) {
  if (requested != TogetherSelectionPresentation.adaptive) return requested;
  final scale = MediaQuery.textScalerOf(context);
  final direction = Directionality.of(context);
  final style = Theme.of(context).textTheme.labelLarge;
  var totalWidth = 0.0;
  var allShort = options.length <= 5;
  for (final option in options) {
    final painter = TextPainter(
      text: TextSpan(text: option.label, style: style),
      textDirection: direction,
      textScaler: scale,
      maxLines: 2,
    )..layout(maxWidth: width.clamp(1, double.infinity));
    totalWidth += painter.width + 48;
    allShort = allShort && painter.width <= width * .7;
  }
  final fitsTwoRows = totalWidth <= width * 2.2;
  if (allShort && fitsTwoRows) return TogetherSelectionPresentation.chips;
  if (options.length <= 8 &&
      options.every((option) => option.description != null)) {
    return TogetherSelectionPresentation.rows;
  }
  if (options.length <= 7 && totalWidth <= width * 4.0) {
    return TogetherSelectionPresentation.rows;
  }
  return searchEnabled == false
      ? TogetherSelectionPresentation.sheet
      : TogetherSelectionPresentation.searchableSheet;
}

TogetherSelectionOption? _optionById(
  List<TogetherSelectionOption> options,
  String? id,
) {
  if (id == null) return null;
  for (final option in options) {
    if (option.id == id) return option;
  }
  return null;
}

void _assertUniqueIds(List<TogetherSelectionOption> options) {
  assert(() {
    final ids = options.map((option) => option.id).toSet();
    if (ids.length != options.length) {
      throw ArgumentError('Selection option IDs must be unique.');
    }
    return true;
  }());
}
