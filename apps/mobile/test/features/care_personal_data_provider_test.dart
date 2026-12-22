import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/application_state.dart';
import 'package:together/app/demo_configuration.dart';
import 'package:together/domain/canonical_care_models.dart';
import 'package:together/domain/inventory_item.dart' as canonical;
import 'package:together/domain/repository_contracts.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/care/care_inventory.dart' as care;
import 'package:together/features/care/care_activity_library.dart';
import 'package:together/features/care/care_fixtures.dart';
import 'package:together/features/care/care_preferences_model.dart';
import 'package:together/features/care/care_personal_data_providers.dart';
import 'package:together/features/care/care_repository_adapters.dart';
import 'package:together/storage/database_providers.dart';
import 'package:together/storage/repository_providers.dart';

void main() {
  final now = DateTime.utc(2026, 12, 6, 10, 30);

  test(
    'closed gate keeps session preference and inventory ownership reactive',
    () async {
      final session = _session();
      final container = ProviderContainer(
        overrides: [
          databasePersistenceGateProvider.overrideWithValue(false),
          appClockProvider.overrideWithValue(() => now),
        ],
      );
      addTearDown(container.dispose);
      final preferences = <List<CarePreference>>[];
      final inventory = <List<care.InventoryItem>>[];
      final prefSub = container.listen(
        carePreferenceItemsProvider(session),
        (_, next) => next.whenData(preferences.add),
        fireImmediately: true,
      );
      final inventorySub = container.listen(
        careInventoryItemsProvider(session),
        (_, next) => next.whenData(inventory.add),
        fireImmediately: true,
      );
      addTearDown(prefSub.close);
      addTearDown(inventorySub.close);
      await Future<void>.delayed(Duration.zero);

      final pref = _carePreference(id: '00000000-0000-4000-8000-000000000001');
      final unknown = _careInventory(
        id: '00000000-0000-4000-8000-000000000002',
        quantity: null,
      );
      final commands = container.read(
        carePersonalDataCommandsProvider(session),
      );
      await commands.savePreference(pref, isNew: true);
      await commands.saveInventory(unknown, isNew: true);
      await Future<void>.delayed(Duration.zero);

      expect(session.preferences.single.id, pref.id);
      expect(session.inventory.single.id, unknown.id);
      expect(preferences.last.single.id, pref.id);
      expect(inventory.last.single.quantity, isNull);
      await commands.saveInventory(unknown.copyWith(quantity: 0), isNew: false);
      await Future<void>.delayed(Duration.zero);
      expect(inventory.last.single.quantity, 0);
    },
  );

  test('explicit About her preferences join matching Care contexts', () async {
    final aboutPreference = _carePreference(
      id: '00000000-0000-4000-8000-000000000021',
      contexts: {PreferenceContext.everyday},
      authoredBy: PreferenceAuthor.user,
    ).copyWith(canonicalCategoryCode: ActivityCategoryCode.aboutHerLikes);
    final personalDetail = _carePreference(
      id: '00000000-0000-4000-8000-000000000022',
      contexts: {PreferenceContext.everyday},
      authoredBy: PreferenceAuthor.user,
    ).copyWith(canonicalCategoryCode: ActivityCategoryCode.aboutHerDetails);
    final session = _session();
    final container = ProviderContainer(
      overrides: [databasePersistenceGateProvider.overrideWithValue(false)],
    );
    addTearDown(container.dispose);
    final emissions = <List<CarePreference>>[];
    final subscription = container.listen(
      carePreferenceItemsProvider(session),
      (_, next) => next.whenData(emissions.add),
      fireImmediately: true,
    );
    addTearDown(subscription.close);
    final commands = container.read(carePersonalDataCommandsProvider(session));
    await commands.savePreference(aboutPreference, isNew: true);
    await commands.savePreference(personalDetail, isNew: true);
    await Future<void>.delayed(Duration.zero);

    expect(emissions.last.map((item) => item.id), [aboutPreference.id]);
  });

  test(
    'repository boundary preserves contexts, provenance, null and zero',
    () async {
      final session = _session();
      final preferencesRepo = _MemoryPreferenceRepository();
      final inventoryRepo = _MemoryInventoryRepository();
      addTearDown(preferencesRepo.dispose);
      addTearDown(inventoryRepo.dispose);
      final container = ProviderContainer(
        overrides: [
          databasePersistenceGateProvider.overrideWithValue(true),
          demoSettingsProvider.overrideWithValue(const DemoSettings()),
          appClockProvider.overrideWithValue(() => now),
          partnerPreferenceRepositoryProvider.overrideWithValue(
            preferencesRepo,
          ),
          careInventoryRepositoryProvider.overrideWithValue(inventoryRepo),
        ],
      );
      addTearDown(container.dispose);

      final preference = _canonicalPreference();
      final aboutLike = PartnerPreference(
        id: UuidV4.parse('00000000-0000-4000-8000-000000000023'),
        title: 'Synthetic About her preference',
        type: PartnerPreferenceType.like,
        categoryCode: ActivityCategoryCode.aboutHerLikes,
        contextCodes: {ActivityContextCode.everydayCare},
        authoredBy: PreferenceAuthor.user,
        provenance: PreferenceProvenance.explicit,
        createdAt: UtcInstant.fromDateTime(now),
        modifiedAt: UtcInstant.fromDateTime(now),
      );
      final aboutDetail = PartnerPreference(
        id: UuidV4.parse('00000000-0000-4000-8000-000000000024'),
        title: 'Synthetic personal detail',
        type: PartnerPreferenceType.like,
        categoryCode: ActivityCategoryCode.aboutHerDetails,
        contextCodes: {ActivityContextCode.everydayCare},
        authoredBy: PreferenceAuthor.user,
        provenance: PreferenceProvenance.explicit,
        createdAt: UtcInstant.fromDateTime(now),
        modifiedAt: UtcInstant.fromDateTime(now),
      );
      final unknown = _canonicalInventory(quantity: null);
      final zero = _canonicalInventory(
        id: '00000000-0000-4000-8000-000000000004',
        quantity: 0,
      );
      await preferencesRepo.save(preference);
      await preferencesRepo.save(aboutLike);
      await preferencesRepo.save(aboutDetail);
      await inventoryRepo.save(unknown);
      await inventoryRepo.save(zero);
      final preferencesLoaded = Completer<List<CarePreference>>();
      final inventoryLoaded = Completer<List<care.InventoryItem>>();
      final preferencesSubscription = container.listen(
        carePreferenceItemsProvider(session),
        (_, next) => next.whenData((items) {
          if (!preferencesLoaded.isCompleted) preferencesLoaded.complete(items);
        }),
        fireImmediately: true,
      );
      final inventorySubscription = container.listen(
        careInventoryItemsProvider(session),
        (_, next) => next.whenData((items) {
          if (!inventoryLoaded.isCompleted) inventoryLoaded.complete(items);
        }),
        fireImmediately: true,
      );
      addTearDown(preferencesSubscription.close);
      addTearDown(inventorySubscription.close);
      final carePreferences = await preferencesLoaded.future;
      final carePreference = carePreferences.singleWhere(
        (value) => value.id == preference.id.value,
      );
      final items = await inventoryLoaded.future;
      expect(
        carePreferences.map((value) => value.id),
        contains(aboutLike.id.value),
      );
      expect(
        carePreferences.map((value) => value.id),
        isNot(contains(aboutDetail.id.value)),
      );
      expect(carePreference.contexts, {
        PreferenceContext.preparation,
        PreferenceContext.recordedPeriod,
      });
      expect(carePreference.authoredBy, PreferenceAuthor.partner);
      expect(carePreference.provenance, PreferenceProvenance.explicit);
      expect(carePreference.appliesTo(PreferenceContext.preparation), isTrue);
      expect(carePreference.appliesTo(PreferenceContext.everyday), isFalse);
      expect(carePreference.isExpired(now), isFalse);
      expect(items.map((item) => item.quantity), [null, 0]);

      final commands = container.read(
        carePersonalDataCommandsProvider(session),
      );
      final createdPreference = _carePreference(
        id: '00000000-0000-4000-8000-000000000010',
        contexts: {PreferenceContext.everyday},
        createdAt: now,
      );
      final createdInventory = _careInventory(
        id: '00000000-0000-4000-8000-000000000011',
        quantity: null,
      );
      await commands.savePreference(createdPreference, isNew: true);
      await commands.saveInventory(createdInventory, isNew: true);
      expect(
        await preferencesRepo.findById(UuidV4.parse(createdPreference.id)),
        isNotNull,
      );
      expect(
        await inventoryRepo.findById(UuidV4.parse(createdInventory.id)),
        isNotNull,
      );
      await commands.deletePreference(createdPreference.id);
      await commands.deleteInventory(createdInventory.id);
      expect(
        await preferencesRepo.findById(UuidV4.parse(createdPreference.id)),
        isNull,
      );
      expect(
        await inventoryRepo.findById(UuidV4.parse(createdInventory.id)),
        isNull,
      );

      final changed = _carePreference(
        id: preference.id.value,
        contexts: carePreference.contexts,
        authoredBy: carePreference.authoredBy,
        provenance: carePreference.provenance,
        createdAt: carePreference.createdAt,
      ).copyWith(title: 'Updated explicitly');
      await commands.savePreference(changed, isNew: false);
      expect(
        (await preferencesRepo.findById(preference.id))?.title,
        'Updated explicitly',
      );
      expect(
        (await preferencesRepo.findById(preference.id))?.contextCodes,
        preference.contextCodes,
      );
      expect((await inventoryRepo.findById(unknown.id))?.quantity, isNull);
      expect((await inventoryRepo.findById(zero.id))?.quantity, 0);
    },
  );

  test('expired preferences remain available as historical records', () async {
    final expired = PartnerPreference(
      id: UuidV4.parse('00000000-0000-4000-8000-000000000007'),
      title: 'Expired synthetic preference',
      type: PartnerPreferenceType.dislike,
      categoryCode: ActivityCategoryCode('preference.food'),
      contextCodes: {ActivityContextCode.everydayCare},
      authoredBy: PreferenceAuthor.unknown,
      provenance: PreferenceProvenance.unknownLegacy,
      createdAt: UtcInstant.fromDateTime(DateTime.utc(2026, 11, 1)),
      modifiedAt: UtcInstant.fromDateTime(DateTime.utc(2026, 11, 2)),
      expiresOn: LocalDate(2026, 11, 30),
    );
    final session = _session();
    final repository = _MemoryPreferenceRepository()
      ..values[expired.id] = expired;
    final inventoryRepository = _MemoryInventoryRepository();
    addTearDown(repository.dispose);
    addTearDown(inventoryRepository.dispose);
    final container = ProviderContainer(
      overrides: [
        databasePersistenceGateProvider.overrideWithValue(true),
        demoSettingsProvider.overrideWithValue(const DemoSettings()),
        appClockProvider.overrideWithValue(() => now),
        partnerPreferenceRepositoryProvider.overrideWithValue(repository),
        careInventoryRepositoryProvider.overrideWithValue(inventoryRepository),
      ],
    );
    addTearDown(container.dispose);
    final loaded = Completer<List<CarePreference>>();
    final subscription = container.listen(
      carePreferenceItemsProvider(session),
      (_, next) => next.whenData((items) {
        if (!loaded.isCompleted) loaded.complete(items);
      }),
      fireImmediately: true,
    );
    addTearDown(subscription.close);
    final items = await loaded.future;
    expect(items, hasLength(1));
    expect(items.single.isExpired(now), isTrue);
    expect(items.single.provenance, PreferenceProvenance.unknownLegacy);
    expect(repository.values, contains(expired.id));
  });

  test('explicit boundaries remain hard constraints through Care mapping', () {
    final boundary = PartnerPreference(
      id: UuidV4.parse('00000000-0000-4000-8000-000000000008'),
      title: 'Synthetic boundary',
      type: PartnerPreferenceType.boundary,
      categoryCode: ActivityCategoryCode('preference.boundaries'),
      contextCodes: {ActivityContextCode.periodPreparation},
      authoredBy: PreferenceAuthor.unknown,
      provenance: PreferenceProvenance.explicit,
      createdAt: UtcInstant.fromDateTime(DateTime.utc(2026, 12, 1)),
      modifiedAt: UtcInstant.fromDateTime(DateTime.utc(2026, 12, 2)),
      expiresOn: LocalDate(2026, 12, 6),
    );
    final presented = preferenceForCare(boundary);
    expect(presented.type, PreferenceType.boundary);
    expect(presented.appliesTo(PreferenceContext.preparation), isTrue);
    expect(
      preferenceToCanonical(presented).isHardBoundaryFor(
        context: ActivityContextCode.periodPreparation,
        date: LocalDate(2026, 12, 6),
      ),
      isTrue,
    );
    expect(
      preferenceToCanonical(presented).isHardBoundaryFor(
        context: ActivityContextCode.periodPreparation,
        date: LocalDate(2026, 12, 7),
      ),
      isFalse,
    );
  });

  test('legacy values without canonical identity or time fail explicitly', () {
    expect(
      () => preferenceToCanonical(_carePreference(id: 'legacy-preference-id')),
      throwsA(
        isA<RepositoryFailure>().having(
          (failure) => failure.code,
          'code',
          RepositoryFailureCode.unsupportedOperation,
        ),
      ),
    );
    expect(
      () => inventoryToCanonical(
        care.InventoryItem(
          id: '00000000-0000-4000-8000-000000000009',
          name: 'Synthetic legacy item',
          category: care.InventoryCategory.other,
          quantity: null,
          minimum: 1,
          unit: 'items',
        ),
        modifiedAt: UtcInstant.fromDateTime(now),
      ),
      throwsA(
        isA<RepositoryFailure>().having(
          (failure) => failure.code,
          'code',
          RepositoryFailureCode.unsupportedOperation,
        ),
      ),
    );
  });

  test('demo fixture values never write through enabled test gate', () async {
    final session = _session(
      fixture: const CareFixture(
        scenario: CareScenario.everyday,
        restockCount: 1,
      ),
      inventory: [_careInventory(id: 'example-fixture', quantity: null)],
      preferences: [_carePreference(id: 'example-preference')],
    );
    final preferencesRepo = _MemoryPreferenceRepository();
    final inventoryRepo = _MemoryInventoryRepository();
    addTearDown(preferencesRepo.dispose);
    addTearDown(inventoryRepo.dispose);
    final container = ProviderContainer(
      overrides: [
        databasePersistenceGateProvider.overrideWithValue(true),
        demoSettingsProvider.overrideWithValue(const DemoSettings()),
        appClockProvider.overrideWithValue(() => now),
        partnerPreferenceRepositoryProvider.overrideWithValue(preferencesRepo),
        careInventoryRepositoryProvider.overrideWithValue(inventoryRepo),
      ],
    );
    addTearDown(container.dispose);
    final commands = container.read(carePersonalDataCommandsProvider(session));
    await commands.savePreference(
      _carePreference(id: 'example-new'),
      isNew: true,
    );
    await commands.saveInventory(
      _careInventory(id: '00000000-0000-4000-8000-000000000005', quantity: 1),
      isNew: true,
    );
    expect(preferencesRepo.values, isEmpty);
    expect(inventoryRepo.values, isEmpty);
    expect(session.preferences, hasLength(2));
    expect(session.inventory, hasLength(2));
  });
}

