import 'dart:async';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:integration_test/integration_test.dart';
import 'package:together/domain/activity_definition.dart';
import 'package:together/domain/activity_snapshot.dart';
import 'package:together/domain/canonical_care_models.dart';
import 'package:together/domain/inventory_item.dart';
import 'package:together/domain/recorded_actions.dart';
import 'package:together/domain/repository_contracts.dart';
import 'package:together/domain/saved_idea.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/storage/care_idea_repositories.dart';
import 'package:together/storage/activity_action_repositories.dart';
import 'package:together/storage/database_key_vault.dart';
import 'package:together/storage/database_lifecycle.dart';
import 'package:together/storage/database_providers.dart';
import 'package:together/storage/repository_access.dart';
import 'package:together/storage/repository_providers.dart';
import 'package:together/storage/sqlcipher_database_opener.dart';
import 'package:together/storage/together_foundation_database.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late MethodChannelDatabaseKeyVault vault;
  late DatabaseLifecycleCoordinator coordinator;
  late TogetherFoundationDatabase database;
  late RepositoryAccessGuard guard;
  late DriftPartnerPreferenceRepository preferences;
  late DriftCycleDataRepository cycles;
  late DriftCareInventoryRepository inventory;
  late DriftSavedIdeaRepository ideas;

  setUp(() async {
    final namespace =
        'c3-test-care-ideas-${Random.secure().nextInt(0x7fffffff).toRadixString(16)}';
    vault = MethodChannelDatabaseKeyVault.synthetic(namespace: namespace);
    coordinator = DatabaseLifecycleCoordinator(
      persistenceEnabled: true,
      keyVault: vault,
      opener: SqlCipherDatabaseOpener(),
    );
    final state = await coordinator.initializeFresh(
      authorization: FreshDatabaseAuthorization.explicitUserApproval,
    );
    expect(state.phase, DatabaseLifecyclePhase.ready);
    database = state.database! as TogetherFoundationDatabase;
    guard = RepositoryAccessGuard(
      persistenceEnabled: () => true,
      lifecyclePhase: () => DatabaseLifecyclePhase.ready,
    );
    preferences = DriftPartnerPreferenceRepository(database, guard);
    cycles = DriftCycleDataRepository(database, guard);
    inventory = DriftCareInventoryRepository(database, guard);
    ideas = DriftSavedIdeaRepository(database, guard);
  });

  tearDown(() async {
    await coordinator.close();
    await vault.cleanupSynthetic();
  });

  test(
    'partner preferences persist with contexts and inclusive expiry',
    () async {
      final preference = PartnerPreference(
        id: _id(1),
        title: 'Synthetic preference',
        type: PartnerPreferenceType.like,
        categoryCode: ActivityCategoryCode.careQualityTime,
        contextCodes: [ActivityContextCode.everydayCare],
        authoredBy: PreferenceAuthor.user,
        provenance: PreferenceProvenance.explicit,
        createdAt: _instant(1),
        modifiedAt: _instant(1),
        expiresOn: LocalDate(2026, 12, 6),
      );
      await preferences.save(preference);

      final found = await preferences.findById(preference.id);
      expect(found?.id, preference.id);
      expect(found?.title, preference.title);
      expect(found?.contextCodes, preference.contextCodes);
      final active = await preferences
          .watch(PartnerPreferenceQuery(effectiveOn: LocalDate(2026, 12, 6)))
          .first;
      expect(active.map((item) => item.id), [preference.id]);
      expect(active.single.expiresOn, preference.expiresOn);

      final iterator = StreamIterator(
        preferences.watch(const PartnerPreferenceQuery()),
      );
      expect(await iterator.moveNext(), isTrue);
      final additional = PartnerPreference(
        id: _id(4),
        title: 'Observed synthetic preference',
        type: PartnerPreferenceType.dislike,
        categoryCode: ActivityCategoryCode.careComfort,
        contextCodes: [ActivityContextCode.anyTime],
        authoredBy: PreferenceAuthor.unknown,
        provenance: PreferenceProvenance.unknownLegacy,
        createdAt: _instant(4),
        modifiedAt: _instant(4),
      );
      await preferences.save(additional);
      expect(await iterator.moveNext(), isTrue);
      expect(iterator.current.map((item) => item.id), contains(additional.id));
      await iterator.cancel();
      expect(
        await preferences
            .watch(
              PartnerPreferenceQuery(
                categoryCode: ActivityCategoryCode.careQualityTime,
                effectiveOn: LocalDate(2026, 12, 7),
              ),
            )
            .first,
        isEmpty,
      );

      final update = PartnerPreference(
        id: preference.id,
        title: 'Updated synthetic preference',
        type: PartnerPreferenceType.like,
        categoryCode: ActivityCategoryCode.careQualityTime,
        contextCodes: [
          ActivityContextCode.everydayCare,
          ActivityContextCode.periodPreparation,
        ],
        authoredBy: PreferenceAuthor.user,
        provenance: PreferenceProvenance.explicit,
        createdAt: _instant(2),
        modifiedAt: _instant(3),
      );
      await preferences.save(update);
      final stored = await preferences.findById(preference.id);
      expect(stored?.createdAt, preference.createdAt);
      expect(stored?.title, update.title);
      expect(stored?.contextCodes, update.contextCodes);

      await database.customStatement('''
        CREATE TRIGGER reject_synthetic_preference_context
        BEFORE INSERT ON partner_preference_contexts
        WHEN NEW.context_code = 'care.period_preparation'
        BEGIN SELECT RAISE(ABORT, 'synthetic context rejection'); END
      ''');
      await expectLater(
        preferences.save(
          PartnerPreference(
            id: preference.id,
            title: 'Must roll back',
            type: PartnerPreferenceType.dislike,
            categoryCode: preference.categoryCode,
            contextCodes: [ActivityContextCode.periodPreparation],
            authoredBy: preference.authoredBy,
            provenance: preference.provenance,
            createdAt: preference.createdAt,
            modifiedAt: _instant(4),
          ),
        ),
        _failure(RepositoryFailureCode.constraintViolation),
      );
      expect((await preferences.findById(preference.id))?.title, update.title);
    },
  );

  test(
    'new repository providers remain behind the closed persistence gate',
    () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      expect(
        () => container.read(partnerPreferenceRepositoryProvider),
        throwsA(
          isA<Exception>().having(
            (failure) => failure.toString(),
            'safe failure',
            contains('RepositoryFailure(persistenceDisabled)'),
          ),
        ),
      );
      expect(
        () => container.read(cycleDataRepositoryProvider),
        _providerGateFailure,
      );
      expect(
        () => container.read(careInventoryRepositoryProvider),
        _providerGateFailure,
      );
      expect(
        () => container.read(savedIdeaRepositoryProvider),
        _providerGateFailure,
      );
    },
  );

  test('Riverpod repository providers use the ready gated database', () async {
    await coordinator.close();
    final providerVault = MethodChannelDatabaseKeyVault.synthetic(
      namespace:
          'c3-test-repository-provider-${Random.secure().nextInt(0x7fffffff)}',
    );
    final container = ProviderContainer.test(
      overrides: [
        databasePersistenceGateProvider.overrideWithValue(true),
        databaseKeyVaultProvider.overrideWithValue(providerVault),
      ],
    );
    addTearDown(() async {
      await container.read(databaseLifecycleProvider.notifier).closeDatabase();
      container.dispose();
      await providerVault.cleanupSynthetic();
    });
    final lifecycle = container.read(databaseLifecycleProvider.notifier);
    final state = await lifecycle.initializeFresh(
      authorization: FreshDatabaseAuthorization.explicitUserApproval,
    );
    expect(state.phase, DatabaseLifecyclePhase.ready);
    expect(
      container.read(partnerPreferenceRepositoryProvider),
      isA<DriftPartnerPreferenceRepository>(),
    );
    expect(
      container.read(cycleDataRepositoryProvider),
      isA<DriftCycleDataRepository>(),
    );
    expect(
      container.read(careInventoryRepositoryProvider),
      isA<DriftCareInventoryRepository>(),
    );
    expect(
      container.read(savedIdeaRepositoryProvider),
      isA<DriftSavedIdeaRepository>(),
    );
  });

  test('inventory preserves unknown quantity separately from zero', () async {
    final unknown = _inventory(2, quantity: null);
    final zero = _inventory(3, quantity: 0);
    await inventory.save(unknown);
    await inventory.save(zero);

    expect((await inventory.findById(unknown.id))?.quantity, isNull);
    expect(
      (await inventory.findById(unknown.id))?.stockStatus,
      InventoryStockStatus.unknown,
    );
    expect((await inventory.findById(zero.id))?.quantity, 0);
    expect(
      (await inventory.findById(zero.id))?.stockStatus,
      InventoryStockStatus.out,
    );

    await inventory.save(
      unknown.copyWith(quantity: 1, modifiedAt: _instant(4)),
    );
    expect(
      (await inventory.findById(unknown.id))?.unitCode,
      'custom.synthetic',
    );
    expect(
      (await inventory.findById(unknown.id))?.createdAt,
      unknown.createdAt,
    );
  });

  test('cycle capture requires current verified consent and withdrawal blocks processing', () async {
    final cycleChanges = StreamIterator(cycles.watch());
    addTearDown(cycleChanges.cancel);
    expect(await cycleChanges.moveNext(), isTrue);
    final grant = _grant(10, sequence: 0);
    await expectLater(
      cycles.saveRecord(_cycle(11, consent: grant.id)),
      _failure(RepositoryFailureCode.consentRequired),
    );
    await cycles.appendConsentGrant(grant);
    expect(await cycleChanges.moveNext(), isTrue);
    expect(cycleChanges.current.consentHistory.ordered.single.id, grant.id);
    await cycles.saveTrackingSettings(
      CycleTrackingSettings(trackingEnabled: true),
    );
    final record = _cycle(11, consent: grant.id);
    await cycles.saveRecord(record);
    expect(
      (await cycles.load()).recordsEligibleForProcessing.map((item) => item.id),
      [record.id],
    );
    await cycles.saveRecord(
      CycleRecord(
        id: record.id,
        startDate: record.startDate,
        endDate: LocalDate(2026, 12, 2),
        consentEventId: _id(999),
        createdAt: _instant(12),
        modifiedAt: _instant(13),
      ),
    );
    final updatedRecord = (await cycles.load()).records.single;
    expect(updatedRecord.createdAt, record.createdAt);
    expect(updatedRecord.consentEventId, grant.id);
    expect(updatedRecord.endDate, LocalDate(2026, 12, 2));

    final withdrawal = CycleConsentEvent(
      id: _id(12),
      action: CycleConsentAction.withdrawn,
      occurredAt: _instant(12),
      sequence: 1,
    );
    await database.customStatement('''
      CREATE TRIGGER reject_cycle_disable
      BEFORE UPDATE ON cycle_tracking_settings
      WHEN NEW.tracking_enabled = 0
      BEGIN SELECT RAISE(ABORT, 'synthetic settings rejection'); END
    ''');
    await expectLater(
      cycles.withdrawConsent(withdrawal),
      _failure(RepositoryFailureCode.constraintViolation),
    );
    expect((await cycles.load()).consentHistory.ordered, hasLength(1));
    expect((await cycles.load()).settings.trackingEnabled, isTrue);
    await database.customStatement('DROP TRIGGER reject_cycle_disable');
    await cycles.withdrawConsent(withdrawal);
    final withdrawn = await cycles.load();
    expect(withdrawn.settings.trackingEnabled, isFalse);
    expect(withdrawn.records.map((item) => item.id), [record.id]);
    expect(withdrawn.recordsEligibleForProcessing, isEmpty);

    await cycles.appendConsentGrant(_grant(13, sequence: 2));
    expect((await cycles.load()).settings.trackingEnabled, isFalse);
    await cycles.saveTrackingSettings(
      CycleTrackingSettings(trackingEnabled: true),
    );
    expect((await cycles.load()).settings.trackingEnabled, isTrue);
  });

  test(
    'unknown legacy consent provenance never authorizes Cycle capture',
    () async {
      await cycles.appendConsentGrant(
        CycleConsentEvent(
          id: _id(19),
          action: CycleConsentAction.granted,
          occurredAt: _instant(19),
          sequence: 0,
          consentVersion: 'legacy-v0',
          provenance: ConsentProvenance.unknownLegacy,
        ),
      );
      await expectLater(
        cycles.saveTrackingSettings(
          CycleTrackingSettings(trackingEnabled: true),
        ),
        _failure(RepositoryFailureCode.consentRequired),
      );
      final state = await cycles.load();
      expect(state.settings.trackingEnabled, isFalse);
      expect(state.consentHistory.isAuthorized, isFalse);
    },
  );

  test(
    'consent sequence and overlapping cycle constraints are enforced',
    () async {
      await expectLater(
        cycles.appendConsentGrant(_grant(20, sequence: 1)),
        _failure(RepositoryFailureCode.conflict),
      );
      final grant = _grant(20, sequence: 0);
      await cycles.appendConsentGrant(grant);
      await cycles.saveTrackingSettings(
        CycleTrackingSettings(trackingEnabled: true),
      );
      await cycles.saveRecord(_cycle(21, consent: grant.id, start: 5, end: 9));
      await expectLater(
        cycles.saveRecord(_cycle(22, consent: grant.id, start: 9, end: 12)),
        _failure(RepositoryFailureCode.constraintViolation),
      );
    },
  );

  test(
    'history deletion keeps consent while full Cycle deletion clears it',
    () async {
      final retainedInventory = _inventory(32, quantity: 1);
      await inventory.save(retainedInventory);
      final grant = _grant(30, sequence: 0);
      await cycles.appendConsentGrant(grant);
      await cycles.saveTrackingSettings(
        CycleTrackingSettings(trackingEnabled: true),
      );
      await cycles.saveRecord(_cycle(31, consent: grant.id));
      await cycles.deleteCycleHistory();
      final historyDeleted = await cycles.load();
      expect(historyDeleted.records, isEmpty);
      expect(historyDeleted.consentHistory.ordered.map((event) => event.id), [
        grant.id,
      ]);
      expect(historyDeleted.settings.trackingEnabled, isTrue);

      await cycles.deleteAllCycleData();
      final allDeleted = await cycles.load();
      expect(allDeleted.records, isEmpty);
      expect(allDeleted.consentHistory.ordered, isEmpty);
      expect(allDeleted.settings.trackingEnabled, isFalse);
      expect(
        (await inventory.findById(retainedInventory.id))?.quantity,
        retainedInventory.quantity,
      );
      expect(
        await database.customSelect('PRAGMA foreign_key_check').get(),
        isEmpty,
      );
    },
  );

  test('saved ideas retain type, timestamps and nullable category', () async {
    final idea = SavedIdea(
      id: _id(40),
      title: 'Synthetic saved idea',
      type: SavedIdeaType.message,
      description: 'Synthetic details',
      createdAt: _instant(40),
      modifiedAt: _instant(40),
    );
    await ideas.save(idea);
    expect((await ideas.findById(idea.id))?.type, idea.type);
    expect((await ideas.findById(idea.id))?.title, idea.title);
    expect((await ideas.watchAll().first).map((stored) => stored.id), [
      idea.id,
    ]);
    await ideas.delete(idea.id);
    expect(await ideas.findById(idea.id), isNull);
  });

  test(
    'encrypted preferences, inventory and ideas survive database reopen',
    () async {
      final preference = PartnerPreference(
        id: _id(41),
        title: 'Synthetic reopen preference',
        type: PartnerPreferenceType.boundary,
        categoryCode: ActivityCategoryCode.careComfort,
        contextCodes: [ActivityContextCode.anyTime],
        authoredBy: PreferenceAuthor.unknown,
        provenance: PreferenceProvenance.unknownLegacy,
        createdAt: _instant(41),
        modifiedAt: _instant(41),
      );
      final item = _inventory(42, quantity: null);
      final idea = SavedIdea(
        id: _id(43),
        title: 'Synthetic reopen idea',
        type: SavedIdeaType.gift,
        createdAt: _instant(43),
        modifiedAt: _instant(43),
      );
      final grant = _grant(44, sequence: 0);
      final record = _cycle(45, consent: grant.id);
      await preferences.save(preference);
      await inventory.save(item);
      await ideas.save(idea);
      await cycles.appendConsentGrant(grant);
      await cycles.saveTrackingSettings(
        CycleTrackingSettings(trackingEnabled: true),
      );
      await cycles.saveRecord(record);
      await coordinator.close();
      coordinator = DatabaseLifecycleCoordinator(
        persistenceEnabled: true,
        keyVault: vault,
        opener: SqlCipherDatabaseOpener(),
      );
      final opened = await coordinator.openExisting();
      expect(opened.phase, DatabaseLifecyclePhase.ready);
      database = opened.database! as TogetherFoundationDatabase;
      guard = RepositoryAccessGuard(
        persistenceEnabled: () => true,
        lifecyclePhase: () => DatabaseLifecyclePhase.ready,
      );
      preferences = DriftPartnerPreferenceRepository(database, guard);
      cycles = DriftCycleDataRepository(database, guard);
      inventory = DriftCareInventoryRepository(database, guard);
      ideas = DriftSavedIdeaRepository(database, guard);
      expect(
        (await preferences.findById(preference.id))?.provenance,
        preference.provenance,
      );
      expect(
        (await preferences.findById(preference.id))?.contextCodes,
        preference.contextCodes,
      );
      expect((await inventory.findById(item.id))?.quantity, isNull);
      expect((await inventory.findById(item.id))?.unitCode, item.unitCode);
      expect((await ideas.findById(idea.id))?.type, idea.type);
      expect((await ideas.findById(idea.id))?.title, idea.title);
      final cycleState = await cycles.load();
      expect(cycleState.records.map((item) => item.id), [record.id]);
      expect(cycleState.consentHistory.ordered.map((item) => item.id), [
        grant.id,
      ]);
      expect(cycleState.settings.trackingEnabled, isTrue);
    },
  );

  test('v2 database upgrade preserves activity and action history', () async {
    final definition = ActivityDefinition(
      id: _id(50),
      name: 'Synthetic retained activity',
      categoryCode: ActivityCategoryCode.activityCare,
      contextCodes: [ActivityContextCode.everydayCare],
      createdAt: _instant(50),
      modifiedAt: _instant(50),
    );
    final activityRepository = DriftActivityRepository(database, guard);
    final actionRepository = DriftRecordedActionRepository(database, guard);
    final action = RecordedAction(
      id: _id(51),
      occurredAt: _instant(51),
      originalLocalDate: LocalDate(2026, 12, 6),
      timeZoneId: TimeZoneId.parse('Asia/Tehran'),
      snapshot: ActivitySnapshot.fromDefinition(definition),
      categoryCode: definition.categoryCode,
      origin: RecordedActionOrigin.selfInitiated,
      activityDefinitionId: definition.id,
    );
    await activityRepository.save(definition);
    await actionRepository.append(action);

    await database.customStatement('PRAGMA foreign_keys = OFF');
    try {
      final triggers = await database
          .customSelect("SELECT name FROM sqlite_schema WHERE type = 'trigger'")
          .get();
      for (final row in triggers) {
        final name = row.read<String>('name');
        if (name.startsWith('activity_') ||
            name == 'recorded_action_immutable_update_guard') {
          continue;
        }
        await database.customStatement('DROP TRIGGER "$name"');
      }
      final tables = await database
          .customSelect(
            "SELECT name FROM sqlite_schema WHERE type = 'table' "
            "AND name NOT LIKE 'sqlite_%' AND name NOT IN ("
            "'storage_metadata', 'activity_definitions', 'activity_contexts', "
            "'recorded_actions', 'activity_snapshots')",
          )
          .get();
      for (final row in tables) {
        await database.customStatement(
          'DROP TABLE "${row.read<String>('name')}"',
        );
      }
    } finally {
      await database.customStatement('PRAGMA foreign_keys = ON');
    }
    await database.customStatement(
      'DROP INDEX idx_activity_definitions_care_category',
    );
    await database.customStatement(
      'ALTER TABLE activity_definitions DROP COLUMN care_category_code',
    );
    await database.customStatement('PRAGMA user_version = 2');
    await coordinator.close();
    coordinator = DatabaseLifecycleCoordinator(
      persistenceEnabled: true,
      keyVault: vault,
      opener: SqlCipherDatabaseOpener(),
    );
    final reopened = await coordinator.openExisting();
    expect(reopened.phase, DatabaseLifecyclePhase.ready);
    database = reopened.database! as TogetherFoundationDatabase;
    guard = RepositoryAccessGuard(
      persistenceEnabled: () => true,
      lifecyclePhase: () => DatabaseLifecyclePhase.ready,
    );
    preferences = DriftPartnerPreferenceRepository(database, guard);
    cycles = DriftCycleDataRepository(database, guard);
    inventory = DriftCareInventoryRepository(database, guard);
    ideas = DriftSavedIdeaRepository(database, guard);
    expect(
      (await database.customSelect('PRAGMA user_version').getSingle())
          .read<int>('user_version'),
      foundationSchemaVersion,
    );
    final indexes = await database
        .customSelect(
          "SELECT name FROM sqlite_schema WHERE type = 'index' AND name NOT LIKE 'sqlite_%'",
        )
        .get();
    expect(
      indexes.map((row) => row.read<String>('name')),
      containsAll([
        'idx_partner_preferences_category_type',
        'idx_partner_preferences_expiry',
        'idx_partner_preference_contexts_context',
        'idx_cycle_consent_events_occurred',
        'idx_cycle_records_start_date',
        'idx_care_inventory_category',
        'idx_care_inventory_expiry',
        'idx_saved_ideas_type',
        'idx_saved_ideas_category',
      ]),
    );
    expect(
      await DriftActivityRepository(database, guard).findById(definition.id),
      isNotNull,
    );
    expect(
      await DriftRecordedActionRepository(
        database,
        guard,
      ).findEffectiveForAnyVersionId(action.id),
      isNotNull,
    );
    expect(
      await preferences.watch(const PartnerPreferenceQuery()).first,
      isEmpty,
    );
  });
}

