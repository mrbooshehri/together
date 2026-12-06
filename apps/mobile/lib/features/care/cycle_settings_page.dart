import 'package:flutter/material.dart';

import '../../app/shell_widgets.dart';
import '../../design_system/design_system.dart';
import 'care_fixtures.dart';
import 'cycle_data_providers.dart';

/// Presents and updates cycle tracking consent and current settings.
class CycleSettingsPage extends StatefulWidget {
  const CycleSettingsPage({
    super.key,
    required this.session,
    required this.onChange,
    this.commands,
  });

  final CycleSession session;
  final VoidCallback onChange;
  final CycleDataCommands? commands;

  @override
  State<CycleSettingsPage> createState() => _CycleSettingsPageState();
}

class _CycleSettingsPageState extends State<CycleSettingsPage> {
  bool get _trackingEnabled => widget.session.enabled && widget.session.consent;

  Future<void> _toggleVisibility() async {
    try {
      final commands = widget.commands;
      if (commands == null) {
        widget.session.updateSettings(concealed: !widget.session.hidden);
      } else {
        await commands.setSettings(privacyConcealed: !widget.session.hidden);
      }
      if (!mounted) return;
      setState(() {});
      widget.onChange();
    } on Object {
      _showSaveFailure();
    }
  }

  Future<void> _setPreparationDays(int days) async {
    if (widget.session.preparationDays == days) return;
    try {
      final commands = widget.commands;
      if (commands == null) {
        widget.session.updateSettings(preparationWindowDays: days);
      } else {
        await commands.setSettings(preparationWindowDays: days);
      }
      if (!mounted) return;
      setState(() {});
      widget.onChange();
    } on Object {
      _showSaveFailure();
    }
  }

  Future<void> _setEstimatesEnabled(bool enabled) async {
    if (widget.session.estimatesEnabled == enabled) return;
    try {
      final commands = widget.commands;
      if (commands == null) {
        widget.session.updateSettings(estimates: enabled);
      } else {
        await commands.setSettings(estimatesEnabled: enabled);
      }
      if (!mounted) return;
      setState(() {});
      widget.onChange();
    } on Object {
      _showSaveFailure();
    }
  }

