import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/application_state.dart';
import '../../app/calendar_date_system_scope.dart';
import '../../app/shell_widgets.dart';
import '../../design_system/design_system.dart';
import '../../domain/planning_models.dart';
import '../../domain/reminder_models.dart';
import '../../domain/message_reminder.dart';
import '../../domain/reminder_reconciliation.dart';
import '../../domain/repository_contracts.dart';
import '../../domain/value_types.dart';
import '../messages/message_treasury_providers.dart';
import '../calendar/calendar_scheduled_records.dart';
import 'scheduling_data_providers.dart';
import 'reminder_notification_scheduler.dart';
import 'notification_permission_panel.dart';

enum ReminderIndexFilter { all, general, messages }

enum _ReminderCreateChoice { general, occasion }

final class RemindersPage extends ConsumerStatefulWidget {
  const RemindersPage({
    super.key,
    required this.application,
    required this.onBack,
    this.onOpenMessage,
    this.onOpenNotificationSettings,
  });
  final ApplicationSessions application;
  final VoidCallback onBack;
  final ValueChanged<UuidV4>? onOpenMessage;
  final VoidCallback? onOpenNotificationSettings;

  @override
  ConsumerState<RemindersPage> createState() => _RemindersPageState();
}

final class _RemindersPageState extends ConsumerState<RemindersPage> {
  ReminderIndexFilter _filter = ReminderIndexFilter.all;

  ApplicationSessions get application => widget.application;
  VoidCallback get onBack => widget.onBack;
  ValueChanged<UuidV4>? get onOpenMessage => widget.onOpenMessage;
  VoidCallback? get onOpenNotificationSettings =>
      widget.onOpenNotificationSettings;

