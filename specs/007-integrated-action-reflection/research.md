# Research: Integrated Action Reflection

## Decision: Reuse the current app-scoped canonical sessions and providers

Current source review at `2cdc236` confirms that `TogetherAppShell` injects one `ApplicationSessions` object into Today and Insights, and uses that object for Activity Library, action capture/history, Goals, and Reports. The action-history provider reads effective action versions from the session when the production gate is closed. Goal progress uses the existing `InsightsGoalCalculator` over the same effective actions. Today and Reports also consume that same source; no new repository or state owner is needed.

**Rationale:** These existing connections are the approved architecture and match the requested workflow. Reimplementing views or adding a parallel store would create avoidable drift.

**Evidence:** `app/app_shell.dart`, `features/insights/recorded_action_providers.dart`, `features/insights/recorded_actions_page.dart`, `features/insights/personal_goals_page.dart`, `features/insights/insights_page.dart`, `features/insights/insights_reports_page.dart`, and `features/today/today_page.dart` at the C4 baseline.

## Decision: Exercise the connected workflow through the normal installed app

Existing focused tests cover Activity Library, explicit capture, action correction/deletion, goal progress, Insights and Reports, but not one workflow across the normal application shell. Use the already-installed app and its ordinary UI for the bounded Android workflow. Run focused host widget/provider tests for automation.

**Rationale:** User-facing feature acceptance requires runtime evidence, and app settings/data must survive verification. The existing emulator must not be used by a test runner that can uninstall or clean the target app.

**Incident:** The initial command `flutter test integration_test/action_reflection_test.dart -d emulator-5554` removed the installed `dev.together.together` package. This was detected with `adb shell pm list packages`; no uninstall, clear-data, or emulator-reset command was issued directly. The managed `scripts/flutter-dev start` rebuilt and reinstalled the normal debug APK, but the prior app-local preferences were lost. The owner was informed and manually restored the application lock to off. This incident is documented permanently in root `AGENTS.md`; that runner must not be used on the owner's existing emulator.

## Decision: Preserve availability semantics

The session provider deliberately exposes an empty session history as available with zero effective actions. An unavailable source is represented by a provider/repository error. The existing goal test named “history is unavailable” currently creates an ordinary normal-mode app session, so it actually receives available-empty history and its expected “cannot be measured” line is stale. Adjust only that test fixture to inject the unavailable source if needed; retain the distinct available-empty coverage.

**Rationale:** Do not change correct normal session behavior to satisfy a fixture that does not construct its stated condition.

## Decision: Keep broad harness failures separate

The focused baseline run found the existing `insights_page_test.dart` and two `today_demo_integrity_test.dart` cases attempting to tap an `Unlock Together` widget that their standalone `MaterialApp` fixtures do not create. Their integration setup is distinct from Together's normal shell. Avoid changing these unrelated fixtures unless the C4 integrated test demonstrates a product defect.

## Baseline and acceptance boundary

- Baseline: `2cdc236`.
- Production personal-data persistence and notifications remain disabled. The test creates only synthetic in-memory session records.
- The owner's application-lock setting was verified off in the live Settings UI after manual restoration. Jalali selection still requires readback in the live Calendar UI after the reinstall incident.
- Existing `docs/product/ACCEPTANCE_CRITERIA.md` Stage 3.8.A and 3.8.B records describe prior focused capture/goals evidence; this deliverable adds integrated workflow evidence only and does not reopen accepted functionality without a defect.
- No new runtime package, screen, navigation destination, relationship score, or inferred action is allowed.

## Focused test baseline

`flutter test` over Activity Library, action capture, provider, goal, Insights, Reports and Today files completed with related suites mostly passing but exposed the fixture mismatches described above. Specifically, `personal_goals_page_test.dart`'s “history unavailable” case failed because its session history is available-empty; two `today_demo_integrity_test.dart` cases failed on the missing unlock control; `insights_page_test.dart` has multiple similar unlock-control failures. Exact integrated acceptance is not established by that run and remains to be verified on the Android normal-mode shell.

## C4 acceptance closeout

The later normal-shell Android workflow completed the positive path, correction and whole-chain deletion. It observed Today/History/goal/Insights/Reports projections before and after mutations, including a `1 of 1` goal after correction and available zero after deletion. The prior note that runtime acceptance was still outstanding is superseded by this evidence and the closeout recorded in `PROGRESS.md`. Focused host tests passed after correcting standalone fixture setup; the full broad test sweep was not repeated. The installed app remains present, the managed Flutter session is running, Settings reads lock off, Calendar reads Jalali selected, and `FLAG_SECURE` is active.
