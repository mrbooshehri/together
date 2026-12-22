# Tasks: Gregorian and Jalali Calendar

**Input**: [spec.md](./spec.md), [plan.md](./plan.md), [research.md](./research.md), [data-model.md](./data-model.md)

## Phase 1: Conversion and preference

- [X] T001 [US1/US3] Add focused boundary, round-trip, month-length, leap-year, Nowruz and existing holiday-pair tests in `apps/mobile/test/domain/jalali_calendar_test.dart`.
- [X] T002 [US1/US3] Implement validated Jalali date conversion and English month labels in `apps/mobile/lib/domain/jalali_calendar.dart`; include required attribution/license.
- [X] T003 [US1] Add best-effort persisted display-system preference using the existing non-sensitive preference pattern in `apps/mobile/lib/app/application_state.dart` and focused tests in `apps/mobile/test/app/calendar_display_settings_test.dart`.

## Phase 2: Calendar Month and Year navigation

- [X] T004 [US1] Add the accessible Gregorian/Jalali choice to existing Calendar mode controls in `apps/mobile/lib/features/calendar/calendar_components.dart`.
- [X] T005 [US1/US3] Render Jalali Month date cells and labels with correct valid dates and existing design tokens in `apps/mobile/lib/features/calendar/calendar_month_view.dart`; preserve the Gregorian view and Monday-first approved grid.
- [X] T006 [US1/US3] Render the existing 12-month annual overview in either calendar system, respecting partial periods at bounds, in `apps/mobile/lib/features/calendar/calendar_year_view.dart`.
- [X] T007 [US1/US2] Integrate the preference, date-system navigation and bounded period ranges in `apps/mobile/lib/features/calendar_page.dart`; preserve the selected canonical date when browsing or switching systems.
- [X] T008 [US2] Verify both-system Agenda routing and unchanged synthetic plan/occasion identities in `apps/mobile/test/features/calendar_gregorian_jalali_test.dart`.

## Phase 3: Verification and closeout

- [X] T009 [US1/US2/US3] Run focused conversion/preference/Calendar tests, relevant Calendar/Agenda regressions, formatting and analysis; resolve only in-scope failures.
- [X] T010 [US1/US2/US3] Build and install the debug APK on the existing visible Android emulator; verify both systems, Month/Year navigation, Nowruz/leap boundary, matching Agenda entries and preference after process restart without clearing installed data or enabling Calendar Provider access.
- [X] T011 [US1/US2/US3] Inspect runtime logs, preserve screenshot security, record actual evidence, update the D5 remaining-work checklist, `PROGRESS.md` and `HANDOVER.md`, and retain the installable APK artifact.

## Dependency order and stopping point

T001 precedes T002. T003 is required before Calendar integration. T004–T007 implement the user surface and canonical mapping; T008 verifies event identity. T009–T011 establish acceptance and record closeout. Stop after Calendar acceptance; do not activate notification implementation.

## Phase 4: Convergence

- [X] T012 [US1/US2/US3] After Android authentication is available, reopen Calendar following a data-preserving process restart, verify the saved Jalali preference and Month/Year behavior, inspect logs, and finish emulator acceptance evidence and closeout per T010–T011 (completed in owner-reported persistence regression follow-up; lock remains disabled).
- [ ] T013 Verify the next supported licensed holiday-data period beyond Solar Hijri 1405 against the existing approved source; add only source-verified dates and boundary tests, or record the exact source/license blocker. Preserve attribution and do not infer/copy unlicensed dates.