  @override
  Widget build(BuildContext context) {
    final reminders = ref.watch(reminderDefinitionsProvider(application));
    final messageReminders = ref.watch(
      allMessageRemindersProvider(application),
    );
    final messages = ref.watch(messagesProvider(application));
    final occasions = ref.watch(planningOccasionsProvider(application));
    final currentDate = application.clock();
    final start = LocalDate(
      currentDate.year,
      currentDate.month,
      currentDate.day,
    );
    final end = reminderOccurrenceWindowEndInclusive(start, 30);
    final occurrenceRange = RepositoryDateRange(start, end);
    final reconciliation = ref.watch(
      reminderOccurrenceReconciliationProvider((application, start, 30)),
    );
    final occurrences = ref.watch(
      reminderOccurrencesProvider((
        application,
        ReminderOccurrenceQuery(dateRange: occurrenceRange),
      )),
    );
    return Scaffold(
      body: SafeArea(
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
            Text('Reminders', style: Theme.of(context).textTheme.headlineLarge),
            const SizedBox(height: TogetherSpacing.x8),
            const Text(
              'Manage general and message-linked reminders in one place.',
            ),
            const SizedBox(height: TogetherSpacing.x16),
            NotificationPermissionPanel(
              compact: true,
              onOpenSettings: onOpenNotificationSettings,
            ),
            const SizedBox(height: TogetherSpacing.x16),
            Wrap(
              spacing: TogetherSpacing.x8,
              children: [
                for (final (filter, label) in [
                  (ReminderIndexFilter.all, 'All'),
                  (ReminderIndexFilter.general, 'General'),
                  (ReminderIndexFilter.messages, 'Messages'),
                ])
                  TogetherFilterPill(
                    key: ValueKey('reminder-filter-${filter.name}'),
                    label: label,
                    selected: _filter == filter,
                    compact: true,
                    onPressed: () => setState(() => _filter = filter),
                  ),
              ],
            ),
            if (_filter != ReminderIndexFilter.messages) ...[
              const SizedBox(height: TogetherSpacing.x16),
              reminders.when(
                loading: () => const TogetherCard(
                  child: TogetherLoadingState(label: 'Loading reminders'),
                ),
                error: (_, _) => const TogetherEmptyState(
                  icon: Icons.notifications_off_outlined,
                  title: 'Reminders are unavailable.',
                  description: 'Try again when Scheduling is available.',
                ),
                data: (items) => items.isEmpty
                    ? TogetherEmptyState(
                        icon: TogetherIconography.of(TogetherSymbol.alarmClock),
                        title:
                            _filter == ReminderIndexFilter.general ||
                                (messageReminders.value?.isNotEmpty ?? false)
                            ? 'No general reminders yet.'
                            : 'No reminders yet.',
                        description:
                            'Create a general reminder or choose an occasion.',
                        action: TogetherButton(
                          key: const ValueKey('reminders-empty-add'),
                          label: 'Add reminder',
                          leadingSymbol: TogetherSymbol.plus,
                          onPressed: () => unawaited(
                            _chooseCreation(
                              context,
                              ref,
                              occasions.value ?? const [],
                            ),
                          ),
                        ),
                      )
                    : Column(
                        children: [
                          TogetherResponsiveActionHeader(
                            title: 'Your reminders',
                            actionLabel: 'Add reminder',
                            actionSymbol: TogetherSymbol.plus,
                            actionKey: const ValueKey(
                              'reminders-populated-add',
                            ),
                            onAction: () => unawaited(
                              _chooseCreation(
                                context,
                                ref,
                                occasions.value ?? const [],
                              ),
                            ),
                          ),
                          const SizedBox(height: TogetherSpacing.x12),
                          for (final reminder in items)
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: TogetherSpacing.x12,
                              ),
                              child: TogetherCard(
                                child: Row(
                                  children: [
                                    const Icon(Icons.notifications_outlined),
                                    const SizedBox(width: TogetherSpacing.x12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            reminder.title,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium,
                                          ),
                                          Text(
                                            '${reminder.trigger.strategyCode} · ${reminder.enabled ? 'Enabled' : 'Disabled'} · Delivery not scheduled',
                                          ),
                                        ],
                                      ),
                                    ),
                                    PopupMenuButton<String>(
                                      tooltip: 'Reminder options',
                                      onSelected: (value) async {
                                        if (value == 'edit') {
                                          if (_canEditGeneralReminder(
                                            reminder,
                                          )) {
                                            await _editGeneral(
                                              context,
                                              ref,
                                              reminder,
                                            );
                                          } else if (_canEditOccasionReminder(
                                                reminder,
                                              ) &&
                                              occasions.value != null) {
                                            await _editOccasion(
                                              context,
                                              ref,
                                              reminder,
                                              occasions.value!,
                                            );
                                          }
                                          return;
                                        }
                                        final commands = ref.read(
                                          schedulingCommandsProvider(
                                            application,
                                          ),
                                        );
                                        if (value == 'enable') {
                                          final now = UtcInstant.fromDateTime(
                                            application.clock(),
                                          );
                                          await commands.saveReminder(
                                            ReminderDefinition(
                                              id: reminder.id,
                                              title: reminder.title,
                                              trigger: reminder.trigger,
                                              recurrence: reminder.recurrence,
                                              enabled: true,
                                              createdAt: reminder.createdAt,
                                              modifiedAt:
                                                  now.compareTo(
                                                        reminder.createdAt,
                                                      ) <
                                                      0
                                                  ? reminder.createdAt
                                                  : now,
                                            ),
                                          );
                                          return;
                                        }
                                        if (value == 'disable') {
                                          await commands.disableReminder(
                                            reminder.id,
                                          );
                                        }
                                        if (value == 'delete') {
                                          final scheduler = ref.read(
                                            reminderNotificationSchedulerProvider,
                                          );
                                          for (final occurrence
                                              in occurrences.asData?.value ??
                                                  const <
                                                    ReminderOccurrence
                                                  >[]) {
                                            if (occurrence.reminderId ==
                                                    reminder.id &&
                                                occurrence.notificationId !=
                                                    null) {
                                              await scheduler.cancel(
                                                occurrence.notificationId!,
                                              );
                                            }
                                          }
                                          await commands
                                              .deleteReminderAndHistory(
                                                reminder.id,
                                              );
                                        }
                                      },
                                      itemBuilder: (_) => [
                                        if (reminder.enabled)
                                          const PopupMenuItem(
                                            value: 'disable',
                                            child: Text('Disable reminder'),
                                          ),
                                        if (!reminder.enabled)
                                          const PopupMenuItem(
                                            value: 'enable',
                                            child: Text('Enable reminder'),
                                          ),
                                        if (_canEditGeneralReminder(reminder) ||
                                            _canEditOccasionReminder(reminder))
                                          const PopupMenuItem(
                                            value: 'edit',
                                            child: Text('Edit reminder'),
                                          ),
                                        const PopupMenuItem(
                                          value: 'delete',
                                          child: Text('Delete reminder'),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
              ),
            ],
            if (_filter != ReminderIndexFilter.general) ...[
              const SizedBox(height: TogetherSpacing.x12),
              Text(
                'Message reminders',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: TogetherSpacing.x8),
              const Text(
                'Managed with their authored message in Message Treasury.',
              ),
              const SizedBox(height: TogetherSpacing.x12),
              messageReminders.when(
                loading: () => const TogetherLoadingState(
                  label: 'Loading message reminders',
                ),
                error: (_, _) => const TogetherEmptyState(
                  icon: Icons.notifications_off_outlined,
                  title: 'Message reminders are unavailable.',
                  description: 'Authored messages remain in Message Treasury.',
                ),
                data: (items) {
                  final messageById = {
                    for (final message in messages.value ?? const [])
                      message.id: message,
                  };
                  final occasionsById = {
                    for (final occasion
                        in occasions.value ?? const <Occasion>[])
                      occasion.id: occasion,
                  };
                  final ordered =
                      items
                          .where(
                            (item) => messageById.containsKey(item.messageId),
                          )
                          .toList()
                        ..sort((left, right) {
                          final leftDate = _messageReminderDate(
                            left,
                            occasionsById,
                          );
                          final rightDate = _messageReminderDate(
                            right,
                            occasionsById,
                          );
                          if (leftDate != null && rightDate != null) {
                            final byDate = leftDate.compareTo(rightDate);
                            if (byDate != 0) return byDate;
                          } else if (leftDate != null) {
                            return -1;
                          } else if (rightDate != null) {
                            return 1;
                          }
                          return left.id.value.compareTo(right.id.value);
                        });
                  if (ordered.isEmpty && _filter == ReminderIndexFilter.all) {
                    return reminders.value?.isNotEmpty ?? false
                        ? const Text('No message reminders yet.')
                        : const SizedBox.shrink();
                  }
                  if (ordered.isEmpty) {
                    return const TogetherEmptyState(
                      icon: Icons.mark_email_unread_outlined,
                      title: 'No message reminders yet.',
                      description: 'Message-linked reminders stay with their authored messages.',
                    );
                  }
                  final locale = Localizations.localeOf(context).toString();
                  return Column(
                    children: [
                      for (final reminder in ordered)
                        Padding(
                          padding: const EdgeInsets.only(
                            bottom: TogetherSpacing.x12,
                          ),
                          child: TogetherCard(
                            child: Semantics(
                              button: onOpenMessage != null,
                              label:
                                  'Message reminder, ${_messageReminderStatus(reminder.status)}',
                              child: InkWell(
                                onTap: onOpenMessage == null
                                    ? null
                                    : () => onOpenMessage!(reminder.messageId),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.mark_email_unread_outlined,
                                    ),
                                    const SizedBox(width: TogetherSpacing.x12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Message reminder',
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium,
                                          ),
                                          Text(
                                            '${_messageReminderTiming(context, reminder, occasionsById, locale)} · ${_messageReminderStatus(reminder.status)} · Delivery not scheduled',
                                          ),
                                          const Text('Message Treasury'),
                                        ],
                                      ),
                                    ),
                                    if (onOpenMessage != null)
                                      const Icon(Icons.chevron_right_rounded),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
            if (_filter != ReminderIndexFilter.messages) ...[
              const SizedBox(height: TogetherSpacing.x24),
              Text(
                'Coming up',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: TogetherSpacing.x12),
              reconciliation.when(
                loading: () => const TogetherCard(
                  child: TogetherLoadingState(
                    label: 'Preparing upcoming reminders',
                  ),
                ),
                error: (_, _) => const TogetherEmptyState(
                  icon: Icons.notifications_off_outlined,
                  title: 'Upcoming reminders are unavailable.',
                  description: 'Your reminder definitions are still here.',
                ),
                data: (_) => occurrences.when(
                  loading: () => const TogetherCard(
                    child: TogetherLoadingState(
                      label: 'Loading upcoming reminders',
                    ),
                  ),
                  error: (_, _) => const TogetherEmptyState(
                    icon: Icons.notifications_off_outlined,
                    title: 'Upcoming reminders are unavailable.',
                    description: 'Your reminder definitions are still here.',
                  ),
                  data: (items) {
                    final upcoming = items
                        .where(
                          (item) =>
                              item.deliveryState ==
                                  ReminderDeliveryState.pending ||
                              item.deliveryState ==
                                  ReminderDeliveryState.scheduled,
                        )
                        .toList();
                    final definitions = {
                      for (final value
                          in reminders.value ?? <ReminderDefinition>[])
                        value.id: value,
                    };
                    final occasionIndex = {
                      for (final value in occasions.value ?? <Occasion>[])
                        value.id: value,
                    };
                    final locale = Localizations.localeOf(context).toString();
                    (DateTime, TimeOfDay?)? targetFor(
                      ReminderOccurrence occurrence,
                    ) {
                      final reminder = definitions[occurrence.reminderId];
                      return reminder == null
                          ? null
                          : reminderOccurrenceTarget(
                              occurrence,
                              reminder,
                              occasionIndex,
                            );
                    }

                    DateTime displayDate(ReminderOccurrence occurrence) =>
                        targetFor(occurrence)?.$1 ??
                        DateTime(
                          occurrence.recurrenceDate.year,
                          occurrence.recurrenceDate.month,
                          occurrence.recurrenceDate.day,
                        );

                    upcoming.sort((left, right) {
                      final byTarget = displayDate(left)
                          .compareTo(displayDate(right));
                      return byTarget != 0
                          ? byTarget
                          : left.logicalIdentity.compareTo(
                              right.logicalIdentity,
                            );
                    });

                    Widget occurrenceTile(ReminderOccurrence occurrence) {
                      final reminder = definitions[occurrence.reminderId];
                      final target = targetFor(occurrence);
                      final timing = target == null
                          ? 'Schedule unavailable'
                          : '${context.formatCalendarDate(target.$1, locale: locale)}${target.$2 == null ? '' : ' · ${DateFormat.jm(locale).format(target.$1)}'}';
                      return Padding(
                        padding: const EdgeInsets.only(
                          bottom: TogetherSpacing.x12,
                        ),
                        child: TogetherCard(
                          child: Row(
                            children: [
                              const Icon(Icons.notifications_none_rounded),
                              const SizedBox(width: TogetherSpacing.x12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      reminder?.title ?? 'Reminder',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                    Text('$timing · Delivery not scheduled'),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    if (upcoming.isEmpty) {
                      return const TogetherEmptyState(
                        icon: Icons.event_available_outlined,
                        title: 'Nothing coming up in the next 30 days.',
                        description:
                            'Your reminder definitions remain available above.',
                      );
                    }
                    return Column(
                      children: [
                        for (final occurrence in upcoming)
                          occurrenceTile(occurrence),
                      ],
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _create(
    BuildContext context,
    WidgetRef ref,
    List<Occasion> occasions,
  ) async {
    final draft = await showTogetherModal<(String, Occasion, int)>(
      context,
      (_) => _OccasionReminderEditor(occasions: occasions),
    );
    if (draft == null || !context.mounted) return;
    final now = UtcInstant.fromDateTime(application.clock());
    final reminder = ReminderDefinition(
      id: SecureUuidV4Generator().next(),
      title: draft.$1,
      trigger: EventReminderTrigger(
        occasionId: draft.$2.id,
        stages: [
          ReminderTriggerStage(id: 'occasion_lead', offsetMinutes: draft.$3),
        ],
      ),
      recurrence: ReminderRecurrenceRule.once(date: draft.$2.date),
      createdAt: now,
      modifiedAt: now,
    );
    await ref
        .read(schedulingCommandsProvider(application))
        .saveReminder(reminder);
  }

  Future<void> _chooseCreation(
    BuildContext context,
    WidgetRef ref,
    List<Occasion> occasions,
  ) async {
    final choice = await showTogetherModal<_ReminderCreateChoice>(
      context,
      (_) => _ReminderCreationSheet(hasOccasions: occasions.isNotEmpty),
    );
    if (!context.mounted || choice == null) return;
    switch (choice) {
      case _ReminderCreateChoice.general:
        await _createGeneral(context, ref);
      case _ReminderCreateChoice.occasion:
        if (occasions.isNotEmpty) await _create(context, ref, occasions);
    }
  }

  Future<void> _editOccasion(
    BuildContext context,
    WidgetRef ref,
    ReminderDefinition reminder,
    List<Occasion> occasions,
  ) async {
    if (!_canEditOccasionReminder(reminder)) return;
    final trigger = reminder.trigger as EventReminderTrigger;
    final stage = trigger.stages.single;
    final occasion = occasions
        .where((item) => item.id == trigger.occasionId)
        .firstOrNull;
    if (occasion == null) return;
    final draft = await showTogetherModal<(String, Occasion, int)>(
      context,
      (_) => _OccasionReminderEditor(
        occasions: occasions,
        initialTitle: reminder.title,
        initialOccasion: occasion,
        initialOffset: stage.offsetMinutes,
        isEditing: true,
      ),
    );
    if (draft == null || !context.mounted) return;
    final now = UtcInstant.fromDateTime(application.clock());
    await ref
        .read(schedulingCommandsProvider(application))
        .saveReminder(
          ReminderDefinition(
            id: reminder.id,
            title: draft.$1,
            trigger: EventReminderTrigger(
              occasionId: draft.$2.id,
              stages: [
                ReminderTriggerStage(id: stage.id, offsetMinutes: draft.$3),
              ],
            ),
            recurrence: ReminderRecurrenceRule.once(date: draft.$2.date),
            enabled: reminder.enabled,
            createdAt: reminder.createdAt,
            modifiedAt: now.compareTo(reminder.createdAt) < 0
                ? reminder.createdAt
                : now,
          ),
        );
  }

  Future<void> _createGeneral(BuildContext context, WidgetRef ref) async {
    await createGeneralReminderFromQuickAction(context, ref, application);
  }

  Future<void> _editGeneral(
    BuildContext context,
    WidgetRef ref,
    ReminderDefinition reminder,
  ) async {
    if (!_canEditGeneralReminder(reminder)) return;
    final trigger = reminder.trigger as SpontaneousReminderTrigger;
    final draft = await showTogetherModal<(String, int)>(
      context,
      (_) => _GeneralReminderEditor(
        initialTitle: reminder.title,
        initialIntervalDays: trigger.minimumIntervalDays,
        isEditing: true,
      ),
    );
    if (draft == null || !context.mounted) return;
    final now = UtcInstant.fromDateTime(application.clock());
    await ref
        .read(schedulingCommandsProvider(application))
        .saveReminder(
          ReminderDefinition(
            id: reminder.id,
            title: draft.$1,
            trigger: SpontaneousReminderTrigger(
              minimumIntervalDays: draft.$2,
              maximumIntervalDays: draft.$2,
              eligibleContexts: trigger.eligibleContexts,
              cooldownDays: trigger.cooldownDays,
            ),
            recurrence: ReminderRecurrenceRule.daily(
              anchorDate: reminder.recurrence.anchorDate,
              interval: draft.$2,
            ),
            enabled: reminder.enabled,
            createdAt: reminder.createdAt,
            modifiedAt: now.compareTo(reminder.createdAt) < 0
                ? reminder.createdAt
                : now,
          ),
        );
  }
}

final class _ReminderCreationSheet extends StatelessWidget {
  const _ReminderCreationSheet({required this.hasOccasions});

  final bool hasOccasions;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsetsDirectional.fromSTEB(24, 8, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Add reminder',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: TogetherSpacing.x8),
          Text(
            'Choose what you would like to remember.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: TogetherSpacing.x16),
          _ReminderCreationOption(
            title: 'General reminder',
            description: 'A reminder you choose and manage.',
            icon: TogetherSymbol.alarmClock,
            onTap: () =>
                Navigator.of(context).pop(_ReminderCreateChoice.general),
          ),
          const SizedBox(height: TogetherSpacing.x8),
          _ReminderCreationOption(
            title: 'Occasion reminder',
            description: hasOccasions
                ? 'Connect a reminder to an existing occasion.'
                : 'Add an occasion in Calendar before creating an occasion reminder.',
            icon: TogetherSymbol.partyPopper,
            enabled: hasOccasions,
            onTap: hasOccasions
                ? () =>
                      Navigator.of(context).pop(_ReminderCreateChoice.occasion)
                : null,
          ),
        ],
      ),
    ),
  );
}

final class _ReminderCreationOption extends StatelessWidget {
  const _ReminderCreationOption({
    required this.title,
    required this.description,
    required this.icon,
    required this.onTap,
    this.enabled = true,
  });

  final String title;
  final String description;
  final TogetherSymbol icon;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = enabled
        ? theme.colorScheme.onSurface
        : theme.colorScheme.onSurfaceVariant;
    return Semantics(
      button: true,
      enabled: enabled,
      child: Material(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(TogetherRadius.medium),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(TogetherRadius.medium),
          overlayColor: TogetherInteractionFeedback.overlay(context),
          child: Padding(
            padding: const EdgeInsets.all(TogetherSpacing.x16),
            child: Row(
              children: [
                TogetherSymbolIcon(icon, color: color),
                const SizedBox(width: TogetherSpacing.x12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: color,
                        ),
                      ),
                      const SizedBox(height: TogetherSpacing.x4),
                      Text(
                        description,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: color,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: color),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

LocalDate? _messageReminderDate(
  MessageReminder reminder,
  Map<UuidV4, Occasion> occasions,
) {
  if (reminder.scheduleKind == MessageReminderScheduleKind.specificDate) {
    return reminder.date;
  }
  final occasion = occasions[reminder.occasionId];
  if (occasion == null) return null;
  return reminder.resolveDate(occasion.date);
}

String _messageReminderTiming(
  BuildContext context,
  MessageReminder reminder,
  Map<UuidV4, Occasion> occasions,
  String locale,
) {
  final date = _messageReminderDate(reminder, occasions);
  if (date == null) return 'Timing unavailable';
  final value = DateTime(date.year, date.month, date.day);
  final time = TimeOfDay(
    hour: reminder.time.hour,
    minute: reminder.time.minute,
  );
  return '${context.formatCalendarDate(value, locale: locale)} · ${MaterialLocalizations.of(context).formatTimeOfDay(time)}';
}

String _messageReminderStatus(MessageReminderStatus status) => switch (status) {
  MessageReminderStatus.active => 'Enabled',
  MessageReminderStatus.paused => 'Paused',
  MessageReminderStatus.suspended => 'Unavailable',
  MessageReminderStatus.cancelled => 'Cancelled',
  MessageReminderStatus.completed => 'Completed',
};

bool _canEditGeneralReminder(ReminderDefinition reminder) {
  final trigger = reminder.trigger;
  return trigger is SpontaneousReminderTrigger &&
      trigger.minimumIntervalDays == trigger.maximumIntervalDays &&
      reminder.recurrence.frequency == ReminderRecurrenceFrequency.daily &&
      reminder.recurrence.interval == trigger.minimumIntervalDays;
}

bool _canEditOccasionReminder(ReminderDefinition reminder) =>
    reminder.trigger is EventReminderTrigger &&
    (reminder.trigger as EventReminderTrigger).stages.length == 1 &&
    reminder.recurrence.frequency == ReminderRecurrenceFrequency.once;

final class _OccasionReminderEditor extends StatefulWidget {
  const _OccasionReminderEditor({
    required this.occasions,
    this.initialTitle = '',
    this.initialOccasion,
    this.initialOffset = -1440,
    this.isEditing = false,
  });

  final List<Occasion> occasions;
  final String initialTitle;
  final Occasion? initialOccasion;
  final int initialOffset;
  final bool isEditing;

  @override
  State<_OccasionReminderEditor> createState() =>
      _OccasionReminderEditorState();
}

final class _OccasionReminderEditorState
    extends State<_OccasionReminderEditor> {
  late final _title = TextEditingController(text: widget.initialTitle);
  late Occasion _selected = widget.initialOccasion ?? widget.occasions.first;
  late var _offset = widget.initialOffset;
  var _titleRequired = false;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TogetherModalScrollContent(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.isEditing ? 'Edit occasion reminder' : 'Occasion reminder',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _title,
          onChanged: (_) => setState(() => _titleRequired = false),
          decoration: const InputDecoration(labelText: 'Reminder name'),
        ),
        if (_titleRequired) ...[
          const SizedBox(height: 4),
          Text(
            'Enter a reminder name to continue.',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: Theme.of(context).colorScheme.error),
          ),
        ],
        const SizedBox(height: 12),
        DropdownButtonFormField<Occasion>(
          initialValue: _selected,
          decoration: const InputDecoration(labelText: 'Occasion'),
          items: [
            for (final occasion in widget.occasions)
              DropdownMenuItem(value: occasion, child: Text(occasion.title)),
          ],
          onChanged: (value) {
            if (value != null) {
              setState(() {
                _selected = value;
                if (value.time == null && _offset == -60) _offset = -1440;
              });
            }
          },
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<int>(
          initialValue: _offset,
          decoration: const InputDecoration(labelText: 'Remind me'),
          items: [
            if (_selected.time != null)
              DropdownMenuItem(value: -60, child: Text('1 hour before')),
            DropdownMenuItem(value: -1440, child: Text('1 day before')),
            DropdownMenuItem(value: -10080, child: Text('1 week before')),
            DropdownMenuItem(value: 0, child: Text('On the day')),
          ],
          onChanged: (value) {
            if (value != null) setState(() => _offset = value);
          },
        ),
        const SizedBox(height: 16),
        TogetherEditorActionFooter(
          secondaryLabel: 'Cancel',
          onSecondary: () => Navigator.of(context, rootNavigator: true).pop(),
          primaryLabel: widget.isEditing ? 'Update reminder' : 'Save reminder',
          onPrimary: () {
            final title = _title.text.trim();
            if (title.isEmpty) {
              setState(() => _titleRequired = true);
              return;
            }
            Navigator.of(
              context,
              rootNavigator: true,
            ).pop((title, _selected, _offset));
          },
        ),
      ],
    ),
  );
}

/// Opens the canonical general-reminder editor and saves through Scheduling.
///
/// Quick Actions uses the same modal and command path as the Reminders page,
/// returning to the route from which the user invoked Quick Actions.
Future<void> createGeneralReminderFromQuickAction(
  BuildContext context,
  WidgetRef ref,
  ApplicationSessions application,
) async {
  final draft = await showTogetherModal<(String, int)>(
    context,
    (_) => const _GeneralReminderEditor(),
  );
  if (draft == null || !context.mounted) return;
  final date = DateUtils.dateOnly(application.clock());
  final now = UtcInstant.fromDateTime(application.clock());
  final reminder = ReminderDefinition(
    id: SecureUuidV4Generator().next(),
    title: draft.$1,
    trigger: SpontaneousReminderTrigger(
      minimumIntervalDays: draft.$2,
      maximumIntervalDays: draft.$2,
      eligibleContexts: const [],
    ),
    recurrence: ReminderRecurrenceRule.daily(
      anchorDate: LocalDate(date.year, date.month, date.day),
      interval: draft.$2,
    ),
    createdAt: now,
    modifiedAt: now,
  );
  await ref
      .read(schedulingCommandsProvider(application))
      .saveReminder(reminder);
}

final class _GeneralReminderEditor extends StatefulWidget {
  const _GeneralReminderEditor({
    this.initialTitle = '',
    this.initialIntervalDays = 7,
    this.isEditing = false,
  });

  final String initialTitle;
  final int initialIntervalDays;
  final bool isEditing;

  @override
  State<_GeneralReminderEditor> createState() => _GeneralReminderEditorState();
}

final class _GeneralReminderEditorState extends State<_GeneralReminderEditor> {
  late final _title = TextEditingController(text: widget.initialTitle);
  late var _intervalDays = widget.initialIntervalDays;
  var _titleRequired = false;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TogetherModalScrollContent(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.isEditing ? 'Edit general reminder' : 'General reminder',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          const Text(
            'A reminder you choose for yourself. It will not be sent automatically.',
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _title,
            onChanged: (_) => setState(() => _titleRequired = false),
            decoration: const InputDecoration(labelText: 'Reminder name'),
          ),
          if (_titleRequired) ...[
            const SizedBox(height: TogetherSpacing.x4),
            Text(
              'Enter a reminder name to continue.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            initialValue: _intervalDays,
            decoration: const InputDecoration(labelText: 'Suggested interval'),
            items: const [
              DropdownMenuItem(value: 1, child: Text('About every day')),
              DropdownMenuItem(value: 3, child: Text('About every 3 days')),
              DropdownMenuItem(value: 7, child: Text('About every week')),
              DropdownMenuItem(value: 14, child: Text('About every 2 weeks')),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _intervalDays = value);
            },
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
            child: const Text('Cancel'),
          ),
          TogetherButton(
            label: widget.isEditing ? 'Update reminder' : 'Save reminder',
            onPressed: () {
              if (_title.text.trim().isEmpty) {
                setState(() => _titleRequired = true);
                return;
              }
              Navigator.of(
                context,
                rootNavigator: true,
              ).pop((_title.text.trim(), _intervalDays));
            },
          ),
        ],
      ),
    );
  }
}
