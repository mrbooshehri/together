import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/application_state.dart';
import '../../app/shell_widgets.dart';
import '../../design_system/design_system.dart';
import '../../domain/activity_definition.dart';
import '../../domain/value_types.dart';
import '../../l10n/app_localizations.dart';
import 'care_activity_providers.dart';
import 'care_activity_details.dart';
import 'care_activity_form.dart';
import 'care_activity_library.dart';
import 'care_personal_data_providers.dart';
import 'care_preferences_model.dart';
import 'cycle_data_providers.dart';

enum ActivityLibraryPresentation { care, general }

/// Care's contextual view over the shared activity-definition library.
class CareActivitiesPage extends ConsumerStatefulWidget {
  const CareActivitiesPage({
    super.key,
    required this.session,
    this.presentation = ActivityLibraryPresentation.care,
    this.onProfile,
    this.onBack,
    this.embedded = false,
    this.personalDataSession,
    this.onOpenReminders,
    this.preferences = const [],
    this.allowCycleContexts = false,
    this.clock,
  });

  final CareActivitySession session;
  final ActivityLibraryPresentation presentation;
  final VoidCallback? onProfile;
  final VoidCallback? onBack;
  final bool embedded;
  final CareApplicationSession? personalDataSession;
  final VoidCallback? onOpenReminders;
  final List<CarePreference> preferences;
  final bool allowCycleContexts;
  final DateTime Function()? clock;

  @override
  ConsumerState<CareActivitiesPage> createState() => _CareActivitiesPageState();
}

class _CareActivitiesPageState extends ConsumerState<CareActivitiesPage> {
  ActivityGeneralCategory? selectedGeneralCategory;
  ActivityCategory? selectedCareCategory;
  final Map<ActivityCategory, GlobalKey> _categoryFilterKeys = {
    for (final category in ActivityCategory.values) category: GlobalKey(),
  };
  final Map<ActivityGeneralCategory, GlobalKey> _generalFilterKeys = {
    for (final category in ActivityGeneralCategory.values)
      category: GlobalKey(),
  };

  Future<void> _showActivityForm({
    ActivityDefinition? activity,
    ActivityDefinition? duplicateDraft,
    ActivityCategory? initialCategory,
    ActivityGeneralCategory? initialGeneralCategory,
  }) async {
    final currentActivities = _currentActivities;
    final saved = await showTogetherModal<ActivityDefinition>(
      context,
      (_) => CareActivityForm(
        activity: activity,
        duplicateDraft: duplicateDraft,
        generalLibrary:
            widget.presentation == ActivityLibraryPresentation.general,
        initialCategory:
            widget.presentation == ActivityLibraryPresentation.general
            ? initialCategory
            : initialCategory ?? selectedCareCategory,
        initialGeneralCategory:
            widget.presentation == ActivityLibraryPresentation.general
            ? initialGeneralCategory ?? selectedGeneralCategory
            : initialGeneralCategory ?? ActivityGeneralCategory.care,
        existingIds: currentActivities.map((item) => item.id).toSet(),
        onSave: (value, {required isNew}) => ref
            .read(careActivityCommandsProvider(widget.session))
            .save(value, isNew: isNew),
      ),
      isDismissible: false,
      enableDrag: false,
    );
    if (saved != null && mounted) {
      setState(() {
        selectedGeneralCategory = saved.generalCategory;
        selectedCareCategory = saved.category;
      });
      await WidgetsBinding.instance.endOfFrame;
      final savedFilterKey =
          widget.presentation == ActivityLibraryPresentation.general
          ? saved.generalCategory == null
                ? null
                : _generalFilterKeys[saved.generalCategory]
          : saved.category == null
          ? null
          : _categoryFilterKeys[saved.category];
      final filterContext = savedFilterKey?.currentContext;
      if (filterContext != null && filterContext.mounted) {
        await Scrollable.ensureVisible(
          filterContext,
          alignment: 0.5,
          duration: const Duration(milliseconds: 180),
        );
      }
    }
  }

