import 'dart:async';

import 'package:drift/drift.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;

import '../domain/canonical_care_models.dart';
import '../domain/inventory_item.dart';
import '../domain/repository_contracts.dart';
import '../domain/saved_idea.dart';
import '../domain/value_types.dart';
import 'repository_access.dart';
import 'together_foundation_database.dart';

final class DriftPartnerPreferenceRepository
    implements PartnerPreferenceRepository {
  DriftPartnerPreferenceRepository(this.database, this.accessGuard);

  final TogetherFoundationDatabase database;
  final RepositoryAccessGuard accessGuard;

  @override
  Future<PartnerPreference?> findById(UuidV4 id) =>
      _guarded(accessGuard, () async {
        final row = await (database.select(
          database.partnerPreferences,
        )..where((table) => table.id.equals(id.value))).getSingleOrNull();
        if (row == null) return null;
        final contexts = await (database.select(
          database.partnerPreferenceContexts,
        )..where((table) => table.preferenceId.equals(id.value))).get();
        return _preference(row, contexts.map((item) => item.contextCode));
      });

  @override
  Stream<List<PartnerPreference>> watch(PartnerPreferenceQuery query) {
    accessGuard.ensureReady();
    final source = database
        .customSelect(
          'SELECT (SELECT COUNT(*) FROM partner_preferences) AS value',
          readsFrom: {
            database.partnerPreferences,
            database.partnerPreferenceContexts,
          },
        )
        .watch();
    return _safeAsyncStream(accessGuard, source, (_) => _query(query));
  }

  Future<List<PartnerPreference>> _query(PartnerPreferenceQuery query) async {
    final rows = await database.select(database.partnerPreferences).get();
    final contextRows = await database
        .select(database.partnerPreferenceContexts)
        .get();
    final grouped = <String, List<String>>{};
    for (final context in contextRows) {
      grouped
          .putIfAbsent(context.preferenceId, () => [])
          .add(context.contextCode);
    }
    final values =
        rows
            .where((row) {
              if (query.categoryCode != null &&
                  row.categoryCode != query.categoryCode!.value) {
                return false;
              }
              if (query.type != null && row.typeCode != query.type!.code) {
                return false;
              }
              if (query.effectiveOn != null &&
                  row.expiresOn != null &&
                  LocalDate.fromJson(row.expiresOn)
                          .compareTo(query.effectiveOn!) <
                      0) {
                return false;
              }
              return true;
            })
            .map((row) => _preference(row, grouped[row.id] ?? const []))
            .toList()
          ..sort((a, b) {
            final byTitle = a.title.toLowerCase().compareTo(
              b.title.toLowerCase(),
            );
            return byTitle != 0 ? byTitle : a.id.value.compareTo(b.id.value);
          });
    return List.unmodifiable(values);
  }

  @override
  Future<void> save(
    PartnerPreference preference,
  ) => _guarded(accessGuard, () async {
    await database.transaction(() async {
      final old = await (database.select(
        database.partnerPreferences,
      )..where((row) => row.id.equals(preference.id.value))).getSingleOrNull();
      final value = old == null
          ? preference
          : _preferenceWithMetadata(
              preference,
              old.createdAtMicros,
              old.modifiedAtMicros,
            );
      await database
          .into(database.partnerPreferences)
          .insertOnConflictUpdate(
            PartnerPreferencesCompanion(
              id: Value(value.id.value),
              title: Value(value.title),
              typeCode: Value(value.type.code),
              categoryCode: Value(value.categoryCode.value),
              notes: Value(value.notes),
              expiresOn: Value(value.expiresOn?.toJson()),
              authoredByCode: Value(_authorCode(value.authoredBy)),
              provenanceCode: Value(
                _preferenceProvenanceCode(value.provenance),
              ),
              createdAtMicros: Value(value.createdAt.microsecondsSinceEpoch),
              modifiedAtMicros: Value(value.modifiedAt.microsecondsSinceEpoch),
            ),
          );
      await (database.delete(
        database.partnerPreferenceContexts,
      )..where((row) => row.preferenceId.equals(value.id.value))).go();
      await database.batch((batch) {
        batch.insertAll(
          database.partnerPreferenceContexts,
          value.contextCodes
              .map(
                (context) => PartnerPreferenceContextsCompanion.insert(
                  preferenceId: value.id.value,
                  contextCode: context.value,
                ),
              )
              .toList(growable: false),
        );
      });
    });
  });

  @override
  Future<void> delete(UuidV4 id) => _guarded(accessGuard, () async {
    final count = await (database.delete(
      database.partnerPreferences,
    )..where((row) => row.id.equals(id.value))).go();
    if (count == 0) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
  });
}

