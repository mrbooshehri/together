import 'package:flutter/material.dart';

import '../../design_system/design_system.dart';
import '../../domain/activity_definition.dart';
import '../../domain/value_types.dart';
import '../../l10n/app_localizations.dart';
import 'care_activity_adapter.dart';

/// Editorial read-only activity details with session-driven availability.
class CareActivityDetailsSheet extends StatefulWidget {
  const CareActivityDetailsSheet({
    super.key,
    required this.activity,
    required this.onAvailabilityChanged,
  });

  final ActivityDefinition activity;
  final ValueChanged<bool> onAvailabilityChanged;

  @override
  State<CareActivityDetailsSheet> createState() =>
      _CareActivityDetailsSheetState();
}

class _CareActivityDetailsSheetState extends State<CareActivityDetailsSheet> {
  late bool _available = widget.activity.planningAvailable;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppLocalizations.of(context)!;
    final palette = theme.extension<TogetherPalette>()!;
    final category = widget.activity.category;
    final activity = widget.activity;
    final categoryLabel =
        category?.label(strings) ??
        activity.generalCategory?.label(strings) ??
        strings.generalActivityUnclassified;
    final applicableContexts = CareContext.values
        .where(
          (context) =>
              activity.contextCodes.contains(contextCodeForCare(context)),
        )
        .map((context) => context.label(strings))
        .join(', ');
    final secondary = palette.secondaryText;
    final statusColor = _available
        ? (theme.brightness == Brightness.dark
              ? TogetherColors.sage
              : TogetherColors.success)
        : secondary;

    Widget metadataRow(IconData icon, String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: secondary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(color: secondary),
                ),
                const SizedBox(height: 2),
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

    return LayoutBuilder(
      builder: (context, constraints) => ConstrainedBox(
        constraints: BoxConstraints(maxHeight: constraints.maxHeight),
        child: Material(
          key: const ValueKey('activity-details-sheet'),
          color: theme.colorScheme.surface,
          surfaceTintColor: Colors.transparent,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
          clipBehavior: Clip.antiAlias,
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 40),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: _categoryColor(category),
                              borderRadius: BorderRadius.circular(
                                TogetherRadius.pill,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _categoryIcon(category),
                                  size: 18,
                                  color: TogetherColors.ink,
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    categoryLabel,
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
                        key: const ValueKey('activity-details-close'),
                        tooltip: strings.close,
                        style: IconButton.styleFrom(
                          minimumSize: const Size(48, 48),
                          backgroundColor:
                              theme.colorScheme.surfaceContainerHighest,
                        ),
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    activity.name,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 36),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(
                          TogetherRadius.pill,
                        ),
                      ),
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        children: [
                          Icon(
                            _available
                                ? Icons.check_circle_outline_rounded
                                : Icons.pause_circle_outline_rounded,
                            size: 18,
                            color: statusColor,
                          ),
                          Text(
                            _available
                                ? strings.careActivityAvailableStatus
                                : strings.careActivityPaused,
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: statusColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    key: const ValueKey('activity-details-metadata'),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      children: [
                        metadataRow(
                          Icons.tune_rounded,
                          strings.careActivityContextLabel,
                          applicableContexts,
                        ),
                        if (activity.estimatedDurationMinutes
                            case final minutes?) ...[
                          Divider(color: palette.border, height: 1),
                          metadataRow(
                            Icons.schedule_outlined,
                            strings.careActivityDurationLabel,
                            strings.careActivityDuration(minutes),
                          ),
                        ],
                        Divider(color: palette.border, height: 1),
                        metadataRow(
                          Icons.checklist_outlined,
                          strings.careActivityPreparationStatus,
                          activity.requiresPreparation
                              ? strings.careActivityPreparationTitle
                              : strings.careActivityNoPreparation,
                        ),
                      ],
                    ),
                  ),
                  if (activity.personalNotes?.trim().isNotEmpty ?? false) ...[
                    const SizedBox(height: 20),
                    _NotesSection(
                      title: strings.careActivityPersonalNotes,
                      text: activity.personalNotes!,
                    ),
                  ],
                  if (activity.requiresPreparation &&
                      (activity.preparationNotes?.trim().isNotEmpty ??
                          false)) ...[
                    const SizedBox(height: 16),
                    _NotesSection(
                      title: strings.careActivityPreparationNotes,
                      text: activity.preparationNotes!,
                    ),
                  ],
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const ValueKey('activity-detail-edit'),
                      onPressed: () => Navigator.pop(context, 'edit'),
                      icon: const Icon(Icons.edit_outlined),
                      label: Text(strings.careActivityEdit),
                    ),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    key: ValueKey(
                      _available
                          ? 'activity-detail-pause'
                          : 'activity-detail-resume',
                    ),
                    onPressed: () {
                      final next = !_available;
                      widget.onAvailabilityChanged(next);
                      setState(() => _available = next);
                    },
                    icon: Icon(
                      _available
                          ? Icons.pause_circle_outline_rounded
                          : Icons.play_circle_outline_rounded,
                    ),
                    label: Text(
                      _available
                          ? strings.careActivityPause
                          : strings.careActivityResume,
                    ),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    key: const ValueKey('activity-detail-duplicate'),
                    onPressed: () => Navigator.pop(context, 'duplicate'),
                    icon: const Icon(Icons.copy_outlined),
                    label: Text(strings.careActivityDuplicate),
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    key: const ValueKey('activity-detail-delete'),
                    onPressed: () => Navigator.pop(context, 'delete'),
                    style: TextButton.styleFrom(
                      foregroundColor: theme.colorScheme.error,
                      minimumSize: const Size.fromHeight(48),
                    ),
                    icon: const Icon(Icons.delete_outline_rounded),
                    label: Text(strings.careActivityDelete),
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

/// Destructive confirmation sheet for removing one saved activity.
class CareActivityDeleteConfirmationSheet extends StatelessWidget {
  const CareActivityDeleteConfirmationSheet({
    super.key,
    required this.activityName,
    this.generalLibrary = false,
  });

