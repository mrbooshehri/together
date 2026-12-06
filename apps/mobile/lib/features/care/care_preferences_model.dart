import '../../domain/canonical_care_models.dart'
    show PreferenceAuthor, PreferenceProvenance;
import '../../domain/value_types.dart'
    show ActivityCategoryCode, ActivityContextCode;

/// Care presentation values for the shared PartnerPreference domain.
/// No preference is inferred from behavior.
enum PreferenceCategory { food, comfort, practical, boundaries }

enum PreferenceType { like, dislike, boundary }

enum PreferenceContext { everyday, preparation, recordedPeriod, anyTime }

enum PreferenceDuration { untilChanged, temporary }

class CarePreference {
  CarePreference({
    required this.id,
    required this.title,
    required this.category,
    required this.type,
    required this.context,
    Iterable<PreferenceContext>? contexts,
    Iterable<ActivityContextCode> otherContextCodes = const [],
    required this.duration,
    required this.createdAt,
    required this.updatedAt,
    this.notes,
    this.expiresOn,
    this.authoredBy = PreferenceAuthor.unknown,
    this.provenance = PreferenceProvenance.unknownLegacy,
    this.canonicalCategoryCode,
  }) : assert(duration != PreferenceDuration.temporary || expiresOn != null),
       assert(duration != PreferenceDuration.untilChanged || expiresOn == null),
       contexts = Set.unmodifiable(contexts ?? {context}),
       otherContextCodes = Set.unmodifiable(otherContextCodes);

  final String id;
  final String title;
  final PreferenceCategory category;
  final PreferenceType type;
  final PreferenceContext context;

  /// Contexts retained when the canonical preference applies to more than one
  /// situation. The current editor exposes one selected context at a time.
  final Set<PreferenceContext> contexts;

  /// Unrecognized canonical contexts are retained through unchanged edits.
  final Set<ActivityContextCode> otherContextCodes;
  final PreferenceDuration duration;
  final DateTime? expiresOn;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? notes;
  final PreferenceAuthor authoredBy;
  final PreferenceProvenance provenance;
  final ActivityCategoryCode? canonicalCategoryCode;

  bool appliesTo(PreferenceContext value) =>
      contexts.contains(PreferenceContext.anyTime) || contexts.contains(value);

  CarePreference copyWith({
    String? title,
    PreferenceCategory? category,
    PreferenceType? type,
    PreferenceContext? context,
    Iterable<PreferenceContext>? contexts,
    Iterable<ActivityContextCode>? otherContextCodes,
    PreferenceDuration? duration,
    DateTime? expiresOn,
    bool clearExpiry = false,
    DateTime? updatedAt,
    String? notes,
    bool clearNotes = false,
    PreferenceAuthor? authoredBy,
    PreferenceProvenance? provenance,
    ActivityCategoryCode? canonicalCategoryCode,
  }) => CarePreference(
    id: id,
    title: title ?? this.title,
    category: category ?? this.category,
    type: type ?? this.type,
    context: context ?? this.context,
    contexts: contexts ?? this.contexts,
    otherContextCodes: otherContextCodes ?? this.otherContextCodes,
    duration: duration ?? this.duration,
    expiresOn: clearExpiry ? null : expiresOn ?? this.expiresOn,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    notes: clearNotes ? null : notes ?? this.notes,
    authoredBy: authoredBy ?? this.authoredBy,
    provenance: provenance ?? this.provenance,
    canonicalCategoryCode: canonicalCategoryCode ?? this.canonicalCategoryCode,
  );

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
