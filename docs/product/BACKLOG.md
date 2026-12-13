# Backlog

## Planning runtime performance follow-up

The P1.4 managed runtime log reported 201 and 235 skipped frames during startup and additional frame-jank warnings during keyboard show/hide. P1.6 runtime logs continued to show startup/IME frame-jank warnings, without a reproducible Flutter exception. These warnings were not investigated or attributed; no performance cause or user-visible impact has been established. Keep this as a separate follow-up and assess with repeatable runtime measurements before proposing a fix.

P2.6 runtime also showed startup skipped-frame notices (145 and 97 frames in the managed log) and shorter 30–44 frame notices around keyboard transitions. These are observations only; no cause or user-visible impact was established and no performance investigation was performed.

## M1 verification follow-up

Two existing Flutter tests fail on the current branch and were reproduced against pre-M1 `HEAD`; they are not regressions from M1:

- `apps/mobile/test/features/insights_page_test.dart` — `shell preserves selected reporting period after destination switch` expects a fixed December 2026 label while the shell test uses the live application clock.
- `apps/mobile/test/shell/responsive_test.dart` — `modal and nested route close before returning through tabs` times out at `pumpAndSettle` while opening the Quick Log sheet.

The M1 checkpoint full suite reported 619 passing and these two failing tests. Track remediation independently; do not weaken either assertion as part of navigation work.

At the M3 P2.6 full-suite checkpoint, the single full run reported 678 passed and 3 failed. The third failure was an outdated Planning overview test fixture; it was corrected and verified in a focused Planning/domain/task rerun (41 passed). The two failures listed above remain the only known suite failures. The full suite was not rerun after the focused correction, so the 678/3 full-run result remains the exact recorded result.

## Stage 2 closure

All approved Stage 2 work is complete and ready for closure, including Stage 2.4.G.2 Calendar navigator reuse and the final Profile Appearance spacing adjustment. The latest full Flutter suite is 405 passing tests from the Stage 2.4.G.2 validation on 2026-12-02; no tests are being rerun for the documentation-only Stage 2.5 closeout. The Care segmented-control midword wrapping reported in Stage 2.3 was resolved by Stage 2.4.A; the dock intentionally wraps into two rows at 320 dp / 2× text, with no clipping observed.

Outstanding verification/limitations:

- Demo-flag rejection for profile/release is covered at helper level but has not been independently verified in compiled profile/release applications.
- Files in the current repository workspace are untracked, so Git diff validation cannot cover their content; direct whitespace checks are used and have passed for the latest edits.
- Earlier startup logs reported transient renderer-width-zero and skipped-frame notices. The latest Stage 2.4.G.2 managed-session log review did not show a reproducible Flutter exception or overflow.
- The floating navigation dock becomes a two-row control at 320 dp / 2× text, consuming more vertical space; this is a known accessibility-scale layout tradeoff.
- No production persistence or storage-backed repository implementations, encryption/key lifecycle, native Calendar integration, production notification scheduling, or planning engine is implemented. The domain `ActivityRepository` contract has no production implementation.
- Unbuilt profile destinations, general activity logging, full personal goal management, and advanced Insights pages remain placeholders/deferred.

## Stage 3 — Production Data Foundation

The proposed sequence is recorded in `ROADMAP.md`: 3.1 technology/dependency verification; 3.2 shared state and dependency injection; 3.3 persistent model/migration strategy; 3.4 encrypted local database and key management; 3.5 repository contracts and implementations; 3.6 incremental feature migration; 3.7 privacy/integrity/lifecycle verification; 3.8 documentation and acceptance.

Stage 3 prerequisites: decide and test encryption, key lifecycle, backup exclusion, retention/export/deletion, consent lifecycle, authentication/biometric policy, and supported-platform behavior before durable sensitive data. Riverpod, Drift, encrypted SQLite, and platform secure storage remain candidate technologies pending Stage 3.1.

## Deferred production capabilities

- Durable encrypted repositories for inventory, preferences, cycles/consent, activity definitions, schedules, Insights actions/reminder outcomes, and goals.
- Native read-only calendar access and permission/revocation lifecycle.
- Production action and reminder outcome logging; historical action records.
- Eligibility evaluation, rule-based planning, and notification scheduling.
- Full goal management and advanced Insights pages.
- Authentication/biometric protection, secure deletion, and data lifecycle policy.
- Persisted appearance and app-level state beyond the current process.

Cycle legacy fields `typicalCycleLength` and `typicalPeriodDuration` remain in the session model but are excluded from active estimates; a future migration/removal requires a model decision. Care activity `planningAvailable` describes library availability only and does not imply planning eligibility. Insights must distinguish unavailable history from measured zero and must not score a relationship.

## Open product decisions

Final name and language/locales; product license; supported Android minimum; single-device versus multi-device/sync strategy; device-bound key recovery and backup policy details; watch scope; reminder defaults and any KPI targets; optional analytics index; and feature-specific designs. Together is Android-only. Automatic personal-data backups are disabled; changing that requires a separately approved encrypted backup/recovery design. Roadmap entries do not authorize implementation.
