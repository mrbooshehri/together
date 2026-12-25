# Visual standards

Use root `DESIGN.md` as the concise normative system and `apps/mobile/lib/design_system/tokens/tokens.dart` as the implementation source of truth.

- Together is warm, premium, editorial and emotionally considerate. Meaningful content leads; decoration stays restrained.
- Preserve canvas/surface/text semantic pairs in light and dark mode. Use semantic pastel accents only where they convey category, state or summary meaning.
- Preserve the established type hierarchy and natural text scaling. Never shrink or truncate meaningful labels to fit.
- Use 24 dp page gutters, shared spacing/radius tokens and parent-owned 12 dp gaps between related standalone cards.
- Five root destinations use the floating dock; content scrolls beneath it and the last item can clear it. No global FAB.
- The selected dock state is one whole-item rounded dark-sage surface; its icon and label use the semantic sage foreground. The old selected-icon circle is superseded.
- Use one shared semantic Lucide mapping via `TogetherIconography`; preserve category/status and Android-native icons where they carry specific meaning.
- Use four content-driven card families: informational/empty, record, feature destination and featured summary. Ordinary cards stay neutral; stronger pastel surfaces carry real category/state/summary meaning.
- Card edges align with the available parent content width under one 24 dp gutter. Shared card padding is 16–20 dp. Empty-state creation actions have a 48 dp minimum height and intrinsic width when measured content fits; populated-section actions remain compact.
- Shared mutually exclusive selections use a single traveling surface (300 ms ease-out) with stable labels and hit areas; reduced-motion settings turn nonessential travel off.
- Calendar Month/Year keep one card silhouette and shared period header. The reserved responsive body fits six weeks or a three-column/four-row Year grid; filters and Coming up remain outside at stable positions. Use full localized month names, current-period emphasis and event markers only; do not show zero counts or empty em dashes.
- Calendar category chips are the color key and filters together. Keep the semantic dot visible in every state, use readable labels, and wrap the six choices instead of hiding them in a horizontal scroller.
- Group utility/navigation rows; avoid unnecessary card-per-row layouts and harsh ordinary dividers.
- Distinguish accepted patterns from owner-pending visual review. Consult feature 014 before claiming a correction is accepted.