  List<ActivityDefinition> get _currentActivities =>
      ref.read(careActivityDefinitionsProvider(widget.session)).value ??
      widget.session.activities;

  Future<void> _showActivityDetails(
    ActivityDefinition activity, {
    required List<CarePreference> preferences,
    required bool allowCycleContexts,
  }) async {
    final action = await showTogetherModal<String>(
      context,
      (_) => CareActivityDetailsSheet(
        activity: activity,
        onOpenReminders: widget.onOpenReminders,
        applicablePreferences: preferencesForCareActivity(
          activity: activity,
          preferences: preferences,
          now: (widget.clock ?? DateTime.now)(),
          allowCycleContexts: allowCycleContexts,
        ),
        onAvailabilityChanged: (available) =>
            unawaited(_setPlanningAvailable(activity, available)),
      ),
    );
    if (!mounted) return;
    switch (action) {
      case 'edit':
        final latest = _currentActivities
            .where((item) => item.id == activity.id)
            .firstOrNull;
        if (latest != null) await _showActivityForm(activity: latest);
        return;
      case 'open_reminders':
        widget.onOpenReminders?.call();
        return;
      case 'duplicate':
        await _showActivityForm(duplicateDraft: activity);
        return;
      case 'delete':
        final confirmed = await showTogetherModal<bool>(
          context,
          (_) => CareActivityDeleteConfirmationSheet(
            activityName: activity.name,
            generalLibrary:
                widget.presentation == ActivityLibraryPresentation.general,
          ),
        );
        if (confirmed == true && mounted) {
          try {
            await ref
                .read(careActivityCommandsProvider(widget.session))
                .delete(activity.id);
          } catch (_) {
            if (mounted) _showMutationError();
          }
        }
        return;
      default:
        return;
    }
  }

  Future<void> _setPlanningAvailable(
    ActivityDefinition activity,
    bool available,
  ) async {
    try {
      await ref
          .read(careActivityCommandsProvider(widget.session))
          .setPlanningAvailable(activity.id, available);
    } catch (_) {
      if (mounted) _showMutationError();
    }
  }