  void _showSaveFailure() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Cycle settings could not be saved.')),
    );
  }

  Future<void> _showTrackingAgreement() async {
    await showTogetherModal<void>(
      context,
      (_) => _TrackingAgreementSheet(session: widget.session),
    );
  }

  Future<void> _deleteHistory() async {
    final hideRecordExistence = widget.session.hidden || !_trackingEnabled;
    if (widget.session.records.isEmpty && !hideRecordExistence) return;
    final confirmed = await showTogetherDialog<bool>(
      context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete cycle history?'),
        content: Text(
          '${hideRecordExistence ? 'Any' : 'All'} recorded period dates and notes will be removed. Your tracking agreement, estimate preference, preparation window, Care kit and preferences will remain unchanged. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete history'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    try {
      final commands = widget.commands;
      if (commands == null) {
        widget.session.deleteHistory();
      } else {
        await commands.deleteHistory();
      }
      if (!mounted) return;
      setState(() {});
      widget.onChange();
    } on Object {
      _showSaveFailure();
    }
  }

  Future<void> _changeTracking(
    BuildContext modalContext,
    bool requested,
  ) async {
    if (requested == _trackingEnabled) return;
    final confirmed = await showTogetherModal<bool>(
      modalContext,
      (_) => _CycleTrackingDecisionSheet(enabling: requested),
    );
    if (!mounted || confirmed != true) return;

    try {
      final commands = widget.commands;
      if (requested) {
        if (commands == null) {
          if (!widget.session.enableWithConsent(true)) return;
        } else {
          await commands.grantConsent(confirmed: true);
        }
      } else if (commands == null) {
        widget.session.withdrawConsent();
      } else {
        await commands.withdrawConsent();
      }
      if (!mounted) return;
      setState(() {});
      widget.onChange();
    } on Object {
      _showSaveFailure();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hidden = widget.session.hidden;
    final enabled = _trackingEnabled;
    final recordCount = widget.session.records.length;
    final sheetTheme = theme.copyWith(
      bottomSheetTheme: theme.bottomSheetTheme.copyWith(
        backgroundColor: theme.colorScheme.surface,
        surfaceTintColor: Colors.transparent,
      ),
    );

    return Scaffold(
      body: SafeArea(
        child: ListView(
          key: const PageStorageKey('cycle-settings-page'),
          padding: const EdgeInsetsDirectional.fromSTEB(24, 12, 24, 24),
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: 'Back',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back),
                ),
                Expanded(
                  child: Text('together.', style: theme.textTheme.titleLarge),
                ),
                IconButton(
                  tooltip: hidden
                      ? 'Show cycle information'
                      : 'Hide cycle information',
                  onPressed: _toggleVisibility,
                  icon: Icon(
                    hidden
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text('Cycle settings.', style: theme.textTheme.displayLarge),
            const SizedBox(height: 8),
            const Text('Thoughtful care, with her agreement.'),
            const SizedBox(height: 24),
            Theme(
              data: sheetTheme,
              child: Builder(
                builder: (modalContext) => _TrackingStatusCard(
                  enabled: enabled,
                  onChanged: (requested) =>
                      _changeTracking(modalContext, requested),
                ),
              ),
            ),
            if (enabled) ...[
              const SizedBox(height: 24),
              _SettingsSection(
                title: 'Preparation.',
                children: [
                  _PreparationWindowCard(
                    selectedDays: widget.session.preparationDays,
                    estimatesEnabled: widget.session.estimatesEnabled,
                    onSelected: _setPreparationDays,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _SettingsSection(
                title: 'Estimates.',
                children: [
                  _CycleEstimatesCard(
                    session: widget.session,
                    concealed: hidden,
                    onChanged: _setEstimatesEnabled,
                  ),
                ],
              ),
            ],
            const SizedBox(height: 20),
            _SettingsSection(
              title: 'Privacy.',
              children: [
                _SettingsRow(
                  icon: hidden
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  iconColor: TogetherColors.sage,
                  title: 'Cycle information',
                  value: hidden ? 'Hidden' : 'Visible',
                  description: hidden
                      ? 'Concealed throughout Care. This is visual privacy only.'
                      : 'Use the visibility control above to conceal cycle details.',
                  trailing: _CycleSettingsSwitch(
                    switchKey: const ValueKey('cycle-privacy-switch'),
                    semanticLabel: hidden
                        ? 'Show cycle information'
                        : 'Hide cycle information',
                    value: hidden,
                    onChanged: (_) => _toggleVisibility(),
                  ),
                ),
                const Divider(height: 24),
                _SettingsRow(
                  interactionKey: const ValueKey('tracking-agreement-details'),
                  icon: Icons.verified_user_outlined,
                  iconColor: TogetherColors.cream,
                  title: 'Tracking agreement',
                  value: widget.session.consent
                      ? enabled
                            ? 'Confirmed'
                            : 'Confirmed · tracking off'
                      : 'Not confirmed',
                  description: enabled
                      ? 'Tracking is enabled with her agreement.'
                      : widget.session.consent
                      ? 'Tracking remains off until it is enabled.'
                      : 'Fresh agreement is required before tracking can be enabled.',
                  onTap: _showTrackingAgreement,
                  trailing: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _SettingsSection(
              title: 'History management.',
              children: [
                _SettingsRow(
                  icon: Icons.history,
                  iconColor: TogetherColors.blue,
                  title: 'Recorded periods',
                  value: !enabled
                      ? 'Unavailable'
                      : hidden
                      ? 'Hidden'
                      : recordCount == 0
                      ? 'No recorded periods'
                      : '$recordCount ${recordCount == 1 ? 'recorded period' : 'recorded periods'}',
                  description: !enabled
                      ? 'History is retained while tracking is off.'
                      : hidden
                      ? 'History details are concealed. You can still remove all history below.'
                      : 'Review your recorded periods or remove them below.',
                ),
                const Divider(height: 24),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    key: const ValueKey('delete-cycle-history'),
                    onPressed:
                        widget.session.records.isEmpty && !hidden && enabled
                        ? null
                        : _deleteHistory,
                    style: TextButton.styleFrom(
                      foregroundColor: theme.colorScheme.error,
                      minimumSize: const Size(48, 48),
                    ),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Delete cycle history'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              'For personal care planning only. Not intended for medical or fertility decisions.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.extension<TogetherPalette>()!.secondaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrackingStatusCard extends StatelessWidget {
  const _TrackingStatusCard({required this.enabled, required this.onChanged});

  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foreground = enabled
        ? TogetherColors.ink
        : theme.colorScheme.onSurface;
    final content = Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: enabled
                      ? Colors.white.withValues(alpha: .56)
                      : TogetherColors.sage,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  enabled ? Icons.verified_user_outlined : Icons.lock_outline,
                  color: TogetherColors.ink,
                ),
              ),
              const Spacer(),
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    enabled ? 'Tracking enabled' : 'Tracking disabled',
                    textAlign: TextAlign.end,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: enabled
                          ? TogetherColors.muted
                          : theme.extension<TogetherPalette>()!.secondaryText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            enabled ? 'Care with consent.' : 'Care, your way.',
            style: theme.textTheme.headlineSmall?.copyWith(color: foreground),
          ),
          const SizedBox(height: 8),
          Text(
            enabled
                ? 'Cycle tracking is enabled with her agreement. You can turn it off at any time.'
                : 'Cycle tracking is optional. Everyday care remains available without it.',
            style: theme.textTheme.bodyMedium?.copyWith(color: foreground),
          ),
          const SizedBox(height: 16),
          Divider(color: foreground.withValues(alpha: .16)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Cycle tracking',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: foreground,
                  ),
                ),
              ),
              _CycleSettingsSwitch(
                switchKey: const ValueKey('cycle-tracking-switch'),
                semanticLabel: 'Cycle tracking',
                value: enabled,
                onChanged: onChanged,
              ),
            ],
          ),
        ],
      ),
    );

    return Container(
      decoration: BoxDecoration(
        color: enabled ? null : theme.colorScheme.surface,
        gradient: enabled ? TogetherGradients.care : null,
        borderRadius: BorderRadius.circular(24),
      ),
      child: enabled
          ? DefaultTextStyle.merge(
              style: const TextStyle(color: TogetherColors.ink),
              child: IconTheme.merge(
                data: const IconThemeData(color: TogetherColors.ink),
                child: content,
              ),
            )
          : Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(24),
              child: content,
            ),
    );
  }
}

class _CycleSettingsSwitch extends StatelessWidget {
  const _CycleSettingsSwitch({
    required this.switchKey,
    required this.semanticLabel,
    required this.value,
    required this.onChanged,
  });

  final Key switchKey;
  final String semanticLabel;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      label: semanticLabel,
      value: value ? 'On' : 'Off',
      toggled: value,
      onTap: () => onChanged(!value),
      child: ExcludeSemantics(
        child: Switch(
          key: switchKey,
          value: value,
          onChanged: onChanged,
          thumbColor: WidgetStatePropertyAll(
            dark ? TogetherColors.darkInk : Colors.white,
          ),
          trackColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return dark ? TogetherColors.darkBorder : const Color(0xffd5d9d3);
            }
            if (states.contains(WidgetState.selected)) {
              return dark ? const Color(0xff729879) : const Color(0xff83ad8b);
            }
            return dark ? const Color(0xff59645b) : const Color(0xffbfc5bd);
          }),
          trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
        ),
      ),
    );
  }
}

