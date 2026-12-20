import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:together/domain/personal_message.dart';
import 'package:together/domain/plan_inspiration_link.dart';
import 'package:together/domain/planning_models.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/storage/activity_action_repositories.dart';
import 'package:together/storage/backup_document_picker.dart';
import 'package:together/storage/database_key_vault.dart';
import 'package:together/storage/database_lifecycle.dart';
import 'package:together/storage/message_treasury_repository.dart';
import 'package:together/storage/portable_backup_service.dart';
import 'package:together/storage/repository_access.dart';
import 'package:together/storage/scheduling_planning_repositories.dart';
import 'package:together/storage/sqlcipher_database_opener.dart';
import 'package:together/storage/together_foundation_database.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('portable encrypted backup validates and replaces atomically', (
    tester,
  ) async {
    final suffix = Random.secure().nextInt(0x7fffffff).toRadixString(16);
    final sourceVault = MethodChannelDatabaseKeyVault.synthetic(
      namespace: 'c3-test-backup-source-$suffix',
    );
    final targetVault = MethodChannelDatabaseKeyVault.synthetic(
      namespace: 'c3-test-backup-target-$suffix',
    );
    final opener = SqlCipherDatabaseOpener();
    final source = DatabaseLifecycleCoordinator(
      persistenceEnabled: true,
      keyVault: sourceVault,
      opener: opener,
    );
    final target = DatabaseLifecycleCoordinator(
      persistenceEnabled: true,
      keyVault: targetVault,
      opener: opener,
    );
    const passphrase = 'synthetic portable passphrase 2026';
    const sourceSentinel = 'synthetic-backup-source-record';
    const targetSentinel = 'synthetic-backup-target-record';
    try {
      final sourceState = await source.initializeFresh(
        authorization: FreshDatabaseAuthorization.explicitUserApproval,
      );
      final targetState = await target.initializeFresh(
        authorization: FreshDatabaseAuthorization.explicitUserApproval,
      );
      expect(sourceState.phase, DatabaseLifecyclePhase.ready);
      expect(targetState.phase, DatabaseLifecyclePhase.ready);
      final sourceDatabase =
          sourceState.database! as TogetherFoundationDatabase;
      final targetDatabase =
          targetState.database! as TogetherFoundationDatabase;
      final sourceGuard = RepositoryAccessGuard(
        persistenceEnabled: () => true,
        lifecyclePhase: () => source.state.phase,
      );
      final sourcePlanning = DriftPlanningRepository(
        sourceDatabase,
        sourceGuard,
        DriftRecordedActionRepository(sourceDatabase, sourceGuard),
      );
      final sourceMessages = DriftMessageTreasuryRepository(
        sourceDatabase,
        sourceGuard,
      );
      final plan = MomentPlan(
        id: _id(100),
        title: 'Synthetic linked backup plan',
        planType: PlanType.special,
        specialPlanCategory: SpecialPlanCategory.celebration,
        scheduleAnchor: PlanScheduleAnchor.standalone(),
        createdAt: _instant(100),
        modifiedAt: _instant(100),
      );
      await sourcePlanning.savePlanAggregate(
        plan: plan,
        steps: const [],
        dependencies: const [],
      );
      final message = PersonalMessage(
        id: _id(101),
        title: 'Synthetic linked message',
        body: 'Synthetic linked body',
        category: MessageCategory.custom(id: _id(102), name: 'Synthetic'),
        privateNote: null,
        occasionId: null,
        status: MessageStatus.saved,
        createdAt: _instant(101),
        modifiedAt: _instant(101),
      );
      await sourceMessages.saveCustomCategory(message.category);
      await sourceMessages.save(message, isNew: true);
      final inspiration = PlanInspirationLink(
        id: _id(103),
        planId: plan.id,
        source: PlanInspirationSource.message,
        sourceId: message.id,
        linkedAt: _instant(102),
      );
      await sourcePlanning.addPlanInspirationLink(inspiration);
      await sourceDatabase.customStatement(
        'CREATE TABLE synthetic_backup_records('
        'id TEXT PRIMARY KEY, title TEXT NOT NULL)',
      );
      await sourceDatabase.customStatement(
        'CREATE TABLE synthetic_backup_links('
        'id TEXT PRIMARY KEY, record_id TEXT NOT NULL '
        'REFERENCES synthetic_backup_records(id))',
      );
      await sourceDatabase.customStatement(
        'INSERT INTO synthetic_backup_records VALUES (?, ?)',
        const ['source-id', sourceSentinel],
      );
      await sourceDatabase.customStatement(
        'INSERT INTO synthetic_backup_links VALUES (?, ?)',
        const ['link-id', 'source-id'],
      );
      await sourceDatabase.customStatement(
        'INSERT INTO cycle_tracking_settings '
        '(singleton, tracking_enabled, estimates_enabled, '
        'preparation_window_days, privacy_concealed) VALUES (1, 1, 1, 3, 0)',
      );
      await targetDatabase.customStatement(
        'CREATE TABLE synthetic_backup_records('
        'id TEXT PRIMARY KEY, title TEXT NOT NULL)',
      );
      await targetDatabase.customStatement(
        'CREATE TABLE synthetic_backup_links('
        'id TEXT PRIMARY KEY, record_id TEXT NOT NULL '
        'REFERENCES synthetic_backup_records(id))',
      );
      await targetDatabase.customStatement(
        'INSERT INTO synthetic_backup_records VALUES (?, ?)',
        const ['target-id', targetSentinel],
      );

      final sourceLease = await sourceVault.retrieveExisting();
      final targetLease = await targetVault.retrieveExisting();
      final targetDatabasePath = targetLease.databasePath;
      final sourceKey = sourceLease.useKey(Uint8List.fromList);
      final targetKey = targetLease.useKey(Uint8List.fromList);
      expect(sourceKey, isNot(targetKey));
      sourceKey.fillRange(0, sourceKey.length, 0);
      targetKey.fillRange(0, targetKey.length, 0);

      // Model the file state at the narrow boundary after the old encrypted
      // database was retained but before the replacement moved into place.
      // This checks startup recovery logic, not an actual process kill.
      await target.close();
      await File(targetDatabasePath).rename('$targetDatabasePath.restore-old');
      final recoveredState = await target.openExisting();
      expect(recoveredState.phase, DatabaseLifecyclePhase.ready);
      final recovered = recoveredState.database! as TogetherFoundationDatabase;
      expect(
        (await recovered
                .customSelect(
                  "SELECT title FROM synthetic_backup_records WHERE id = 'target-id'",
                )
                .getSingle())
            .read<String>('title'),
        targetSentinel,
      );
      final sourceService = PortableBackupService(
        persistenceEnabled: true,
        lifecycleState: () => source.state,
        closeDatabase: source.close,
        openExisting: source.openExisting,
        keyVault: sourceVault,
        opener: opener,
      );
      final archive = await sourceService.createBackup(passphrase);
      sourceLease.close();
      targetLease.close();
      expect(_contains(archive, sourceSentinel), isFalse);

      final backupService = PortableBackupService(
        persistenceEnabled: true,
        lifecycleState: () => target.state,
        closeDatabase: target.close,
        openExisting: target.openExisting,
        keyVault: targetVault,
        opener: opener,
      );

      const picker = BackupDocumentPicker();
      expect(await picker.save(archive), isFalse);
      expect(
        (await (target.state.database! as TogetherFoundationDatabase)
                .customSelect(
                  "SELECT title FROM synthetic_backup_records WHERE id = 'target-id'",
                )
                .getSingle())
            .read<String>('title'),
        targetSentinel,
      );
      expect(await picker.save(archive), isTrue);
      expect(await picker.open(), isNull);
      expect(
        (await (target.state.database! as TogetherFoundationDatabase)
                .customSelect(
                  "SELECT title FROM synthetic_backup_records WHERE id = 'target-id'",
                )
                .getSingle())
            .read<String>('title'),
        targetSentinel,
      );
      final pickedArchive = await picker.open();
      expect(pickedArchive, orderedEquals(archive));
      final verifiedArchive = pickedArchive!;
      await expectLater(
        backupService.restoreBackup(
          archive,
          passphrase,
          replacementConfirmed: false,
        ),
        throwsA(isA<PortableBackupException>()),
      );
      expect(target.state.phase, DatabaseLifecyclePhase.ready);

      final invalidPassLease = await targetVault.retrieveExisting();
      await expectLater(
        opener.stagePortableRestore(
          archive,
          'incorrect synthetic passphrase',
          invalidPassLease,
          '${invalidPassLease.databasePath}.wrong-pass',
          '${invalidPassLease.databasePath}.wrong-pass-source',
        ),
        throwsA(anything),
      );
      invalidPassLease.close();
      final afterWrongPass =
          target.state.database! as TogetherFoundationDatabase;
      expect(
        (await afterWrongPass
                .customSelect(
                  "SELECT title FROM synthetic_backup_records WHERE id = 'target-id'",
                )
                .getSingle())
            .read<String>('title'),
        targetSentinel,
      );

      final corrupted = Uint8List.fromList(archive)
        ..[archive.length - 1] ^= 0xff;
      final corruptLease = await targetVault.retrieveExisting();
      await expectLater(
        opener.stagePortableRestore(
          corrupted,
          passphrase,
          corruptLease,
          '${corruptLease.databasePath}.corrupt',
          '${corruptLease.databasePath}.corrupt-source',
        ),
        throwsA(anything),
      );
      corruptLease.close();

      final unsupported = Uint8List.fromList(archive)..[9] = 2;
      final unsupportedLease = await targetVault.retrieveExisting();
      await expectLater(
        opener.stagePortableRestore(
          unsupported,
          passphrase,
          unsupportedLease,
          '${unsupportedLease.databasePath}.unsupported',
          '${unsupportedLease.databasePath}.unsupported-source',
        ),
        throwsA(anything),
      );
      unsupportedLease.close();

      final preview = await backupService.previewBackup(
        verifiedArchive,
        passphrase,
      );
      expect(preview.schemaVersion, 14);
      expect(preview.domains, contains('Saved Ideas and Message Treasury'));
      final afterPreview = target.state.database! as TogetherFoundationDatabase;
      expect(
        (await afterPreview
                .customSelect(
                  "SELECT title FROM synthetic_backup_records WHERE id = 'target-id'",
                )
                .getSingle())
            .read<String>('title'),
        targetSentinel,
      );

      await backupService.restoreBackup(
        verifiedArchive,
        passphrase,
        replacementConfirmed: true,
      );
      final restoredState = await target.openExisting();
      expect(restoredState.phase, DatabaseLifecyclePhase.ready);
      final restored = restoredState.database! as TogetherFoundationDatabase;
      expect(
        (await restored
                .customSelect(
                  "SELECT title FROM synthetic_backup_records WHERE id = 'source-id'",
                )
                .getSingle())
            .read<String>('title'),
        sourceSentinel,
      );
      expect(
        (await restored
                .customSelect(
                  "SELECT record_id FROM synthetic_backup_links WHERE id = 'link-id'",
                )
                .getSingle())
            .read<String>('record_id'),
        'source-id',
      );
      final restoredMessage = await restored
          .customSelect(
            "SELECT id, body FROM personal_messages WHERE id = '${message.id.value}'",
          )
          .getSingle();
      expect(restoredMessage.read<String>('body'), message.body);
      final restoredInspiration = await restored
          .customSelect(
            "SELECT plan_id, source_id FROM plan_inspiration_links "
            "WHERE id = '${inspiration.id.value}'",
          )
          .getSingle();
      expect(restoredInspiration.read<String>('plan_id'), plan.id.value);
      expect(restoredInspiration.read<String>('source_id'), message.id.value);
      final settings = await restored
          .customSelect(
            'SELECT tracking_enabled, estimates_enabled, privacy_concealed '
            'FROM cycle_tracking_settings WHERE singleton = 1',
          )
          .getSingle();
      expect(settings.read<bool>('tracking_enabled'), isFalse);
      expect(settings.read<bool>('estimates_enabled'), isFalse);
      expect(settings.read<bool>('privacy_concealed'), isTrue);

      await target.close();
      final relaunched = await target.openExisting();
      expect(relaunched.phase, DatabaseLifecyclePhase.ready);
      final durable = relaunched.database! as TogetherFoundationDatabase;
      expect(
        (await durable
                .customSelect(
                  "SELECT title FROM synthetic_backup_records WHERE id = 'source-id'",
                )
                .getSingle())
            .read<String>('title'),
        sourceSentinel,
      );
      archive.fillRange(0, archive.length, 0);
      verifiedArchive.fillRange(0, verifiedArchive.length, 0);
      corrupted.fillRange(0, corrupted.length, 0);
      unsupported.fillRange(0, unsupported.length, 0);
    } finally {
      await source.close();
      await target.close();
      await sourceVault.cleanupSynthetic();
      await targetVault.cleanupSynthetic();
    }
  });
}

bool _contains(Uint8List haystack, String value) {
  final needle = value.codeUnits;
  outer:
  for (var start = 0; start <= haystack.length - needle.length; start++) {
    for (var offset = 0; offset < needle.length; offset++) {
      if (haystack[start + offset] != needle[offset]) continue outer;
    }
    return true;
  }
  return false;
}

UuidV4 _id(int value) => UuidV4.parse(
  '00000000-0000-4000-8000-${value.toString().padLeft(12, '0')}',
);

UtcInstant _instant(int value) =>
    UtcInstant.fromMicrosecondsSinceEpoch(1_797_062_400_000_000 + value);
