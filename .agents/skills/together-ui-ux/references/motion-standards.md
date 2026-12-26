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
- The floating dock's single traveling surface fills the destination slot edge-to-edge and is clipped by the outer capsule. Its outer-end geometry must remain flush while traveling, with no inset oval/crescent. Retarget from the current rendered location during rapid or reversed selection; icon and foreground transitions remain subtle and slot geometry remains fixed. This supersedes the earlier inset-oval dock motion geometry.
- Calendar filter pills use restrained selected foreground/background transitions only. They are category filters, not peer-state controls, and never use the shared traveling selection surface.
- Calendar Month/Year selection uses the existing traveling segmented indicator. Fade the calendar body briefly (about 180 ms) inside its reserved viewport so surrounding content stays still; honor reduced motion with an immediate content switch.
- Agenda week changes use a restrained short fade within the weekly card. Selected cells may transition their sage/current-day treatment without moving the date grid. Use the same reduced-motion setting; week arrows remain immediate and never delay selection or Back navigation.
- Calendar, Agenda and Cycle indicator placement is stable during selection and period transitions. Event dots remain inside cells; motion must not shift dates or leak pressed overlays outside rounded shapes.
- Do not add a motion dependency for routine transitions.
- Independent Public holidays month groups use native `AnimatedSize`/chevron motion around 240 ms, easing smoothly without collapsing another open group. Disable nonessential expansion motion when `TogetherMotion.shouldReduce` is true. Do not delay row interaction or jump scroll position to the page top.
- Shared filter chips use only restrained selected foreground/background transitions. They are not mutually exclusive peer tabs and never use the traveling selection surface.

## G4 dock motion geometry

Keep one persistent traveling dock indicator beneath its five targets. It must remain a full-slot stadium at start, every intermediate frame, interruption and completion; geometry never becomes an endpoint-specific rounded rectangle. Its rectangle is derived from the current animated x position and stable slot width, while height remains the dock's measured height and the complete dock clips it. Verify actual indicator rectangle/shape at 0%, intermediate, and 100% progress. Do not conflate pressed feedback with the selected indicator.


## Dock press feedback

The currently selected full-slot stadium remains visible while a different slot is pressed. Clip the press overlay to that destination's stadium shape, use subtle theme-aware semantic color, and let cancellation restore the unchanged selection. A completed tap alone retargets the existing persistent traveling indicator. Preserve keyboard focus, semantics and accessibility feedback; never remove all interaction feedback to hide a splash defect.
- Reminder occurrence disclosures use native `AnimatedSize` and chevron rotation with the established restrained ease-out duration; reduced-motion mode switches immediately. Expansion stays local to the reminder definition card, exposes expanded state, and does not change the derived occurrence set or push a new route.
- Date-picker Today visibility is derived from draft civil day plus displayed active-calendar period. Animate only the conditional shortcut/divider slot with the shared reduced-motion-aware transition; when absent, previous/next controls remain right-aligned with no placeholder width. Today updates the draft and period immediately and never waits for the transition to commit.

## D10 residual interaction motion

- Press feedback settles in roughly 80–120 ms and releases in 120–180 ms, with semantic theme colors and shape clipping. It never replaces a persistent selected state or traveling peer-selection surface.
- Pointer cancellation, drag-away, scrolling, route close and menu open clear transient feedback. Avoid scale, bounce or elevation flourishes.
- Shared time wheels remain controller-synchronized; changing AM/PM leaves the centered hour and minute unchanged. Mode changes reflect the same draft immediately. Reduce nonessential transitions under reduced-motion settings.
- Contextual menu open/close follows platform menu semantics; do not animate or delay the underlying record operation.
