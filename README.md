# Together

Together is a private, offline-first relationship attentiveness application: remember, plan, act, record and reflect. It supports genuine human initiative, not partner monitoring or automated communication. Romance, care, planning and personal behavior analytics are product pillars; consent-based menstrual care is optional and user-controlled.

Stage 2 is complete: the approved shell and Today, Calendar, Daily Agenda, Care and Insights Overview UI are implemented, including secondary Care and Cycle pages. These features currently use session-only state and synthetic fixtures behind debug-only demo flags. The Insights calculator is implemented, but normal mode has no production action-history source. A domain `ActivityRepository` contract exists, but there are no storage-backed repository implementations, durable personal data, encryption/key lifecycle, native calendar integration or notification scheduler. Stage 3 — Production Data Foundation is proposed; see [roadmap](docs/product/ROADMAP.md) and [handover](docs/development/HANDOVER.md). A layered design keeps domain rules independent from Flutter and platform APIs. No backend, account, tracking, advertising or application network access is planned. Use synthetic data only.

## Local development

Install stable Flutter and Dart, an Android SDK for Android, and macOS/Xcode for iOS. In `apps/mobile` run:

```sh
flutter pub get
flutter run
flutter analyze
flutter test
dart format --output=none --set-exit-if-changed .
flutter build apk --debug
```

Use `flutter build ios --simulator` on a supported Mac. Offline dependency resolution is possible with `flutter pub get --offline` when the cache is populated. See [setup](docs/development/SETUP.md) and [testing](docs/development/TESTING.md). No CI or automated release is configured.

Read [contributing](CONTRIBUTING.md), [privacy](PRIVACY.md), and [agent instructions](AGENTS.md). License selection remains open: no open-source license has been granted. Production UI needs an externally approved concept and a dedicated prompt.

## Development design showcase

Normal startup displays the application shell. Launch the development-only showcase with `flutter run -d emulator-5554 --dart-define=SHOW_DESIGN_SYSTEM=true` (stop the managed session before starting an alternative run). Use the section pills and theme toggle to inspect synthetic examples. The showcase preview is not a production dashboard. See [design system](docs/design/DESIGN_SYSTEM.md).
