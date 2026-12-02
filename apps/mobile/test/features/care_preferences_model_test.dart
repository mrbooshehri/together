import 'package:flutter_test/flutter_test.dart';
import 'package:together/features/care/care_preferences_model.dart';

void main() {
  test('expiration date is inclusive and expired entries remain countable', () {
    final preference = CarePreference(
      id: 'example',
      title: 'Example',
      category: PreferenceCategory.food,
      type: PreferenceType.like,
      context: PreferenceContext.anyTime,
      duration: PreferenceDuration.temporary,
      expiresOn: DateTime(2026, 12, 1),
      createdAt: DateTime(2026, 11, 1),
      updatedAt: DateTime(2026, 11, 1),
    );
    expect(preference.isExpired(DateTime(2026, 12, 1, 23, 59)), isFalse);
    expect(preference.isExpired(DateTime(2026, 12, 2)), isTrue);
    expect(activePreferenceCount([preference], DateTime(2026, 12, 1)), 1);
    expect(activePreferenceCount([preference], DateTime(2026, 12, 2)), 0);
  });
}
