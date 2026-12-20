# Initial decisions

## SEC-020 application access control — approved Option A (2026-12-20)

Supersedes the earlier future-control note below for the decision status. Together uses Android system strong biometric authentication with Android device-credential fallback for application-wide access protection. Application locking is optional, defaults to enabled, and retains that secure default when no saved preference exists. The user can choose an immediate lock on leaving the app or 30 seconds, 1, 5, 15, or 30 minutes of inactivity; one minute is the default. Disabling an enabled lock and changing its timeout require fresh Android system authentication. Preferences persist locally, but authentication success itself is process-local and never persisted. Background content concealment and Android `FLAG_SECURE` remain enabled regardless of the optional application lock. The app lock is separate from encrypted storage and does not alter production persistence or notification gates.

Earlier API 36 / 16 KB emulator evidence: owner-entered device-credential fallback succeeded through the real system `BiometricPrompt`; system-prompt cancellation returned to the lock screen. Cold launch and locked Quick Action taps remained protected, Back left the app for the launcher, and relaunch returned to the lock screen. Recents screenshots were black under `FLAG_SECURE`. In a later owner-confirmed emulator check, Manual Lock now, 60-second inactivity lock, and device-lock protection passed; these are owner-reported runtime results, not independently observed. The biometric service reported no eligible fingerprint, so biometric success and nonmatching-fingerprint failure could not be exercised. A deliberate failed credential attempt remains unverified. Physical-device behavior remains unverified; SEC-020 remains partial.

## Application-managed backup and restore — approved (2026-12-20)

Owner-approved policy: portable encrypted backups protected by a user-defined passphrase; offline operation with no cloud, account or recovery service; replacement restore only after validation and explicit confirmation. Implemented archive format `TGBK\r\n\x1a\n`, format version 1, reserved version flags, SQLCipher schema version and payload length in a fixed big-endian header. The payload is exported directly from SQLCipher into a passphrase-protected SQLCipher database using the pinned SQLCipher 4.21.0 built-in PBKDF2-HMAC-SHA512 derivation and authenticated page encryption. The device-bound Keystore key is never exported; restoring re-encrypts the validated archive under the destination's existing device key. The archive has no plaintext database staging file.

Restore is replacement-based. Format/schema, SQLCipher integrity, foundation marker and migrations validate before the current file is replaced. A retained encrypted prior file provides recovery if the process stops across the rename; it is removed only after the new database opens and validates. Cycle consent history and records are included, but Cycle tracking, estimates and visibility are restored as off/off/concealed. Android permissions, external calendar contents, notification state, appearance preferences and session-only records are not included. Snapshot restore can reintroduce a record deleted after the backup was made; the final confirmation discloses this. Automatic Android backup exclusions are unchanged and remain a separate verification requirement.

The production persistence gate remains closed, so user-facing Backup and Restore controls are visibly disabled until the mandatory persistence gate passes. The UI limits passphrases to 12–1,024 characters and archive files to 128 MiB. Synthetic API 36/16 KB emulator integration covers archive creation, different source/target device keys, plan/message identity and canonical links, wrong-passphrase/corrupt/unsupported archive rejection, pre-confirmation nonmutation, Cycle concealment, replacement and close/reopen durability. The startup recovery function passed a synthetic retained-file boundary check, but no process-kill was performed. Android system document-picker interaction and physical-device behavior remain unverified. This approval and test evidence do not close SEC-004, SEC-011 or any other production persistence gate.

Accepted: Flutter with native extensions where needed; offline-first with no backend or AI; deterministic explainable decision logic; local manual development and validation; design-first incremental UI; analytics describes recorded user behavior only.

Proposed: native read-only calendar integration, encrypted local persistence with platform-protected keys, rolling bounded notification scheduling, discreet notification content and localization separating calendar recurrence from display.

Still deferred: advanced recovery details beyond the separately approved manual portable backup, final name and language, product license, Android release minimum policy, reminder defaults and KPI targets. Visual tokens, typography and shell navigation were initially deferred, then approved and implemented in Stage 1/2 as documented in `docs/design/DESIGN_SYSTEM.md` and `docs/design/DESIGN_APPROVALS.md`.

