import 'package:flutter/material.dart';

import '../../app/shell_widgets.dart';
import '../../design_system/design_system.dart';
import '../../domain/activity_definition.dart';
import '../../domain/value_types.dart';
import '../../l10n/app_localizations.dart';
import 'care_activity_details.dart';
import 'care_activity_form.dart';
import 'care_activity_library.dart';

/// Secondary, session-backed library of the user's Care activity definitions.
class CareActivitiesPage extends StatefulWidget {
  const CareActivitiesPage({super.key, required this.session});

  final CareActivitySession session;

  @override
  State<CareActivitiesPage> createState() => _CareActivitiesPageState();
}

class _CareActivitiesPageState extends State<CareActivitiesPage> {
  ActivityCategory? selectedCategory;
  final Map<ActivityCategory, GlobalKey> _categoryFilterKeys = {
    for (final category in ActivityCategory.values) category: GlobalKey(),
  };

  Future<void> _showActivityForm({
    ActivityDefinition? activity,
    ActivityDefinition? duplicateDraft,
    ActivityCategory? initialCategory,
  }) async {
    final saved = await showTogetherModal<ActivityDefinition>(
      context,
      (_) => CareActivityForm(
        session: widget.session,
        activity: activity,
        duplicateDraft: duplicateDraft,
        initialCategory: initialCategory ?? selectedCategory,
      ),
      isDismissible: false,
      enableDrag: false,
    );
    if (saved != null && mounted) {
      setState(() => selectedCategory = saved.category);
      await WidgetsBinding.instance.endOfFrame;
      final filterContext = _categoryFilterKeys[saved.category]?.currentContext;
      if (filterContext != null && filterContext.mounted) {
        await Scrollable.ensureVisible(
          filterContext,
          alignment: 0.5,
          duration: const Duration(milliseconds: 180),
        );
      }
    }
  }

  String _newDuplicateId(DateTime now) {
    final generator = SecureUuidV4Generator();
    var candidate = generator.next().toString();
    while (widget.session.activities.any(
      (item) => item.id.toString() == candidate,
    )) {
      candidate = generator.next().toString();
    }
    return candidate;
  }

  Future<void> _showActivityDetails(ActivityDefinition activity) async {
    final action = await showTogetherModal<String>(
      context,
      (_) => CareActivityDetailsSheet(
        activity: activity,
        onAvailabilityChanged: (available) {
          final changed = widget.session.setPlanningAvailable(
            activity.id.toString(),
            available,
            now: DateTime.now(),
          );
          if (changed && mounted) setState(() {});
        },
      ),
    );
    if (!mounted) return;
    switch (action) {
      case 'edit':
        final latest = widget.session.activities
            .where((item) => item.id == activity.id)
            .firstOrNull;
        if (latest != null) await _showActivityForm(activity: latest);
        return;
      case 'duplicate':
        final now = DateTime.now();
        final draft = widget.session.duplicateDraft(
          activity.id.toString(),
          newId: _newDuplicateId(now),
          now: now,
        );
        if (draft != null) await _showActivityForm(duplicateDraft: draft);
        return;
      case 'delete':
        final confirmed = await showTogetherModal<bool>(
          context,
          (_) =>
              CareActivityDeleteConfirmationSheet(activityName: activity.name),
        );
        if (confirmed == true && mounted) {
          setState(() {
            widget.session.remove(activity.id.toString());
          });
        }
        return;
      default:
        return;
    }
  }

