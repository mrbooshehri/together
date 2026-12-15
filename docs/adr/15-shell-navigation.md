# ADR 15: Application shell navigation

Status: Accepted for Phase 2, 2026-11-29.

The owner approved Option A: four permanent destinations and a separate quick action. Use Flutter Navigator per destination within an IndexedStack, with typed action identifiers and a root modal. Branches retain presentation state and nested routes; inactive tickers are disabled. The system back order is modal, branch route, tab history, then platform exit at the Today root. Tapping the selected tab has no effect. At Phase 2, System/Light/Dark appearance was in-memory. Stage 3.2 supersedes that detail: appearance alone is now persisted as a non-sensitive setting; personal sessions remain in-memory.

No routing package is needed for this scope. go_router and external entry routing may be reconsidered when real deep links, notifications or feature routes are approved. No deep-link handler, personal-data persistence, or additional feature functionality is implied by this decision. Individual pages still require separate design approval.

## M0/M1 approved navigation amendments

The following owner-approved decisions supersede Phase 2's tab-history Back behavior while preserving the four-item shell and existing information architecture:

- Major destinations retain independent navigation histories. Selecting a different section changes the active destination only and never adds Android Back history.
- Back dismisses eligible modal/keyboard state, pops the active section hierarchy, returns any non-Today root to Today, and follows normal app exit at Today root.
- Planning owns one retained non-bottom-tab Navigator shared by its entry points.
- The four existing bottom-navigation destinations remain Today, Calendar, Care, and Insights. Agenda remains a secondary child workflow from Today or Calendar; Profile remains sheet-based and is not promoted to a tab. Planning is the only new retained non-tab navigation context in M1.
- Agenda is a secondary child workflow: Today → Agenda → Back returns to Today, Calendar → Agenda → Back returns to Calendar, and Agenda child pages pop to Agenda.
- Profile opens as the existing sheet. Message Treasury, Saved Ideas and Settings opened from Profile are full-page destinations; Back returns to the Profile sheet, and dismissing Profile returns to the originating section and route. Reuse existing Navigator/modal ownership and add no Navigator without a demonstrated requirement.
- App Preferences and Settings & Privacy are one Profile-owned Settings destination. Appearance continues using its existing single controller/storage path; Cycle settings remain Cycle-owned; Working Hours belongs to Availability/Planning.

**Owner clarification for M1:** preserve the current `AppDestination` set (Today, Calendar, Care, Insights), keep Agenda secondary with its existing entry points and behavior, and keep Profile sheet-based. M1 must not change the dock destinations or promote Agenda/Profile. It may improve stack ownership and Back behavior, and must add a retained non-tab Planning Navigator. No application implementation is implied by this decision record alone.

## R0 approved redesign target (2026-12-15; not implemented)

The approved redesign keeps the same four permanent dock destinations and the M1 hierarchical Back model, while adding a second independent retained secondary context for **Your Space** alongside Planning. The target dock is visible on browsing pages, including secondary destinations, and unavailable during modal interactions and active editors. Calendar, Care, Insights and Planning roots return to Today; Today root follows normal Android exit; Your Space root returns to its exact originating context. Contextual shortcuts and Quick Action completion/cancel return to their exact origin; editing temporarily replaces details and restores them.

M1 remains the current source behavior until the separately scoped R2 implementation. R0 does not add a Navigator or alter the shell. Session route/scroll/filter state is retained in process; after process restart browsing starts fresh at Today, not at a restored route. Open dock reselection and Planning/Your Space re-entry details remain unresolved. The full target and test scenarios are in `docs/architecture/NAVIGATION_AUDIT.md`.