  final String activityName;
  final bool generalLibrary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppLocalizations.of(context)!;
    return Material(
      key: const ValueKey('activity-delete-confirmation'),
      color: theme.colorScheme.surface,
      surfaceTintColor: Colors.transparent,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                strings.careActivityDeleteTitle,
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              Text(
                generalLibrary
                    ? strings.generalActivityDeleteDescription(activityName)
                    : strings.careActivityDeleteDescription(activityName),
              ),
              const SizedBox(height: 24),
              LayoutBuilder(
                builder: (context, constraints) {
                  final cancel = OutlinedButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: Text(strings.careActivityCancel),
                  );
                  final delete = FilledButton(
                    key: const ValueKey('activity-delete-confirm'),
                    style: FilledButton.styleFrom(
                      backgroundColor: theme.colorScheme.error,
                      foregroundColor: theme.colorScheme.onError,
                    ),
                    onPressed: () => Navigator.pop(context, true),
                    child: Text(strings.careActivityDelete),
                  );
                  if (constraints.maxWidth < 360 ||
                      MediaQuery.textScalerOf(context).scale(14) > 18) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [cancel, const SizedBox(height: 8), delete],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: cancel),
                      const SizedBox(width: 12),
                      Expanded(child: delete),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotesSection extends StatelessWidget {
  const _NotesSection({required this.title, required this.text});

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = theme.extension<TogetherPalette>()!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: palette.secondaryText,
            ),
          ),
        ),
      ],
    );
  }
}

IconData _categoryIcon(ActivityCategory? category) => switch (category) {
  null => Icons.favorite_border_rounded,
  ActivityCategory.comfort => Icons.favorite_border_rounded,
  ActivityCategory.practicalHelp => Icons.volunteer_activism_outlined,
  ActivityCategory.preparation => Icons.calendar_month_outlined,
  ActivityCategory.qualityTime => Icons.schedule_outlined,
  ActivityCategory.personalGestures => Icons.front_hand_outlined,
};

Color _categoryColor(ActivityCategory? category) => switch (category) {
  null => TogetherColors.sage,
  ActivityCategory.comfort => TogetherColors.sage,
  ActivityCategory.practicalHelp => TogetherColors.blue,
  ActivityCategory.preparation => TogetherColors.cream,
  ActivityCategory.qualityTime => TogetherColors.blue,
  ActivityCategory.personalGestures => TogetherColors.sage,
};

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
