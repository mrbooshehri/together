# D10.6.I5.G2 — Source selection and motion inventory

**Reviewed:** 2026-12-25 against the G2 working tree after the shared Calendar, dock, segmented-control, Planning and Care corrections.

## Shared traveling-selection controls

All rows below use `TogetherSegmentedControl<T>` or the equivalent `TogetherNavigationDock`. The control keeps a stable `AnimatedPositionedDirectional` selection surface; target changes retarget from its current rendered position. Text and icon foregrounds interpolate for 300 ms with ease-out cubic timing. Reduced motion makes the transition immediate. The selected semantics remain attached to each option rather than to the decorative indicator.

| Screen / control | Current implementation | State lifetime | Correction / disposition | Verification |
|---|---|---|---|---|
| App shell — Today / Calendar / Plans / Care / Insights | `TogetherNavigationDock`; one whole-item `AnimatedPositionedDirectional` surface, selected icon scale and animated foreground/label styles | Stable app-shell subtree; root taps only change selected destination | Preserved Concept D; moved to the approved 72 dp base and 6 dp inset. Selected surface remains inside five equal slots. Icon color now interpolates from the current value. | `traveling_selection_test.dart`, `app_shell_test.dart`; emulator root taps/accessibility selected state |
| Calendar — Month / Year | `CalendarModeControls` → shared segmented control | `CalendarPageState`; selector remains outside the shared calendar card | Preserved traveling surface and stable selector/card geometry. | `calendar_unified_view_test.dart`, `calendar_year_refinements_test.dart`; emulator Year then Month selected states |
| Calendar Settings — Gregorian / Jalali | Shared segmented control in `CalendarSettingsPage` | Settings route state plus canonical global preference provider | Preserved canonical preference ownership and shared selection motion. | Global calendar settings/picker regression suite |
| Planning — Plans / Goals | Shared segmented control in pinned workspace header | Stable `PlanningOverviewPageState` and `PageStorageKey`; per-tab scroll offsets restored | Removed selected-tab-dependent parent key that remounted the control. | `planning_overview_page_test.dart`; emulator Goals selected in Plans root |
| Planning → Goals — Active / Completed | Shared segmented control in `PersonalGoalsPage` | Stable Goals page state | Preserved status filter semantics and shared traveling motion. | `personal_goals_page_test.dart` |
| Care — Overview / Care kit / Activities | Shared segmented control in pinned workspace header | Stable Care state and `PageStorageKey`; per-tab scroll offsets restored | Removed selected-tab-dependent parent key that remounted the control. | `care_overview_test.dart`, `care_activities_page_test.dart`; emulator Overview and Activities selected states |
| Insights — Week / Month / Quarter / Year | Shared segmented control in unified period card | Stable `InsightsPageState` | Preserved selected period and reporting/date semantics; indicator stays mounted while summary updates. | `insights_page_test.dart`, `insights_period_control_test.dart` |
| Settings → Appearance — System / Light / Dark | Shared segmented control | Dedicated Appearance route; preference provider changes theme without replacing the selector route | Preserved immediate/persistent preference behavior and shared traveling motion. | Appearance/settings and theme-overlay regression suites |
| App-shell appearance selector — System / Light / Dark | Shared segmented control in the existing appearance surface | Existing shell-owned modal/route lifecycle | Retained as an equivalent selection surface; it is not a second preference owner. | App shell/theme regressions |
| About Together / interaction preferences — swipe action direction | Shared segmented control in `TogetherSwipeSettings` | Settings configuration object drives the same mounted control | Preserved distinct preference semantics; uses shared animation. | Shared component and swipe-configuration tests |
| Goals editor — reporting frequency | Shared segmented control in Personal Goal editor | Editor state survives frequency changes and retains draft | Preserved existing frequency and save contract. | Personal Goals editor regression suite |
| Date/time editor — active date-range endpoint | Shared segmented control in the range editor | Stateful date-range editor | Preserved independent start/end editing and draft date values. | Date/time control regression suite |
| Date/time picker — time precision | Shared segmented control | Picker state | Preserved available precision options and range limits. | Date/time control regression suite |
| Exact time entry — AM / PM | Shared segmented control | Exact-time editor state and input controllers | Preserved 12/24-hour semantics and field values. | Exact time/date-time control regression suite |
| Care → Cycle — current/history | Shared segmented control | Cycle details page state | Preserved history-only navigation and Cycle privacy rules. | Cycle details/history regression suite |
| Care contextual preferences — preference type | Shared segmented control | Preference editor state | Preserved preference owner, validation and draft selection. | Care preference regression suite |
| Cycle settings — preparation window | Shared segmented control | Cycle settings route/provider state | Preserved enabled/disabled gating and stored selection; no new health behavior. | Cycle settings regression suite |
| Message Treasury — message reminder schedule method | Shared segmented control | MessageReminder editor state and stable control key | Replaced the previous Material `SegmentedButton`, which did not share the approved traveling selection. | Reminder/message editor regression suite |

## Reviewed single-selection or animated patterns outside segmented controls

| Screen / component | Source mechanism | Decision | Verification / state |
|---|---|---|---|
| Saved Ideas editor — category choice cards | Stateful category-card selection with `AnimatedContainer` tonal treatment | Keep as a rich option-card picker. Cards are separate content choices, not peer segments; do not overlay a traveling pill across them. Selection remains in the mounted editor draft. | Saved Ideas editor tests |
| Message Treasury editor — message category choice cards | Stateful category-card selection with `AnimatedContainer` | Keep as a category picker; semantic category surface and existing draft behavior remain. | Message Treasury editor tests |
| Planning — Simple / Special plan choice | Stateful `PlanTypeSelectionSheet` choice cards and one matching Continue action | Keep as an explicit option-card picker. It is a selection workflow with descriptions, not an inline segmented state. | Planning creation-sheet regressions |
| Agenda weekly date cells | Per-date selected cell surface and content transition | Keep calendar-cell selection semantics; not a segmented control. The selected date, today marker and date-cell layout use their separate approved behavior. | Agenda/Calendar shared date regressions |
| Calendar event-category chips; collection/category/status chips; multi-selects | Independent `TogetherFilterPill` or checkbox/filter state | Excluded: filters are not mutually exclusive peer states and must not use a traveling indicator. | Calendar and collection filter tests |
| Reminder, milestone, budget and task filters; checklist/dependency selection | Filter pills and multi-select/checkbox controls | Excluded: preserve filter and staged multi-selection semantics. | Feature-specific filter and selection tests |
| Ordinary destination, editor action and destructive buttons | Buttons/rows with pressed feedback | Excluded: actions navigate or execute commands; they are not selected modes. | Shared interaction/accessibility tests |

## Shared motion regression evidence

`traveling_selection_test.dart` asserts equal dock slots and stable geometry, selected surface containment, selected semantics, a non-endpoint intermediate dock icon color, the shared 300 ms duration, intermediate indicator travel, intermediate segment-icon color, interrupted reversal and the completed target. Planning/Care route tests assert the same selection-surface element survives tab changes and the active tab content updates. Reduced-motion tests assert zero-duration movement. Current emulator accessibility evidence confirms root and peer-tab selection state; it cannot show rendered interpolation frames because screenshots remain protected by `FLAG_SECURE`.