class _PreparationWindowCard extends StatelessWidget {
  const _PreparationWindowCard({
    required this.selectedDays,
    required this.estimatesEnabled,
    required this.onSelected,
  });

  final int selectedDays;
  final bool estimatesEnabled;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final secondary = theme.extension<TogetherPalette>()!.secondaryText;
    final options = [1, 3, 5, 7];
    final supportingText = estimatesEnabled
        ? 'Allow $selectedDays ${selectedDays == 1 ? 'day' : 'days'} to prepare her preferred essentials and flexible care plans when an estimate is available.'
        : 'Preparation windows require cycle estimates.';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: TogetherColors.cream,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.calendar_month_outlined,
                color: TogetherColors.ink,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Preparation window',
                    style: theme.textTheme.titleMedium,
                  ),
                  Text(
                    'Days before an estimated period',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: secondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        TogetherSegmentedControl<int>(
          semanticLabel: 'Preparation window days',
          selected: selectedDays,
          enabled: estimatesEnabled,
          segments: [
            for (final days in options)
              TogetherSegmentOption(
                value: days,
                label: '$days ${days == 1 ? 'day' : 'days'}',
                key: ValueKey('preparation-option-$days'),
                selectedKey: ValueKey('preparation-selected-$days'),
              ),
          ],
          onSelected: onSelected,
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            supportingText,
            style: theme.textTheme.bodySmall?.copyWith(color: secondary),
          ),
        ),
      ],
    );
  }
}

