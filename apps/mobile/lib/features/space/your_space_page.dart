import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'dart:convert';

import '../../app/application_state.dart';
import '../../app/shell_widgets.dart';
import '../../design_system/design_system.dart';
import '../../domain/availability_models.dart';
import '../../domain/public_holiday_streaks.dart';
import '../../domain/value_types.dart';
import '../scheduling/scheduling_data_providers.dart';
import '../scheduling/notification_permission_panel.dart';
import '../care/care_personal_data_providers.dart';
import '../care/care_preferences.dart';
import 'about_her_collection.dart';
import '../../security/application_lock.dart';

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
          MediaQuery.paddingOf(context).bottom + ShellTokens.dockHeight + 48,
        ),
        children: [
          TogetherSecondaryPageHeader(onBack: onBack),
          const SizedBox(height: TogetherSpacing.x24),
          Text('Your Space', style: Theme.of(context).textTheme.displayLarge),
          const SizedBox(height: TogetherSpacing.x8),
          Text(
            'The things you have chosen to remember and keep close.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: TogetherSpacing.x32),
          Text('About her', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: TogetherSpacing.x12),
          TogetherCard(
            key: const ValueKey('your-space-about-her'),
            onTap: onAboutHer,
            child: _SpaceEntry(
              icon: Icons.favorite_border_rounded,
              title: 'About her',
              description:
                  'Favorites, interests, personal details and boundaries.',
            ),
          ),
          const SizedBox(height: TogetherSpacing.x32),
          Text('Your library', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: TogetherSpacing.x12),
          TogetherCard(
            onTap: onMessages,
            child: const _SpaceEntry(
              icon: Icons.mail_outline_rounded,
              title: 'Message Treasury',
              description: 'Your own words, kept close.',
            ),
          ),
          const SizedBox(height: TogetherSpacing.x12),
          TogetherCard(
            onTap: onIdeas,
            child: const _SpaceEntry(
              icon: Icons.lightbulb_outline_rounded,
              title: 'Saved Ideas',
              description: 'Thoughtful ideas you chose to save.',
            ),
          ),
          const SizedBox(height: TogetherSpacing.x12),
          TogetherCard(
            onTap: onActivityLibrary,
            child: const _SpaceEntry(
              icon: Icons.auto_stories_outlined,
              title: 'Activity Library',
              description: 'Browse the shared activity collection.',
            ),
          ),
          const SizedBox(height: TogetherSpacing.x32),
          Text('Availability', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: TogetherSpacing.x12),
          TogetherCard(
            onTap: onAvailability,
            child: const _SpaceEntry(
              icon: Icons.schedule_rounded,
              title: 'Availability',
              description:
                  'Schedules, exceptions, shared availability and holidays.',
            ),
          ),
          const SizedBox(height: TogetherSpacing.x32),
          Text('History', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: TogetherSpacing.x12),
          TogetherCard(
            onTap: onActivityHistory,
            child: const _SpaceEntry(
              icon: Icons.history_rounded,
              title: 'Activity History',
              description: 'Review actions you have recorded.',
            ),
          ),
          const SizedBox(height: TogetherSpacing.x32),
          Text('Settings', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: TogetherSpacing.x12),
          TogetherCard(
            key: const ValueKey('your-space-settings'),
            onTap: onSettings,
            child: const _SpaceEntry(
              icon: Icons.tune_rounded,
              title: 'Settings',
              description: 'Personalization, privacy and app information.',
            ),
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
            MediaQuery.paddingOf(context).bottom + ShellTokens.dockHeight + 48,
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
  });

  final ApplicationSessions application;
  final VoidCallback onBack;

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
            MediaQuery.paddingOf(context).bottom + ShellTokens.dockHeight + 48,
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
              'Record the hours and commitments you know about. Unlisted time is uncertain, and your schedule does not tell us whether your partner is available.',
            ),
            const SizedBox(height: TogetherSpacing.x24),
            TogetherButton(
              label: 'Set my working hours',
              onPressed: () => _addWorkingHours(context, ref),
            ),
            const SizedBox(height: TogetherSpacing.x24),
            Text('My schedule', style: Theme.of(context).textTheme.titleLarge),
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
            Text(
              'Her shared schedule',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: TogetherSpacing.x8),
            const Text(
              'Only record hours she explicitly chose to share. These are estimates, not confirmation of availability.',
            ),
            const SizedBox(height: TogetherSpacing.x12),
            TogetherButton(
              label: 'Add hours she shared',
              variant: TogetherButtonVariant.secondary,
              onPressed: () => _addWorkingHours(
                context,
                ref,
                subject: AvailabilitySubject.partner,
              ),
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
            const TogetherCard(
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                childrenPadding: EdgeInsets.zero,
                title: Text('Public holidays'),
                subtitle: Text(
                  'Iran · Solar Hijri year 1405 (21 Mar 2026–20 Mar 2027)',
                ),
                children: [
                  Text(
                    'Holidays do not indicate personal or partner availability.',
                  ),
                  SizedBox(height: TogetherSpacing.x12),
                  _IranHolidayList(),
                ],
              ),
            ),
            const SizedBox(height: TogetherSpacing.x24),
            Text('Exceptions', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: TogetherSpacing.x12),
            TogetherButton(
              label: 'Add an unavailable day',
              onPressed: () => _addException(context, ref),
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
                                  '${item.date.year}-${item.date.month.toString().padLeft(2, '0')}-${item.date.day.toString().padLeft(2, '0')} · Unavailable',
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
            Text(
              'Known commitments',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: TogetherSpacing.x12),
            const Text(
              'A commitment you add is treated as busy even when working hours say available.',
            ),
            const SizedBox(height: TogetherSpacing.x12),
            TogetherButton(
              label: 'Add a known commitment',
              onPressed: () => _addCommitment(context, ref),
            ),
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
                                  '${item.date.year}-${item.date.month.toString().padLeft(2, '0')}-${item.date.day.toString().padLeft(2, '0')} · ${item.startTime}–${item.endTime}',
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
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime(1900),
      lastDate: DateTime(2200),
      initialDate: application.clock(),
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
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime(1900),
      lastDate: DateTime(2200),
      initialDate: DateTime(item.date.year, item.date.month, item.date.day),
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
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime(1900),
      lastDate: DateTime(2200),
      initialDate: editing == null
          ? application.clock()
          : DateTime(editing.date.year, editing.date.month, editing.date.day),
    );
    if (date == null || !context.mounted) return;
    final start = await showTimePicker(
      context: context,
      initialTime: editing == null
          ? const TimeOfDay(hour: 9, minute: 0)
          : TimeOfDay(
              hour: editing.startTime.hour,
              minute: editing.startTime.minute,
            ),
    );
    if (start == null || !context.mounted) return;
    final end = await showTimePicker(
      context: context,
      initialTime: editing == null
          ? const TimeOfDay(hour: 10, minute: 0)
          : TimeOfDay(
              hour: editing.endTime.hour,
              minute: editing.endTime.minute,
            ),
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
          'Confirm ${widget.date.year}-${widget.date.month.toString().padLeft(2, '0')}-${widget.date.day.toString().padLeft(2, '0')} · ${widget.start.format(context)}–${widget.end.format(context)}',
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
            final value = await showTimePicker(
              context: context,
              initialTime: _start,
            );
            if (value != null && mounted) setState(() => _start = value);
          },
          child: Text('Starts ${_start.format(context)}'),
        ),
        TextButton(
          onPressed: () async {
            final value = await showTimePicker(
              context: context,
              initialTime: _end,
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
      final streaks = findPublicHolidayStreaks(
        records.map(
          (record) => DateTime.parse(
            (record as Map<String, dynamic>)['gregorianDate'] as String,
          ),
        ),
      );
      return Column(
        children: [
          for (final streak in streaks)
            Padding(
              padding: const EdgeInsets.only(bottom: TogetherSpacing.x12),
              child: TogetherCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${streak.dayCount} consecutive official holidays',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: TogetherSpacing.x8),
                    Text(
                      '${_formatHolidayDate(streak.start)}–${_formatHolidayDate(streak.end)}',
                    ),
                    const SizedBox(height: TogetherSpacing.x8),
                    const Text(
                      'Official dates only; nearby weekends are not counted. This does not indicate anyone’s availability.',
                    ),
                  ],
                ),
              ),
            ),
          for (final record in records)
            Padding(
              padding: const EdgeInsets.only(bottom: TogetherSpacing.x12),
              child: TogetherCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${record['gregorianDate']} · ${_jalaliDate(record['solarHijri'] as Map<String, dynamic>)}',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    for (final title in record['titles'] as List<dynamic>)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          '${title['english']} · ${title['persian']}',
                        ),
                      ),
                  ],
                ),
              ),
            ),
          const Text(
            'Source: University of Tehran Calendar Center 1405, transcribed under CC0-1.0 by persian-calendar/events. Coverage is limited to 1405; later emergency closures and future years are not included.',
          ),
        ],
      );
    },
  );

  static String _jalaliDate(Map<String, dynamic> date) =>
      '${date['year']}/${date['month'].toString().padLeft(2, '0')}/${date['day'].toString().padLeft(2, '0')}';

  static String _formatHolidayDate(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}