Rejected: cloud synchronization without an explicit decision, tracking, automated external actions and remote CI/deployment infrastructure.

## Stage 2.2 architecture principles — approved, incrementally implemented

These ten architecture decisions remain approved. Their staged implementation and current boundaries are recorded below and in `DATA_MODEL.md`/`SYSTEM_ARCHITECTURE.md`; approval does not authorize real personal-data persistence while the security gates remain open.

1. **Shared application state and repositories:** application-level state and repository contracts should be shared rather than owned independently by each screen; current feature sessions remain in memory until migrated.
2. **One general activity library:** use one reusable activity-definition library, with contextual Care views rather than a competing Care-only activity-definition system.
3. **Definitions and history are distinct:** reusable activity definitions are not historical action records; logging an action is an explicit separate behavior.
4. **Partner preferences are shared:** preference data is a shared domain capability, with contextual presentation rather than duplicate preference stores.
5. **One scheduling query service:** scheduling queries should be shared across Today, Calendar and Agenda instead of duplicating schedule assembly.
6. **Analytics are derived:** analytics are calculated from explicit recorded actions and known outcomes; do not persist derived metrics without a justified need, and distinguish missing from zero.
7. **Sensitive local data is encrypted:** personal information is intended for an encrypted local database with a reviewed key lifecycle before production use.
8. **Migrate incrementally:** move existing features to shared state and repositories in stages, with verification at each boundary.
9. **Preserve the accepted UI and shell:** data-layer work must retain the approved application shell, navigation and accepted screen designs unless separately approved.
10. **Defer advanced Insights:** additional Insights pages and advanced analytics remain deferred while production data foundations are prioritized.

## Stage 3.1 technology decisions — approved

1. **Riverpod:** use `flutter_riverpod` with manually declared providers; do not add Riverpod code generation for the current scope.
2. **Drift:** conditionally approved for relational persistence. Stage 3.4.B selected the evaluated Drift baseline; production use remains gated on the security backlog.
3. **Encryption candidate:** Stage 3.1 evaluated SQLCipher first and SQLite3MultipleCiphers as an alternative. Stage 3.4.B supersedes this candidate order and records the selected baseline.
4. **Database key:** Stage 3.1 proposed platform secure storage. Stage 3.4.B supersedes that proposal with a native Kotlin Android Keystore envelope; Flutter Secure Storage is not selected for database keys.
5. **Appearance:** persist only non-sensitive appearance settings separately through `shared_preferences`.
6. **Backups:** disable automatic backups of personal data. A separately approved backup design would be required to change this.
7. **Key portability:** use device-bound encryption keys; do not silently migrate them to another device.
8. **Application access:** biometric application access control is a separate future control, not a feature supplied by database encryption or secure key storage.
9. **Deletion and recovery:** require explicit personal-data deletion and non-destructive recovery; missing or inaccessible keys must never trigger database deletion or reset.
10. **Delivery:** implement incrementally behind security gates; sensitive personal data cannot be persisted before the encryption, key lifecycle, backup and deletion gates pass.

The product is now **Android-only**. Flutter remains the application framework, with Kotlin for future Android-specific integrations. The existing iOS scaffold is retained but inactive and is not part of active development, release requirements or verification gates.

Riverpod and separate appearance storage are approved for Stage 3.2. Drift, SQLCipher/SQLite3MultipleCiphers and Android secure key storage remain gated by Stage 3.4 verification; encrypted persistence and secure key management are not implemented.

## Stage 3.2 — application state and appearance (implemented)

`flutter_riverpod` 3.5.0 and `shared_preferences` 2.5.6 resolved from the official pub.dev registry without authentication. Riverpod code generation was not added. `ProviderScope` now owns the application provider graph; the shell reads one `ApplicationSessions` instance containing the existing Agenda, Care, Cycle, inventory, preference, activity and goal session owners, the shared demo configuration/clock and the optional Insights demo fixture. The shell publishes session mutations by advancing a provider revision while retaining the same session objects. Page-local filters, selection, scroll, form and animation state remain widget-owned.

