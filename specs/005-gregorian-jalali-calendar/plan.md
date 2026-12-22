# Implementation Plan: Gregorian and Jalali Calendar

**Branch**: `005-gregorian-jalali-calendar` | **Date**: 2026-12-21 | **Spec**: [spec.md](./spec.md)

## Summary

Add a non-sensitive Gregorian/Jalali display preference to the existing Calendar and map Jalali presentation and navigation back to existing canonical Gregorian date-only values. Keep Month and the approved 12-month annual overview, current sources/events, Agenda route, recurrence rules, date identities and 2020–2035 range. Correct the existing direct-calendar month navigation behavior so browsing a period does not overwrite the selected date. Use only synthetic records in tests and emulator acceptance.

## Technical Context

**Language/Version**: Existing Flutter/Dart application.
**Primary Dependencies**: Existing `intl`, `table_calendar`, Riverpod and `shared_preferences`; no dependency changes.
**Storage**: Canonical Calendar/Agenda records remain unchanged; only the non-sensitive system display preference is written through existing ordinary app preferences.
**Testing**: Focused pure-Dart conversion and preference tests; focused Calendar widget tests; existing scheduling/Agenda regression tests; actual API 36 x86_64 / 16 KB Android emulator runtime.
**Target Platform**: Android only.
**Project Type**: Flutter mobile application.
**Performance Goals**: Date conversion and view selection must stay synchronous and bounded to the 2020–2035 displayed range.
**Constraints**: No new runtime dependency, no recurrence/date identity migration, no holiday additions, no private external calendar reads, no production persistence or notification changes, preserve `FLAG_SECURE` and existing emulator data.
**Scale/Scope**: Calendar preference, Month and annual overview; two systems and existing date range; bounded read-only Android Calendar Provider discovery/projection acceptance using an isolated local synthetic fixture.

## Constitution Check

- One active deliverable and bounded scope: PASS — this is the Calendar sub-scope of D5; notification work is not activated.
- Product/data identity: PASS — convert only at presentation and route boundaries; canonical `DateTime` date-only and recurrence data remain authoritative.
- Architecture/design reuse: PASS — retain Calendar page, shared controls, existing period navigator, event models and Agenda callback.
- Privacy/security: PASS — synthetic test records only; no external private provider data; persistence and notification gates remain closed.
- Verification/closure: PASS — focused tests plus emulator installation and Month/Year/Agenda flow; stop after acceptance.

## Phase 0 — Research Decisions

See [research.md](./research.md). Use a small pure-Dart date conversion value/helper based on the Borkowski Jalaali conversion method, with attribution/license retained. It is not a package dependency. Existing `intl` remains responsible for Gregorian English labels and weekday labels; Jalali month names use a fixed English transliteration list. Weekday order and approved design stay unchanged. Display preference defaults to Gregorian and restores best-effort from existing non-sensitive preference storage.

## Phase 1 — Design

### Data and state

- A date in records, events, Agenda callbacks and recurrence stays a canonical Gregorian date-only value.
- `JalaliDate` is a validated display value (year/month/day), with conversion to/from Gregorian date-only values and valid month lengths.
- Calendar display preference is `gregorian` or `jalali`; missing/invalid values resolve to Gregorian. It never writes application records.
- A displayed Jalali month/year resolves to an inclusive/exclusive Gregorian range. The existing Gregorian boundaries remain authoritative; partial Jalali periods at the edges do not enable out-of-range dates.

### Touch points

```text
apps/mobile/lib/domain/jalali_calendar.dart
apps/mobile/lib/app/application_state.dart
apps/mobile/lib/features/calendar_page.dart
apps/mobile/lib/features/calendar/calendar_components.dart
apps/mobile/lib/features/calendar/calendar_month_view.dart
apps/mobile/lib/features/calendar/calendar_year_view.dart
apps/mobile/test/domain/jalali_calendar_test.dart
apps/mobile/test/app/calendar_display_settings_test.dart
apps/mobile/test/features/calendar_gregorian_jalali_test.dart
apps/mobile/assets/data/calendars/iran_holidays_1405.json (read-only verification fixture)
```

No external API contract, schema, repository, holiday asset or recurrence model changes. Existing shared date/range pickers are not redesigned or migrated; the shared conversion utility is reusable by date-selection code if already in this Calendar scope.

### D5 native Calendar Provider acceptance

Reuse the existing Android `CalendarContract` read bridge, source configuration owner and event projection. Do not query events for sources that are disabled or unavailable. The test-only fixture app used the documented local-calendar Provider mechanism with its own standard Calendar read/write permission; Together retained only read permission. The fixture tracked exact calendar/event IDs and deleted only records matching its synthetic identity. The owner confirmed disabled-by-default discovery, correct Calendar/Agenda dates, external source/read-only presentation, removal after disable and permission revocation, regrant with source disabled, and fixture cleanup. Together remained installed; the managed Flutter runner was already stopped and not restarted because it may own unsaved session-only state. No production persistence or notification behavior changed.

## Constitution Re-check

PASS after design: no new product surface or destination, no runtime dependency, no data ownership change, no security-gate change, and no unrelated C3 notification work. All acceptance is bounded to Calendar display/navigation and canonical Agenda matching.

## Stop Point

Stop when focused conversion/preference/Calendar tests pass, the accepted Gregorian/Jalali behavior remains preserved, native read-only Provider acceptance is verified with synthetic records, fixture cleanup is confirmed, and closeout evidence is recorded. Do not start D6 or change production gates. The remaining feature requirement is licensed holiday coverage beyond Solar Hijri 1405 (T013); it is deferred as an external source/license blocker.
