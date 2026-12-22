# Implementation Plan: Integrated Action Reflection

**Branch**: `[007-integrated-action-reflection]` | **Date**: 2026-12-22 | **Spec**: [spec.md](./spec.md)

## Summary

Verify the existing Activity Library → explicit Recorded Action → Today, History, Goals, Insights, and Reports workflow in the normal synthetic session. Existing providers and projections already share canonical action history. Add focused test/runtime coverage and correct only directly exposed test or application defects; no screen, repository, or architecture redesign is planned.

## Technical Context

**Language/Version**: Existing Together Flutter/Dart application and Android SDK host

**Primary Dependencies**: Existing Riverpod providers, app-scoped sessions, canonical activity/action/goal models, and calculators

**Storage**: Normal mode uses in-memory synthetic application sessions while `databasePersistenceGateProvider` remains closed; production persistence stays disabled

**Testing**: Focused host Flutter widget/provider tests, normal installed-app UI verification on the existing Android emulator, scoped analysis/format checks and managed runtime log review

**Target Platform**: Android only; existing emulator and SDK configuration

**Project Type**: Flutter mobile application

**Performance Goals**: Goal and reflection projections update after the committed session mutation and the next rendered frame, without creating duplicate action versions

**Constraints**: Preserve explicit action logging, canonical identity, immutable activity snapshots and correction history; keep plans/suggestions/Agenda completion separate; no relationship scores or guilt-based text; no new application runtime dependency or repository; preserve lock-disabled and Jalali settings; no app-data clear or AVD reset

**Scale/Scope**: One synthetic integrated workflow, one activity, one applicable goal, and one action correction/deletion. Existing user destinations and behaviors only.

## Constitution Check

- **One deliverable / bounded scope**: PASS — this C4 integrated action-reflection workflow only; stop before other C4 work.
- **Requirements and traceability**: PASS — traces to D7 and C4 in the authoritative remaining-work checklist, Stage 3.8.A/B acceptance, and the approved Insights/Recorded Actions architecture.
- **Existing architecture**: PASS — reuse canonical `ApplicationSessions`, Recorded Actions, goal providers and calculators; normal mode remains session-only.
- **Security/privacy**: PASS — synthetic data only; production persistence and notifications remain disabled; no consent, security, or personal-data policy changes.
- **Simplicity**: PASS — no new repository, runtime package, screen or navigation destination; test coverage targets the integrated acceptance journey.
- **Verification**: PASS — actual Android integration workflow and focused tests are required; application-lock and Jalali settings are read back without changing them.

## Current Implementation and Research Decisions

See [research.md](./research.md). Current-source review at baseline `2cdc236` found the approved capture, History, goal progress, Today, Insights and Reports connections already present. The key implementation question is whether one normal-shell workflow exercises and updates every destination correctly; historical backlog wording is not used as evidence of a current defect.

## Design References

- [Data model](./data-model.md) records the existing canonical entities and invariants only; no new entity or persistence is introduced.
- [Quickstart](./quickstart.md) defines the normal-mode synthetic workflow and expected projections.
- No external interface contract is added; this is an internal app workflow using existing providers and destinations.

## Project Structure

```text
apps/mobile/lib/app/app_shell.dart
apps/mobile/lib/features/care/care_activities_page.dart
apps/mobile/lib/features/care/care_activity_form.dart
apps/mobile/lib/features/insights/recorded_actions_page.dart
apps/mobile/lib/features/insights/recorded_action_providers.dart
apps/mobile/lib/features/insights/personal_goals_page.dart
apps/mobile/lib/features/insights/insights_page.dart
apps/mobile/lib/features/insights/insights_reports_page.dart
apps/mobile/lib/features/today/today_page.dart
apps/mobile/test/features/personal_goals_page_test.dart
```

**Structure Decision**: Keep product code in its existing feature owners. Use focused host tests and ordinary app UI for runtime acceptance. Do not run Android instrumentationion or integration runners against the owner's existing emulator; their install/cleanup can remove the application and its settings. Keep automation isolated on the host. Exercise the connected acceptance path through the already-installed normal application UI, and fix only an acceptance gap exposed by that flow.

## Bounded Risks and Decisions

- Normal session action history is available-empty before the first action; unavailable history is an error/unavailable source. Tests must model these states separately.
- Correction appends a canonical version; whole-chain deletion is explicit. Every view is expected to observe derived state from the same effective action history.
- The visible existing emulator must retain its installed package, app data, owner lock state and Jalali preference. Test commands must not uninstall/replace the package or clear state. It must not enable the production persistence gate.
- The normal `TogetherApp` startup may show the already-approved first-run orientation. The test can dismiss the orientation without changing personal session ownership.
- Stop after acceptance or after establishing a precise emulator/runtime blocker; allow one convergence review and one in-scope correction attempt.

## Complexity Tracking

No constitution violations, new app projects, repositories, runtime dependencies or product abstractions are proposed.

## Acceptance Review

One bounded convergence review found no missing product connection in the existing workflow. The focused host tests and installed-app synthetic workflow passed, including correction and whole-chain deletion. Android integration test runner use is prohibited on the owner emulator after the documented removal incident. No product application code or APK rebuild was needed. Owner preferences were read back without changes. This deliverable stops here.
