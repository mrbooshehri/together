import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/application_state.dart';
import '../../app/calendar_date_system_scope.dart';
import '../../app/shell_widgets.dart';
import '../../design_system/design_system.dart';
import '../../domain/planning_models.dart';
import '../../domain/calendar_date_format.dart';
import '../../domain/value_types.dart';
import 'scheduling_data_providers.dart';

final class OccasionsPage extends ConsumerWidget {
  const OccasionsPage({
    super.key,
    required this.application,
    required this.onBack,
    this.initialDate,
  });

  final ApplicationSessions application;
  final VoidCallback onBack;
  final DateTime? initialDate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final occasions = ref.watch(planningOccasionsProvider(application));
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
            Text('Occasions', style: Theme.of(context).textTheme.headlineLarge),
            const SizedBox(height: TogetherSpacing.x8),
            Text(
              'Keep meaningful dates close, with room to plan ahead.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: TogetherSpacing.x24),
            occasions.when(
              loading: () => const TogetherCard(
                child: TogetherLoadingState(label: 'Loading occasions'),
              ),
              error: (_, _) => const TogetherEmptyState(
                icon: Icons.event_busy_outlined,
                title: 'Occasions are unavailable.',
                description: 'Try again when Planning is available.',
              ),
              data: (items) => items.isEmpty
                  ? TogetherEmptyState(
                      icon: Icons.event_outlined,
                      title: 'No occasions yet.',
                      description: 'Add a birthday, anniversary or another date you want to remember.',
                      action: TogetherButton(
                        key: const ValueKey('occasion-add-first'),
                        label: 'Add occasion',
                        leadingSymbol: TogetherSymbol.plus,
                        fullWidth: true,
                        onPressed: () => unawaited(
                          _edit(context, ref, null, initialDate: initialDate),
                        ),
                      ),
                    )
                  : Column(
                      children: [
                        TogetherResponsiveActionHeader(
                          title: 'Saved occasions',
                          actionLabel: 'Add occasion',
                          actionKey: const ValueKey('occasion-add'),
                          onAction: () => unawaited(
                            _edit(context, ref, null, initialDate: initialDate),
                          ),
                        ),
                        const SizedBox(height: TogetherSpacing.x12),
                        for (final occasion in items)
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: TogetherSpacing.x12,
                            ),
                            child: TogetherCard(
                              child: Row(
                                children: [
                                  const Icon(Icons.event_outlined),
                                  const SizedBox(width: TogetherSpacing.x12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          occasion.title,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium,
                                        ),
                                        const SizedBox(
                                          height: TogetherSpacing.x4,
                                        ),
                                        Text(
                                          context.formatCalendarDate(
                                            DateTime(
                                              occasion.date.year,
                                              occasion.date.month,
                                              occasion.date.day,
                                            ),
                                            style: CalendarDateFormatStyle.long,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  PopupMenuButton<String>(
                                    tooltip: 'Occasion options',
                                    onSelected: (value) => value == 'edit'
                                        ? unawaited(
                                            _edit(context, ref, occasion),
                                          )
                                        : unawaited(
                                            _delete(context, ref, occasion),
                                          ),
                                    itemBuilder: (_) => const [
                                      PopupMenuItem(
                                        value: 'edit',
                                        child: Text('Edit occasion'),
                                      ),
                                      PopupMenuItem(
                                        value: 'delete',
                                        child: Text('Delete occasion'),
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

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref,
    Occasion? existing, {
    DateTime? initialDate,
  }) async {
    final title = TextEditingController(text: existing?.title ?? '');
    var titleRequired = false;
    var date = existing == null
        ? DateUtils.dateOnly(initialDate ?? application.clock())
        : DateTime(existing.date.year, existing.date.month, existing.date.day);
    final result = await showTogetherModal<bool>(
      context,
      (context) => StatefulBuilder(
        builder: (context, setSheetState) => TogetherModalScrollContent(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                existing == null ? 'Add an occasion' : 'Edit occasion',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: title,
                autofocus: true,
                onChanged: (_) => setSheetState(() => titleRequired = false),
                decoration: const InputDecoration(
                  labelText: 'Name',
                  hintText: 'For example, an anniversary',
                ),
              ),
              if (titleRequired) ...[
                const SizedBox(height: TogetherSpacing.x4),
                Text(
                  'Enter an occasion name to continue.',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: date,
                    firstDate: DateTime(1900),
                    lastDate: DateTime(2200),
                  );
                  if (picked != null) setSheetState(() => date = picked);
                },
                icon: const Icon(Icons.calendar_today_outlined),
                label: Text(
                  context.formatCalendarDate(
                    date,
                    style: CalendarDateFormatStyle.long,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () =>
                    Navigator.of(context, rootNavigator: true).pop(),
                child: const Text('Cancel'),
              ),
              TogetherButton(
                label: existing == null ? 'Save occasion' : 'Save changes',
                onPressed: () {
                  if (title.text.trim().isEmpty) {
                    setSheetState(() => titleRequired = true);
                    return;
                  }
                  Navigator.of(context, rootNavigator: true).pop(true);
                },
              ),
            ],
          ),
        ),
      ),
      isDismissible: false,
      enableDrag: false,
    );
    if (result != true || !context.mounted || title.text.trim().isEmpty) return;
    final id = existing?.id ?? SecureUuidV4Generator().next();
    await ref
        .read(schedulingCommandsProvider(application))
        .saveOccasion(
          Occasion(
            id: id,
            title: title.text,
            date: LocalDate(date.year, date.month, date.day),
          ),
        );
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    Occasion occasion,
  ) async {
    final confirmed = await showTogetherDialog<bool>(
      context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete this occasion?'),
        content: const Text(
          'Plans linked to this date may need a new date before they can be changed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep occasion'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete occasion'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await ref
          .read(schedulingCommandsProvider(application))
          .deleteOccasion(
            occasion.id,
            at: UtcInstant.fromDateTime(application.clock()),
          );
    }
  }
}
