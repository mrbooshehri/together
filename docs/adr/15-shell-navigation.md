# ADR 15: Application shell navigation

Status: Accepted for Phase 2, 2026-11-29.

The owner approved Option A: four permanent destinations and a separate quick action. Use Flutter Navigator per destination within an IndexedStack, with typed action identifiers and a root modal. Branches retain presentation state and nested routes; inactive tickers are disabled. The system back order is modal, branch route, tab history, then platform exit at the Today root. Tapping the selected tab has no effect. System/light/dark appearance is an in-memory choice.

No routing package is needed for this scope. go_router and external entry routing may be reconsidered when real deep links, notifications or feature routes are approved. No deep-link handler, persistence, or feature functionality is implied by this decision. Individual pages still require separate design approval.