  void _showMutationError() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Could not update the activity. Try again.'),
      ),
    );
  }

  void _selectCategory(ActivityCategory? category) {
    setState(() => selectedCareCategory = category);
  }

  void _selectGeneralCategory(ActivityGeneralCategory? category) {
    setState(() => selectedGeneralCategory = category);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppLocalizations.of(context)!;
    final isGeneral =
        widget.presentation == ActivityLibraryPresentation.general;
    final activityState = ref.watch(
      careActivityDefinitionsProvider(widget.session),
    );
    final personalDataSession = widget.personalDataSession;
    final preferences = personalDataSession == null
        ? widget.preferences
        : ref
                  .watch(carePreferenceItemsProvider(personalDataSession))
                  .asData
                  ?.value ??
              widget.preferences;
    final cycle = personalDataSession == null
        ? null
        : ref
              .watch(cycleFeatureStateProvider(personalDataSession))
              .asData
              ?.value
              .session;
    final allowCycleContexts = personalDataSession == null
        ? widget.allowCycleContexts
        : cycle?.enabled == true &&
              cycle?.consent == true &&
              cycle?.hidden == false;
    final definitions = activityState.value ?? const <ActivityDefinition>[];
    final allActivities = isGeneral
        ? definitions
        : definitions.where(_isCareActivity).toList(growable: false);
    final selected = isGeneral ? selectedGeneralCategory : selectedCareCategory;
    final activities = isGeneral
        ? selectedGeneralCategory == null
              ? allActivities
              : allActivities
                    .where(
                      (activity) =>
                          activity.generalCategory == selectedGeneralCategory,
                    )
                    .toList(growable: false)
        : selectedCareCategory == null
        ? allActivities
        : allActivities
              .where((activity) => activity.category == selectedCareCategory)
              .toList(growable: false);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          key: const PageStorageKey<String>('care-activities-library'),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(24, 12, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!widget.embedded) ...[
                  TogetherSecondaryPageHeader(
                    onBack: widget.onBack ?? () => Navigator.pop(context),
                    onProfile: widget.onProfile,
                  ),
                  const SizedBox(height: TogetherSpacing.x24),
                  Text(
                    isGeneral
                        ? strings.generalActivityLibraryTitle
                        : strings.careActivitiesTitle,
                    style: theme.textTheme.displayLarge,
                  ),
                  const SizedBox(height: TogetherSpacing.x8),
                  Text(
                    isGeneral
                        ? strings.generalActivityLibrarySubtitle
                        : strings.careActivitiesDescription,
                  ),
                  const SizedBox(height: TogetherSpacing.x24),
                ],
                _LibrarySummary(activities: allActivities, general: isGeneral),
                const SizedBox(height: TogetherSpacing.x24),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final title = Text(
                      strings.careActivitiesSection,
                      style: theme.textTheme.headlineSmall,
                    );
                    final add = TogetherAddButton(
                      key: const ValueKey('activity-add'),
                      label: strings.careActivitiesAdd,
                      onPressed: () => _showActivityForm(
                        initialCategory: isGeneral
                            ? null
                            : selectedCareCategory,
                        initialGeneralCategory: isGeneral
                            ? selectedGeneralCategory
                            : ActivityGeneralCategory.care,
                      ),
                    );
                    if (constraints.maxWidth < 390 ||
                        MediaQuery.textScalerOf(context).scale(14) > 18) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          title,
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: add,
                          ),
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
                          selected: selected == null,
                          maxWidth: constraints.maxWidth,
                          onPressed: () => isGeneral
                              ? _selectGeneralCategory(null)
                              : _selectCategory(null),
                        ),
                        if (isGeneral)
                          for (final category
                              in ActivityGeneralCategory.values) ...[
                            const SizedBox(width: TogetherSpacing.x8),
                            KeyedSubtree(
                              key: ValueKey(
                                'general-activity-filter-${category.name}',
                              ),
                              child: KeyedSubtree(
                                key: _generalFilterKeys[category],
                                child: TogetherFilterPill(
                                  visualKey: ValueKey(
                                    'activity-filter-chip-${category.label(strings)}',
                                  ),
                                  label: category.label(strings),
                                  selected: selectedGeneralCategory == category,
                                  maxWidth: constraints.maxWidth,
                                  onPressed: () =>
                                      _selectGeneralCategory(category),
                                ),
                              ),
                            ),
                          ],
                        if (!isGeneral)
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
                                  selected: selectedCareCategory == category,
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
                if (activityState.hasError)
                  _ActivityLibraryError(
                    onRetry: () => ref.invalidate(
                      careActivityDefinitionsProvider(widget.session),
                    ),
                  )
                else if (activityState.isLoading && !activityState.hasValue)
                  const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (allActivities.isEmpty)
                  TogetherEmptyState(
                    icon: Icons.favorite_border_rounded,
                    title: strings.careActivitiesEmptyTitle,
                    description: strings.careActivitiesEmptyDescription,
                    action: FilledButton.icon(
                      key: const ValueKey('activity-add-first'),
                      onPressed: () => _showActivityForm(
                        initialCategory: isGeneral
                            ? null
                            : selectedCareCategory,
                        initialGeneralCategory: isGeneral
                            ? selectedGeneralCategory
                            : ActivityGeneralCategory.care,
                      ),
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
                      onPressed: () => isGeneral
                          ? _selectGeneralCategory(null)
                          : _selectCategory(null),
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
                      key: ValueKey(
                        'activity-card-${activities[index].id.value}',
                      ),
                      activity: activities[index],
                      general: isGeneral,
                      onTap: () => _showActivityDetails(
                        activities[index],
                        preferences: preferences,
                        allowCycleContexts: allowCycleContexts,
                      ),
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

  bool _isCareActivity(ActivityDefinition activity) =>
      activity.generalCategory == ActivityGeneralCategory.care ||
      activity.careCategory != null ||
      activity.contextCodes.any(
        (code) =>
            code == ActivityContextCode.everydayCare ||
            code == ActivityContextCode.periodPreparation ||
            code == ActivityContextCode.duringRecordedPeriod,
      );
}

class _ActivityLibraryError extends StatelessWidget {
  const _ActivityLibraryError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => TogetherEmptyState(
    icon: Icons.error_outline_rounded,
    title: 'Activities are unavailable right now.',
    description: 'Your activity definitions have not been changed.',
    action: TextButton.icon(
      onPressed: onRetry,
      icon: const Icon(Icons.refresh_rounded),
      label: const Text('Try again'),
    ),
  );
}

class _LibrarySummary extends StatelessWidget {
  const _LibrarySummary({required this.activities, required this.general});
  final List<ActivityDefinition> activities;
  final bool general;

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
                  general
                      ? strings.generalActivityLibrarySummaryTitle
                      : strings.careLibraryTitle,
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
                  value: activities.length,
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
                  value: activities
                      .where((activity) => activity.planningAvailable)
                      .length,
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

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({
    super.key,
    required this.activity,
    required this.general,
    required this.onTap,
  });
  final ActivityDefinition activity;
  final bool general;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppLocalizations.of(context)!;
    final palette = theme.extension<TogetherPalette>()!;
    final (icon, tileColor) = switch (activity.generalCategory) {
      ActivityGeneralCategory.communication => (
        Icons.chat_bubble_outline_rounded,
        TogetherColors.blue,
      ),
      ActivityGeneralCategory.romance => (
        Icons.favorite_border_rounded,
        TogetherColors.sage,
      ),
      ActivityGeneralCategory.qualityTime => (
        Icons.schedule_outlined,
        TogetherColors.blue,
      ),
      ActivityGeneralCategory.care => (
        Icons.volunteer_activism_outlined,
        TogetherColors.sage,
      ),
      ActivityGeneralCategory.surprises => (
        Icons.card_giftcard_outlined,
        TogetherColors.cream,
      ),
      ActivityGeneralCategory.occasionPreparation => (
        Icons.calendar_month_outlined,
        TogetherColors.cream,
      ),
      null => (Icons.favorite_border_rounded, TogetherColors.sage),
    };
    final categoryLabel = general
        ? activity.generalCategory?.label(strings) ??
              strings.generalActivityUnclassified
        : activity.category?.label(strings) ??
              activity.generalCategory?.label(strings) ??
              strings.generalActivityUnclassified;
    final supportingValues = <String>[
      ?activity.personalNotes,
      if (activity.requiresPreparation) ?activity.preparationNotes,
    ];
    final contexts = CareContext.values
        .where(
          (context) =>
              activity.contextCodes.contains(contextCodeForCare(context)),
        )
        .toList(growable: false);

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
                      Text(
                        activity.name,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: TogetherColors.ink,
                        ),
                      ),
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
              _ContextPill(
                key: const ValueKey('activity-category-meta'),
                label: categoryLabel,
              ),
              for (final context in contexts)
                _ContextPill(label: context.label(strings)),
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
  const _ContextPill({super.key, required this.label});
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 32),
    padding: const EdgeInsetsDirectional.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: TogetherColors.canvas,
      borderRadius: BorderRadius.circular(TogetherRadius.pill),
    ),
    child: Text(
      label,
      style: Theme.of(context).textTheme.bodySmall
          ?.copyWith(color: TogetherColors.ink),
    ),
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

extension on ActivityGeneralCategory {
  String label(AppLocalizations strings) => switch (this) {
    ActivityGeneralCategory.communication =>
      strings.generalActivityCategoryCommunication,
    ActivityGeneralCategory.romance => strings.generalActivityCategoryRomance,
    ActivityGeneralCategory.qualityTime =>
      strings.generalActivityCategoryQualityTime,
    ActivityGeneralCategory.care => strings.generalActivityCategoryCare,
    ActivityGeneralCategory.surprises =>
      strings.generalActivityCategorySurprises,
    ActivityGeneralCategory.occasionPreparation =>
      strings.generalActivityCategoryOccasionPreparation,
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
