import 'package:flutter_test/flutter_test.dart';
import 'package:together/domain/canonical_care_models.dart';
import 'package:together/domain/inventory_item.dart';
import 'package:together/domain/value_types.dart';

void main() {
  final ids = _Ids();
  final now = UtcInstant.fromMicrosecondsSinceEpoch(1_800_000_000_000);

  test(
    'preference expiration is inclusive and unknown provenance stays unknown',
    () {
      final preference = PartnerPreference(
        id: ids.next(),
        title: 'Enjoys herbal tea',
        type: PartnerPreferenceType.like,
        categoryCode: ActivityCategoryCode('preference.food'),
        contextCodes: [ActivityContextCode.anyTime],
        authoredBy: PreferenceAuthor.unknown,
        provenance: PreferenceProvenance.unknownLegacy,
        createdAt: now,
        modifiedAt: now,
        expiresOn: LocalDate(2026, 12, 3),
      );
      expect(preference.isEffectiveOn(LocalDate(2026, 12, 3)), isTrue);
      expect(preference.isEffectiveOn(LocalDate(2026, 12, 4)), isFalse);
      expect(preference.provenance, PreferenceProvenance.unknownLegacy);
    },
  );

  test('consent order is deterministic for equal timestamps and withdrawal gates processing', () {
    final grant = CycleConsentEvent(
      id: ids.next(),
      action: CycleConsentAction.granted,
      occurredAt: now,
      sequence: 1,
      consentVersion: 'cycle-consent-v1',
      provenance: ConsentProvenance.explicitAgreement,
    );
    final withdrawal = CycleConsentEvent(
      id: ids.next(),
      action: CycleConsentAction.withdrawn,
      occurredAt: now,
      sequence: 2,
    );
    final history = CycleConsentHistory([withdrawal, grant]);
    expect(history.ordered.last, withdrawal);
    expect(history.isAuthorized, isFalse);
    expect(history.pendingCareProcessingAllowed, isFalse);
  });

  test('legacy consent events can retain unknown provenance without a fabricated grant', () {
    final legacy = CycleConsentEvent(
      id: ids.next(),
      action: CycleConsentAction.granted,
      occurredAt: now,
      sequence: 1,
      consentVersion: 'legacy-import',
      provenance: ConsentProvenance.unknownLegacy,
    );
    expect(
      CycleConsentHistory([legacy]).ordered.single.provenance,
      ConsentProvenance.unknownLegacy,
    );
    expect(CycleConsentHistory([legacy]).isAuthorized, isFalse);
  });

  test('cycle records reject overlap and multiple ongoing intervals', () {
    final first = CycleRecord(
      id: ids.next(),
      startDate: LocalDate(2026, 11, 1),
      endDate: LocalDate(2026, 11, 5),
      createdAt: now,
      modifiedAt: now,
    );
    final ongoing = CycleRecord(
      id: ids.next(),
      startDate: LocalDate(2026, 11, 20),
      createdAt: now,
      modifiedAt: now,
    );
    expect(() => CycleRecordSet([first, ongoing]), returnsNormally);
    expect(
      () => CycleRecordSet([
        first,
        CycleRecord(
          id: ids.next(),
          startDate: LocalDate(2026, 11, 5),
          endDate: LocalDate(2026, 11, 7),
          createdAt: now,
          modifiedAt: now,
        ),
      ]),
      throwsArgumentError,
    );
    expect(
      () => CycleRecordSet([
        ongoing,
        CycleRecord(
          id: ids.next(),
          startDate: LocalDate(2026, 12, 1),
          createdAt: now,
          modifiedAt: now,
        ),
      ]),
      throwsArgumentError,
    );
  });

  test(
    'withdrawal, history deletion, and all-cycle deletion are distinct scopes',
    () {
      expect(
        CycleDeletionScope.values,
        containsAll([
          CycleDeletionScope.withdrawConsent,
          CycleDeletionScope.deleteHistory,
          CycleDeletionScope.deleteAllCycleData,
        ]),
      );
    },
  );

  test(
    'withdrawal retains records while history and all-data deletion differ',
    () {
      final record = CycleRecord(
        id: ids.next(),
        startDate: LocalDate(2026, 11, 1),
        endDate: LocalDate(2026, 11, 5),
        notes: 'Private note',
        createdAt: now,
        modifiedAt: now,
      );
      final grant = CycleConsentEvent(
        id: ids.next(),
        action: CycleConsentAction.granted,
        occurredAt: now,
        sequence: 1,
        consentVersion: 'cycle-v1',
        provenance: ConsentProvenance.explicitAgreement,
      );
      final active = CycleDataState(
        records: [record],
        consentEvents: [grant],
        settings: CycleTrackingSettings(
          trackingEnabled: true,
          preparationWindowDays: 5,
        ),
      );
      final withdrawal = CycleConsentEvent(
        id: ids.next(),
        action: CycleConsentAction.withdrawn,
        occurredAt: now,
        sequence: 2,
      );
      final withdrawn = active.withdrawConsent(withdrawal);
      expect(withdrawn.records.single.id, record.id);
      expect(withdrawn.settings.trackingEnabled, isFalse);
      expect(withdrawn.settings.preparationWindowDays, 5);
      expect(withdrawn.consentHistory.isAuthorized, isFalse);
      final historyDeleted = withdrawn.deleteHistory();
      expect(historyDeleted.records, isEmpty);
      expect(historyDeleted.consentHistory.ordered, hasLength(2));
      final allDeleted = withdrawn.deleteAllCycleData();
      expect(allDeleted.records, isEmpty);
      expect(allDeleted.consentHistory.ordered, isEmpty);
      expect(allDeleted.settings.trackingEnabled, isFalse);
    },
  );

  test('inventory preserves unknown quantity separately from known zero', () {
    final unknown = InventoryItem(
      id: ids.next(),
      name: 'Tea',
      categoryCode: ActivityCategoryCode('care.comfort'),
      quantity: null,
      minimumQuantity: 0,
      unitCode: 'inventory.packs',
      createdAt: now,
      modifiedAt: now,
    );
    final zero = InventoryItem(
      id: ids.next(),
      name: 'Tea',
      categoryCode: ActivityCategoryCode('care.comfort'),
      quantity: 0,
      minimumQuantity: 0,
      unitCode: 'inventory.packs',
      createdAt: now,
      modifiedAt: now,
    );
    expect(unknown.quantity, isNull);
    expect(zero.quantity, 0);
    expect(unknown.stockStatus, InventoryStockStatus.unknown);
    expect(zero.stockStatus, InventoryStockStatus.out);
  });
}

final class _Ids implements UuidV4Generator {
  var value = 1;

  @override
  UuidV4 next() {
    final tail = (value++).toString().padLeft(12, '0');
    return UuidV4.parse('00000000-0000-4000-8000-$tail');
  }
}
