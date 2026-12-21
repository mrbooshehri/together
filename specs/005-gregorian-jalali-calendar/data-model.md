# Calendar Display Data Model

No record or database model changes.

| Value | Meaning | Identity rule |
|---|---|---|
| Canonical Gregorian local date | Existing event, plan, occasion and Agenda date | Stable; never rewritten for display choice. |
| Jalali display date | Converted year/month/day shown in Jalali mode | Converts back to the exact canonical Gregorian local date. |
| Calendar display preference | `gregorian` or `jalali` | Non-sensitive local app preference; does not affect recurrence calendar rules. |
| Display period | Month/year in the chosen system | Resolves to a bounded Gregorian date interval within 2020-01-01..2035-12-31. |