String _weekdayLabel(Set<int> days) {
  final ordered = days.toList()..sort();
  return ordered.map(_weekdayShort).join(', ');
}

String _weekdayShort(int day) =>
    const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][day - 1];

final class SettingsPage extends ConsumerWidget {
  const SettingsPage({
    super.key,
    required this.onBack,
    required this.onUnavailable,
    this.onDataManagement,
  });

  final VoidCallback onBack;
  final ValueChanged<String> onUnavailable;
  final VoidCallback? onDataManagement;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(appearanceControllerProvider);
    final lock = ref.watch(applicationLockProvider);
    final lockController = ref.read(applicationLockProvider.notifier);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsetsDirectional.fromSTEB(
            24,
            12,
            24,
            MediaQuery.paddingOf(context).bottom + ShellTokens.dockHeight + 48,
          ),
          children: [
            TogetherSecondaryPageHeader(onBack: onBack),
            const SizedBox(height: TogetherSpacing.x24),
            Text('Settings', style: Theme.of(context).textTheme.headlineLarge),
            const SizedBox(height: TogetherSpacing.x24),
            Text(
              'Personalization',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: TogetherSpacing.x12),
            TogetherCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Appearance',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: TogetherSpacing.x12),
                  TogetherSegmentedControl<ThemeMode>(
                    semanticLabel: 'Appearance',
                    selected: mode,
                    segments: const [
                      TogetherSegmentOption(
                        value: ThemeMode.system,
                        label: 'System',
                      ),
                      TogetherSegmentOption(
                        value: ThemeMode.light,
                        label: 'Light',
                      ),
                      TogetherSegmentOption(
                        value: ThemeMode.dark,
                        label: 'Dark',
                      ),
                    ],
                    onSelected: (value) => ref
                        .read(appearanceControllerProvider.notifier)
                        .setMode(value),
                  ),
                ],
              ),
            ),
            const SizedBox(height: TogetherSpacing.x24),
            Text(
              'Privacy & security',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: TogetherSpacing.x12),
            const TogetherCard(
              key: ValueKey('settings-privacy-status'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Personal content is held in this session and is not saved after the app process ends.',
                  ),
                  SizedBox(height: TogetherSpacing.x12),
                  Text(
                    'Encrypted production storage is not enabled yet. Use synthetic data until the required security checks pass.',
                  ),
                  SizedBox(height: TogetherSpacing.x12),
                  Text(
                    'Cycle consent, concealment and deletion are managed separately in Care settings.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: TogetherSpacing.x12),
            TogetherCard(
              key: const ValueKey('settings-application-lock'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Application lock',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: TogetherSpacing.x8),
                  const Text(
                    'This optional screen lock uses Android system authentication. Disabling it or changing its timeout requires Android authentication. Background content concealment and recent-app screenshot protection always stay on. It does not replace encrypted storage.',
                  ),
                  const SizedBox(height: TogetherSpacing.x8),
                  SwitchListTile.adaptive(
                    key: const ValueKey('application-lock-toggle'),
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Application lock'),
                    subtitle: const Text(
                      'Ask Android to authenticate when Together is opened.',
                    ),
                    value: lock.lockEnabled,
                    onChanged: lock.busy
                        ? null
                        : (value) => lockController.setLockEnabled(value),
                  ),
                  const SizedBox(height: TogetherSpacing.x8),
                  Text(
                    'Lock after',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: TogetherSpacing.x8),
                  InputDecorator(
                    key: const ValueKey('application-lock-timeout'),
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<ApplicationLockTimeout>(
                        value: lock.timeout,
                        isExpanded: true,
                        items: ApplicationLockTimeout.values
                            .map(
                              (timeout) => DropdownMenuItem(
                                value: timeout,
                                child: Text(timeout.label),
                              ),
                            )
                            .toList(),
                        onChanged: lock.busy
                            ? null
                            : (value) {
                                if (value != null) {
                                  lockController.setTimeout(value);
                                }
                              },
                      ),
                    ),
                  ),
                  if (lock.settingsMessage.isNotEmpty) ...[
                    const SizedBox(height: TogetherSpacing.x8),
                    Text(
                      lock.settingsMessage,
                      key: const ValueKey('application-lock-settings-message'),
                    ),
                  ],
                  if (lock.lockEnabled) ...[
                    const SizedBox(height: TogetherSpacing.x12),
                    TogetherButton(
                      label: 'Lock now',
                      variant: TogetherButtonVariant.secondary,
                      onPressed: lockController.lockNow,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: TogetherSpacing.x24),
            Text(
              'More settings',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: TogetherSpacing.x12),
            const NotificationPermissionPanel(),
            const SizedBox(height: TogetherSpacing.x12),
            for (final entry in const [
              ('Calendar', Icons.calendar_month_outlined),
              ('Data management', Icons.storage_outlined),
              ('About Together', Icons.info_outline_rounded),
            ]) ...[
              TogetherCard(
                onTap: entry.$1 == 'Data management'
                    ? onDataManagement ?? () => onUnavailable(entry.$1)
                    : () => onUnavailable(entry.$1),
                child: _SpaceEntry(icon: entry.$2, title: entry.$1),
              ),
              const SizedBox(height: TogetherSpacing.x12),
            ],
          ],
        ),
      ),
    );
  }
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
          MediaQuery.paddingOf(context).bottom + ShellTokens.dockHeight + 48,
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
