# Autonomous Development Policy

## Authority

The owner authorizes autonomous execution of the approved D0–D9 roadmap and the current C1–C6 completion checklist through bounded supervisor runs. Routine planning, implementation, technical decisions, approved UI implementation, testing, debugging, integration, documentation, local commits, authorized normal pushes and milestone progression do not require additional approval. Owner approval remains mandatory for new product decisions, security gate activation, physical-device intervention and final public release. Product requirements, architecture, security, privacy and release constraints remain binding.

## Development methodology

Follow `DEVELOPMENT_STRATEGY.md` and `.specify/memory/constitution.md`. The owner-authorized D0–D9 roadmap and C1–C6 remaining-work checklist remain the scope and ordering authority. Before each individual execution, establish one active deliverable with explicit scope, acceptance criteria, dependencies/blockers, proportional verification and a stopping point. A bounded supervisor run may progress sequentially after independent acceptance, or after recording a precise blocker and identifying independent eligible work. Keep detailed specifications limited to the active deliverable. Preserve accepted deliverables; reopen only for an evidenced defect or regression.

## Delegation

Use a subagent only when the active deliverable explicitly requires a distinct, bounded parallel responsibility. Do not create subtasks or parallel work by default. The lead agent owns integration and final verification. Do not introduce agent orchestration platforms or external agent services as project dependencies.

## Deliverable execution

For the active deliverable, inspect, implement, verify, resolve in-scope blocking defects, document actual results and stop at its defined completion boundary. The supervisor may then select the next eligible deliverable within the same bounded run. Never automatically start another supervisor run. Do not run repeated convergence loops: make a bounded evidence-based correction attempt, then stop when acceptance passes or report the blocker. Routine in-scope technical issues may be resolved within existing security constraints. Reopening accepted work requires evidence of a genuine defect or regression.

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

Maintain `HANDOVER.md` as a durable continuation checkpoint. Record implementation, verification, blockers and Git status when relevant. Identify the next eligible action and distinguish within-run progression from a new supervisor run. Keep historical handover evidence intact.

## Release boundary

Complete the Together 1.0 release candidate and its verification. Do not publicly release, publish or externally distribute the product without explicit owner approval. Do not modify this policy to expand authority.

## Methodology reconciliation

The owner approved bounded supervisor progression on 2026-12-22. Progression is limited to accepted deliverables or precise blockers with independent eligible work, within one supervisor run's fixed limits. This does not change product authority or any product, architecture, privacy, security, physical-device, or release gate.

## Local supervisor

Start one bounded run from the repository root with:

```sh
python3 tools/together_supervisor.py run
```

The default mission selects C2 first, then eligible C3 work. One invocation stops at its configured execution/time/progress limit or when no eligible work remains; it never starts another invocation. Validate the supervisor without starting a mission with `python3 -m unittest tools.test_together_supervisor`.
