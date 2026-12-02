import 'care_preferences_model.dart';

List<CarePreference> examplePreferences(DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  return [
    for (final (index, category, type, context, title, offset) in [
      (
        0,
        PreferenceCategory.food,
        PreferenceType.like,
        PreferenceContext.everyday,
        'Example favorite tea',
        null,
      ),
      (
        1,
        PreferenceCategory.comfort,
        PreferenceType.like,
        PreferenceContext.preparation,
        'Example quiet evening',
        10,
      ),
      (
        2,
        PreferenceCategory.practical,
        PreferenceType.dislike,
        PreferenceContext.recordedPeriod,
        'Example busy plans',
        -2,
      ),
      (
        3,
        PreferenceCategory.boundaries,
        PreferenceType.boundary,
        PreferenceContext.anyTime,
        'Example personal boundary',
        null,
      ),
    ])
      CarePreference(
        id: 'example-$index',
        title: title,
        category: category,
        type: type,
        context: context,
        duration: offset == null
            ? PreferenceDuration.untilChanged
            : PreferenceDuration.temporary,
        expiresOn: offset == null
            ? null
            : DateTime(today.year, today.month, today.day + offset),
        createdAt: today,
        updatedAt: today,
      ),
  ];
}
