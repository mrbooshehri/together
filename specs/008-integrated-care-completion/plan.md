# Implementation Plan: Integrated Care Completion

**Branch**: `[008-integrated-care-completion]` | **Date**: 2026-12-22 | **Spec**: [spec.md](./spec.md)

## Summary

Review and verify one synthetic Care workflow across Care Overview, Care Kit, About Her preferences, Care Activities, Cycle visibility gates and the canonical reminder manager. Existing code already appears to share inventory state, preference state and reminder definitions. Implement only a verified in-scope gap; otherwise preserve current implementation. No rebuild is needed without app code changes.

## Technical Context

**Language/Version**: Existing Together Flutter/Dart application and Android SDK

**Primary Dependencies**: Existing Care/session providers, canonical preference and reminder definitions, approved design system; no new dependencies

**Storage**: Normal mode is synthetic session-only while production persistence is gated

**Testing**: Safe focused host widget/domain/provider tests, normal installed app UI on the existing emulator, and managed runtime log review. Android integration runners are prohibited on the owner emulator by root `AGENTS.md`.

**Target Platform**: Android only; existing API 36 emulator and managed Flutter session

**Project Type**: Flutter mobile application

**Performance Goals**: Mutations update the existing Care Overview/Kit and shared reminder destination on the next rendered state without duplicate canonical records

**Constraints**: Preserve owner lock/calendar choices; keep production persistence and normal notification delivery disabled; use synthetic state; do not uninstall, clear app data or reset AVD; retain Cycle consent/concealment/withdrawal/deletion behavior; do not infer health or automatically create reminders; do not redesign screens or add repositories

**Scale/Scope**: One activity, explicit contextual preference, one inventory item and one user-authored reminder; use existing Cycle evidence where it already covers rules

## Constitution Check

- One deliverable, explicit acceptance and stopping point: PASS — integrated D6 Care workflow only.
- Traceability: PASS — D6/C4 and Stage 3.6 Care and reminder contracts; no competing roadmap.
- Existing architecture: PASS — reuse app-owned Care sessions, shared preference source, Care inventory and canonical scheduling manager.
- Privacy/security: PASS — synthetic data only; Cycle consent and concealment remain binding; persistence and delivery gates stay closed.
- Simplicity: PASS — no new repository, reminder collection, runtime package, screen or navigation destination.
- Verification/environment: PASS — focused host tests plus normal installed UI; preserve emulator data and owner preferences; no test runner that can uninstall Together.

## Current Implementation and Research Decisions

See [research.md](./research.md). At baseline `7757103`, Care Overview rendered `InventorySummary` from the same provider used by Care Kit, linked to the existing Care Activities and About Her destinations, and included the canonical RemindersPage entry. The contextual preference omission was reproduced through the app-shell routes. The root cause was confirmed: the generic `openActivityLibrary()` route supplied only `sessions.care.activities`, unlike Care → Activities, and therefore did not observe preferences from the app-owned `sessions.care`. Passing that same Care session into the existing Activity Library fixed the general route without creating storage. An integrated regression passes for preference creation through About her and detail presentation through both routes; normal installed-app verification passed. Existing matcher tests continue to exclude context mismatches, expired preferences and Cycle contexts without eligibility. Feature 008 is accepted at this bounded synthetic scope.

## Design References

- [Data model](./data-model.md) summarizes existing entities and privacy invariants; no new entities are introduced.
- [Quickstart](./quickstart.md) defines safe host and normal UI validation.
- No external interface contract is added.

## Project Structure

```text
apps/mobile/lib/features/care/care_page.dart
apps/mobile/lib/features/care/care_kit.dart
apps/mobile/lib/features/care/care_activities_page.dart
apps/mobile/lib/features/care/care_activity_details.dart
apps/mobile/lib/features/space/about_her_collection.dart
apps/mobile/lib/features/scheduling/reminders_page.dart
apps/mobile/test/features/care_overview_test.dart
apps/mobile/test/features/care_kit_test.dart
apps/mobile/test/features/care_activities_page_test.dart
apps/mobile/test/features/care_preferences_test.dart
apps/mobile/test/features/reminders_page_test.dart
```

**Structure Decision**: Preserve existing feature boundaries and UI entry points. Add no new architecture or runtime dependency. Tests or fixes should be limited to a directly observed acceptance gap.

## Acceptance Review

One bounded convergence review is allowed after focused host and runtime evidence. Correct only directly related defects once; stop when criteria pass or report the exact blocker. No broad convergence loop or unrelated component refinement.
