# Tasks: D9 Final Refinement and Integrated Quality Assurance

## Phase 1: Regression baseline

- [x] T001 Run full Flutter tests and analyzer; record counts and classify each distinct root cause in `acceptance-status.md`.
- [x] T002 Correct the shared test harness so app-shell authentication/onboarding is exercised only when those production widgets are mounted.
- [x] T003 Correct standalone Agenda and adjacent page fixture setup without weakening application lock behavior.
- [ ] T004 Correct remaining failures. The full suite has eight failures: four theme propagation behaviors and four planning/shell test paths. No assertions were suppressed.
- [ ] T005 Correct any reproduced source regressions identified by targeted failure isolation and add or retain focused tests in the relevant `apps/mobile/lib/` and `apps/mobile/test/` files.
- [x] T006 Rerun affected suites, the full Flutter suite and analyzer; record exact results. Full suite reports 915 passed / 8 failed; analyzer passes. Four overlay assertions fail alongside four planning/shell tests.

## Phase 2: Design and usability verification

- [x] T007 Review existing screen requirements, design references and focused coverage; record demonstrated appearance failures and accepted/deferred scope.
- [x] T008 Run affected appearance, responsive, text-scaling, keyboard, overlay, navigation, accessibility and calendar/localization checks. Four overlay-theme regressions remain; no assertion changes conceal them.

## Phase 3: Integrated application verification

- [x] T009 Reuse accepted D0–D8 evidence and verify bounded normal-app runtime/update behavior with synthetic/session data; see acceptance status.
- [x] T010 Verify production gates remain closed and owner data/settings remain preserved on the existing emulator.

## Phase 4: Build verification

- [x] T011 Build normal Together debug and release-mode APKs through Flutter; confirm generated registrants are current.
- [x] T012 Verify package identity and data-preserving install/launch; existing permission and app settings were preserved. Release-mode APK is not production-signed.

## Phase 5: Consolidated acceptance and closeout

- [x] T013 Complete the D0–D9 matrix including gated, deferred, physical-device and owner-decision items.
- [x] T014 Update authoritative development/progress/acceptance/handover records with verified results and exact limitations.
- [ ] T015 Independent review and normal commit/push pending. D9 acceptance remains blocked by unresolved failures.