final class DriftCycleDataRepository implements CycleDataRepository {
  DriftCycleDataRepository(this.database, this.accessGuard);

  final TogetherFoundationDatabase database;
  final RepositoryAccessGuard accessGuard;

  @override
  Future<CycleDataState> load() => _guarded(accessGuard, _loadState);

  Future<CycleDataState> _loadState() async {
    final records = await database.select(database.cycleRecords).get();
    final events = await database.select(database.cycleConsentEvents).get();
    final setting = await (database.select(
      database.cycleTrackingSettings,
    )..where((row) => row.singleton.equals(1))).getSingleOrNull();
    return CycleDataState(
      records: records.map(_cycleRecord),
      consentEvents: events.map(_consentEvent),
      settings: setting == null
          ? CycleTrackingSettings()
          : _trackingSettings(setting),
    );
  }

  @override
  Stream<CycleDataState> watch() {
    accessGuard.ensureReady();
    final source = database
        .customSelect(
          '''SELECT (SELECT COUNT(*) FROM cycle_records) +
                (SELECT COUNT(*) FROM cycle_consent_events) +
                (SELECT COUNT(*) FROM cycle_tracking_settings) AS value''',
          readsFrom: {
            database.cycleRecords,
            database.cycleConsentEvents,
            database.cycleTrackingSettings,
          },
        )
        .watch();
    return _safeAsyncStream(accessGuard, source, (_) => _loadState());
  }

  @override
  Future<void> appendConsentGrant(CycleConsentEvent event) =>
      _guarded(accessGuard, () async {
        if (event.action != CycleConsentAction.granted) {
          throw const RepositoryFailure(
            RepositoryFailureCode.constraintViolation,
          );
        }
        await database.transaction(() async => _appendConsent(event));
      });

  @override
  Future<void> withdrawConsent(CycleConsentEvent event) =>
      _guarded(accessGuard, () async {
        if (event.action != CycleConsentAction.withdrawn) {
          throw const RepositoryFailure(
            RepositoryFailureCode.constraintViolation,
          );
        }
        await database.transaction(() async {
          await _appendConsent(event);
          final current = await (database.select(
            database.cycleTrackingSettings,
          )..where((row) => row.singleton.equals(1))).getSingleOrNull();
          final settings = current == null
              ? CycleTrackingSettings()
              : _trackingSettings(current);
          await _writeSettings(settings.copyWith(trackingEnabled: false));
        });
      });

  Future<void> _appendConsent(CycleConsentEvent event) async {
    final current =
        await (database.select(database.cycleConsentEvents)
              ..orderBy([(row) => OrderingTerm.desc(row.sequence)])
              ..limit(1))
            .getSingleOrNull();
    final expected = (current?.sequence ?? -1) + 1;
    if (event.sequence != expected) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    await database
        .into(database.cycleConsentEvents)
        .insert(
          CycleConsentEventsCompanion.insert(
            id: event.id.value,
            actionCode: _consentActionCode(event.action),
            occurredAtMicros: event.occurredAt.microsecondsSinceEpoch,
            sequence: event.sequence,
            consentVersion: Value(event.consentVersion),
            provenanceCode: Value(
              event.provenance == null
                  ? null
                  : _consentProvenanceCode(event.provenance!),
            ),
          ),
        );
  }

  @override
  Future<void> saveTrackingSettings(CycleTrackingSettings settings) => _guarded(
    accessGuard,
    () async {
      if (settings.trackingEnabled) {
        final state = await _loadState();
        if (!state.consentHistory.isAuthorized) {
          throw const RepositoryFailure(RepositoryFailureCode.consentRequired);
        }
      }
      await database.transaction(() => _writeSettings(settings));
    },
  );

  Future<void> _writeSettings(CycleTrackingSettings settings) async {
    await database
        .into(database.cycleTrackingSettings)
        .insertOnConflictUpdate(
          CycleTrackingSettingsCompanion.insert(
            singleton: const Value(1),
            trackingEnabled: settings.trackingEnabled,
            estimatesEnabled: settings.estimatesEnabled,
            preparationWindowDays: settings.preparationWindowDays,
            privacyConcealed: settings.privacyConcealed,
          ),
        );
  }

