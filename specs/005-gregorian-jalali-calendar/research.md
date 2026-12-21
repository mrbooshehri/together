# Calendar Research and Decisions

## Approved product and design context

- D5 is the active Calendar/scheduling roadmap milestone. This user-named “C3 — Calendar” task is a bounded D5 Calendar sub-scope; the existing C3 closure package still means scheduling and notification completion and is not activated.
- The accepted Calendar retains one page with Month and “The year ahead” annual overview. The owner-approved annual concept superseded miniature-calendar Concept A.
- Month navigation has arrows and optional horizontal swipe. Browsing must not change the committed selected date. Main Calendar date selection opens the matching Agenda; the separate shared date picker uses provisional selection and Confirm/Cancel.
- SRS FR-07 says preserve the recurrence calendar system. This display preference does not reinterpret or mutate recurrence rules or canonical stored local dates.
- Existing official Iranian holiday dataset is CC0-transcribed from the University of Tehran Calendar Center official 1405 calendar, with coverage 2026-03-21 through 2027-03-20. It remains unchanged; no later or inferred holidays are added.
- App localization currently supports English only. Jalali display uses English transliterated month names and western digits. This adds no Persian localization, RTL redesign, or date-field migration.

## Decisions

1. **Canonical identity:** keep all event/plan/occasion/Agenda dates as the existing Gregorian date-only `DateTime`. Convert only for visible Jalali fields, labels, month/year arithmetic and reverse conversion on user selection.
2. **Range:** preserve the existing 2020-01-01 through 2035-12-31 Gregorian selectable range. At its edges a Jalali year/month can be partial; dates outside the existing range are disabled. The converter itself is only relied on for this supported range.
3. **Conversion:** implement a pure-Dart Borkowski-method conversion for this bounded range, rather than adding a runtime package or using language/runtime calendar APIs with unverified support. The maintained `jalaali-js` project documents Borkowski-based conversions and reports agreement with `Intl` throughout 1800–2256, covering Together’s supported years. Its README identifies the algorithm’s MIT license. Keep attribution and required MIT notice with the port. Reference: [jalaali-js README and API](https://github.com/jalaali/jalaali-js).
4. **Labels:** keep Gregorian labels through the current `intl` usage. Add the twelve fixed English transliterations `Farvardin` through `Esfand`; retain the current approved weekday ordering and English labels.
5. **Preference:** default to Gregorian. Reuse the existing `SharedPreferencesAsync` non-sensitive local-setting pattern. Read/write failure is best-effort and must not block Calendar. Do not treat this setting as production personal-data persistence.
6. **Events:** derive displayed Jalali day/month/year and grouping from each canonical Gregorian event date. Agenda receives that same Gregorian date and the same event objects/IDs. Keep event sources and privacy behavior unchanged; use synthetic Together event fixtures in acceptance.
7. **Holiday data:** use the unchanged 1405 JSON only as a regression oracle for conversion pairs. Do not project holidays into the Calendar or manufacture other holiday content.

## Boundary evidence

The existing Calendar has 2020 and 2035 Gregorian bounds. Verify 2020-01-01 and 2035-12-31 remain selectable while immediately adjacent dates are unavailable. Verify Nowruz transitions with the existing supported period (including 1405 Farvardin 1 = 2026-03-21 and the 1405 asset); verify the 1403 leap year’s Esfand 30 = 2025-03-20 and common 1404 Esfand 29 = 2026-03-20. These are date-system checks, not added holiday data.

## Documentation references

- [Intl package formatting documentation](https://github.com/dart-archive/intl): use existing Gregorian formatting; no extra calendar package.
- `docs/design/DESIGN_APPROVALS.md`: Calendar Year annual overview, period navigator, and shared date-picker behavior.
- `docs/design/DESIGN_SYSTEM.md`: current shared date controls and approved styling.
- `docs/product/SRS.md`: preserve recurrence calendar system and read-only external-calendar boundaries.
- `apps/mobile/assets/data/calendars/iran_holidays_1405.json`: unchanged known-date regression fixture.
