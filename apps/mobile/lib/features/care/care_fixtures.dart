import '../../domain/canonical_care_models.dart' as canonical;

/// Synthetic presentation scenarios; no production cycle estimation is performed.
enum CareScenario { upcoming, ongoing, everyday, disabled }

class CareFixture {
  const CareFixture({
    required this.scenario,
    this.nextPeriod,
    this.lastRecorded,
    this.cycleLength,
    this.confirmedDay,
    this.restockCount,
  });
  final CareScenario scenario;
  final DateTime? nextPeriod;
  final DateTime? lastRecorded;
  final int? cycleLength;
  final int? confirmedDay;
  final int? restockCount;

  static CareFixture example(CareScenario scenario, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    return switch (scenario) {
      CareScenario.upcoming => CareFixture(
        scenario: scenario,
        nextPeriod: DateTime(today.year, today.month, today.day + 5),
        lastRecorded: DateTime(today.year, today.month, today.day - 25),
        cycleLength: 30,
        restockCount: 2,
      ),
      CareScenario.ongoing => CareFixture(
        scenario: scenario,
        lastRecorded: DateTime(today.year, today.month, today.day - 2),
        cycleLength: 30,
        confirmedDay: 3,
        restockCount: 2,
      ),
      CareScenario.everyday => CareFixture(scenario: scenario, restockCount: 2),
      CareScenario.disabled => const CareFixture(
        scenario: CareScenario.disabled,
      ),
    };
  }
}

enum CareActivityIcon { supplies, snack, plans, message, heart, helping }

class CareActivity {
  const CareActivity(this.title, this.description, this.icon);
  final String title;
  final String description;
  final CareActivityIcon icon;
}

List<CareActivity> careActivities(CareScenario scenario) => switch (scenario) {
  CareScenario.upcoming => const [
    CareActivity(
      'Check care supplies',
      'Make sure essentials are available.',
      CareActivityIcon.supplies,
    ),
    CareActivity(
      'Pick up her favorite snack',
      'A small gesture of thoughtfulness.',
      CareActivityIcon.snack,
    ),
    CareActivity(
      'Keep plans flexible',
      'Ask what she would prefer.',
      CareActivityIcon.plans,
    ),
  ],
  CareScenario.ongoing => const [
    CareActivity(
      'Check care supplies',
      'Make sure essentials are available.',
      CareActivityIcon.supplies,
    ),
    CareActivity(
      'Offer practical help',
      'Ask what would be useful.',
      CareActivityIcon.helping,
    ),
    CareActivity(
      'Keep plans flexible',
      'Ask what she would prefer.',
      CareActivityIcon.plans,
    ),
  ],
  CareScenario.everyday || CareScenario.disabled => const [
    CareActivity(
      'Check in together',
      'Ask what she would prefer.',
      CareActivityIcon.message,
    ),
    CareActivity(
      'Make a little time',
      'Enjoy a moment together.',
      CareActivityIcon.heart,
    ),
    CareActivity(
      'Offer a helping hand',
      'Ask what would be useful.',
      CareActivityIcon.helping,
    ),
  ],
};

/// A manually recorded period, held only in session state.
class CycleRecord {
  const CycleRecord({
    required this.id,
    required this.start,
    required this.createdAt,
    required this.updatedAt,
    this.end,
    this.notes,
  });
  final String id;
  final DateTime start;
  final DateTime? end;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  int? get durationDays =>
      end == null ? null : calendarDaysBetween(start, end!) + 1;
}

/// Counts calendar days without depending on daylight-saving time transitions.
int calendarDaysBetween(DateTime start, DateTime end) => DateTime.utc(
  end.year,
  end.month,
  end.day,
).difference(DateTime.utc(start.year, start.month, start.day)).inDays;

String? validateCycleRecord(
  CycleRecord candidate,
  Iterable<CycleRecord> records,
  DateTime now,
) {
  final today = DateTime.utc(now.year, now.month, now.day);
  DateTime day(DateTime value) =>
      DateTime.utc(value.year, value.month, value.day);
  final start = day(candidate.start);
  final end = candidate.end == null ? null : day(candidate.end!);
  if (start.isAfter(today) || (end != null && end.isAfter(today))) {
    return 'Recorded dates cannot be in the future.';
  }
  if (end != null && end.isBefore(start)) {
    return 'End date cannot precede start date.';
  }
  for (final record in records) {
    if (record.id == candidate.id) continue;
    final otherStart = day(record.start);
    final otherEnd = record.end == null ? null : day(record.end!);
    if (end == null && otherEnd == null) {
      return 'Only one period can be ongoing.';
    }
    if ((otherEnd == null || !start.isAfter(otherEnd)) &&
        (end == null || !otherStart.isAfter(end))) {
      return 'Period records cannot overlap.';
    }
  }
  return null;
}

/// Calculates estimates from recorded intervals only.
class CycleCalculations {
  CycleCalculations(Iterable<CycleRecord> records)
    : records = (records.toList()..sort((a, b) => a.start.compareTo(b.start)));
  final List<CycleRecord> records;

  double? get averageCycleLength {
    if (records.length < 2) return null;
    var total = 0;
    for (var i = 1; i < records.length; i++) {
      total += calendarDaysBetween(records[i - 1].start, records[i].start);
    }
    return total / (records.length - 1);
  }

  double? get averagePeriodDuration {
    final durations = records
        .map((record) => record.durationDays)
        .whereType<int>()
        .toList();
    return durations.isEmpty
        ? null
        : durations.reduce((a, b) => a + b) / durations.length;
  }

