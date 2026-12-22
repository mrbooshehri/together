# Together Development Strategy

**Authority:** Binding development methodology for all agents and contributors. Product requirements, approved architecture, privacy guarantees and security constraints remain binding. The owner explicitly approved bounded supervisor progression and this governance amendment on 2026-12-22.

## Primary objective

Deliver a usable, functional product through incremental, meaningful deliverables. Measure progress by working user capabilities, not component, task, commit or test counts. This objective does not authorize implementation beyond the active deliverable.

## Development methodology

Follow breadth-first, then depth-first development:

1. Establish the complete application skeleton.
2. Connect existing functionality.
3. Produce a usable, installable development application.
4. Complete individual functional sections.
5. Refine visual quality, performance and advanced behavior.

Do not perfect isolated infrastructure at the expense of product delivery.

## Deliverable-driven milestones

Every deliverable defines value, bounded scope, acceptance criteria, dependencies/blockers, and a clear stopping point before implementation. Each individual execution handles exactly one active deliverable. A bounded supervisor run may execute multiple deliverables sequentially after independent acceptance, or after recording a precise blocker and selecting independent eligible work. Avoid recursive subtasks and separate packages for components or minor improvements unless technically necessary. Preserve accepted deliverables; reopen them only for an evidenced defect or regression. A supervisor run never starts another supervisor run automatically.

## Shared component architecture

Use centralized reusable components, design tokens and interaction patterns across pages. Reuse existing implementations before creating new ones. Develop additional components when required by an actual user-facing workflow. Improve shared components centrally so dependent pages benefit automatically. Avoid duplicated implementations, speculative abstractions and unnecessary variants.

## Priorities

1. Security and data integrity.
2. Application structure and navigation.
3. Essential user workflows.
4. Functional completeness.
5. Usability improvements.
6. Visual refinement.

Defer non-blocking cosmetic issues to the backlog.

## Proportional verification

Match verification to risk and scope:

- Cosmetic changes: focused visual verification.
- Shared components: relevant component tests.
- Functional changes: targeted behavior and regression tests.
- Completed sections: integrated workflow verification.
- Product checkpoints: broader regression and runtime verification.
- Security and data integrity: rigorous mandatory verification.

Preserve existing tests. Avoid repeated full-suite runs, unnecessary builds, emulator restarts and duplicated acceptance cycles. Never bypass security requirements to accelerate delivery.

For user-facing implementation milestones, runtime verification is mandatory; Dart tests alone are insufficient. Allow at most one convergence assessment and one correction attempt per acceptance gap unless new evidence changes the diagnosis. Stop when acceptance criteria pass or a blocker is established. Report implemented, verified, accepted, gated, and deferred status separately; never claim acceptance without actual verification evidence.

## Scope and blocker management

Maintain one active implementation objective per execution. Do not expand scope, refactor unrelated functionality or introduce speculative features. Address issues that block security, data integrity or the current deliverable. Record unrelated and non-blocking issues in the authoritative remaining-work checklist. Avoid repeating unsuccessful recovery attempts without new evidence. Report genuine blockers and the shortest reasonable recovery path. Progression within the same run requires independent acceptance or a precise blocker plus independent eligibility.

## Agent efficiency and reporting

Use focused repository inspection, concise implementation plans, existing infrastructure and relevant tests. At each accepted checkpoint, update `PROGRESS.md` with the current deliverable, accepted and remaining deliverables, blockers, active agents, run execution count and elapsed time, latest Git checkpoint, and next eligible task. Do not report speculative completion percentages. Documentation-only checkpoint changes do not count as meaningful progress by themselves; require substantive implementation, verified evidence, or closure of a previously outstanding requirement. The supervisor may select the next eligible deliverable in the same bounded run. Stop when the run limit, mission completion, or an owner-intervention blocker is reached; never start another run automatically. Do not claim unverified functionality.

## Governance

This strategy applies to all agents and contributors. Existing product requirements, approved architecture, privacy guarantees and security constraints remain binding. This amendment changes only bounded development methodology. It does not change product, architecture, privacy, security or release policy.
