import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/application_state.dart';
import '../../app/calendar_date_system_scope.dart';
import '../../app/shell_widgets.dart';
import '../../design_system/design_system.dart';
import '../../domain/insights_calculator.dart';
import '../../domain/insights_models.dart';
import '../../domain/calendar_date_format.dart';
import '../../domain/recorded_action_insights_adapter.dart';
import 'recorded_action_providers.dart';

class InsightsReportsPage extends ConsumerWidget {
  const InsightsReportsPage({
    super.key,
    required this.sessions,
    required this.onBack,
    required this.bottomPadding,
    this.clock,
  });

  final ApplicationSessions sessions;
  final VoidCallback onBack;
  final double bottomPadding;
  final DateTime Function()? clock;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(recordedActionHistoryProvider(sessions));
    final history = state.asData?.value.history;
    final actions = history?.effectiveActions
        .map(insightRecordForAction)
        .toList(growable: false);
    final now = (clock ?? sessions.clock)();
    final report = InsightsAnalyticsCalculator.calculate(
      actions: actions ?? const <InsightActionRecord>[],
      reminders: const [],
      period: InsightsReportingPeriod.month(
        calendarSystem: context.calendarDateSystem,
      ),
      now: now,
    );
    final locale = Localizations.localeOf(context).toString();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          key: const ValueKey('insights-reports-scroll'),
          padding: EdgeInsetsDirectional.fromSTEB(
            TogetherSpacing.x24,
            TogetherSpacing.x12,
            TogetherSpacing.x24,
            bottomPadding,
          ),
          children: [
            TogetherSecondaryPageHeader(onBack: onBack),
            const SizedBox(height: TogetherSpacing.x24),
            Text('Reports.', style: Theme.of(context).textTheme.headlineLarge),
            const SizedBox(height: TogetherSpacing.x8),
            Text(
              '${context.formatCalendarDate(report.period.current.start, style: CalendarDateFormatStyle.long, locale: locale)} – ${context.formatCalendarDate(report.period.current.end, style: CalendarDateFormatStyle.long, locale: locale)}',
            ),
            const SizedBox(height: TogetherSpacing.x24),
            if (state.hasError)
              const TogetherErrorState(
                title: 'Recorded moments are unavailable.',
                message:
                    'Your report could not be prepared. No records changed.',
              )
            else if (state.isLoading && history == null)
              const TogetherCard(
                child: TogetherLoadingState(label: 'Preparing your report'),
              )
            else if (actions == null)
              const TogetherEmptyState(
                icon: Icons.assessment_outlined,
                title: 'No complete activity history is available.',
                description: 'Reports include only moments that you explicitly recorded in this app session.',
              )
            else ...[
              TogetherCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${report.totalActions} recorded ${report.totalActions == 1 ? 'moment' : 'moments'} this month',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: TogetherSpacing.x8),
                    Text(
                      'Same period last month: ${report.previousTotalActions} recorded ${report.previousTotalActions == 1 ? 'moment' : 'moments'}.',
                    ),
                    if (report.totalActions == 0) ...[
                      const SizedBox(height: TogetherSpacing.x8),
                      const Text('No moments were recorded in this period.'),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: TogetherSpacing.x12),
              TogetherCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'By category',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: TogetherSpacing.x12),
                    for (final category in InsightsCategory.values)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                          children: [
                            Expanded(child: Text(_categoryLabel(category))),
                            Text('${report.categoryTotals[category] ?? 0}'),
                          ],
                        ),
                      ),
                    if (report.unclassifiedActionCount > 0) ...[
                      const Divider(),
                      Row(
                        children: [
                          const Expanded(child: Text('Unclassified')),
                          Text('${report.unclassifiedActionCount}'),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: TogetherSpacing.x12),
              Text(
                'This report reflects only moments you chose to record. It does not measure the strength of a relationship.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context)
                      .extension<TogetherPalette>()!
                      .secondaryText,
                ),
              ),
              const SizedBox(height: TogetherSpacing.x8),
              Text(
                'Personal action history is session-only while encrypted storage is not ready.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context)
                      .extension<TogetherPalette>()!
                      .secondaryText,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  static String _categoryLabel(InsightsCategory category) => switch (category) {
    InsightsCategory.communication => 'Communication',
    InsightsCategory.romance => 'Romance',
    InsightsCategory.qualityTime => 'Quality time',
    InsightsCategory.care => 'Care',
    InsightsCategory.surprises => 'Surprises',
    InsightsCategory.occasionPreparation => 'Occasion preparation',
  };
}
