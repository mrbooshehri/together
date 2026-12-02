# Roadmap

Stage 2 is complete and ready for closure. Stage 3 begins with production data foundations, not further UI redesign. Roadmap entries describe sequencing and do not authorize implementation; each milestone still requires its approved scope and required decisions.

## Stage 2 — completed

The approved shell, Today, Calendar, Daily Agenda, Care Manager (including Cycle details/settings and the Care activity library), and Insights Overview are implemented in their accepted UI and session-functionality scopes. Stages 2.3.A–C corrected demo isolation, schedule consistency, and documentation discrepancies. Stages 2.4.A–G.2 delivered and refined shared selection controls, dropdowns, date fields/picker, overlay theme behavior, dock/FAB contrast, Calendar and Insights navigation, and the Care kit quantity control. Stage 2.5 records the final design baseline, limitations, and Stage 3 handover. See `ACCEPTANCE_CRITERIA.md`, `DESIGN_APPROVALS.md`, and `HANDOVER.md` for current validation records.

The latest executed full Flutter suite is 405 passing tests from the Stage 2.4.G.2 implementation/validation session on 2026-12-02; that run also reported a clean analyzer and formatting checks. The documentation-only Stage 2.5 does not claim a new Flutter run. Repository files remain untracked in this workspace, so Git diff-based checks cannot inspect their contents; the direct whitespace scan was clean.

## Stage 3 — Production Data Foundation (proposed sequence)

Security decisions and validation must precede persistence of sensitive personal information. The Stage 2.2 architecture principles remain approved, but technologies and implementations remain subject to Stage 3.1 verification and dedicated approval.

1. **3.1 — Technology and dependency verification:** verify candidate state, database, encryption, secure-key, migration, and platform options for maintenance, compatibility, license, privacy, and offline behavior. Riverpod, Drift, encrypted SQLite, and platform secure storage are proposals, not finalized dependencies.
2. **3.2 — Shared application state and dependency injection:** define shared ownership and construction boundaries for application state and repositories.
3. **3.3 — Persistent data model and migration strategy:** define versioned schemas, identifiers, relationships, date semantics, migrations, retention, export, and deletion behavior.
4. **3.4 — Encrypted local database and secure key management:** implement only after security and lifecycle decisions, including key generation, storage, rotation/recovery policy, backup exclusion, and failure handling.
5. **3.5 — Repository contracts and implementations:** connect domain/application interfaces to approved local storage while preserving offline behavior.
6. **3.6 — Incremental migration of existing session-backed features:** migrate feature-by-feature with compatibility and rollback boundaries; preserve the approved UI and shell.
7. **3.7 — Persistence, privacy, integrity and lifecycle verification:** test migrations, transactions, deletion, consent lifecycle, backup boundaries, privacy, and recovery on supported platforms.
8. **3.8 — Documentation and acceptance:** update architecture, security, operations, test evidence, and handover; close only against explicit acceptance criteria.

### Stage 3 deferred requirements

No production database or storage-backed repository implementation, encrypted storage or secure key lifecycle exists; the domain `ActivityRepository` contract has no production backing. Personal inventory, preferences, cycle data and consent, activities, schedules, Insights history, goals, and appearance selection are session-only. Native calendar access, production notification scheduling, planning/recommendation engines, and persistent action history remain unimplemented. Placeholder workflows remain for unbuilt destinations and actions. Advanced Insights pages and full goal management are deferred. See `BACKLOG.md`, `DATA_MODEL.md`, and `SYSTEM_ARCHITECTURE.md`.

## Stage 2.3 — historical acceptance

Stage 2.3.A–C completed. D01–D05 covered Today reminder evidence, debug-only demo configuration, normal-mode Calendar source isolation, Today/Agenda demo consistency, and the distinction between generic Care suggestions and actionable activities; D06–D07 corrected analytics and data-model documentation. The earlier note that Care segmented labels wrapped at 320 dp / 2× was resolved by Stage 2.4.A's adaptive shared segmented control. Profile/release demo flags still lack compiled-application verification. Renderer-width-zero and skipped-frame notices were seen in earlier startup logs; they were not reproduced as Flutter exceptions during Stage 2.4.G.2 runtime review.

## Phase 3 status

Phase 3.1 Today, 3.2 Calendar, 3.3 Daily Agenda, 3.4 Care, and 3.5.1 Insights are complete at their approved UI and session-calculation scope. Production data capabilities are proposed Stage 3 work, not delivered Phase 3 behavior.
