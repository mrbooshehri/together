# Autonomous Development Policy

## Authority

The owner authorizes autonomous execution of the approved D4–D9 roadmap. Routine planning, implementation, technical decisions, approved UI implementation, testing, debugging, integration, documentation, local commits, authorized normal pushes and milestone progression do not require additional approval. Previous instructions requiring individual page, component or milestone approval are superseded for approved roadmap work. Product requirements, architecture, security, privacy and final release constraints remain binding.

## Development methodology

Follow `DEVELOPMENT_STRATEGY.md` and `.specify/memory/constitution.md`. The owner-authorized D4–D9 roadmap remains the product scope, but it does not authorize multiple active deliverables or automatic progression between them. Before implementation, establish one active deliverable with explicit scope, acceptance criteria, dependencies/blockers, proportional verification and a stopping point. Preserve accepted deliverables; reopen only for an evidenced defect or regression. Do not create detailed specifications for later packages in advance.

## Delegation

Use a subagent only when the active deliverable explicitly requires a distinct, bounded parallel responsibility. Do not create subtasks or parallel work by default. The lead agent owns integration and final verification. Do not introduce agent orchestration platforms or external agent services as project dependencies.

## Deliverable execution

For the active deliverable, inspect, implement, verify, resolve in-scope blocking defects, document actual results and stop at its defined completion boundary. Do not automatically start another deliverable after a test, review, commit, push or milestone completion. Do not run repeated convergence loops: make a bounded evidence-based correction attempt, then stop when acceptance passes or report the blocker. Routine in-scope technical issues may be resolved within existing security constraints. Reopening accepted work requires evidence of a genuine defect or regression.

## Owner-reserved decisions

Request explicit approval only for material product or architectural changes, scope expansion, privacy or security policy changes, new external services, paid commitments, licensing changes, platform expansion, destructive repository actions or final public release. Routine implementation decisions consistent with approved requirements are delegated.

## Verification

Use focused tests and representative integrated workflows. User-facing implementation milestones require runtime verification; Dart tests alone are insufficient. Run broader regression suites when justified by product or security risk. Accurately distinguish implemented, verified, accepted, gated and deferred work, plus passed, failed, unverified and unavailable checks. Preserve and classify known failures. Never conceal failures or claim unsupported acceptance.

## Security

Keep the production persistence gate closed until all documented mandatory security requirements pass. Use synthetic data only until that gate passes. Preserve SQLCipher encryption, Android Keystore protection, fail-closed behavior, consent, privacy and data integrity. Do not weaken security to achieve delivery. Unavailable physical-device or security verification remains explicitly unverified.

## Environment and Git

Use the existing local Android and Flutter environment, visible emulator and managed development scripts. Follow `AGENTS.md`. No remote builds, CI/CD, GitHub Actions, remote testing or unauthorized external infrastructure. Normal Git commits and authorized pushes are permitted. No force pushes, destructive resets, unauthorized branch changes or credential handling. Do not commit secrets, personal data or temporary verification artifacts.

## Blockers

Resolve ordinary technical blockers autonomously. Record non-blocking issues and continue. If a capability is blocked, continue independent authorized work where safe, but do not claim the blocked milestone is complete. Interrupt the owner only for genuine blockers requiring resources, permissions or a reserved decision.

## Continuity

Maintain `HANDOVER.md` as a durable continuation checkpoint. Record implementation, verification, blockers and Git status when relevant. Identify the next authorized action within the active deliverable, but do not use handover text to authorize automatic progression or restart completed work. Keep historical handover evidence intact.

## Release boundary

Complete the Together 1.0 release candidate and its verification. Do not publicly release, publish or externally distribute the product without explicit owner approval. Do not modify this policy to expand authority.

## Methodology reconciliation

This document's former automatic continuation instruction is superseded by the one-active-deliverable and stopping-point rules above and in `DEVELOPMENT_STRATEGY.md`. Existing approved product authority and all product, architecture, privacy, security, physical-device, and release gates remain unchanged.