CareApplicationSession _session({
  CareFixture fixture = const CareFixture(scenario: CareScenario.disabled),
  List<care.InventoryItem>? inventory,
  List<CarePreference>? preferences,
}) => CareApplicationSession(
  fixture: fixture,
  demoSettings: const DemoSettings(),
  cycle: CycleSession(),
  activities: CareActivitySession(),
  inventory: inventory ?? [],
  preferences: preferences ?? [],
  completedSuggestionIds: {},
);

CarePreference _carePreference({
  required String id,
  Set<PreferenceContext> contexts = const {PreferenceContext.anyTime},
  PreferenceAuthor authoredBy = PreferenceAuthor.unknown,
  PreferenceProvenance provenance = PreferenceProvenance.explicit,
  DateTime? createdAt,
}) => CarePreference(
  id: id,
  title: 'Tea preference',
  category: PreferenceCategory.food,
  type: PreferenceType.like,
  context: contexts.first,
  contexts: contexts,
  duration: PreferenceDuration.temporary,
  expiresOn: DateTime(2026, 12, 20),
  createdAt: createdAt ?? DateTime.utc(2026, 12, 1),
  updatedAt: DateTime.utc(2026, 12, 2),
  notes: 'Only synthetic notes',
  authoredBy: authoredBy,
  provenance: provenance,
);