  @override
  Future<void> saveRecord(
    CycleRecord record,
  ) => _guarded(accessGuard, () async {
    await database.transaction(() async {
      final existing = await (database.select(
        database.cycleRecords,
      )..where((row) => row.id.equals(record.id.value))).getSingleOrNull();
      final state = await _loadState();
      final settings = state.settings;
      if (!settings.trackingEnabled || !state.consentHistory.isAuthorized) {
        throw const RepositoryFailure(RepositoryFailureCode.consentRequired);
      }
      final value = existing == null
          ? record
          : CycleRecord(
              id: record.id,
              startDate: record.startDate,
              endDate: record.endDate,
              consentEventId: existing.consentEventId == null
                  ? null
                  : UuidV4.fromJson(existing.consentEventId),
              notes: record.notes,
              createdAt: UtcInstant.fromJson(existing.createdAtMicros),
              modifiedAt: record.modifiedAt,
            );
      if (existing != null &&
          value.modifiedAt.microsecondsSinceEpoch < existing.modifiedAtMicros) {
        throw const RepositoryFailure(RepositoryFailureCode.conflict);
      }
      if (existing == null && !value.wasRecordedUnder(state.consentHistory)) {
        throw const RepositoryFailure(RepositoryFailureCode.consentRequired);
      }
      final all = state.records.where((item) => item.id != value.id).toList()
        ..add(value);
      try {
        CycleRecordSet(all);
      } on ArgumentError {
        throw const RepositoryFailure(
          RepositoryFailureCode.constraintViolation,
        );
      }
      await database
          .into(database.cycleRecords)
          .insertOnConflictUpdate(
            CycleRecordsCompanion(
              id: Value(value.id.value),
              startDate: Value(value.startDate.toJson()),
              endDate: Value(value.endDate?.toJson()),
              consentEventId: Value(value.consentEventId?.value),
              notes: Value(value.notes),
              createdAtMicros: Value(value.createdAt.microsecondsSinceEpoch),
              modifiedAtMicros: Value(value.modifiedAt.microsecondsSinceEpoch),
            ),
          );
    });
  });

  @override
  Future<void> deleteRecord(UuidV4 id) => _guarded(accessGuard, () async {
    final count = await (database.delete(
      database.cycleRecords,
    )..where((row) => row.id.equals(id.value))).go();
    if (count == 0) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
  });

  @override
  Future<void> deleteCycleHistory() => _guarded(accessGuard, () async {
    await database.transaction(
      () => database.delete(database.cycleRecords).go(),
    );
  });

  @override
  Future<void> deleteAllCycleData() => _guarded(accessGuard, () async {
    await database.transaction(() async {
      await database.delete(database.cycleRecords).go();
      await database.delete(database.cycleConsentEvents).go();
      await database.delete(database.cycleTrackingSettings).go();
    });
  });
}

final class DriftCareInventoryRepository implements CareInventoryRepository {
  DriftCareInventoryRepository(this.database, this.accessGuard);
  final TogetherFoundationDatabase database;
  final RepositoryAccessGuard accessGuard;

  @override
  Future<InventoryItem?> findById(UuidV4 id) => _guarded(accessGuard, () async {
    final row = await (database.select(
      database.careInventoryItems,
    )..where((table) => table.id.equals(id.value))).getSingleOrNull();
    return row == null ? null : _inventoryItem(row);
  });

  @override
  Stream<List<InventoryItem>> watchAll() {
    accessGuard.ensureReady();
    return _safeStream(
      accessGuard,
      database.select(database.careInventoryItems).watch(),
      (rows) => List.unmodifiable(rows.map(_inventoryItem)),
    );
  }

  @override
  Future<void> save(InventoryItem item) => _guarded(accessGuard, () async {
    final existing = await (database.select(
      database.careInventoryItems,
    )..where((row) => row.id.equals(item.id.value))).getSingleOrNull();
    final value = existing == null
        ? item
        : _inventoryWithMetadata(
            item,
            existing.createdAtMicros,
            existing.modifiedAtMicros,
          );
    await database
        .into(database.careInventoryItems)
        .insertOnConflictUpdate(
          CareInventoryItemsCompanion(
            id: Value(value.id.value),
            name: Value(value.name),
            categoryCode: Value(value.categoryCode.value),
            quantity: Value(value.quantity),
            minimumQuantity: Value(value.minimumQuantity),
            unitCode: Value(value.unitCode),
            brand: Value(value.brand),
            notes: Value(value.notes),
            expiryDate: Value(value.expiryDate?.toJson()),
            lastCheckedAtMicros: Value(
              value.lastCheckedAt?.microsecondsSinceEpoch,
            ),
            createdAtMicros: Value(value.createdAt.microsecondsSinceEpoch),
            modifiedAtMicros: Value(value.modifiedAt.microsecondsSinceEpoch),
          ),
        );
  });

