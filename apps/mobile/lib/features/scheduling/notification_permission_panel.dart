import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../design_system/design_system.dart';
import 'reminder_notification_scheduler.dart';

final class NotificationPermissionPanel extends ConsumerStatefulWidget {
  const NotificationPermissionPanel({
    super.key,
    this.showTitle = true,
    this.compact = false,
    this.hideWhenDeliveryAvailable = false,
    this.deliveryGateOpen = false,
    this.onOpenSettings,
  });

  final bool showTitle;
  final bool compact;
  final bool hideWhenDeliveryAvailable;
  final bool deliveryGateOpen;
  final VoidCallback? onOpenSettings;

  @override
  ConsumerState<NotificationPermissionPanel> createState() =>
      _NotificationPermissionPanelState();
}

final class _NotificationPermissionPanelState
    extends ConsumerState<NotificationPermissionPanel>
    with WidgetsBindingObserver {
  NotificationPermissionState? _state;
  bool _working = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_refresh());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_refresh());
  }

  Future<void> _refresh() async {
    final value = await ref
        .read(notificationPermissionControllerProvider)
        .state();
    if (mounted) setState(() => _state = value);
  }

  Future<void> _act() async {
    if (_working) return;
    setState(() => _working = true);
    final controller = ref.read(notificationPermissionControllerProvider);
    try {
      final current = _state ?? await controller.state();
      if (current == NotificationPermissionState.notRequested) {
        final result = await controller.request();
        if (!mounted) return;
        setState(() {
          _state = switch (result) {
            NotificationPermissionRequestResult.granted =>
              NotificationPermissionState.granted,
            NotificationPermissionRequestResult.denied =>
              NotificationPermissionState.denied,
            NotificationPermissionRequestResult.dismissed =>
              NotificationPermissionState.dismissed,
            NotificationPermissionRequestResult.settingsRequired =>
              NotificationPermissionState.denied,
            NotificationPermissionRequestResult.unavailable =>
              NotificationPermissionState.unavailable,
          };
        });
      } else if (current == NotificationPermissionState.unavailable) {
        final refreshed = await controller.state();
        if (mounted) setState(() => _state = refreshed);
      } else {
        await controller.openSettings();
      }
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = _state;
    if (widget.compact) {
      if (widget.hideWhenDeliveryAvailable) {
        if (widget.deliveryGateOpen &&
            state == NotificationPermissionState.granted) {
          return const SizedBox.shrink();
        }
        final permissionNeedsSettings =
            widget.deliveryGateOpen &&
            state != null &&
            state != NotificationPermissionState.granted &&
            state != NotificationPermissionState.unavailable;
        final heading = widget.deliveryGateOpen
            ? 'Reminder delivery is unavailable'
            : 'Reminder delivery is not active';
        final explanation = switch (state) {
          NotificationPermissionState.granted => 'Android permission is granted, but Together reminder delivery remains behind its security gate.',
          NotificationPermissionState.notRequested =>
            widget.deliveryGateOpen
                ? 'Android notification permission is needed before reminders can be delivered.'
                : 'Together delivery remains behind its security gate. Android permission has not been requested.',
          NotificationPermissionState.denied =>
            widget.deliveryGateOpen
                ? 'Android notification permission is off. Open Notifications settings to review it.'
                : 'Android permission is off, and Together delivery remains behind its security gate.',
          NotificationPermissionState.dismissed =>
            widget.deliveryGateOpen
                ? 'The Android permission prompt was dismissed. You can review it in Notifications settings.'
                : 'The Android permission prompt was dismissed. Together delivery also remains behind its security gate.',
          NotificationPermissionState.revoked ||
          NotificationPermissionState.disabled =>
            widget.deliveryGateOpen
                ? 'Android notification permission is off. Open Notifications settings to review it.'
                : 'Android permission is off, and Together delivery remains behind its security gate.',
          NotificationPermissionState.unavailable =>
            widget.deliveryGateOpen
                ? 'Android notification permission could not be checked.'
                : 'Together delivery remains behind its security gate. Android permission could not be checked.',
          null =>
            widget.deliveryGateOpen
                ? 'Android notification permission is still being checked.'
                : 'Together delivery remains behind its security gate. Android permission status is still being checked.',
        };
        final theme = Theme.of(context);
        final canOpenSettings =
            permissionNeedsSettings && widget.onOpenSettings != null;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              key: const ValueKey('reminder-delivery-unavailable-notice'),
              padding: const EdgeInsets.all(TogetherSpacing.x16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(TogetherRadius.medium),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final stackAction =
                      constraints.maxWidth < 420 ||
                      MediaQuery.textScalerOf(context).scale(14) > 18;
                  final copy = Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TogetherSymbolIcon(
                        TogetherSymbol.bellOff,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: TogetherSpacing.x12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(heading, style: theme.textTheme.titleSmall),
                            const SizedBox(height: TogetherSpacing.x4),
                            Text(explanation, style: theme.textTheme.bodySmall),
                          ],
                        ),
                      ),
                      if (canOpenSettings && !stackAction)
                        TextButton(
                          onPressed: widget.onOpenSettings,
                          child: const Text('Settings'),
                        ),
                    ],
                  );
                  if (!canOpenSettings || !stackAction) return copy;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      copy,
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TextButton(
                          onPressed: widget.onOpenSettings,
                          child: const Text('Settings'),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: TogetherSpacing.x16),
          ],
        );
      }
      final granted = state == NotificationPermissionState.granted;
      final explanation = switch (state) {
        null => 'Checking Android notification permission…',
        NotificationPermissionState.granted =>
          'Android permission is granted; reminder delivery is not active.',
        NotificationPermissionState.notRequested => 'Android permission has not been requested. Reminder delivery is not active.',
        NotificationPermissionState.denied => 'Android notification permission was denied. Reminder delivery is not active.',
        NotificationPermissionState.dismissed => 'The Android permission prompt was dismissed. Reminder delivery is not active.',
        NotificationPermissionState.revoked ||
        NotificationPermissionState.disabled => 'Android notification permission is off. Reminder delivery is not active.',
        NotificationPermissionState.unavailable => 'Android notification permission is unavailable. Reminder delivery is not active.',
      };
      return TogetherCard(
        key: const ValueKey('notification-permission-compact-status'),
        padding: const EdgeInsets.all(TogetherSpacing.x16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              TogetherIconography.of(TogetherSymbol.alarmClock),
              color: Theme.of(context).extension<TogetherPalette>()!.accent,
            ),
            const SizedBox(width: TogetherSpacing.x12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Reminder delivery',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: TogetherSpacing.x4),
                  Text(
                    explanation,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            if (!granted && state != null && widget.onOpenSettings != null)
              TextButton(
                onPressed: widget.onOpenSettings,
                child: const Text('Settings'),
              ),
          ],
        ),
      );
    }
    final details = switch (state) {
      null => ('Checking Android notification permission…', 'Checking…'),
      NotificationPermissionState.notRequested => (
        'Choose Enable notifications to see Android’s permission dialog. This only grants OS permission; Together reminder delivery remains behind its security gate.',
        'Enable notifications',
      ),
      NotificationPermissionState.granted => (
        'Android allows notifications. Reminder delivery remains disabled until Together’s security checks pass.',
        'Manage Android settings',
      ),
      NotificationPermissionState.denied => (
        'Notifications were not allowed. Together will not ask again here; you can change this in Android settings.',
        'Open Android settings',
      ),
      NotificationPermissionState.dismissed => (
        'The permission prompt was dismissed. Together will not repeat it; you can manage notifications in Android settings.',
        'Open Android settings',
      ),
      NotificationPermissionState.revoked => (
        'Notification permission was turned off in Android settings. Reminder delivery remains disabled until Together’s security checks pass.',
        'Open Android settings',
      ),
      NotificationPermissionState.disabled => (
        'Notifications are turned off for Together in Android settings.',
        'Open Android settings',
      ),
      NotificationPermissionState.unavailable => (
        'Android notification permission is unavailable right now.',
        'Check again',
      ),
    };

    return TogetherCard(
      key: const ValueKey('notification-permission-panel'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.showTitle) ...[
            Text(
              'Notifications',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: TogetherSpacing.x8),
          ],
          Text(details.$1),
          const SizedBox(height: TogetherSpacing.x12),
          TogetherButton(
            label: details.$2,
            variant: TogetherButtonVariant.secondary,
            onPressed: _working || state == null ? null : _act,
          ),
        ],
      ),
    );
  }
}
