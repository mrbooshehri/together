# Motion standards

- Reuse `TogetherMotion` and existing component animation behavior.
- Prefer native Flutter animation primitives and semantic state transitions; avoid decorative motion.
- Honor reduced-motion platform preferences for nonessential animation.
- Keep animation from delaying navigation, obscuring state changes, or destabilizing keyboard and modal interactions.
- Verify selected, pressed, focus, disabled and loading states in both appearances where relevant.
- Shared peer-selection motion uses `TogetherMotion.selection` (300 ms) and `Curves.easeOutCubic`. Retarget implicit Flutter motion from its in-flight position; keep labels, touch targets and layout stationary. Do not animate initial selection.
- `TogetherMotion.shouldReduce` honors both `MediaQuery.disableAnimationsOf(context)` and platform `accessibilityFeatures.reduceMotion`; when either is enabled, selection travel and icon scaling use zero duration.
- The floating dock indicator is one non-interactive whole-item surface. Its motion must not intercept taps or duplicate selected semantics.
- Calendar Month/Year selection uses the existing traveling segmented indicator. Fade the calendar body briefly (about 180 ms) inside its reserved viewport so surrounding content stays still; honor reduced motion with an immediate content switch.
- Do not add a motion dependency for routine transitions.
