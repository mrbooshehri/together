# Component standards

Reuse components from `apps/mobile/lib/design_system/components/` and tokens from `tokens/tokens.dart`.

- Use `TogetherSegmentedControl` only for mutually exclusive peer states switching in place.
- Use `TogetherGroupedListCard` and `TogetherGroupedRow` for related destinations and settings.
- Use `TogetherContextualAction`, `TogetherButton` and `TogetherResponsiveActionHeader` for creation and section actions; retain responsive A/C behavior.
- Use `TogetherSectionAction` for concise, clearly navigable secondary destinations.
- Use `TogetherPeriodNavigator` for approved Calendar/Insights period navigation; preserve the recessed canvas capsule.
- Reuse `TogetherPeriodNavigator` for Calendar Month, Calendar Year, weekly Agenda, Cycle month and Insights period navigation. Keep the context-specific step size and conditional current-period behavior; do not add screen-local arrow capsules.
- Place Calendar and weekly Agenda category indicators inside each date-cell shape. Reserve the indicator band so day-number geometry remains unchanged when categories are added. Keep every marker contained by selected/current-day cell treatments and fit multiple categories without overflow.
- Agenda uses one weekly calendar card with Monday-first date cells, a shared period navigator, selected-day heading and scheduled sections. Cycle retains its status legend and existing range semantics while using the shared monthly navigator.
- Calendar places full-width `CalendarModeControls` immediately before, outside `CalendarUnifiedViewCard`; its two equal segments align with the card's outer edges. The card holds one `TogetherPeriodNavigator` and one shared responsive body. At comfortable normal scale target about 264 dp: distribute height across five Month rows, compact six-week rows, or four Year rows. Keep filters and Coming up outside and stable. Year uses equal 60–64 dp normal-scale tiles where full measured names fit, with subtle unselected surfaces, selected sage and category markers, not counts/placeholders. Grow only for actual localized/accessibility text needs.
- Use `CalendarFilterChips` as the sole category color key and filter. Use three equal columns/two rows when labels fit, otherwise two columns. Pills use 8 dp gaps, about 42 dp visual height and at least 48 dp targets; they are equal width and height in each layout. Selected uses sage and dark ink, never black. Each non-All chip retains its semantic dot and readable label. Apply the same filtered projection to Month, Year and Coming up, and preserve the choice across period/view changes. These are filters, not traveling selections.
- Use shared fields, date/time controls, modal helpers and theme. Do not create local copies of existing patterns.
- Keep empty, filtered-empty, unavailable, concealed, disabled, error and populated states semantically distinct.
- Use TogetherCard's established `featured`, `standard`, `compactRecord` and `inlineSupporting` variants for informational/empty, neutral, record and supporting surfaces. Align record identity/metadata and show a trailing chevron only for navigation; use a tonal leading icon container for feature destinations. Do not add a competing card family without an approved need.
- Use `TogetherIconography`/`TogetherSymbolIcon` for shared semantic glyphs. Keep common mappings centralized; feature-specific status/category and Android-platform glyphs may remain specific.
- For rounded custom interactions, place `InkWell` inside a matching clipped `Material` shape and use `TogetherInteractionFeedback`; keep focus and selected semantics and at least 48 dp interactive targets.
- Mutually exclusive peer selections use `TogetherSegmentedControl` and its whole-surface traveling selection. Keep the control mounted while its value changes; use a stable parent key and preserve workspace state. The message reminder schedule-kind selector also uses this component. Do not animate filters, independent toggles, action buttons, multi-select chips, option-card pickers or destructive choices.
- Empty-state primary actions are full-comfort sage buttons (minimum 48 dp) inside the state card; compact contextual actions belong in populated section headers. Keep card gutter, width and content padding owned by the parent exactly once.
- In informational and empty-state cards, an optional leading icon and title share a horizontal row; align them vertically within 2 dp. Supporting text begins below the row, and creation actions follow supporting text. Preserve `Saved Ideas`' semantic cream icon treatment while keeping its heading aligned.
- Form field state, validation, Save/Cancel, dirty confirmation and origin restoration follow the owning workflow.
- Current owner review items are not implicit component requirements until resolved by the owner.

## G5 secondary-page components

