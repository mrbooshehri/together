import 'package:flutter_test/flutter_test.dart';
import 'package:together/features/care/care_fixtures.dart';

void main() {
  CycleRecord record(String id, DateTime start, [DateTime? end]) => CycleRecord(
    id: id,
    start: start,
    end: end,
    createdAt: start,
    updatedAt: start,
  );
  test('duration is inclusive and calculations use calendar days', () {
    final first = record('1', DateTime(2026, 3, 7, 23), DateTime(2026, 3, 9));
    final second = record('2', DateTime(2026, 4, 6), DateTime(2026, 4, 10));
    final result = CycleCalculations([second, first]);
    expect(first.durationDays, 3);
    expect(result.averageCycleLength, 30);
    expect(result.averagePeriodDuration, 4);
    expect(result.estimatedNextStart, DateTime(2026, 5, 6));
    expect(result.estimateNeedsConfirmation(DateTime(2026, 5, 7)), isTrue);
  });
  test('missing data remains unavailable and records cannot overlap', () {
    final first = record('1', DateTime(2026, 1, 1), DateTime(2026, 1, 4));
    expect(CycleCalculations([first]).estimatedNextStart, isNull);
    final legacyValues = CycleSession(
      enabled: true,
      consent: true,
      typicalCycleLength: 30,
      typicalPeriodDuration: 5,
      records: [first],
    );
    expect(legacyValues.typicalCycleLength, 30);
    expect(legacyValues.typicalPeriodDuration, 5);
    expect(legacyValues.calculations.estimatedNextStart, isNull);
    expect(
      validateCycleRecord(
        record('2', DateTime(2026, 1, 4), DateTime(2026, 1, 6)),
        [first],
        DateTime(2026, 2, 1),
      ),
      isNotNull,
    );
    expect(
      validateCycleRecord(record('3', DateTime(2026, 2, 2)), [
        first,
      ], DateTime(2026, 2, 1)),
      isNotNull,
    );
    expect(
      validateCycleRecord(record('4', DateTime(2026, 1, 6)), [
        record('5', DateTime(2026, 1, 5)),
      ], DateTime(2026, 2, 1)),
      isNotNull,
    );
  });

  test('consent gates tracking and withdrawal retains history', () {
    final session = CycleSession();
    final now = DateTime(2026, 12, 1);
    final entry = record('1', DateTime(2026, 11, 25), DateTime(2026, 11, 29));
    expect(session.save(entry, now), isNotNull);
    expect(session.enableWithConsent(false), isFalse);
    expect(session.enableWithConsent(true), isTrue);
    expect(session.save(entry, now), isNull);
    session.withdrawConsent();
    expect(session.enabled, isFalse);
    expect(session.consent, isFalse);
    expect(session.records, hasLength(1));
    expect(session.save(entry, now), isNotNull);
    session.deleteHistory();
    expect(session.records, isEmpty);
  });
}
