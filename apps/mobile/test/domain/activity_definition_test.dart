import 'package:flutter_test/flutter_test.dart';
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
}
