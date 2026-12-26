# Interaction standards

- Global navigation reflects user intent; contextual creation belongs beside the relevant content.
- Secondary pages expose clear parent context and predictable app/system Back behavior.
- Save, cancel, outside dismissal and dirty-state confirmation preserve draft and origin contracts.
- Application modal overlays use the root navigator and cover the full shell.
- Validation errors preserve input. Keyboard-visible editors keep fields and actions reachable; verify with the keyboard actually shown where possible.
- Never report a Recorded Action unless one was created. Never infer partner availability, consent or feelings.
- Cycle participation, concealment, history and independent deletion remain canonical and privacy-safe.
- Calendar, Today and Agenda share the application session's local clock. Current-day state refreshes on local midnight, application resume and parent/root return; deliberate historical dates and browsed periods remain selected until the user chooses Today.
- “Today” period navigation remains available whenever either the selected day differs from today or the displayed period differs in the active calendar system.
- Agenda week arrows move exactly seven local civil days and preserve the selected weekday. Its week starts on the same Monday-first convention used by Calendar and Cycle; selecting a date changes the selected day without changing canonical event dates.
- Agenda and Cycle current-day actions appear only when their selected day/period is away from the application-local current day. Returning from Agenda preserves the Calendar selection; choosing Today synchronizes selection and displayed period.
- All-day Agenda events appear under one “All day” section heading and use the standard event record presentation once. Timed events remain chronologically ordered and keep their real time.
- Rounded controls use clipped, theme-aware pressed/focus/hover feedback. Preserve visible focus, 48 dp touch targets, accessibility semantics and intentional long-press/tooltips.
- Calendar Month/Year selection switches content in place. Selecting a Year month opens that Month view; it does not open Agenda. Category selection remains unchanged when changing view or period, and `All` restores all sources/categories still allowed by source settings.
- Mutually exclusive selections use one traveling indicator, retarget continuously during rapid changes, preserve stable touch targets and honor reduced-motion settings. The indicator is decorative and adds no accessibility node.
- Planning and Care tab changes preserve the mounted workspace and use stable per-workspace storage identity. Restore each tab's prior scroll offset after switching; do not key the parent scroll view by the selected tab.
- No automatic interpersonal messages. No user data or production persistence/notification behavior outside approved gates.
- Do not consolidate all modals as incidental UI work; D10.6.H2–H3 is the established modal review/approval boundary.
- Weekly Agenda keeps its flexible localized week range beside the intrinsic recessed navigator at normal widths, allowing two lines and naming both years across a year boundary. Stack only after measured width/text-scale pressure; accessibility semantics retain both full endpoint dates.
- Responsive section actions preserve their role while reflowing: compact intrinsic on a fitting header row; comfortable normal full-width action when stacked. Never place a stretched compact-height pill on its own row.
- Public holiday month disclosure groups expand independently, expose expanded state, do not persist a preference, and may remain open together. Keep the start-month grouping stable for a period crossing a boundary and retain the whole period once.
- Reminder creation uses one Add reminder action and an option sheet. A missing occasion disables only Occasion reminder with an explanation. Delivery status distinguishes Android permission from Together's gate; the permission/settings route is Settings → Notifications.
- The sole standalone Calendar settings entry is Your Space → Settings → Calendar settings; Schedule must not expose a duplicate. Contextual Calendar source access may remain and converges on canonical settings. Source discovery/selection never requests access merely because the sheet opened.
- Date-picker sheets use the shared recessed navigator. Show Today when the draft date differs from today or the displayed active-calendar month differs from today's month; hide it only when both current-day conditions match. Today changes the draft and period but does not commit; Select commits, while Cancel/system Back preserve the parent editor. Disable an otherwise-visible Today accessibly when it violates selection bounds. Picker weekdays use the shared Monday-first convention. This supersedes the older always-visible picker shortcut rule; main Calendar behavior is unchanged.
- Public holiday browsing excludes elapsed periods, uses local civil dates, clips ongoing periods only in the projection, and clearly distinguishes remaining dates from the original official period. Never infer holidays or availability outside the dataset.
- A working-hours editor requires explicitly entered partner timezone and explicit shared-hours consent language; cancel/back do not save. Existing validation and domain semantics own the result.
- Action history shows only existing effective versions, grouped by recorded local date; correction history is expandable in detail. Plan cancellation stays a confirmed secondary menu action beside one primary valid lifecycle action.
- The shared time picker has one authoritative draft across the 5 min wheel and Exact fields. Keep selected wheel values, numeric fields, AM/PM and returned result synchronized, and retain non-five-minute precision until the user deliberately changes it.
- Direct action logging may save a one-time title/category/date/time/notes without a reusable Activity record. Library creation is explicit, unchecked by default; existing selected activity identity and correction provenance remain intact.
- A known commitment is edited in one sheet; opening date, start-time, end-time or timezone controls never commits intermediate edits. Explicit destructive confirmation is required for commitments, unavailable days and working-hours rules.
- Partner timezone is supplied only by the user. Timezone search uses the bundled, checksum-pinned GeoNames location index mapped to supported IANA IDs/Links, ranks exact/prefix ahead of bounded fuzzy results, and stores canonical IANA IDs. It runs offline and adds no location permission. The filtered cities15000 records provide Persian city aliases; complete language-tagged country alias coverage is not claimed. Source provenance is in `tools/timezone_index/README.md`.


## Typography and Today interactions

- A Today agenda record's time tile is read-only timing context. Keep any existing explicit completion action separate and preserve its session semantics; completion must not imply a Recorded Action was created.
- The shared Looking ahead card remains a real navigation affordance only where its callback navigates. Preserve the existing query, order, inclusion rules and visibility limits.
- Font fallback must preserve RTL and mixed-script bidi behavior; use semantic direction and accessibility labels rather than manually reversing strings. Date tile visible short labels do not replace full accessible dates.

- Calendar event detail presents the complete localized active-calendar date and actual time range/all-day state in one grouped surface; external events remain read-only. Source, notes and actions retain each record's supported semantics.
- A reminder's delivery-unavailable notice appears only while the conjunction of Together's current delivery gate and Android notification permission is not effective. A denied permission links to canonical Settings → Notifications only when the gate is open. A closed gate must not suggest permission changes can activate delivery.
- The Reminders All filter omits an empty Message reminders section; Messages retains its explanatory empty state and canonical Message Treasury path. Upcoming groups use only derived, resolvable occurrences and stable definition identity. View all/Show less changes local presentation only; it creates no occurrence and no notification.

## D10 global interaction contract — R19

- Every interactive surface has one owner for pressed feedback. Use the existing theme-aware overlay token and clip it to the component's real stadium, rounded card/row, segmented selection, date cell or icon-button shape. A no-op card body does not own a ripple; trailing menus remain separate targets.
- Pointer up/cancel, scroll gesture takeover, route removal and menu dismissal clear temporary pressed state. Keep keyboard focus visible, selected/disabled semantics truthful and long-press behavior available. Do not globally remove Material feedback.
- Record menus use a 48 dp ellipsis target and accessible record-specific action label. Menu dismissal never mutates a record. Destructive operation selection opens the existing confirmation; outside/back dismissal cancels.
- Page contextual actions align to the trailing edge in a separate row when needed; empty collections keep one in-card action. Ordinary enabled Save/Create actions use the sage primary style. Disabled validation state must remain disabled.
- Confirmation actions are ordered Cancel then confirm. They share width/height in a horizontal pair and reflow together to stacked geometry under width or text-scale pressure.
