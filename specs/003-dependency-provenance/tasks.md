# Tasks: Dependency Integrity and Provenance Acceptance

**Input**: Design documents from `specs/003-dependency-provenance/`.

**Prerequisites**: `plan.md`, `spec.md`, and `research.md`.

## Phase 1: Setup

- [X] T001 Reconcile the existing SEC-008 row, native SQLCipher/OpenSSL signature evidence, Pub lockfile, Android Gradle configuration, and current build inputs into a bounded artifact inventory.

## Phase 2: Foundational

- [X] T002 Record exact current Pub, Maven, Gradle wrapper, NDK, native source and generated artifact versions and acquisition sources without changing resolution configuration.

## Phase 3: User Story 1 — Verify exact locked dependency inputs (P1)

**Independent Test**: Each artifact has exact current and official upstream identity/bytes compared or is explicitly UNRESOLVED with a precise next action.

- [X] T003 Inventory all 101 locked hosted Pub artifacts and attempt one exact official archive-byte comparison; record the pub.dev archive timeout and mark every unverified package UNRESOLVED without retries.
- [X] T004 Enumerate the current 108-coordinate Gradle runtime graph; byte-compare available official Maven Central files and record Google Maven/Flutter source limitations in `specs/003-dependency-provenance/evidence.csv`.
- [X] T005 Review Gradle wrapper, NDK, Flutter, native source and generated-output evidence; preserve accepted SQLCipher/OpenSSL signature provenance and distinguish local traceability from independent publisher/build evidence in `evidence.csv` and `research.md`.
- [X] T006 Review the evidence table for exact versions, original sources, independent verification basis, and honest PASS/UNRESOLVED status; do not infer provenance from lock hashes, TLS alone, or cache contents.

## Phase 4: User Story 2 — Preserve gates and close with precise evidence (P1)

- [X] T007 Update `docs/development/SECURITY_BACKLOG.md`, `docs/development/DEVELOPMENT_PLAN.md`, `PROGRESS.md`, and `docs/development/HANDOVER.md` with the SEC-008 result and exact remaining actions.
- [X] T008 Run one bounded Spec Kit convergence review against the codebase and artifacts; append only directly required gaps if found and stop. F1 was identified and recorded as T009 below.

## Phase 5: Convergence

- [x] T009 Capture the offline AGP 9.1.0 and Kotlin Gradle Plugin 2.4.0 marker-root graph; record each exact resolved coordinate's evidence status and shortest next action in `settings-plugin-graph.csv`. The isolated graph has 112 unique coordinates: 8 reuse exact official byte-match evidence already in `evidence.csv`; 104 remain UNRESOLVED because this offline run used local cache metadata/artifacts only. The real project `--info` output confirms the same two requested marker IDs/versions, while its ordinary `buildEnvironment` task reports no settings-plugin classpath. This is graph evidence, not independent upstream provenance or proof of artifact publisher identity. SEC-008 stays OPEN.

## Dependencies and stopping point

- T001 → T002 → T003/T004/T005 → T006 → T007 → T008 → T009. Upstream checks may run independently after the inventory is fixed, but no failed endpoint is retried.
- Stop after SEC-008 evidence closeout or exact blocker report. Do not reopen C1/C2 lifecycle verification, start C3, accept residual risk, or activate production persistence.
