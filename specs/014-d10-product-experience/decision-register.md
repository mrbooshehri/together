# D10 — Normative owner decision register

**Status:** D10.6.I2–I4 owner-approved, 2026-12-24. Normative for I5 A–G.
**Authority:** The latest owner prompt supersedes conflicting D10.5 decisions; see [UX Constitution](../../docs/design/UX_CONSTITUTION.md). This register does not alter canonical data owners or security gates.

| ID | Normative decision |
|---|---|
| DD-01 | Five permanent destinations, in order: Today, Calendar, Plans, Care, Insights. Your Space is a secondary management context. |
| DD-02 | Genuine floating five-slot dock on roots only; equal independent accessible targets; no opaque full-width dock panel; content may scroll beneath with full end clearance. Hide on focused secondary routes and keyboard editing. |
| DD-03 | Remove the permanent global FAB/action menu. Preserve all existing creation capabilities through contextual owner-local actions and canonical editors. |
| DD-04 | Keep primary destinations, collections and focused workspaces distinct; Back/origin and retained state are predictable. |
| DD-05 | Calendar is date/event-focused with compact Month/Year controls and a visible Schedule action opening a dedicated secondary workspace; no Schedule peer tabs. |
| DD-06 | Care has true in-place peer tabs Overview, Care Kit and Activities, each showing real content. |
| DD-07 | Your Space is secondary and grouped as About her, Your library, Quick access, Application. Activity Library has one canonical collection and two useful entries. |
| DD-08 | Settings is a compact grouped navigation index with dedicated focused settings pages for Appearance, Calendar, Notifications, Cycle settings, Privacy & security, Data management and About Together. |
| DD-09 | Use reusable grouped-list, responsive action, row and collection patterns; meaningful text wraps without truncation/shrinking/clipping. |
| DD-10 | Today remains day-first: actual Agenda, relevant suggestion, upcoming, Planning entry and recent Recorded Actions. Suggestions/preparation do not imply recorded actions. |
| DD-11 | Plans is a root workspace with true in-place Plans and Goals tabs. Plan workspaces remain intact; Goals are canonical independent records. |
| DD-12 | Insights is summary-first. It shows aggregate goal progress derived from effective Recorded Actions and offers month navigation in the relevant consistency/calendar experience. |
| DD-13 | Unified Reminders remains a privacy-safe read projection over distinct General and MessageReminder owners; no duplicate repository/content/occurrences or automatic message sending. |
| DD-14 | Schedule groups Occasions and unified Reminders under Scheduled moments; Availability and Calendar sources under Time management. External events stay read-only. |
| DD-15 | Cycle is a dedicated focused Care workspace with existing overview, record, history and settings capabilities. Global Settings links to the same Cycle-owned settings surface; Care retains local access. |
| DD-16 | Gregorian/Jalali is one global Settings → Calendar preference and applies consistently to user-facing dates, Cycle and Insights included. Presentation conversion must not rewrite canonical dates, recurrence anchors, scheduled occurrence times, instants or historical identities. |
| DD-17 | UX-R09 must distinguish dashboard period controls, consistency calendar and Monthly Reports. No redundant navigators or Reports redesign. D11 Reports and Reflection is proposal-only. |
| DD-18 | Responsive title/action patterns: one row if both naturally fit; otherwise full-width title then full-width action. No standalone small second-row action. One creation action per empty/populated state. |
| DD-19 | Keep meaningful counts only; remove decorative/redundant zero counts. Use readable theme-aware semantic icons, subtle group separators and clear destination affordances across the application. |
| DD-20 | UX-R10 period navigation capsule is one rounded compound control with canvas-background semantic fill, recessed in its parent surface; no raised fill, prominent border, elevation or shadow. Apply to compatible Calendar, Insights and date-picker navigators. Independent arrows retain accessible/pressed/focus/disabled behavior; synthetic light/dark comparison and owner visual acceptance are required. |
| DD-21 | Keep Together’s warm minimal editorial identity and existing token system. Typography directions are mapped to current roles and accessibility scaling; spacing uses 4/8/12/16/24/32 dp relationships. |

## Historical D10.5 decisions (superseded where conflicting)

The earlier four-root N1 dock, four-action global Quick Actions, Care hub with dedicated pages, grouped four-section Settings, and initial Calendar settings placement were accepted and implemented at their recorded D10.5/D10.6 boundaries. The latest owner decision supersedes these for I5. Preserve their historical evidence and unaffected behavior, but do not use them to block the five-root/contextual-creation/true-tab architecture.

## Binding constraints

Preserve canonical data ownership, offline-first/AI-free operation, user-authored actions, explicit consent and Cycle privacy, Calendar read-only defaults, mandatory application protections, `FLAG_SECURE`, session-only/production persistence gates, disabled normal notification delivery and all existing physical-device/security/release requirements. Use synthetic data only. Do not start D11 or H2–H3 without their separate boundary/approval.
