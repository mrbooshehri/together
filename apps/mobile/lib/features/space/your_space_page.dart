import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/application_state.dart';
import '../../app/shell_widgets.dart';
import '../../design_system/design_system.dart';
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

final class AvailabilityPage extends StatelessWidget {
  const AvailabilityPage({
    super.key,
    required this.onBack,
    required this.onUnavailable,
  });

  final VoidCallback onBack;
  final ValueChanged<String> onUnavailable;

  @override
  Widget build(BuildContext context) => _DestinationCollectionPage(
    title: 'Availability',
    subtitle: 'Make room for time together.',
    onBack: onBack,
    entries: const [
      ('My schedule', Icons.event_available_outlined),
      ('Her schedule', Icons.calendar_month_outlined),
      ('Exceptions', Icons.event_busy_outlined),
      ('Shared availability', Icons.people_outline_rounded),
      ('Holidays', Icons.celebration_outlined),
    ],
    onSelected: onUnavailable,
    unavailableDescription: 'Availability management is not available yet. No schedule has been created here.',
  );
}

final class SettingsPage extends ConsumerWidget {
  const SettingsPage({
    super.key,
    required this.onBack,
    required this.onUnavailable,
  });

  final VoidCallback onBack;
  final ValueChanged<String> onUnavailable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(appearanceControllerProvider);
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
              'More settings',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: TogetherSpacing.x12),
            for (final entry in const [
              ('Notifications', Icons.notifications_none_rounded),
              ('Calendar', Icons.calendar_month_outlined),
              ('Privacy & security', Icons.shield_outlined),
              ('Data management', Icons.storage_outlined),
              ('About Together', Icons.info_outline_rounded),
            ]) ...[
              TogetherCard(
                onTap: () => onUnavailable(entry.$1),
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
    this.description,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final VoidCallback onBack;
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
            title: 'This section is not available yet.',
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

final class _DestinationCollectionPage extends StatelessWidget {
  const _DestinationCollectionPage({
    required this.title,
    required this.subtitle,
    required this.onBack,
    required this.entries,
    required this.onSelected,
    required this.unavailableDescription,
  });

  final String title;
  final String subtitle;
  final VoidCallback onBack;
  final List<(String, IconData)> entries;
  final ValueChanged<String> onSelected;
  final String unavailableDescription;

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
          const SizedBox(height: TogetherSpacing.x8),
          Text(subtitle),
          const SizedBox(height: TogetherSpacing.x24),
          for (final entry in entries) ...[
            TogetherCard(
              onTap: () => onSelected(entry.$1),
              child: _SpaceEntry(icon: entry.$2, title: entry.$1),
            ),
            const SizedBox(height: TogetherSpacing.x12),
          ],
          TogetherEmptyState(
            icon: Icons.schedule_outlined,
            title: 'Availability is not set up.',
            description: unavailableDescription,
          ),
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
