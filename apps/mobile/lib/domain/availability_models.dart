import 'value_types.dart';

enum AvailabilitySubject { user, partner }

enum AvailabilityProvenance {
  userEntered,
  partnerSharedManually,
  unknownLegacy,
}

enum AvailabilityState { knownBusy, likelyFree, uncertain }

extension AvailabilityStateSemantics on AvailabilityState {
  bool get isGuaranteed => false;
}

/// Recurring local working-hours rule. start > end describes an overnight
/// interval; equal values are rejected rather than interpreted as 24 hours.
final class AvailabilityRule {
  AvailabilityRule({
    required this.id,
    required this.subject,
    required this.provenance,
    required Iterable<int> weekdays,
    required this.startTime,
    required this.endTime,
    required this.timeZoneId,
    this.isAvailable = true,
    this.effectiveFrom,
    this.expiresOn,
  }) : weekdays = Set.unmodifiable(weekdays) {
    if (this.weekdays.isEmpty ||
        this.weekdays.any((day) => day < 1 || day > 7)) {
      throw ArgumentError('Availability weekdays must use 1 through 7.');
    }
    if (startTime == endTime) {
      throw ArgumentError('A schedule interval cannot be empty or 24 hours.');
    }
    if (effectiveFrom != null &&
        expiresOn != null &&
        expiresOn!.compareTo(effectiveFrom!) < 0) {
      throw ArgumentError('Expiry cannot precede the effective date.');
    }
    _validateSubjectProvenance(subject, provenance);
  }

  final UuidV4 id;
  final AvailabilitySubject subject;
  final AvailabilityProvenance provenance;
  final Set<int> weekdays;
  final LocalTime startTime;
  final LocalTime endTime;
  final TimeZoneId timeZoneId;
  final bool isAvailable;
  final LocalDate? effectiveFrom;
  final LocalDate? expiresOn;

  bool appliesAt(LocalDate date, LocalTime time) {
    final overnight = startTime.compareTo(endTime) > 0;
    final afterMidnight = overnight && time.compareTo(endTime) < 0;
    final ruleDate = afterMidnight ? _previousDay(date) : date;
    final isWithin = overnight
        ? afterMidnight || time.compareTo(startTime) >= 0
        : time.compareTo(startTime) >= 0 && time.compareTo(endTime) < 0;
    return isWithin &&
        weekdays.contains(_weekday(ruleDate)) &&
        (effectiveFrom == null || ruleDate.compareTo(effectiveFrom!) >= 0) &&
        (expiresOn == null || ruleDate.compareTo(expiresOn!) <= 0);
  }
}

/// A date-specific explicit override. A missing time interval means all day.
final class AvailabilityException {
  AvailabilityException({
    required this.id,
    required this.subject,
    required this.provenance,
    required this.date,
    required this.isAvailable,
    this.startTime,
    this.endTime,
    this.expiresOn,
  }) {
    if ((startTime == null) != (endTime == null)) {
      throw ArgumentError('Exception intervals require both boundaries.');
    }
    if (startTime != null && startTime == endTime) {
      throw ArgumentError('Exception interval must not be empty.');
    }
    if (expiresOn != null && expiresOn!.compareTo(date) < 0) {
      throw ArgumentError('Exception expiry cannot precede its date.');
    }
    _validateSubjectProvenance(subject, provenance);
  }

  final UuidV4 id;
  final AvailabilitySubject subject;
  final AvailabilityProvenance provenance;
  final LocalDate date;
  final LocalTime? startTime;
  final LocalTime? endTime;
  final bool isAvailable;
  final LocalDate? expiresOn;

  bool appliesAt(LocalDate queryDate, LocalTime queryTime) {
    if (expiresOn != null && queryDate.compareTo(expiresOn!) > 0) return false;
    if (startTime == null) return date == queryDate;
    final overnight = startTime!.compareTo(endTime!) > 0;
    if (date == queryDate &&
        (overnight || queryTime.compareTo(startTime!) >= 0)) {
      return overnight || queryTime.compareTo(endTime!) < 0;
    }
    if (overnight && _nextDay(date) == queryDate) {
      return queryTime.compareTo(endTime!) < 0;
    }
    return false;
  }
}

