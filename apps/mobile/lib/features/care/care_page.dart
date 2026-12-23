import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../app/shell_widgets.dart';
import '../../app/application_state.dart';
import '../../app/demo_configuration.dart';
import '../../design_system/design_system.dart';
import '../../l10n/app_localizations.dart';
import 'care_fixtures.dart';
import 'cycle_details_page.dart';
import 'cycle_settings_page.dart';
import 'care_activities_page.dart';
import 'care_activity_library.dart';
import 'care_inventory.dart';
import 'care_kit.dart';
import 'cycle_data_providers.dart';
import 'care_personal_data_providers.dart';
import 'care_preferences_model.dart';

enum CareDestination { overview, kit, activities }

class CarePage extends ConsumerStatefulWidget {
  const CarePage({
    super.key,
    required this.onProfile,
    this.onAboutHer,
    this.onOpenReminders,
    required this.bottomPadding,
    this.clock,
    this.fixture,
    this.activitySession,
    this.sessions,
    this.onSessionChanged,
  });
  final VoidCallback onProfile;
  final VoidCallback? onAboutHer;
  final VoidCallback? onOpenReminders;
  final double bottomPadding;
  final DateTime Function()? clock;
  final CareFixture? fixture;
  final CareActivitySession? activitySession;
  final CareApplicationSession? sessions;
  final VoidCallback? onSessionChanged;
  @override
  ConsumerState<CarePage> createState() => _CarePageState();
}

class _CarePageState extends ConsumerState<CarePage> {
  late final CareApplicationSession _sessions;
  CareDestination destination = CareDestination.overview;
  CareFixture get fixture => _sessions.fixture;
  CycleSession get cycleSession => _sessions.cycle;
  CareActivitySession get activityLibrary => _sessions.activities;
  Set<int> get completed => _sessions.completedSuggestionIds;
  List<CarePreference> _preferences = const [];
  bool _allowCycleContexts = false;

  @override
  void initState() {
    super.initState();
    _sessions =
        widget.sessions ??
        createCareApplicationSession(
          clock: widget.clock ?? DateTime.now,
          demo: DemoConfiguration.current,
          fixtureOverride: widget.fixture,
          activitySessionOverride: widget.activitySession,
        );
  }

  void _notifySessionChanged() => widget.onSessionChanged?.call();

  Future<void> _saveInventory(InventoryItem item, {required bool isNew}) async {
    await ref
        .read(carePersonalDataCommandsProvider(_sessions))
        .saveInventory(item, isNew: isNew);
    _notifySessionChanged();
  }

  Future<void> _deleteInventory(String id) async {
    await ref
        .read(carePersonalDataCommandsProvider(_sessions))
        .deleteInventory(id);
    _notifySessionChanged();
  }

