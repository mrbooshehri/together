# Saved Ideas UI Implementation Plan

> **For agentic workers:** Implement against the approved Stage 3.8.D prompt using test-first changes and the existing Flutter/Riverpod patterns.

**Goal:** Replace the Profile Saved Ideas placeholder with a session/gate-aware collection, category-first form, details sheet, and confirmed deletion.

**Architecture:** Add presentation state and widgets only in the Ideas feature, consuming `savedIdeasProvider` and `savedIdeaCommandsProvider` with the existing `ApplicationSessions`. Keep creation/edit drafts local and use `showTogetherModal` for forms and details; do not alter persistence ownership.

**Tech Stack:** Flutter, Riverpod, existing Together components and canonical `SavedIdea` model.

**Spec:** Stage 3.8.D prompt.

## Global Constraints

- Production persistence gate remains closed; use the existing session in normal closed-gate/demo mode.
- No schema, repository, dependency, encryption, or application-state changes.
- Use only canonical title, type, description, IDs, and timestamps.
- Do not create reminders, plans, activities, or actions from ideas.
- Preserve the approved Category-first Concept B and existing Together visual language.

## Review Focus

- Closed gate and demo mode must keep ideas session-backed and isolated: provider and shell tests.
- Failed save must preserve entered title, category, and notes: form command-error test.
- Each category must update its title and notes placeholders: selector widget test.
- Details edit/delete must close before opening the next modal and deletion requires confirmation: navigation flow test.
- Keyboard and narrow viewport must keep fields and fixed footer usable: modal resize/scroll widget test.

---

### Task 1: Provider-backed collection and Profile route

**Files:**
- Create: `apps/mobile/lib/features/ideas/saved_ideas_page.dart`
- Modify: `apps/mobile/lib/app/app_shell.dart`
- Test: `apps/mobile/test/features/saved_ideas_page_test.dart`, `apps/mobile/test/shell/app_shell_test.dart`

**Interfaces:** Consume existing `savedIdeasProvider(ApplicationSessions)` and `savedIdeaCommandsProvider(ApplicationSessions)`; no new state owner.

- [ ] Add failing widget tests for collection loading/empty/populated, All and typed category filters, explicit Add idea action, typed filter state, and Profile entry navigation.
- [ ] Run the focused tests and verify failures identify the missing Saved Ideas page/route.
- [ ] Implement the collection page with title/subtitle, category chips, compact `TogetherAddButton`, idea cards and empty/loading/error states.
- [ ] Route Profile's Saved Ideas entry to the page while preserving secondary navigation and application-scoped sessions.
- [ ] Re-run focused tests.

### Task 2: Category-first create/edit form

**Files:**
- Create: `apps/mobile/lib/features/ideas/saved_idea_form_sheet.dart`
- Modify: `apps/mobile/lib/features/ideas/saved_ideas_page.dart`
- Test: `apps/mobile/test/features/saved_ideas_page_test.dart`

**Interfaces:** Form returns an edited `SavedIdea` draft through a callback/route result; command provider preserves ID and creation instant for edits.

- [ ] Add failing tests for four category selections, adaptive title/note hints, required title, create/edit field preservation, cancel/discard, and failed-save draft retention.
- [ ] Run focused tests and verify expected failures.
- [ ] Implement the two-column accessible category tile grid, labeled title and multiline Personal notes mapped to canonical description, and fixed Cancel/Save footer in the shared root modal pattern.
- [ ] Re-run form tests and provider/gate regressions.

### Task 3: Details and deletion flow

**Files:**
- Create: `apps/mobile/lib/features/ideas/saved_idea_details_sheet.dart`
- Modify: `apps/mobile/lib/features/ideas/saved_ideas_page.dart`
- Test: `apps/mobile/test/features/saved_ideas_page_test.dart`

**Interfaces:** Details returns an action (`edit`, `delete`, or close); page closes details before opening editor or confirmation. Deletion calls the existing command only after confirmation.

- [ ] Add failing tests for detail content, edit handoff, delete confirmation/cancel/confirm, and reactive collection update.
- [ ] Run focused tests and verify expected failures.
- [ ] Implement details sheet and sequential modal flow; preserve category, description, IDs and timestamps.
- [ ] Re-run the end-to-end feature tests.

### Task 4: Documentation and acceptance verification

**Files:**
- Modify: `docs/design/SCREEN_INVENTORY.md`, `docs/product/ROADMAP.md`, `docs/development/HANDOVER.md`

- [ ] Record the delivered UI and session-only/closed-gate boundaries.
- [ ] Run focused Saved Ideas/provider/shell tests, full Flutter tests, `flutter analyze`, Dart formatting verification, `git diff --check`, and direct trailing-whitespace scan.
- [ ] Build/install the Together debug APK on the existing emulator if its managed session is available; visually inspect light/dark collection and modal flows and capture local ignored screenshots.
- [ ] Review the diff, stage only source/tests/docs, commit, and push the requested branch.
