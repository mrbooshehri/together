import 'dart:math';

/// A validated UUID version 4 identifier.
final class UuidV4 {
  UuidV4._(this.value);

  static final _pattern = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
  );

  factory UuidV4.parse(String input) {
    final normalized = input.toLowerCase();
    if (!_pattern.hasMatch(normalized)) {
      throw FormatException('Expected a UUID version 4 identifier.', input);
    }
    return UuidV4._(normalized);
  }

  factory UuidV4.fromJson(Object? json) {
    if (json is! String) throw const FormatException('UUID must be a string.');
    return UuidV4.parse(json);
  }

  final String value;

  String toJson() => value;

  @override
  String toString() => value;

  @override
  bool operator ==(Object other) => other is UuidV4 && value == other.value;

  @override
  int get hashCode => value.hashCode;
}

abstract interface class UuidV4Generator {
  UuidV4 next();
}

/// Generates RFC 4122 UUIDv4 identifiers using a cryptographically secure
/// random source. A random source is injectable for deterministic tests.
final class SecureUuidV4Generator implements UuidV4Generator {
  SecureUuidV4Generator({Random? random}) : _random = random ?? Random.secure();

  final Random _random;

  @override
  UuidV4 next() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();
    return UuidV4.parse(
      '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
      '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}',
    );
  }
}

/// An absolute instant represented as UTC microseconds since the Unix epoch.
final class UtcInstant implements Comparable<UtcInstant> {
  factory UtcInstant.fromMicrosecondsSinceEpoch(int microsecondsSinceEpoch) {
    try {
      DateTime.fromMicrosecondsSinceEpoch(microsecondsSinceEpoch, isUtc: true);
    } on ArgumentError {
      throw ArgumentError.value(
        microsecondsSinceEpoch,
        'microsecondsSinceEpoch',
        'Instant is outside the supported DateTime range.',
      );
    }
    return UtcInstant._(microsecondsSinceEpoch);
  }

  const UtcInstant._(this.microsecondsSinceEpoch);

  factory UtcInstant.fromDateTime(DateTime value) =>
      UtcInstant.fromMicrosecondsSinceEpoch(
        value.toUtc().microsecondsSinceEpoch,
      );

  factory UtcInstant.fromJson(Object? json) {
    if (json is! int) {
      throw const FormatException('UTC instant must be integer microseconds.');
    }
    return UtcInstant.fromMicrosecondsSinceEpoch(json);
  }

  final int microsecondsSinceEpoch;

  DateTime toDateTime() =>
      DateTime.fromMicrosecondsSinceEpoch(microsecondsSinceEpoch, isUtc: true);

  int toJson() => microsecondsSinceEpoch;

  @override
  int compareTo(UtcInstant other) =>
      microsecondsSinceEpoch.compareTo(other.microsecondsSinceEpoch);

  @override
  bool operator ==(Object other) =>
      other is UtcInstant &&
      microsecondsSinceEpoch == other.microsecondsSinceEpoch;

  @override
  int get hashCode => microsecondsSinceEpoch.hashCode;
}

/// A Gregorian calendar date without a time or timezone.
final class LocalDate implements Comparable<LocalDate> {
  LocalDate(this.year, this.month, this.day) {
    if (year < 1 ||
        year > 9999 ||
        month < 1 ||
        month > 12 ||
        day < 1 ||
        day > 31) {
      throw ArgumentError('Invalid Gregorian local date: $year-$month-$day.');
    }
    final normalized = DateTime.utc(year, month, day);
    if (normalized.year != year ||
        normalized.month != month ||
        normalized.day != day) {
      throw ArgumentError('Invalid Gregorian local date: $year-$month-$day.');
    }
  }

  factory LocalDate.parse(String input) {
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(input);
    if (match == null) throw FormatException('Expected YYYY-MM-DD.', input);
    try {
      return LocalDate(
        int.parse(match[1]!),
        int.parse(match[2]!),
        int.parse(match[3]!),
      );
    } on ArgumentError {
      throw FormatException('Invalid Gregorian date.', input);
    }
  }

