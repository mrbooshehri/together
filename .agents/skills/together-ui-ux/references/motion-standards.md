# Motion standards

- Reuse `TogetherMotion` and existing component animation behavior.
- Prefer native Flutter animation primitives and semantic state transitions; avoid decorative motion.
- Honor reduced-motion platform preferences for nonessential animation.
- Keep animation from delaying navigation, obscuring state changes, or destabilizing keyboard and modal interactions.
- Verify selected, pressed, focus, disabled and loading states in both appearances where relevant.
- Shared peer-selection motion uses `TogetherMotion.selection` (300 ms) and `Curves.easeOutCubic`. Retarget implicit Flutter motion from its in-flight position; keep labels, touch targets and layout stationary. Do not animate initial selection.
- Selection audit rule: trace each peer control from parent state change through its ancestors. Planning and Care workspace scroll views keep a stable key so selection changes do not replace the `AnimatedPositionedDirectional` indicator or reset the workspace; store/restore each tab's scroll offset explicitly when needed. A passing control-level motion test is insufficient if an app-shell ancestor remounts it.
- `TogetherMotion.shouldReduce` honors both `MediaQuery.disableAnimationsOf(context)` and platform `accessibilityFeatures.reduceMotion`; when either is enabled, selection travel and icon scaling use zero duration.
- The floating dock indicator is one non-interactive whole-item surface. Its motion must not intercept taps or duplicate selected semantics.
- Calendar Month/Year selection uses the existing traveling segmented indicator. Fade the calendar body briefly (about 180 ms) inside its reserved viewport so surrounding content stays still; honor reduced motion with an immediate content switch.
- Agenda week changes use a restrained short fade within the weekly card. Selected cells may transition their sage/current-day treatment without moving the date grid. Use the same reduced-motion setting; week arrows remain immediate and never delay selection or Back navigation.
- Calendar, Agenda and Cycle indicator placement is stable during selection and period transitions. Event dots remain inside cells; motion must not shift dates or leak pressed overlays outside rounded shapes.
- Do not add a motion dependency for routine transitions.
