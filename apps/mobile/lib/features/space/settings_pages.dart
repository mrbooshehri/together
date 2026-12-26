import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/application_state.dart';
import '../../app/shell_widgets.dart';
import '../../design_system/design_system.dart';
import '../../domain/jalali_calendar.dart';
import '../../security/application_lock.dart';
import '../scheduling/notification_permission_panel.dart';

final class AppearanceSettingsPage extends ConsumerWidget {
  const AppearanceSettingsPage({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(appearanceControllerProvider);
    return _SettingsPageFrame(
      title: 'Appearance',
      onBack: onBack,
      children: [
        TogetherGroupedSection(
          title: 'Theme',
          showDividers: false,
          rows: [
            TogetherSegmentedControl<ThemeMode>(
              key: const ValueKey('appearance-theme-selection'),
              semanticLabel: 'Appearance',
              selected: mode,
              segments: [
                TogetherSegmentOption(
                  value: ThemeMode.system,
                  label: 'System',
                  icon: TogetherIconography.of(TogetherSymbol.monitor),
                  key: const ValueKey('appearance-system'),
                ),
                TogetherSegmentOption(
                  value: ThemeMode.light,
                  label: 'Light',
                  icon: TogetherIconography.of(TogetherSymbol.sun),
                  key: const ValueKey('appearance-light'),
                ),
                TogetherSegmentOption(
                  value: ThemeMode.dark,
                  label: 'Dark',
                  icon: TogetherIconography.of(TogetherSymbol.moon),
                  key: const ValueKey('appearance-dark'),
                ),
              ],
              onSelected: (value) => ref
                  .read(appearanceControllerProvider.notifier)
                  .setMode(value),
            ),
          ],
        ),
      ],
    );
  }
}

final class PrivacySecuritySettingsPage extends ConsumerWidget {
  const PrivacySecuritySettingsPage({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lock = ref.watch(applicationLockProvider);
    final lockController = ref.read(applicationLockProvider.notifier);
    return _SettingsPageFrame(
      title: 'Privacy & security',
      onBack: onBack,
      children: [
        TogetherGroupedSection(
          title: 'Storage and protection',
          rows: const [
            TogetherGroupedRow.status(
              key: ValueKey('settings-session-storage-status'),
              title: 'Personal content is session-only.',
              leading: Icon(Icons.info_outline_rounded),
              status: 'Not saved after exit',
            ),
            TogetherGroupedRow.status(
              key: ValueKey('settings-production-storage-status'),
              title: 'Encrypted production storage is gated.',
              leading: Icon(Icons.lock_outline_rounded),
              status: 'Security checks pending',
            ),
            TogetherGroupedRow.status(
              key: ValueKey('settings-mandatory-protection-status'),
              title: 'Background and recent-app content protection.',
              leading: Icon(Icons.visibility_off_outlined),
              status: 'Always on',
            ),
          ],
        ),
        const SizedBox(height: TogetherSpacing.x24),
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
                'Uses Android authentication. Changing lock settings requires authentication; this does not replace encrypted storage.',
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
              Text('Lock after', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: TogetherSpacing.x8),
              InputDecorator(
                key: const ValueKey('application-lock-timeout'),
                decoration: const InputDecoration(border: OutlineInputBorder()),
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
                            if (value != null) lockController.setTimeout(value);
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
      ],
    );
  }
}

final class NotificationsSettingsPage extends StatelessWidget {
  const NotificationsSettingsPage({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => _SettingsPageFrame(
    title: 'Notifications',
    onBack: onBack,
    children: const [NotificationPermissionPanel(showTitle: false)],
  );
}

final class CalendarSettingsPage extends StatefulWidget {
  const CalendarSettingsPage({
    super.key,
    required this.onBack,
    required this.dateSystem,
    required this.onDateSystemChanged,
    required this.onCalendarSources,
  });

  final VoidCallback onBack;
  final CalendarDateSystem dateSystem;
  final ValueChanged<CalendarDateSystem> onDateSystemChanged;
  final VoidCallback onCalendarSources;

  @override
  State<CalendarSettingsPage> createState() => _CalendarSettingsPageState();
}

final class _CalendarSettingsPageState extends State<CalendarSettingsPage> {
  late CalendarDateSystem _dateSystem = widget.dateSystem;

  @override
  void didUpdateWidget(covariant CalendarSettingsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.dateSystem != widget.dateSystem) {
      _dateSystem = widget.dateSystem;
    }
  }

  @override
  Widget build(BuildContext context) => _SettingsPageFrame(
    title: 'Calendar settings',
    onBack: widget.onBack,
    children: [
      Text('Date system', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: TogetherSpacing.x12),
      TogetherCard(
        key: const ValueKey('settings-calendar-date-system'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  TogetherIconography.of(TogetherSymbol.calendarCog),
                  color: Theme.of(context).extension<TogetherPalette>()!.accent,
                ),
                const SizedBox(width: TogetherSpacing.x12),
                Expanded(
                  child: Text(
                    'Display dates as',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: TogetherSpacing.x12),
            TogetherSegmentedControl<CalendarDateSystem>(
              key: const ValueKey('calendar-date-system-selector'),
              semanticLabel: 'Calendar date system',
              selected: _dateSystem,
              segments: const [
                TogetherSegmentOption(
                  value: CalendarDateSystem.gregorian,
                  label: 'Gregorian',
                ),
                TogetherSegmentOption(
                  value: CalendarDateSystem.jalali,
                  label: 'Jalali',
                ),
              ],
              onSelected: (next) {
                setState(() => _dateSystem = next);
                widget.onDateSystemChanged(next);
              },
            ),
          ],
        ),
      ),
      const SizedBox(height: TogetherSpacing.x24),
      TogetherGroupedSection(
        title: 'Device calendars',
        rows: [
          TogetherGroupedRow.destination(
            key: const ValueKey('settings-calendar-sources'),
            title: 'Calendar sources',
            subtitle: 'Choose which calendars appear.',
            leading: const TogetherSymbolIcon(TogetherSymbol.calendarCog),
            onTap: widget.onCalendarSources,
          ),
        ],
      ),
      const SizedBox(height: TogetherSpacing.x8),
      Padding(
        padding: const EdgeInsetsDirectional.only(start: TogetherSpacing.x16),
        child: Text(
          'Device calendar access is optional and read-only.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ),
    ],
  );
}

final class AboutTogetherSettingsPage extends StatelessWidget {
  const AboutTogetherSettingsPage({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => _SettingsPageFrame(
    title: 'About Together',
    onBack: onBack,
    children: const [
      TogetherCard(
        child: Text(
          'Together is an offline-first, AI-free app for helping you be a more thoughtful partner. It organizes information you choose to save and leaves messages and other real-world actions to you.',
        ),
      ),
      SizedBox(height: TogetherSpacing.x12),
      TogetherCard(
        child: Text(
          'Timezone city search includes adapted and filtered GeoNames data from geonames.org. GeoNames data is licensed under CC BY 4.0: https://creativecommons.org/licenses/by/4.0/.',
        ),
      ),
    ],
  );
}

final class _SettingsPageFrame extends StatelessWidget {
  const _SettingsPageFrame({
    required this.title,
    required this.onBack,
    required this.children,
  });

  final String title;
  final VoidCallback onBack;
  final List<Widget> children;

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
          ...children,
        ],
      ),
    ),
  );
}