  factory LocalDate.fromJson(Object? json) {
    if (json is! String) {
      throw const FormatException('Local date must be a string.');
    }
    return LocalDate.parse(json);
  }

  final int year;
  final int month;
  final int day;

  String toJson() => toString();

  @override
  String toString() =>
      '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-'
      '${day.toString().padLeft(2, '0')}';

  @override
  int compareTo(LocalDate other) {
    final yearOrder = year.compareTo(other.year);
    if (yearOrder != 0) return yearOrder;
    final monthOrder = month.compareTo(other.month);
    return monthOrder != 0 ? monthOrder : day.compareTo(other.day);
  }

  @override
  bool operator ==(Object other) =>
      other is LocalDate &&
      year == other.year &&
      month == other.month &&
      day == other.day;

  @override
  int get hashCode => Object.hash(year, month, day);
}

/// A wall-clock time without a date or timezone.
final class LocalTime implements Comparable<LocalTime> {
  LocalTime(this.hour, this.minute) {
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) {
      throw ArgumentError('Local time must be between 00:00 and 23:59.');
    }
  }

  factory LocalTime.parse(String input) {
    final match = RegExp(r'^(\d{2}):(\d{2})$').firstMatch(input);
    if (match == null) throw FormatException('Expected HH:mm.', input);
    try {
      return LocalTime(int.parse(match[1]!), int.parse(match[2]!));
    } on ArgumentError {
      throw FormatException('Invalid local time.', input);
    }
  }

  factory LocalTime.fromJson(Object? json) {
    if (json is! String) {
      throw const FormatException('Local time must be a string.');
    }
    return LocalTime.parse(json);
  }

  final int hour;
  final int minute;

  String toJson() => toString();

  @override
  String toString() =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  @override
  int compareTo(LocalTime other) =>
      (hour * 60 + minute).compareTo(other.hour * 60 + other.minute);

  @override
  bool operator ==(Object other) =>
      other is LocalTime && hour == other.hour && minute == other.minute;

  @override
  int get hashCode => Object.hash(hour, minute);
}

/// An IANA-style timezone identifier with structural validation only.
/// This type does not verify installed IANA rules or resolve DST transitions.
final class TimeZoneId {
  TimeZoneId._(this.value);

  static final _structure = RegExp(
    r'^(?:UTC|GMT|[A-Za-z][A-Za-z0-9_+-]*(/[A-Za-z0-9_+-]+)+)$',
  );

  factory TimeZoneId.parse(String input) {
    if (!_structure.hasMatch(input) ||
        input.split('/').any((part) => part == '.' || part == '..')) {
      throw ArgumentError.value(
        input,
        'input',
        'Invalid timezone identifier structure.',
      );
    }
    return TimeZoneId._(input);
  }

  factory TimeZoneId.fromJson(Object? json) {
    if (json is! String) {
      throw const FormatException('Timezone identifier must be a string.');
    }
    return TimeZoneId.parse(json);
  }

  final String value;
  bool get isStructurallyValid => _structure.hasMatch(value);
  bool get isIanaDatabaseValidated => false;
  String toJson() => value;

  @override
  String toString() => value;

  @override
  bool operator ==(Object other) => other is TimeZoneId && value == other.value;

  @override
  int get hashCode => value.hashCode;
}

final class ActivityCategoryCode {
  ActivityCategoryCode(String value) : value = _validateCode(value, 'category');

