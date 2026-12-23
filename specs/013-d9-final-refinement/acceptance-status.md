# D9 Acceptance Status and D0–D9 Matrix

**Date:** 2026-12-23  
**Baseline:** accepted D8 checkpoint `dd2f1dd`  
**D9 status:** Accepted at the approved synthetic/session boundary. Production security gates, release approval and explicitly deferred requirements remain in force.

## D9 evidence

| Area | Result | Evidence / limitation |
| --- | --- | --- |
| Full Flutter tests | **Passed: 923 passed, 0 failed** | `cd apps/mobile && flutter test --no-pub`. This includes the former eight failures and the final pointer-driven Quick Actions swipe/tap regression. No assertions were removed, weakened or skipped. |
| Analyzer and formatting | **Passed** | `flutter analyze --no-pub`: no issues. `dart format --output=none --set-exit-if-changed` on all changed Dart files: no changes. `git diff --check`: clean. |
| Open-overlay appearance | **Passed** | Four overlay failures shared explicit open-time background colors that froze the old surface color. Removed those overrides from the shared modal and date/time picker paths so the captured theme can supply the live surface. Added the approved token-based `DatePickerThemeData`. `theme_overlay_test.dart`: 8 passed, including Care Kit, Care Preferences, Cycle record and date picker theme changes. |
| Planning task deadline | **Passed** | The date-picker return left the lazy deadline field outside the test viewport. The fixture now scrolls the actual editor to the deadline field before asserting the advisory. Focused task organization test passed; product validation was unchanged. |
| Prerequisite readiness | **Passed** | The sheet control was below a clipped 640 dp fixture viewport. Corrected the test viewport to the supported 800 dp height. The reactive prerequisite and cycle-choice test passed; product behavior was unchanged. |
| Special Plan empty validation | **Passed** | Name/category feedback was inside lazy list content while Save stayed fixed in the footer. Moved the same validation messages into the persistent, scrollable footer. At 1.8 text scale with a simulated 300 dp keyboard inset, the regression asserts both messages remain reachable, the name field reports invalid validation semantics, and both feedback messages are live regions. The view inset is reset during teardown. |
| Quick Actions modal reachability | **Passed** | The root shell regression now uses real dock taps, a pointer-driven upward swipe inside the modal, asserts the lower action moves into the viewport, taps **Add an occasion**, verifies the canonical Occasions destination, uses visible Back navigation, and confirms the dock destination. Responsive suite passed. |
| Agenda fixture | **Passed** | The standalone fixture models returning-user app ownership and gives the action a reachable viewport. Production authentication behavior remains exercised in shell tests. |
| Integrated emulator runtime | **Passed at bounded scope** | Managed Flutter session rebuilt and launched normal Together on existing `emulator-5554`. Accessibility-tree inspection and actual ADB taps verified Quick Actions → Add an occasion → empty Occasions page → Back, and Today → Planning → Special Plan editor → empty submit feedback → cancel/back. No plan or occasion was created. Process remained running at Today. Calendar and notification permissions remained granted. No owner preference was changed. |
| Debug APK | **Passed** | `flutter build apk --debug --flavor together`; `apps/mobile/build/app/outputs/flutter-apk/app-together-debug.apk`. The managed Flutter debug app was launched on the emulator. |
| Release-mode APK | **Passed** | `flutter build apk --release --flavor together`; `apps/mobile/build/app/outputs/flutter-apk/app-together-release.apk` (78 MB). Uses existing development signing policy; this is not a production-signed release and was not distributed. |
| Generated registrants | **Passed** | Supported Flutter builds regenerated build outputs for both `togetherDebug` and `togetherRelease`. No stale `IntegrationTestPlugin` reference remains in generated app build sources. No integration-test runner was used on the owner emulator. |
| Data and security controls | **Preserved** | `dev.together.together` remained installed and running; no uninstall, clear-data, reset or destructive runner occurred. Permission state was read back as Calendar granted and POST_NOTIFICATIONS granted. `FLAG_SECURE` was not disabled. Appearance/calendar/lock preferences were not changed. Production persistence and normal notification delivery remain gated. |
| Visual inspection limitation | **Implemented / screenshot review unavailable** | No screenshot was captured because the approved `FLAG_SECURE` control must remain active. Light/dark, responsive, text-scaling, calendar/date, editor, dialog and sheet assertions ran in the full widget suite; emulator runtime was inspected through Android accessibility hierarchy and pointer interaction. |