Only the non-sensitive appearance mode is stored through `SharedPreferencesAsync`. Missing or invalid values and read failures fall back to System; theme changes apply immediately, and write failures do not roll back the active theme or escape to the UI. Personal sessions, demo records, cycle consent and all other sensitive data remain memory-only. Android-specific platform plugin native-library alignment still requires later 16KB page-size verification.

Drift, SQLCipher/SQLite3MultipleCiphers and Android secure key storage remain gated by Stage 3.4 verification; encrypted persistence and secure key management are not implemented. `CareActivitySession` is not a general activity repository; Care preferences are not exposed through a shared preferences repository; Today/Calendar/Agenda do not use one production scheduling query service; and Insights has no production action logger/source. These remain Stage 3 integration goals, not delivered capabilities.

## Stage 3.3.B.1 — canonical data model decisions (approved)

The following canonical-model decisions were approved for design and staged implementation:

1. Activity snapshots exclude personal and preparation notes by default; separately entered action notes belong to recorded actions.
2. Corrections display the current effective record while prior versions remain internally retained and inspectable.
3. Consent events remain until explicit deletion; withdrawing consent, deleting Cycle history, and deleting all Cycle data are separate operations.
4. Nonexistent local scheduled times resolve to the first valid instant; repeated local times resolve to the earlier instant.
5. Goal progress includes eligible actions on or after goal creation only.
6. Activity categories and contexts use stable namespaced codes; definitions support multiple contexts, with any-time mutually exclusive from specific contexts.
7. Availability exceptions override recurring rules; unresolved unavailability wins, and missing information remains uncertain.
8. Reminder trigger strategy is separate from recurrence; recurrence supports once, daily, weekly, monthly, with monthly dates clamped to the last valid day.
9. Definition deletion preserves plan/action snapshots; reminder history remains unless explicitly deleted.
10. Records are retained until explicit deletion; encrypted manual export/backup is deferred.
11. The complete conceptual model is designed up front, while physical tables are introduced incrementally with each feature and its transactional needs.

These are approved decisions, not evidence that reminders, planning, availability, recorded actions, consent-event history, persistent storage, DST resolution, export, or deletion workflows have been implemented.

## Stage 3.3.C.1 — shared domain foundations (implemented)

The pure-Dart foundation now includes UUIDv4, UTC-microsecond instants, local dates/times, structurally validated timezone IDs, namespaced activity category/context codes, the shared `ActivityDefinition`, and versioned immutable `ActivitySnapshot`. Activity definitions remain owned by the existing session-only Care library through a compatibility adapter. No database or other canonical entity was implemented. `TimeZoneId` intentionally does not validate IANA rules or resolve daylight-saving transitions; those policy decisions remain for a future timezone-rules integration.

## Stage 3.3.C.2 — canonical domain contracts (implemented; no persistence)

The approved canonical architecture now has pure-Dart validation/lifecycle contracts for recorded actions and correction chains; occasions, plans, steps/dependencies and schedule revisions; reminder trigger strategies, recurrence, occurrences, delivery and corrected outcomes; shared partner preferences; cycle consent/settings/records/deletion scopes; inventory; availability; Calendar source configuration and transient event projections; saved ideas; and goal progress over effective actions. This implements domain contracts only. It does not implement session migration, repositories, serialization for every entity, physical tables, persistent personal data, notifications, Android calendar access, scheduling, or encryption.

Additional enforced boundaries: unknown legacy Cycle consent is retained but does not authorize processing; an expiring reminder context without an evaluation time is invalid; each occurrence has one effective outcome-correction chain; an unapproved required-step skip does not satisfy its prerequisite or plan completion; all-day external event projections do not invent times. DST behavior, occurrence generation, notification-ID allocation/reuse, durable idempotency and transactional guarantees remain deferred to their approved implementation gates.


## Stage 3.3.C.3 — serialization and migration readiness (implemented; no persistence)

Entity-specific schema-versioned JSON contracts now cover the approved canonical persistable values. Stable enum codes, explicit nullable values, original local action dates/time zones, immutable action snapshots, and unsupported-version preservation are required. No Drift/SQLite schema or repository is implied. Compatibility adapters require explicit source classification, exclude demo fixtures, and return missing-information results where legacy identity, timestamps, consent, action snapshots or reminder provenance is incomplete. They are never automatically run.

