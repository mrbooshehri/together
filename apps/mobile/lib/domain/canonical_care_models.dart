import 'value_types.dart';

enum PartnerPreferenceType {
  like('like'),
  dislike('dislike'),
  boundary('boundary');

  const PartnerPreferenceType(this.code);
  final String code;
}

enum PreferenceAuthor { user, partner, unknown }

enum PreferenceProvenance { explicit, importedWithConsent, unknownLegacy }

/// Shared partner information consumed by Care and future planning. The
/// domain never infers a preference from behavior or a category.
final class PartnerPreference {
  PartnerPreference({
    required this.id,
    required String title,
    required this.type,
    required this.categoryCode,
    required Iterable<ActivityContextCode> contextCodes,
    required this.authoredBy,
    required this.provenance,
    required this.createdAt,
    required this.modifiedAt,
    String? notes,
    this.expiresOn,
  }) : title = _required(title, 'title'),
       notes = _optional(notes),
       contextCodes = Set.unmodifiable(contextCodes) {
    if (this.contextCodes.isEmpty) {
      throw ArgumentError('At least one context is required.');
    }
    if (this.contextCodes.contains(ActivityContextCode.anyTime) &&
        this.contextCodes.length > 1) {
      throw ArgumentError(
        'Any-time cannot be combined with specific contexts.',
      );
    }
    if (modifiedAt.compareTo(createdAt) < 0) {
      throw ArgumentError('Modified time precedes creation.');
    }
  }

  final UuidV4 id;
  final String title;
  final PartnerPreferenceType type;
  final ActivityCategoryCode categoryCode;
  final Set<ActivityContextCode> contextCodes;
  final String? notes;
  final LocalDate? expiresOn;
  final PreferenceAuthor authoredBy;
  final PreferenceProvenance provenance;
  final UtcInstant createdAt;
  final UtcInstant modifiedAt;

  /// Expiration is inclusive for its selected local calendar date.
  bool isEffectiveOn(LocalDate date) =>
      expiresOn == null || date.compareTo(expiresOn!) <= 0;
}

enum CycleConsentAction { granted, withdrawn }

enum ConsentProvenance { explicitAgreement, importedDocumented, unknownLegacy }

/// An immutable consent event. A legacy grant may retain unknown provenance;
/// callers must never manufacture provenance or attach it to old records.
final class CycleConsentEvent {
  CycleConsentEvent({
    required this.id,
    required this.action,
    required this.occurredAt,
    required this.sequence,
    String? consentVersion,
    this.provenance,
  }) : consentVersion = _optional(consentVersion) {
    if (sequence < 0) throw ArgumentError.value(sequence, 'sequence');
    if (action == CycleConsentAction.granted &&
        _optional(consentVersion) == null) {
      throw ArgumentError('A grant must identify the consent text version.');
    }
    if (action == CycleConsentAction.granted && provenance == null) {
      throw ArgumentError(
        'A grant must preserve explicit or unknown provenance.',
      );
    }
    if (action == CycleConsentAction.withdrawn &&
        (consentVersion != null || provenance != null)) {
      throw ArgumentError('Withdrawal does not create grant provenance.');
    }
  }

  final UuidV4 id;
  final CycleConsentAction action;
  final UtcInstant occurredAt;
  final int sequence;
  final String? consentVersion;
  final ConsentProvenance? provenance;
}

/// Events are ordered by instant, explicit sequence and UUID text as a final
/// deterministic tie-breaker. Sequence is assigned by the future owner.
final class CycleConsentHistory {
  CycleConsentHistory(Iterable<CycleConsentEvent> events)
    : ordered = List.unmodifiable(
        events.toList()..sort(_compareConsentEvents),
      ) {
    final ids = ordered.map((event) => event.id).toSet();
    if (ids.length != ordered.length) {
      throw ArgumentError('Consent event IDs must be unique.');
    }
  }

  final List<CycleConsentEvent> ordered;
  bool get isAuthorized {
    if (ordered.isEmpty || ordered.last.action != CycleConsentAction.granted) {
      return false;
    }
    return ordered.last.provenance != ConsentProvenance.unknownLegacy;
  }

  bool get pendingCareProcessingAllowed => isAuthorized;

  CycleConsentHistory append(CycleConsentEvent event) =>
      CycleConsentHistory([...ordered, event]);
}

int _compareConsentEvents(CycleConsentEvent a, CycleConsentEvent b) {
  final time = a.occurredAt.compareTo(b.occurredAt);
  if (time != 0) return time;
  final sequence = a.sequence.compareTo(b.sequence);
  return sequence != 0 ? sequence : a.id.value.compareTo(b.id.value);
}