class _CycleEstimatesCard extends StatelessWidget {
  const _CycleEstimatesCard({
    required this.session,
    required this.concealed,
    required this.onChanged,
  });

  final CycleSession session;
  final bool concealed;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final secondary = theme.extension<TogetherPalette>()!.secondaryText;
    final enabled = session.estimatesEnabled;
    final cycleDays = session.calculations.averageCycleLength?.round();
    final periodDays = session.calculations.averagePeriodDuration?.round();
    final compactHeader =
        MediaQuery.sizeOf(context).width < 360 ||
        MediaQuery.textScalerOf(context).scale(14) > 18;

    final leading = Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: TogetherColors.blue,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Icon(Icons.date_range_outlined, color: TogetherColors.ink),
    );
    final title = Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Cycle estimates', style: theme.textTheme.titleMedium),
          Text(
            'Based on recorded history',
            style: theme.textTheme.bodySmall?.copyWith(color: secondary),
          ),
        ],
      ),
    );
    final estimatesSwitch = _CycleSettingsSwitch(
      switchKey: const ValueKey('cycle-estimates-switch'),
      semanticLabel: 'Cycle estimates',
      value: enabled,
      onChanged: onChanged,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (compactHeader) ...[
          Row(children: [leading, const SizedBox(width: 12), title]),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: estimatesSwitch,
          ),
        ] else
          Row(
            children: [
              leading,
              const SizedBox(width: 12),
              title,
              estimatesSwitch,
            ],
          ),
        if (enabled && !concealed) ...[
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _CycleStatistic(
                  label: 'Average cycle',
                  value: cycleDays,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _CycleStatistic(
                  label: 'Average period',
                  value: periodDays,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Estimates may change as more information is recorded.',
            style: theme.textTheme.bodySmall?.copyWith(color: secondary),
          ),
        ] else ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              enabled ? 'Cycle information is concealed.' : 'Recorded history remains available. Future estimates and preparation windows are disabled.',
              style: theme.textTheme.bodySmall?.copyWith(color: secondary),
            ),
          ),
        ],
      ],
    );
  }
}

class _CycleStatistic extends StatelessWidget {
  const _CycleStatistic({required this.label, required this.value});

  final String label;
  final int? value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final secondary = theme.extension<TogetherPalette>()!.secondaryText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(color: secondary),
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 5,
          children: [
            Text(
              value?.toString() ?? '—',
              style: theme.textTheme.headlineSmall,
            ),
            if (value != null)
              Text(
                'days',
                style: theme.textTheme.bodySmall?.copyWith(color: secondary),
              ),
          ],
        ),
      ],
    );
  }
}

