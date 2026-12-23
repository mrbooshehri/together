## D3 runtime notes

- About her category/editor workflows were visually exercised in dark appearance, with the overview also checked in light appearance.
- No Message Treasury runtime blocker remains: a synthetic draft was created, retrieved, opened in details, copied by explicit action and deleted through confirmation. Broader lifecycle and reminder mutation coverage remains in the existing focused automated tests.
- Android emitted skipped-frame warnings during keyboard show/hide transitions while exercising editors. No Flutter exception or layout overflow was observed; performance was not investigated.

## D3 visual consistency backlog

Deferred non-blocking visual refinements from the focused Your Space and Message Treasury acceptance pass:

- Your Space editorial pastel hierarchy.
- Redundant section headings.
- Message category grid density.
- Legacy filled input appearance.
- Details sheet and destructive confirmation styling.

# Backlog

## D9 regression backlog

- **Standalone Agenda widget fixture assumptions:** `apps/mobile/test/features/agenda_test.dart` has fixture failures unrelated to the accepted canonical Agenda state workflow. The test **“Today opens agenda and back returns to Today”** cannot find **“View agenda”** in its standalone setup. Several direct Agenda widget cases try to tap **“Unlock Together”** although that control is absent in their fixture. The broad file run therefore fails before exercising the intended Agenda cases. D7’s focused Agenda state test and accepted integrated evidence pass. Revisit the fixtures as part of D9 regression repair; do not treat these failures as a D8 defect or reopen accepted D7 behavior without a reproduced product regression.

## D2 Alpha regression and deferred-work notes

- The one Alpha-wide `flutter test` run on 2026-12-17 reported **811 tests with 18 failures**. After that run, the stale normal-Today expectation in `test/widget_test.dart` was updated to match the supported “Nothing urgent” state; the focused shell/widget rerun then passed (**19 tests**). The schedule projection and Calendar/Agenda/Today integration set passed (**67 tests**), and shell tests/analyze/format/diff checks passed.
- Focused diagnostics of existing non-D2 test files still report five failures: `application_state_test.dart` profile-appearance selection and four `theme_overlay_test.dart` cases (Care Kit, Care preference, Cycle record and date-picker overlays). Twelve other full-run failures were not individually identified in the captured summary. The full suite remains unclean; these failures are not confirmed as D2 regressions and need baseline classification before a later product-wide checkpoint. The two historically reproduced baseline failures remain listed below.
- General Create Reminder, Remember something and Add an occasion Quick Actions remain explicitly unavailable. General occasion/reminder collections, native Calendar integration, Availability subpages/holiday datasets, unsupported About her data categories and the other D3–D9 capabilities were not implemented in D2.
- D2 runtime startup showed 90 and 98 skipped frames on the fresh debug launch. This is an observation only; no cause or user-visible impact was investigated and no optimization was attempted.

## R1.3.3 runtime build interruption — resolved

An earlier managed debug build stopped at `:app:mergeDebugAssets` on HTTP 403 responses for dynamic AndroidX test metadata. A later clean managed-session start built, installed and launched the corrected debug app without dependency or repository configuration changes. Runtime acceptance then passed on the existing 16 KB emulator; see the current R1.3.3 entry in `docs/development/HANDOVER.md`. No dependency workaround or security change was made.

## R1.3.2 non-blocking visual polish

Deferred observations from date/time controls runtime review; functionality and accessibility checks passed, and no cosmetic changes were made:

- An empty time interval displays dashes rather than a descriptive placeholder.
- A disabled date field retains a chevron that looks interactive, although runtime verification confirmed it cannot open the picker.
- Development showcase navigation consumes substantial vertical space.
- Unselected wheel values become faint near the edges.

## R1.4 and feature-integration observations

- **R1.4:** During R1.2 review, confirmation-dialog styling was observed to need a consistency pass against the approved centered editorial-dialog treatment. Record for R1.4; no dialog styling changed in the R1.2 corner correction.
- **Feature integration:** Collection records need a clearer identification treatment when slidable actions are available, so users can recognize the affected record and discover its alternative detail actions. Address during approved feature integration; no feature collections were migrated here.

## R0 redesign baseline follow-up (documentation only)

The R0 source audit at `a96d1c6` records known usability issues for R1–R7; no application behavior changed in R0:

- **Resolved in D1:** Planning is permanently discoverable from Today, and Calendar empty dates open the selected date's Agenda.
- **Resolved in D1:** the avatar opens full-page Your Space; About her, collections, Availability and Settings have navigable destinations.
- Fields, filters, destructive actions and form layouts are inconsistent across older screens.
- Expense estimated/actual fields need clearer distinctions; some editors compress under the keyboard; some sheets leave excess unused space; some pages repeat summary headings.
- **Resolved in D1:** shared context routing keeps secondary destinations within their retained owner and avoids the previously noted duplicate Message Treasury root push.

Screenshot coverage remains incomplete for deeper workflows, especially Cycle management, Goals, Action History, Message Treasury, Saved Ideas, General Activity Library and Settings/Availability subpages. D1 added representative shell/navigation runtime screenshots outside Git under `/tmp/together-d1/`; these do not verify every screen. See `docs/design/SCREEN_INVENTORY.md` for current-vs-target screen status and `docs/architecture/NAVIGATION_AUDIT.md` for navigation acceptance scenarios.

Approved open decisions remain unresolved: typography/icon family; dark Save vs pastel primary button; active dock reselection; per-record primary actions; About her model compatibility/migration; holiday data provenance/license/coverage/update policy; deferred feature placement/open-source license; and all production-persistence security gates. D1 and D2 are complete at their approved scopes; D3 is next planned and requires separate owner authorization. M5 is on hold until redesign acceptance; M6 scheduling integration and M7 contextual Today remain later feature-development milestones. Do not treat this backlog note as implementation authorization.

## Planning runtime performance follow-up

The P1.4 managed runtime log reported 201 and 235 skipped frames during startup and additional frame-jank warnings during keyboard show/hide. P1.6 runtime logs continued to show startup/IME frame-jank warnings, without a reproducible Flutter exception. These warnings were not investigated or attributed; no performance cause or user-visible impact has been established. Keep this as a separate follow-up and assess with repeatable runtime measurements before proposing a fix.

D1 startup logs reported 54/38 skipped frames on the initial launch, 55/37 on a subsequent managed launch and 55/35 after the final clean managed start. These are observations only; no cause or user-visible impact was established and no optimization was attempted.

P2.6 and M4 P3.5 runtime also showed startup skipped-frame and keyboard-transition frame-jank notices. These remain observations only; no cause or user-visible impact was established and no performance investigation was performed.

R1.1 showcase startup reported 46 skipped frames. This is an observation only; cause and user-visible impact were not investigated, and no startup optimization was attempted.

## M1 verification follow-up

Two existing Flutter tests fail on the current branch and were reproduced against pre-M1 `HEAD`; they are not regressions from M1:

- Resolved 2026-12-19: `apps/mobile/test/features/insights_page_test.dart` — `shell preserves selected reporting period after destination switch` now injects a fixed application clock for its fixed December 2026 expectation. The test passes in the combined Insights and shell suite (45 tests); no production behavior changed.
- Resolved 2026-12-19: `apps/mobile/test/shell/responsive_test.dart` — the modal/navigation case now injects the platform time zone needed by the Quick Log form, checks the current “Log an action” label, and asserts that a root modal prevents dock selection changes until dismissed. The full responsive suite passes (14 tests); no production behavior changed.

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
