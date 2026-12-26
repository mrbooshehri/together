import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/application_state.dart';
import '../../app/calendar_date_system_scope.dart';
import '../../app/shell_widgets.dart';
import '../../design_system/design_system.dart';
import '../../domain/planning_models.dart';
import '../../domain/reminder_models.dart';
import '../../domain/message_reminder.dart';
import '../../domain/personal_message.dart';
import '../../domain/reminder_reconciliation.dart';
import '../../domain/repository_contracts.dart';
import '../../domain/value_types.dart';
import '../../domain/calendar_date_format.dart';
import '../messages/message_treasury_providers.dart';
import '../calendar/calendar_scheduled_records.dart';
import '../calendar/calendar_event_card.dart';
import 'scheduling_data_providers.dart';
import 'reminder_notification_scheduler.dart';
import 'notification_permission_panel.dart';
import '../../storage/database_providers.dart';

enum ReminderIndexFilter { all, general, messages }

enum _ReminderCreateChoice { general, occasion }

final class RemindersPage extends ConsumerStatefulWidget {
  const RemindersPage({
    super.key,
    required this.application,
    required this.onBack,
    this.onOpenMessage,
    this.onOpenMessageTreasury,
    this.onOpenNotificationSettings,
  });
  final ApplicationSessions application;
  final VoidCallback onBack;
  final ValueChanged<UuidV4>? onOpenMessage;
  final VoidCallback? onOpenMessageTreasury;
  final VoidCallback? onOpenNotificationSettings;

  @override
  ConsumerState<RemindersPage> createState() => _RemindersPageState();
}

final class _RemindersPageState extends ConsumerState<RemindersPage> {
  ReminderIndexFilter _filter = ReminderIndexFilter.all;
  bool _showAllUpcomingGroups = false;
  final Set<UuidV4> _expandedOccurrenceGroups = <UuidV4>{};

