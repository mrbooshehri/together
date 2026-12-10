# ADR 15: Application shell navigation

Status: Accepted for Phase 2, 2026-11-29.

The owner approved Option A: four permanent destinations and a separate quick action. Use Flutter Navigator per destination within an IndexedStack, with typed action identifiers and a root modal. Branches retain presentation state and nested routes; inactive tickers are disabled. The system back order is modal, branch route, tab history, then platform exit at the Today root. Tapping the selected tab has no effect. At Phase 2, System/Light/Dark appearance was in-memory. Stage 3.2 supersedes that detail: appearance alone is now persisted as a non-sensitive setting; personal sessions remain in-memory.

No routing package is needed for this scope. go_router and external entry routing may be reconsidered when real deep links, notifications or feature routes are approved. No deep-link handler, personal-data persistence, or additional feature functionality is implied by this decision. Individual pages still require separate design approval.

## M0/M1 approved navigation amendments

The following owner-approved decisions supersede Phase 2's tab-history Back behavior and the four-item shell implementation for future M1 work:

- Major destinations retain independent navigation histories. Selecting a different section changes the active destination only and never adds Android Back history.
- Back dismisses eligible modal/keyboard state, pops the active section hierarchy, returns any non-Today root to Today, and follows normal app exit at Today root.
- Planning owns one retained non-bottom-tab Navigator shared by its entry points.
- App Preferences and Settings & Privacy are one Profile-owned Settings destination. Appearance continues using its existing single controller/storage path; Cycle settings remain Cycle-owned; Working Hours belongs to Availability/Planning.

**Verified implementation discrepancy at the M1 source baseline:** `AppDestination` still contains Today, Calendar, Care, Insights; Agenda is secondary and Profile is a sheet. The M1 target names Today, Agenda, Calendar, Care, Profile, but does not state how Insights remains accessible/owned. This target list requires owner clarification before changing the dock or moving Insights. No implementation is implied by this decision record.
