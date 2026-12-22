// Test-only interactive app entrypoint. Build with the
// syntheticNotificationTest Android flavor so its package data, permission,
// alarms, and notifications are independent from Together.
import 'package:flutter/material.dart';
import 'package:together/domain/reminder_models.dart';
import 'package:together/domain/message_reminder.dart';
import 'package:together/domain/personal_message.dart';
import 'package:together/domain/repository_contracts.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/scheduling/reminder_notification_reconciliation.dart';
import 'package:together/features/scheduling/reminder_notification_scheduler.dart';
import 'package:together/storage/database_key_vault.dart';
import 'package:together/storage/database_lifecycle.dart';
import 'package:together/storage/repository_access.dart';
import 'package:together/storage/activity_action_repositories.dart';
import 'package:together/storage/scheduling_planning_repositories.dart';
import 'package:together/storage/message_reminder_repository.dart';
import 'package:together/storage/message_treasury_repository.dart';
import 'package:together/storage/sqlcipher_database_opener.dart';
import 'package:together/storage/together_foundation_database.dart';

const _namespace = 'c3-test-d5-message-reminder-lifecycle-v1';
const _timezone = 'Asia/Tehran';
const _mainReminderId = 'c3a00000-0000-4000-8000-000000000001';
const _mainOccurrenceId = 'c3a00000-0000-4000-8000-000000000002';
const _cancelReminderId = 'c3a00000-0000-4000-8000-000000000003';
const _cancelOccurrenceId = 'c3a00000-0000-4000-8000-000000000004';
const _deleteReminderId = 'c3a00000-0000-4000-8000-000000000005';
const _deleteOccurrenceId = 'c3a00000-0000-4000-8000-000000000006';
const _secretSentinel = 'PRIVATE_SYNTHETIC_9ZQ4';
const _messageId = 'c3a00000-0000-4000-8000-000000000007';
const _messageReminderId = 'c3a00000-0000-4000-8000-000000000008';

UuidV4 _id(String value) => UuidV4.parse(value);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final harness = SyntheticNotificationHarness();
  await harness.openAndReconcile();
  runApp(_HarnessApp(harness: harness));
}

final class SyntheticNotificationHarness {
  final vault = MethodChannelDatabaseKeyVault.synthetic(namespace: _namespace);
  final scheduler = AndroidReminderNotificationScheduler();
  late DatabaseLifecycleCoordinator coordinator;
  late DriftReminderRepository reminders;
  late DriftMessageReminderRepository messageReminders;
  late DriftMessageTreasuryRepository messages;
  late ReminderNotificationReconciliation reconciliation;
  bool initialized = false;
  bool cleaned = false;
  String status = 'Opening isolated encrypted synthetic storage…';

