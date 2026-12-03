import 'package:flutter_test/flutter_test.dart';
import 'package:together/domain/availability_models.dart';
import 'package:together/domain/value_types.dart';

void main() {
  final zone = TimeZoneId.parse('Asia/Tehran');

  test('overnight working schedule covers the following local day', () {
    final rule = AvailabilityRule(
      id: _id(1),
      subject: AvailabilitySubject.user,
      provenance: AvailabilityProvenance.userEntered,
      weekdays: {DateTime.monday},
      startTime: LocalTime(22, 0),
      endTime: LocalTime(6, 0),
      timeZoneId: zone,
    );
    expect(rule.appliesAt(LocalDate(2026, 12, 8), LocalTime(2, 0)), isTrue);
    expect(rule.appliesAt(LocalDate(2026, 12, 7), LocalTime(2, 0)), isFalse);
  });

  test(
    'exceptions override recurring rules and commitments remain known busy',
    () {
      final recurring = AvailabilityRule(
        id: _id(2),
        subject: AvailabilitySubject.user,
        provenance: AvailabilityProvenance.userEntered,
        weekdays: {DateTime.wednesday},
        startTime: LocalTime(9, 0),
        endTime: LocalTime(17, 0),
        timeZoneId: zone,
        isAvailable: false,
      );
      final exception = AvailabilityException(
        id: _id(3),
        subject: AvailabilitySubject.user,
        provenance: AvailabilityProvenance.userEntered,
        date: LocalDate(2026, 12, 9),
        isAvailable: true,
      );
      final query = AvailabilityQuery(
        subject: AvailabilitySubject.user,
        date: LocalDate(2026, 12, 9),
        time: LocalTime(12, 0),
        rules: [recurring],
        exceptions: [exception],
      );
      expect(AvailabilityResolver.resolve(query), AvailabilityState.likelyFree);
      final commitment = KnownCommitment(
        id: _id(4),
        subject: AvailabilitySubject.user,
        provenance: AvailabilityProvenance.userEntered,
        date: LocalDate(2026, 12, 9),
        startTime: LocalTime(11, 0),
        endTime: LocalTime(13, 0),
        timeZoneId: zone,
      );
      expect(
        AvailabilityResolver.resolve(query.copyWith(commitments: [commitment])),
        AvailabilityState.knownBusy,
      );
    },
  );

  test('unavailability wins conflicts and absent partner information stays uncertain', () {
    final date = LocalDate(2026, 12, 9);
    final available = AvailabilityRule(
      id: _id(5),
      subject: AvailabilitySubject.partner,
      provenance: AvailabilityProvenance.partnerSharedManually,
      weekdays: {DateTime.wednesday},
      startTime: LocalTime(9, 0),
      endTime: LocalTime(17, 0),
      timeZoneId: zone,
    );
    final unavailable = AvailabilityException(
      id: _id(6),
      subject: AvailabilitySubject.partner,
      provenance: AvailabilityProvenance.partnerSharedManually,
      date: date,
      isAvailable: false,
    );
    final query = AvailabilityQuery(
      subject: AvailabilitySubject.partner,
      date: date,
      time: LocalTime(12, 0),
      rules: [available],
      exceptions: [unavailable],
    );
    expect(AvailabilityResolver.resolve(query), AvailabilityState.knownBusy);
    expect(
      AvailabilityResolver.resolve(
        AvailabilityQuery(
          subject: AvailabilitySubject.partner,
          date: date,
          time: LocalTime(12, 0),
        ),
      ),
      AvailabilityState.uncertain,
    );
    expect(AvailabilityState.likelyFree.isGuaranteed, isFalse);
  });

  test('known overnight commitments include their after-midnight portion', () {
    final commitment = KnownCommitment(
      id: _id(7),
      subject: AvailabilitySubject.user,
      provenance: AvailabilityProvenance.userEntered,
      date: LocalDate(2026, 12, 7),
      startTime: LocalTime(22, 0),
      endTime: LocalTime(2, 0),
      timeZoneId: zone,
    );
    expect(
      commitment.contains(LocalDate(2026, 12, 8), LocalTime(1, 0)),
      isTrue,
    );
  });
}

UuidV4 _id(int value) => UuidV4.parse(
  '00000000-0000-4000-8000-${value.toString().padLeft(12, '0')}',
);
