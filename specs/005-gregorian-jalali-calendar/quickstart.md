# Gregorian/Jalali Calendar Validation

## Focused automated checks

From `apps/mobile`:

```bash
flutter test test/domain/jalali_calendar_test.dart test/app/calendar_display_settings_test.dart test/features/calendar_gregorian_jalali_test.dart
flutter analyze
dart format --output=none --set-exit-if-changed lib/domain/jalali_calendar.dart lib/app/application_state.dart lib/features/calendar_page.dart lib/features/calendar/calendar_components.dart lib/features/calendar/calendar_month_view.dart lib/features/calendar/calendar_year_view.dart test/domain/jalali_calendar_test.dart test/app/calendar_display_settings_test.dart test/features/calendar_gregorian_jalali_test.dart
```

Check canonical date round trips, range edges, Nowruz, leap/common Esfand, all existing 1405 holiday date pairs, preference restoration/failure, event markers and Agenda identity.

## Android emulator

Reuse the visible configured emulator and managed `scripts/flutter-dev` session. Do not grant Calendar Provider permission or use device calendar records. Build/install the debug APK with the existing cached dependencies using `flutter build apk --debug --no-pub` and `adb install -r` (never use an install command that uninstalls first). In the live app, switch Gregorian/Jalali, navigate Month and Year, select one synthetic plan/occasion date, and confirm the same Agenda records/date. Force-stop/relaunch the app without clearing package data and confirm the preference restores. Keep `FLAG_SECURE`; inspect synthetic UI by live hierarchy/integration evidence and report screenshot limitations if the secure window blocks capture. Inspect managed runtime logs and leave the emulator visible.

Keep production personal-data persistence and notifications disabled. Do not edit the holiday JSON or access private external calendar records. Deliver the resulting installable debug APK from `build/app/outputs/flutter-apk/app-debug.apk`.

## D5 native Calendar Provider acceptance

The earlier Gregorian/Jalali runtime acceptance is preserved. This owner-authorized follow-up used only a synthetic Provider fixture and standard Android permission flows. Acceptance completed on 2026-12-23.

The separate fixture was built with `./gradlew :calendarFixture:assembleDebug`, package identity `dev.together.syntheticcalendarfixture` was verified, and only that package was installed with `adb install -r`. Its standard Android Calendar read/write permission was isolated to the fixture; it created a local `Together Synthetic Calendar` and two fabricated events: a timed event on 2026-12-25 10:00–11:00 local and an all-day event on 2026-12-26. It tracked exact IDs and cleanup matched only those IDs and the fixture calendar identity. No Provider rows were inserted, queried or deleted with shell identity, and no account was connected.

Owner-observed result: Together discovered the source disabled; after enabling only it, each event appeared on its correct Calendar and selected-day Agenda date with source identity and no edit/delete controls. Disabling removed both projected events. Permission revocation cleared the projection; regrant through Together’s standard dialog left the source disabled or awaiting review. The owner used the fixture app’s cleanup action to delete its tracked calendar/events. Together’s package, permissions and process were preserved. The managed Flutter runner was already stopped and not restarted because it may own unsaved session-only state. `FLAG_SECURE`, other owner settings and production gates were preserved.
