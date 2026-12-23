# D9 Acceptance Status and D0–D9 Matrix

**Date:** 2026-12-23  
**Baseline:** accepted D8 checkpoint `dd2f1dd`  
**D9 status:** In progress; **not accepted** because four independently achievable widget tests still fail. Production gates remain closed.

## D9 evidence

| Area | Result | Evidence / limitation |
| --- | --- | --- |
| Full Flutter tests | **Failed: 915 passed, 8 failed** | `cd apps/mobile && flutter test --no-pub`. Four failures are in `theme_overlay_test.dart` (Care Kit, Care Preferences, Cycle record and date picker do not follow a theme change while open); four more are `plan_task_management_test.dart` task organization (deadline warning expectation), `plan_task_management_test.dart` prerequisite readiness (sheet/scroll interaction), `planning_overview_page_test.dart` Special Plan empty-field validation feedback, and `responsive_test.dart` root action modal scroll/hit testing. No assertion was removed. |
| Analyzer | **Passed** | `cd apps/mobile && flutter analyze --no-pub`: no issues found. |
| Standalone Agenda fixture | **Resolved** | The Agenda test now models a returning user and uses a viewport in which the action is reachable. Focused Agenda suite passed; production lock behavior was not weakened. |
| Shared app test setup | **Implemented** | `test_authentication_platform.dart` models completed onboarding and enters the app only when the production gate is mounted. Other app-shell fixtures now follow the same setup. |
| Focused suite | **Partially passed** | Agenda, shell/accessibility and many page suites pass in the full run. The four named tests remain. Theme-overlay tests retain their original assertions; focused execution demonstrates four overlay theme propagation failures (Care Kit, Care Preferences, Cycle record and date picker) and is a real unresolved appearance regression. |
| Design/usability review | **Implemented / partially verified** | Full suite exercised responsive widths and scale fixtures, shell accessibility and design-system showcase. The theme-overlay issue is confirmed. Full manual visual review is not available because `FLAG_SECURE` is preserved; screenshots cannot expose app content. Keyboard-compressed editor and every secondary destination were not exhaustively reviewed in this deliverable. |
| Integrated application/runtime | **Verified at bounded scope** | Normal Together debug flavor was rebuilt, installed with `adb install -r`, and launched on the existing API 36 emulator. Existing package identity and granted Calendar/notification permission state remained. Previously accepted D0–D8 integrated evidence was reused. No destructive operation or test runner was used. |
| Debug APK | **Passed** | `flutter build apk --debug --flavor together`; `app-together-debug.apk`. |
| Release-mode APK | **Passed** | `flutter build apk --release --flavor together`; `app-together-release.apk`. This is a release-mode build using the repository's existing development signing policy, **not** a production-signed release. |
| Generated registrant | **Current** | Supported Flutter builds regenerated build outputs; normal app registrant contains its expected app plugins. No stale IntegrationTestPlugin was found in the normal app registrant. |
| Security and owner settings | **Preserved** | Production persistence and normal notification delivery remain gated. `FLAG_SECURE`, app data, lock and appearance preferences, Calendar source state and permissions were not changed. |

### Failure classification

1. **Planning task organization:** The test's selected deadline does not produce the expected plan-date advisory. The warning is implemented in the editor; either the dialog test setup does not apply the selected date or this path has a presentation regression. Exact blocker: the expectation is absent after the synthetic picker interaction; source validation was not altered.
2. **Prerequisite readiness:** The details/editor sheet and its nested scrolling leave the prerequisites expansion control outside the hit-testable viewport in the standalone page fixture. Exact blocker: the test taps the expansion tile while the modal sheet still intercepts the intended location; the cycle-prevention assertion remains unverified.
3. **Special Plan empty validation:** Saving an empty Special Plan in the real app-shell test does not expose the expected name/category error labels. The editor contains the validation strings and this route's validation feedback is unverified. No source behavior or assertion was changed.
4. **Root action modal:** “Log an action” remains beyond the viewport in the responsive shell test; the scroll fixture does not reveal it and dismissal assertion consequently sees the modal content. The test enters via dock callbacks to retain modal coverage; it does not establish that the dock tap target is reachable at this test viewport. Exact blocker: test scrollable/geometry and dock hit-target interaction for a root modal at 800×1600 logical pixels.
5. **Appearance overlays:** Four full-suite tests fail because open sheets/date-picker do not adopt a theme change made while the overlay is open. This is a confirmed appearance behavior gap, not a test fixture correction. No design assertions were weakened.

These are not accepted as harmless baseline failures. They block D9 acceptance. Further changes are deferred to a fresh bounded correction pass with focused diagnosis; no production gate or privacy constraint should be changed.

## Independent review

An independent read-only diff review found no security, permission or persistence bypass. It flagged callback-level dock entry in the responsive modal test; the test remains explicitly classified as callback-level coverage, and user tap reachability remains unverified. The review also confirmed that D9 must remain unaccepted while the failures remain.

## Consolidated D0–D9 matrix

| Milestone | Classification | Evidence / remaining limit |
| --- | --- | --- |
| D0 — Product foundations and architecture | **Accepted** | Existing D0 Spec Kit and product acceptance records. |
| D1 — Application shell and approved navigation | **Accepted** | Existing D1/M1 acceptance and integrated navigation checks. |
| D2 — Integrate existing functionality | **Accepted at documented scope** | Existing acceptance records; session and gated persistence boundaries retained. |
| D3 — Canonical data and lifecycle | **Accepted at synthetic/gated scope** | Accepted repository lifecycle, backup/restore and process-restart evidence; production gate remains closed. |
| D4 — Action capture/reflection | **Accepted** | C4 action-reflection evidence reused by D7/D9. |
| D5 — Calendar and scheduling | **Accepted at achievable scope** | Availability and synthetic native Calendar Provider workflow accepted. Holiday coverage beyond Solar Hijri 1405 remains outstanding. |
| D6 — Care | **Accepted at achievable scope** | Accepted feature 008 and feature 010 activity-to-reminder integration. Planning eligibility remains deferred. |
| D7 — Today and Insights | **Accepted at achievable scope** | Today/Agenda completion does not falsely create a Recorded Action; cross-feature projections accepted. |
| D8 — Product readiness and settings | **Accepted at achievable scope** | C1/C2/C3 evidence reused; D8 feature 012 acceptance record remains authoritative. |
| D9 — Final refinement and integrated QA | **Implemented, not accepted** | Builds and analyzer pass, but full suite and overlay-theme focused tests have the failures listed above; visual/runtime review is partial. |

## Other outstanding status

- **Missing / implemented but unverified:** the four failure paths above; open-overlay appearance propagation; complete manual visual review of all secondary destinations and keyboard-compressed editors.
- **Mandatory security-gated:** production personal-data persistence, normal notification delivery, and any feature depending on their activation. D9 did not activate them.
- **Deferred / blocked:** holiday licensing/coverage beyond Solar Hijri 1405, SEC-008 upstream artifact provenance, Android system backup behavior, and mandatory physical-device verification.
- **Owner decisions:** no new decision arose in this D9 pass. Production gate activation, physical-device intervention and public release remain owner-reserved.

## Stop point

D9 is not accepted and no D10 work is started. Preserve all D0–D8 evidence and the existing security backlog. Resume only with a bounded correction task for the concrete failures above.
