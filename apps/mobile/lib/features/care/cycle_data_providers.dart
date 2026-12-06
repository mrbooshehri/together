import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/application_state.dart';
import '../../domain/canonical_care_models.dart';
import '../../domain/repository_contracts.dart';
import '../../domain/value_types.dart';
import '../../storage/database_providers.dart';
import '../../storage/repository_providers.dart';
import 'care_fixtures.dart' as presentation;

/// Feature projection of canonical Cycle storage into the existing UI session.
/// The session is only an in-memory view cache; repository mode is authoritative.
final cycleFeatureStateProvider =
    StreamProvider.family<CycleFeatureSnapshot, CareApplicationSession>((
      ref,
      application,
    ) {
      var revision = 0;
      final stream = _usesSession(ref, application)
          ? application.cycle.watch()
          : ref.watch(cycleDataRepositoryProvider).watch().map((state) {
              application.cycle.applyCanonicalState(state);
              return application.cycle;
            });
      return stream.map(
        (session) =>
            CycleFeatureSnapshot(session: session, revision: revision++),
      );
    });

final cycleDataCommandsProvider =
    Provider.family<CycleDataCommands, CareApplicationSession>((ref, app) {
      final session = _usesSession(ref, app);
      return CycleDataCommands(
        session: app.cycle,
        repository: session
            ? null
            : () => ref.read(cycleDataRepositoryProvider),
        clock: ref.watch(appClockProvider),
        ids: ref.watch(cycleIdGeneratorProvider),
      );
    });

final cycleIdGeneratorProvider = Provider<UuidV4Generator>(
  (ref) => SecureUuidV4Generator(),
);

final class CycleFeatureSnapshot {
  const CycleFeatureSnapshot({required this.session, required this.revision});

  final presentation.CycleSession session;
  final int revision;
}

bool _usesSession(Ref ref, CareApplicationSession app) =>
    !ref.watch(databasePersistenceGateProvider) ||
    ref.watch(demoSettingsProvider).care ||
    app.demoSettings.care ||
    app.hasFixtureOverride;

final class CycleDataCommands {
  const CycleDataCommands({
    required this.session,
    required this.repository,
    required this.clock,
    required this.ids,
  });

  final presentation.CycleSession session;
  final CycleDataRepository Function()? repository;
  final DateTime Function() clock;
  final UuidV4Generator ids;

  Future<void> grantConsent({required bool confirmed}) async {
    if (!confirmed) {
      throw const RepositoryFailure(RepositoryFailureCode.consentRequired);
    }
    final repo = repository?.call();
    if (repo == null) {
      session.enableWithConsent(true);
      return;
    }
    final state = await repo.load();
    final event = CycleConsentEvent(
      id: ids.next(),
      action: CycleConsentAction.granted,
      occurredAt: UtcInstant.fromDateTime(clock()),
      sequence: (state.consentHistory.ordered.lastOrNull?.sequence ?? -1) + 1,
      consentVersion: 'cycle-consent-v1',
      provenance: ConsentProvenance.explicitAgreement,
    );
    await repo.appendConsentGrant(event);
    // A grant alone does not authorize processing. If this update fails, the
    // retained grant is harmless because tracking remains disabled.
    await repo.saveTrackingSettings(
      state.settings.copyWith(trackingEnabled: true),
    );
    await _refresh(repo);
  }

  Future<void> withdrawConsent() async {
    final repo = repository?.call();
    if (repo == null) {
      session.withdrawConsent();
      return;
    }
    final state = await repo.load();
    final event = CycleConsentEvent(
      id: ids.next(),
      action: CycleConsentAction.withdrawn,
      occurredAt: UtcInstant.fromDateTime(clock()),
      sequence: (state.consentHistory.ordered.lastOrNull?.sequence ?? -1) + 1,
    );
    await repo.withdrawConsent(event);
    await _refresh(repo);
  }

  Future<void> setSettings({
    bool? estimatesEnabled,
    bool? privacyConcealed,
    int? preparationWindowDays,
  }) async {
    final repo = repository?.call();
    if (repo == null) {
      session.updateSettings(
        estimates: estimatesEnabled,
        concealed: privacyConcealed,
        preparationWindowDays: preparationWindowDays,
      );
      return;
    }
    final state = await repo.load();
    await repo.saveTrackingSettings(
      state.settings.copyWith(
        estimatesEnabled: estimatesEnabled,
        privacyConcealed: privacyConcealed,
        preparationWindowDays: preparationWindowDays,
      ),
    );
    await _refresh(repo);
  }

  Future<void> saveRecord(presentation.CycleRecord record) async {
    final repo = repository?.call();
    if (repo == null) {
      final error = session.save(record, clock());
      if (error != null) {
        throw CycleCommandValidationFailure(error);
      }
      return;
    }

    final state = await repo.load();
    final id = _parseId(record.id);
    final existing = state.records.where((value) => value.id == id).firstOrNull;
    if (existing != null && !existing.wasRecordedUnder(state.consentHistory)) {
      throw const RepositoryFailure(RepositoryFailureCode.consentRequired);
    }
    final createdAt =
        existing?.createdAt ?? UtcInstant.fromDateTime(record.createdAt);
    final consentGrant = existing == null
        ? state.consentHistory.activeVerifiedGrantAt(createdAt)
        : null;
    if (existing == null && consentGrant == null) {
      throw const RepositoryFailure(RepositoryFailureCode.consentRequired);
    }
    final today = clock();
    final todayDate = LocalDate(today.year, today.month, today.day);
    final startDate = LocalDate(
      record.start.year,
      record.start.month,
      record.start.day,
    );
    final endDate = record.end == null
        ? null
        : LocalDate(record.end!.year, record.end!.month, record.end!.day);
    if (startDate.compareTo(todayDate) > 0 ||
        (endDate != null && endDate.compareTo(todayDate) > 0)) {
      throw const RepositoryFailure(RepositoryFailureCode.constraintViolation);
    }
    final value = CycleRecord(
      id: id,
      startDate: startDate,
      endDate: endDate,
      consentEventId: existing?.consentEventId ?? consentGrant?.id,
      notes: record.notes,
      createdAt: createdAt,
      modifiedAt: UtcInstant.fromDateTime(today),
    );
    await repo.saveRecord(value);
    await _refresh(repo);
  }

  Future<void> deleteRecord(String rawId) async {
    final repo = repository?.call();
    if (repo == null) {
      final before = session.records.length;
      session.delete(rawId);
      if (before == session.records.length) {
        throw const RepositoryFailure(RepositoryFailureCode.notFound);
      }
      return;
    }
    await repo.deleteRecord(_parseId(rawId));
    await _refresh(repo);
  }

  Future<void> deleteHistory() async {
    final repo = repository?.call();
    if (repo == null) {
      session.deleteHistory();
      return;
    }
    await repo.deleteCycleHistory();
    await _refresh(repo);
  }

  Future<void> deleteAllCycleData() async {
    final repo = repository?.call();
    if (repo == null) {
      session.deleteAllData();
      return;
    }
    await repo.deleteAllCycleData();
    await _refresh(repo);
  }

  Future<void> _refresh(CycleDataRepository repo) async =>
      session.applyCanonicalState(await repo.load());
}

final class CycleCommandValidationFailure implements Exception {
  const CycleCommandValidationFailure(this.message);

  final String message;
}

UuidV4 _parseId(String raw) {
  try {
    return UuidV4.parse(raw);
  } on FormatException {
    throw const RepositoryFailure(RepositoryFailureCode.unsupportedOperation);
  }
}
