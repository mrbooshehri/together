# Security backlog

## Scope and threat model

Stage 3.4.B selected an evaluated architecture; it did not implement production persistence. Personal records remain session-only. The target is an offline-first Android application with a local encrypted database, a device-bound database key protected by a native Kotlin Android Keystore envelope, and automatic personal-data backups disabled. There is no backend, cloud sync, telemetry, remote testing or automatic external communication.

V1 is intended to protect encrypted files at rest when the app is not actively using them and the device Keystore remains available. Encryption does not protect data from a compromised or unlocked OS, a rooted device with access to the running process, key material in process memory, screenshots, malicious accessibility services or platform vulnerabilities. No forensic-erasure guarantee is made. Loss or invalidation of the device-bound key can make local data permanently unreadable. The app must preserve encrypted files and fail closed rather than replacing keys, falling back to plaintext or silently creating an empty database.

The selected evaluated baseline is Drift 2.35.4, SQLCipher 4.21.0 with OpenSSL 4.1.1 built locally from publisher-signature-verified source, and a native Kotlin Android Keystore envelope around a random 256-bit database key. Riverpod owns application-level state. These versions are evaluation baselines, not permanent update prohibitions. Flutter Secure Storage is not selected for database keys; SQLite3MultipleCiphers and package-provided encryption binaries are not selected. No physical schema, production repository, production key lifecycle or sensitive-data persistence has been implemented.

The Stage 3.4.A evidence came from disposable synthetic POCs outside the repository. x86_64 runtime and Drift/SQLCipher behavior were exercised on 4 KB and 16 KB environments. Tests covered key-envelope fault cases, alias loss, database integrity, wrong keys/settings, process termination during transactions, WAL/checkpoint behavior, corruption copies and limited synthetic marker scans. These results do not prove complete confidentiality, power-loss durability, replay resistance, actual backup/restore behavior, ARM64 runtime, physical-device Keystore behavior or cross-machine reproducibility. Disposable evidence is intentionally not committed.

## Status definitions

- **BLOCKED** — a known issue or missing prerequisite prevents acceptance.
- **OPEN** — implementation or verification is still required.
- **DEFERRED** — explicitly deferred V1 hardening; residual risk remains and must not be described as passed.

“Stage 3.4.C” below is a proposed future implementation stage requiring its own approved scope. No Stage 3.4.C work is authorized by this backlog.

## Requirements