## Failure resolution classification

1. **Theme overlays — source correction.** Four open surfaces used an explicit background color evaluated only when opened. Removing the static overrides lets Flutter’s captured live theme provide the sheet surface; the date picker now has an explicit theme derived from Together tokens. Original appearance assertions pass.
2. **Task deadline advisory — fixture correction.** The date selection completed, but the lazy deadline field needed to be brought into view before the test could inspect the advisory. The focused case and full suite pass.
3. **Prerequisite sheet — fixture correction.** The test viewport clipped a control in the supported sheet. The taller fixture exposes it; the original reactive/cycle-prevention assertions remain intact.
4. **Special Plan validation — UI correction.** Validation now appears in the persistent footer alongside the fixed actions, where both errors stay visible after empty submission.
5. **Quick Actions — interaction regression correction.** Tests now use actual taps and a real pointer swipe rather than calling shell callbacks directly. The lower action becomes reachable and opens its real destination; Back returns to the expected shell state.

All eight former failures are resolved. No test is skipped, suppressed or weakened.

## Consolidated D0–D9 matrix

| Milestone | Classification | Evidence / remaining limit |
| --- | --- | --- |
| D0 — Product foundations and architecture | **Accepted** | Existing D0 Spec Kit and product acceptance records. |
| D1 — Application shell and approved navigation | **Accepted** | Existing D1/M1 acceptance and integrated navigation checks. |
| D2 — Integrate existing functionality | **Accepted at documented scope** | Existing acceptance records; session and gated persistence boundaries retained. |
| D3 — Canonical data and lifecycle | **Accepted at synthetic/gated scope** | Accepted repository lifecycle, backup/restore and process-restart evidence; production gate remains closed. |
| D4 — Action capture/reflection | **Accepted** | C4 action-reflection evidence reused by D7/D9. |
| D5 — Calendar and scheduling | **Accepted at achievable scope; outstanding requirements retained** | Availability and synthetic native Calendar Provider workflow accepted. Holiday coverage beyond Solar Hijri 1405 and eventual production activation remain outstanding. |
| D6 — Care | **Accepted at achievable scope** | Accepted feature 008 and feature 010 activity-to-reminder integration. Planning eligibility remains deferred. |
| D7 — Today and Insights | **Accepted at achievable scope** | Today/Agenda completion does not falsely create a Recorded Action; cross-feature projections accepted. |
| D8 — Product readiness and settings | **Accepted at achievable scope** | C1/C2/C3 evidence reused; D8 feature 012 acceptance record remains authoritative. |
| D9 — Final refinement and integrated QA | **Accepted at synthetic/session scope** | Full regression clean, analyzer clean, debug and release-mode builds pass, changed runtime journeys verified on the existing emulator. Screenshot-only review remains unavailable under `FLAG_SECURE`. |

## Remaining requirements and limitations

- **Missing D9 functionality:** none identified in the approved independently achievable D9 scope.
- **Implemented but unverified:** screenshot-based manual inspection is unavailable while `FLAG_SECURE` remains enabled. The affected layouts and appearance transitions have automated widget coverage; runtime actions were checked via the Android accessibility tree and actual taps.
- **Mandatory security-gated:** production personal-data persistence and normal notification delivery remain disabled pending the existing mandatory security acceptance. D9 does not authorize activation.
- **Explicitly deferred / blocked:** holiday coverage beyond Solar Hijri 1405 pending licensed/verified data; SEC-008 upstream artifact provenance; Android system backup/data-transfer evidence; and physical-device authentication/Keystore verification. Their status is unchanged.
- **Release limitation:** the release-mode APK is a development-signed build artifact, not production signed, approved for release or publicly distributed. Release approval remains owner-reserved.
- **Owner decisions:** none required for this bounded D9 correction. Future production activation, physical-device intervention and public distribution remain owner decisions.

## Stop point

D9 is accepted at its approved synthetic/session boundary. Preserve all D0–D8 evidence and the outstanding security backlog. No D10 work, production activation or public distribution is started.