Cross-domain guardrails confirmed/added in C.3: each verified Cycle record retains the consent-event ID active at creation; later consent never attaches itself to unlinked legacy records. Required plan-step skipping must store explicit approval to satisfy a prerequisite; terminal plans reject material revisions. Overnight availability intervals include the evening and after-midnight segments. These pure-Dart rules do not provide persistence transactions or platform guarantees. See `DATA_MODEL.md` for incremental table bundles and the Stage 3.4 security handoff.

## Stage 3.4.B — encryption architecture selected (POC only)

Selected evaluated baseline: Drift 2.35.4 for database access and migrations, SQLCipher 4.21.0 with OpenSSL 4.1.1, locally compiled from publisher-signature-verified source archives, and a native Kotlin Android Keystore envelope for a random 256-bit database key. The locally built SQLCipher path was selected for source-to-output traceability after its signed source and disposable Android integration were evaluated; package-provided encrypted binaries did not provide the same accepted provenance basis, and SQLite3MultipleCiphers was not selected. The native envelope replaces the earlier Flutter Secure Storage proposal after the disposable failure investigation showed alias loss could trigger replacement behavior. Android private storage must be backup-excluded. Riverpod remains the application-level state owner. Do not use Flutter Secure Storage for database keys, package-provided encryption binaries, or SQLite3MultipleCiphers for this baseline. These version numbers describe the evaluated baseline, not a prohibition on future security updates; any update requires renewed compatibility, provenance and security review.

Stage 3.4.A is closed as an investigation and disposable POC phase. The POC exercised Drift/SQLCipher encryption, key-envelope failure handling and x86_64 runtime behavior at 4 KB and 16 KB page sizes. It is not a production storage implementation. Stage 3.4.A.3.R3.1 found that authenticated journal HMAC detects state edits but does not detect replay of an older valid journal. Current `KEY_READY` handling can lead to automatic database creation when the file is absent. This is a production blocker; initialization must fail closed on persisted ambiguous states. See `docs/development/SECURITY_BACKLOG.md` for acceptance criteria and ownership.

No sensitive personal data may be persisted until the pre-persistence backlog gates pass. Physical ARM64 runtime, actual Android backup/restore, current-protocol 16 KB initialization interruption, physical-device Keystore behavior and practical integrated verification remain open. Power-loss simulation, cross-machine reproducibility, advanced root-level rollback protection, key rotation and advanced recovery are explicitly deferred V1 hardening with documented residual risk; they are not claimed as passed.

## Git hosting and delivery policy

GitHub is used only to host and push Together source code. Do not use GitHub authentication for artifact verification, GitHub APIs, Actions, CI/CD, remote builds or remote tests. Local commits and normal pushes to the configured origin are authorized at reviewed checkpoints. Never force-push or commit secrets, personal data, keys, credentials, machine-specific configuration or disposable POC artifacts.

## Stage 3.5.F — repository acceptance record

No architectural decision changed during consolidated acceptance. Schema v5 and all approved repository adapters passed the scoped synthetic acceptance described in `ACCEPTANCE_CRITERIA.md`. The production persistence gate remains closed; no feature session migration or real personal-data write was performed. Appearance remains separate non-sensitive settings storage, Cycle settings remain with `CycleDataRepository`, and no generic Settings repository is introduced. Existing security backlog statuses remain authoritative.

## Stage 3.8.C.2 — canonical activity classification (approved)

One shared `ActivityDefinition` collection uses General purpose codes `activity.communication`, `activity.romance`, `activity.quality_time`, `activity.care`, `activity.surprises`, and `activity.occasion_preparation`. Optional specialized Care classification uses the existing five `care.*` codes and is valid only for General Care. New definitions require General classification. Existing category codes are preserved and remain unclassified at the General level unless already explicitly represented by an `activity.*` code; migration does not guess. The additive encrypted Drift schema-v6 migration adds the optional Care subtype and copies only exact recognized legacy Care codes. Activity snapshot serialization is version 2 and preserves both classifications at logging time while remaining backward-readable for version 1. Insights and Goals share one category-code resolver. This decision does not open the production persistence gate.

