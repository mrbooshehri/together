import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/demo_configuration.dart';

void main() {
  test('demo requests require a debug build', () {
    expect(
      DemoConfiguration.permits(debugBuild: true, requested: true),
      isTrue,
    );
    expect(
      DemoConfiguration.permits(debugBuild: false, requested: true),
      isFalse,
    );
    expect(
      DemoConfiguration.permits(debugBuild: true, requested: false),
      isFalse,
    );
  });
}
