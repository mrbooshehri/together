# Feature Specification: D9 Final Refinement and Integrated Quality Assurance

**Feature Branch**: `013-d9-final-refinement`  
**Created**: 2026-12-23  
**Status**: Accepted at the approved synthetic/session boundary; production activation, release approval and explicitly deferred requirements remain outside this acceptance.
**Input**: Complete D9 within the approved synthetic/session boundary, reusing D0–D8 evidence and preserving all mandatory security, physical-device, signing, privacy and release constraints.

## User stories

### User Story 1 — Establish a trustworthy regression baseline (P1)

As a maintainer, I can run the complete Flutter suite and analyzer, identify each failure by root cause, and resolve real regressions and invalid fixtures without weakening application security or test assertions.

### User Story 2 — Preserve approved design and interaction quality (P1)

As a user, the existing Together screens remain coherent across appearance modes, supported viewport sizes, text scaling, editors, overlays, navigation and approved calendar/date localization behavior.

### User Story 3 — Trust integrated application journeys (P1)

As a user, representative Today, Calendar, Planning, Care, Insights, Your Space and Settings journeys continue to project canonical state correctly and preserve consent, privacy and user-action boundaries.

### User Story 4 — Build and launch reproducible Android artifacts (P1)

As a maintainer, I can produce working debug and release-mode APKs with current generated registrants and verify the installed app on the existing emulator without losing owner data or settings.

## Functional requirements

- **FR-001**: D9 MUST run the complete Flutter test suite and analyzer and classify failures by root cause.
- **FR-002**: The known standalone Agenda widget fixture failures MUST be resolved where the fixture omits required app-shell ownership or first-run setup; production authentication and privacy MUST remain exercised where the application shell is mounted.
- **FR-003**: Other invalid test fixtures and genuine implementation regressions found by the baseline MUST be corrected without suppressing failures, loosening valid assertions or bypassing security.
- **FR-004**: Approved visual structure MUST be retained while checked across light and dark appearances, responsive widths, accessibility text scale, keyboard-compressed editors, dialogs/sheets, navigation and documented localization/date-system behavior.
- **FR-005**: Representative cross-feature flows MUST preserve canonical relationships and existing accepted D0–D8 behavior, reusing accepted evidence where no regression is indicated.
- **FR-006**: Debug and release-mode Android APK builds MUST complete through the supported Flutter build process and include current generated platform registrants. Release-mode verification MUST be distinguished from production signing or public distribution.
- **FR-007**: Runtime verification MUST use the existing emulator and data-preserving update only. Together, app data, permissions, lock/appearance/calendar settings, `FLAG_SECURE` and synthetic-data isolation MUST be preserved.
- **FR-008**: Production personal-data persistence and normal notification delivery MUST remain gated. Public release/distribution and production security gate activation are outside D9 authorization.
- **FR-009**: The closeout MUST provide a consolidated D0–D9 matrix separating accepted, implemented/unverified, missing, explicitly deferred, mandatory security-gated, physical-device, and owner-decision items.
- **FR-010**: Any unresolved test/build/runtime failure MUST state its evidence and exact blocker; a milestone MUST NOT be claimed accepted while an independently achievable acceptance failure remains.

## Boundaries

Use only synthetic/session data. Preserve accepted designs and security policies. Do not uninstall Together, clear app data, reset the emulator, disable `FLAG_SECURE`, use destructive test runners, alter supervisor behavior, reopen unrelated dependency provenance, waive physical-device requirements, activate production gates or publicly distribute artifacts. Do not introduce unapproved features.