## R0 — approved redesign program target (approved direction; not implemented)

This approved product/navigation/presentation target applies to R0–R8, distinct from the M1 source baseline. Four permanent destinations remain Today, Calendar, Care and Insights. Planning and Your Space are independent retained secondary contexts. The detailed feature architecture, screen hierarchy and Back policy are maintained in `docs/development/DEVELOPMENT_PLAN.md`, `docs/architecture/NAVIGATION_AUDIT.md` and `docs/design/SCREEN_INVENTORY.md`.

Canonical ownership remains shared: contextual shortcuts do not create duplicate stores/repositories; About her must reuse/compatibly project existing partner-preference data after domain review; Planning stays in one Planning owner; Calendar sources are shared; Appearance keeps its existing non-sensitive source; Cycle remains Cycle-owned; Working Hours belongs to Availability. The production gate, SQLCipher, Keystore, consent and offline-first constraints remain unchanged.

Approved presentation direction: retain the existing palette as a starting point; use editorial pastel surfaces, adaptive pages/sheets/dialogs, shared fields, accessible Cancel/Save footers, content-first details, consistent filters/actions, sage controls, soft-red destructive/error states and a sage-charcoal dark theme with signature pastels. This does not finalize typography, icon family or tokens. The earlier dark Save button vs later pastel primary-button standard remains unresolved.

## R1.2 — shared component variants, ordinary Save color and Lucide icons (approved)

R1.2 supersedes the R0 Save-button uncertainty: ordinary primary/Save uses sage `#C5DECB` with dark foreground. Charcoal with white foreground is reserved for explicitly exceptional emphasis. Signature pastel contextual buttons retain dark foreground, including in dark appearance. Shared cards use Featured, Standard, Compact record and Inline supporting variants; standard light cards use the approved subtle shadow and dark cards rely on tonal separation. Standalone icon actions use a soft circular visual within a 48dp target. Overflow actions use the shared anchored menu and callers retain confirmation/lifecycle responsibility.

Lucide is the approved shared icon family. The R1.2 component layer exposes semantic `TogetherSymbol` mappings rather than coupling feature code to generated provider names. The selected upstream Flutter package is version 4.0.5 at commit `ad59c41b62fa5a23b49908043cb2150e2f4a233d`, vendored as a local path package for offline reproducibility after pub.dev returned HTTP 403. Only regular-weight icon data/font are included, with upstream package MIT and applicable Lucide ISC / Feather MIT notices retained. Exact source hashes and origin are recorded in `packages/lucide_icons_flutter/UPSTREAM.md`. No runtime network access or application persistence behavior is introduced.

### R1.2 revision — collection action presentation (approved)

Common record actions use a shared single-direction slidable card with an unchanged-width translating foreground and a continuous clipped tray. Full swipes reveal actions but do not invoke them. Direction is Automatic (left in LTR/right in RTL) or a physical left/right override, provided through a shareable in-memory configuration. Durable preference integration is deferred to Settings → Personalization. Each collection allows one revealed record; vertical scroll, outside tap, Android Back, route/removal and unavailable-record transitions close it. Named semantics actions and record-details alternatives preserve access when an action does not fit. Complex/workspace actions use bottom sheets; lightweight selectors may retain anchored menus; destructive operations remain confirmed. The revision is component/showcase/test/documentation scope and does not migrate feature collections. Dark neutral icon buttons gain a visible outline/fill separation and dark destructive menu/icon text uses the theme error foreground; light styling is preserved. The former record overflow showcase is superseded.

Unresolved and intentionally not decided in R0: active-dock reselection; Planning and Your Space re-entry details; exact per-record primary actions; details-to-edit replacement/restoration; compatibility/migration for About her fields beyond existing preferences; holiday dataset source/license/coverage/update policy; remaining production persistence security gates; deferred feature placement; and open-source license. R0 is the only active milestone; the target does not authorize R1 implementation.