  final String value;
  static final aboutHerFavorites = ActivityCategoryCode('about.favorites');
  static final aboutHerLikes = ActivityCategoryCode('about.likes');
  static final aboutHerInterests = ActivityCategoryCode('about.interests');
  static final aboutHerDetails = ActivityCategoryCode('about.details');
  static final aboutHerBoundaries = ActivityCategoryCode('about.boundaries');
  static final careComfort = ActivityCategoryCode('care.comfort');
  static final carePracticalHelp = ActivityCategoryCode('care.practical_help');
  static final carePreparation = ActivityCategoryCode('care.preparation');
  static final careQualityTime = ActivityCategoryCode('care.quality_time');
  static final carePersonalGestures = ActivityCategoryCode(
    'care.personal_gestures',
  );
  static final relationshipQualityTime = ActivityCategoryCode(
    'relationship.quality_time',
  );
  static final activityCommunication = ActivityCategoryCode(
    'activity.communication',
  );
  static final activityRomance = ActivityCategoryCode('activity.romance');
  static final activityQualityTime = ActivityCategoryCode(
    'activity.quality_time',
  );
  static final activityCare = ActivityCategoryCode('activity.care');
  static final activitySurprises = ActivityCategoryCode('activity.surprises');
  static final activityOccasionPreparation = ActivityCategoryCode(
    'activity.occasion_preparation',
  );

  factory ActivityCategoryCode.fromJson(Object? json) =>
      ActivityCategoryCode(_stringCode(json, 'category'));

  String toJson() => value;
  @override
  String toString() => value;
  @override
  bool operator ==(Object other) =>
      other is ActivityCategoryCode && value == other.value;
  @override
  int get hashCode => value.hashCode;
}

/// General purpose classification for newly created activity definitions.
/// The serialized values are stable namespaced codes, never enum ordinals.
enum ActivityGeneralCategory {
  communication('activity.communication'),
  romance('activity.romance'),
  qualityTime('activity.quality_time'),
  care('activity.care'),
  surprises('activity.surprises'),
  occasionPreparation('activity.occasion_preparation');

  const ActivityGeneralCategory(this.code);

  final String code;

  ActivityCategoryCode get categoryCode => ActivityCategoryCode(code);

  static ActivityGeneralCategory? tryParse(ActivityCategoryCode code) =>
      switch (code.value) {
        'activity.communication' => communication,
        'activity.romance' => romance,
        'activity.quality_time' => qualityTime,
        'activity.care' => care,
        'activity.surprises' => surprises,
        'activity.occasion_preparation' => occasionPreparation,
        _ => null,
      };
}

/// Specialized Care classification, independent of general activity purpose.
enum CareActivityCategory {
  comfort('care.comfort'),
  practicalHelp('care.practical_help'),
  preparation('care.preparation'),
  qualityTime('care.quality_time'),
  personalGestures('care.personal_gestures');

  const CareActivityCategory(this.code);

  final String code;

  ActivityCategoryCode get categoryCode => ActivityCategoryCode(code);

  static CareActivityCategory? tryParse(ActivityCategoryCode code) =>
      switch (code.value) {
        'care.comfort' => comfort,
        'care.practical_help' => practicalHelp,
        'care.preparation' => preparation,
        'care.quality_time' => qualityTime,
        'care.personal_gestures' => personalGestures,
        _ => null,
      };
}

final class ActivityContextCode {
  ActivityContextCode(String value) : value = _validateCode(value, 'context');

  final String value;
  static final anyTime = ActivityContextCode('care.any_time');
  static final everydayCare = ActivityContextCode('care.everyday');
  static final periodPreparation = ActivityContextCode(
    'care.period_preparation',
  );
  static final duringRecordedPeriod = ActivityContextCode(
    'care.recorded_period',
  );

  factory ActivityContextCode.fromJson(Object? json) =>
      ActivityContextCode(_stringCode(json, 'context'));

  String toJson() => value;
  @override
  String toString() => value;
  @override
  bool operator ==(Object other) =>
      other is ActivityContextCode && value == other.value;
  @override
  int get hashCode => value.hashCode;
}

String _stringCode(Object? json, String type) {
  if (json is! String) throw FormatException('$type code must be a string.');
  return json;
}

String _validateCode(String input, String type) {
  if (!RegExp(r'^[a-z][a-z0-9_]*(\.[a-z][a-z0-9_]*)+$').hasMatch(input)) {
    throw ArgumentError.value(input, 'value', 'Invalid namespaced $type code.');
  }
  return input;
}