final class CycleTrackingSettings {
  CycleTrackingSettings({
    this.trackingEnabled = false,
    this.estimatesEnabled = true,
    this.preparationWindowDays = 3,
    this.privacyConcealed = false,
  }) {
    if (preparationWindowDays != 1 &&
        preparationWindowDays != 3 &&
        preparationWindowDays != 5 &&
        preparationWindowDays != 7) {
      throw ArgumentError('Preparation window must be 1, 3, 5 or 7 days.');
    }
  }

  final bool trackingEnabled;
  final bool estimatesEnabled;
  final int preparationWindowDays;
  final bool privacyConcealed;

  bool processingAllowed(CycleConsentHistory consent) =>
      trackingEnabled && consent.isAuthorized;

  CycleTrackingSettings copyWith({
    bool? trackingEnabled,
    bool? estimatesEnabled,
    int? preparationWindowDays,
    bool? privacyConcealed,
  }) => CycleTrackingSettings(
    trackingEnabled: trackingEnabled ?? this.trackingEnabled,
    estimatesEnabled: estimatesEnabled ?? this.estimatesEnabled,
    preparationWindowDays: preparationWindowDays ?? this.preparationWindowDays,
    privacyConcealed: privacyConcealed ?? this.privacyConcealed,
  );
}

final class CycleRecord {
  CycleRecord({
    required this.id,
    required this.startDate,
    required this.createdAt,
    required this.modifiedAt,
    this.endDate,
    String? notes,
  }) : notes = _optional(notes) {
    if (endDate != null && endDate!.compareTo(startDate) < 0) {
      throw ArgumentError('Cycle record end cannot precede start.');
    }
    if (modifiedAt.compareTo(createdAt) < 0) {
      throw ArgumentError('Modified time precedes creation.');
    }
  }
  final UuidV4 id;
  final LocalDate startDate;
  final LocalDate? endDate;
  final String? notes;
  final UtcInstant createdAt;
  final UtcInstant modifiedAt;
  bool get isOngoing => endDate == null;
}

final class CycleRecordSet {
  CycleRecordSet(Iterable<CycleRecord> records)
    : records = List.unmodifiable(records) {
    final ids = <UuidV4>{};
    var ongoing = 0;
    final ordered = this.records.toList()
      ..sort((a, b) => a.startDate.compareTo(b.startDate));
    for (var index = 0; index < ordered.length; index++) {
      final record = ordered[index];
      if (!ids.add(record.id)) {
        throw ArgumentError('Cycle record IDs must be unique.');
      }
      if (record.isOngoing && ++ongoing > 1) {
        throw ArgumentError('Only one cycle may be ongoing.');
      }
      if (index > 0) {
        final previous = ordered[index - 1];
        if (previous.endDate == null ||
            previous.endDate!.compareTo(record.startDate) >= 0) {
          throw ArgumentError('Cycle records cannot overlap.');
        }
      }
    }
  }
  final List<CycleRecord> records;
}

enum CycleDeletionScope { withdrawConsent, deleteHistory, deleteAllCycleData }

/// Pure value-level lifecycle contract. It does not provide transactional or
/// secure-erasure guarantees; those belong to a future repository boundary.
final class CycleDataState {
  CycleDataState({
    Iterable<CycleRecord> records = const [],
    Iterable<CycleConsentEvent> consentEvents = const [],
    CycleTrackingSettings? settings,
  }) : records = CycleRecordSet(records).records,
       consentHistory = CycleConsentHistory(consentEvents),
       settings = settings ?? CycleTrackingSettings();

  final List<CycleRecord> records;
  final CycleConsentHistory consentHistory;
  final CycleTrackingSettings settings;

  CycleDataState withdrawConsent(CycleConsentEvent event) {
    if (event.action != CycleConsentAction.withdrawn) {
      throw ArgumentError('Withdrawal requires a withdrawal event.');
    }
    return CycleDataState(
      records: records,
      consentEvents: [...consentHistory.ordered, event],
      settings: settings.copyWith(trackingEnabled: false),
    );
  }

  CycleDataState deleteHistory() =>
      CycleDataState(consentEvents: consentHistory.ordered, settings: settings);

  CycleDataState deleteAllCycleData() => CycleDataState();
}

String _required(String value, String name) {
  final text = value.trim();
  if (text.isEmpty) throw ArgumentError('$name must not be blank.');
  return text;
}

String? _optional(String? value) {
  final text = value?.trim();
  return text == null || text.isEmpty ? null : text;
}
