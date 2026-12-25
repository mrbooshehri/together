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
- Calendar Month/Year use `CalendarUnifiedViewCard`, one `TogetherPeriodNavigator` header and a responsive reserved body. Keep filter chips and Coming up outside the shared card. Year uses three columns and four rows with full month names and category markers, not counts/placeholders.
- Use `CalendarFilterChips` as the sole category color key and filter. Its six choices wrap; each non-All chip keeps its semantic dot and label. Apply the same filtered projection to Month, Year and Coming up, and preserve the choice across period/view changes.
- Use shared fields, date/time controls, modal helpers and theme. Do not create local copies of existing patterns.
- Keep empty, filtered-empty, unavailable, concealed, disabled, error and populated states semantically distinct.
- Use TogetherCard's established `featured`, `standard`, `compactRecord` and `inlineSupporting` variants for informational/empty, neutral, record and supporting surfaces. Align record identity/metadata and show a trailing chevron only for navigation; use a tonal leading icon container for feature destinations. Do not add a competing card family without an approved need.
- Use `TogetherIconography`/`TogetherSymbolIcon` for shared semantic glyphs. Keep common mappings centralized; feature-specific status/category and Android-platform glyphs may remain specific.
- For rounded custom interactions, place `InkWell` inside a matching clipped `Material` shape and use `TogetherInteractionFeedback`; keep focus and selected semantics and at least 48 dp interactive targets.
- Mutually exclusive peer selections use `TogetherSegmentedControl` and its whole-surface traveling selection. Do not animate filters, independent toggles, action buttons or destructive choices.
- Empty-state primary actions are full-comfort sage buttons (minimum 48 dp) inside the state card; compact contextual actions belong in populated section headers. Keep card gutter, width and content padding owned by the parent exactly once.
- Form field state, validation, Save/Cancel, dirty confirmation and origin restoration follow the owning workflow.
- Current owner review items are not implicit component requirements until resolved by the owner.
