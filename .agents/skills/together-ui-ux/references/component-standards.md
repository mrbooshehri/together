# Component standards

Reuse components from `apps/mobile/lib/design_system/components/` and tokens from `tokens/tokens.dart`.

- Use `TogetherSegmentedControl` only for mutually exclusive peer states switching in place.
- Use `TogetherGroupedListCard` and `TogetherGroupedRow` for related destinations and settings.
- Use `TogetherContextualAction`, `TogetherButton` and `TogetherResponsiveActionHeader` for creation and section actions; retain responsive A/C behavior.
- Use `TogetherSectionAction` for concise, clearly navigable secondary destinations.
- Use `TogetherPeriodNavigator` for approved Calendar/Insights period navigation; preserve the recessed canvas capsule.
- Use shared fields, date/time controls, modal helpers and theme. Do not create local copies of existing patterns.
- Keep empty, filtered-empty, unavailable, concealed, disabled, error and populated states semantically distinct.
- Form field state, validation, Save/Cancel, dirty confirmation and origin restoration follow the owning workflow.
- Current owner review items are not implicit component requirements until resolved by the owner.
