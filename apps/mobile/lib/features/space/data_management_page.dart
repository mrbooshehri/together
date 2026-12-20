import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/shell_widgets.dart';
import '../../design_system/design_system.dart';
import '../../storage/backup_document_picker.dart';
import '../../storage/database_providers.dart';
import '../../storage/database_lifecycle.dart';
import '../../storage/portable_backup_service.dart';

final class DataManagementPage extends ConsumerStatefulWidget {
  const DataManagementPage({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  ConsumerState<DataManagementPage> createState() => _DataManagementPageState();
}

final class _DataManagementPageState extends ConsumerState<DataManagementPage> {
  bool _busy = false;
  String? _message;

  Future<void> _createBackup() async {
    final passphrase = await _askForPassphrase(confirm: true);
    if (passphrase == null || !mounted) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    Uint8List? archive;
    try {
      archive = await ref
          .read(portableBackupServiceProvider)
          .createBackup(passphrase);
      final saved = await const BackupDocumentPicker().save(archive);
      if (mounted) {
        setState(
          () => _message = saved
              ? 'Encrypted backup saved. Together cannot recover a forgotten passphrase.'
              : 'Backup was not saved. Your database was not changed.',
        );
      }
    } on PortableBackupException catch (error) {
      if (mounted) setState(() => _message = _failureMessage(error.failure));
    } finally {
      archive?.fillRange(0, archive.length, 0);
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restoreBackup() async {
    setState(() {
      _busy = true;
      _message = null;
    });
    final Uint8List? archive;
    try {
      archive = await const BackupDocumentPicker().open();
    } catch (_) {
      if (mounted) setState(() => _message = 'The backup could not be opened.');
      if (mounted) setState(() => _busy = false);
      return;
    }
    if (!mounted) {
      archive?.fillRange(0, archive.length, 0);
      return;
    }
    if (archive == null) {
      setState(() => _busy = false);
      return;
    }
    try {
      final passphrase = await _askForPassphrase(confirm: false);
      if (passphrase == null || !mounted) return;
      final summary = await ref
          .read(portableBackupServiceProvider)
          .previewBackup(archive, passphrase);
      if (!mounted) return;
      final confirmed = await _confirmReplacement(summary);
      if (!confirmed || !mounted) return;
      await ref
          .read(portableBackupServiceProvider)
          .restoreBackup(archive, passphrase, replacementConfirmed: true);
      if (mounted) {
        setState(
          () => _message = 'Restore complete. Cycle tracking remains off and concealed; review its consent in Care settings before use.',
        );
      }
    } on PortableBackupException catch (error) {
      if (mounted) setState(() => _message = _failureMessage(error.failure));
    } finally {
      archive.fillRange(0, archive.length, 0);
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<String?> _askForPassphrase({required bool confirm}) async {
    final first = TextEditingController();
    final second = TextEditingController();
    try {
      return await showDialog<String>(
        context: context,
        useRootNavigator: true,
        builder: (context) => StatefulBuilder(
          builder: (context, update) => AlertDialog(
            title: Text(confirm ? 'Protect your backup' : 'Unlock backup'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  confirm
                      ? 'Choose a passphrase with 12 to 1,024 characters. If you forget it, the backup cannot be recovered.'
                      : 'Enter the passphrase used when this backup was created.',
                ),
                const SizedBox(height: TogetherSpacing.x12),
                TextField(
                  controller: first,
                  obscureText: true,
                  autofocus: true,
                  maxLength: 1024,
                  autofillHints: const [],
                  enableSuggestions: false,
                  autocorrect: false,
                  decoration: InputDecoration(
                    labelText: 'Backup passphrase',
                    errorText:
                        confirm &&
                            first.text.isNotEmpty &&
                            first.text.runes.length < 12
                        ? 'Use at least 12 characters.'
                        : null,
                  ),
                  onChanged: (_) => update(() {}),
                ),
                if (confirm) ...[
                  const SizedBox(height: TogetherSpacing.x12),
                  TextField(
                    controller: second,
                    obscureText: true,
                    maxLength: 1024,
                    enableSuggestions: false,
                    autocorrect: false,
                    decoration: InputDecoration(
                      labelText: 'Confirm passphrase',
                      errorText:
                          second.text.isNotEmpty && first.text != second.text
                          ? 'Passphrases do not match.'
                          : null,
                    ),
                    onChanged: (_) => update(() {}),
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () =>
                    Navigator.of(context, rootNavigator: true).pop(),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed:
                    first.text.runes.length >= 12 &&
                        (!confirm || first.text == second.text)
                    ? () => Navigator.of(
                        context,
                        rootNavigator: true,
                      ).pop(first.text)
                    : null,
                child: Text(confirm ? 'Continue' : 'Unlock backup'),
              ),
            ],
          ),
        ),
      );
    } finally {
      first.dispose();
      second.dispose();
    }
  }

  Future<bool> _confirmReplacement(PortableBackupSummary summary) async =>
      await showDialog<bool>(
        context: context,
        useRootNavigator: true,
        builder: (context) => AlertDialog(
          title: const Text('Replace personal records?'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Validated Together backup, format ${summary.schemaVersion}.',
                  ),
                  const SizedBox(height: TogetherSpacing.x12),
                  const Text('Records in this backup:'),
                  const SizedBox(height: TogetherSpacing.x8),
                  for (final domain in summary.domains)
                    Padding(
                      padding: const EdgeInsets.only(
                        bottom: TogetherSpacing.x4,
                      ),
                      child: Text('• $domain'),
                    ),
                  const SizedBox(height: TogetherSpacing.x12),
                  const Text(
                    'Restoring replaces current supported records. Cancel or any failed validation leaves them unchanged. A record deleted after this backup was created may return from the older snapshot. Cycle records are restored concealed; Cycle tracking and estimates stay off until consent is reviewed again.',
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.of(context, rootNavigator: true).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.of(context, rootNavigator: true).pop(true),
              child: const Text('Replace records'),
            ),
          ],
        ),
      ) ??
      false;

  String _failureMessage(PortableBackupFailure failure) => switch (failure) {
    PortableBackupFailure.persistenceUnavailable => 'Encrypted personal storage is not enabled. Backup and restore are unavailable until its security gate passes.',
    PortableBackupFailure.invalidArchive => 'The passphrase is incorrect or the backup is damaged or unsupported. Existing records were preserved.',
    PortableBackupFailure.operationFailed =>
      'The operation could not be completed. Existing records were preserved.',
  };

  @override
  Widget build(BuildContext context) {
    final gateOpen = ref.watch(databasePersistenceGateProvider);
    final lifecycle = ref.watch(databaseLifecycleProvider);
    final available =
        gateOpen && lifecycle.phase == DatabaseLifecyclePhase.ready;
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
            Text(
              'Data management',
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: TogetherSpacing.x12),
            const Text(
              'Create an encrypted backup in local device storage or replace supported records from one. Together never uploads backup files.',
            ),
            const SizedBox(height: TogetherSpacing.x24),
            TogetherCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Backup coverage',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: TogetherSpacing.x8),
                  const Text(
                    'Includes activity definitions and Recorded Actions; partner preferences; Cycle consent history, records and settings; Care inventory; Saved Ideas; calendar-source settings; Occasions; Plans, milestones, steps, dependencies, budgets, expenses and inspiration links; Reminders and outcomes; Availability rules, exceptions and known commitments; Personal Goals; and Message Treasury categories, messages and plan links.',
                  ),
                  const SizedBox(height: TogetherSpacing.x8),
                  const Text(
                    'Does not include device-bound Keystore keys, authentication credentials, Android permissions, notification delivery state, appearance preferences, external calendar contents, or session-only data. Restore never turns Cycle tracking or estimates back on.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: TogetherSpacing.x12),
            TogetherCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TogetherButton(
                    label: 'Create encrypted backup',
                    onPressed: available && !_busy ? _createBackup : null,
                  ),
                  const SizedBox(height: TogetherSpacing.x8),
                  const Text(
                    'A forgotten backup passphrase cannot be recovered.',
                  ),
                  const SizedBox(height: TogetherSpacing.x8),
                  const Text('Encrypted backup files are limited to 128 MiB.'),
                  const SizedBox(height: TogetherSpacing.x16),
                  TogetherButton(
                    label: 'Restore backup',
                    variant: TogetherButtonVariant.secondary,
                    onPressed: available && !_busy ? _restoreBackup : null,
                  ),
                ],
              ),
            ),
            if (!available) ...[
              const SizedBox(height: TogetherSpacing.x12),
              const TogetherCard(
                child: Text(
                  'Encrypted production storage is currently disabled. These controls remain unavailable until the mandatory persistence security gate passes. Android automatic backup exclusion remains active and is separate from these manual workflows.',
                ),
              ),
            ],
            if (_busy) ...[
              const SizedBox(height: TogetherSpacing.x16),
              const Center(child: CircularProgressIndicator()),
            ],
            if (_message case final message?) ...[
              const SizedBox(height: TogetherSpacing.x12),
              TogetherCard(child: Text(message)),
            ],
          ],
        ),
      ),
    );
  }
}
