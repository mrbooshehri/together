# Roadmap

Stage 2 is complete and ready for closure. Together is Android-only; Flutter remains the app framework and Kotlin is used for future Android-specific integrations. The iOS scaffold is retained but inactive and is excluded from active release and validation requirements. Stage 3 begins with production data foundations, not further UI redesign. Roadmap entries describe sequencing and do not authorize implementation; each milestone still requires its approved scope and required decisions.

## Stage 2 — completed

The approved shell, Today, Calendar, Daily Agenda, Care Manager (including Cycle details/settings and the Care activity library), and Insights Overview are implemented in their accepted UI and session-functionality scopes. Stages 2.3.A–C corrected demo isolation, schedule consistency, and documentation discrepancies. Stages 2.4.A–G.2 delivered and refined shared selection controls, dropdowns, date fields/picker, overlay theme behavior, dock/FAB contrast, Calendar and Insights navigation, and the Care kit quantity control. Stage 2.5 records the final design baseline, limitations, and Stage 3 handover. See `ACCEPTANCE_CRITERIA.md`, `DESIGN_APPROVALS.md`, and `HANDOVER.md` for current validation records.

The latest Stage 2 validation remains 405 passing tests from the Stage 2.4.G.2 implementation/validation session on 2026-12-02. The repository was subsequently committed as a reviewed baseline (`51af37e`) and Android-only scope checkpoint (`2a9fed1`); project files are tracked, so Git diff checks are available. Stage 3.2 has its own current validation record below.

## Stage 3 — Production Data Foundation (proposed sequence)

Security decisions and validation must precede persistence of sensitive personal information. The Stage 2.2 and Stage 3.1 decisions are recorded in `docs/adr/DECISIONS.md`. Riverpod and separate appearance storage are approved; Drift remains conditional on encryption verification. Android is the only active platform, and 16KB native-library verification remains a release gate.

1. **3.1 — Technology and dependency verification:** completed as an evaluation; Riverpod was approved, Drift was conditionally approved, and SQLCipher/SQLite3MultipleCiphers were evaluated. Stage 3.4.B supersedes the original candidate order with the evaluated SQLCipher baseline; Android is the only active platform.
2. **3.2 — Shared application state, dependency injection, and Android debug/runtime acceptance — complete:** manual Riverpod providers own the existing shared sessions and injectable demo/clock configuration; only non-sensitive appearance mode is persisted with `shared_preferences`. Personal data remains session-only. Android debug APK assembly and no-demo managed-emulator verification completed with user-local development mirrors. This does not accept production persistence/security or validate official Google Maven retrieval; see the Stage 3.2 acceptance record.
3. **3.3 — Canonical data model and migration strategy:** accepted through Stage 3.3.C.3. The audit and approved design are recorded; pure-Dart entity/lifecycle contracts, versioned entity-specific serialization, non-writing compatibility mappings, cross-domain validation and a conceptual incremental schema readiness matrix are implemented/documented. No live session ownership moved. No domain tables, production domain repository, persistent personal data, notification/calendar integration, scheduler, DST resolver or durable idempotency was implemented. The C.3 foundation metadata table is physical; product schema remains conceptual and the personal-data persistence gate remains closed.
4. **3.4 — Encrypted local database and secure key management:** Stage 3.4.A closed as investigation and disposable POC; Stage 3.4.B selected the evaluated Drift 2.35.4, locally compiled SQLCipher 4.21.0/OpenSSL 4.1.1 and native Kotlin Android Keystore envelope architecture. C.1–C.3 implemented native build integration, key-envelope handling and an explicitly gated Drift foundation schema/lifecycle; C.4 accepted the tested replay and envelope-committed/database-absent process-interruption cases and fixed best-effort Dart key-buffer clearing. Foundation acceptance does not open the personal-data persistence gate. SEC-008 dependency integrity, ARM64 runtime, physical-device behavior, actual backup/restore and other applicable requirements remain in `SECURITY_BACKLOG.md`. Deferred power-loss, cross-machine reproducibility and advanced root-level rollback hardening remain deferred with stated residual risk. Evaluated versions require security review before updates.
5. **3.5 — Repository contracts and implementations:** Stage 3.5.A establishes storage-independent typed contracts and an access guard; no domain repository implementation or personal-data persistence is present. Follow the approved order:
   - **B:** Activities and recorded actions.
   - **C:** Preferences, Care and Ideas.
   - **D:** Reminders, Planning, Availability and calendar source configuration.
   - **E:** Goals and Settings.
   - **F:** Repository acceptance.
   Each phase adds only the required feature tables/adapters and must preserve the persistence gate and all applicable security requirements.