/// A known busy interval. It remains busy even when an availability rule says
/// otherwise. Overnight intervals are represented with the following date.
final class KnownCommitment {
  KnownCommitment({
    required this.id,
    required this.subject,
    required this.provenance,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.timeZoneId,
    this.endDate,
    this.expiresOn,
  }) {
    _validateSubjectProvenance(subject, provenance);
    final inferredEndDate =
        endDate ?? (endTime.compareTo(startTime) < 0 ? _nextDay(date) : date);
    if (_compareDateTime(inferredEndDate, endTime, date, startTime) <= 0) {
      throw ArgumentError('Commitment end must follow its start.');
    }
  }

  final UuidV4 id;
  final AvailabilitySubject subject;
  final AvailabilityProvenance provenance;
  final LocalDate date;
  final LocalTime startTime;
  final LocalDate? endDate;
  final LocalTime endTime;
  final TimeZoneId timeZoneId;
  final LocalDate? expiresOn;

  bool contains(LocalDate queryDate, LocalTime queryTime) =>
      (expiresOn == null || queryDate.compareTo(expiresOn!) <= 0) &&
      _compareDateTime(queryDate, queryTime, date, startTime) >= 0 &&
      _compareDateTime(queryDate, queryTime, effectiveEndDate, endTime) < 0;

  LocalDate get effectiveEndDate =>
      endDate ?? (endTime.compareTo(startTime) < 0 ? _nextDay(date) : date);
}

final class AvailabilityQuery {
  AvailabilityQuery({
    required this.subject,
    required this.date,
    required this.time,
    Iterable<AvailabilityRule> rules = const [],
    Iterable<AvailabilityException> exceptions = const [],
    Iterable<KnownCommitment> commitments = const [],
  }) : rules = List.unmodifiable(rules),
       exceptions = List.unmodifiable(exceptions),
       commitments = List.unmodifiable(commitments);

  final AvailabilitySubject subject;
  final LocalDate date;
  final LocalTime time;
  final List<AvailabilityRule> rules;
  final List<AvailabilityException> exceptions;
  final List<KnownCommitment> commitments;

  AvailabilityQuery copyWith({Iterable<KnownCommitment>? commitments}) =>
      AvailabilityQuery(
        subject: subject,
        date: date,
        time: time,
        rules: rules,
        exceptions: exceptions,
        commitments: commitments ?? this.commitments,
      );
}

abstract final class AvailabilityResolver {
  /// Known commitments remain busy. Explicit exceptions then override
  /// recurring rules. If conflicting applicable rules remain, unavailability
  /// wins; an absence of evidence returns uncertain.
  static AvailabilityState resolve(AvailabilityQuery query) {
    if (query.commitments.any(
      (item) =>
          item.subject == query.subject &&
          item.contains(query.date, query.time),
    )) {
      return AvailabilityState.knownBusy;
    }
    final exceptions = query.exceptions
        .where(
          (item) =>
              item.subject == query.subject &&
              item.appliesAt(query.date, query.time),
        )
        .toList();
    if (exceptions.isNotEmpty) {
      return exceptions.any((item) => !item.isAvailable)
          ? AvailabilityState.knownBusy
          : AvailabilityState.likelyFree;
    }
    final rules = query.rules
        .where(
          (item) =>
              item.subject == query.subject &&
              item.appliesAt(query.date, query.time),
        )
        .toList();
    if (rules.isEmpty) return AvailabilityState.uncertain;
    return rules.any((item) => !item.isAvailable)
        ? AvailabilityState.knownBusy
        : AvailabilityState.likelyFree;
  }
}

void _validateSubjectProvenance(
  AvailabilitySubject subject,
  AvailabilityProvenance provenance,
) {
  if (subject == AvailabilitySubject.partner &&
      provenance == AvailabilityProvenance.userEntered) {
    throw ArgumentError(
      'Partner information must be voluntarily shared or unknown.',
    );
  }
  if (subject == AvailabilitySubject.user &&
      provenance == AvailabilityProvenance.partnerSharedManually) {
    throw ArgumentError(
      'Partner-shared provenance cannot author user availability.',
    );
  }
}

int _compareDateTime(
  LocalDate aDate,
  LocalTime aTime,
  LocalDate bDate,
  LocalTime bTime,
) {
  final date = aDate.compareTo(bDate);
  return date != 0 ? date : aTime.compareTo(bTime);
}

int _weekday(LocalDate date) =>
    DateTime.utc(date.year, date.month, date.day).weekday;
LocalDate _previousDay(LocalDate date) {
  final value = DateTime.utc(date.year, date.month, date.day - 1);
  return LocalDate(value.year, value.month, value.day);
}

LocalDate _nextDay(LocalDate date) {
  final value = DateTime.utc(date.year, date.month, date.day + 1);
  return LocalDate(value.year, value.month, value.day);
}