care.InventoryItem _careInventory({
  required String id,
  required int? quantity,
}) => care.InventoryItem(
  id: id,
  name: 'Synthetic item',
  category: care.InventoryCategory.other,
  quantity: quantity,
  minimum: 1,
  unit: 'packs',
  createdAt: DateTime.utc(2026, 12, 1),
  modifiedAt: DateTime.utc(2026, 12, 2),
);

PartnerPreference _canonicalPreference() => PartnerPreference(
  id: UuidV4.parse('00000000-0000-4000-8000-000000000003'),
  title: 'Tea preference',
  type: PartnerPreferenceType.like,
  categoryCode: ActivityCategoryCode('preference.food'),
  contextCodes: {
    ActivityContextCode.periodPreparation,
    ActivityContextCode.duringRecordedPeriod,
  },
  authoredBy: PreferenceAuthor.partner,
  provenance: PreferenceProvenance.explicit,
  createdAt: UtcInstant.fromDateTime(DateTime.utc(2026, 12, 1)),
  modifiedAt: UtcInstant.fromDateTime(DateTime.utc(2026, 12, 2)),
  expiresOn: LocalDate(2026, 12, 20),
  notes: 'Synthetic note',
);

canonical.InventoryItem _canonicalInventory({
  String id = '00000000-0000-4000-8000-000000000006',
  required int? quantity,
}) => canonical.InventoryItem(
  id: UuidV4.parse(id),
  name: 'Synthetic item',
  categoryCode: ActivityCategoryCode('care.inventory.other'),
  quantity: quantity,
  minimumQuantity: 1,
  unitCode: 'packs',
  createdAt: UtcInstant.fromDateTime(DateTime.utc(2026, 12, 1)),
  modifiedAt: UtcInstant.fromDateTime(DateTime.utc(2026, 12, 2)),
);