  @override
  Future<void> delete(UuidV4 id) => _guarded(accessGuard, () async {
    final count = await (database.delete(
      database.careInventoryItems,
    )..where((row) => row.id.equals(id.value))).go();
    if (count == 0) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
  });
}

final class DriftSavedIdeaRepository implements SavedIdeaRepository {
  DriftSavedIdeaRepository(this.database, this.accessGuard);
  final TogetherFoundationDatabase database;
  final RepositoryAccessGuard accessGuard;

  @override
  Future<SavedIdea?> findById(UuidV4 id) => _guarded(accessGuard, () async {
    final row = await (database.select(
      database.savedIdeas,
    )..where((table) => table.id.equals(id.value))).getSingleOrNull();
    return row == null ? null : _savedIdea(row);
  });

  @override
  Stream<List<SavedIdea>> watchAll() {
    accessGuard.ensureReady();
    return _safeStream(
      accessGuard,
      database.select(database.savedIdeas).watch(),
      (rows) => List.unmodifiable(rows.map(_savedIdea)),
    );
  }

  @override
  Future<void> save(SavedIdea idea) => _guarded(accessGuard, () async {
    final existing = await (database.select(
      database.savedIdeas,
    )..where((row) => row.id.equals(idea.id.value))).getSingleOrNull();
    final value = existing == null
        ? idea
        : _ideaWithMetadata(
            idea,
            existing.createdAtMicros,
            existing.modifiedAtMicros,
          );
    await database
        .into(database.savedIdeas)
        .insertOnConflictUpdate(
          SavedIdeasCompanion(
            id: Value(value.id.value),
            title: Value(value.title),
            typeCode: Value(value.type.code),
            description: Value(value.description),
            categoryCode: Value(value.categoryCode?.value),
            createdAtMicros: Value(value.createdAt.microsecondsSinceEpoch),
            modifiedAtMicros: Value(value.modifiedAt.microsecondsSinceEpoch),
          ),
        );
  });

  @override
  Future<void> delete(UuidV4 id) => _guarded(accessGuard, () async {
    final count = await (database.delete(
      database.savedIdeas,
    )..where((row) => row.id.equals(id.value))).go();
    if (count == 0) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
  });
}

PartnerPreference _preference(
  PartnerPreferenceRow row,
  Iterable<String> contexts,
) => PartnerPreference(
  id: UuidV4.fromJson(row.id),
  title: row.title,
  type: _preferenceType(row.typeCode),
  categoryCode: ActivityCategoryCode.fromJson(row.categoryCode),
  contextCodes: contexts.map(ActivityContextCode.fromJson),
  notes: row.notes,
  expiresOn: row.expiresOn == null ? null : LocalDate.fromJson(row.expiresOn),
  authoredBy: _preferenceAuthor(row.authoredByCode),
  provenance: _preferenceProvenance(row.provenanceCode),
  createdAt: UtcInstant.fromJson(row.createdAtMicros),
  modifiedAt: UtcInstant.fromJson(row.modifiedAtMicros),
);

CycleConsentEvent _consentEvent(CycleConsentEventRow row) => CycleConsentEvent(
  id: UuidV4.fromJson(row.id),
  action: _consentAction(row.actionCode),
  occurredAt: UtcInstant.fromJson(row.occurredAtMicros),
  sequence: row.sequence,
  consentVersion: row.consentVersion,
  provenance: row.provenanceCode == null
      ? null
      : _consentProvenance(row.provenanceCode!),
);

CycleRecord _cycleRecord(CycleRecordRow row) => CycleRecord(
  id: UuidV4.fromJson(row.id),
  startDate: LocalDate.fromJson(row.startDate),
  endDate: row.endDate == null ? null : LocalDate.fromJson(row.endDate!),
  consentEventId: row.consentEventId == null
      ? null
      : UuidV4.fromJson(row.consentEventId!),
  notes: row.notes,
  createdAt: UtcInstant.fromJson(row.createdAtMicros),
  modifiedAt: UtcInstant.fromJson(row.modifiedAtMicros),
);