- Action geometry has three roles: compact contextual header (32–36 dp visible, intrinsic), comfortable normal in-card (minimum 48 dp, intrinsic), and full-width standalone (minimum 48 dp, normal icon/type, centered content group). `TogetherResponsiveActionHeader` chooses the compact inline role only when measured content fits; stacked fallback uses normal full-width geometry.
- `TogetherFilterPill` is the shared category-filter surface. Selected state is semantic sage + accessible dark foreground in either theme; unselected stays neutral. Preserve category dots only where their meaning is part of the filter. Keep touch targets at least 48 dp and clip feedback to the pill.
- Public holidays use one information card and one surface per calendar month; period rows are plain grouped rows, not nested cards. Periods are grouped once by their start month and use complete existing dates/counts.
- Reminders keep a compact permission/delivery status and route settings requests through the canonical Notifications settings. One Add reminder choice sheet dispatches only to existing General/Occasion editors. Message-linked reminder records stay in Message Treasury ownership.
- Calendar settings has one standalone entry at Your Space → Settings → Calendar settings. Schedule does not duplicate that destination; only contextual Calendar source management remains where needed. Its source row opens the existing staged sheet; opening it does not request permission.
- Every date-picker sheet uses the shared recessed period navigator with displayed active-calendar month/year, visible Today, previous and next. Today updates only the draft; bounds may disable it with an accessible explanation. Monday-first week alignment matches the main Calendar, and cancel/back preserves the parent draft.
- Public holidays show today/upcoming and the remaining dates in an ongoing existing period only. Group by original start month, retain one complete period, do not rewrite source data, and distinguish supported-empty from unsupported coverage.
- Availability schedule cards use a shared subject-aware editor. User timezone may use existing configured data; partner timezone must be explicitly supplied and is never inferred. Schedules remain distinct canonical records.
- Action history shows effective latest versions grouped by recorded local date; correction versions remain accessible in the expanded detail history. Special Plan details keep one Preparation context, a grouped destination card for special-plan subworkspaces, and the actual valid lifecycle action; no domain records are merged.
- `CalendarEventCard` owns compact date tile, title, category/timing metadata and optional navigation affordance for equivalent upcoming record projections. Use the shared active-calendar `shortMonth` formatter; do not shorten arbitrary strings.

## G4 pixel geometry assertions

- Root dock indicator bounds equal the selected equal-width slot at all five indices: `left = i*(W/5)`, `top = 0`, `width = W/5`, `height = H`; radius is `min(W/5,H)/2` for every slot and the dock clips to its outer stadium. A single centered icon/label column uses a stable 24 dp icon slot and 6 dp gap; labels share baselines and targets do not shift on selection.
- Calendar Month body height divides the space after weekday header/gap by the exact visible week count `ceil((offset + days)/7)`. Assert five/six week row heights, first/last row bounds and intentional 20 dp card bottom padding. There is no invisible sixth row or blank spacer beneath actual content.
- Calendar Year has exactly 3 columns and 4 rows; row gap is 8 dp and tile height is derived from shared body height. Empty labels are centered vertically and horizontally. Month/Year card dimensions match within 0.5 dp at equal viewport/text scale.
- Every filter pill is an equal-width, at-least-48 dp target. Its optional 7 dp dot and label with 6 dp gap are centered together within the pill within 0.5 dp. Labels are complete and unclipped.
- Today badge uses `shortMonth` for the active system, stays on one line, and its semantics expose the full date.


## Typography and Today

- Use the `TogetherTypography` roles (brand, display, page, section, card, record, body, supporting, metadata, action, compact action, navigation, caption) instead of repeating local family/weight/size combinations. Preserve component-specific roles where intentional.
- The registered `DMSans` family is primary Latin; `Vazirmatn` is the Persian/Arabic fallback. Keep local licensed font binaries and their OFL files together; no runtime fetching.
- Today agenda records use a time-led neutral record card. Keep meaningful time range in the tile only, and title/category in a flexible content column. Looking ahead uses `CalendarEventCard` rather than a parallel component.
- Recent actions remain canonical records grouped by `originalLocalDate`; keep display conversion in the view layer and use a dynamic connector sized to actual date-group content. Preserve existing record ordering and detail access.

## Calendar, Planning and reminder refinements

- **Calendar detail sheet:** title and neutral close first; category dot/label below; one neutral grouped surface carries the complete localized active-calendar date/range and real time or all-day state; source follows as secondary information; show notes/actions only where supported. Do not put an oversized category pill or another compact date tile in details. External device records remain read-only.
- **Occasion record:** active-calendar date tile leads one neutral card, followed by flexible title/metadata and the existing contextual menu. Do not invent recurrence or derive a “next” occurrence from a stored one-off date.
- **Plans/Goals empty state:** both tabs use the same full-width text-only traveling selector and identical selector-to-card spacing, followed by one shared empty-state card with horizontal icon/title, explanation and one normal intrinsic-width action. Plans card semantics use notebook-pen; Goals uses flag. Do not add a redundant Your plans heading or expose goal management under Insights.
- **Reminder status and definitions:** effective delivery is true only when the current OS notification permission and Together's existing delivery gate both allow it. Hide the notice entirely when effective delivery is available. If the gate is closed, no settings action may imply it is bypassable. Show one reminder-definition card per actual definition, with user-facing type/recurrence, configured timing only if it exists, quiet enabled state and existing menu; do not repeat global delivery state in each card. Preserve MessageReminder's Message Treasury owner.
- **Coming-up reminder groups:** group derived occurrences by reminder definition identity, not title. Sort each group by actual target date/time then logical identity; sort groups by earliest target then stable reminder ID. Do not render unresolved event-trigger occurrences using recurrence anchors. One card contains the reminder title, next occurrence tile, human recurrence/timing and exact additional count. Expand dates inside the same card. A single occurrence has no disclosure. Show at most three groups initially and reveal the remaining groups in place; keep the existing derived window unchanged.
