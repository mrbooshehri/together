# Tasks: Integrated Action Reflection

**Input**: Design documents from `specs/007-integrated-action-reflection/`

**Scope**: Verify the existing shared workflow and fix directly related defects only.

## Phase 1: Setup

- [x] T001 Confirm current source connections and active app settings against `specs/007-integrated-action-reflection/research.md` and the live emulator.

## Phase 2: User Story 1 - Explicit action and shared projections (P1)

**Goal**: Verify an authored Activity Library definition and explicit action through Today, History, eligible goal progress, Insights and Reports.

**Independent test**: Safe existing focused tests pass and the ordinary installed app UI shows the one synthetic action in each applicable view while production persistence remains closed.

- [x] T002 Verify Activity Library creation, explicit capture, Today, History, Goals, Insights and Reports using the existing canonical session and app UI (`apps/mobile/lib/app/app_shell.dart`, `apps/mobile/lib/features/` existing workflows).

## Phase 3: User Story 2 - Correction and deletion consistency (P1)

**Goal**: Verify effective corrections preserve chain identity/snapshot and deleting the chain updates dependent views.

**Independent test**: Existing action workflow/domain tests pass; the ordinary app UI reflects the correction and then measured zero after confirmed chain deletion.

- [x] T003 Verify correction and whole-chain deletion through the existing History UI and compare all dependent views (`apps/mobile/lib/features/insights/recorded_actions_page.dart`, `apps/mobile/lib/features/today/today_page.dart`, `apps/mobile/lib/features/insights/personal_goals_page.dart`, `apps/mobile/lib/features/insights/insights_page.dart`, `apps/mobile/lib/features/insights/insights_reports_page.dart`).

## Phase 4: User Story 3 - Honest availability and neutral reflection (P1)

**Goal**: Preserve measured zero versus unavailable and neutral reflection wording.

**Independent test**: Goal, Insights and Reports tests represent available-empty and unavailable states distinctly.

- [x] T004 Run focused action provider, goal, Insights and Reports tests; model unavailable history as an actual provider failure in `apps/mobile/test/features/personal_goals_page_test.dart`.

## Phase 5: Closeout

- [x] T005 Record runtime/test evidence and any remaining blockers in `docs/development/PROGRESS.md`, `docs/development/DEVELOPMENT_PLAN.md`, and `docs/development/HANDOVER.md`; review `AGENTS.md` test-runner protection and C4 artifacts.
