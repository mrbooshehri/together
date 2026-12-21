# Implementation Plan: Integrated Encrypted Data Lifecycle Acceptance

**Branch**: `feat/stage-3.3-c1-domain-foundations` | **Date**: 2026-12-21 | **Spec**: [spec.md](./spec.md)

## Summary

Close the emulator-verifiable integrated deletion, retention, integrity, process-restart, diagnostic-safety, and cleanup evidence for SEC-019 and the scoped synthetic-path evidence in SEC-005/006. Reuse the current repository implementations and synthetic process-restart harness. Add or correct only directly related verification behavior; do not activate production persistence or notifications.

## Technical Context

**Language/Version**: Existing Dart/Flutter application and Kotlin Android bridge; use the repository's configured toolchain.
**Primary Dependencies**: Existing Drift SQLCipher database, Android Keystore synthetic key-vault namespace, repository adapters, lifecycle coordinator, and integration-test harness; no dependency changes.
**Storage**: Isolated encrypted synthetic database and its namespace-owned sidecars/envelope/temp artifacts. Production personal-data storage remains disabled.
**Testing**: Existing integration tests plus the existing `sqlcipher_domain_restart_app.dart` process-phase harness on the existing Android emulator; focused repository suites only where they establish an uncovered rule or regression.
**Target Platform**: Existing Android API 36 x86_64 / 16 KB emulator for integrated SQLCipher/process/log verification.
**Project Type**: Existing Android-only Flutter application.
**Performance Goals**: No performance change. Every required synthetic lifecycle phase finishes and reports a typed, sanitized result.
**Constraints**: Synthetic data only; preserve encryption, authorization and consent; no uninstall, data clear, emulator reset, production gate opening, new application dependency, backup/restore rerun, notification work, or closure of unrelated security gates.
**Scale/Scope**: One test-only lifecycle namespace covering all 12 currently supported persistent repository areas and their approved ownership/deletion/retention boundaries.

## Constitution Check

- **Pass — scope**: One C2 integrated lifecycle acceptance deliverable. Existing repositories and accepted evidence are reused. No unrelated refactor or next package is started.
- **Pass — privacy/security**: Synthetic isolated data only. Existing SQLCipher and key-vault lifecycle remain in place. Normal app startup and production persistence remain gated. Consent and `FLAG_SECURE`/authentication policy are not changed.
- **Pass — verification**: High-risk deletion/recovery behavior receives direct repository assertions, referential-integrity checks, real process restart, relevant log inspection, and namespace cleanup. Existing accepted backup/restore evidence is not repeated.
- **Pass — stopping point**: One convergence assessment and one bounded correction per gap; stop after this evidence is recorded or a blocker is established. Do not start notification implementation or open production persistence.

## Dependencies and Blockers

- **Dependencies**: Existing API 36 / 16 KB emulator, approved SQLCipher source inputs, and the current synthetic test harness. Discover devices and environment dynamically; preserve the installed app and AVD data.
- **Blockers**: Physical-device/ARM64 verification, Android system backup/data-transfer execution, and production-path logging are not available under this bounded emulator deliverable. These remain separately tracked gates; they do not prevent synthetic lifecycle acceptance and must not be reported as passed.
- **Evidence boundary**: This work can update only the emulator/synthetic scope of SEC-005/006/019. It cannot change the production persistence gate or imply completion of SEC-002/004/008/009, other P0 requirements, or SEC-012/020.

## Design and Evidence Decisions

1. Extend the existing synthetic domain process harness instead of creating another storage architecture or persistent test subsystem.
2. Cross-reference the 12 repository areas with approved deletion/retention rules in [data-model.md](./data-model.md); do not infer new user-data policies from table structure.
3. Use repository-level success/failure states and synthetic sentinel records for assertions. Inspect relevant Android log buffers around the run; do not log record values, keys, envelope bytes, or passphrases.
4. Reuse the accepted backup/restore, migration, key-envelope, authentication, and previously passed focused repository evidence. No external storage, backup provider, or production app workflow is added.
5. Cleanup is constrained to the harness namespace. Any artifact inspection must leave other namespaces, the installed app, and its normal preferences untouched.

## Project Structure

```text
specs/002-integrated-data-lifecycle/
├── spec.md
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
└── tasks.md

apps/mobile/integration_test/storage/sqlcipher_domain_restart_app.dart
apps/mobile/integration_test/storage/sqlcipher_lifecycle_test.dart
apps/mobile/integration_test/storage/{activity_action,care_idea,goals_settings,message_treasury,scheduling_planning}_repositories_test.dart
apps/mobile/lib/storage/{activity_action,care_idea,message_treasury,personal_goal,scheduling_planning}_repositories.dart
apps/mobile/lib/storage/database_lifecycle.dart
apps/mobile/lib/storage/database_key_vault.dart
docs/development/{DEVELOPMENT_PLAN,SECURITY_BACKLOG,HANDOVER}.md
PROGRESS.md
```

**Structure Decision**: Verification and evidence additions stay in existing integration harnesses and repository tests. No application module, runtime dependency, public contract, schema migration, backup workflow, or production provider change is planned.

## Complexity Tracking

No constitution violations or new abstractions.