class _CycleTrackingDecisionSheet extends StatefulWidget {
  const _CycleTrackingDecisionSheet({required this.enabling});

  final bool enabling;

  @override
  State<_CycleTrackingDecisionSheet> createState() =>
      _CycleTrackingDecisionSheetState();
}

class _CycleTrackingDecisionSheetState
    extends State<_CycleTrackingDecisionSheet> {
  bool agreementConfirmed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final enabling = widget.enabling;
    final maxHeight = MediaQuery.sizeOf(context).height * .9;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            fit: FlexFit.loose,
            child: SingleChildScrollView(
              padding: const EdgeInsetsDirectional.fromSTEB(24, 16, 24, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    enabling
                        ? 'Enable cycle tracking.'
                        : 'Disable cycle tracking?',
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    enabling
                        ? 'Only record information she willingly shares and agrees to have recorded. Tracking is optional and can be stopped at any time.'
                        : 'Cycle tracking, estimates and preparation windows will stop. Existing records will be retained but concealed. Enabling tracking again requires renewed agreement.',
                    style: theme.textTheme.bodyLarge,
                  ),
                  if (enabling) ...[
                    const SizedBox(height: 16),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: agreementConfirmed,
                      activeColor: TogetherColors.sage,
                      checkColor: TogetherColors.ink,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: const Text('She has agreed to cycle tracking.'),
                      onChanged: (value) =>
                          setState(() => agreementConfirmed = value ?? false),
                    ),
                  ],
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(24, 8, 24, 16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context, false),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        shape: const StadiumBorder(),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: !enabling || agreementConfirmed
                          ? () => Navigator.pop(context, true)
                          : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: TogetherColors.ink,
                        foregroundColor: TogetherColors.darkInk,
                        minimumSize: const Size.fromHeight(48),
                        shape: const StadiumBorder(),
                      ),
                      child: Text(
                        enabling ? 'Enable tracking' : 'Disable tracking',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrackingAgreementSheet extends StatelessWidget {
  const _TrackingAgreementSheet({required this.session});

  final CycleSession session;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final confirmed = session.consent;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(24, 16, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Tracking agreement',
                  key: const ValueKey('tracking-agreement-sheet-title'),
                  style: theme.textTheme.headlineSmall,
                ),
              ),
              IconButton(
                tooltip: 'Close',
                constraints: const BoxConstraints.tightFor(
                  width: 48,
                  height: 48,
                ),
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Icon(
                  confirmed ? Icons.verified_user_outlined : Icons.lock_outline,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    confirmed ? 'Agreement confirmed' : 'No current agreement',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            confirmed
                ? session.enabled
                      ? 'Cycle tracking is enabled with her agreement. It can be turned off at any time. Recorded information remains in this session unless it is deleted separately.'
                      : 'Her agreement is recorded, but cycle tracking is currently off. A fresh agreement is required before tracking can be enabled again.'
                : 'Cycle tracking is off. A fresh explicit agreement is required before it can be enabled.',
            style: theme.textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(title, style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 12),
      TogetherCard(
        padding: const EdgeInsets.all(16),
        child: Column(children: children),
      ),
    ],
  );
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.value,
    required this.description,
    this.trailing,
    this.onTap,
    this.interactionKey,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String value;
  final String description;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Key? interactionKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.extension<TogetherPalette>()!.secondaryText;
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: iconColor,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: TogetherColors.ink),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.titleSmall),
              const SizedBox(height: 4),
              Text(value, style: theme.textTheme.bodyLarge),
              const SizedBox(height: 4),
              Text(
                description,
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
            ],
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 8), trailing!],
      ],
    );
    if (onTap == null) return row;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: interactionKey,
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: row,
        ),
      ),
    );
  }
}