CycleTrackingSettings _trackingSettings(CycleTrackingSettingsRow row) =>
    CycleTrackingSettings(
      trackingEnabled: row.trackingEnabled,
      estimatesEnabled: row.estimatesEnabled,
      preparationWindowDays: row.preparationWindowDays,
      privacyConcealed: row.privacyConcealed,
    );

InventoryItem _inventoryItem(CareInventoryItemRow row) => InventoryItem(
  id: UuidV4.fromJson(row.id),
  name: row.name,
  categoryCode: ActivityCategoryCode.fromJson(row.categoryCode),
  quantity: row.quantity,
  minimumQuantity: row.minimumQuantity,
  unitCode: row.unitCode,
  brand: row.brand,
  notes: row.notes,
  expiryDate: row.expiryDate == null
      ? null
      : LocalDate.fromJson(row.expiryDate!),
  lastCheckedAt: row.lastCheckedAtMicros == null
      ? null
      : UtcInstant.fromJson(row.lastCheckedAtMicros!),
  createdAt: UtcInstant.fromJson(row.createdAtMicros),
  modifiedAt: UtcInstant.fromJson(row.modifiedAtMicros),
);

SavedIdea _savedIdea(SavedIdeaRow row) => SavedIdea(
  id: UuidV4.fromJson(row.id),
  title: row.title,
  type: SavedIdeaType.fromCode(row.typeCode),
  description: row.description,
  categoryCode: row.categoryCode == null
      ? null
      : ActivityCategoryCode.fromJson(row.categoryCode!),
  createdAt: UtcInstant.fromJson(row.createdAtMicros),
  modifiedAt: UtcInstant.fromJson(row.modifiedAtMicros),
);

PartnerPreference _preferenceWithMetadata(
  PartnerPreference input,
  int created,
  int modified,
) {
  if (input.modifiedAt.microsecondsSinceEpoch < modified) {
    throw const RepositoryFailure(RepositoryFailureCode.conflict);
  }
  return PartnerPreference(
    id: input.id,
    title: input.title,
    type: input.type,
    categoryCode: input.categoryCode,
    contextCodes: input.contextCodes,
    authoredBy: input.authoredBy,
    provenance: input.provenance,
    notes: input.notes,
    expiresOn: input.expiresOn,
    createdAt: UtcInstant.fromJson(created),
    modifiedAt: input.modifiedAt,
  );
}

InventoryItem _inventoryWithMetadata(
  InventoryItem input,
  int created,
  int modified,
) {
  if (input.modifiedAt.microsecondsSinceEpoch < modified) {
    throw const RepositoryFailure(RepositoryFailureCode.conflict);
  }
  return InventoryItem(
    id: input.id,
    name: input.name,
    categoryCode: input.categoryCode,
    quantity: input.quantity,
    minimumQuantity: input.minimumQuantity,
    unitCode: input.unitCode,
    brand: input.brand,
    notes: input.notes,
    expiryDate: input.expiryDate,
    lastCheckedAt: input.lastCheckedAt,
    createdAt: UtcInstant.fromJson(created),
    modifiedAt: input.modifiedAt,
  );
}

SavedIdea _ideaWithMetadata(SavedIdea input, int created, int modified) {
  if (input.modifiedAt.microsecondsSinceEpoch < modified) {
    throw const RepositoryFailure(RepositoryFailureCode.conflict);
  }
  return SavedIdea(
    id: input.id,
    title: input.title,
    type: input.type,
    description: input.description,
    categoryCode: input.categoryCode,
    createdAt: UtcInstant.fromJson(created),
    modifiedAt: input.modifiedAt,
  );
}

PartnerPreferenceType _preferenceType(String code) => switch (code) {
  'like' => PartnerPreferenceType.like,
  'dislike' => PartnerPreferenceType.dislike,
  'boundary' => PartnerPreferenceType.boundary,
  _ => throw const FormatException('Unknown preference type code.'),
};

String _authorCode(PreferenceAuthor value) => switch (value) {
  PreferenceAuthor.user => 'user',
  PreferenceAuthor.partner => 'partner',
  PreferenceAuthor.unknown => 'unknown',
};

PreferenceAuthor _preferenceAuthor(String code) => switch (code) {
  'user' => PreferenceAuthor.user,
  'partner' => PreferenceAuthor.partner,
  'unknown' => PreferenceAuthor.unknown,
  _ => throw const FormatException('Unknown preference author code.'),
};

