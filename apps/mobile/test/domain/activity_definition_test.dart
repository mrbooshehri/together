import 'package:flutter_test/flutter_test.dart';
import 'package:together/domain/activity_snapshot.dart';
import 'package:together/domain/insights_models.dart';
import 'package:together/domain/value_types.dart';

import '../support/activity_definition_builder.dart';

void main() {
  test('rejects blank identifiers and names', () {
    expect(() => UuidV4.parse(' '), throwsFormatException);
    expect(
      () => testActivityDefinition(id: 'flowers', name: '  '),
      throwsArgumentError,
    );
  });
  test('preserves a valid synthetic activity', () {
    final activity = testActivityDefinition(id: 'flowers', name: 'Buy flowers');
    expect(activity.id, isA<UuidV4>());
    expect(activity.name, 'Buy flowers');
  });

  test('general category codes remain distinct from legacy and Care codes', () {
    expect(ActivityGeneralCategory.values.map((value) => value.code), [
      'activity.communication',
      'activity.romance',
      'activity.quality_time',
      'activity.care',
      'activity.surprises',
      'activity.occasion_preparation',
    ]);
    expect(
      insightsCategoryFor(ActivityCategoryCode.activityRomance),
      InsightsCategory.romance,
    );
    expect(
      ActivityGeneralCategory.values.map(
        (category) => insightsCategoryFor(category.categoryCode),
      ),
      [
        InsightsCategory.communication,
        InsightsCategory.romance,
        InsightsCategory.qualityTime,
        InsightsCategory.care,
        InsightsCategory.surprises,
        InsightsCategory.occasionPreparation,
      ],
    );
    expect(
      insightsCategoryFor(ActivityCategoryCode.careComfort),
      InsightsCategory.care,
    );
  });

  test('legacy definitions remain unclassified and new snapshots retain both classifications', () {
    final legacy = testActivityDefinition(id: 'legacy', name: 'Bring tea')
        .copyWith(
          categoryCode: ActivityCategoryCode.relationshipQualityTime,
          clearCareCategoryCode: true,
        );
    expect(legacy.generalCategory, isNull);

    final classified = legacy.copyWith(
      categoryCode: ActivityCategoryCode.activityCare,
      careCategoryCode: ActivityCategoryCode.careComfort,
    );
    final snapshot = ActivitySnapshot.fromDefinition(classified);
    final restored = ActivitySnapshot.fromJson(snapshot.toJson());

    expect(restored.categoryCode, ActivityCategoryCode.activityCare);
    expect(restored.careCategoryCode, ActivityCategoryCode.careComfort);
    expect(snapshot.toJson(), isNot(contains('personalNotes')));
    expect(snapshot.toJson(), isNot(contains('preparationNotes')));
  });

  test(
    'version-one activity snapshots retain legacy codes without guessing',
    () {
      final legacySnapshot = ActivitySnapshot.fromJson({
        'formatVersion': 1,
        'activityName': 'Make tea',
        'categoryCode': 'care.comfort',
        'contextCodes': ['care.any_time'],
        'estimatedDurationMinutes': null,
        'requiresPreparation': false,
      });
      expect(legacySnapshot.categoryCode, ActivityCategoryCode.careComfort);
      expect(legacySnapshot.careCategoryCode, isNull);
    },
  );

  test('Care subtype is rejected for a non-Care General category', () {
    final activity = testActivityDefinition(id: 'invalid-care', name: 'Write');
    expect(
      () => activity.copyWith(
        categoryCode: ActivityCategoryCode.activityCommunication,
      ),
      throwsArgumentError,
    );
    expect(
      () => ActivitySnapshot(
        activityName: 'Write a note',
        categoryCode: ActivityCategoryCode.activityCommunication,
        careCategoryCode: ActivityCategoryCode.careComfort,
        contextCodes: [ActivityContextCode.anyTime],
        estimatedDurationMinutes: null,
        requiresPreparation: false,
      ),
      throwsArgumentError,
    );
  });
}
