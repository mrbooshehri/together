# Feature Specification: Integrated Care Completion

**Feature Branch**: `[008-integrated-care-completion]`

**Created**: 2026-12-22

**Status**: Partially verified; contextual preference runtime acceptance blocked

**Input**: User description: "$speckit-specify Start C4 — Integrated Care completion. Baseline: 7757103. Follow the approved Together constitution and Spec Kit methodology. Complete the remaining approved D6 Care workflows, with a coherent experience across Care Overview, Care Kit, Activities, preferences, Cycle consent and Care reminders. Reuse canonical Care data and existing shared components. Keep Care Kit readiness consistent with recorded quantities, minimum stock thresholds and expiry dates. Distinguish unknown quantity from zero stock. Complete missing approved connections between Care Overview, inventory, activities, contextual preferences and reminders. Reuse the canonical reminder manager rather than introducing another reminder collection. Preserve explicit Cycle consent, concealment, withdrawal and independent deletion behavior. Do not infer health conditions, provide medical advice or create reminders automatically. Review current implementation and existing acceptance evidence. Implement only genuinely missing functionality or identified defects. Acceptance: verify integrated synthetic workflow—create/update inventory and inspect readiness changes; use an explicit preference and corresponding Care activity; verify contextual information follows visibility rules; create/manage a user-authored Care reminder; confirm delivery remains unscheduled. Reuse previous Cycle, inventory and action-history verification where applicable. Keep production persistence and notifications disabled; preserve owner lock and calendar preferences; never uninstall or clear/reset emulator data; safe host tests and normal app UI; do not redesign Care/refine unrelated components. Bounded convergence. Update progress and remaining-work records. Build/install APK only if code changes are required. Commit/push normally. Stop after integrated Care acceptance."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Review and maintain Care Kit readiness (Priority: P1)

As a user, I want to record Care Kit quantities and expiry dates and see the resulting readiness in Care Overview so that I can review what I have without Together guessing missing information.

**Why this priority**: Inventory and readiness are the core Care Overview connection and are needed before the broader workflow can be accepted.

**Independent Test**: In a synthetic session, add or edit an item with known, zero, or unknown quantity, a minimum stock threshold, and an expiry date; inspect Care Kit and Care Overview after each change.

**Acceptance Scenarios**:

1. **Given** a recorded item quantity and minimum stock threshold, **When** the user saves a quantity below, at, and above the threshold, **Then** Care Kit and Care Overview show consistent low, out-of-stock, and adequate states.
2. **Given** an item whose quantity has not been counted, **When** the user reviews readiness, **Then** it remains distinct from an explicitly recorded zero quantity.
3. **Given** an item with an expiry date, **When** that date is expired, within the existing review window, or outside it, **Then** the affected readiness summary follows the recorded date and current local date without health or treatment judgment.

---

### User Story 2 - Apply explicit preferences in Care activities (Priority: P1)

As a user, I want an activity to show a preference I explicitly recorded for its context, while sensitive Cycle context stays hidden unless its approved consent and visibility conditions allow it.

**Why this priority**: The connection helps a user act on their own recorded preference without inferring needs or exposing concealed Cycle information.

**Independent Test**: Create or select an activity and a contextual preference, inspect the activity detail, then verify expiry, context mismatch, Cycle consent, concealment, and withdrawal behavior using existing evidence where sufficient.

**Acceptance Scenarios**:

1. **Given** an active user-authored preference whose explicit category and context match an activity, **When** the user opens the activity details, **Then** the preference is shown as contextual information and does not become an automatic recommendation or action.
2. **Given** an expired or context-mismatched preference, **When** the user opens an activity, **Then** unrelated preference information is not presented as applicable.
3. **Given** a Cycle-specific preference, **When** consent is absent or withdrawn, or Cycle information is concealed, **Then** the preference remains hidden; non-Cycle preferences remain independently available.

---

### User Story 3 - Manage a Care reminder (Priority: P1)

As a user, I want to author and manage a reminder associated with Care so that I can keep a personal note for later without Together creating it automatically or implying delivery is active.

**Why this priority**: Reminders complete the explicit user-action loop while preserving the approved delivery gate.

**Independent Test**: Create, edit, disable or delete one synthetic Care reminder through the existing reminder destination and inspect its retained state and delivery disclosure.

**Acceptance Scenarios**:

