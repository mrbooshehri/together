# Feature Specification: Gregorian and Jalali Calendar

**Feature Branch**: `005-gregorian-jalali-calendar`

**Created**: 2026-12-21

**Status**: Draft

**Input**: User description: C3 — Gregorian and Jalali Calendar functionality from baseline `a472194`.

## User Scenarios & Testing

### User Story 1 - Choose a calendar system and navigate (Priority: P1)

A user chooses Gregorian or Jalali display in the existing Calendar and navigates its Month and Year views. The calendar preference remains selected when Together is reopened.

**Why this priority**: The requested choice and navigation are the main functional capability.

**Independent Test**: Select each system, navigate adjacent periods and return to the current period; verify period labels and dates against known conversion boundaries.

**Acceptance Scenarios**:

1. **Given** Calendar is open, **When** the user switches systems, **Then** the same selected canonical date remains selected and the displayed period contains the same date.
2. **Given** either system is selected, **When** the user navigates Month or Year, **Then** period labels, month lengths, date numbers and selection follow that system within the existing supported date range.
3. **Given** the user changes the display system and restarts Together, **When** Calendar opens, **Then** the selected display preference is restored; a preference read/write failure leaves the current session usable.

### User Story 2 - Open the matching Agenda date and entries (Priority: P1)

A user selects a displayed Gregorian or Jalali date and opens its Agenda. The selected date maps to the existing canonical Gregorian date, and matching plans, occasions and other Calendar entries remain connected.

**Why this priority**: Calendar navigation is useful only when selecting a date reaches the same canonical schedule data.

**Independent Test**: Use synthetic events with stable Gregorian dates, display them in both systems, select the matching dates, and verify the same Agenda date and records.

**Acceptance Scenarios**:

1. **Given** a canonical plan or occasion on a known Gregorian date, **When** the matching date is selected in either display system, **Then** the same event appears in the calendar and Agenda.
2. **Given** the selected date and records, **When** the display system changes, **Then** no stored date, recurrence rule, plan, occasion or event identity changes.

### User Story 3 - Read annual periods and Nowruz boundaries (Priority: P2)

A user browses the approved annual overview in either system and can identify the correct month/event grouping around Nowruz and leap-year boundaries.

**Why this priority**: Annual navigation and date conversion must remain reliable at year boundaries.

**Independent Test**: Verify known Gregorian/Jalali pairs immediately before and on Nowruz, month ends, Esfand 29/30 in leap and common years, and the existing 1405 holiday date pairs.

**Acceptance Scenarios**:

1. **Given** dates on either side of Nowruz, **When** the user browses Month and Year views, **Then** the displayed Jalali year/month changes on the correct canonical day and events stay on their original canonical dates.
2. **Given** leap and common Jalali years, **When** the user navigates Esfand, **Then** only valid days are selectable and conversion round-trips preserve each date.
3. **Given** the existing Solar Hijri 1405 holiday snapshot, **When** Calendar behavior is added, **Then** its verified coverage and dates remain unchanged and no additional holiday records are introduced.

### Edge Cases

- Jalali years at the current Gregorian navigation limits may be partial; dates outside the existing supported Gregorian range (2020-01-01 through 2035-12-31) are not selectable or invented.
- Month/year navigation and changing display system do not silently replace the selected date.
- Leap-year conversion must be correct at Esfand 29/30 and Nowruz.
- An unknown or unreadable stored preference falls back to Gregorian without blocking Calendar.
- Selection with no matching entries still opens Agenda for the canonical date.

## Requirements

### Functional Requirements

- **FR-001**: The existing Calendar MUST provide an accessible choice between Gregorian and Jalali display systems without adding a new destination or redesigning the Calendar.
- **FR-002**: The chosen display preference MUST be stored as a non-sensitive local application preference and restored on later launches; storage failure MUST leave Calendar usable.
- **FR-003**: Month and the approved annual overview MUST render and navigate labels, days, month lengths, selected dates and event groupings in the chosen display system.
- **FR-004**: Calendar conversion MUST preserve the app's canonical Gregorian local-date identity. Selection, Agenda routing and event matching MUST resolve to the original canonical date.
- **FR-005**: Changing display system MUST NOT modify canonical records, recurrence calendar rules, plans, occasions, or event identities.
- **FR-006**: Calendar MUST preserve its current navigable canonical Gregorian range of 2020-01-01 through 2035-12-31, making out-of-range dates unavailable in both display systems.
- **FR-007**: Gregorian/Jalali conversion MUST correctly cover Nowruz boundaries, valid month lengths, and leap/common Esfand behavior throughout the supported range.
- **FR-008**: Existing verified Solar Hijri 1405 holiday data and coverage MUST remain unchanged; no holiday date may be inferred or added by this deliverable.
- **FR-009**: The existing design system and unified Month/Year interface MUST be preserved. English/transliterated Jalali labels may be added without claiming full Persian-language localization.
- **FR-010**: Private external calendar records MUST not be accessed for verification; use synthetic Calendar entries only.
- **FR-011**: Production persistence, notifications and all outstanding security requirements MUST remain unchanged.

### Key Entities

- **Canonical local date**: The existing Gregorian date used by app records and Agenda routing.
- **Calendar display preference**: A non-sensitive choice of Gregorian or Jalali presentation; it does not alter canonical records or recurrence calendars.
- **Calendar period**: A Gregorian or Jalali month/year label mapped to a bounded range of canonical Gregorian dates.

## Success Criteria

### Measurable Outcomes

- **SC-001**: A user can select either system and navigate Month and Year views, with the selected canonical date preserved through each system change.
- **SC-002**: All focused conversion fixtures for supported-range start/end, month boundaries, Nowruz and leap/common Esfand pass in both conversion directions.
- **SC-003**: For synthetic plans and occasions, selection in either system opens the same canonical Agenda date and same event identities in 100% of tested cases.
- **SC-004**: The stored non-sensitive preference is restored after app-process restart on the emulator.
- **SC-005**: Existing holiday data, application records and security gates remain unchanged, and the updated debug APK installs and passes the affected workflow on the Android emulator.

## Assumptions

- The existing 2020–2035 canonical Calendar navigation range is the supported bound and remains authoritative.
- Gregorian is the default when no valid stored display preference exists.
- This preference controls display and navigation only; recurrence calendar semantics and stored dates remain unchanged.
- The current app is English-localized only. Jalali month labels use clear English transliterations and western digits; this work does not introduce Persian localization.
- Non-sensitive display settings may use the existing ordinary local preference mechanism; production personal-data persistence remains closed.
