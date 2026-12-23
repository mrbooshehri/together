# D10.1 Research Notes

**Date:** 2026-12-23  
**Method:** read-only source and documentation review plus non-destructive emulator status/accessibility-hierarchy inspection. No external UX benchmark was used; no new library or platform API is being selected.

## Evidence sources

- Product and governance: `docs/product/PRD.md`, `docs/product/ROADMAP.md`, `docs/product/ACCEPTANCE_CRITERIA.md`, `docs/development/DEVELOPMENT_PLAN.md`, `.specify/memory/constitution.md`.
- Approved design identity and components: `docs/design/DESIGN_PRINCIPLES.md`, `DESIGN_SYSTEM.md`, `DESIGN_APPROVALS.md`, current design showcase assets, `apps/mobile/lib/design_system/`.
- Screen/history inventory: `docs/design/SCREEN_INVENTORY.md`, `docs/architecture/NAVIGATION_AUDIT.md`, D0–D9 current acceptance matrices and D9 handover entry.
- Current source: `apps/mobile/lib/app/app_shell.dart`, `features/today/`, `features/calendar_page.dart`, `features/calendar/`, `features/care/`, `features/insights/`, `features/scheduling/`, `features/messages/`, `features/ideas/`, `features/space/`, `app/shell_widgets.dart` and shared design components.
- Accessibility/responsive evidence: existing shell accessibility, responsive, design showcase, Calendar/RTL, form and D9 tests. These establish tested constraints, not product usability.
- Emulator: existing `emulator-5554`, installed package `dev.together.together`, running managed session, visible Care Activities page and shell destinations via UI hierarchy. No interaction or settings changes were made.

## Findings and conclusions

1. **Calendar hierarchy:** `CalendarModeControls` places Month/Year and Gregorian/Jalali segmented controls in the same control cluster. Owner-reported attention and vertical-height concerns are consistent with the source structure. This is the clearest confirmed D10 candidate.
2. **Care selector semantics:** the Activities segment routes to a separate full page while Overview and Care kit remain Care page content. The UI’s peer selection presentation therefore does not match navigation outcome.
3. **Navigation:** current shell has four permanent branch navigators and retained Planning and Your Space navigators. Route behavior often deliberately returns to the context of entry. The route mental model is not validated by the D9 suite; future work must map journeys before changing architecture.
4. **Localization:** current app registers English as its only locale. Jalali date calculations and RTL/responsive testing exist, but no Persian locale is shipped. Whether Persian should be supported and how calendar labels should follow the selected date system are owner questions.
5. **Content hierarchy:** Today, Insights and Your Space expose several distinct outcomes in vertical lists. Insights has repeated explanation in the unavailable-history state. Source confirms structure; whether density materially slows the user is not established without visual/scenario review.
6. **Cross-feature language:** general reminders and message-linked reminders are contextually separate and canonically correct, but share user-facing “reminder” wording. Better labeling may be warranted; merging storage or automatically sending messages is not proposed.
7. **Existing strengths:** warm editorial palette, shared components/tokens, root modal coverage, adaptive text/RTL structure, consent-sensitive Cycle states, read-only Calendar sources, honest unavailable states and lack of fabricated normal data.

## Unresolved research questions

- Which tasks are most frequent/important across the seven owner-provided scenarios, and where do users expect entry and return?
- Is Persian language support an approved product requirement? If so, should changing Calendar date system affect language, formatting, week start, digits or labels independently?
- Does the owner prefer Calendar’s date-system selector as a secondary Calendar control or in Settings? No preference was invented.
- Should Care Activities be visually represented as a page link or should its destination become an in-page section? No implementation choice was made.
- Are sources and reminders discoverable enough in practice? The source suggests potential friction, but no participant task data was collected.