  void _selectCategory(ActivityCategory? category) {
    setState(() => selectedCategory = category);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppLocalizations.of(context)!;
    final activities = widget.session.filterByCategory(selectedCategory);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          key: const PageStorageKey<String>('care-activities-library'),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(24, 12, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _SecondaryHeader(onBack: () => Navigator.pop(context)),
                const SizedBox(height: TogetherSpacing.x24),
                Text(
                  strings.careActivitiesTitle,
                  style: theme.textTheme.displayLarge,
                ),
                const SizedBox(height: TogetherSpacing.x8),
                Text(strings.careActivitiesDescription),
                const SizedBox(height: TogetherSpacing.x24),
                _LibrarySummary(session: widget.session),
                const SizedBox(height: TogetherSpacing.x24),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: TogetherSpacing.x12,
                  children: [
                    Text(
                      strings.careActivitiesSection,
                      style: theme.textTheme.headlineSmall,
                    ),
                    _AddPill(
                      key: const ValueKey('activity-add'),
                      onPressed: () =>
                          _showActivityForm(initialCategory: selectedCategory),
                    ),
                  ],
                ),
                const SizedBox(height: TogetherSpacing.x12),
                LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    key: const ValueKey('activity-category-filters-scroll'),
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        TogetherFilterPill(
                          key: const ValueKey('activity-filter-all'),
                          visualKey: const ValueKey('activity-filter-chip-All'),
                          label: strings.careActivitiesAll,
                          selected: selectedCategory == null,
                          maxWidth: constraints.maxWidth,
                          onPressed: () => _selectCategory(null),
                        ),
                        for (final category in ActivityCategory.values) ...[
                          const SizedBox(width: TogetherSpacing.x8),
                          KeyedSubtree(
                            key: ValueKey('activity-filter-${category.name}'),
                            child: KeyedSubtree(
                              key: _categoryFilterKeys[category],
                              child: TogetherFilterPill(
                                visualKey: ValueKey(
                                  'activity-filter-chip-${category.label(strings)}',
                                ),
                                label: category.label(strings),
                                selected: selectedCategory == category,
                                maxWidth: constraints.maxWidth,
                                onPressed: () => _selectCategory(category),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: TogetherSpacing.x16),
                if (widget.session.totalCount == 0)
                  TogetherEmptyState(
                    icon: Icons.favorite_border_rounded,
                    title: strings.careActivitiesEmptyTitle,
                    description: strings.careActivitiesEmptyDescription,
                    action: FilledButton.icon(
                      key: const ValueKey('activity-add-first'),
                      onPressed: () =>
                          _showActivityForm(initialCategory: selectedCategory),
                      icon: const Icon(Icons.add_rounded),
                      label: Text(strings.careActivitiesAddFirst),
                    ),
                  )
                else if (activities.isEmpty)
                  TogetherEmptyState(
                    icon: Icons.filter_alt_off_outlined,
                    title: strings.careActivitiesFilteredEmpty,
                    description: strings.careActivitiesFilteredEmptyDescription,
                    action: TextButton.icon(
                      onPressed: () => _selectCategory(null),
                      icon: const Icon(Icons.grid_view_rounded),
                      label: Text(strings.careActivitiesViewAll),
                    ),
                  ),
                for (var index = 0; index < activities.length; index++) ...[
                  if (index == 0) const SizedBox(height: TogetherSpacing.x16),
                  Padding(
                    padding: EdgeInsetsDirectional.only(
                      bottom: index == activities.length - 1
                          ? 0
                          : TogetherSpacing.x12,
                    ),
                    child: _ActivityCard(
                      activity: activities[index],
                      onTap: () => _showActivityDetails(activities[index]),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SecondaryHeader extends StatelessWidget {
  const _SecondaryHeader({required this.onBack});
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      IconButton(
        tooltip: AppLocalizations.of(context)!.back,
        onPressed: onBack,
        icon: const Icon(Icons.arrow_back_rounded),
      ),
      Expanded(
        child: Text('together.', style: Theme.of(context).textTheme.titleLarge),
      ),
    ],
  );
}

class _LibrarySummary extends StatelessWidget {
  const _LibrarySummary({required this.session});
  final CareActivitySession session;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return TogetherGradientCard(
      gradient: TogetherGradient.care,
      padding: const EdgeInsets.all(TogetherSpacing.card),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  strings.careLibraryTitle,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: TogetherColors.ink,
                  ),
                ),
              ),
              const Icon(Icons.handshake_outlined),
            ],
          ),
          const SizedBox(height: TogetherSpacing.x12),
          Text(
            strings.careLibraryHeadline,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: TogetherColors.ink,
            ),
          ),
          const SizedBox(height: TogetherSpacing.x4),
          Text(strings.careLibraryDescription),
          const SizedBox(height: TogetherSpacing.x16),
          Divider(color: TogetherColors.ink.withValues(alpha: .18), height: 1),
          const SizedBox(height: TogetherSpacing.x16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _Metric(
                  value: session.totalCount,
                  label: strings.careLibrarySaved,
                ),
              ),
              Container(
                width: 1,
                height: 48,
                margin: const EdgeInsetsDirectional.symmetric(horizontal: 12),
                color: TogetherColors.ink.withValues(alpha: .18),
              ),
              Expanded(
                child: _Metric(
                  value: session.planningAvailableCount,
                  label: strings.careLibraryAvailable,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.value, required this.label});
  final int value;
  final String label;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        '$value',
        style: Theme.of(context).textTheme.headlineLarge
            ?.copyWith(color: TogetherColors.ink, fontWeight: FontWeight.w700),
      ),
      Text(
        label,
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: TogetherColors.ink.withValues(alpha: .72)),
      ),
    ],
  );
}

