import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/application_state.dart';
import 'package:together/app/demo_configuration.dart';
import 'package:together/domain/canonical_care_models.dart';
import 'package:together/domain/repository_contracts.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/care/care_fixtures.dart' as legacy;
import 'package:together/features/care/cycle_data_providers.dart';
import 'package:together/storage/database_providers.dart';
import 'package:together/storage/repository_providers.dart';

void main() {
  final now = DateTime.utc(2026, 12, 6, 10, 30);

  test('closed persistence gate keeps Cycle commands in the session', () async {
    final session = _session();
    final repository = _MemoryCycleRepository();
    final container = ProviderContainer(
      overrides: [
        databasePersistenceGateProvider.overrideWithValue(false),
        demoSettingsProvider.overrideWithValue(const DemoSettings()),
        appClockProvider.overrideWithValue(() => now),
        cycleDataRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);

    await container
        .read(cycleDataCommandsProvider(session))
        .grantConsent(confirmed: true);

    expect(session.cycle.consent, isTrue);
    expect(session.cycle.enabled, isTrue);
    expect(repository.state.consentHistory.ordered, isEmpty);
  });

  test('unconfirmed consent cannot create a grant', () async {
    final session = _session();
    final repository = _MemoryCycleRepository();
    final container = ProviderContainer(
      overrides: [
        databasePersistenceGateProvider.overrideWithValue(true),
        demoSettingsProvider.overrideWithValue(const DemoSettings()),
        appClockProvider.overrideWithValue(() => now),
        cycleDataRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);

    await expectLater(
      container
          .read(cycleDataCommandsProvider(session))
          .grantConsent(confirmed: false),
      throwsA(isA<RepositoryFailure>()),
    );

    expect(repository.state.consentHistory.ordered, isEmpty);
    expect(session.cycle.consent, isFalse);
  });

  test(
    'explicit Cycle demo remains in memory even if the gate is open',
    () async {
      final session = _session();
      final repository = _MemoryCycleRepository();
      final container = ProviderContainer(
        overrides: [
          databasePersistenceGateProvider.overrideWithValue(true),
          demoSettingsProvider.overrideWithValue(
            const DemoSettings(care: true),
          ),
          appClockProvider.overrideWithValue(() => now),
          cycleDataRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);

      await container
          .read(cycleDataCommandsProvider(session))
          .grantConsent(confirmed: true);

      expect(session.cycle.consent, isTrue);
      expect(repository.state.consentHistory.ordered, isEmpty);
    },
  );

  test(
    'closed-gate complete deletion clears only Cycle session data',
    () async {
      final session = _session();
      session.cycle
        ..enableWithConsent(true)
        ..hidden = true
        ..estimatesEnabled = false
        ..preparationDays = 7
        ..typicalCycleLength = 31
        ..typicalPeriodDuration = 6
        ..records.add(_presentationRecord());
      final repository = _MemoryCycleRepository();
      final container = ProviderContainer(
        overrides: [
          databasePersistenceGateProvider.overrideWithValue(false),
          demoSettingsProvider.overrideWithValue(const DemoSettings()),
          appClockProvider.overrideWithValue(() => now),
          cycleDataRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);

      await container
          .read(cycleDataCommandsProvider(session))
          .deleteAllCycleData();

      expect(session.cycle.records, isEmpty);
      expect(session.cycle.consent, isFalse);
      expect(session.cycle.enabled, isFalse);
      expect(session.cycle.hidden, isFalse);
      expect(session.cycle.estimatesEnabled, isTrue);
      expect(session.cycle.preparationDays, 3);
      expect(session.cycle.typicalCycleLength, isNull);
      expect(session.cycle.typicalPeriodDuration, isNull);
      expect(repository.state.records, isEmpty);
      expect(repository.state.consentHistory.ordered, isEmpty);
    },
  );

  test('repository consent is explicit, withdrawal is append-only, and capture is gated', () async {
    final session = _session();
    final repository = _MemoryCycleRepository();
    final container = ProviderContainer(
      overrides: [
        databasePersistenceGateProvider.overrideWithValue(true),
        demoSettingsProvider.overrideWithValue(const DemoSettings()),
        appClockProvider.overrideWithValue(() => now),
        cycleDataRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
    final commands = container.read(cycleDataCommandsProvider(session));

    await expectLater(
      commands.saveRecord(_presentationRecord()),
      throwsA(
        isA<RepositoryFailure>().having(
          (failure) => failure.code,
          'code',
          RepositoryFailureCode.consentRequired,
        ),
      ),
    );
    expect(repository.state.records, isEmpty);

    await commands.grantConsent(confirmed: true);
    expect(repository.state.consentHistory.isAuthorized, isTrue);
    expect(repository.state.settings.trackingEnabled, isTrue);
    await commands.setSettings(
      estimatesEnabled: false,
      preparationWindowDays: 5,
    );
    expect(repository.state.settings.estimatesEnabled, isFalse);
    expect(repository.state.settings.preparationWindowDays, 5);
    await commands.saveRecord(_presentationRecord());
    final todayRecord = _presentationRecord(
      id: '00000000-0000-4000-8000-000000000002',
      start: DateTime.utc(2026, 12, 6, 10, 30).toLocal(),
      end: DateTime.utc(2026, 12, 6, 10, 30).toLocal(),
    );
    await commands.saveRecord(todayRecord);
    expect(
      repository.state.records
          .singleWhere((record) => record.id.value == todayRecord.id)
          .wasRecordedUnder(repository.state.consentHistory),
      isTrue,
    );

    await commands.withdrawConsent();
    expect(repository.state.consentHistory.ordered, hasLength(2));
    expect(repository.state.consentHistory.isAuthorized, isFalse);
    expect(repository.state.settings.trackingEnabled, isFalse);
    expect(repository.state.records, hasLength(2));
    await expectLater(
      commands.saveRecord(
        _presentationRecord(
          id: '00000000-0000-4000-8000-000000000003',
          start: DateTime(2026, 12, 7),
          end: DateTime(2026, 12, 7),
        ),
      ),
      throwsA(isA<RepositoryFailure>()),
    );
  });

  test(
    'repository failures never fall back to mutating session state',
    () async {
      final session = _session();
      final repository = _MemoryCycleRepository(failSettingsWrite: true);
      final container = ProviderContainer(
        overrides: [
          databasePersistenceGateProvider.overrideWithValue(true),
          demoSettingsProvider.overrideWithValue(const DemoSettings()),
          appClockProvider.overrideWithValue(() => now),
          cycleDataRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);

      await expectLater(
        container
            .read(cycleDataCommandsProvider(session))
            .grantConsent(confirmed: true),
        throwsA(isA<RepositoryFailure>()),
      );

      expect(session.cycle.consent, isFalse);
      expect(session.cycle.enabled, isFalse);
      expect(repository.state.consentHistory.ordered, hasLength(1));
      expect(repository.state.settings.trackingEnabled, isFalse);
    },
  );

  test(
    'history deletion preserves consent while complete deletion clears both',
    () async {
      final session = _session();
      final repository = _MemoryCycleRepository();
      final container = ProviderContainer(
        overrides: [
          databasePersistenceGateProvider.overrideWithValue(true),
          demoSettingsProvider.overrideWithValue(const DemoSettings()),
          appClockProvider.overrideWithValue(() => now),
          cycleDataRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);
      final commands = container.read(cycleDataCommandsProvider(session));
      await commands.grantConsent(confirmed: true);
      await commands.saveRecord(_presentationRecord());

      await commands.deleteHistory();
      expect(repository.state.records, isEmpty);
      expect(repository.state.consentHistory.ordered, hasLength(1));
      expect(repository.state.settings.trackingEnabled, isTrue);

      await commands.deleteAllCycleData();
      expect(repository.state.records, isEmpty);
      expect(repository.state.consentHistory.ordered, isEmpty);
      expect(repository.state.settings.trackingEnabled, isFalse);
    },
  );

  test(
    'legacy record without verified consent is never attached to a later grant',
    () async {
      final session = _session();
      final legacyRecord = _record(consentEventId: null);
      final repository = _MemoryCycleRepository(
        state: CycleDataState(records: [legacyRecord]),
      );
      final container = ProviderContainer(
        overrides: [
          databasePersistenceGateProvider.overrideWithValue(true),
          demoSettingsProvider.overrideWithValue(const DemoSettings()),
          appClockProvider.overrideWithValue(() => now),
          cycleDataRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);
      final commands = container.read(cycleDataCommandsProvider(session));

      await commands.grantConsent(confirmed: true);
      expect(repository.state.records.single.consentEventId, isNull);
      expect(repository.state.recordsWithVerifiedConsent, isEmpty);
      await expectLater(
        commands.saveRecord(_legacyPresentation(legacyRecord)),
        throwsA(isA<RepositoryFailure>()),
      );
    },
  );

  test(
    'repository projection excludes unverified history from calculations',
    () async {
      final session = _session();
      final repository = _MemoryCycleRepository(
        state: CycleDataState(
          records: [_record()],
          settings: CycleTrackingSettings(trackingEnabled: true),
        ),
      );
      final container = ProviderContainer(
        overrides: [
          databasePersistenceGateProvider.overrideWithValue(true),
          demoSettingsProvider.overrideWithValue(const DemoSettings()),
          appClockProvider.overrideWithValue(() => now),
          cycleDataRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);
      final loaded = Completer<CycleFeatureSnapshot>();
      final subscription = container.listen(
        cycleFeatureStateProvider(session),
        (_, next) => next.whenData((value) {
          if (!loaded.isCompleted) loaded.complete(value);
        }),
        fireImmediately: true,
      );
      addTearDown(subscription.close);

      final snapshot = await loaded.future;
      expect(snapshot.session.records, hasLength(1));
      expect(snapshot.session.calculations.records, isEmpty);
      expect(snapshot.session.enabled, isFalse);
      expect(snapshot.session.consent, isFalse);
    },
  );
}

CareApplicationSession _session() => createCareApplicationSession(
  clock: () => DateTime.utc(2026, 12, 6),
  demo: const DemoSettings(),
);

CycleRecord _record({UuidV4? consentEventId}) => CycleRecord(
  id: UuidV4.parse('00000000-0000-4000-8000-000000000001'),
  startDate: LocalDate(2026, 12, 1),
  createdAt: UtcInstant.fromDateTime(DateTime.utc(2026, 12, 6, 10, 30)),
  modifiedAt: UtcInstant.fromDateTime(DateTime.utc(2026, 12, 6, 10, 30)),
  consentEventId: consentEventId,
);

legacy.CycleRecord _presentationRecord({
  String id = '00000000-0000-4000-8000-000000000001',
  DateTime? start,
  DateTime? end,
}) => legacy.CycleRecord(
  id: id,
  start: start ?? DateTime(2026, 12, 1),
  end: end ?? DateTime(2026, 12, 3),
  createdAt: DateTime.utc(2026, 12, 6, 10, 30).toLocal(),
  updatedAt: DateTime.utc(2026, 12, 6, 10, 30).toLocal(),
);

legacy.CycleRecord _legacyPresentation(CycleRecord record) =>
    legacy.CycleRecord(
      id: record.id.value,
      start: DateTime(
        record.startDate.year,
        record.startDate.month,
        record.startDate.day,
      ),
      end: record.endDate == null
          ? null
          : DateTime(
              record.endDate!.year,
              record.endDate!.month,
              record.endDate!.day,
            ),
      notes: record.notes,
      createdAt: record.createdAt.toDateTime().toLocal(),
      updatedAt: record.modifiedAt.toDateTime().toLocal(),
    );

final class _MemoryCycleRepository implements CycleDataRepository {
  _MemoryCycleRepository({
    CycleDataState? state,
    this.failSettingsWrite = false,
  }) : state = state ?? CycleDataState();

  CycleDataState state;
  final bool failSettingsWrite;
  final StreamController<CycleDataState> _changes =
      StreamController<CycleDataState>.broadcast();

  void _emit() => _changes.add(state);

  @override
  Future<CycleDataState> load() async => state;

  @override
  Stream<CycleDataState> watch() => Stream<CycleDataState>.multi((output) {
    output.add(state);
    final subscription = _changes.stream.listen(
      output.add,
      onError: output.addError,
    );
    output.onCancel = subscription.cancel;
  });

  @override
  Future<void> saveRecord(CycleRecord record) async {
    if (!state.settings.processingAllowed(state.consentHistory)) {
      throw const RepositoryFailure(RepositoryFailureCode.consentRequired);
    }
    state = CycleDataState(
      records: [...state.records.where((item) => item.id != record.id), record],
      consentEvents: state.consentHistory.ordered,
      settings: state.settings,
    );
    _emit();
  }

  @override
  Future<void> deleteRecord(UuidV4 id) async {
    state = CycleDataState(
      records: state.records.where((record) => record.id != id),
      consentEvents: state.consentHistory.ordered,
      settings: state.settings,
    );
    _emit();
  }

  @override
  Future<void> appendConsentGrant(CycleConsentEvent event) async {
    state = CycleDataState(
      records: state.records,
      consentEvents: [...state.consentHistory.ordered, event],
      settings: state.settings,
    );
    _emit();
  }

  @override
  Future<void> withdrawConsent(CycleConsentEvent event) async {
    state = state.withdrawConsent(event);
    _emit();
  }

  @override
  Future<void> saveTrackingSettings(CycleTrackingSettings settings) async {
    if (failSettingsWrite) {
      throw const RepositoryFailure(
        RepositoryFailureCode.temporarilyUnavailable,
      );
    }
    if (settings.trackingEnabled && !state.consentHistory.isAuthorized) {
      throw const RepositoryFailure(RepositoryFailureCode.consentRequired);
    }
    state = CycleDataState(
      records: state.records,
      consentEvents: state.consentHistory.ordered,
      settings: settings,
    );
    _emit();
  }

  @override
  Future<void> deleteCycleHistory() async {
    state = state.deleteHistory();
    _emit();
  }

  @override
  Future<void> deleteAllCycleData() async {
    state = state.deleteAllCycleData();
    _emit();
  }

  void dispose() => _changes.close();
}
