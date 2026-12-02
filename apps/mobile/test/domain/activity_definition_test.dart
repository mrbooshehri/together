import 'package:flutter_test/flutter_test.dart';
import 'package:together/domain/activity_definition.dart';

void main() {
  test('rejects blank identifiers and names', () {
    expect(
      () => ActivityDefinition(id: ' ', name: 'Flowers'),
      throwsArgumentError,
    );
    expect(
      () => ActivityDefinition(id: 'flowers', name: '  '),
      throwsArgumentError,
    );
  });
  test('preserves a valid synthetic activity', () {
    final activity = ActivityDefinition(id: 'flowers', name: 'Buy flowers');
    expect(activity.id, 'flowers');
    expect(activity.name, 'Buy flowers');
  });
}
