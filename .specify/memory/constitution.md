# Together Spec Kit Constitution

This constitution governs Spec Kit work in the existing Together application. It records existing approved requirements; it does not authorize product, architecture, privacy, security, or release-policy changes. When documents overlap, applicable product and security requirements remain binding. This constitution controls development method and traceability.

## I. Bounded Executions and Supervisor Runs

Every individual execution works on one active deliverable and states its scope, user or project value, acceptance criteria, dependencies, blockers, verification and stopping point before implementation. A bounded supervisor run may sequence multiple deliverables after independent acceptance, or after recording a precise blocker and identifying independent eligible work. Do not expand scope, add unnecessary subtasks or abstractions. Preserve accepted deliverables and do not reopen them without evidence of a genuine defect or regression. A supervisor run may not start another run automatically.

## II. Requirements and Traceability

Specifications must trace to approved Together requirements and the authoritative remaining-work checklist in `docs/development/DEVELOPMENT_PLAN.md`. Preserve D0–D4 and subsequent accepted deliverables and evidence. Use the existing D0–D9 roadmap; closure packages C1–C6 organize remaining work and do not form a competing roadmap. Do not retrospectively specify completed functionality or create detailed package specifications before that package becomes the active deliverable.

## III. Existing Architecture, Privacy, and Security

Together remains an Android-only, offline-first, privacy-first Flutter application. Use synthetic data only. Do not add a backend, AI, telemetry, advertising, tracking, automatic external communication, direct app networking, CI/CD, GitHub Actions, remote agents, or application runtime dependencies. Keep production personal-data persistence and notification delivery disabled until their mandatory security gates pass. Preserve consent, independent removal of sensitive Cycle information, read-only calendar defaults, fail-closed encrypted storage, and the requirement for physical-device security verification. Do not silently finalize encryption, synchronization, licensing, or visual-design decisions. Never imply that unlogged actions are failures or recommend medication.

## IV. Verification and Honest Status

Use verification proportional to the deliverable's risk and scope. Runtime verification is required for every user-facing implementation milestone; Dart tests alone are insufficient. Apply all approved Android, device, synthetic-data, and security verification requirements. Allow at most one convergence assessment and one correction attempt per acceptance gap unless new evidence changes the diagnosis; stop when acceptance passes or a blocker is established. Documentation-only checkpoint changes are not meaningful progress by themselves; substantive implementation, verified evidence, or closure of a previously outstanding requirement is required. Report results and limitations accurately.

Use status terms precisely: **implemented** means code or documentation exists; **verified** means the stated checks actually passed; **accepted** means the owner-approved acceptance boundary is satisfied; **gated** means a mandatory prerequisite prevents activation or acceptance; **deferred** means explicitly postponed work. These terms are not interchangeable. Never claim acceptance without actual evidence.

## V. Simplicity and Closure

Reuse existing Together code, architecture, design system, and approved requirements. Add no speculative infrastructure, duplicate roadmap, unnecessary abstraction, or unrelated refactor. A deliverable ends at its declared acceptance criteria and stopping point. Record outstanding items and shared blockers once in the authoritative checklist; do not loop through repeated cosmetic or convergence passes without new evidence.

## Governance

This constitution supplements `AGENTS.md`, `AUTONOMOUS_DEVELOPMENT.md`, `DEVELOPMENT_STRATEGY.md`, product requirements, approved architecture, and `docs/development/SECURITY_BACKLOG.md`. It cannot weaken or replace them. The owner alone may approve changes to product, architecture, privacy, security, platform, or release policy. The owner explicitly approved bounded supervisor progression and this methodology reconciliation on 2026-12-22; no product or security gate authority is expanded.

**Version**: 1.1.0 | **Ratified**: 2026-12-21 | **Last Amended**: 2026-12-22
