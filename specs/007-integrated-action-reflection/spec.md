# Feature Specification: Integrated Action Reflection

**Feature Branch**: `[007-integrated-action-reflection]`

**Created**: 2026-12-22

**Status**: Accepted at the bounded synthetic session boundary

**Input**: User description: "$speckit-specify Start C4 — Integrated Today, Activity History, Goals and Insights. Baseline: 2cdc236. Follow the approved Together constitution and Spec Kit methodology. Complete the integrated daily-use action recording and reflection workflow using existing functionality. Reuse canonical Activity Library and Recorded Actions; connect explicit action logging to Today, Activity History, personal goals, Insights and Reports; ensure eligible actions contribute correctly to personal goals; ensure correction and deletion update every dependent presentation; preserve recorded activity snapshots and canonical identities; preserve measured-zero versus unavailable-data distinctions; keep suggestions, plans, agenda completion and actual recorded actions semantically separate; never create recorded actions automatically; never introduce relationship scores or guilt-based messaging. Verify one synthetic normal-mode Android workflow: create activity, applicable personal goal, explicitly record action, inspect Today/History/Goals/Insights/Reports, correct and verify, delete and verify. Implement only missing connections or defects identified. Production persistence and notifications remain disabled. Preserve owner lock-disabled/Jalali settings. No redesign, new repositories, unrelated features or unnecessary refinement. Focused tests and emulator acceptance, bounded convergence, progress/remaining records, commit/push, stop after this deliverable."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Record an activity and reflect it across the app (Priority: P1)

As a user, I want to explicitly record an action using an activity I created so that the action is reflected consistently in Today, Activity History, Goals, Insights, and Reports.

**Why this priority**: This is the core daily-use loop connecting existing activity and reflection capabilities.

**Independent Test**: In a fresh synthetic session, create one activity and an applicable goal, explicitly record one action, then inspect each destination and verify it derives from the same canonical action.

**Acceptance Scenarios**:

1. **Given** a synthetic activity definition and an applicable personal goal, **When** the user records an action using that activity, **Then** the action appears in History and all applicable Today, goal, Insights, and Reports projections.
2. **Given** the user has not explicitly recorded an action, **When** a suggestion, plan, Agenda item, or completion state is shown, **Then** none is counted as a Recorded Action or goal progress.

---

### User Story 2 - Correct or delete an action consistently (Priority: P1)

As a user, I want to correct or delete a recorded action and have every dependent view reflect the effective history.

**Why this priority**: Corrections and deletion must not leave stale goal progress, summaries, or report counts.

**Independent Test**: Correct then delete one synthetic action and compare History, goal progress, Today, Insights and Reports after each committed operation.

**Acceptance Scenarios**:

1. **Given** an effective action is recorded, **When** the user corrects its date, category or notes, **Then** the canonical action identity and immutable snapshot history remain valid and all derived views use the corrected effective version.
2. **Given** an action has a correction chain, **When** the user confirms deletion, **Then** the whole chain is removed and each dependent view recomputes without that action.

---

### User Story 3 - Interpret summaries honestly (Priority: P1)

As a user, I want reflection views to distinguish measured zero from unavailable history and to describe my recorded behavior without scoring my relationship.

**Why this priority**: Empty and unavailable data have different meanings, and personal reflection must not imply a relationship score or moral judgment.

**Independent Test**: Inspect available-empty, unavailable, and populated synthetic history across Goals, Insights and Reports.

**Acceptance Scenarios**:

1. **Given** history is available but has no eligible actions, **When** a summary is shown, **Then** it presents measured zero; **Given** history is unavailable, **Then** it presents unavailable state rather than zero.
2. **Given** action and goal summaries are shown, **When** the user reviews them, **Then** they use neutral descriptions of recorded behavior without relationship ratings or guilt-based language.

### Edge Cases

- An action's effective category changes during correction and moves into or out of a category-specific goal.
- A correction moves the action across a reporting-period boundary or before the goal creation date.
- Deleting the complete action correction chain leaves an available history with zero eligible actions.
- The action history source is unavailable rather than available and empty.
- A defined activity is edited or deleted after an action is recorded; its recorded snapshot and identity remain historically accurate.
- Goal, History, Today, Insights, or Reports is revisited after a mutation and must not display stale derived values.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The user MUST explicitly submit an action record; Together MUST NOT create Recorded Actions from suggestions, plans, Agenda completion, or other inferred activity.
- **FR-002**: A recorded action MUST retain its canonical identity and immutable activity snapshot; a correction MUST create the approved effective version without rewriting prior snapshot history.
- **FR-003**: Activity History MUST show effective canonical actions and support the existing correction-chain and whole-chain deletion behavior.
- **FR-004**: Personal goal progress MUST count only eligible effective Recorded Actions, respecting goal creation time, goal status, reporting window, and category where applicable.
- **FR-005**: Today, Activity History, Goals, Insights, and Reports MUST reflect committed action corrections and deletion without stale dependent summaries.
- **FR-006**: Available history with no eligible actions MUST remain distinguishable from unavailable history in goal, Insights, and report presentations.
- **FR-007**: Suggestions, plans, Agenda completion, and explicitly recorded actions MUST remain semantically separate.
- **FR-008**: Reflection language MUST describe recorded behavior neutrally and MUST NOT provide relationship scores or guilt-based messaging.
- **FR-009**: The workflow MUST use synthetic data only while production personal-data persistence remains disabled.
- **FR-010**: Existing Activity Library, action capture, History, Goals, Insights, Reports, navigation, and owner preferences MUST remain intact; this scope MUST NOT include unrelated redesign or features.

### Key Entities *(include if feature involves data)*

- **Activity Definition**: A user-authored reusable description and stable identity used when explicitly logging an action.
- **Recorded Action**: An explicit occurrence with canonical identity, original local-date provenance, and an immutable snapshot of the activity at record time.
- **Effective Action History**: The current effective action plus its retained correction history until the complete chain is explicitly deleted.
- **Personal Goal**: A user-authored target whose derived progress counts eligible effective actions in its own reporting window.
- **Reflection Projection**: A Today, History, Goals, Insights, or Reports presentation derived from canonical action history and availability coverage.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: In the defined synthetic workflow, one explicit action is represented once in every applicable destination and contributes exactly one eligible unit to the applicable goal.
- **SC-002**: After a correction, every affected projection reflects the effective corrected action and preserves its canonical identity and prior snapshot history.
- **SC-003**: After confirmed deletion, the full correction chain is absent from every dependent projection and goal progress is recomputed from remaining eligible actions.
- **SC-004**: Across the workflow, zero eligible actions with available history is distinguishable from unavailable history in all relevant summaries.
- **SC-005**: No suggestions, plans, Agenda completions, or unsubmitted inputs create or contribute Recorded Actions.
- **SC-006**: The normal application workflow completes with synthetic data while production persistence and notifications stay disabled and the owner's lock-disabled and Jalali preferences remain intact.

## Assumptions

- Existing Activity Library, Recorded Actions, History, Goals, Today, Insights, and Reports are the approved sources and destinations; this deliverable connects existing behavior and does not add a new repository or destination.
- The normal application path is session-only because the production persistence gate remains closed; session data may be recreated for verification and is not expected to survive process restart.
- Goal eligibility and analytics rules already defined in the canonical calculators remain unchanged.
- The installed emulator and managed Flutter workflow remain available for the integrated runtime check.
