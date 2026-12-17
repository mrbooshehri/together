# Autonomous Development Policy

## Authority

The owner authorizes autonomous execution of the approved D4–D9 roadmap. Routine planning, implementation, technical decisions, approved UI implementation, testing, debugging, integration, documentation, local commits, authorized normal pushes and milestone progression do not require additional approval. Previous instructions requiring individual page, component or milestone approval are superseded for approved roadmap work. Product requirements, architecture, security, privacy and final release constraints remain binding.

## Development methodology

Follow `DEVELOPMENT_STRATEGY.md`. Prioritize usable deliverables, existing functionality, shared components, canonical application state and proportional verification. Maintain one active milestone. Avoid recursive subtasks, unnecessary abstractions, speculative infrastructure and repeated cosmetic acceptance cycles.

## Delegation

Use available local subagents selectively for bounded implementation, testing, UX, architecture and security responsibilities. The lead agent owns integration and final verification. Coordinate shared-file ownership and avoid conflicting concurrent modifications. Do not introduce agent orchestration platforms or external agent services as project dependencies. If subagents are unavailable, continue independently. Subagent failure is a recoverable internal event, not an owner-intervention checkpoint. The lead agent remains responsible for completing delegated work.

## Autonomous progression

For each milestone, inspect, implement, verify, correct blocking defects, document, build, commit, push and continue automatically. Do not wait for routine owner acceptance. Analysis, subagent completion, commits and milestone completion are continuation points, not stopping points. Keep completed milestones closed unless a genuine regression or dependency requires correction. Routine technical failures must be investigated and resolved autonomously within existing security constraints.

## Owner-reserved decisions

Request explicit approval only for material product or architectural changes, scope expansion, privacy or security policy changes, new external services, paid commitments, licensing changes, platform expansion, destructive repository actions or final public release. Routine implementation decisions consistent with approved requirements are delegated.

## Verification

Use focused tests and representative integrated workflows. Run broader regression suites at meaningful product checkpoints and when justified by architectural or security risk. Accurately distinguish passed, failed, unverified and unavailable requirements. Preserve and classify known failures. Never conceal failures or claim unsupported acceptance.

## Security

Keep the production persistence gate closed until all documented mandatory security requirements pass. Use synthetic data only until that gate passes. Preserve SQLCipher encryption, Android Keystore protection, fail-closed behavior, consent, privacy and data integrity. Do not weaken security to achieve delivery. Unavailable physical-device or security verification remains explicitly unverified.

## Environment and Git

Use the existing local Android and Flutter environment, visible emulator and managed development scripts. Follow `AGENTS.md`. No remote builds, CI/CD, GitHub Actions, remote testing or unauthorized external infrastructure. Normal Git commits and authorized pushes are permitted. No force pushes, destructive resets, unauthorized branch changes or credential handling. Do not commit secrets, personal data or temporary verification artifacts.

## Blockers

Resolve ordinary technical blockers autonomously. Record non-blocking issues and continue. If a capability is blocked, continue independent authorized work where safe, but do not claim the blocked milestone is complete. Interrupt the owner only for genuine blockers requiring resources, permissions or a reserved decision.

## Continuity

Maintain `HANDOVER.md` as a durable continuation checkpoint. Before session termination or execution limits, record current implementation, pending changes, verification, blockers, Git status and next concrete action. A replacement agent must resume without reconstructing project context through the owner. Maintain accurate handover records so interrupted sessions resume without repeating completed work.

## Release boundary

Complete the Together 1.0 release candidate and its verification. Do not publicly release, publish or externally distribute the product without explicit owner approval. Do not modify this policy to expand authority.