  Future<void> _toggleCycleVisibility() async {
    try {
      await ref
          .read(cycleDataCommandsProvider(_sessions))
          .setSettings(privacyConcealed: !cycleSession.hidden);
      if (!mounted) return;
      setState(() {});
      _notifySessionChanged();
    } on Object {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cycle settings could not be saved.')),
      );
    }
  }

  CareFixture _cycleDisplay(DateTime now) {
    if (!cycleSession.enabled || !cycleSession.consent) {
      return const CareFixture(scenario: CareScenario.disabled);
    }
    final records = cycleSession.calculations.records;
    if (records.isEmpty) {
      return const CareFixture(scenario: CareScenario.everyday);
    }
    final latest = records.last;
    final ongoing = latest.end == null;
    final estimate = cycleSession.calculations.estimatedNextStart;
    if (!cycleSession.estimatesEnabled) {
      return ongoing
          ? CareFixture(
              scenario: CareScenario.ongoing,
              lastRecorded: latest.start,
              confirmedDay: calendarDaysBetween(latest.start, now) + 1,
            )
          : CareFixture(
              scenario: CareScenario.everyday,
              lastRecorded: latest.start,
            );
    }
    if (!ongoing &&
        (estimate == null ||
            cycleSession.calculations.estimateNeedsConfirmation(now))) {
      return CareFixture(
        scenario: CareScenario.everyday,
        lastRecorded: latest.start,
      );
    }
    return CareFixture(
      scenario: ongoing ? CareScenario.ongoing : CareScenario.upcoming,
      lastRecorded: latest.start,
      nextPeriod: estimate,
      cycleLength: cycleSession.calculations.averageCycleLength?.round(),
      confirmedDay: ongoing ? calendarDaysBetween(latest.start, now) + 1 : null,
    );
  }

  void _openCycleSettings() {
    final commands = ref.read(cycleDataCommandsProvider(_sessions));
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CycleSettingsPage(
          session: cycleSession,
          commands: commands,
          onChange: () {
            if (mounted) setState(() {});
            _notifySessionChanged();
          },
        ),
      ),
    );
  }

  void _openCycleDetails() {
    final commands = ref.read(cycleDataCommandsProvider(_sessions));
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CycleDetailsPage(
          session: cycleSession,
          commands: commands,
          clock: widget.clock,
          onChange: () {
            if (mounted) setState(() {});
            _notifySessionChanged();
          },
          summary: (onVisibility) => _CycleCard(
            now: (widget.clock ?? DateTime.now)(),
            fixture: _cycleDisplay((widget.clock ?? DateTime.now)()),
            visible: !cycleSession.hidden,
            onVisibility: onVisibility,
            onDetails: () {},
            showAction: false,
            showVisibility: false,
          ),
        ),
      ),
    );
  }

  Future<void> _openCareActivities() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CareActivitiesPage(
          session: activityLibrary,
          onProfile: widget.onProfile,
          onOpenReminders: widget.onOpenReminders,
          personalDataSession: _sessions,
          preferences: _preferences,
          allowCycleContexts: _allowCycleContexts,
          clock: widget.clock,
        ),
      ),
    );
    if (mounted) setState(() => destination = CareDestination.overview);
    _notifySessionChanged();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = (widget.clock ?? DateTime.now)();
    final inventoryState = ref.watch(careInventoryItemsProvider(_sessions));
    final preferencesState = ref.watch(carePreferenceItemsProvider(_sessions));
    final cycleState = ref.watch(cycleFeatureStateProvider(_sessions));
    _preferences = preferencesState.asData?.value ?? const [];
    final cycle = cycleState.asData?.value.session;
    _allowCycleContexts =
        cycle?.enabled == true &&
        cycle?.consent == true &&
        cycle?.hidden == false;
    final inventory = inventoryState.asData?.value ?? const <InventoryItem>[];
    final demo = _sessions.demoSettings.care;
    final displayScenario = _cycleDisplay(now).scenario;
    final actionableDemo =
        demo &&
        !cycleSession.hidden &&
        (fixture.scenario == CareScenario.upcoming ||
            fixture.scenario == CareScenario.ongoing) &&
        (displayScenario == CareScenario.upcoming ||
            displayScenario == CareScenario.ongoing);
    final activities = careActivities(
      actionableDemo ? displayScenario : CareScenario.everyday,
    );
    final inventorySummary = InventorySummary(inventory, now);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          key: const PageStorageKey('care'),
          padding: EdgeInsetsDirectional.fromSTEB(
            24,
            12,
            24,
            widget.bottomPadding,
          ),
          children: [
            TogetherShellHeader(onProfile: widget.onProfile),
            const SizedBox(height: 24),
            Text('Care.', style: theme.textTheme.displayLarge),
            const SizedBox(height: 8),
            const Text('Thoughtfulness starts with the little things.'),
            const SizedBox(height: 24),
            _CareSegments(
              selected: destination,
              onSelected: (value) {
                setState(() => destination = value);
                if (value == CareDestination.activities) {
                  unawaited(_openCareActivities());
                }
              },
            ),
            const SizedBox(height: 24),
            if (destination == CareDestination.overview) ...[
              _CycleCard(
                now: (widget.clock ?? DateTime.now)(),
                fixture: _cycleDisplay((widget.clock ?? DateTime.now)()),
                visible: !cycleSession.hidden,
                onVisibility: _toggleCycleVisibility,
                onDetails: cycleSession.enabled && cycleSession.consent
                    ? _openCycleDetails
                    : _openCycleSettings,
              ),
              const SizedBox(height: 24),
              if (actionableDemo) ...[
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  children: [
                    Text(switch (displayScenario) {
                      CareScenario.upcoming => 'Prepare with care.',
                      CareScenario.ongoing => 'Here to support.',
                      _ => 'Everyday care.',
                    }, style: theme.textTheme.headlineSmall),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${completed.length} of ${activities.length}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme
                                .extension<TogetherPalette>()!
                                .secondaryText,
                          ),
                        ),
                        const SizedBox(width: 8),
                        TogetherCompletionProgress(
                          indicatorKey: const ValueKey(
                            'care-completion-progress',
                          ),
                          value: completed.length / activities.length,
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ] else ...[
                Text(
                  'Little ways to care.',
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  'Simple ideas for everyday thoughtfulness.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.extension<TogetherPalette>()!.secondaryText,
                  ),
                ),
                const SizedBox(height: 12),
              ],
              for (var i = 0; i < activities.length; i++) ...[
                if (i > 0) const SizedBox(height: 12),
                _ActivityCard(
                  activity: activities[i],
                  completed: actionableDemo && completed.contains(i),
                  actionable: actionableDemo,
                  onToggle: actionableDemo
                      ? () {
                          setState(() {
                            if (!completed.add(i)) completed.remove(i);
                          });
                          _notifySessionChanged();
                        }
                      : null,
                ),
              ],
              if (!actionableDemo) ...[
                const SizedBox(height: 8),
                Text(
                  'General suggestions, not personalized recommendations or scheduled activities.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.extension<TogetherPalette>()!.secondaryText,
                  ),
                ),
              ],
              const SizedBox(height: 24),
              TogetherGradientCard(
                gradient: TogetherGradient.moments,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Care kit.',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: TogetherColors.ink,
                            ),
                          ),
                        ),
                        const Icon(Icons.inventory_2_outlined),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (inventoryState.hasError)
                      const Text('Care kit is unavailable right now.')
                    else if (inventoryState.isLoading &&
                        !inventoryState.hasValue)
                      const LinearProgressIndicator()
                    else ...[
                      Text(
                        inventorySummary.headline,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: TogetherColors.ink,
                        ),
                      ),
                      Text(
                        inventory.isEmpty
                            ? 'Add her essentials and keep track of supplies.'
                            : inventorySummary.reviewSummary,
                      ),
                    ],
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: TextButton(
                        onPressed: () =>
                            setState(() => destination = CareDestination.kit),
                        style: TextButton.styleFrom(
                          foregroundColor: TogetherColors.ink,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                inventory.isEmpty &&
                                        !inventoryState.isLoading &&
                                        !inventoryState.hasError
                                    ? 'Set up care kit'
                                    : 'View care kit',
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              if (widget.onOpenReminders != null) ...[
                TogetherCard(
                  key: const ValueKey('care-reminders-entry'),
                  onTap: widget.onOpenReminders,
                  child: Row(
                    children: [
                      const Icon(Icons.notifications_none_rounded),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Care reminders',
                              style: theme.textTheme.titleLarge,
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Manage user-authored reminders. Delivery is not scheduled yet.',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
              TogetherCard(
                key: const ValueKey('care-about-her-entry'),
                onTap: widget.onAboutHer,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('About her', style: theme.textTheme.titleLarge),
                          const SizedBox(height: 4),
                          const Text(
                            'Preferences and personal details in one place.',
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _CareActivitiesSummary(
                session: activityLibrary,
                onTap: _openCareActivities,
              ),
            ] else if (destination == CareDestination.kit &&
                inventoryState.hasError)
              _CareDataStatus(
                message: 'Your care kit could not be loaded.',
                onRetry: () =>
                    ref.invalidate(careInventoryItemsProvider(_sessions)),
              )
            else if (destination == CareDestination.kit &&
                inventoryState.isLoading &&
                !inventoryState.hasValue)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (destination == CareDestination.kit)
              CareKit(
                items: inventory,
                now: now,
                onSave: _saveInventory,
                onDelete: _deleteInventory,
              )
            else if (destination == CareDestination.activities)
              const SizedBox.shrink(),
          ],
        ),
      ),
    );
  }
}

class _CareDataStatus extends StatelessWidget {
  const _CareDataStatus({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => TogetherEmptyState(
    icon: Icons.error_outline_rounded,
    title: message,
    description: 'No changes were made to your saved information.',
    action: TextButton.icon(
      onPressed: onRetry,
      icon: const Icon(Icons.refresh_rounded),
      label: const Text('Try again'),
    ),
  );
}

class _CareSegments extends StatelessWidget {
  const _CareSegments({required this.selected, required this.onSelected});
  final CareDestination selected;
  final ValueChanged<CareDestination> onSelected;
  @override
  Widget build(BuildContext context) =>
      TogetherSegmentedControl<CareDestination>(
        semanticLabel: 'Care section',
        animateSelection: true,
        selected: selected,
        segments: const [
          TogetherSegmentOption(
            value: CareDestination.overview,
            label: 'Overview',
            key: ValueKey('care-segment-overview'),
          ),
          TogetherSegmentOption(
            value: CareDestination.kit,
            label: 'Care kit',
            key: ValueKey('care-segment-kit'),
          ),
          TogetherSegmentOption(
            value: CareDestination.activities,
            label: 'Activities',
            key: ValueKey('care-segment-activities'),
          ),
        ],
        onSelected: onSelected,
      );
}

class _CycleCard extends StatelessWidget {
  const _CycleCard({
    required this.now,
    required this.fixture,
    required this.visible,
    required this.onVisibility,
    required this.onDetails,
    this.showAction = true,
    this.showVisibility = true,
  });
  final DateTime now;
  final CareFixture fixture;
  final bool visible;
  final VoidCallback onVisibility, onDetails;
  final bool showAction;
  final bool showVisibility;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tracked =
        fixture.scenario == CareScenario.upcoming ||
        fixture.scenario == CareScenario.ongoing ||
        fixture.lastRecorded != null;
    final gradient = switch (fixture.scenario) {
      CareScenario.upcoming => TogetherGradients.care,
      CareScenario.ongoing => TogetherGradients.connection,
      CareScenario.everyday => TogetherGradients.moments,
      CareScenario.disabled => null,
    };
    final textColor = gradient == null
        ? theme.colorScheme.onSurface
        : TogetherColors.ink;
    final locale = Localizations.localeOf(context).toString();
    final next = fixture.nextPeriod;
    final start = fixture.lastRecorded;
    final position = start == null || fixture.cycleLength == null
        ? null
        : DateTime.utc(now.year, now.month, now.day)
              .difference(DateTime.utc(start.year, start.month, start.day))
              .inDays
              .clamp(0, fixture.cycleLength! - 1);
    final difference = next == null
        ? null
        : DateTime.utc(
            next.year,
            next.month,
            next.day,
          ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: gradient == null ? theme.colorScheme.surface : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(24),
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: textColor),
        child: IconTheme.merge(
          data: IconThemeData(color: textColor),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Cycle overview',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: fixture.scenario == CareScenario.disabled
                            ? theme.extension<TogetherPalette>()!.secondaryText
                            : textColor,
                      ),
                    ),
                  ),
                  if (fixture.scenario == CareScenario.disabled)
                    Container(
                      width: 48,
                      height: 48,
                      decoration: const BoxDecoration(
                        color: TogetherColors.sage,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.lock_outline,
                        color: TogetherColors.ink,
                      ),
                    ),
                  if (tracked && showVisibility)
                    IconButton(
                      tooltip: visible
                          ? 'Hide cycle information'
                          : 'Show cycle information',
                      onPressed: onVisibility,
                      icon: Icon(
                        visible
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              if (tracked && !visible) ...[
                Text(
                  'Cycle information hidden',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: textColor,
                  ),
                ),
                const Text('Details are concealed on this screen.'),
              ] else ...[
                Text(
                  switch (fixture.scenario) {
                    CareScenario.upcoming => 'In about $difference days.',
                    CareScenario.ongoing => 'Here for her.',
                    CareScenario.everyday => 'Everyday care.',
                    CareScenario.disabled => 'Care, your way.',
                  },
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 8),
                if (fixture.scenario == CareScenario.upcoming &&
                    fixture.nextPeriod != null)
                  Text(
                    'Estimated next period · ${DateFormat.MMMMd(locale).format(fixture.nextPeriod!)}',
                  ),
                if (fixture.scenario == CareScenario.ongoing &&
                    fixture.confirmedDay != null)
                  Text('Recorded period · Day ${fixture.confirmedDay}'),
                if (fixture.scenario == CareScenario.everyday)
                  const Text('A little care for every day.'),
                if (fixture.scenario == CareScenario.disabled)
                  const Text(
                    'Cycle tracking is optional. General care is always available.',
                  ),
                if (tracked && fixture.cycleLength != null) ...[
                  const SizedBox(height: 16),
                  _CycleProgressIndicator(
                    cycleLength: fixture.cycleLength!,
                    currentDay: position,
                    textColor: textColor,
                  ),
                ],
                if (tracked && fixture.lastRecorded != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Last recorded · ${DateFormat.yMMMd(locale).format(fixture.lastRecorded!)}',
                  ),
                ],
                if (fixture.scenario == CareScenario.upcoming)
                  const Text('Estimate · not a confirmed date'),
              ],
              if (showAction) ...[
                const SizedBox(height: 12),
                const Divider(),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: onDetails,
                    style: TextButton.styleFrom(foregroundColor: textColor),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            fixture.scenario == CareScenario.disabled
                                ? 'Explore cycle tracking'
                                : 'Cycle details',
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _CycleProgressIndicator extends StatelessWidget {
  const _CycleProgressIndicator({
    required this.cycleLength,
    required this.currentDay,
    required this.textColor,
  });

  final int cycleLength;
  final int? currentDay;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labelStyle = theme.textTheme.bodySmall?.copyWith(color: textColor);
    return Semantics(
      label: '$cycleLength day estimated cycle',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              for (var i = 0; i < cycleLength; i++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(end: 2),
                    child: Container(
                      key: ValueKey('care-cycle-segment-$i'),
                      height: 8,
                      decoration: BoxDecoration(
                        color: currentDay != null && i == currentDay
                            ? TogetherColors.ink
                            : currentDay != null && i < currentDay!
                            ? const Color(0xff83ad8b)
                            : TogetherColors.ink.withValues(alpha: .16),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 12,
            runSpacing: 4,
            children: [
              Text(
                'Day 1',
                key: const ValueKey('care-cycle-progress-day1'),
                style: labelStyle,
              ),
              Text(
                'Estimated cycle',
                key: const ValueKey('care-cycle-progress-estimated'),
                style: labelStyle,
              ),
            ],
          ),
          if (currentDay != null) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                for (var i = 0; i < cycleLength; i++)
                  Expanded(
                    child: SizedBox(
                      height: 20,
                      child: i == currentDay
                          ? OverflowBox(
                              minWidth: 0,
                              maxWidth: 80,
                              alignment: i == 0
                                  ? AlignmentDirectional.centerStart
                                  : i == cycleLength - 1
                                  ? AlignmentDirectional.centerEnd
                                  : Alignment.center,
                              child: Text(
                                'Today',
                                key: const ValueKey(
                                  'care-cycle-progress-today',
                                ),
                                maxLines: 1,
                                softWrap: false,
                                style: labelStyle,
                              ),
                            )
                          : null,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({
    required this.activity,
    required this.completed,
    required this.actionable,
    required this.onToggle,
  });
  final CareActivity activity;
  final bool completed;
  final bool actionable;
  final VoidCallback? onToggle;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (icon, iconColor) = switch (activity.icon) {
      CareActivityIcon.message => (
        Icons.chat_bubble_outline,
        TogetherColors.sage,
      ),
      CareActivityIcon.heart => (Icons.favorite_border, TogetherColors.blue),
      CareActivityIcon.helping => (
        Icons.volunteer_activism_outlined,
        TogetherColors.cream,
      ),
      CareActivityIcon.supplies => (
        Icons.inventory_2_outlined,
        TogetherColors.sage,
      ),
      CareActivityIcon.snack => (
        Icons.local_cafe_outlined,
        TogetherColors.blue,
      ),
      CareActivityIcon.plans => (Icons.event_outlined, TogetherColors.cream),
    };
    return TogetherCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: TogetherColors.ink),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activity.title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    decoration: completed ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  activity.description,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.extension<TogetherPalette>()!.secondaryText,
                  ),
                ),
              ],
            ),
          ),
          if (actionable)
            IconButton(
              tooltip: completed
                  ? 'Undo ${activity.title}'
                  : 'Complete ${activity.title}',
              onPressed: onToggle,
              icon: Icon(
                completed ? Icons.check_circle : Icons.circle_outlined,
              ),
            )
          else
            Semantics(
              label: 'General care suggestion',
              child: SizedBox(
                width: 48,
                height: 48,
                child: Center(
                  child: Icon(
                    Icons.lightbulb_outline,
                    size: 18,
                    color: theme.extension<TogetherPalette>()!.secondaryText,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CareActivitiesSummary extends StatelessWidget {
  const _CareActivitiesSummary({required this.session, required this.onTap});

  final CareActivitySession session;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppLocalizations.of(context)!;
    final palette = theme.extension<TogetherPalette>()!;
    final hasActivities = session.totalCount > 0;
    final allPaused = hasActivities && session.planningAvailableCount == 0;
    final headline = !hasActivities
        ? strings.careActivityOverviewEmptyHeadline
        : allPaused
        ? strings.careActivityOverviewPausedHeadline
        : strings.careActivityOverviewPopulatedHeadline;
    final description = !hasActivities
        ? strings.careActivityOverviewEmptyDescription
        : allPaused
        ? strings.careActivityOverviewPausedDescription
        : strings.careActivityOverviewPopulatedDescription;
    final action = hasActivities
        ? strings.careActivityOverviewView
        : strings.careActivityOverviewBuild;

    return TogetherCard(
      key: const ValueKey('care-activities-summary'),
      padding: const EdgeInsets.all(20),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: TogetherColors.blue,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.handshake_outlined,
                  color: TogetherColors.ink,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.careActivityOverviewTitle,
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      strings.careActivityOverviewSubtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: palette.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(color: palette.border, height: 1),
          const SizedBox(height: 16),
          Text(headline, style: theme.textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            description,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: palette.secondaryText,
            ),
          ),
          if (hasActivities) ...[
            const SizedBox(height: 16),
            Divider(color: palette.border, height: 1),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _CareActivityMetric(
                    value: session.totalCount,
                    label: strings.careActivityOverviewSaved,
                  ),
                ),
                Container(
                  width: 1,
                  height: 48,
                  margin: const EdgeInsetsDirectional.symmetric(horizontal: 12),
                  color: palette.border,
                ),
                Expanded(
                  child: _CareActivityMetric(
                    value: session.planningAvailableCount,
                    label: strings.careActivityOverviewAvailable,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          Divider(color: palette.border, height: 1),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  action,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
              const Icon(Icons.arrow_forward_rounded),
            ],
          ),
        ],
      ),
    );
  }
}

class _CareActivityMetric extends StatelessWidget {
  const _CareActivityMetric({required this.value, required this.label});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        '$value',
        style: Theme.of(context).textTheme.headlineSmall
            ?.copyWith(fontWeight: FontWeight.w700),
      ),
      Text(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Theme.of(context).extension<TogetherPalette>()!.secondaryText,
        ),
      ),
    ],
  );
}
