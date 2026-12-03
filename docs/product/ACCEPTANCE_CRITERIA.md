# Acceptance criteria

## Stage 2.5 — final consolidation and handover (accepted 2026-12-02)

Documentation-only closeout. The current source and existing milestone evidence were reviewed; no implementation or feature scope changed. Stage 2 is complete and ready for closure. Stage 2.4.G.2 and the Profile spacing follow-up have newer validation than the historical Stage 2.4.G.1 baseline of 404 tests.

Latest executed validation is from the Stage 2.4.G.2 implementation session on 2026-12-02: full Flutter suite **405 passed**; focused Calendar/navigator/Insights/Profile regressions **51 passed**; `flutter analyze` reported no issues; Dart formatting verification found 0 changed files (8 checked); `git diff --check` and direct whitespace scan were clean. Managed Flutter hot reload succeeded and the emulator was visually checked in light, dark and 320 dp / 2× configurations. These are results from the preceding implementation/validation session, not newly executed Stage 2.5 tests.

Fresh Stage 2.4.G.2 Calendar and Profile screenshots are in `artifacts/stage-2.4-g-2/`.

Stage 2 screens and controls are accepted at UI and current session-functionality scope. This does not imply production persistence, native integration, notification scheduling, encryption, or compiled profile/release demo-flag verification. Known limitation: the floating dock wraps to two rows at 320 dp / 2×, but no clipping was seen. Earlier startup renderer-width-zero and skipped-frame notices were historical; they were not reproduced as Flutter exceptions in the latest managed-session review. The repository was subsequently initialized as a reviewed, tracked baseline in Stage 3.2; Git diff validation is available from that baseline.

Stage 3.1 technology evaluation and the Android-only platform decision are recorded as approved. Stage 3.2 is authorized separately; Stage 3.3+ database and encryption implementation remain deferred to their approved security gates. The iOS scaffold is retained but inactive, and iOS builds are not release or acceptance requirements.

Phase 0: temporary shell identifies itself as scaffolding; English strings use localization resources; domain types do not import Flutter; tests and local checks report actual results. No production screens or integrations.

Future features: calendar denial and revocation degrade gracefully; reminders are idempotent and respect quiet hours; care information is optional and independently removable; no recommendation prescribes medication; analytics distinguish missing data and zero, handle empty denominators, and never assess a partner. Each feature requires its own executable acceptance tests.

## Stage 2.3 — data integrity and demo isolation (accepted 2026-12-02)

- **D01 — Today reminder integrity:** the unsupported chocolate preference and schedule rationale are absent in normal mode. The empty reminder card says “Nothing urgent.” and has no explanation action without supporting evidence. Any remaining explanation is tied to a fictional demo recommendation and labeled as example information.
- **D02 — demo isolation:** Today, Calendar, Care and Insights demo fixtures use the shared debug-only `DemoConfiguration`; profile and release modes reject demo flags. The design-system showcase remains an explicitly requested debug preview. This build-mode rule has helper-level tests; compiled profile/release applications have not been independently verified.
- **D03 — Calendar sources:** normal mode exposes the actual Together activities source only and explains that device calendar integration is unavailable. Fictional Personal and Work examples are limited to explicitly enabled Calendar demo mode and are identified as examples. Visible-source counts derive from available sources.
- **D04 — Today/Agenda consistency:** Today and its Agenda route share the same date-filtered `AgendaSession` in Today demo mode, including item identity and temporary completion state. Enabling Today demo does not enable unrelated demo features. Normal mode receives no fictional schedule.
- **D05 — Care suggestions:** generic suggestions use “Little ways to care.” and are identified as general ideas, with no completion controls or progress count; they are not personalized recommendations or scheduled activities and do not create Insights records or goal progress. Cycle-specific actionable checklist scenarios are available only in the explicit Care demo scenario when tracking is enabled and information is not concealed. Disabled tracking produces no cycle-specific suggestions; recorded and estimated cycle contexts remain distinguishable.
- **D06 — analytics documentation:** `ANALYTICS_ENGINE.md` now documents the implemented pure-Dart calculator/dashboard, its in-memory inputs, debug fixtures, unavailable normal-mode production history and deferred advanced pages.
- **D07 — data-model documentation:** `DATA_MODEL.md` now describes the current Today/Agenda session and demo data accurately, and distinguishes implemented session models from proposed repositories and persistence.

Stage 2.3 final acceptance uses Stage 2.3.B results; no tests were rerun for this documentation-only milestone: full default suite 366 passed; Care Overview 45 passed; Cycle settings 22 passed; Upcoming and Ongoing Care demo suites 46 passed each; `flutter analyze` reported no issues; formatting verification reported 82 files unchanged. These are historical validation results, not new Stage 2.3.C executions.

Limitations recorded at the Stage 2.3 acceptance boundary: profile/release demo isolation had only helper-level tests; repository files were untracked; transient startup zero-width renderer and skipped-frame notices had been observed; Care segmented-control labels wrapped midword at 320 dp and 2×. The segmented-control issue was resolved in Stage 2.4.A; the other limitations are reviewed in the current Stage 2.5 status above. Production persistence, encryption, shared production repositories, native calendar integration and notification scheduling were then and remain unimplemented.

## Phase 3.4.4 F.5 — accepted session/UI scope (2026-12-01)

