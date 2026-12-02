# Dependency decisions

Current direct dependencies (see `apps/mobile/pubspec.yaml` and `pubspec.lock`): Flutter SDK and `flutter_localizations`; `intl` (resolved to 0.20.3); and `table_calendar` (constraint `^3.3.0`) for the implemented Calendar UI. Dev dependencies are Flutter's `flutter_test` and `flutter_lints` (`^6.0.0`). Flutter SDK packages are BSD licensed; third-party package license details are package-specific (`table_calendar` is MIT per ADR 16). Transitive dependencies are recorded by pub. Flutter pins its compatible intl version. Flutter 3.47.7 / Dart 3.13.5 are the environment used for initialization, not a decision about long-term minimum support.

The active target is Android-only. Retain the iOS project scaffold without maintaining or validating it. Kotlin is the language for future Android-specific native integrations. Do not treat iOS platform compatibility as a release or acceptance requirement.

Stage 3.1 approved `flutter_riverpod` with manually declared providers and `shared_preferences` for non-sensitive appearance only. Stage 3.2 records their actual resolved versions after dependency resolution. Drift is conditionally approved pending encryption verification; SQLCipher is the first candidate and SQLite3MultipleCiphers the alternative. Database, native encryption and Android secure-storage dependencies remain gated for later stages. No code generation is approved for Riverpod.

No application network dependency is intentionally added. Flutter's development tooling may use network access; it is not a production application feature. Automatic personal-data backups are approved to remain disabled. Backup exclusions have not yet been implemented because no personal data is persisted.