  DateTime? get estimatedNextStart {
    if (records.isEmpty) return null;
    final length = averageCycleLength?.round();
    if (length == null || length <= 0) return null;
    final start = records.last.start;
    return DateTime(start.year, start.month, start.day + length);
  }

  bool estimateNeedsConfirmation(DateTime now) {
    final estimate = estimatedNextStart;
    return estimate != null && calendarDaysBetween(estimate, now) > 0;
  }
}

/// Mutable session-only cycle data. It does not persist health information.
class CycleSession {
  CycleSession({
    this.enabled = false,
    this.consent = false,
    this.hidden = false,
    this.estimatesEnabled = true,
    this.typicalCycleLength,
    this.typicalPeriodDuration,
    this.preparationDays = 3,
    Iterable<CycleRecord> records = const [],
  }) : records = List.of(records) {
    if (!consent) enabled = false;
  }

  bool enabled;
  bool consent;
  bool hidden;
  bool estimatesEnabled;

  /// Retained legacy configuration; active estimates use recorded history only.
  int? typicalCycleLength;

  /// Retained legacy configuration; active estimates use recorded history only.
  int? typicalPeriodDuration;
  int preparationDays;
  final List<CycleRecord> records;

  List<CycleRecord>? _eligibleRecords;
  final Set<void Function(CycleSession)> _listeners = {};

  CycleCalculations get calculations =>
      CycleCalculations(_eligibleRecords ?? records);

  Stream<CycleSession> watch() => Stream.multi((output) {
    void listener(CycleSession value) => output.add(value);
    _listeners.add(listener);
    output.onCancel = () => _listeners.remove(listener);
    output.add(this);
  });

  void publish() {
    for (final listener in List.of(_listeners)) {
      listener(this);
    }
  }

  /// Updates the existing UI projection from canonical repository state.
  /// The session remains a presentation cache and is never written to storage.
  void applyCanonicalState(canonical.CycleDataState state) {
    final settings = state.settings;
    consent = state.consentHistory.isAuthorized;
    enabled = settings.processingAllowed(state.consentHistory);
    estimatesEnabled = settings.estimatesEnabled;
    preparationDays = settings.preparationWindowDays;
    hidden = settings.privacyConcealed;
    typicalCycleLength = null;
    typicalPeriodDuration = null;
    records
      ..clear()
      ..addAll(state.records.map(_presentationRecord));
    _eligibleRecords = state.recordsEligibleForProcessing
        .map(_presentationRecord)
        .toList(growable: false);
    publish();
  }

  bool enableWithConsent(bool confirmed) {
    if (!confirmed) return false;
    consent = true;
    enabled = true;
    publish();
    return true;
  }

  void withdrawConsent() {
    consent = false;
    enabled = false;
    publish();
  }

  void disable() {
    enabled = false;
    publish();
  }

  String? save(CycleRecord record, DateTime now) {
    if (!enabled || !consent) return 'Tracking is not enabled.';
    final error = validateCycleRecord(record, records, now);
    if (error != null) return error;
    final index = records.indexWhere((existing) => existing.id == record.id);
    if (index < 0) {
      records.add(record);
    } else {
      records[index] = record;
    }
    publish();
    return null;
  }

  void delete(String id) {
    records.removeWhere((record) => record.id == id);
    _eligibleRecords?.removeWhere((record) => record.id == id);
    publish();
  }

  void deleteHistory() {
    records.clear();
    _eligibleRecords?.clear();
    publish();
  }

  void deleteAllData() {
    records.clear();
    _eligibleRecords = null;
    enabled = false;
    consent = false;
    hidden = false;
    estimatesEnabled = true;
    preparationDays = 3;
    typicalCycleLength = null;
    typicalPeriodDuration = null;
    publish();
  }

  void updateSettings({
    bool? estimates,
    bool? concealed,
    int? preparationWindowDays,
  }) {
    if (estimates != null) estimatesEnabled = estimates;
    if (concealed != null) hidden = concealed;
    if (preparationWindowDays != null) {
      preparationDays = preparationWindowDays;
    }
    publish();
  }
}

CycleRecord _presentationRecord(canonical.CycleRecord record) => CycleRecord(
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

/// Synthetic, date-relative cycle history for the existing Care demo states.
/// These records are never added to normal-mode sessions.
CycleSession exampleCycleSession(CareScenario scenario, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);

  CycleRecord completed(String id, int daysAgo, int duration) {
    final start = DateTime(today.year, today.month, today.day - daysAgo);
    final end = DateTime(start.year, start.month, start.day + duration - 1);
    return CycleRecord(
      id: id,
      start: start,
      end: end,
      createdAt: start,
      updatedAt: end,
    );
  }

  final records = switch (scenario) {
    CareScenario.upcoming => [
      completed('example-cycle-older', 85, 4),
      completed('example-cycle-middle', 56, 5),
      completed('example-cycle-recent', 25, 6),
    ],
    CareScenario.ongoing => [
      completed('example-cycle-older', 94, 5),
      completed('example-cycle-middle', 65, 6),
      completed('example-cycle-recent', 34, 7),
      CycleRecord(
        id: 'example-cycle-ongoing',
        start: DateTime(today.year, today.month, today.day - 4),
        createdAt: DateTime(today.year, today.month, today.day - 4),
        updatedAt: today,
      ),
    ],
    CareScenario.everyday => [
      completed('example-cycle-older', 94, 5),
      completed('example-cycle-middle', 65, 6),
      completed('example-cycle-recent', 34, 7),
    ],
    CareScenario.disabled => <CycleRecord>[],
  };

  final trackingEnabled = scenario != CareScenario.disabled;
  return CycleSession(
    enabled: trackingEnabled,
    consent: trackingEnabled,
    preparationDays: 3,
    records: records,
  );
}