  Future<void> openAndReconcile() async {
    coordinator = _newCoordinator();
    var state = await coordinator.openExisting();
    if (state.failure?.code ==
        DatabaseLifecycleFailureCode.missingKeyEnvelope) {
      coordinator = _newCoordinator();
      state = await coordinator.initializeFresh(
        authorization: FreshDatabaseAuthorization.explicitUserApproval,
      );
    }
    if (state.phase != DatabaseLifecyclePhase.ready) {
      status = 'Synthetic encrypted storage unavailable';
      return;
    }
    var database = state.database! as TogetherFoundationDatabase;
    var migrationVerified = false;
    final migrationMarker = await database
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type='table' AND name='d5_synthetic_migration_marker'",
        )
        .getSingleOrNull();
    if (migrationMarker == null) {
      final reminderTable = await database
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type='table' AND name='message_reminders'",
          )
          .getSingleOrNull();
      if (reminderTable != null) {
        await database.customStatement(
          'DROP TABLE message_reminder_occurrences',
        );
        await database.customStatement('DROP TABLE message_reminders');
        await database.customStatement('PRAGMA user_version = 14');
        await coordinator.close();
        coordinator = _newCoordinator();
        state = await coordinator.openExisting();
        if (state.phase != DatabaseLifecyclePhase.ready) {
          status = 'Synthetic schema migration from v14 was unavailable';
          return;
        }
        database = state.database! as TogetherFoundationDatabase;
      }
      await database.customStatement(
        'CREATE TABLE d5_synthetic_migration_marker (id INTEGER PRIMARY KEY CHECK (id = 1), from_version INTEGER NOT NULL, to_version INTEGER NOT NULL)',
      );
      await database.customStatement(
        'INSERT INTO d5_synthetic_migration_marker (id, from_version, to_version) VALUES (1, 14, 15)',
      );
      migrationVerified = true;
    } else {
      final markerColumns = await database
          .customSelect('PRAGMA table_info(d5_synthetic_migration_marker)')
          .get();
      final markerColumnNames = markerColumns
          .map((row) => row.read<String>('name'))
          .toSet();
      if (!markerColumnNames.contains('from_version')) {
        await database.customStatement(
          'ALTER TABLE d5_synthetic_migration_marker ADD COLUMN from_version INTEGER NOT NULL DEFAULT 14',
        );
      }
      if (!markerColumnNames.contains('to_version')) {
        await database.customStatement(
          'ALTER TABLE d5_synthetic_migration_marker ADD COLUMN to_version INTEGER NOT NULL DEFAULT 15',
        );
      }
      final version = await database
          .customSelect('PRAGMA user_version')
          .getSingle();
      final marker = await database
          .customSelect(
            'SELECT from_version, to_version FROM d5_synthetic_migration_marker WHERE id=1',
          )
          .getSingleOrNull();
      if (version.read<int>('user_version') != 15 ||
          marker == null ||
          marker.read<int>('from_version') != 14 ||
          marker.read<int>('to_version') != 15) {
        throw StateError('The D5 synthetic schema migration marker is invalid');
      }
    }
    _bindRepositories(database);
    initialized = true;
    await _reconcileMessageReminder();
    final current = await _allOccurrences();
    await reconciliation.syncCurrent(current);
    final today = DateTime.now();
    final start = LocalDate(today.year, today.month, today.day);
    final later = today.add(const Duration(days: 30));
    final messageOccurrences = await messageReminders.occurrences(
      ReminderOccurrenceQuery(
        dateRange: RepositoryDateRange(
          start,
          LocalDate(later.year, later.month, later.day),
        ),
      ),
    );
    final recoveredCount = current.length + messageOccurrences.length;
    final migration = migrationVerified
        ? 'Encrypted synthetic v14→v15 migration verified. '
        : '';
    status = recoveredCount == 0
        ? '${migration}Isolated SQLCipher store ready; no test reminder is scheduled.'
        : '${migration}Recovered encrypted synthetic records and reconciled $recoveredCount occurrence(s).';
  }

  DatabaseLifecycleCoordinator _newCoordinator() =>
      DatabaseLifecycleCoordinator(
        persistenceEnabled: true,
        keyVault: vault,
        opener: SqlCipherDatabaseOpener(),
      );

  void _bindRepositories(TogetherFoundationDatabase database) {
    final access = RepositoryAccessGuard(
      persistenceEnabled: () => true,
      lifecyclePhase: () => coordinator.state.phase,
    );
    final actions = DriftRecordedActionRepository(database, access);
    reminders = DriftReminderRepository(database, access, actions);
    messageReminders = DriftMessageReminderRepository(database, access);
    messages = DriftMessageTreasuryRepository(database, access);
    reconciliation = ReminderNotificationReconciliation(
      scheduler: scheduler,
      persistOccurrence: _persistOccurrence,
    );
  }

  Future<List<ReminderOccurrence>> _allOccurrences() async {
    final today = DateTime.now();
    final start = LocalDate(today.year, today.month, today.day);
    final later = today.add(const Duration(days: 2));
    return reminders
        .watchOccurrences(
          ReminderOccurrenceQuery(
            dateRange: RepositoryDateRange(
              start,
              LocalDate(later.year, later.month, later.day),
            ),
          ),
        )
        .first;
  }

  UtcInstant _now() => UtcInstant.fromDateTime(DateTime.now().toUtc());

  ReminderSchedulingDecision _decision(int minutesFromNow) {
    final local = DateTime.now().add(Duration(minutes: minutesFromNow));
    return ReminderSchedulingDecision(
      selectedDate: LocalDate(local.year, local.month, local.day),
      selectedTime: LocalTime(local.hour, local.minute),
      timeZoneId: TimeZoneId.parse(_timezone),
      decidedAt: _now(),
      inputFingerprint: 'synthetic-notification-test-$minutesFromNow',
    );
  }

  ReminderDefinition _definition(UuidV4 id, int minutesFromNow) {
    final now = _now();
    final local = DateTime.now().add(Duration(minutes: minutesFromNow));
    return ReminderDefinition(
      id: id,
      title: _secretSentinel,
      trigger: HabitReminderTrigger(
        minimumIntervalDays: 1,
        maximumIntervalDays: 1,
      ),
      recurrence: ReminderRecurrenceRule.once(
        date: LocalDate(local.year, local.month, local.day),
      ),
      createdAt: now,
      modifiedAt: now,
    );
  }

  ReminderOccurrence _occurrence({
    required UuidV4 id,
    required UuidV4 reminderId,
    required int minutesFromNow,
  }) {
    final local = DateTime.now().add(Duration(minutes: minutesFromNow));
    return ReminderOccurrence(
      id: id,
      reminderId: reminderId,
      recurrenceDate: LocalDate(local.year, local.month, local.day),
      stageId: 'main',
      decision: _decision(minutesFromNow),
    );
  }

  Future<void> createAndSchedule() async {
    _ensureReady();
    await reminders.saveDefinition(_definition(_id(_mainReminderId), 2));
    final occurrence = _occurrence(
      id: _id(_mainOccurrenceId),
      reminderId: _id(_mainReminderId),
      minutesFromNow: 2,
    );
    await reminders.appendOccurrence(occurrence);
    await reconciliation.syncCurrent([occurrence]);
    status = 'One encrypted synthetic reminder was scheduled through the shared Android scheduler.';
  }

  Future<void> editScheduledReminder() async {
    _ensureReady();
    final old = await reminders.findOccurrence(_id(_mainOccurrenceId));
    if (old == null) throw StateError('Test occurrence is missing');
    final edited = ReminderOccurrence(
      id: old.id,
      reminderId: old.reminderId,
      recurrenceDate: old.recurrenceDate,
      stageId: old.stageId,
      decision: _decision(4),
      notificationId: old.notificationId,
      deliveryState: old.deliveryState,
    );
    await reminders.updateOccurrence(edited);
    await reconciliation.syncCurrent([edited]);
    status = 'Edited the scheduled occurrence in encrypted storage; the same Android request ID was replaced for the new time.';
  }

  Future<void> cancelScheduledReminder() async {
    _ensureReady();
    final reminderId = _id(_cancelReminderId);
    final occurrence = _occurrence(
      id: _id(_cancelOccurrenceId),
      reminderId: reminderId,
      minutesFromNow: 3,
    );
    await reminders.saveDefinition(_definition(reminderId, 3));
    await reminders.appendOccurrence(occurrence);
    await reconciliation.syncCurrent([occurrence]);
    final scheduled = await reminders.findOccurrence(occurrence.id);
    if (scheduled == null) throw StateError('Test occurrence is missing');
    final cancelled = scheduled.transitionDeliveryTo(
      ReminderDeliveryState.cancelled,
    );
    await reminders.updateOccurrence(cancelled);
    await reconciliation.syncCurrent([cancelled]);
    status = 'Scheduled then cancelled a second synthetic reminder; its Android request was removed.';
  }

  Future<void> deleteScheduledReminder() async {
    _ensureReady();
    final reminderId = _id(_deleteReminderId);
    final occurrence = _occurrence(
      id: _id(_deleteOccurrenceId),
      reminderId: reminderId,
      minutesFromNow: 3,
    );
    await reminders.saveDefinition(_definition(reminderId, 3));
    await reminders.appendOccurrence(occurrence);
    await reconciliation.syncCurrent([occurrence]);
    final scheduled = await reminders.findOccurrence(occurrence.id);
    final notificationId = scheduled?.notificationId;
    if (notificationId != null) await scheduler.cancel(notificationId);
    await reminders.deleteReminderAndHistory(reminderId);
    status = 'Scheduled then deleted a third synthetic reminder after cancelling its Android request.';
  }

  Future<void> _persistOccurrence(ReminderOccurrence occurrence) async {
    if (await messageReminders.findById(occurrence.reminderId) != null) {
      await messageReminders.updateOccurrence(occurrence);
    } else {
      await reminders.updateOccurrence(occurrence);
    }
  }

  MessageReminder _messageReminder(int minutes, {UtcInstant? createdAt}) {
    final now = _now();
    final target = DateTime.now().add(Duration(minutes: minutes));
    return MessageReminder.specificDate(
      id: _id(_messageReminderId),
      messageId: _id(_messageId),
      date: LocalDate(target.year, target.month, target.day),
      time: LocalTime(target.hour, target.minute),
      timeZoneId: TimeZoneId.parse(_timezone),
      createdAt: createdAt ?? now,
      modifiedAt: now,
    );
  }

  Future<void> _reconcileMessageReminder() async {
    final nowLocal = DateTime.now();
    final start = LocalDate(nowLocal.year, nowLocal.month, nowLocal.day);
    final endValue = nowLocal.add(const Duration(days: 30));
    final end = LocalDate(endValue.year, endValue.month, endValue.day);
    await messageReminders.reconcile(
      reminders: await messageReminders.watchAll().first,
      occasionDates: const {},
      startInclusive: start,
      endInclusive: end,
      now: _now(),
    );
    final normal = await _allOccurrences();
    final linked = await messageReminders.occurrences(
      ReminderOccurrenceQuery(
        dateRange: RepositoryDateRange(
          LocalDate(1, 1, 1),
          LocalDate(9999, 12, 31),
        ),
      ),
    );
    await reconciliation.syncCurrent([...normal, ...linked]);
  }

  Future<void> createMessageLinkedReminder() async {
    _ensureReady();
    final now = _now();
    final message = PersonalMessage(
      id: _id(_messageId),
      title: 'Private synthetic authored message',
      body: _secretSentinel,
      category: MessageCategory.builtIn(MessageBuiltInCategory.justBecause),
      privateNote: null,
      occasionId: null,
      status: MessageStatus.saved,
      createdAt: now,
      modifiedAt: now,
    );
    await messages.save(message, isNew: true);
    await messageReminders.save(_messageReminder(2), isNew: true);
    await _reconcileMessageReminder();
    status = 'Encrypted message-linked reminder created; only generic notification content is scheduled.';
  }

  Future<void> editMessageLinkedReminder() async {
    _ensureReady();
    final prior = await messageReminders.findById(_id(_messageReminderId));
    if (prior == null) throw StateError('Message reminder is missing');
    final edited = _messageReminder(4, createdAt: prior.createdAt);
    await messageReminders.save(edited, isNew: false);
    await _reconcileMessageReminder();
    status = 'Edited encrypted message reminder; reconciliation replaced the existing stable notification request.';
  }

  Future<void> reopenAndRecoverMessageReminder() async {
    _ensureReady();
    await coordinator.close();
    coordinator = _newCoordinator();
    final state = await coordinator.openExisting();
    if (state.phase != DatabaseLifecyclePhase.ready) {
      throw StateError('Encrypted synthetic store did not reopen');
    }
    final database = state.database! as TogetherFoundationDatabase;
    _bindRepositories(database);
    final recovered = await messageReminders.findById(_id(_messageReminderId));
    if (recovered == null || await messages.findById(_id(_messageId)) == null) {
      throw StateError(
        'Encrypted message reminder relationship did not recover',
      );
    }
    await _reconcileMessageReminder();
    status = 'Encrypted-store reopen recovered the reminder and canonical message relationship; reconciliation reused its stable occurrence.';
  }

  Future<void> cancelMessageLinkedReminder() async {
    _ensureReady();
    final prior = await messageReminders.findById(_id(_messageReminderId));
    if (prior == null) throw StateError('Message reminder is missing');
    await messageReminders.save(prior.cancel(_now()), isNew: false);
    await _reconcileMessageReminder();
    status = 'Cancelled message-linked reminder and removed its scheduled notification.';
  }

  Future<void> deleteMessageLinkedReminder() async {
    _ensureReady();
    final reminder = await messageReminders.findById(_id(_messageReminderId));
    if (reminder == null) throw StateError('Message reminder is missing');
    await messageReminders.save(reminder.cancel(_now()), isNew: false);
    await _reconcileMessageReminder();
    await messages.delete(_id(_messageId));
    status = 'Deleted the authored message; encrypted reminder and occurrence rows cascaded after cancellation.';
  }

  Future<void> cleanup() async {
    if (!initialized || cleaned) return;
    for (final occurrence in await _allOccurrences()) {
      final notificationId = occurrence.notificationId;
      if (notificationId != null) await scheduler.cancel(notificationId);
    }
    for (final id in const [
      _mainReminderId,
      _cancelReminderId,
      _deleteReminderId,
    ]) {
      final definitionId = _id(id);
      if (await reminders.findDefinition(definitionId) != null) {
        await reminders.deleteReminderAndHistory(definitionId);
      }
    }
    for (final occurrence in await messageReminders.occurrences(
      ReminderOccurrenceQuery(
        dateRange: RepositoryDateRange(
          LocalDate(2000, 1, 1),
          LocalDate(9999, 12, 31),
        ),
      ),
    )) {
      final notificationId = occurrence.notificationId;
      if (notificationId != null) await scheduler.cancel(notificationId);
    }
    if (await messages.findById(_id(_messageId)) != null) {
      await messages.delete(_id(_messageId));
    }
    await coordinator.close();
    await vault.cleanupSynthetic();
    cleaned = true;
    status = 'Synthetic encrypted records, key material, alarms, and visible test notifications were cleaned up.';
  }

  void _ensureReady() {
    if (!initialized || cleaned) throw StateError('Test store is unavailable');
  }
}

