import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/application_state.dart';
import '../../app/shell_widgets.dart';
import '../../design_system/design_system.dart';
import '../../domain/planning_models.dart';
import '../../domain/reminder_models.dart';
import '../../domain/value_types.dart';
import 'scheduling_data_providers.dart';

final class RemindersPage extends ConsumerWidget {
  const RemindersPage({
    super.key,
    required this.application,
    required this.onBack,
  });
  final ApplicationSessions application;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reminders = ref.watch(reminderDefinitionsProvider(application));
    final occasions = ref.watch(planningOccasionsProvider(application));
    return Scaffold(
      body: SafeArea(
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
            Text('Reminders', style: Theme.of(context).textTheme.headlineLarge),
            const SizedBox(height: TogetherSpacing.x8),
            const Text(
              'Choose a date and a lead time. Together records your reminder settings; delivery requires the app to schedule local notifications.',
            ),
            const SizedBox(height: TogetherSpacing.x24),
            TogetherButton(
              label: 'Add an occasion reminder',
              onPressed: occasions.value?.isEmpty ?? true
                  ? null
                  : () => unawaited(_create(context, ref, occasions.value!)),
            ),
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
                  ? const TogetherEmptyState(
                      icon: Icons.notifications_none_rounded,
                      title: 'No reminders yet.',
                      description: 'Add an occasion first, then choose when you would like a reminder.',
                    )
                  : Column(
                      children: [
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
                                      final commands = ref.read(
                                        schedulingCommandsProvider(application),
                                      );
                                      if (value == 'disable') {
                                        await commands.disableReminder(
                                          reminder.id,
                                        );
                                      }
                                      if (value == 'delete') {
                                        await commands.deleteReminderAndHistory(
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
        ),
      ),
    );
  }

  Future<void> _create(
    BuildContext context,
    WidgetRef ref,
    List<Occasion> occasions,
  ) async {
    final title = TextEditingController();
    Occasion selected = occasions.first;
    var offset = 1440;
    final created = await showTogetherModal<bool>(
      context,
      (_) => StatefulBuilder(
        builder: (context, setState) => Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(24, 24, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Occasion reminder',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: title,
                decoration: const InputDecoration(labelText: 'Reminder name'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<Occasion>(
                initialValue: selected,
                decoration: const InputDecoration(labelText: 'Occasion'),
                items: [
                  for (final occasion in occasions)
                    DropdownMenuItem(
                      value: occasion,
                      child: Text(occasion.title),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => selected = value);
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                initialValue: offset,
                decoration: const InputDecoration(labelText: 'Remind me'),
                items: const [
                  DropdownMenuItem(value: 60, child: Text('1 hour before')),
                  DropdownMenuItem(value: 1440, child: Text('1 day before')),
                  DropdownMenuItem(value: 10080, child: Text('1 week before')),
                  DropdownMenuItem(value: 0, child: Text('On the day')),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => offset = value);
                },
              ),
              const SizedBox(height: 16),
              TogetherButton(
                label: 'Save reminder',
                onPressed: () =>
                    Navigator.of(context, rootNavigator: true).pop(true),
              ),
            ],
          ),
        ),
      ),
    );
    if (created != true || !context.mounted || title.text.trim().isEmpty) {
      return;
    }
    final now = UtcInstant.fromDateTime(application.clock());
    final reminder = ReminderDefinition(
      id: SecureUuidV4Generator().next(),
      title: title.text,
      trigger: EventReminderTrigger(
        occasionId: selected.id,
        stages: [
          ReminderTriggerStage(id: 'occasion_lead', offsetMinutes: offset),
        ],
      ),
      recurrence: ReminderRecurrenceRule.once(date: selected.date),
      createdAt: now,
      modifiedAt: now,
    );
    await ref
        .read(schedulingCommandsProvider(application))
        .saveReminder(reminder);
  }
}