String _preferenceProvenanceCode(PreferenceProvenance value) => switch (value) {
  PreferenceProvenance.explicit => 'explicit',
  PreferenceProvenance.importedWithConsent => 'imported_with_consent',
  PreferenceProvenance.unknownLegacy => 'unknown_legacy',
};

PreferenceProvenance _preferenceProvenance(String code) => switch (code) {
  'explicit' => PreferenceProvenance.explicit,
  'imported_with_consent' => PreferenceProvenance.importedWithConsent,
  'unknown_legacy' => PreferenceProvenance.unknownLegacy,
  _ => throw const FormatException('Unknown preference provenance code.'),
};

String _consentActionCode(CycleConsentAction value) => switch (value) {
  CycleConsentAction.granted => 'granted',
  CycleConsentAction.withdrawn => 'withdrawn',
};

CycleConsentAction _consentAction(String code) => switch (code) {
  'granted' => CycleConsentAction.granted,
  'withdrawn' => CycleConsentAction.withdrawn,
  _ => throw const FormatException('Unknown Cycle consent action code.'),
};

String _consentProvenanceCode(ConsentProvenance value) => switch (value) {
  ConsentProvenance.explicitAgreement => 'explicit_agreement',
  ConsentProvenance.importedDocumented => 'imported_documented',
  ConsentProvenance.unknownLegacy => 'unknown_legacy',
};

ConsentProvenance _consentProvenance(String code) => switch (code) {
  'explicit_agreement' => ConsentProvenance.explicitAgreement,
  'imported_documented' => ConsentProvenance.importedDocumented,
  'unknown_legacy' => ConsentProvenance.unknownLegacy,
  _ => throw const FormatException('Unknown Cycle consent provenance code.'),
};

Future<T> _guarded<T>(
  RepositoryAccessGuard accessGuard,
  Future<T> Function() operation,
) async {
  accessGuard.ensureReady();
  try {
    return await operation();
  } on RepositoryFailure {
    rethrow;
  } on SqliteException catch (error) {
    throw _classifySqliteFailure(error);
  } on FormatException {
    throw const RepositoryFailure(RepositoryFailureCode.integrityFailure);
  } on TypeError {
    throw const RepositoryFailure(RepositoryFailureCode.integrityFailure);
  } on ArgumentError {
    throw const RepositoryFailure(RepositoryFailureCode.integrityFailure);
  } on Object {
    throw const RepositoryFailure(RepositoryFailureCode.storageNotReady);
  }
}

Stream<R> _safeStream<S, R>(
  RepositoryAccessGuard accessGuard,
  Stream<S> source,
  R Function(S) map,
) => source.transform(
  StreamTransformer<S, R>.fromHandlers(
    handleData: (value, sink) {
      try {
        accessGuard.ensureReady();
        sink.add(map(value));
      } on Object catch (error, stackTrace) {
        sink.addError(_safeError(error), stackTrace);
      }
    },
    handleError: (error, stackTrace, sink) =>
        sink.addError(_safeError(error), stackTrace),
  ),
);

Stream<R> _safeAsyncStream<S, R>(
  RepositoryAccessGuard accessGuard,
  Stream<S> source,
  Future<R> Function(S) map,
) async* {
  try {
    await for (final value in source) {
      try {
        accessGuard.ensureReady();
        yield await map(value);
      } on Object catch (error) {
        throw _safeError(error);
      }
    }
  } on Object catch (error) {
    throw _safeError(error);
  }
}

Object _safeError(Object error) {
  if (error is RepositoryFailure) return error;
  if (error is SqliteException) return _classifySqliteFailure(error);
  if (error is FormatException ||
      error is TypeError ||
      error is ArgumentError) {
    return const RepositoryFailure(RepositoryFailureCode.integrityFailure);
  }
  return const RepositoryFailure(RepositoryFailureCode.storageNotReady);
}

RepositoryFailure _classifySqliteFailure(SqliteException error) =>
    switch (error.resultCode) {
      19 => const RepositoryFailure(RepositoryFailureCode.constraintViolation),
      5 || 6 => const RepositoryFailure(
        RepositoryFailureCode.temporarilyUnavailable,
      ),
      11 ||
      26 => const RepositoryFailure(RepositoryFailureCode.integrityFailure),
      _ => const RepositoryFailure(RepositoryFailureCode.storageNotReady),
    };
