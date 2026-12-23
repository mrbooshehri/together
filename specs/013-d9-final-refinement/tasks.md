# Tasks: D9 Final Refinement and Integrated Quality Assurance

## Phase 1: Regression baseline

- [x] T001 Run full Flutter tests and analyzer; record counts and classify each distinct root cause in `acceptance-status.md`.
- [x] T002 Correct the shared test harness so app-shell authentication/onboarding is exercised only when those production widgets are mounted.
- [x] T003 Correct standalone Agenda and adjacent page fixture setup without weakening application lock behavior.
- [x] T004 Correct all eight former failures. Shared overlay surfaces follow theme changes, deadline/prerequisite tests exercise reachable fields, Special Plan validation remains visible, and Quick Actions uses actual tap/swipe interaction coverage.
- [x] T005 Correct demonstrated source regressions and retain focused tests. No production authentication, persistence or notification behavior was bypassed; no assertions were suppressed.
- [x] T006 Rerun affected suites, full Flutter suite and analyzer. Final full suite: **923 passed, 0 failed**; `flutter analyze --no-pub`: no issues. The keyboard-inset test explicitly resets its simulated inset so subsequent cases remain isolated.

## Phase 2: Design and usability verification

- [x] T007 Review existing screen requirements, design references and focused coverage; record demonstrated appearance failures and accepted/deferred scope.
- [x] T008 Run affected appearance, responsive, text-scaling, keyboard, overlay, navigation, accessibility and calendar/localization checks. The final regression suite passes; screenshot-based visual inspection remains unavailable while `FLAG_SECURE` is preserved.

## Phase 3: Integrated application verification

- [x] T009 Reuse accepted D0–D8 evidence and verify Quick Actions and Special Plan runtime paths with real taps on the installed normal app; see acceptance status.
- [x] T010 Verify production gates remain closed and owner data/settings remain preserved on the existing emulator.

## Phase 4: Build verification

- [x] T011 Build normal Together debug and release-mode APKs through Flutter; confirm generated registrants are current.
- [x] T012 Verify package identity, existing installed app launch and permission state. Release-mode APK is not production-signed; no destructive runner or data cleanup was used.

## Phase 5: Consolidated acceptance and closeout

- [x] T013 Complete the D0–D9 matrix including gated, deferred, physical-device and owner-decision items.
- [x] T014 Update authoritative development/progress/acceptance/handover records with verified results and exact limitations.
- [x] T015 Fresh independent review found no blocking issues. D9 is accepted at synthetic/session scope; normal commit and push are the final closeout actions.