1. **Given** a user-authored Care reminder, **When** the user creates or edits it, **Then** it is available through the existing canonical reminder manager and Care Overview links to that same reminder state.
2. **Given** a suggestion, inventory state, preference, or Cycle event, **When** it is displayed, **Then** no reminder is created without an explicit user action.
3. **Given** a saved reminder while normal notification delivery is gated, **When** the user reviews it, **Then** the UI states that delivery is not scheduled and no notification is delivered.

### Edge Cases

- An inventory item has unknown quantity versus a quantity explicitly set to zero.
- Quantity equals the minimum threshold, falls below it, or is above it; an item can independently be expired and out of stock.
- An expiry date is absent, today, within the configured review window, or beyond it.
- A preference is expired, has multiple contexts, unknown provenance, or a context that differs from the activity; do not infer missing context or provenance.
- Cycle-specific context is concealed, consent is withdrawn, or records are independently deleted; no Cycle detail leaks through activities or reminders.
- The user edits, disables or deletes a reminder; inventory or preferences must not create one implicitly.
- Reminder state is available but delivery remains disabled by the production gate.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Users MUST be able to create and update synthetic Care inventory items through the existing Care Kit workflow and inspect corresponding Care Overview readiness.
- **FR-002**: Readiness MUST derive from recorded quantity, minimum stock threshold and expiry date, and MUST distinguish unknown quantity from explicitly recorded zero.
- **FR-003**: The user MUST be able to use an explicitly recorded, applicable preference as contextual information alongside a matching Care activity; Together MUST NOT infer a preference, health need, or action.
- **FR-004**: Preference presentation MUST respect recorded author/provenance, explicit context and expiry; Cycle-specific information MUST remain subject to explicit consent, concealment, withdrawal and deletion rules.
- **FR-005**: Care reminders MUST be authored and managed through the existing canonical reminder experience; Together MUST NOT create reminders from inventory, preferences, suggestions, or Cycle data.
- **FR-006**: Saved reminders MUST remain clearly distinguished from scheduled/delivered notifications while the production notification gate is closed; normal-mode delivery MUST remain disabled.
- **FR-007**: Inventory, preference, reminder and Cycle changes MUST update their existing Care presentations without introducing a second Care reminder collection or duplicating canonical records.
- **FR-008**: Care copy MUST not infer health conditions, recommend treatment or disclose concealed Cycle information.
- **FR-009**: Acceptance MUST use synthetic data only, preserve owner preferences, and leave production persistence and notifications disabled.
- **FR-010**: This deliverable MUST reuse approved Care screens and shared components and MUST NOT redesign Care or expand into unrelated work.

### Key Entities

- **Care Inventory Item**: A user-authored item with explicit category, optional quantity/unit, minimum stock threshold and optional local expiry date.
- **Care Preference**: A user-authored preference with provenance, one or more explicit contexts, expiry and optional note.
- **Cycle Consent and Visibility State**: The user's explicit permission, concealment and withdrawal state governing access to sensitive Cycle information.
- **Care Reminder**: A user-authored reminder definition in Together's canonical reminder experience, separate from actual notification delivery.
- **Care Readiness Summary**: A projection of recorded inventory values and dates; it does not assess health or treatment needs.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: One synthetic inventory item changes consistently across Care Kit and Care Overview when its quantity crosses its minimum threshold or its expiry status changes.
- **SC-002**: Unknown quantity and explicit zero stock are visibly distinguishable in inventory and readiness summaries.
- **SC-003**: An explicitly matching active preference is visible with its Care activity, while expired, mismatched, concealed or non-consented Cycle context is excluded from that view.
- **SC-004**: A user can create and manage one Care reminder through the existing reminder destination; no implicit reminder is created by the tested Care workflow.
- **SC-005**: The reminder remains saved as user-authored state while the interface confirms delivery is not scheduled and normal notification delivery stays disabled.
- **SC-006**: The integrated Android workflow and focused safe host tests pass without changing owner lock/calendar preferences or production security gates.

## Assumptions

- Existing Care Kit, Care Overview, shared preference and activity workflows, Cycle controls and canonical reminder manager are the approved sources; no new repository, screen or reminder collection is needed.
- Existing approved stock thresholds, expiry review window, Cycle consent and deletion rules, and reminder semantics remain unchanged.
- Normal application mode uses synthetic session state while production persistence is gated; process-restart durability is not part of this acceptance.
- Previously accepted Cycle, inventory, activity-history and notification-gate evidence may be reused when it directly covers a stated criterion; uncovered connections require current verification.
- The owner emulator must be protected from all test-runner procedures that could uninstall the app or alter its data; host tests and normal UI are used.
