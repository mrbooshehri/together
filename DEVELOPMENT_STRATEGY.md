# Together Development Strategy

**Authority:** Binding development methodology for all agents and contributors. Product requirements, approved architecture, privacy guarantees and security constraints remain binding. Changes to this strategy require explicit owner approval.

## Primary objective

Deliver a usable, functional product through incremental, meaningful releases. Measure progress by working user capabilities and tangible deliverables, not component, task, commit or test counts.

## Development methodology

Follow breadth-first, then depth-first development:

1. Establish the complete application skeleton.
2. Connect existing functionality.
3. Produce a usable, installable development application.
4. Complete individual functional sections.
5. Refine visual quality, performance and advanced behavior.

Do not perfect isolated infrastructure at the expense of product delivery.

## Deliverable-driven milestones

Every milestone defines a tangible deliverable, user-facing value, bounded scope, proportional acceptance criteria and a clear stopping point. Avoid recursively subdividing milestones unless technically necessary. Do not create separate implementation packages for every component or minor improvement.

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

## Scope and blocker management

Maintain one active implementation objective. Do not expand scope, refactor unrelated functionality or introduce speculative features without justification and approval. Address issues that block security, data integrity or the current deliverable. Record unrelated and non-blocking issues in the backlog. Avoid repeating unsuccessful recovery attempts without new evidence. Report genuine blockers and the shortest reasonable recovery path.

## Agent efficiency and reporting

Use focused repository inspection, concise implementation plans, existing infrastructure and relevant tests. At milestone completion, report what is usable, what changed, verification results, blockers, deferred issues, Git status and the next deliverable. Do not claim unverified functionality.

## Governance

This strategy applies to all agents and contributors. Existing product requirements, approved architecture, privacy guarantees and security constraints remain binding. Changes to this strategy require explicit owner approval.