6. **3.6 — Incremental migration of existing session-backed features:** migrate feature-by-feature with compatibility and rollback boundaries; preserve the approved UI and shell.
7. **3.7 — Persistence, privacy, integrity and lifecycle verification:** test migrations, transactions, deletion, consent lifecycle, Android backup boundaries, privacy, key recovery and 16KB-page compatibility.
8. **3.8 — Documentation and acceptance:** update architecture, security, operations, test evidence, and handover; close only against explicit acceptance criteria.

### Stage 3 deferred requirements

No feature-table or storage-backed domain repository implementation exists. The encrypted foundation and Kotlin key-envelope lifecycle are implemented but remain behind a closed persistence gate. Personal inventory, preferences, cycle data and consent, activities, schedules, Insights history and goals remain session-only; Appearance mode is the only persistent setting and is non-sensitive. Native calendar access, production notification scheduling, planning/recommendation engines, and persistent action history remain unimplemented. Placeholder workflows remain for unbuilt destinations and actions. Advanced Insights pages and full goal management are deferred. See `BACKLOG.md`, `DATA_MODEL.md`, and `SYSTEM_ARCHITECTURE.md`.

The selected encryption architecture and completed C.1–C.4 foundation are not acceptance for real personal-data persistence or public release. C.4 verified tested envelope replay/mismatch and one current-protocol process interruption transition; it does not prevent general privileged rollback. Actual Android backup/restore, physical-device/ARM64 verification, dependency artifact integrity and other P0/P1 checks remain open. Deferred V1 hardening includes power-loss simulation, cross-machine reproducibility, advanced root-level rollback protection, key rotation and advanced recovery. Their residual risks and measurable gates are maintained in `docs/development/SECURITY_BACKLOG.md`.

## Stage 2.3 — historical acceptance

Stage 2.3.A–C completed. D01–D05 covered Today reminder evidence, debug-only demo configuration, normal-mode Calendar source isolation, Today/Agenda demo consistency, and the distinction between generic Care suggestions and actionable activities; D06–D07 corrected analytics and data-model documentation. The earlier note that Care segmented labels wrapped at 320 dp / 2× was resolved by Stage 2.4.A's adaptive shared segmented control. Profile/release demo flags still lack compiled-application verification. Renderer-width-zero and skipped-frame notices were seen in earlier startup logs; they were not reproduced as Flutter exceptions during Stage 2.4.G.2 runtime review.

## Phase 3 status

Phase 3.1 Today, 3.2 Calendar, 3.3 Daily Agenda, 3.4 Care, and 3.5.1 Insights are complete at their approved UI and session-calculation scope. Production data capabilities are proposed Stage 3 work, not delivered Phase 3 behavior.

## Stage 3.2 — shared application state (complete)

`ProviderScope` is established above the application shell. `ApplicationSessions` supplies one app-lifetime owner for the existing Agenda, Care and Insights session objects; the shell injects those same instances into feature pages. The shared Today/Agenda demo schedule preserves item identity and completion state. `DemoSettings` and the injectable clock are provided at the app boundary, while feature-local presentation state remains local. A monotonically increasing provider revision makes mutations reactive without replacing session identities.

Appearance defaults to System, restores a valid saved mode before constructing the themed MaterialApp, and writes only System/Light/Dark through the async settings storage abstraction. Missing, invalid and unreadable values safely use System. Writes are best effort, theme updates remain immediate, and storage errors are contained. All personal sessions remain non-persistent. Dependencies resolved: `flutter_riverpod` 3.5.0 and `shared_preferences` 2.5.6; no code generation, database or secure-storage package was added.

Stage 3.2 validation: official pub.dev resolution, 420 default tests, 18 focused state/shell tests, targeted demo tests, analysis and formatting passed. Android debug APK build and normal-mode managed launch have now succeeded with the user-local mirrors documented in `ACCEPTANCE_CRITERIA.md`. Runtime checks covered all four permanent destinations, the System/Light/Dark appearance choices across process relaunch, and a synthetic session-only Care preference. Startup emitted transient renderer-width-zero and skipped-frame notices but no reviewed Flutter exception or layout overflow. The mirror-assisted build is not official-source verification or production supply-chain approval. The Android preferences implementation includes transitive JNI code; 16KB memory-page runtime verification and all approved Stage 3.3 security/persistence gates remain outstanding. No iOS build or runtime validation is required or claimed.

### Stage 3.3.C.1 — shared domain foundations

At C.1 acceptance, the pure-Dart increment provided `UuidV4`, `UtcInstant`, `LocalDate`, `LocalTime`, structural `TimeZoneId`, namespaced activity category/context codes, canonical `ActivityDefinition`, and versioned immutable `ActivitySnapshot`. Existing Care library UI/session ownership remains in place through a focused taxonomy adapter. No new dependencies, database, persistence or sensitive-data storage were added. C.2 and C.3 are now complete as described above.
