# Implementation Plan: Atomic Key-Envelope Interruption Acceptance

**Branch**: `004-atomic-envelope-interruption` | **Date**: 2026-12-21 | **Spec**: [spec.md](./spec.md)

## Summary

Assess only the outstanding SEC-002 Android interruption boundaries. Preserve C.3 evidence for interruption before bytes, during partial write before sync, and after descriptor sync. Determine whether descriptor sync itself and the internals of `AtomicFile.finishWrite` can be interrupted deterministically using the current platform API and isolated harness. Do not label adjacent-boundary termination as in-operation interruption. If exact boundaries cannot be exercised reliably, document the blocker, keep SEC-002 partial, and leave all gates closed.

## Technical Context

**Language/Version**: Kotlin on the existing Android application; no source changes planned absent a directly related reproducible defect.
**Primary Dependencies**: Existing Android `AtomicFile`, Android Keystore and SQLCipher implementation.
**Storage**: Isolated app-private synthetic namespace and per-test Keystore alias.
**Testing**: Existing instrumented test and process-restart harness; no repeat of accepted boundaries unless required to diagnose a new issue.
**Target Platform**: Existing API 36 x86_64 emulator with 16 KB runtime pages.
**Project Type**: Android-only Flutter application.
**Constraints**: Preserve installed emulator data, use synthetic data, do not add release-mode bypasses or runtime dependencies, and make no power-loss claim.
**Scale/Scope**: Two outstanding operation boundaries, reopen consistency and cleanup.

## Constitution Check

- One active deliverable: PASS; SEC-002 only.
- Existing architecture and security gates: PASS; reuse current storage paths and no policy changes.
- Proportional evidence and honest status: PASS; exact in-operation control is a prerequisite to claiming either boundary.
- Bounded convergence: PASS; one assessment and, only if a safe deterministic direct fix exists, one correction attempt.
- Physical-device and production gates: PASS; unchanged and out of scope.

## Research and Boundary Assessment

See [research.md](./research.md). Existing native test stages and the C.3 force-stop harness terminate before the operation or after it returns. They do not control execution while `FileDescriptor.sync()` or `AtomicFile.finishWrite()` is executing. A thrown exception before/after either call and an unfinished synced write are not equivalent evidence. The official Android API exposes `startWrite`, `finishWrite`, `failWrite` and `openRead`, but no supported callback or interruption hook inside descriptor synchronization or the internal commit/recovery steps.

## Design and Data

No product or storage design changes. The evidence model is the existing relationship between a wrapped key envelope, its Android Keystore alias and the encrypted database. Reopening must recover an envelope compatible with the database or fail closed without replacement. Synthetic markers only; cleanup covers database, SQLite sidecars, AtomicFile `.bak`/`.new` artifacts and the test alias.

No external contracts are introduced. [quickstart.md](./quickstart.md) records preserved evidence and the exact boundary limitation.

## Project Structure

```text
apps/mobile/android/app/src/main/kotlin/dev/together/together/storage/AndroidDatabaseKeyVault.kt
apps/mobile/android/app/src/androidTest/kotlin/dev/together/together/storage/DatabaseKeyEnvelopeInstrumentedTest.kt
apps/mobile/integration_test/storage/sqlcipher_domain_restart_app.dart
specs/004-atomic-envelope-interruption/
docs/development/SECURITY_BACKLOG.md
docs/development/DEVELOPMENT_PLAN.md
docs/development/PROGRESS.md
docs/development/HANDOVER.md
```

**Structure Decision**: Existing Android key-vault implementation and test harness remain authoritative. Changes in this deliverable are limited to specification/evidence and the four requested closeout documents because no deterministic in-operation test control point was found.

## Acceptance and Stop Point

The requested exact interruption checks are **not accepted** unless direct reproducible evidence exists. Current API/harness review establishes a blocker: no controlled interruption point inside the requested calls. Preserve the existing passed evidence, record both exact unresolved boundaries and the shortest next action (a separately reviewed test-only native fault/interruption mechanism capable of suspending execution inside those calls), retain SEC-002 as PARTIAL, and stop. No production gate changes.
