import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/application_state.dart';
import '../../app/calendar_date_system_scope.dart';
import '../../app/shell_widgets.dart';
import '../../design_system/design_system.dart';
import '../../domain/availability_models.dart';
import '../../domain/calendar_date_format.dart';
import '../../domain/jalali_calendar.dart';
import '../../domain/public_holiday_streaks.dart';
import '../../domain/value_types.dart';
import '../scheduling/scheduling_data_providers.dart';
import '../care/care_personal_data_providers.dart';
import '../care/care_preferences.dart';
import '../insights/recorded_action_time_zone.dart';
import 'about_her_collection.dart';

/// Retained secondary-context landing page for personal collections and settings.
final class YourSpacePage extends StatelessWidget {
  const YourSpacePage({
    super.key,
    required this.onBack,
    required this.onAboutHer,
    required this.onMessages,
    required this.onIdeas,
    required this.onActivityLibrary,
    required this.onAvailability,
    required this.onActivityHistory,
    required this.onSettings,
  });

  final VoidCallback onBack;
  final VoidCallback onAboutHer;
  final VoidCallback onMessages;
  final VoidCallback onIdeas;
  final VoidCallback onActivityLibrary;
  final VoidCallback onAvailability;
  final VoidCallback onActivityHistory;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      bottom: false,
      child: ListView(
        key: const PageStorageKey('your-space'),
        padding: EdgeInsetsDirectional.fromSTEB(
          24,
          12,
          24,
          MediaQuery.paddingOf(context).bottom + 24,
        ),
        children: [
          TogetherSecondaryPageHeader(onBack: onBack),
          const SizedBox(height: TogetherSpacing.x24),
          Text('Your Space', style: Theme.of(context).textTheme.displayLarge),
          const SizedBox(height: TogetherSpacing.x24),
          TogetherGroupedSection(
            title: 'About her',
            rows: [
              TogetherGroupedRow.destination(
                key: const ValueKey('your-space-about-her'),
                title: 'About her',
                leading: const TogetherSymbolIcon(TogetherSymbol.bookHeart),
                onTap: onAboutHer,
              ),
            ],
          ),
          const SizedBox(height: TogetherSpacing.x24),
          TogetherGroupedSection(
            title: 'Your library',
            rows: [
              TogetherGroupedRow.destination(
                title: 'Message Treasury',
                leading: const TogetherSymbolIcon(TogetherSymbol.mails),
                onTap: onMessages,
              ),
              TogetherGroupedRow.destination(
                title: 'Saved Ideas',
                leading: const TogetherSymbolIcon(TogetherSymbol.lightbulb),
                onTap: onIdeas,
              ),
              TogetherGroupedRow.destination(
                title: 'Activity Library',
                leading: const TogetherSymbolIcon(TogetherSymbol.library),
                onTap: onActivityLibrary,
              ),
            ],
          ),
          const SizedBox(height: TogetherSpacing.x24),
          TogetherGroupedSection(
            title: 'Quick access',
            rows: [
              TogetherGroupedRow.destination(
                title: 'Availability',
                leading: const TogetherSymbolIcon(TogetherSymbol.clock4),
                onTap: onAvailability,
              ),
              TogetherGroupedRow.destination(
                title: 'Activity History',
                leading: const TogetherSymbolIcon(TogetherSymbol.history),
                onTap: onActivityHistory,
              ),
            ],
          ),
          const SizedBox(height: TogetherSpacing.x24),
          TogetherGroupedSection(
            title: 'Application',
            rows: [
              TogetherGroupedRow.destination(
                key: const ValueKey('your-space-settings'),
                title: 'Settings',
                leading: const TogetherSymbolIcon(TogetherSymbol.settings),
                onTap: onSettings,
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

final class AboutHerPage extends ConsumerStatefulWidget {
  const AboutHerPage({
    super.key,
    required this.sessions,
    required this.onBack,
    required this.onOpenCategory,
  });

  final ApplicationSessions sessions;
  final VoidCallback onBack;
  final ValueChanged<AboutHerCategory> onOpenCategory;

  @override
  ConsumerState<AboutHerPage> createState() => _AboutHerPageState();
}

final class _AboutHerPageState extends ConsumerState<AboutHerPage> {
  final _search = TextEditingController();
  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final values = ref.watch(
      aboutHerPreferenceItemsProvider(widget.sessions.care),
    );
    final query = _search.text.trim().toLowerCase();
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsetsDirectional.fromSTEB(
            24,
            12,
            24,
            MediaQuery.paddingOf(context).bottom + 24,
          ),
          children: [
            TogetherSecondaryPageHeader(onBack: widget.onBack),
            const SizedBox(height: TogetherSpacing.x24),
            Text('About her', style: Theme.of(context).textTheme.headlineLarge),
            const SizedBox(height: TogetherSpacing.x8),
            const Text('A place for details she has chosen to share.'),
            const SizedBox(height: TogetherSpacing.x16),
            TextField(
              key: const ValueKey('about-her-overview-search'),
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: 'Search About her',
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
            const SizedBox(height: TogetherSpacing.x24),
            values.when(
              loading: () =>
                  const TogetherLoadingState(label: 'Loading saved details'),
              error: (_, _) => const TogetherEmptyState(
                icon: Icons.cloud_off_outlined,
                title: 'Details are unavailable.',
                description: 'Existing records have not been changed.',
              ),
              data: (items) {
                final matches = items
                    .where(
                      (item) =>
                          query.isEmpty ||
                          item.title.toLowerCase().contains(query) ||
                          (item.notes?.toLowerCase().contains(query) ?? false),
                    )
                    .toList();
                if (query.isNotEmpty && matches.isEmpty) {
                  return const TogetherEmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No matching details.',
                    description:
                        'Try another search or clear the search field.',
                  );
                }
                return Column(
                  children: [
                    for (final category in AboutHerCategory.values) ...[
                      _category(
                        context,
                        category,
                        items
                            .where(
                              (item) =>
                                  AboutHerCategory.forItem(item) == category,
                            )
                            .length,
                        query.isEmpty ||
                            matches.any(
                              (item) =>
                                  AboutHerCategory.forItem(item) == category,
                            ),
                        () => widget.onOpenCategory(category),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (query.isNotEmpty) ...[
                      Text(
                        '${matches.length} matching ${matches.length == 1 ? 'detail' : 'details'}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      for (final item in matches)
                        ListTile(
                          title: Text(item.title),
                          subtitle: Text(AboutHerCategory.forItem(item).label),
                          onTap: () => widget.onOpenCategory(
                            AboutHerCategory.forItem(item),
                          ),
                        ),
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

  Widget _category(
    BuildContext context,
    AboutHerCategory category,
    int count,
    bool visible,
    VoidCallback onTap,
  ) => Visibility(
    visible: visible,
    child: TogetherCard(
      onTap: onTap,
      child: _SpaceEntry(
        icon: category.icon,
        title: category.label,
        description: '$count saved',
      ),
    ),
  );
}

/// Reuses the existing Care preference state and editor as the single About her
/// preference collection; no second collection or provider is introduced.
final class AboutHerPreferencesPage extends ConsumerWidget {
  const AboutHerPreferencesPage({
    super.key,
    required this.sessions,
    required this.onBack,
    required this.onProfile,
    required this.bottomPadding,
    this.clock,
  });

  final ApplicationSessions sessions;
  final VoidCallback onBack;
  final VoidCallback onProfile;
  final double bottomPadding;
  final DateTime Function()? clock;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final care = sessions.care;
    final preferences = ref.watch(carePreferenceItemsProvider(care));
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsetsDirectional.fromSTEB(24, 12, 24, bottomPadding),
          children: [
            TogetherSecondaryPageHeader(onBack: onBack, onProfile: onProfile),
            const SizedBox(height: TogetherSpacing.x24),
            Text(
              'Likes & dislikes',
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: TogetherSpacing.x8),
            const Text('Only details you choose to record appear here.'),
            const SizedBox(height: TogetherSpacing.x24),
            preferences.when(
              loading: () => const TogetherLoadingState(
                label: 'Loading shared preferences',
              ),
              error: (_, _) => const TogetherEmptyState(
                icon: Icons.cloud_off_outlined,
                title: 'Preferences are unavailable.',
                description: 'Your existing details have not been changed.',
              ),
              data: (items) => CarePreferences(
                items: items,
                now: (clock ?? sessions.clock)(),
                onSave: (item, {required isNew}) async {
                  await ref
                      .read(carePersonalDataCommandsProvider(care))
                      .savePreference(item, isNew: isNew);
                  ref.read(applicationSessionsProvider.notifier).refresh();
                },
                onDelete: (id) async {
                  await ref
                      .read(carePersonalDataCommandsProvider(care))
                      .deletePreference(id);
                  ref.read(applicationSessionsProvider.notifier).refresh();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class AvailabilityPage extends ConsumerWidget {
  const AvailabilityPage({
    super.key,
    required this.application,
    required this.onBack,
    this.onOpenPublicHolidays,
    this.timezoneSearchIndex,
  });

  final ApplicationSessions application;
  final VoidCallback onBack;
  final VoidCallback? onOpenPublicHolidays;
  @visibleForTesting
  final TogetherTimezoneSearchIndex? timezoneSearchIndex;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(availabilityConfigurationProvider(application));
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsetsDirectional.fromSTEB(
            24,
            12,
            24,
            MediaQuery.paddingOf(context).bottom + 24,
          ),
          children: [
            TogetherSecondaryPageHeader(onBack: onBack),
            const SizedBox(height: TogetherSpacing.x24),
            Text(
              'Availability',
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: TogetherSpacing.x8),
            const Text(
              'Save only hours and commitments you know. Unlisted time is uncertain.',
            ),
            const SizedBox(height: TogetherSpacing.x24),
            Text('Schedules', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: TogetherSpacing.x12),
            _AvailabilityScheduleCard(
              title: 'My schedule',
              icon: TogetherIconography.of(TogetherSymbol.userRound),
              color: TogetherColors.mutedSage,
              rules:
                  snapshot.asData?.value.rules
                      .where((item) => item.subject == AvailabilitySubject.user)
                      .toList() ??
                  const [],
              isLoading: snapshot.isLoading,
              hasError: snapshot.hasError,
              emptyDescription:
                  'Add the working hours you know you usually keep.',
              addLabel: 'Set my hours',
              onAdd: () => _addWorkingHours(context, ref),
              onEdit: (rule) => _addWorkingHours(context, ref, editing: rule),
              onDelete: (rule) => _confirmDeleteAvailabilityRule(
                context,
                ref,
                application,
                rule,
                title: 'Delete your working-hours rule?',
              ),
            ),
            const SizedBox(height: TogetherSpacing.x12),
            _AvailabilityScheduleCard(
              title: 'Her shared schedule',
              icon: TogetherIconography.of(TogetherSymbol.handHeart),
              color: TogetherColors.cream,
              rules:
                  snapshot.asData?.value.rules
                      .where(
                        (item) => item.subject == AvailabilitySubject.partner,
                      )
                      .toList() ??
                  const [],
              isLoading: snapshot.isLoading,
              hasError: snapshot.hasError,
              emptyDescription: 'Only explicitly shared hours appear here. Unshared time remains uncertain.',
              addLabel: 'Add shared hours',
              onAdd: () => _addWorkingHours(
                context,
                ref,
                subject: AvailabilitySubject.partner,
              ),
              onEdit: (rule) => _addWorkingHours(context, ref, editing: rule),
              onDelete: (rule) => _confirmDeleteAvailabilityRule(
                context,
                ref,
                application,
                rule,
                title: 'Delete shared working-hours rule?',
              ),
            ),
            const SizedBox(height: TogetherSpacing.x24),
            Text('Adjustments', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: TogetherSpacing.x12),
            TogetherGroupedListCard(
              children: [
                TogetherGroupedRow.destination(
                  key: const ValueKey('availability-unavailable-days'),
                  title: 'Unavailable days',
                  leading: const TogetherSymbolIcon(
                    TogetherSymbol.calendarDays,
                  ),
                  onTap: () => Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(
                      settings: const RouteSettings(
                        name: '/availability/unavailable-days',
                      ),
                      builder: (_) => _AvailabilityRecordsPage(
                        application: application,
                        kind: _AvailabilityRecordKind.exceptions,
                        onBack: () => Navigator.of(context).pop(),
                        onAdd: () => _addException(context, ref),
                        onEditException: (item) =>
                            _editException(context, ref, item),
                        onAddCommitment: () {},
                        onEditCommitment: (_) {},
                      ),
                    ),
                  ),
                ),
                TogetherGroupedRow.destination(
                  key: const ValueKey('availability-known-commitments'),
                  title: 'Known commitments',
                  leading: const TogetherSymbolIcon(
                    TogetherSymbol.calendarRange,
                  ),
                  onTap: () => Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(
                      settings: const RouteSettings(
                        name: '/availability/commitments',
                      ),
                      builder: (_) => _AvailabilityRecordsPage(
                        application: application,
                        kind: _AvailabilityRecordKind.commitments,
                        onBack: () => Navigator.of(context).pop(),
                        onAdd: () => _addCommitment(context, ref),
                        onEditException: (_) {},
                        onAddCommitment: () => _addCommitment(context, ref),
                        onEditCommitment: (item) =>
                            _addCommitment(context, ref, editing: item),
                      ),
                    ),
                  ),
                ),
                TogetherGroupedRow.destination(
                  key: const ValueKey('availability-public-holidays'),
                  title: 'Public holidays',
                  leading: const TogetherSymbolIcon(
                    TogetherSymbol.calendarDays,
                  ),
                  onTap:
                      onOpenPublicHolidays ??
                      () => Navigator.of(context).push<void>(
                        MaterialPageRoute<void>(
                          builder: (_) => PublicHolidaysPage(
                            onBack: onBack,
                            clock: application.clock,
                          ),
                        ),
                      ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addWorkingHours(
    BuildContext context,
    WidgetRef ref, {
    AvailabilitySubject subject = AvailabilitySubject.user,
    AvailabilityRule? editing,
  }) async {
    final selectedSubject = editing?.subject ?? subject;
    String initialTimezone = editing?.timeZoneId.value ?? '';
    if (editing == null && selectedSubject == AvailabilitySubject.user) {
      try {
        initialTimezone = (await ref.read(localTimeZoneIdProvider.future))
            .value;
      } on Object {
        // Keep the field empty when Android cannot verify the device's IANA zone.
      }
    }
    if (!context.mounted) return;
    final draft =
        await showTogetherModal<(Set<int>, TimeOfDay, TimeOfDay, String)>(
          context,
          (_) => _WorkingHoursEditor(
            subject: selectedSubject,
            initialRule: editing,
            initialTimezone: initialTimezone,
            timezoneSearchIndex: timezoneSearchIndex,
          ),
        );
    if (draft == null || !context.mounted) return;
    try {
      await ref
          .read(schedulingCommandsProvider(application))
          .saveAvailabilityRule(
            AvailabilityRule(
              id: editing?.id ?? SecureUuidV4Generator().next(),
              subject: selectedSubject,
              provenance:
                  editing?.provenance ??
                  (selectedSubject == AvailabilitySubject.user
                      ? AvailabilityProvenance.userEntered
                      : AvailabilityProvenance.partnerSharedManually),
              weekdays: draft.$1,
              startTime: LocalTime(draft.$2.hour, draft.$2.minute),
              endTime: LocalTime(draft.$3.hour, draft.$3.minute),
              timeZoneId: TimeZoneId.parse(draft.$4),
            ),
          );
    } on ArgumentError {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Enter a valid timezone identifier and a non-empty time range.',
            ),
          ),
        );
      }
    }
  }

  Future<void> _addException(BuildContext context, WidgetRef ref) async {
    final date = await showTogetherDatePicker(
      context: context,
      firstDate: DateTime(1900),
      lastDate: DateTime(2200),
      initialDate: application.clock(),
      purposeLabel: 'Select unavailable date',
    );
    if (date == null || !context.mounted) return;
    await ref
        .read(schedulingCommandsProvider(application))
        .saveAvailabilityException(
          AvailabilityException(
            id: SecureUuidV4Generator().next(),
            subject: AvailabilitySubject.user,
            provenance: AvailabilityProvenance.userEntered,
            date: LocalDate(date.year, date.month, date.day),
            isAvailable: false,
          ),
        );
  }

  Future<void> _editException(
    BuildContext context,
    WidgetRef ref,
    AvailabilityException item,
  ) async {
    final date = await showTogetherDatePicker(
      context: context,
      firstDate: DateTime(1900),
      lastDate: DateTime(2200),
      initialDate: DateTime(item.date.year, item.date.month, item.date.day),
      purposeLabel: 'Select unavailable date',
    );
    if (date == null || !context.mounted) return;
    await ref
        .read(schedulingCommandsProvider(application))
        .saveAvailabilityException(
          AvailabilityException(
            id: item.id,
            subject: item.subject,
            provenance: item.provenance,
            date: LocalDate(date.year, date.month, date.day),
            isAvailable: item.isAvailable,
          ),
        );
  }

  Future<void> _addCommitment(
    BuildContext context,
    WidgetRef ref, {
    KnownCommitment? editing,
  }) async {
    String initialTimezone = editing?.timeZoneId.value ?? '';
    if (editing == null) {
      try {
        initialTimezone = (await ref.read(localTimeZoneIdProvider.future))
            .value;
      } on Object {
        // Require an explicit value if the device zone cannot be verified.
      }
    }
    if (!context.mounted) return;
    final draft = await showTogetherModal<_KnownCommitmentDraft>(
      context,
      (_) => _KnownCommitmentEditor(
        initialDate: editing == null
            ? application.clock()
            : DateTime(editing.date.year, editing.date.month, editing.date.day),
        initialStart: editing == null
            ? const TimeOfDay(hour: 9, minute: 0)
            : TimeOfDay(
                hour: editing.startTime.hour,
                minute: editing.startTime.minute,
              ),
        initialEnd: editing == null
            ? const TimeOfDay(hour: 10, minute: 0)
            : TimeOfDay(
                hour: editing.endTime.hour,
                minute: editing.endTime.minute,
              ),
        initialTimezone: initialTimezone,
        isEditing: editing != null,
        timezoneSearchIndex: timezoneSearchIndex,
      ),
    );
    if (draft == null || !context.mounted) return;
    try {
      await ref
          .read(schedulingCommandsProvider(application))
          .saveCommitment(
            KnownCommitment(
              id: editing?.id ?? SecureUuidV4Generator().next(),
              subject: editing?.subject ?? AvailabilitySubject.user,
              provenance:
                  editing?.provenance ?? AvailabilityProvenance.userEntered,
              date: LocalDate(
                draft.date.year,
                draft.date.month,
                draft.date.day,
              ),
              startTime: LocalTime(draft.start.hour, draft.start.minute),
              endTime: LocalTime(draft.end.hour, draft.end.minute),
              timeZoneId: TimeZoneId.parse(draft.timeZoneId),
              endDate: editing?.endDate,
              expiresOn: editing?.expiresOn,
            ),
          );
    } on ArgumentError {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Enter a valid timezone identifier and a non-empty time range.',
            ),
          ),
        );
      }
    }
  }
}

Future<void> _confirmDeleteAvailabilityRule(
  BuildContext context,
  WidgetRef ref,
  ApplicationSessions application,
  AvailabilityRule rule, {
  required String title,
}) async {
  final confirmed = await showTogetherConfirmation(
    context,
    title: title,
    description: 'This working-hours rule will be removed from the schedule.',
    safeLabel: 'Keep rule',
    confirmLabel: 'Delete',
    destructive: true,
    confirmActionKey: const ValueKey('availability-rule-confirm-delete'),
  );
  if (confirmed != true || !context.mounted) return;
  await ref
      .read(schedulingCommandsProvider(application))
      .deleteAvailabilityRule(rule.id);
}

final class _AvailabilityDateTile extends StatelessWidget {
  const _AvailabilityDateTile({required this.date, required this.tone});

  final DateTime date;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    final system = context.calendarDateSystem;
    final jalali = JalaliDate.fromGregorian(date);
    final month = formatDateInCalendar(
      date,
      system: system,
      locale: Localizations.localeOf(context).toString(),
      style: CalendarDateFormatStyle.shortMonth,
    );
    final day = system == CalendarDateSystem.jalali ? jalali.day : date.day;
    return Semantics(
      label: context.formatCalendarDate(
        date,
        style: CalendarDateFormatStyle.long,
      ),
      child: ExcludeSemantics(
        child: Container(
          width: 54,
          height: 60,
          decoration: BoxDecoration(
            color: tone.withValues(
              alpha: Theme.of(context).brightness == Brightness.dark ? .3 : .68,
            ),
            borderRadius: BorderRadius.circular(TogetherRadius.medium),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(month.toUpperCase(), maxLines: 1, softWrap: false),
              Text('$day', style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
        ),
      ),
    );
  }
}

final class _AvailabilityScheduleCard extends StatelessWidget {
  const _AvailabilityScheduleCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.rules,
    required this.isLoading,
    required this.hasError,
    required this.emptyDescription,
    required this.addLabel,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  final String title;
  final IconData icon;
  final Color color;
  final List<AvailabilityRule> rules;
  final bool isLoading;
  final bool hasError;
  final String emptyDescription;
  final String addLabel;
  final VoidCallback onAdd;
  final ValueChanged<AvailabilityRule> onEdit;
  final ValueChanged<AvailabilityRule> onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TogetherCard(
      padding: const EdgeInsets.all(TogetherSpacing.x16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withValues(
                    alpha: theme.brightness == Brightness.dark ? .30 : .65,
                  ),
                  borderRadius: BorderRadius.circular(TogetherRadius.medium),
                ),
                child: Icon(icon, color: theme.colorScheme.onSurface),
              ),
              const SizedBox(width: TogetherSpacing.x12),
              Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
            ],
          ),
          if (isLoading) ...[
            const SizedBox(height: TogetherSpacing.x12),
            const TogetherLoadingState(label: 'Loading schedule'),
          ] else if (hasError) ...[
            const SizedBox(height: TogetherSpacing.x12),
            const Text('This schedule is unavailable right now.'),
          ] else if (rules.isEmpty) ...[
            const SizedBox(height: TogetherSpacing.x8),
            Text(emptyDescription),
            const SizedBox(height: TogetherSpacing.x12),
            TogetherButton(
              key: ValueKey(
                'availability-create-${title.toLowerCase().replaceAll(' ', '-')}',
              ),
              label: addLabel,
              leadingSymbol: TogetherSymbol.plus,
              onPressed: onAdd,
            ),
          ] else ...[
            const SizedBox(height: TogetherSpacing.x12),
            for (var index = 0; index < rules.length; index++) ...[
              if (index > 0) const Divider(height: TogetherSpacing.x16),
              Builder(
                builder: (context) {
                  final rule = rules[index];
                  final start = TimeOfDay(
                    hour: rule.startTime.hour,
                    minute: rule.startTime.minute,
                  ).format(context);
                  final end = TimeOfDay(
                    hour: rule.endTime.hour,
                    minute: rule.endTime.minute,
                  ).format(context);
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$start – $end',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            const SizedBox(height: TogetherSpacing.x4),
                            Text(
                              _weekdayLabel(
                                rule.weekdays,
                                Localizations.localeOf(context).toString(),
                              ),
                              style: theme.textTheme.bodyMedium,
                            ),
                            const SizedBox(height: TogetherSpacing.x4),
                            Row(
                              children: [
                                const Icon(Icons.public_outlined, size: 15),
                                const SizedBox(width: TogetherSpacing.x4),
                                Expanded(
                                  child: Text(
                                    rule.timeZoneId.value,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      TogetherOverflowMenu<String>(
                        label: 'More actions for ${title.toLowerCase()}',
                        actions: const [
                          TogetherMenuAction(
                            value: 'edit',
                            label: 'Edit',
                            symbol: TogetherSymbol.pencil,
                          ),
                          TogetherMenuAction(
                            value: 'delete',
                            label: 'Delete',
                            symbol: TogetherSymbol.trash,
                            destructive: true,
                          ),
                        ],
                        onSelected: (value) =>
                            value == 'edit' ? onEdit(rule) : onDelete(rule),
                      ),
                    ],
                  );
                },
              ),
            ],
            const SizedBox(height: TogetherSpacing.x8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TogetherContextualAction(
                label: 'Add working hours',
                icon: TogetherIconography.of(TogetherSymbol.plus),
                onPressed: onAdd,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

enum _AvailabilityRecordKind { exceptions, commitments }

final class _AvailabilityRecordsPage extends ConsumerWidget {
  const _AvailabilityRecordsPage({
    required this.application,
    required this.kind,
    required this.onBack,
    required this.onAdd,
    required this.onEditException,
    required this.onAddCommitment,
    required this.onEditCommitment,
  });

  final ApplicationSessions application;
  final _AvailabilityRecordKind kind;
  final VoidCallback onBack;
  final VoidCallback onAdd;
  final ValueChanged<AvailabilityException> onEditException;
  final VoidCallback onAddCommitment;
  final ValueChanged<KnownCommitment> onEditCommitment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(availabilityConfigurationProvider(application));
    final title = kind == _AvailabilityRecordKind.exceptions
        ? 'Unavailable days'
        : 'Known commitments';
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsetsDirectional.fromSTEB(
            TogetherSpacing.x24,
            TogetherSpacing.x12,
            TogetherSpacing.x24,
            MediaQuery.paddingOf(context).bottom + TogetherSpacing.x24,
          ),
          children: [
            TogetherSecondaryPageHeader(onBack: onBack),
            const SizedBox(height: TogetherSpacing.x24),
            state.when(
              loading: () => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(title, style: Theme.of(context).textTheme.headlineLarge),
                  const SizedBox(height: TogetherSpacing.x16),
                  const TogetherLoadingState(label: 'Loading availability'),
                ],
              ),
              error: (_, _) => TogetherErrorState(
                title: '$title are unavailable',
                message: 'The current availability records were not changed.',
                retryLabel: 'Try again',
                onRetry: () => ref.invalidate(
                  availabilityConfigurationProvider(application),
                ),
              ),
              data: (configuration) {
                final exceptions =
                    configuration.exceptions
                        .where(
                          (item) => item.subject == AvailabilitySubject.user,
                        )
                        .toList()
                      ..sort((a, b) => a.date.compareTo(b.date));
                final commitments =
                    configuration.commitments
                        .where(
                          (item) => item.subject == AvailabilitySubject.user,
                        )
                        .toList()
                      ..sort((a, b) {
                        final date = a.date.compareTo(b.date);
                        return date != 0
                            ? date
                            : a.startTime.compareTo(b.startTime);
                      });
                final exceptionMode =
                    kind == _AvailabilityRecordKind.exceptions;
                final isEmpty = exceptionMode
                    ? exceptions.isEmpty
                    : commitments.isEmpty;
                final action = exceptionMode ? onAdd : onAddCommitment;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (isEmpty)
                      Text(
                        title,
                        style: Theme.of(context).textTheme.headlineLarge,
                      )
                    else
                      TogetherResponsiveActionHeader(
                        title: title,
                        actionLabel: exceptionMode
                            ? 'Add unavailable day'
                            : 'Add a commitment',
                        actionKey: ValueKey('availability-add-${kind.name}'),
                        onAction: action,
                      ),
                    const SizedBox(height: TogetherSpacing.x12),
                    if (isEmpty)
                      TogetherEmptyState(
                        icon: exceptionMode
                            ? Icons.event_busy_outlined
                            : TogetherIconography.of(
                                TogetherSymbol.calendarRange,
                              ),
                        title: exceptionMode
                            ? 'No unavailable days saved.'
                            : 'No known commitments saved.',
                        description: exceptionMode
                            ? 'Add dates when you know you are unavailable.'
                            : 'Add commitments you know about. Unlisted time remains uncertain.',
                        action: TogetherResponsiveEmptyAction(
                          label: exceptionMode
                              ? 'Add unavailable day'
                              : 'Add a commitment',
                          leadingSymbol: TogetherSymbol.plus,
                          onPressed: action,
                        ),
                      )
                    else if (exceptionMode)
                      for (final item in exceptions)
                        Padding(
                          padding: const EdgeInsets.only(
                            bottom: TogetherSpacing.x12,
                          ),
                          child: TogetherCard(
                            key: ValueKey(
                              'availability-exception-${item.id.value}',
                            ),
                            child: ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: _AvailabilityDateTile(
                                date: DateTime(
                                  item.date.year,
                                  item.date.month,
                                  item.date.day,
                                ),
                                tone: TogetherColors.rose,
                              ),
                              title: Text(
                                DateFormat.EEEE(
                                  Localizations.localeOf(context).toString(),
                                ).format(
                                  DateTime(
                                    item.date.year,
                                    item.date.month,
                                    item.date.day,
                                  ),
                                ),
                              ),
                              subtitle: Text(
                                context.formatCalendarDate(
                                  DateTime(
                                    item.date.year,
                                    item.date.month,
                                    item.date.day,
                                  ),
                                  style: CalendarDateFormatStyle.long,
                                ),
                              ),
                              onTap: () => onEditException(item),
                              trailing: TogetherOverflowMenu<String>(
                                label: 'More actions for unavailable day',
                                actions: const [
                                  TogetherMenuAction(
                                    value: 'edit',
                                    label: 'Edit unavailable day',
                                    symbol: TogetherSymbol.pencil,
                                  ),
                                  TogetherMenuAction(
                                    value: 'delete',
                                    label: 'Delete unavailable day',
                                    symbol: TogetherSymbol.trash,
                                    destructive: true,
                                  ),
                                ],
                                onSelected: (value) async {
                                  if (value == 'edit') onEditException(item);
                                  if (value == 'delete') {
                                    final confirmed =
                                        await showTogetherConfirmation(
                                          context,
                                          title: 'Delete unavailable day?',
                                          description: 'This date will be removed from your availability.',
                                          safeLabel: 'Keep day',
                                          confirmLabel: 'Delete',
                                          destructive: true,
                                          confirmActionKey: const ValueKey(
                                            'unavailable-day-confirm-delete',
                                          ),
                                        );
                                    if (confirmed == true && context.mounted) {
                                      await ref
                                          .read(
                                            schedulingCommandsProvider(
                                              application,
                                            ),
                                          )
                                          .deleteAvailabilityException(item.id);
                                    }
                                  }
                                },
                              ),
                            ),
                          ),
                        )
                    else
                      for (final item in commitments)
                        Padding(
                          padding: const EdgeInsets.only(
                            bottom: TogetherSpacing.x12,
                          ),
                          child: TogetherCard(
                            child: ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: _AvailabilityDateTile(
                                date: DateTime(
                                  item.date.year,
                                  item.date.month,
                                  item.date.day,
                                ),
                                tone: TogetherColors.cream,
                              ),
                              title: Text(
                                '${TimeOfDay(hour: item.startTime.hour, minute: item.startTime.minute).format(context)}–${TimeOfDay(hour: item.endTime.hour, minute: item.endTime.minute).format(context)}',
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w600),
                              ),
                              subtitle: Text(
                                '${DateFormat.EEEE(Localizations.localeOf(context).toString()).format(DateTime(item.date.year, item.date.month, item.date.day))}, ${context.formatCalendarDate(DateTime(item.date.year, item.date.month, item.date.day), style: CalendarDateFormatStyle.long)}${item.effectiveEndDate.compareTo(item.date) > 0 ? ' – ${context.formatCalendarDate(DateTime(item.effectiveEndDate.year, item.effectiveEndDate.month, item.effectiveEndDate.day), style: CalendarDateFormatStyle.long)}' : ''}\n${item.timeZoneId.value}',
                              ),
                              onTap: () => onEditCommitment(item),
                              trailing: TogetherOverflowMenu<String>(
                                label: 'More actions for commitment',
                                actions: const [
                                  TogetherMenuAction(
                                    value: 'edit',
                                    label: 'Edit commitment',
                                    symbol: TogetherSymbol.pencil,
                                  ),
                                  TogetherMenuAction(
                                    value: 'delete',
                                    label: 'Delete commitment',
                                    symbol: TogetherSymbol.trash,
                                    destructive: true,
                                  ),
                                ],
                                onSelected: (value) async {
                                  if (value == 'edit') onEditCommitment(item);
                                  if (value == 'delete') {
                                    final confirmed =
                                        await showTogetherConfirmation(
                                          context,
                                          title: 'Delete commitment?',
                                          description: 'This commitment will be removed from your schedule.',
                                          safeLabel: 'Keep commitment',
                                          confirmLabel: 'Delete',
                                          destructive: true,
                                          confirmActionKey: const ValueKey(
                                            'commitment-confirm-delete',
                                          ),
                                        );
                                    if (confirmed == true && context.mounted) {
                                      await ref
                                          .read(
                                            schedulingCommandsProvider(
                                              application,
                                            ),
                                          )
                                          .deleteCommitment(item.id);
                                    }
                                  }
                                },
                              ),
                            ),
                          ),
                        ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

typedef _KnownCommitmentDraft = ({
  DateTime date,
  TimeOfDay start,
  TimeOfDay end,
  String timeZoneId,
});

final class _KnownCommitmentEditor extends StatefulWidget {
  const _KnownCommitmentEditor({
    required this.initialDate,
    required this.initialStart,
    required this.initialEnd,
    required this.initialTimezone,
    required this.isEditing,
    this.timezoneSearchIndex,
  });

  final DateTime initialDate;
  final TimeOfDay initialStart;
  final TimeOfDay initialEnd;
  final String initialTimezone;
  final bool isEditing;
  final TogetherTimezoneSearchIndex? timezoneSearchIndex;

  @override
  State<_KnownCommitmentEditor> createState() => _KnownCommitmentEditorState();
}

final class _KnownCommitmentEditorState extends State<_KnownCommitmentEditor> {
  late final TextEditingController _timezone = TextEditingController(
    text: widget.initialTimezone,
  );
  late DateTime _date = widget.initialDate;
  late TimeOfDay _start = widget.initialStart;
  late TimeOfDay _end = widget.initialEnd;
  bool _dirty = false;
  bool _saving = false;

  Future<void> _chooseDate() async {
    final selected = await showTogetherDatePicker(
      context: context,
      firstDate: DateTime(1900),
      lastDate: DateTime(2200),
      initialDate: _date,
      purposeLabel: 'Commitment date',
    );
    if (selected != null && mounted) {
      setState(() {
        _date = selected;
        _dirty = true;
      });
    }
  }

  Future<void> _requestClose() async {
    if (_saving) return;
    if (_dirty) {
      final discard = await showTogetherConfirmation(
        context,
        title: 'Discard changes?',
        description: 'Unsaved changes will be lost.',
        safeLabel: 'Keep editing',
        confirmLabel: 'Discard',
      );
      if (discard != true) return;
    }
    if (mounted) Navigator.of(context, rootNavigator: true).pop();
  }

  void _save() {
    final zone = _timezone.text.trim();
    if (zone.isEmpty || _start == _end) return;
    setState(() => _saving = true);
    Navigator.of(
      context,
      rootNavigator: true,
    ).pop((date: _date, start: _start, end: _end, timeZoneId: zone));
  }

  @override
  void dispose() {
    _timezone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final valid = _timezone.text.trim().isNotEmpty && _start != _end;
    Widget pickerField(String label, String value, VoidCallback onTap) =>
        TogetherDateField(
          label: label,
          value: value,
          placeholder: 'Choose $label',
          onPressed: onTap,
          required: true,
        );
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_requestClose());
      },
      child: AnimatedPadding(
        duration: const Duration(milliseconds: 150),
        padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
        child: SafeArea(
          top: false,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: (media.size.height - media.viewInsets.bottom - 24)
                  .clamp(240, media.size.height),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(24, 8, 24, 16),
                  child: Text(
                    widget.isEditing ? 'Edit commitment' : 'Add commitment',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      24,
                      0,
                      24,
                      16,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        pickerField(
                          'Date',
                          context.formatCalendarDate(_date),
                          _chooseDate,
                        ),
                        const SizedBox(height: 12),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final sideBySide =
                                constraints.maxWidth >= 360 &&
                                media.textScaler.scale(14) < 19;
                            final startField = TogetherTimeField(
                              label: 'Starts',
                              value: _start,
                              placeholder: 'Choose start time',
                              showClear: false,
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() {
                                    _start = value;
                                    _dirty = true;
                                  });
                                }
                              },
                            );
                            final endField = TogetherTimeField(
                              label: 'Ends',
                              value: _end,
                              placeholder: 'Choose end time',
                              showClear: false,
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() {
                                    _end = value;
                                    _dirty = true;
                                  });
                                }
                              },
                            );
                            return sideBySide
                                ? Row(
                                    children: [
                                      Expanded(child: startField),
                                      const SizedBox(width: 12),
                                      Expanded(child: endField),
                                    ],
                                  )
                                : Column(
                                    children: [
                                      startField,
                                      const SizedBox(height: 12),
                                      endField,
                                    ],
                                  );
                          },
                        ),
                        const SizedBox(height: 12),
                        TogetherTimezoneField(
                          key: const ValueKey('commitment-timezone'),
                          value: _timezone.text,
                          deviceTimeZoneId: widget.isEditing
                              ? null
                              : widget.initialTimezone,
                          searchIndex: widget.timezoneSearchIndex,
                          onChanged: (value) => setState(() {
                            _timezone.text = value;
                            _dirty = true;
                          }),
                        ),
                        if (_start == _end)
                          const Padding(
                            padding: EdgeInsets.only(top: 8),
                            child: Text(
                              'Start and end times must be different.',
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: TogetherButton(
                          label: 'Cancel',
                          variant: TogetherButtonVariant.tertiary,
                          onPressed: _requestClose,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TogetherButton(
                          label: widget.isEditing
                              ? 'Save changes'
                              : 'Save commitment',
                          onPressed: valid ? _save : null,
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
  }
}

final class _WorkingHoursEditor extends StatefulWidget {
  const _WorkingHoursEditor({
    required this.subject,
    required this.initialTimezone,
    this.initialRule,
    this.timezoneSearchIndex,
  });

  final AvailabilitySubject subject;
  final String initialTimezone;
  final AvailabilityRule? initialRule;
  final TogetherTimezoneSearchIndex? timezoneSearchIndex;

  @override
  State<_WorkingHoursEditor> createState() => _WorkingHoursEditorState();
}

final class _WorkingHoursEditorState extends State<_WorkingHoursEditor> {
  late final TextEditingController _timezone = TextEditingController(
    text: widget.initialRule?.timeZoneId.value ?? widget.initialTimezone,
  );
  late final Set<int> _days = widget.initialRule == null
      ? {
          DateTime.monday,
          DateTime.tuesday,
          DateTime.wednesday,
          DateTime.thursday,
          DateTime.friday,
        }
      : Set<int>.of(widget.initialRule!.weekdays);
  late TimeOfDay _start = widget.initialRule == null
      ? const TimeOfDay(hour: 9, minute: 0)
      : TimeOfDay(
          hour: widget.initialRule!.startTime.hour,
          minute: widget.initialRule!.startTime.minute,
        );
  late TimeOfDay _end = widget.initialRule == null
      ? const TimeOfDay(hour: 17, minute: 0)
      : TimeOfDay(
          hour: widget.initialRule!.endTime.hour,
          minute: widget.initialRule!.endTime.minute,
        );

  @override
  void dispose() {
    _timezone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final media = MediaQuery.of(context);
    final title = widget.subject == AvailabilitySubject.user
        ? 'My working hours'
        : 'Shared working hours';
    final hasValidTimezone = _timezone.text.trim().isNotEmpty;
    final canSave = _days.isNotEmpty && _start != _end && hasValidTimezone;
    final locale = Localizations.localeOf(context).toString();
    final weekdayLabels = [
      for (var day = 1; day <= 7; day++)
        DateFormat.E(locale).format(DateTime(2026, 1, day + 4)),
    ];
    final content = LayoutBuilder(
      builder: (context, constraints) {
        final sideBySide =
            constraints.maxWidth >= 340 && media.textScaler.scale(14) < 19;
        final startField = TogetherTimeField(
          label: 'Starts',
          value: _start,
          placeholder: 'Choose time',
          initialPrecision: TogetherTimePrecision.exact,
          showClear: false,
          onChanged: (value) {
            if (value != null) setState(() => _start = value);
          },
        );
        final endField = TogetherTimeField(
          label: 'Ends',
          value: _end,
          placeholder: 'Choose time',
          initialPrecision: TogetherTimePrecision.exact,
          showClear: false,
          onChanged: (value) {
            if (value != null) setState(() => _end = value);
          },
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TogetherTimezoneField(
              key: const ValueKey('working-hours-timezone'),
              value: _timezone.text,
              deviceTimeZoneId:
                  widget.subject == AvailabilitySubject.user &&
                      widget.initialRule == null
                  ? widget.initialTimezone
                  : null,
              searchIndex: widget.timezoneSearchIndex,
              onChanged: (value) => setState(() => _timezone.text = value),
            ),
            const SizedBox(height: TogetherSpacing.x16),
            Text('Days', style: theme.textTheme.labelLarge),
            const SizedBox(height: TogetherSpacing.x8),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 360 ? 7 : 4;
                const spacing = TogetherSpacing.x4;
                final tileWidth =
                    (constraints.maxWidth - spacing * (columns - 1)) / columns;
                return Wrap(
                  spacing: spacing,
                  runSpacing: TogetherSpacing.x4,
                  children: [
                    for (var day = 1; day <= 7; day++)
                      Semantics(
                        button: true,
                        toggled: _days.contains(day),
                        label: weekdayLabels[day - 1],
                        child: Material(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(
                            TogetherRadius.medium,
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            key: ValueKey('working-hours-weekday-$day'),
                            onTap: () => setState(() {
                              _days.contains(day)
                                  ? _days.remove(day)
                                  : _days.add(day);
                            }),
                            borderRadius: BorderRadius.circular(
                              TogetherRadius.medium,
                            ),
                            overlayColor: TogetherInteractionFeedback.overlay(
                              context,
                            ),
                            child: Container(
                              width: tileWidth,
                              height: 48,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: _days.contains(day)
                                    ? TogetherColors.sage
                                    : Theme.of(context)
                                          .colorScheme
                                          .surfaceContainerLow,
                                borderRadius: BorderRadius.circular(
                                  TogetherRadius.medium,
                                ),
                              ),
                              child: Text(
                                weekdayLabels[day - 1],
                                maxLines: 1,
                                softWrap: false,
                                style: Theme.of(context).textTheme.labelMedium
                                    ?.copyWith(
                                      color: _days.contains(day)
                                          ? TogetherColors.ink
                                          : Theme.of(context)
                                                .colorScheme
                                                .onSurfaceVariant,
                                    ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: TogetherSpacing.x16),
            if (sideBySide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: startField),
                  const SizedBox(width: TogetherSpacing.x12),
                  Expanded(child: endField),
                ],
              )
            else ...[
              startField,
              const SizedBox(height: TogetherSpacing.x12),
              endField,
            ],
            if (_start == _end) ...[
              const SizedBox(height: TogetherSpacing.x8),
              Text(
                'Start and end times must be different.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
          ],
        );
      },
    );
    return AnimatedPadding(
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: (media.size.height - media.viewInsets.bottom - 24).clamp(
              240,
              media.size.height,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(24, 8, 24, 0),
                child: Text(title, style: theme.textTheme.titleLarge),
              ),
              if (widget.subject == AvailabilitySubject.partner)
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(24, 8, 24, 0),
                  child: Text(
                    'Only enter hours she explicitly chose to share. Her timezone must be supplied, not inferred.',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsetsDirectional.fromSTEB(24, 16, 24, 16),
                  child: content,
                ),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: TogetherButton(
                        label: 'Cancel',
                        variant: TogetherButtonVariant.tertiary,
                        onPressed: () =>
                            Navigator.of(context, rootNavigator: true).pop(),
                      ),
                    ),
                    const SizedBox(width: TogetherSpacing.x12),
                    Expanded(
                      child: TogetherButton(
                        key: const ValueKey('working-hours-save'),
                        label: widget.initialRule == null
                            ? 'Save hours'
                            : 'Update hours',
                        onPressed: canSave
                            ? () => Navigator.of(context, rootNavigator: true)
                                  .pop((
                                    Set<int>.unmodifiable(_days),
                                    _start,
                                    _end,
                                    _timezone.text.trim(),
                                  ))
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class PublicHolidaysPage extends StatefulWidget {
  const PublicHolidaysPage({super.key, required this.onBack, this.clock});

  final VoidCallback onBack;
  final AppClock? clock;

  @override
  State<PublicHolidaysPage> createState() => _PublicHolidaysPageState();
}

final class _PublicHolidaysPageState extends State<PublicHolidaysPage> {
  Future<Map<String, dynamic>>? _dataset;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _dataset ??= DefaultAssetBundle.of(context)
        .loadString('assets/data/calendars/iran_holidays_1405.json')
        .then((source) => jsonDecode(source) as Map<String, dynamic>);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      bottom: false,
      child: FutureBuilder<Map<String, dynamic>>(
        future: _dataset,
        builder: (context, snapshot) {
          final dataset = snapshot.data;
          final coverageEnd = dataset == null
              ? null
              : DateTime.parse(dataset['coverageEnd'] as String);
          return ListView(
            padding: EdgeInsetsDirectional.fromSTEB(
              24,
              12,
              24,
              MediaQuery.paddingOf(context).bottom + 24,
            ),
            children: [
              TogetherSecondaryPageHeader(onBack: widget.onBack),
              const SizedBox(height: TogetherSpacing.x24),
              Text(
                'Public holidays',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: TogetherSpacing.x8),
              Text(
                dataset == null
                    ? 'Iran · Holiday coverage unavailable'
                    : 'Iran · Until ${context.formatCalendarDate(coverageEnd!, style: CalendarDateFormatStyle.monthYear)}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: TogetherSpacing.x16),
              if (snapshot.hasError)
                const TogetherEmptyState(
                  icon: Icons.event_busy_outlined,
                  title: 'Holiday dates are unavailable.',
                  description: 'The bundled calendar could not be read.',
                )
              else if (dataset == null)
                const TogetherCard(
                  child: TogetherLoadingState(label: 'Loading public holidays'),
                )
              else ...[
                _IranHolidayList(dataset: dataset, clock: widget.clock),
                const SizedBox(height: TogetherSpacing.x16),
                _HolidayDatesDisclosure(dataset: dataset),
              ],
            ],
          );
        },
      ),
    ),
  );
}

final class _HolidayDatesDisclosure extends StatelessWidget {
  const _HolidayDatesDisclosure({required this.dataset});

  final Map<String, dynamic> dataset;

  @override
  Widget build(BuildContext context) => TogetherCard(
    padding: EdgeInsets.zero,
    child: Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        key: const ValueKey('holiday-about-dates'),
        leading: Icon(
          Icons.info_outline_rounded,
          color: Theme.of(context).extension<TogetherPalette>()!.information,
        ),
        title: const Text('About holiday dates'),
        childrenPadding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _HolidayDisclosureGroup(
            label: 'Availability',
            child: Text(
              'Public holidays do not establish personal or partner availability. Nearby weekends are not automatically official holidays.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          const SizedBox(height: TogetherSpacing.x12),
          _HolidayDisclosureGroup(
            label: 'Data source',
            child: Text(
              '${dataset['source']}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          const SizedBox(height: TogetherSpacing.x12),
          _HolidayDisclosureGroup(
            label: 'Coverage',
            child: Text(
              '${context.formatCalendarDate(DateTime.parse(dataset['coverageStart'] as String), style: CalendarDateFormatStyle.long)} – ${context.formatCalendarDate(DateTime.parse(dataset['coverageEnd'] as String), style: CalendarDateFormatStyle.long)}. ${dataset['disclaimer']}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          const SizedBox(height: TogetherSpacing.x12),
          Row(
            children: [
              Text(
                'Data license',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const Spacer(),
              Text(
                '${dataset['license']}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

final class _HolidayDisclosureGroup extends StatelessWidget {
  const _HolidayDisclosureGroup({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: Theme.of(context).textTheme.labelLarge
            ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
      const SizedBox(height: TogetherSpacing.x4),
      child,
    ],
  );
}

final class _IranHolidayList extends StatelessWidget {
  const _IranHolidayList({required this.dataset, this.clock});

  final Map<String, dynamic> dataset;
  final AppClock? clock;

  @override
  Widget build(BuildContext context) {
    final records = dataset['holidays'] as List<dynamic>;
    final datedRecords = records.cast<Map<String, dynamic>>().toList()
      ..sort(
        (left, right) => (left['gregorianDate'] as String).compareTo(
          right['gregorianDate'] as String,
        ),
      );
    final system = context.calendarDateSystem;
    final now = (clock ?? DateTime.now)();
    final today = DateTime.utc(now.year, now.month, now.day);
    // Each consecutive run is one period. It belongs to the calendar month
    // containing its first date even when the complete range crosses a month.
    final sourcePeriods = findPublicHolidayStreaks(
      datedRecords.map(
        (record) => DateTime.parse(record['gregorianDate'] as String),
      ),
      minimumLength: 1,
    );
    final visiblePeriods = <_VisibleHolidayPeriod>[];
    for (final period in sourcePeriods) {
      final sourceStart = DateTime.utc(
        period.start.year,
        period.start.month,
        period.start.day,
      );
      final sourceEnd = DateTime.utc(
        period.end.year,
        period.end.month,
        period.end.day,
      );
      if (sourceEnd.isBefore(today)) continue;
      final remainingStart = sourceStart.isBefore(today) ? today : sourceStart;
      visiblePeriods.add(
        _VisibleHolidayPeriod(
          sourceStart: sourceStart,
          start: remainingStart,
          end: sourceEnd,
          originalDayCount: period.dayCount,
          isOngoing: sourceStart.isBefore(today),
        ),
      );
    }
    final groups = <String, List<_VisibleHolidayPeriod>>{};
    final groupLabels = <String, String>{};
    for (final period in visiblePeriods) {
      final year = system.yearOf(period.sourceStart);
      final month = system.monthOf(period.sourceStart);
      final key = '$year-$month';
      groups.putIfAbsent(key, () => []).add(period);
      groupLabels.putIfAbsent(
        key,
        () => formatDateInCalendar(
          system.firstDayOfMonth(year, month),
          system: system,
          style: CalendarDateFormatStyle.monthYear,
        ),
      );
    }
    final titlesByDate = <String, Set<String>>{};
    for (final record in datedRecords) {
      final date = DateTime.parse(record['gregorianDate'] as String);
      titlesByDate['${date.year}-${date.month}-${date.day}'] =
          (record['titles'] as List<dynamic>).map((title) {
            final english = '${title['english']}'.trim();
            final persian = '${title['persian']}'.trim();
            if (english.isEmpty) return persian;
            if (persian.isEmpty) return english;
            return '$english\n$persian';
          }).toSet();
    }
    List<String> titlesFor(_VisibleHolidayPeriod period) {
      final collected = <String>{};
      for (
        var date = period.start;
        !date.isAfter(period.end);
        date = DateTime(date.year, date.month, date.day + 1)
      ) {
        collected.addAll(
          titlesByDate['${date.year}-${date.month}-${date.day}'] ??
              const <String>{},
        );
      }
      return collected.toList()..sort();
    }

    final coverageStart = DateTime.parse(dataset['coverageStart'] as String);
    final coverageEnd = DateTime.parse(dataset['coverageEnd'] as String);
    if (visiblePeriods.isEmpty) {
      final covered =
          !today.isBefore(coverageStart) && !today.isAfter(coverageEnd);
      return TogetherEmptyState(
        icon: covered
            ? Icons.event_available_outlined
            : Icons.event_busy_outlined,
        title: covered
            ? 'No remaining holidays in the supported dataset.'
            : 'Holiday data is unavailable for this period.',
        description: covered
            ? 'There are no upcoming public holiday periods in the included 1405 calendar.'
            : 'The bundled official holiday dataset covers Solar Hijri year ${dataset['solarHijriYear']} only.',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final entry in groups.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: TogetherSpacing.x12),
            child: _HolidayMonthGroup(
              key: ValueKey('holiday-month-${entry.key}'),
              toggleKey: ValueKey('holiday-month-toggle-${entry.key}'),
              title: groupLabels[entry.key]!,
              periods: entry.value,
              periodTitles: titlesFor,
              formatDate: (date) => context.formatCalendarDate(date),
            ),
          ),
      ],
    );
  }
}

final class _VisibleHolidayPeriod {
  const _VisibleHolidayPeriod({
    required this.sourceStart,
    required this.start,
    required this.end,
    required this.originalDayCount,
    required this.isOngoing,
  });

  final DateTime sourceStart;
  final DateTime start;
  final DateTime end;
  final int originalDayCount;
  final bool isOngoing;

  int get dayCount => end.difference(start).inDays + 1;
}

final class _HolidayMonthGroup extends StatefulWidget {
  const _HolidayMonthGroup({
    super.key,
    required this.toggleKey,
    required this.title,
    required this.periods,
    required this.periodTitles,
    required this.formatDate,
  });

  final String title;
  final Key toggleKey;
  final List<_VisibleHolidayPeriod> periods;
  final List<String> Function(_VisibleHolidayPeriod) periodTitles;
  final String Function(DateTime) formatDate;

  @override
  State<_HolidayMonthGroup> createState() => _HolidayMonthGroupState();
}

final class _HolidayMonthGroupState extends State<_HolidayMonthGroup> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final duration = TogetherMotion.shouldReduce(context)
        ? Duration.zero
        : const Duration(milliseconds: 240);
    final count = widget.periods.length;
    final periodCount =
        '$count ${count == 1 ? 'holiday period' : 'holiday periods'}';
    return TogetherCard(
      padding: const EdgeInsets.all(TogetherSpacing.x16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            key: widget.toggleKey,
            button: true,
            expanded: _expanded,
            label: '${widget.title}, $periodCount',
            child: ExcludeSemantics(
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(TogetherRadius.medium),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => setState(() => _expanded = !_expanded),
                  borderRadius: BorderRadius.circular(TogetherRadius.medium),
                  overlayColor: TogetherInteractionFeedback.overlay(context),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: TogetherSpacing.x8,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          TogetherIconography.of(TogetherSymbol.calendarDays),
                          color: theme.extension<TogetherPalette>()!.accent,
                        ),
                        const SizedBox(width: TogetherSpacing.x12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.title,
                                style: theme.textTheme.titleMedium,
                              ),
                              Text(
                                periodCount,
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        AnimatedRotation(
                          turns: _expanded ? .5 : 0,
                          duration: duration,
                          child: Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          AnimatedSize(
            alignment: AlignmentDirectional.topCenter,
            duration: duration,
            curve: Curves.easeInOutCubic,
            child: _expanded
                ? Padding(
                    padding: const EdgeInsets.only(top: TogetherSpacing.x8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (
                          var index = 0;
                          index < widget.periods.length;
                          index++
                        ) ...[
                          if (index > 0)
                            const SizedBox(height: TogetherSpacing.x12),
                          _HolidayPeriodRow(
                            period: widget.periods[index],
                            titles: widget.periodTitles(widget.periods[index]),
                            formatDate: widget.formatDate,
                          ),
                        ],
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

final class _HolidayPeriodRow extends StatelessWidget {
  const _HolidayPeriodRow({
    required this.period,
    required this.titles,
    required this.formatDate,
  });

  final _VisibleHolidayPeriod period;
  final List<String> titles;
  final String Function(DateTime) formatDate;

  @override
  Widget build(BuildContext context) {
    final range = period.dayCount == 1
        ? formatDate(period.start)
        : '${formatDate(period.start)} – ${formatDate(period.end)}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          period.isOngoing ? 'Remaining dates · $range' : range,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        if (period.dayCount > 1) ...[
          const SizedBox(height: TogetherSpacing.x4),
          Text(
            period.isOngoing
                ? '${period.dayCount} remaining of ${period.originalDayCount} consecutive official holidays'
                : '${period.dayCount} consecutive official holidays',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
        if (titles.isNotEmpty) ...[
          const SizedBox(height: TogetherSpacing.x4),
          for (final title in titles)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 8, top: 4),
              child: Text(
                '• $title',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
        ],
      ],
    );
  }
}

String _weekdayLabel(Set<int> days, String locale) {
  final ordered = days.toList()..sort();
  if (ordered.isEmpty) return '';
  final labels = [
    for (var day = 1; day <= 7; day++)
      DateFormat.E(locale).format(DateTime(2026, 1, day + 4)),
  ];
  final groups = <String>[];
  var start = ordered.first;
  var end = start;
  for (final day in ordered.skip(1)) {
    if (day == end + 1) {
      end = day;
    } else {
      groups.add(_weekdayRange(labels, start, end));
      start = end = day;
    }
  }
  groups.add(_weekdayRange(labels, start, end));
  return groups.join(', ');
}

String _weekdayRange(List<String> labels, int start, int end) => start == end
    ? labels[start - 1]
    : '${labels[start - 1]}–${labels[end - 1]}';

final class SettingsPage extends StatelessWidget {
  const SettingsPage({
    super.key,
    required this.onBack,
    required this.onAppearance,
    required this.onCycleSettings,
    required this.onPrivacySecurity,
    required this.onNotifications,
    required this.onCalendar,
    required this.onDataManagement,
    required this.onAboutTogether,
  });

  final VoidCallback onBack;
  final VoidCallback onAppearance;
  final VoidCallback onCycleSettings;
  final VoidCallback onPrivacySecurity;
  final VoidCallback onNotifications;
  final VoidCallback onCalendar;
  final VoidCallback onDataManagement;
  final VoidCallback onAboutTogether;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsetsDirectional.fromSTEB(
          24,
          12,
          24,
          MediaQuery.paddingOf(context).bottom + 24,
        ),
        children: [
          TogetherSecondaryPageHeader(onBack: onBack),
          const SizedBox(height: TogetherSpacing.x24),
          Text('Settings', style: Theme.of(context).textTheme.headlineLarge),
          const SizedBox(height: TogetherSpacing.x24),
          TogetherGroupedSection(
            title: 'General',
            showDividers: false,
            rows: [
              TogetherGroupedRow.destination(
                key: const ValueKey('settings-appearance'),
                title: 'Appearance',
                leading: const TogetherSymbolIcon(TogetherSymbol.sunMoon),
                onTap: onAppearance,
              ),
              TogetherGroupedRow.destination(
                key: const ValueKey('settings-calendar'),
                title: 'Calendar',
                leading: const TogetherSymbolIcon(TogetherSymbol.calendarCog),
                onTap: onCalendar,
              ),
              TogetherGroupedRow.destination(
                key: const ValueKey('settings-notifications'),
                title: 'Notifications',
                leading: const TogetherSymbolIcon(TogetherSymbol.alarmClock),
                onTap: onNotifications,
              ),
            ],
          ),
          const SizedBox(height: TogetherSpacing.x16),
          TogetherGroupedSection(
            title: 'Care',
            showDividers: false,
            rows: [
              TogetherGroupedRow.destination(
                key: const ValueKey('settings-cycle'),
                title: 'Cycle settings',
                leading: const TogetherSymbolIcon(TogetherSymbol.refreshCw),
                onTap: onCycleSettings,
              ),
            ],
          ),
          const SizedBox(height: TogetherSpacing.x16),
          TogetherGroupedSection(
            title: 'Privacy & data',
            showDividers: false,
            rows: [
              TogetherGroupedRow.destination(
                key: const ValueKey('settings-privacy-security'),
                title: 'Privacy & security',
                leading: const TogetherSymbolIcon(TogetherSymbol.shieldCheck),
                onTap: onPrivacySecurity,
              ),
              TogetherGroupedRow.destination(
                key: const ValueKey('settings-data-management'),
                title: 'Data management',
                leading: const TogetherSymbolIcon(TogetherSymbol.database),
                onTap: onDataManagement,
              ),
            ],
          ),
          const SizedBox(height: TogetherSpacing.x16),
          TogetherGroupedSection(
            title: 'Information',
            showDividers: false,
            rows: [
              TogetherGroupedRow.destination(
                key: const ValueKey('settings-about-together'),
                title: 'About Together',
                leading: const TogetherSymbolIcon(TogetherSymbol.info),
                onTap: onAboutTogether,
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

final class UnavailableDestinationPage extends StatelessWidget {
  const UnavailableDestinationPage({
    super.key,
    required this.title,
    required this.onBack,
    this.statusTitle,
    this.description,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final VoidCallback onBack;
  final String? statusTitle;
  final String? description;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsetsDirectional.fromSTEB(
          24,
          12,
          24,
          MediaQuery.paddingOf(context).bottom + 24,
        ),
        children: [
          TogetherSecondaryPageHeader(onBack: onBack),
          const SizedBox(height: TogetherSpacing.x24),
          Text(title, style: Theme.of(context).textTheme.headlineLarge),
          const SizedBox(height: TogetherSpacing.x24),
          TogetherEmptyState(
            icon: Icons.hourglass_empty_rounded,
            title: statusTitle ?? 'This section is not available yet.',
            description: description ?? 'It will appear here when the workflow is ready. No action was taken.',
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: TogetherSpacing.x16),
            TogetherButton(
              label: actionLabel!,
              onPressed: onAction,
              variant: TogetherButtonVariant.secondary,
            ),
          ],
        ],
      ),
    ),
  );
}

final class _SpaceEntry extends StatelessWidget {
  const _SpaceEntry({
    required this.icon,
    required this.title,
    this.description,
  });

  final IconData icon;
  final String title;
  final String? description;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 24),
      const SizedBox(width: TogetherSpacing.x12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            if (description != null) ...[
              const SizedBox(height: TogetherSpacing.x4),
              Text(description!),
            ],
          ],
        ),
      ),
      const SizedBox(width: TogetherSpacing.x8),
      const Icon(Icons.chevron_right_rounded),
    ],
  );
}