  ApplicationSessions get application => widget.application;
  VoidCallback get onBack => widget.onBack;
  ValueChanged<UuidV4>? get onOpenMessage => widget.onOpenMessage;
  VoidCallback? get onOpenMessageTreasury => widget.onOpenMessageTreasury;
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
    final deliveryGateOpen = ref.watch(databasePersistenceGateProvider);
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
              hideWhenDeliveryAvailable: true,
              deliveryGateOpen: deliveryGateOpen,
              onOpenSettings: onOpenNotificationSettings,
            ),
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
                                    const _ReminderIconContainer(
                                      symbol: TogetherSymbol.alarmClock,
                                    ),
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
                                          const SizedBox(
                                            height: TogetherSpacing.x4,
                                          ),
                                          Wrap(
                                            spacing: TogetherSpacing.x8,
                                            runSpacing: TogetherSpacing.x4,
                                            children: [
                                              Text(
                                                _reminderTypeLabel(reminder),
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodySmall,
                                              ),
                                              Text(
                                                _reminderRecurrenceLabel(
                                                  context,
                                                  reminder,
                                                  occasion:
                                                      _occasionForReminder(
                                                        reminder,
                                                        occasions.value ??
                                                            const [],
                                                      ),
                                                ),
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodySmall,
                                              ),
                                              Text(
                                                reminder.enabled
                                                    ? 'Enabled'
                                                    : 'Disabled',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodySmall
                                                    ?.copyWith(
                                                      color: Theme.of(context)
                                                          .colorScheme
                                                          .onSurfaceVariant,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    TogetherOverflowMenu<String>(
                                      label: 'More actions for this reminder',
                                      actions: [
                                        if (_canEditGeneralReminder(reminder) ||
                                            _canEditOccasionReminder(reminder))
                                          const TogetherMenuAction(
                                            value: 'edit',
                                            label: 'Edit reminder',
                                            symbol: TogetherSymbol.pencil,
                                          ),
                                        if (reminder.enabled)
                                          const TogetherMenuAction(
                                            value: 'disable',
                                            label: 'Disable reminder',
                                            icon: Icons
                                                .notifications_off_outlined,
                                          ),
                                        if (!reminder.enabled)
                                          const TogetherMenuAction(
                                            value: 'enable',
                                            label: 'Enable reminder',
                                            symbol: TogetherSymbol.bell,
                                          ),
                                        const TogetherMenuAction(
                                          value: 'delete',
                                          label: 'Delete reminder',
                                          symbol: TogetherSymbol.trash,
                                          destructive: true,
                                        ),
                                      ],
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
              messageReminders.when(
                loading: () => _messageSectionFrame(
                  context,
                  const TogetherLoadingState(
                    label: 'Loading message reminders',
                  ),
                ),
                error: (_, _) => _messageSectionFrame(
                  context,
                  const TogetherEmptyState(
                    icon: Icons.notifications_off_outlined,
                    title: 'Message reminders are unavailable.',
                    description:
                        'Authored messages remain in Message Treasury.',
                  ),
                ),
                data: (items) => _buildMessageReminderSection(
                  context,
                  items: items,
                  messages: messages.value ?? const [],
                  occasions: occasions.value ?? const [],
                ),
              ),
            ],
            if (_filter != ReminderIndexFilter.messages &&
                (reminders.isLoading ||
                    reminders.hasError ||
                    (reminders.value?.isNotEmpty ?? false))) ...[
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
                  data: (items) => _buildUpcomingReminderPreview(
                    context,
                    items: items,
                    reminders: reminders.value ?? const [],
                    occasions: occasions.value ?? const [],
                    deliveryGateOpen: deliveryGateOpen,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildUpcomingReminderPreview(
    BuildContext context, {
    required List<ReminderOccurrence> items,
    required List<ReminderDefinition> reminders,
    required List<Occasion> occasions,
    required bool deliveryGateOpen,
  }) {
    final definitions = {for (final item in reminders) item.id: item};
    final occasionIndex = {for (final item in occasions) item.id: item};
    final groups = _groupReminderPreviewOccurrences(
      occurrences: items,
      definitions: definitions,
      targetFor: (occurrence) {
        final reminder = definitions[occurrence.reminderId];
        if (reminder == null) return null;
        final target = reminderOccurrenceTarget(
          occurrence,
          reminder,
          occasionIndex,
        );
        return target == null ? null : (date: target.$1, time: target.$2);
      },
    );
    if (groups.isEmpty) {
      return const TogetherEmptyState(
        icon: Icons.event_available_outlined,
        title: 'Nothing coming up in the next 30 days.',
        description: 'Your reminder definitions remain available above.',
      );
    }
    final visible = _showAllUpcomingGroups ? groups : groups.take(3).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!deliveryGateOpen) ...[
          Text(
            'These are expected dates, not confirmed notifications.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: TogetherSpacing.x8),
        ],
        for (final group in visible) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: TogetherSpacing.x12),
            child: _ReminderOccurrenceGroupCard(
              key: ValueKey('reminder-preview-${group.reminder.id.value}'),
              group: group,
              expanded: _expandedOccurrenceGroups.contains(group.reminder.id),
              onToggle: () => setState(() {
                if (!_expandedOccurrenceGroups.add(group.reminder.id)) {
                  _expandedOccurrenceGroups.remove(group.reminder.id);
                }
              }),
            ),
          ),
        ],
        if (groups.length > 3)
          TogetherDisclosureAction(
            label: _showAllUpcomingGroups
                ? 'Show less'
                : 'View all ${groups.length} reminders',
            expanded: _showAllUpcomingGroups,
            onPressed: () => setState(
              () => _showAllUpcomingGroups = !_showAllUpcomingGroups,
            ),
          ),
      ],
    );
  }

  Widget _messageSectionFrame(BuildContext context, Widget child) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SizedBox(height: TogetherSpacing.x12),
      Text(
        'Message reminders',
        style: Theme.of(context).textTheme.headlineSmall,
      ),
      const SizedBox(height: TogetherSpacing.x8),
      const Text('Managed with their authored message in Message Treasury.'),
      const SizedBox(height: TogetherSpacing.x12),
      child,
    ],
  );

  Occasion? _occasionForReminder(
    ReminderDefinition reminder,
    List<Occasion> occasions,
  ) {
    final trigger = reminder.trigger;
    if (trigger is! EventReminderTrigger) return null;
    return occasions.where((item) => item.id == trigger.occasionId).firstOrNull;
  }

  Widget _buildMessageReminderSection(
    BuildContext context, {
    required List<MessageReminder> items,
    required List<PersonalMessage> messages,
    required List<Occasion> occasions,
  }) {
    final messageById = {for (final message in messages) message.id: message};
    final occasionsById = {
      for (final occasion in occasions) occasion.id: occasion,
    };
    final ordered =
        items.where((item) => messageById.containsKey(item.messageId)).toList()
          ..sort((left, right) {
            final leftDate = _messageReminderDate(left, occasionsById);
            final rightDate = _messageReminderDate(right, occasionsById);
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
      return const SizedBox.shrink();
    }
    if (ordered.isEmpty) {
      return _messageSectionFrame(
        context,
        TogetherEmptyState(
          icon: TogetherIconography.of(TogetherSymbol.mails),
          title: 'No message reminders yet.',
          description:
              'Message-linked reminders stay with their authored messages.',
          action: onOpenMessageTreasury == null
              ? null
              : TogetherButton(
                  label: 'Open Message Treasury',
                  leadingSymbol: TogetherSymbol.mails,
                  onPressed: onOpenMessageTreasury,
                ),
        ),
      );
    }

    final locale = Localizations.localeOf(context).toString();
    return _messageSectionFrame(
      context,
      Column(
        children: [
          for (final reminder in ordered)
            Padding(
              padding: const EdgeInsets.only(bottom: TogetherSpacing.x12),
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
                        _ReminderIconContainer(symbol: TogetherSymbol.mails),
                        const SizedBox(width: TogetherSpacing.x12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Message reminder',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              Text(
                                '${_messageReminderTiming(context, reminder, occasionsById, locale)} · ${_messageReminderStatus(reminder.status)}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              Text(
                                'Message Treasury',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        if (onOpenMessage != null)
                          Icon(
                            Icons.chevron_right_rounded,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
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

final class _ReminderIconContainer extends StatelessWidget {
  const _ReminderIconContainer({required this.symbol});

  final TogetherSymbol symbol;

  @override
  Widget build(BuildContext context) => Container(
    width: 44,
    height: 44,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(TogetherRadius.medium),
    ),
    child: TogetherSymbolIcon(
      symbol,
      color: Theme.of(context).brightness == Brightness.dark
          ? TogetherColors.groupedIconDark
          : TogetherColors.groupedIconLight,
    ),
  );
}

String _reminderTypeLabel(ReminderDefinition reminder) =>
    switch (reminder.trigger) {
      EventReminderTrigger() => 'Occasion reminder',
      SpontaneousReminderTrigger() => 'General reminder',
      HabitReminderTrigger() => 'Reminder',
      ContextReminderTrigger() => 'Reminder',
    };

String _reminderRecurrenceLabel(
  BuildContext context,
  ReminderDefinition reminder, {
  Occasion? occasion,
}) {
  final trigger = reminder.trigger;
  if (trigger is EventReminderTrigger) {
    final stage = trigger.stages.singleOrNull;
    final offset = stage?.offsetMinutes;
    final timing = switch (offset) {
      null => null,
      0 => 'On the day',
      -60 => '1 hour before',
      final minutes when minutes < 0 && minutes % 1440 == 0 =>
        '${minutes.abs() ~/ 1440} days before',
      final minutes when minutes > 0 && minutes % 1440 == 0 =>
        '${minutes ~/ 1440} days after',
      final minutes when minutes < 0 => '${minutes.abs()} minutes before',
      final minutes => '$minutes minutes after',
    };
    final occasionTime = occasion?.time;
    return [
      occasion?.title,
      timing,
      if (occasionTime != null)
        MaterialLocalizations.of(context).formatTimeOfDay(
          TimeOfDay(hour: occasionTime.hour, minute: occasionTime.minute),
        ),
    ].whereType<String>().join(' · ');
  }
  final rule = reminder.recurrence;
  return switch (rule.frequency) {
    ReminderRecurrenceFrequency.once => 'One time',
    ReminderRecurrenceFrequency.daily =>
      rule.interval == 1 ? 'Every day' : 'Every ${rule.interval} days',
    ReminderRecurrenceFrequency.weekly =>
      rule.interval == 1 ? 'Every week' : 'Every ${rule.interval} weeks',
    ReminderRecurrenceFrequency.monthly =>
      rule.interval == 1 ? 'Every month' : 'Every ${rule.interval} months',
  };
}

typedef _ReminderTarget = ({DateTime date, TimeOfDay? time});

final class _ReminderPreviewEntry {
  const _ReminderPreviewEntry({required this.occurrence, required this.target});

  final ReminderOccurrence occurrence;
  final _ReminderTarget target;

  DateTime get orderDate => target.date;

  int compareTo(_ReminderPreviewEntry other) {
    final date = orderDate.compareTo(other.orderDate);
    if (date != 0) return date;
    final a = target.time;
    final b = other.target.time;
    if (a != null && b != null) {
      final time = (a.hour * 60 + a.minute).compareTo(b.hour * 60 + b.minute);
      if (time != 0) return time;
    } else if (a != null) {
      return -1;
    } else if (b != null) {
      return 1;
    }
    return occurrence.logicalIdentity.compareTo(
      other.occurrence.logicalIdentity,
    );
  }
}

final class _ReminderPreviewGroup {
  const _ReminderPreviewGroup({required this.reminder, required this.entries});

  final ReminderDefinition reminder;
  final List<_ReminderPreviewEntry> entries;

  _ReminderPreviewEntry get next => entries.first;
}

List<_ReminderPreviewGroup> _groupReminderPreviewOccurrences({
  required Iterable<ReminderOccurrence> occurrences,
  required Map<UuidV4, ReminderDefinition> definitions,
  required _ReminderTarget? Function(ReminderOccurrence) targetFor,
}) {
  final grouped = <UuidV4, List<_ReminderPreviewEntry>>{};
  for (final occurrence in occurrences) {
    if (occurrence.deliveryState != ReminderDeliveryState.pending &&
        occurrence.deliveryState != ReminderDeliveryState.scheduled) {
      continue;
    }
    if (!definitions.containsKey(occurrence.reminderId)) continue;
    final target = targetFor(occurrence);
    // An unresolved occasion or trigger stage has no meaningful projected
    // date. Do not substitute its recurrence anchor and present that as an
    // expected upcoming occurrence.
    if (target == null) continue;
    (grouped[occurrence.reminderId] ??= <_ReminderPreviewEntry>[]).add(
      _ReminderPreviewEntry(occurrence: occurrence, target: target),
    );
  }
  final groups = <_ReminderPreviewGroup>[];
  for (final entry in grouped.entries) {
    final reminder = definitions[entry.key]!;
    final entries = entry.value..sort((a, b) => a.compareTo(b));
    groups.add(_ReminderPreviewGroup(reminder: reminder, entries: entries));
  }
  groups.sort((left, right) {
    final byDate = left.next.compareTo(right.next);
    return byDate != 0
        ? byDate
        : left.reminder.id.value.compareTo(right.reminder.id.value);
  });
  return List.unmodifiable(groups);
}

final class _ReminderOccurrenceGroupCard extends StatelessWidget {
  const _ReminderOccurrenceGroupCard({
    super.key,
    required this.group,
    required this.expanded,
    required this.onToggle,
  });

  final _ReminderPreviewGroup group;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final next = group.next;
    final nextDate = next.orderDate;
    final month = context.formatCalendarDate(
      nextDate,
      style: CalendarDateFormatStyle.shortMonth,
      locale: locale,
    );
    final fullDate = context.formatCalendarDate(nextDate, locale: locale);
    final recurrence = _reminderRecurrenceLabel(context, group.reminder);
    final time = next.target.time;
    final timeLabel = time == null
        ? null
        : MaterialLocalizations.of(context).formatTimeOfDay(time);
    final additionalCount = group.entries.length - 1;

    return TogetherCard(
      padding: const EdgeInsets.all(TogetherSpacing.x16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CalendarCompactDateTile(
                date: nextDate,
                monthLabel: month,
                semanticsDate: fullDate,
                width: 52,
                height: 58,
              ),
              const SizedBox(width: TogetherSpacing.x12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      group.reminder.title,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: TogetherSpacing.x4),
                    Text(
                      timeLabel == null
                          ? recurrence
                          : '$recurrence · $timeLabel',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (additionalCount > 0) ...[
            const SizedBox(height: TogetherSpacing.x8),
            TogetherDisclosureAction(
              label: expanded
                  ? 'Show less'
                  : '$additionalCount more ${additionalCount == 1 ? 'occurrence' : 'occurrences'}',
              expanded: expanded,
              onPressed: onToggle,
            ),
            AnimatedSize(
              duration: TogetherMotion.shouldReduce(context)
                  ? Duration.zero
                  : TogetherMotion.standard,
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: expanded
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final entry in group.entries.skip(1))
                          Padding(
                            padding: const EdgeInsets.only(
                              top: TogetherSpacing.x8,
                            ),
                            child: Text(
                              _occurrenceLabel(context, entry),
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                      ],
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ],
      ),
    );
  }

  String _occurrenceLabel(BuildContext context, _ReminderPreviewEntry entry) {
    final locale = Localizations.localeOf(context).toString();
    final date = context.formatCalendarDate(entry.orderDate, locale: locale);
    final time = entry.target.time;
    return time == null
        ? date
        : '$date · ${MaterialLocalizations.of(context).formatTimeOfDay(time)}';
  }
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
