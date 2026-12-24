# Motion standards

- Reuse `TogetherMotion` and existing component animation behavior.
- Prefer native Flutter animation primitives and semantic state transitions; avoid decorative motion.
- Honor reduced-motion platform preferences for nonessential animation.
- Keep animation from delaying navigation, obscuring state changes, or destabilizing keyboard and modal interactions.
- Verify selected, pressed, focus, disabled and loading states in both appearances where relevant.
- Do not add a motion dependency for routine transitions.
