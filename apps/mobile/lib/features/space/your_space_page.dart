import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'dart:convert';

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
  });

  final ApplicationSessions application;
  final VoidCallback onBack;
  final VoidCallback? onOpenPublicHolidays;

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
            TogetherResponsiveActionHeader(
              title: 'My schedule',
              actionLabel: 'Set working hours',
              actionKey: const ValueKey('availability-add-personal-hours'),
              onAction: () => _addWorkingHours(context, ref),
            ),
            const SizedBox(height: TogetherSpacing.x12),
            snapshot.when(
              loading: () => const TogetherCard(
                child: TogetherLoadingState(label: 'Loading availability'),
              ),
              error: (_, _) => const TogetherEmptyState(
                icon: Icons.schedule_outlined,
                title: 'Availability is unavailable.',
                description: 'Try again when Scheduling is available.',
              ),
              data: (value) =>
                  value.rules
                      .where((item) => item.subject == AvailabilitySubject.user)
                      .isEmpty
                  ? const TogetherEmptyState(
                      icon: Icons.schedule_outlined,
                      title: 'No working hours saved.',
                      description:
                          'Add the hours you know you are usually available.',
                    )
                  : Column(
                      children: [
                        for (final rule in value.rules.where(
                          (item) => item.subject == AvailabilitySubject.user,
                        ))
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: TogetherSpacing.x12,
                            ),
                            child: TogetherCard(
                              child: Row(
                                children: [
                                  const Icon(Icons.schedule_outlined),
                                  const SizedBox(width: TogetherSpacing.x12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${_weekdayLabel(rule.weekdays)} · ${rule.startTime}–${rule.endTime}',
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium,
                                        ),
                                        Text(
                                          'Timezone: ${rule.timeZoneId.value}',
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Edit working hours',
                                    onPressed: () => _addWorkingHours(
                                      context,
                                      ref,
                                      editing: rule,
                                    ),
                                    icon: const Icon(Icons.edit_outlined),
                                  ),
                                  IconButton(
                                    tooltip: 'Delete working hours',
                                    onPressed: () => ref
                                        .read(
                                          schedulingCommandsProvider(
                                            application,
                                          ),
                                        )
                                        .deleteAvailabilityRule(rule.id),
                                    icon: const Icon(Icons.delete_outline),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
            ),
            const SizedBox(height: TogetherSpacing.x24),
            TogetherResponsiveActionHeader(
              title: 'Her shared schedule',
              actionLabel: 'Add shared hours',
              actionKey: const ValueKey('availability-add-shared-hours'),
              onAction: () => _addWorkingHours(
                context,
                ref,
                subject: AvailabilitySubject.partner,
              ),
            ),
            const SizedBox(height: TogetherSpacing.x8),
            const Text(
              'Only add hours she chose to share. Shared schedules remain uncertain.',
            ),
            snapshot.when(
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const SizedBox.shrink(),
              data: (value) {
                final rules = value.rules
                    .where(
                      (item) => item.subject == AvailabilitySubject.partner,
                    )
                    .toList();
                if (rules.isEmpty) {
                  return const TogetherEmptyState(
                    icon: Icons.people_outline_rounded,
                    title: 'No shared hours saved.',
                    description: 'Unshared time stays uncertain.',
                  );
                }
                return Column(
                  children: [
                    for (final rule in rules)
                      Padding(
                        padding: const EdgeInsets.only(
                          top: TogetherSpacing.x12,
                        ),
                        child: TogetherCard(
                          child: Row(
                            children: [
                              const Icon(Icons.people_outline_rounded),
                              const SizedBox(width: TogetherSpacing.x12),
                              Expanded(
                                child: Text(
                                  '${_weekdayLabel(rule.weekdays)} · ${rule.startTime}–${rule.endTime} · ${rule.timeZoneId.value}',
                                ),
                              ),
                              IconButton(
                                tooltip: 'Edit shared hours',
                                onPressed: () => _addWorkingHours(
                                  context,
                                  ref,
                                  editing: rule,
                                ),
                                icon: const Icon(Icons.edit_outlined),
                              ),
                              IconButton(
                                tooltip: 'Delete shared hours',
                                onPressed: () => ref
                                    .read(
                                      schedulingCommandsProvider(application),
                                    )
                                    .deleteAvailabilityRule(rule.id),
                                icon: const Icon(Icons.delete_outline),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: TogetherSpacing.x24),
            TogetherGroupedSection(
              title: 'Calendar context',
              rows: [
                TogetherGroupedRow.destination(
                  key: const ValueKey('availability-public-holidays'),
                  title: 'Public holidays',
                  leading: const Icon(Icons.event_available_outlined),
                  onTap:
                      onOpenPublicHolidays ??
                      () => Navigator.of(context).push<void>(
                        MaterialPageRoute<void>(
                          builder: (_) => PublicHolidaysPage(onBack: onBack),
                        ),
                      ),
                ),
              ],
            ),
            const SizedBox(height: TogetherSpacing.x24),
            TogetherResponsiveActionHeader(
              title: 'Exceptions',
              actionLabel: 'Add unavailable day',
              actionKey: const ValueKey('availability-add-exception'),
              onAction: () => _addException(context, ref),
            ),
            const SizedBox(height: TogetherSpacing.x12),
            snapshot.when(
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const SizedBox.shrink(),
              data: (value) {
                final exceptions = value.exceptions
                    .where((item) => item.subject == AvailabilitySubject.user)
                    .toList();
                if (exceptions.isEmpty) return const SizedBox.shrink();
                return Column(
                  children: [
                    for (final item in exceptions)
                      Padding(
                        padding: const EdgeInsets.only(
                          top: TogetherSpacing.x12,
                        ),
                        child: TogetherCard(
                          child: Row(
                            children: [
                              const Icon(Icons.event_busy_outlined),
                              const SizedBox(width: TogetherSpacing.x12),
                              Expanded(
                                child: Text(
                                  '${context.formatCalendarDate(DateTime(item.date.year, item.date.month, item.date.day))} · Unavailable',
                                ),
                              ),
                              IconButton(
                                tooltip: 'Edit exception',
                                onPressed: () =>
                                    _editException(context, ref, item),
                                icon: const Icon(Icons.edit_outlined),
                              ),
                              IconButton(
                                tooltip: 'Delete exception',
                                onPressed: () => ref
                                    .read(
                                      schedulingCommandsProvider(application),
                                    )
                                    .deleteAvailabilityException(item.id),
                                icon: const Icon(Icons.delete_outline),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: TogetherSpacing.x24),
            TogetherResponsiveActionHeader(
              title: 'Known commitments',
              actionLabel: 'Add a commitment',
              actionKey: const ValueKey('availability-add-commitment'),
              onAction: () => _addCommitment(context, ref),
            ),
            const SizedBox(height: TogetherSpacing.x8),
            const Text(
              'A commitment you add is treated as busy even when working hours say available.',
            ),
            const SizedBox(height: TogetherSpacing.x12),
            snapshot.when(
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const SizedBox.shrink(),
              data: (value) {
                final commitments = value.commitments
                    .where((item) => item.subject == AvailabilitySubject.user)
                    .toList();
                if (commitments.isEmpty) return const SizedBox.shrink();
                return Column(
                  children: [
                    for (final item in commitments)
                      Padding(
                        padding: const EdgeInsets.only(
                          top: TogetherSpacing.x12,
                        ),
                        child: TogetherCard(
                          child: Row(
                            children: [
                              const Icon(Icons.event_busy_outlined),
                              const SizedBox(width: TogetherSpacing.x12),
                              Expanded(
                                child: Text(
                                  '${context.formatCalendarDate(DateTime(item.date.year, item.date.month, item.date.day))} · ${item.startTime}–${item.endTime}',
                                ),
                              ),
                              IconButton(
                                tooltip: 'Edit commitment',
                                onPressed: () =>
                                    _addCommitment(context, ref, editing: item),
                                icon: const Icon(Icons.edit_outlined),
                              ),
                              IconButton(
                                tooltip: 'Delete commitment',
                                onPressed: () => ref
                                    .read(
                                      schedulingCommandsProvider(application),
                                    )
                                    .deleteCommitment(item.id),
                                icon: const Icon(Icons.delete_outline),
                              ),
                            ],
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

  Future<void> _addWorkingHours(
    BuildContext context,
    WidgetRef ref, {
    AvailabilitySubject subject = AvailabilitySubject.user,
    AvailabilityRule? editing,
  }) async {
    final selectedSubject = editing?.subject ?? subject;
    final draft =
        await showTogetherModal<(Set<int>, TimeOfDay, TimeOfDay, String)>(
          context,
          (_) => _WorkingHoursEditor(
            subject: selectedSubject,
            initialRule: editing,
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
    final date = await showTogetherDatePicker(
      context: context,
      firstDate: DateTime(1900),
      lastDate: DateTime(2200),
      initialDate: editing == null
          ? application.clock()
          : DateTime(editing.date.year, editing.date.month, editing.date.day),
      purposeLabel: 'Select commitment date',
    );
    if (date == null || !context.mounted) return;
    final start = await showTogetherTimePicker(
      context: context,
      initialTime: editing == null
          ? const TimeOfDay(hour: 9, minute: 0)
          : TimeOfDay(
              hour: editing.startTime.hour,
              minute: editing.startTime.minute,
            ),
      title: 'Select start time',
    );
    if (start == null || !context.mounted) return;
    final end = await showTogetherTimePicker(
      context: context,
      initialTime: editing == null
          ? const TimeOfDay(hour: 10, minute: 0)
          : TimeOfDay(
              hour: editing.endTime.hour,
              minute: editing.endTime.minute,
            ),
      title: 'Select end time',
    );
    if (end == null || !context.mounted) return;
    final timezone = await showTogetherModal<String>(
      context,
      (_) => _KnownCommitmentEditor(
        date: date,
        start: start,
        end: end,
        initialTimezone: editing?.timeZoneId.value ?? 'UTC',
        isEditing: editing != null,
      ),
    );
    if (timezone == null || !context.mounted) return;
    try {
      await ref
          .read(schedulingCommandsProvider(application))
          .saveCommitment(
            KnownCommitment(
              id: editing?.id ?? SecureUuidV4Generator().next(),
              subject: editing?.subject ?? AvailabilitySubject.user,
              provenance:
                  editing?.provenance ?? AvailabilityProvenance.userEntered,
              date: LocalDate(date.year, date.month, date.day),
              startTime: LocalTime(start.hour, start.minute),
              endTime: LocalTime(end.hour, end.minute),
              timeZoneId: TimeZoneId.parse(timezone),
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

final class _KnownCommitmentEditor extends StatefulWidget {
  const _KnownCommitmentEditor({
    required this.date,
    required this.start,
    required this.end,
    required this.initialTimezone,
    required this.isEditing,
  });

  final DateTime date;
  final TimeOfDay start;
  final TimeOfDay end;
  final String initialTimezone;
  final bool isEditing;

  @override
  State<_KnownCommitmentEditor> createState() => _KnownCommitmentEditorState();
}

final class _KnownCommitmentEditorState extends State<_KnownCommitmentEditor> {
  late final TextEditingController _timezone = TextEditingController(
    text: widget.initialTimezone,
  );

  @override
  void dispose() {
    _timezone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(24, 24, 24, 32),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.isEditing ? 'Edit commitment' : 'Known commitment',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        Text(
          'Confirm ${context.formatCalendarDate(widget.date)} · ${widget.start.format(context)}–${widget.end.format(context)}',
        ),
        TextField(
          controller: _timezone,
          decoration: const InputDecoration(labelText: 'Timezone identifier'),
        ),
        const SizedBox(height: 16),
        TogetherButton(
          label: widget.isEditing ? 'Update commitment' : 'Save commitment',
          onPressed: () => Navigator.of(
            context,
            rootNavigator: true,
          ).pop(_timezone.text.trim()),
        ),
      ],
    ),
  );
}

final class _WorkingHoursEditor extends StatefulWidget {
  const _WorkingHoursEditor({required this.subject, this.initialRule});

  final AvailabilitySubject subject;
  final AvailabilityRule? initialRule;

  @override
  State<_WorkingHoursEditor> createState() => _WorkingHoursEditorState();
}

final class _WorkingHoursEditorState extends State<_WorkingHoursEditor> {
  late final TextEditingController _timezone = TextEditingController(
    text: widget.initialRule?.timeZoneId.value ?? 'UTC',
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
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(24, 24, 24, 32),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.subject == AvailabilitySubject.user
              ? widget.initialRule == null
                    ? 'My working hours'
                    : 'Edit my working hours'
              : widget.initialRule == null
              ? 'Shared working hours'
              : 'Edit shared working hours',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        Text(
          widget.subject == AvailabilitySubject.user
              ? 'Enter a timezone identifier such as Asia/Tehran or Europe/London.'
              : 'Only enter information she explicitly chose to share. Enter a timezone such as Asia/Tehran or Europe/London.',
        ),
        TextField(
          controller: _timezone,
          decoration: const InputDecoration(labelText: 'Timezone'),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 4,
          children: [
            for (var day = 1; day <= 7; day++)
              FilterChip(
                label: Text(_weekdayShort(day)),
                selected: _days.contains(day),
                onSelected: (selected) => setState(() {
                  selected ? _days.add(day) : _days.remove(day);
                }),
              ),
          ],
        ),
        TextButton(
          onPressed: () async {
            final value = await showTogetherTimePicker(
              context: context,
              initialTime: _start,
              title: 'Select start time',
              initialPrecision: TogetherTimePrecision.exact,
            );
            if (value != null && mounted) setState(() => _start = value);
          },
          child: Text('Starts ${_start.format(context)}'),
        ),
        TextButton(
          onPressed: () async {
            final value = await showTogetherTimePicker(
              context: context,
              initialTime: _end,
              title: 'Select end time',
              initialPrecision: TogetherTimePrecision.exact,
            );
            if (value != null && mounted) setState(() => _end = value);
          },
          child: Text('Ends ${_end.format(context)}'),
        ),
        const SizedBox(height: 12),
        TogetherButton(
          label: widget.initialRule == null
              ? 'Save working hours'
              : 'Update working hours',
          onPressed: _days.isEmpty || _start == _end
              ? null
              : () => Navigator.of(context, rootNavigator: true).pop((
                  Set<int>.unmodifiable(_days),
                  _start,
                  _end,
                  _timezone.text.trim(),
                )),
        ),
      ],
    ),
  );
}

final class PublicHolidaysPage extends StatelessWidget {
  const PublicHolidaysPage({super.key, required this.onBack});

  final VoidCallback onBack;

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
          Text(
            'Public holidays',
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const SizedBox(height: TogetherSpacing.x8),
          Text(
            'Iran · Solar Hijri year 1405 (21 Mar 2026–20 Mar 2027)',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: TogetherSpacing.x16),
          TogetherCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  color: Theme.of(context)
                      .extension<TogetherPalette>()!
                      .information,
                ),
                const SizedBox(width: TogetherSpacing.x12),
                const Expanded(
                  child: Text(
                    'Official holiday dates do not indicate personal or partner availability. Nearby weekends are not counted as official holidays.',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: TogetherSpacing.x16),
          const _IranHolidayList(),
          const SizedBox(height: TogetherSpacing.x16),
          const Text(
            'Source: University of Tehran Calendar Center 1405, transcribed under CC0-1.0 by persian-calendar/events. Coverage is limited to 1405; later emergency closures and future years are not included.',
          ),
        ],
      ),
    ),
  );
}

final class _IranHolidayList extends StatelessWidget {
  const _IranHolidayList();

  @override
  Widget build(BuildContext context) => FutureBuilder<String>(
    future: DefaultAssetBundle.of(context)
        .loadString('assets/data/calendars/iran_holidays_1405.json'),
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return const TogetherEmptyState(
          icon: Icons.event_busy_outlined,
          title: 'Holiday dates are unavailable.',
          description: 'The bundled calendar could not be read.',
        );
      }
      if (!snapshot.hasData) {
        return const TogetherCard(
          child: TogetherLoadingState(label: 'Loading public holidays'),
        );
      }
      final records =
          (jsonDecode(snapshot.data!) as Map<String, dynamic>)['holidays']
              as List<dynamic>;
      final datedRecords = records.cast<Map<String, dynamic>>().toList()
        ..sort(
          (left, right) => (left['gregorianDate'] as String).compareTo(
            right['gregorianDate'] as String,
          ),
        );
      final system = context.calendarDateSystem;
      // Each consecutive run is one period. It belongs to the calendar month
      // containing its first date even when the complete range crosses a month.
      final periods = findPublicHolidayStreaks(
        datedRecords.map(
          (record) => DateTime.parse(record['gregorianDate'] as String),
        ),
        minimumLength: 1,
      );
      final groups = <String, List<PublicHolidayStreak>>{};
      final groupLabels = <String, String>{};
      for (final period in periods) {
        final year = system.yearOf(period.start);
        final month = system.monthOf(period.start);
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
            (record['titles'] as List<dynamic>)
                .map((title) => '${title['english']} · ${title['persian']}')
                .toSet();
      }
      String titlesFor(PublicHolidayStreak period) {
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
        return collected.join(' · ');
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
    },
  );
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
  final List<PublicHolidayStreak> periods;
  final String Function(PublicHolidayStreak) periodTitles;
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

  final PublicHolidayStreak period;
  final String titles;
  final String Function(DateTime) formatDate;

  @override
  Widget build(BuildContext context) {
    final range = period.dayCount == 1
        ? formatDate(period.start)
        : '${formatDate(period.start)} – ${formatDate(period.end)}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(range, style: Theme.of(context).textTheme.titleSmall),
        if (period.dayCount > 1) ...[
          const SizedBox(height: TogetherSpacing.x4),
          Text(
            '${period.dayCount} consecutive official holidays',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
        if (titles.isNotEmpty) ...[
          const SizedBox(height: TogetherSpacing.x4),
          Text(titles, style: Theme.of(context).textTheme.bodySmall),
        ],
      ],
    );
  }
}

String _weekdayLabel(Set<int> days) {
  final ordered = days.toList()..sort();
  return ordered.map(_weekdayShort).join(', ');
}

String _weekdayShort(int day) =>
    const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][day - 1];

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