- One shared in-memory `CycleSession` synchronizes Care Overview, Cycle details, History, and Cycle settings while the app process is alive.
- Tracking is disabled by default in normal mode. Enabling requires explicit consent; disabling retains records but suppresses access/estimates until fresh consent. Privacy concealment is independent of tracking and hides sensitive cycle presentation without changing the underlying preference.
- Records are manually entered and correctable. Recorded-history averages drive estimates; estimates are never automatically converted into records. Preparation and estimate preferences remain independent.
- History deletion requires destructive confirmation, remains available when history is empty, tracking is disabled, or information is concealed, and removes cycle records/notes without clearing unrelated Care data or the separate settings/consent fields. Cancellation preserves records.
- Default suite: 262 passed. Cycle/Care regressions: 162 passed. Cycle settings tests: 22 passed. `flutter analyze`: no issues. Formatting verification: clean. Managed reload and fresh runtime-log review: successful; no reported Flutter exceptions. These checks cover current in-memory scope only.

Production acceptance remains open for persistence and settings, encrypted storage/key lifecycle, persistent consent records, authentication/biometric protection, secure deletion (including storage journals/backups), and notification/care-planning integration.

## Phase 3.5.1 F — Insights acceptance (2026-12-02)

- Reporting supports Week, Month, Quarter and Year calendar periods, historical navigation, no-future navigation, local inclusive day boundaries, and comparable-period rules documented in `DATA_MODEL.md`.
- Trend totals reconcile with elapsed report totals. Upcoming visual positions are differentiated from recorded zero and are not selectable as logged history.
- Category totals include a separate unclassified count; percentages use all recorded actions as denominator. The 28-day consistency view preserves unknown coverage separately from measured zero.
- Self-initiated and reminder follow-through metrics exclude unknown origins and outcomes from their denominators. Empty denominators display unavailable, and a valid zero numerator remains 0%.
- Goal summaries show no more than three active goals, distinguish empty and all-paused states, preserve actual exceeded counts, and calculate each goal independently of selected dashboard period.
- Default suite: 358 passed. Focused Insights/domain/widget/shell regressions: 58 passed. `flutter analyze`, format verification, and `git diff --check` passed. Emulator review covered period variants, historical navigation, goal scenarios, dark mode and 320 dp / 2× text. No reproducible exception or overflow was found.

Acceptance is limited to in-memory supplied records and debug fixtures. Production logging, storage, consent/data lifecycle, authentication and scheduling remain open requirements.

## Stage 3.2 — shared application state and appearance (implementation complete; Android package gate blocked)

- Approved dependencies resolved anonymously from the official pub.dev registry: `flutter_riverpod` 3.5.0 and `shared_preferences` 2.5.6. Registry probes returned HTTP 200 for pub.dev and the package APIs. The earlier Pub authorization response did not reproduce; direct Flutter and `rtk` resolution both completed, including an uncached Pub-cache resolution. No Pub token or network escalation was needed.
- Root `ProviderScope` owns manually declared providers for one `ApplicationSessions` aggregate, the injectable clock, immutable demo configuration, and appearance mode. Care/Cycle/inventory/preferences/activities, Agenda and Insights goal/demo session identities are stable within the app container; provider revisions notify the shell of mutable-session changes. New provider containers remain isolated.
- Appearance restoration and UI selection tests passed. Only System/Light/Dark are persisted through `SharedPreferencesAsync`; invalid/missing/read failures fall back to System, writes are serialized best-effort, and active theme changes are immediate. Personal session records and consent are not persisted.
- Focused application-state and shell suite: **18 passed**. Today-only demo regression suite: **48 passed**. Targeted Care demo checks: activity fixture **1 passed** and Cycle settings with the ongoing scenario **22 passed**. Targeted Insights demo checks: summary **1 passed**, goal preview **1 passed**, and application fixture isolation **1 passed**. A broad mixed-file Care command also named a nonexistent `cycle_settings_test.dart` path; the correct `cycle_settings_page_test.dart` was then run. Whole-file runs under `SHOW_CARE_DEMO` / `SHOW_INSIGHTS_DEMO` additionally ran normal-mode expectations under those compile-time flags and failed those expectations; these invocations were not used as demo acceptance evidence. The focused debug-fixture cases passed. Full default suite: **420 passed**.
- `flutter analyze`: no issues. Formatting verification: **86 files, unchanged**. `git diff --check` and direct whitespace scan passed after the source and documentation edits.
- Android debug APK build and a clean normal-mode managed launch were attempted but remain blocked: Gradle could not retrieve AndroidX binary artifacts (including `androidx.preference:preference:1.2.1` and several transitive AARs) from Google's Maven endpoints. Direct HTTPS probes showed inconsistent artifact responses between the official `dl.google.com` and `maven.google.com` endpoints; the official-endpoint retry did not resolve Gradle artifact retrieval. No dependency versions were changed and no repository endpoint workaround remains in the source tree. The managed session that had Today and Calendar demo flags was stopped; a no-demo launch could not complete assembly. Thus no fresh normal-mode emulator screenshot or actual process-relaunch persistence check is claimed. Device resolution/density/text scale were 1080×2400/420/1.0; system light mode was restored.
- No iOS build or runtime validation is in scope. Android JNI/16KB memory-page verification remains open. Personal data remains in-memory only; database, encryption, secure key lifecycle, and persistent consent remain deferred.

The Stage 3.2 source implementation is complete at the requested shared-session and non-sensitive settings scope. Stage 3.2 acceptance remains open until Android packaging and a clean normal-mode managed launch succeed. Stage 3.3 is not started.
