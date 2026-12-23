# Implementation Plan: D10 — Product Experience & Design System Coherence

**Branch**: `014-d10-product-experience` | **Date**: 2026-12-23 | **Spec**: [spec.md](./spec.md)

## Summary

D10 is an owner-approved product-experience milestone after accepted D0–D9 and before production security completion and feature freeze. D10.1 completed as a read-only whole-app UX audit. This bounded execution completes D10.2 scenario analysis, D10.3 candidate IA/navigation review and D10.4 interaction/design-system rules. It is documentation/design analysis only. D10.5 concepts remain owner-review material; D10.6 implementation and D10.7 integrated acceptance are unstarted.

The analysis deliverables are [journeys.md](./journeys.md), [information-architecture.md](./information-architecture.md), and [interaction-review.md](./interaction-review.md), building on [ux-audit.md](./ux-audit.md). They contain current journey maps, candidate target journeys, current/proposed IA, a complete dock/Quick Actions visibility matrix, a navigation-model comparison, proposed shared interaction rules, issue traceability and D10.5 concept briefs.

## Technical Context

**Language/Version**: N/A; documentation/design analysis only
**Primary Dependencies**: Existing Together source and product/design evidence; no new dependencies  
**Storage**: No application storage access or mutation  
**Verification**: Current route/component source review against D10.1 and accepted D0–D9 records; documentation consistency and diff review. No app test, build or runner is appropriate; no runtime UX claims are added.
**Target Platform**: Existing Android application, inspected non-destructively  
**Project Type**: Flutter Android application; D10.1–D10.4 change product/design documentation only
**Performance Goals**: No performance behavior changed or measured
**Constraints**: Preserve D0–D9, normal app installation, app data, owner settings, permissions, `FLAG_SECURE` and all security gates  
**Scale/Scope**: Seven owner-specified journeys, current and candidate information architecture, dock/Quick Actions behavior and shared interaction rules

## Constitution Check

- **Bounded work:** PASS — D10.1 audit only; explicit stop before D10.2.
- **Traceability:** PASS — Spec Kit feature 014 and source/product/design evidence cited in the audit.
- **Architecture/privacy/security:** PASS — no source change, personal-data read, feature behavior or gate activation.
- **Runtime safety:** PASS — read-only emulator/package/hierarchy inspection; no route action, permission change, screenshot, reset, uninstall or cleanup.
- **Owner approval:** PASS — redesign ideas are directions only; D10.5 requires explicit owner approval before D10.6 implementation.
- **Accepted work:** PASS — D0–D9 acceptance records remain unchanged and authoritative.

## D10 work-package sequence

| Package | Deliverable | Dependency / gate | Current status |
|---|---|---|---|
| D10.1 | Comprehensive product UX audit | Current source and recorded evidence | **Complete** |
| D10.2 | Scenario-driven user journey analysis | D10.1 findings; bounded journey scenarios | Analysis complete; acceptance requested |
| D10.3 | Information architecture and navigation review | D10.2 journey evidence; preserve accepted navigation unless approved | Proposal complete; acceptance requested |
| D10.4 | Design-system and interaction consistency review | D10.1–D10.3 evidence | Proposal complete; acceptance requested |
| D10.5 | Proposed UX concepts and owner approval | D10.2–D10.4 proposals; owner decision required | Not started; owner review gate |
| D10.6 | Incremental implementation of approved designs | Only explicitly approved D10.5 concepts, each in bounded work | Not started |
| D10.7 | Integrated product-experience acceptance | Approved implementations, preserved gates and emulator runtime checks | Not started |

## Phase 0 — Research findings

See [research.md](./research.md). This audit requires no library/platform API decisions. Current source evidence confirms the two owner observations and English-only localization coverage. User impact for scan order, route mental model, source discoverability, reminder mental models, forms and Care density remains partially hypothetical until journey review and visual/runtime evaluation.

## Phase 1 — D10.1 artifacts

- `ux-audit.md`: current screen/navigation inventory, issue register, patterns, strengths, seven-scenario map, prioritized backlog, approval decisions and coverage gaps.
- `acceptance-status.md`: D10.1 status and gates; D10 as a whole remains in progress.
- `quickstart.md`: read-only validation procedure and stopping boundary.
- `tasks.md`: bounded D10.1 audit/doc tasks only; future packages remain in the milestone table above.
- No data model or application contracts are needed for a read-only audit. No application source files are in the change set.

## Phase 2 — D10.2–D10.4 analysis artifacts

- journeys.md: seven source-grounded current journeys and proposed target journeys with uncertainty explicitly labeled.
- information-architecture.md: current/candidate IA, all four navigation-model comparisons, current and candidate dock/Quick Actions visibility matrices, route/back/architecture implications and owner decisions.
- interaction-review.md: proposed shared rules, DS-01–DS-09 register, prioritized D10.5 concept shortlist and tradeoffs.
- acceptance-status.md: separate D10.2, D10.3 and D10.4 criteria and status.
- No application code, design asset, app data, setting, permission, security control or emulator state is changed.

## Project Structure

```text
specs/014-d10-product-experience/
├── spec.md
├── plan.md
├── research.md
├── ux-audit.md
├── acceptance-status.md
├── quickstart.md
├── tasks.md
└── checklists/requirements.md

docs/product/ROADMAP.md
docs/product/ACCEPTANCE_CRITERIA.md
docs/development/DEVELOPMENT_PLAN.md
docs/development/HANDOVER.md
docs/design/SCREEN_INVENTORY.md
PROGRESS.md
```

## Risks and decisions

- Screenshots are unavailable while `FLAG_SECURE` remains enabled. No weakened security or screenshot workaround is permitted.
- Existing design docs contain historical R0 baselines. Current source and D0–D9 acceptance evidence take precedence; source-backed discrepancies are called out instead of silently rewriting historical records.
- Persian locale scope, calendar preference placement, Care selector semantics and any material route change need owner approval in later D10 packages.
- Production persistence, notification delivery, physical-device requirements and public release remain outside D10.1 and retain their existing mandatory status.

## Stop condition

Stop after D10.2, D10.3 and D10.4 are independently recorded as complete for the analysis boundary and their artifacts pass scope/evidence review. Present D10.5 decisions to the owner. Do not implement source or select a final navigation/visual design.