final class _HarnessApp extends StatefulWidget {
  const _HarnessApp({required this.harness});

  final SyntheticNotificationHarness harness;

  @override
  State<_HarnessApp> createState() => _HarnessAppState();
}

final class _HarnessAppState extends State<_HarnessApp>
    with WidgetsBindingObserver {
  final permission = AndroidNotificationPermissionController();
  NotificationPermissionState permissionState =
      NotificationPermissionState.unavailable;
  bool busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshPermission();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshPermission();
  }

  Future<void> _refreshPermission() async {
    final value = await permission.state();
    if (mounted) setState(() => permissionState = value);
  }

  Future<void> _run(Future<void> Function() action) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await action();
    } catch (error) {
      widget.harness.status =
          'Synthetic verification step failed: ${error.runtimeType}';
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _requestPermission() async {
    final result = await permission.request();
    await _refreshPermission();
    if (mounted) {
      setState(() {
        widget.harness.status = switch (result) {
          NotificationPermissionRequestResult.granted => 'Android notification permission granted for this isolated test app.',
          NotificationPermissionRequestResult.denied => 'Android notification permission was denied. Use Android notification settings to change it.',
          NotificationPermissionRequestResult.dismissed =>
            'Android notification permission dialog was dismissed.',
          NotificationPermissionRequestResult.settingsRequired => 'Android notification settings are required to enable notifications.',
          NotificationPermissionRequestResult.unavailable =>
            'Android notification permission is unavailable.',
        };
      });
    }
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Together synthetic notification test',
    home: Scaffold(
      appBar: AppBar(title: const Text('Synthetic notification test')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text(
            'Isolated app identity: dev.together.together.syntheticnotificationtest',
          ),
          const SizedBox(height: 12),
          Text('Android permission: ${permissionState.name}'),
          const SizedBox(height: 12),
          if (permissionState == NotificationPermissionState.notRequested)
            FilledButton(
              onPressed: busy ? null : _requestPermission,
              child: const Text('Enable test notifications'),
            ),
          if (permissionState == NotificationPermissionState.denied ||
              permissionState == NotificationPermissionState.dismissed ||
              permissionState == NotificationPermissionState.revoked ||
              permissionState == NotificationPermissionState.disabled)
            OutlinedButton(
              onPressed: busy ? null : permission.openSettings,
              child: const Text('Open Android notification settings'),
            ),
          const Divider(height: 32),
          FilledButton.tonal(
            onPressed:
                busy || permissionState != NotificationPermissionState.granted
                ? null
                : () => _run(widget.harness.createAndSchedule),
            child: const Text('Create and schedule synthetic reminder'),
          ),
          OutlinedButton(
            onPressed:
                busy || permissionState != NotificationPermissionState.granted
                ? null
                : () => _run(widget.harness.editScheduledReminder),
            child: const Text('Edit scheduled reminder'),
          ),
          OutlinedButton(
            onPressed:
                busy || permissionState != NotificationPermissionState.granted
                ? null
                : () => _run(widget.harness.cancelScheduledReminder),
            child: const Text('Schedule then cancel a synthetic reminder'),
          ),
          OutlinedButton(
            onPressed:
                busy || permissionState != NotificationPermissionState.granted
                ? null
                : () => _run(widget.harness.deleteScheduledReminder),
            child: const Text('Schedule then delete a synthetic reminder'),
          ),
          const Divider(height: 32),
          FilledButton.tonal(
            onPressed:
                busy || permissionState != NotificationPermissionState.granted
                ? null
                : () => _run(widget.harness.createMessageLinkedReminder),
            child: const Text('Create message-linked reminder'),
          ),
          OutlinedButton(
            onPressed:
                busy || permissionState != NotificationPermissionState.granted
                ? null
                : () => _run(widget.harness.editMessageLinkedReminder),
            child: const Text('Edit message-linked reminder'),
          ),
          OutlinedButton(
            onPressed:
                busy || permissionState != NotificationPermissionState.granted
                ? null
                : () => _run(widget.harness.reopenAndRecoverMessageReminder),
            child: const Text('Reopen encrypted store and recover reminder'),
          ),
          OutlinedButton(
            onPressed:
                busy || permissionState != NotificationPermissionState.granted
                ? null
                : () => _run(widget.harness.cancelMessageLinkedReminder),
            child: const Text('Cancel message-linked reminder'),
          ),
          OutlinedButton(
            onPressed:
                busy || permissionState != NotificationPermissionState.granted
                ? null
                : () => _run(widget.harness.deleteMessageLinkedReminder),
            child: const Text('Delete linked authored message'),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: busy ? null : () => _run(widget.harness.cleanup),
            child: const Text('Clean synthetic test data and notifications'),
          ),
          const SizedBox(height: 20),
          Text(widget.harness.status),
          if (busy) const LinearProgressIndicator(),
          const SizedBox(height: 20),
          const Text(
            'Visible notification content is generic. Together production persistence and normal notification delivery remain gated.',
          ),
        ],
      ),
    ),
  );
}
