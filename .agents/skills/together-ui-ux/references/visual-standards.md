# Visual standards

Use root `DESIGN.md` as the concise normative system and `apps/mobile/lib/design_system/tokens/tokens.dart` as the implementation source of truth.

- Together is warm, premium, editorial and emotionally considerate. Meaningful content leads; decoration stays restrained.
- Preserve canvas/surface/text semantic pairs in light and dark mode. Use semantic pastel accents only where they convey category, state or summary meaning.
- Preserve the established type hierarchy and natural text scaling. Never shrink or truncate meaningful labels to fit.
- Use 24 dp page gutters, shared spacing/radius tokens and parent-owned 12 dp gaps between related standalone cards.
- Five root destinations use the floating dock; content scrolls beneath it and the last item can clear it. No global FAB.
- The selected dock state is one whole-slot dark-sage surface, clipped by the outer capsule and reaching its rounded outer end with the same corner radius, without an inset crescent. At normal text scale target 64–68 dp overall height, 24 dp selected and 21–22 dp unselected icons, 11–12 sp labels and 5–6 dp icon/label spacing. The older inset oval and 27 dp selected-icon target are superseded.
- Use one shared semantic Lucide mapping via `TogetherIconography`; preserve category/status and Android-native icons where they carry specific meaning.
- Use four content-driven card families: informational/empty, record, feature destination and featured summary. Ordinary cards stay neutral; stronger pastel surfaces carry real category/state/summary meaning.
- Card edges align with the available parent content width under one 24 dp gutter. Shared card padding is 16–20 dp. Empty-state creation actions have a 48 dp minimum height and intrinsic width when measured content fits; populated-section actions remain compact.
- Shared mutually exclusive selections use a single traveling surface (300 ms ease-out) with stable labels and hit areas; reduced-motion settings turn nonessential travel off.
- Calendar's Month/Year selector fills the available width directly above the card. The shared body is content-balanced around 264 dp at a comfortable normal-scale viewport; five-week rows spread through it, six-week rows use tighter spacing, and the four Year rows occupy the same body. Adapt for real label/accessibility needs without clipping. Filters and Coming up stay outside at stable positions.
- Calendar category filters use equal columns in a balanced 3×2 grid when measured labels fit, switching to two columns for compact width/localization/accessibility text. Pills are about 42 dp visually and at least 48 dp interactively, with 8 dp gaps. Selected uses sage and dark ink, never black. Keep semantic dots and labels visible. The prior intrinsic irregular wrapping layout is superseded.
- Group utility/navigation rows; avoid unnecessary card-per-row layouts and harsh ordinary dividers.
- Distinguish accepted patterns from owner-pending visual review. Consult feature 014 before claiming a correction is accepted.
- In a section-heading row, the compact action is 32–36 dp high. When the measured title/action do not fit, the full-width fallback is a comfortable sage action at least 48 dp high—not a stretched compact pill. In-card empty actions are normal-size and align to card text.
- Use one shared semantic sage selected surface for category filters in light and dark modes; retain a neutral unselected surface, legible foregrounds and category dots only when they explain data. Do not use black selected pills.
- Public holiday months use one rounded group each with aligned icon/title/count/chevron; one contextual information surface carries the qualifications. Event date tiles show the localized short month on one line and keep title/category/time hierarchy clear.

## G4 measurable geometry

At 393 dp, inspect actual Today, Calendar and navigation widget renderings in light/dark. Dock targets share equal slots and the full stadium selection surface has no inset crescent or endpoint flat edge. Calendar Month/Year share card bounds; Month rows reach the calculated body bottom with 20 dp final card padding; Year labels center in empty tiles. Calendar filters form the balanced 3×2 layout when labels fit, with the dot+label group centered as a whole. Reflow only when measured content/accessibility size needs it. Gregorian/Jalali Today badges use localized short-month names, never substring truncation. Synthetic host golden typography is not installed Android visual evidence.


## Typography and Today record surfaces

Use the centralized `TogetherTypography` semantic roles. DM Sans is primary for Latin; the locally bundled Vazirmatn family is the Arabic-script fallback. Keep both local/offline and use the registered real 400/500/600/700 weights. Preserve Persian/Arabic, localized digits, bidirectional runs and system text scaling. Do not rely on synthetic bold or per-screen font-size literals when a semantic role exists. Full source/license/hash provenance is in `docs/design/font-provenance.md`.

Today schedule items are time-led record cards: an approximately 64×54 dp minimum time tile, flexible title/category column, 12 dp separation, and no chevron unless the record actually navigates. Looking ahead reuses the shared Calendar event card and one-line active-calendar short month tile. The Little moments journal groups canonical actions by their stored local date, uses content-height timeline connectors, and never represents counts as relationship quality or achievement.

## D10 integrated workspaces

The standalone Calendar settings destination belongs only under Your Space → Settings; Schedule remains a compact index of Occasions, Reminders and Availability. Public holidays are forward-looking civil-date groups, one monthly accordion surface per active-calendar month, with a quiet qualification surface and one source/coverage attribution. A clipped ongoing period is explicitly labeled as remaining dates and retains its original total.

Availability's “My schedule” and “Her shared schedule” cards use equivalent hierarchy, padding and action geometry, with muted sage versus cream identity. Information may differ only where the actual record/consent differs. Action history is a neutral date-grouped journal; its note/details belong on record detail, not duplicated in the list. Special plan details use the actual title and restrained grouped navigation; preserve the real task/progress information without a decorative hero or duplicate Preparation heading.
- Calendar detail surfaces stay neutral and information-led: full active-calendar date/time grouping replaces large category pills and nested date tiles. Occasion lists are date-led with a restrained cream date tile.
- Reminder status is a compact muted bell-off tone only when effective delivery is unavailable. Reminder definition cards use a shared tonal alarm-clock icon; repeat delivery state belongs in the status notice, not each record. Coming-up recurrence groups use one neutral record card per definition with a concise date tile and restrained in-card disclosure.

## D10 residual visual contract

- Stable page-title tokens do not change between empty/populated/filter states. A contextual action moves to a separate trailing-aligned row rather than shrinking the title.
- At standard scale use 24 dp page gutters, 12 dp related card gaps, 16–20 dp card padding, 48–52 dp normal action height and 48 dp accessible targets. Let text and localized values grow naturally.
- Neutral card presses use a restrained semantic overlay; sage actions darken subtly; dark surfaces use a light tonal overlay. Feedback stays within the actual visible shape. Focus remains distinct from selected and pressed.
- The 200–240 dp contextual popup reference may adapt to content and viewport. Use a rounded elevated surface, consistent 18–20 dp semantic icons and 48–52 dp rows; long labels may wrap instead of truncating.
- Both Light and Dark need inspected semantic foreground/background contrast. Do not hardcode a light-only overlay or report an uninspected state as accepted.
