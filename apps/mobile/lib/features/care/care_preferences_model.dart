/// Session-only preference data. No inference or persistence is performed.
enum PreferenceCategory { food, comfort, practical, boundaries }

enum PreferenceType { like, dislike, boundary }

enum PreferenceContext { everyday, preparation, recordedPeriod, anyTime }

enum PreferenceDuration { untilChanged, temporary }

class CarePreference {
  const CarePreference({
    required this.id,
    required this.title,
    required this.category,
    required this.type,
    required this.context,
    required this.duration,
    required this.createdAt,
    required this.updatedAt,
    this.notes,
    this.expiresOn,
  }) : assert(duration != PreferenceDuration.temporary || expiresOn != null),
       assert(duration != PreferenceDuration.untilChanged || expiresOn == null);

  final String id;
  final String title;
  final PreferenceCategory category;
  final PreferenceType type;
  final PreferenceContext context;
  final PreferenceDuration duration;
  final DateTime? expiresOn;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? notes;

  /// A temporary preference expires after its selected local calendar date.
  bool isExpired(DateTime now) {
    if (duration != PreferenceDuration.temporary || expiresOn == null) {
      return false;
    }
    final expiry = DateTime.utc(
      expiresOn!.year,
      expiresOn!.month,
      expiresOn!.day,
    );
    final today = DateTime.utc(now.year, now.month, now.day);
    return today.isAfter(expiry);
  }
}

int activePreferenceCount(Iterable<CarePreference> preferences, DateTime now) =>
    preferences.where((preference) => !preference.isExpired(now)).length;
