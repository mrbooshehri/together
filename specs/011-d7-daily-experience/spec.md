# Feature Specification: D7 Daily Experience Completion

**Feature Branch**: `011-d7-daily-experience`
**Created**: 2026-12-23
**Status**: Accepted at the synthetic session boundary
**Input**: Complete approved D7 functionality using canonical existing Today, Agenda, Recorded Actions, Goals, Insights, and Reports owners. Reuse accepted C4 evidence; never let a suggestion or completion control claim an action was recorded unless an explicit Recorded Action exists. Production persistence and normal notification delivery remain gated.

## Scope and user journeys

This acceptance closes D7's achievable functional scope. The existing Today and Agenda, explicit Quick Log, Activity History, Insights, Personal Goals, and monthly Reports workflows remain the canonical implementations. The only newly confirmed defect was demo Today completion copy that claimed an action had been recorded although it only changed local demo presentation.

### User Story 1 — Honest Today completion (P1)

When a user marks an optional Today demo prompt complete, Together describes only that local completion and does not create, imply, or count a Recorded Action.

**Acceptance scenarios**

1. Given the synthetic Today demo prompt, when Done is selected, then local completion changes and feedback says “Marked complete.”
2. Given no explicit Quick Log submission, when Today or Agenda completion changes, then canonical Recorded Action history is unchanged.
3. Given an explicit Recorded Action exists, Today recent moments and dependent projections continue to use that canonical record.

### User Story 2 — Shared daily reflection (P1; reused C4 acceptance)

Users can review contextual thoughts, the canonical daily agenda, recent effective actions, explicit Quick Log capture, Activity History, Goals, Insights, and monthly Reports without conflating plans, suggestions, agenda state, or actual actions.

**Acceptance scenarios**

1. Creation, correction, and deletion of an explicitly recorded synthetic action update Today, History, eligible goal progress, Insights, and monthly Reports consistently.
2. Available zero remains distinct from unavailable history; unknown origin/outcome data is not imputed.
3. Report and goal calculations remain read-only projections of effective canonical actions.

## Functional requirements

- **FR-001**: Today completion feedback MUST NOT claim an action was recorded unless an explicit canonical Recorded Action was created.
- **FR-002**: Today and Agenda completion MUST remain separate from Quick Log and must not mutate Recorded Action history.
- **FR-003**: Today recent moments, History, Goals, Insights, and Reports MUST project canonical effective actions and reflect correction/deletion through existing owners.
- **FR-004**: Contextual suggestions MUST retain approved consent, provenance, explicit-context, expiry, unavailability, and privacy filters; they MUST NOT log actions or create plans/reminders.
- **FR-005**: Daily Agenda MUST use the shared canonical schedule projection; temporary completion is not action history.
- **FR-006**: Goals and analytics MUST preserve eligibility, local period boundaries, unknown-versus-zero distinctions, and neutral non-scoring presentation.
- **FR-007**: Monthly Reports MUST remain read-only, use canonical effective action history, and preserve measured-zero/unavailable distinctions. Export remains gated by the existing data/security boundary.
- **FR-008**: Production persistence and normal notification delivery MUST remain disabled.

## Boundaries

No new screen, navigation destination, repository, data model, calculation, action source, or persistence path is introduced. Existing C4 action-reflection evidence is reused and is not repeated. Synthetic data only. D8 and security/release work are out of scope.