class _AddPill extends StatelessWidget {
  const _AddPill({super.key, required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Semantics(
      button: true,
      label: strings.careActivitiesAdd,
      child: SizedBox(
        height: 48,
        child: Center(
          widthFactor: 1,
          child: Material(
            color: TogetherColors.sage,
            borderRadius: BorderRadius.circular(TogetherRadius.pill),
            child: InkWell(
              onTap: onPressed,
              borderRadius: BorderRadius.circular(TogetherRadius.pill),
              child: SizedBox(
                height: 32,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.add_rounded,
                        size: 16,
                        color: TogetherColors.ink,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        strings.careActivitiesAdd,
                        style: const TextStyle(color: TogetherColors.ink),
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

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({required this.activity, required this.onTap});
  final ActivityDefinition activity;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppLocalizations.of(context)!;
    final palette = theme.extension<TogetherPalette>()!;
    final (icon, tileColor) = switch (activity.category) {
      ActivityCategory.comfort => (
        Icons.favorite_border_rounded,
        TogetherColors.sage,
      ),
      ActivityCategory.practicalHelp => (
        Icons.volunteer_activism_outlined,
        TogetherColors.blue,
      ),
      ActivityCategory.preparation => (
        Icons.calendar_month_outlined,
        TogetherColors.cream,
      ),
      ActivityCategory.qualityTime => (
        Icons.schedule_outlined,
        TogetherColors.blue,
      ),
      ActivityCategory.personalGestures => (
        Icons.front_hand_outlined,
        TogetherColors.sage,
      ),
    };
    final supportingValues = <String>[
      ?activity.personalNotes,
      if (activity.requiresPreparation) ?activity.preparationNotes,
    ];

    return TogetherCard(
      padding: const EdgeInsets.all(TogetherSpacing.x16),
      prominent: true,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: tileColor,
                  borderRadius: BorderRadius.circular(TogetherRadius.small),
                ),
                child: Icon(icon, color: TogetherColors.ink),
              ),
              const SizedBox(width: TogetherSpacing.x12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(activity.name, style: theme.textTheme.titleLarge),
                      for (final value in supportingValues) ...[
                        const SizedBox(height: TogetherSpacing.x4),
                        Text(
                          value,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: palette.secondaryText,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(width: TogetherSpacing.x4),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
          const SizedBox(height: TogetherSpacing.x12),
          Divider(color: palette.border, height: 1),
          const SizedBox(height: TogetherSpacing.x12),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: TogetherSpacing.x8,
            runSpacing: TogetherSpacing.x8,
            children: [
              _ContextPill(label: activity.context.label(strings)),
              if (activity.estimatedDurationMinutes case final minutes?)
                _ActivityDurationLabel(minutes: minutes),
              _AvailabilityLabel(available: activity.planningAvailable),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActivityDurationLabel extends StatelessWidget {
  const _ActivityDurationLabel({required this.minutes});

  final int minutes;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(
        Icons.schedule_outlined,
        key: const ValueKey('activity-duration-icon'),
        size: 16,
        color: Theme.of(context).extension<TogetherPalette>()!.secondaryText,
      ),
      const SizedBox(width: 4),
      Text(
        AppLocalizations.of(context)!.careActivityDuration(minutes),
        key: const ValueKey('activity-duration-meta'),
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Theme.of(context).extension<TogetherPalette>()!.secondaryText,
        ),
      ),
    ],
  );
}

class _ContextPill extends StatelessWidget {
  const _ContextPill({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 32),
    padding: const EdgeInsetsDirectional.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(TogetherRadius.pill),
    ),
    child: Text(label, style: Theme.of(context).textTheme.bodySmall),
  );
}

class _AvailabilityLabel extends StatelessWidget {
  const _AvailabilityLabel({required this.available});
  final bool available;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final color = available
        ? (theme.brightness == Brightness.dark
              ? TogetherColors.sage
              : TogetherColors.success)
        : theme.extension<TogetherPalette>()!.secondaryText;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          available
              ? strings.careActivityAvailable
              : strings.careActivityPaused,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: color),
        ),
      ],
    );
  }
}

extension on ActivityCategory {
  String label(AppLocalizations strings) => switch (this) {
    ActivityCategory.comfort => strings.careActivityComfort,
    ActivityCategory.practicalHelp => strings.careActivityPracticalHelp,
    ActivityCategory.preparation => strings.careActivityPreparation,
    ActivityCategory.qualityTime => strings.careActivityQualityTime,
    ActivityCategory.personalGestures => strings.careActivityPersonalGestures,
  };
}

extension on CareContext {
  String label(AppLocalizations strings) => switch (this) {
    CareContext.anyTime => strings.careActivityContextAnyTime,
    CareContext.everydayCare => strings.careActivityContextEveryday,
    CareContext.periodPreparation => strings.careActivityContextPreparation,
    CareContext.duringRecordedPeriod =>
      strings.careActivityContextRecordedPeriod,
  };
}
