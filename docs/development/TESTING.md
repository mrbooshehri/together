# Local testing

From apps/mobile run `flutter pub get`, `dart format --output=none --set-exit-if-changed .`, `flutter analyze`, and `flutter test`. If the package registry is inaccessible and the cache is populated, use `flutter pub get --offline`. Use synthetic fixtures and injectable clocks/randomness when features need them. Add unit, widget, integration and scenario tests alongside real functionality, including migrations and idempotency. Android and iOS device testing remains necessary for platform behavior.