final class _MemoryPreferenceRepository implements PartnerPreferenceRepository {
  final Map<UuidV4, PartnerPreference> values = {};
  final _changes = StreamController<void>.broadcast(sync: true);
  @override
  Future<PartnerPreference?> findById(UuidV4 id) async => values[id];
  @override
  Stream<List<PartnerPreference>> watch(PartnerPreferenceQuery query) async* {
    List<PartnerPreference> select() => values.values
        .where((value) {
          if (query.categoryCode != null &&
              value.categoryCode != query.categoryCode) {
            return false;
          }
          if (query.type != null && value.type != query.type) return false;
          if (query.effectiveOn != null &&
              !value.isEffectiveOn(query.effectiveOn!)) {
            return false;
          }
          return true;
        })
        .toList(growable: false);
    yield select();
    await for (final _ in _changes.stream) {
      yield select();
    }
  }

  @override
  Future<void> save(PartnerPreference preference) async {
    values[preference.id] = preference;
    _changes.add(null);
  }

  @override
  Future<void> delete(UuidV4 id) async {
    values.remove(id);
    _changes.add(null);
  }

  Future<void> dispose() => _changes.close();
}

final class _MemoryInventoryRepository implements CareInventoryRepository {
  final Map<UuidV4, canonical.InventoryItem> values = {};
  final _changes = StreamController<void>.broadcast(sync: true);
  @override
  Future<canonical.InventoryItem?> findById(UuidV4 id) async => values[id];
  @override
  Stream<List<canonical.InventoryItem>> watchAll() async* {
    yield values.values.toList(growable: false);
    await for (final _ in _changes.stream) {
      yield values.values.toList(growable: false);
    }
  }

  @override
  Future<void> save(canonical.InventoryItem item) async {
    values[item.id] = item;
    _changes.add(null);
  }

  @override
  Future<void> delete(UuidV4 id) async {
    values.remove(id);
    _changes.add(null);
  }

  Future<void> dispose() => _changes.close();
}