UuidV4 _id(int value) => UuidV4.parse(
  '00000000-0000-4000-8000-${value.toString().padLeft(12, '0')}',
);

UtcInstant _instant(int seconds) => UtcInstant.fromMicrosecondsSinceEpoch(
  seconds * Duration.microsecondsPerSecond,
);

InventoryItem _inventory(int id, {required int? quantity}) => InventoryItem(
  id: _id(id),
  name: 'Synthetic supply $id',
  categoryCode: ActivityCategoryCode.careQualityTime,
  quantity: quantity,
  minimumQuantity: 1,
  unitCode: 'custom.synthetic',
  createdAt: _instant(id),
  modifiedAt: _instant(id),
);

CycleConsentEvent _grant(int id, {required int sequence}) => CycleConsentEvent(
  id: _id(id),
  action: CycleConsentAction.granted,
  occurredAt: _instant(id),
  sequence: sequence,
  consentVersion: 'synthetic-v1',
  provenance: ConsentProvenance.explicitAgreement,
);

CycleRecord _cycle(
  int id, {
  required UuidV4 consent,
  int start = 1,
  int? end,
}) => CycleRecord(
  id: _id(id),
  startDate: LocalDate(2026, 12, start),
  endDate: end == null ? null : LocalDate(2026, 12, end),
  consentEventId: consent,
  createdAt: _instant(id),
  modifiedAt: _instant(id),
);

Matcher _failure(RepositoryFailureCode code) => throwsA(
  isA<RepositoryFailure>().having((failure) => failure.code, 'code', code),
);

final Matcher _providerGateFailure = throwsA(
  isA<Exception>().having(
    (failure) => failure.toString(),
    'safe failure',
    contains('RepositoryFailure(persistenceDisabled)'),
  ),
);