| ID | Priority | Responsible stage | Status | Acceptance criteria |
|---|---|---|---|---|
| SEC-001 | P0, before any personal-data write | Stage 3.4.C | **BLOCKED** | Persisted ambiguous initialization states fail closed. Replaying a valid older `KEY_READY` journal/envelope with the database present or absent must not replace a key, downgrade state silently, or create an empty database. Preserve artifacts and require explicit, reviewed recovery. Test replayed envelope/journal combinations and missing/inconsistent artifacts. |
| SEC-002 | P0, before any personal-data write | Stage 3.4.C | **OPEN** | Metadata writes survive injected failures before/during write, sync and rename as either a valid prior state or a valid new state. Torn/partial metadata never authorizes replacement, fallback or database creation. Exercise process interruption at each transition. |
| SEC-003 | P0, before any personal-data write | Stage 3.4.C | **OPEN** | Keep the database key out of persistent logs and long-lived Dart strings. Define its native/Dart lifetime, minimize copies, clear mutable buffers on close/failure, and verify via code review and synthetic memory/log tests. |
| SEC-004 | P0, before any personal-data write | Stage 3.4.C | **OPEN** | Store database, key envelope, journal and related files in app-private locations excluded from automatic backup; configure Android backup/data-extraction rules for supported versions and verify the packaged manifest/configuration. |
| SEC-005 | P0, before any personal-data write | Stage 3.4.C | **OPEN** | Production app, native, crash and diagnostic logs reveal no keys, notes, cycle data, preferences or other personal values. Scan captured logs from success and failure paths; use non-sensitive error messages. |
| SEC-006 | P0, before any personal-data write | Stage 3.4.C | **OPEN** | Add focused production encryption/key-lifecycle tests for initialization, restart, wrong/missing/inaccessible keys, malformed metadata, no reset/fallback, database integrity, migrations and deletion. Keep synthetic fixtures and strict preservation assertions. |
| SEC-007 | P0, before any personal-data write | Stage 3.4.C | **OPEN** | Implement the approved database access/migration, local encrypted storage and native key envelope without changing feature ownership prematurely. Prove the intended SQLCipher engine before every database creation/open and fail closed on missing/wrong libraries or settings. No plaintext fallback. |
| SEC-008 | P0, before any personal-data write | Stage 3.4.C preflight | **OPEN** | Review exact locked dependencies, package archives, mirrors, Maven artifacts, native build inputs and toolchain provenance. Record independently verifiable hashes/signatures or explicitly review and accept residual trust gaps before use. Do not claim TLS or a same-source checksum proves publisher authenticity. |
| SEC-009 | P0 for each target ABI before storing data on that ABI | Stage 3.4.C integrated verification | **BLOCKED** | Verify native library identity, encryption, key lifecycle, database integrity and supported page size on ARM64 before enabling personal-data storage on ARM64. Check ELF segment and APK alignment. ARM64 runtime has not been tested. |
| SEC-010 | P1, integrated verification before release | Stage 3.4.C integrated verification | **BLOCKED** | On the current authenticated-journal protocol at 16 KB, interrupt initialization at each persisted phase, restart, and demonstrate either safe continuation with the same key or explicit fail-closed recovery. The available hold APKs used the older journal format; the current-protocol variant was not built because offline Gradle dependencies were unavailable. |
| SEC-011 | P1, before release | Stage 3.4.C integrated verification | **BLOCKED** | Exercise actual Android backup/restore and device-transfer behavior on supported configurations. Restored encrypted files with absent/mismatched device keys must remain intact and fail explicitly. The POC emulator had Backup Manager disabled; only static exclusion checks and simulated copies were available. |
| SEC-012 | P1, before release and before enabling on physical devices | Stage 3.4.C integrated verification | **OPEN** | Verify app installation, Keystore creation/retrieval, process restart, locked/unavailable key failures, reinstall and no-reset behavior on physical Android hardware. Record StrongBox/hardware-backing status only when measured. Emulator observations are not physical-device evidence. |
| SEC-013 | P1, before release | Stage 3.4.C integrated verification | **OPEN** | Conduct a practical end-to-end security review across storage, key envelope, logs, backup exclusion, consent/deletion lifecycle, database migration and recovery. Preserve evidence and list residual risks; do not infer security from marker absence alone. |
| SEC-014 | P2, deferred V1 hardening | V1 hardening | **DEFERRED** | Simulate power loss during database commits and metadata transitions. After restart, verify integrity, committed-write policy and non-destructive recovery. Process termination tests are not power-loss tests. Residual risk: power loss can expose filesystem/flush behavior not covered by process-kill tests. |
| SEC-015 | P2, deferred V1 hardening | V1 hardening | **DEFERRED** | Rebuild native outputs on a second controlled machine from pinned source/toolchain/configuration and compare hashes, or document and approve a signed/provenance-based alternative. Same-host reproducibility does not establish cross-machine reproducibility. |
| SEC-016 | P2, deferred V1 hardening | V1 hardening | **DEFERRED** | Evaluate rollback attacks under privileged/root access and adopt a separately reviewed freshness strategy if required. The journal HMAC authenticates contents but does not prevent replay. Residual risk: a privileged actor can manipulate app files and may compromise the OS trust boundary. |
| SEC-017 | P2, deferred V1 hardening | V1 hardening | **DEFERRED** | Design and test key rotation with interruption at every step. Keep the old database/key usable until the new database and envelope are verified; never silently replace the key. Residual risk: a key compromise cannot be remediated by the current POC. |
| SEC-018 | P2, deferred V1 hardening | V1 hardening | **DEFERRED** | Define user-reviewed recovery for lost/inaccessible keys and corrupted databases, including clear data-loss outcomes and non-destructive preservation. No advanced recovery or key escrow exists; device-bound key loss may make data unrecoverable. |
| SEC-019 | P0, before any personal-data write | Stage 3.4.C and Stage 3.7 | **OPEN** | Enforce persistent consent provenance and withdrawal, per-domain deletion, explicit all-Cycle-data deletion, retention and repository lifecycle rules. Verify foreign-key/deletion behavior for database, WAL, journals, backups and temporary files. Do not promise forensic erasure without evidence. |
| SEC-020 | P1, separate from database encryption | Stage 3.7 security acceptance | **OPEN** | Make an explicit application-access authentication/biometric decision and verify it independently. Do not treat SQLCipher or Keystore key wrapping as biometric access control. The selected Stage 3.4.B architecture does not implement this control. |

## Explicit V1 non-goals and residual risks

- No cloud, account system, synchronization, remote backup, telemetry, analytics upload or direct app network service.
- No automatic personal-data backup or cross-device key migration. Optional encrypted manual backup/export remains separately deferred.
- No biometric lock is implied by SQLCipher or Android Keystore key wrapping.
- No guarantee against a rooted/compromised OS, an unlocked device, live-process memory inspection or forensic recovery from flash storage.
- No anti-rollback guarantee from the authenticated journal. The known valid-`KEY_READY` replay behavior must be fixed before the first sensitive write; advanced root-level freshness protection remains deferred and must be risk-reviewed.
- No claim that process-kill tests prove power-loss durability, that x86_64 proves ARM64 compatibility, or that same-host builds prove reproducibility.
- If a device-bound key is missing or unusable, preserve encrypted data and stop. Do not generate a replacement, reset the database or fall back to plaintext.

## Change control

Update this backlog as requirements are implemented and independently verified. Mark items **PASS** only with recorded evidence and reviewer acceptance; do not close a requirement by changing the selected engine or by completing a disposable POC. Update `docs/product/ROADMAP.md`, `docs/product/ACCEPTANCE_CRITERIA.md` and `docs/development/HANDOVER.md` when status changes.
