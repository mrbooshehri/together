# Visual standards

Use root `DESIGN.md` as the concise normative system and `apps/mobile/lib/design_system/tokens/tokens.dart` as the implementation source of truth.

- Together is warm, premium, editorial and emotionally considerate. Meaningful content leads; decoration stays restrained.
- Preserve canvas/surface/text semantic pairs in light and dark mode. Use semantic pastel accents only where they convey category, state or summary meaning.
- Preserve the established type hierarchy and natural text scaling. Never shrink or truncate meaningful labels to fit.
- Use 24 dp page gutters, shared spacing/radius tokens and parent-owned 12 dp gaps between related standalone cards.
- Five root destinations use the floating dock; content scrolls beneath it and the last item can clear it. No global FAB.
- Group utility/navigation rows; avoid unnecessary card-per-row layouts and harsh ordinary dividers.
- Distinguish accepted patterns from owner-pending visual review. Consult feature 014 before claiming a correction is accepted.
