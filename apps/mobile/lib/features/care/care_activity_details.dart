import 'package:flutter/material.dart';

import '../../design_system/design_system.dart';
import '../../domain/activity_definition.dart';
import '../../domain/value_types.dart';
import '../../l10n/app_localizations.dart';
import 'care_activity_adapter.dart';
import 'care_preferences_model.dart';

/// Editorial read-only activity details with session-driven availability.
class CareActivityDetailsSheet extends StatefulWidget {
  const CareActivityDetailsSheet({
    super.key,
    required this.activity,
    required this.onAvailabilityChanged,
    this.onOpenReminders,
    this.applicablePreferences = const [],
  });

  final ActivityDefinition activity;
  final ValueChanged<bool> onAvailabilityChanged;
  final VoidCallback? onOpenReminders;
  final List<CarePreference> applicablePreferences;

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
    final activity = widget.activity;
    final careCategory = activity.category;
    final generalCategory = activity.generalCategory;
    final generalCategoryLabel =
        generalCategory?.label(strings) ?? strings.generalActivityUnclassified;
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

    Widget secondaryActions() => LayoutBuilder(
      builder: (context, constraints) {
        final pause = OutlinedButton.icon(
          key: ValueKey(
            _available ? 'activity-detail-pause' : 'activity-detail-resume',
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
            _available ? strings.careActivityPause : strings.careActivityResume,
          ),
        );
        final duplicate = OutlinedButton.icon(
          key: const ValueKey('activity-detail-duplicate'),
          onPressed: () => Navigator.pop(context, 'duplicate'),
          icon: const Icon(Icons.copy_outlined),
          label: Text(strings.careActivityDuplicate),
        );
        if (constraints.maxWidth < 360 ||
            MediaQuery.textScalerOf(context).scale(14) > 18) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [pause, const SizedBox(height: 8), duplicate],
          );
        }
        return Row(
          children: [
            Expanded(child: pause),
            const SizedBox(width: 8),
            Expanded(child: duplicate),
          ],
        );
      },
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
                        child: Text(
                          strings.careActivityCategoryLabel,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: secondary,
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
                  Container(
                    key: const ValueKey('activity-detail-general-category'),
                    constraints: const BoxConstraints(minHeight: 48),
                    alignment: AlignmentDirectional.centerStart,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: _generalCategoryColor(generalCategory),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _generalCategoryIcon(generalCategory),
                          size: 20,
                          color: TogetherColors.ink,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            generalCategoryLabel,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: TogetherColors.ink,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (careCategory != null) ...[
                    const SizedBox(height: TogetherSpacing.x8),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Container(
                        key: const ValueKey('activity-detail-care-category'),
                        constraints: const BoxConstraints(minHeight: 40),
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
                          spacing: TogetherSpacing.x8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              strings.generalActivityCareCategoryLabel,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: secondary,
                              ),
                            ),
                            Text(
                              careCategory.label(strings),
                              style: theme.textTheme.labelLarge,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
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
                  if (widget.applicablePreferences.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    TogetherCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Your recorded preferences for this context',
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'These notes match the context you recorded. Decide whether they apply to this activity.',
                          ),
                          const SizedBox(height: 8),
                          for (final preference
                              in widget.applicablePreferences) ...[
                            const Divider(height: 16),
                            Text(
                              '${preference.type.name}: ${preference.title}',
                              style: theme.textTheme.bodyLarge,
                            ),
                            if (preference.notes?.trim().isNotEmpty ?? false)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(preference.notes!),
                              ),
                          ],
                        ],
                      ),
                    ),
                  ],
                  if (widget.onOpenReminders != null) ...[
                    const SizedBox(height: TogetherSpacing.x16),
                    const Text(
                      'Manage reminders separately. Nothing is added until you choose to add one.',
                    ),
                    const SizedBox(height: TogetherSpacing.x8),
                    OutlinedButton.icon(
                      key: const ValueKey('activity-detail-open-reminders'),
                      onPressed: () => Navigator.pop(context, 'open_reminders'),
                      icon: const Icon(Icons.notifications_outlined),
                      label: const Text('Open reminders'),
                    ),
                  ],
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const ValueKey('activity-detail-edit'),
                      onPressed: () => Navigator.pop(context, 'edit'),
                      style: FilledButton.styleFrom(
                        backgroundColor: theme.colorScheme.primary,
                        foregroundColor: theme.colorScheme.onPrimary,
                      ),
                      icon: const Icon(Icons.edit_outlined),
                      label: Text(strings.careActivityEdit),
                    ),
                  ),
                  const SizedBox(height: TogetherSpacing.x12),
                  secondaryActions(),
                  const SizedBox(height: TogetherSpacing.x16),
                  Divider(color: palette.border, height: 1),
                  const SizedBox(height: TogetherSpacing.x8),
                  TextButton.icon(
                    key: const ValueKey('activity-detail-delete'),
                    onPressed: () => Navigator.pop(context, 'delete'),
                    style: TextButton.styleFrom(
                      foregroundColor: theme.colorScheme.error,
                      minimumSize: const Size(double.infinity, 48),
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

IconData _generalCategoryIcon(ActivityGeneralCategory? category) =>
    switch (category) {
      null => Icons.category_outlined,
      ActivityGeneralCategory.communication =>
        Icons.chat_bubble_outline_rounded,
      ActivityGeneralCategory.romance => Icons.favorite_border_rounded,
      ActivityGeneralCategory.qualityTime => Icons.schedule_outlined,
      ActivityGeneralCategory.care => Icons.volunteer_activism_outlined,
      ActivityGeneralCategory.surprises => Icons.card_giftcard_rounded,
      ActivityGeneralCategory.occasionPreparation => Icons.event_outlined,
    };

Color _generalCategoryColor(ActivityGeneralCategory? category) =>
    switch (category) {
      null => TogetherColors.sage,
      ActivityGeneralCategory.communication => TogetherColors.blue,
      ActivityGeneralCategory.romance => TogetherColors.cream,
      ActivityGeneralCategory.qualityTime => TogetherColors.blue,
      ActivityGeneralCategory.care => TogetherColors.sage,
      ActivityGeneralCategory.surprises => TogetherColors.cream,
      ActivityGeneralCategory.occasionPreparation => TogetherColors.sage,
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
