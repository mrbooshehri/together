# Data Model: Local Reminder Notifications

## Canonical entities (existing)

### MessageReminder

Message reminder metadata is encrypted in `message_reminders` and references one canonical `PersonalMessage` ID with cascade deletion. It stores only reminder identity, specific-date or occasion-relative schedule inputs, local time/time-zone, status and timestamps. It never stores authored content. Occasion IDs are retained without a foreign key so deleting an occasion can suspend a reminder while retaining the approved reference.

### MessageReminderOccurrence

Message-linked schedule occurrences are encrypted in `message_reminder_occurrences`, uniquely keyed by reminder and recurrence date. Each row stores a stable occurrence ID, selected civil date/time/time-zone decision, optional Android notification ID and existing delivery-state code. This separate table is necessary because general `ReminderOccurrences` references `ReminderDefinitions`; message reminders do not become general reminder definitions. The rows are projected to the existing `ReminderOccurrence` domain type and reconciled by the shared notification service.

### ReminderDefinition

Owned by the existing scheduling domain/repository. Relevant fields: `id`, `title`, `trigger`, `recurrence`, and `enabled`. An occasion trigger references its canonical occasion and stage rules. Cycle-dependent trigger conditions retain their current consent dependency.

### ReminderOccurrence

Durable canonical occurrence owned by the existing reminder repository. Relevant fields:

- `id`: stable occurrence ID.
- `reminderId`: canonical definition reference.
- `recurrenceDate` and `stageId`: logical occurrence identity with reminder ID.
- `decision`: optional deterministic selected local date, time and time-zone decision where the reminder strategy requires it.
- `notificationId`: existing optional platform identity field; null until allocated by the platform boundary.
- `deliveryState`: `pending`, `scheduled`, `delivered`, `cancelled` or `failed`, with existing allowed transitions.

`ReminderOccurrence.logicalIdentity` is `{reminderId}|{recurrenceDate}|{stageId}`. Reconciliation must keep at most one current occurrence per logical identity and must preserve outcome history and unrelated occurrences.

## Derived entities (not canonical)

### NotificationScheduleRequest

An ephemeral adapter value derived from one committed eligible occurrence and its current definition. It contains only the stable occurrence/notification identity, resolved instant and generic display content. It must not be copied to plaintext preferences, logs or a second durable store. The Android OS may retain the pending alarm/notification as part of scheduling while the security gate is open; this deliverable keeps the gate closed in normal mode.

### NotificationEligibility

A derived result requiring all of: canonical occurrence is current and eligible; owning reminder is enabled; Cycle-dependent rules currently allow it; a canonical scheduling decision resolves the local date, time and time zone; notification channel and runtime permission allow posting; production security gate permits delivery; and the occurrence is within the bounded schedule horizon. A date-only or unresolved occurrence is not assigned an invented time. False eligibility results in no new schedule and cancellation of obsolete pending work where the platform allows it.

## Lifecycle and integrity rules

1. Commit occurrence creation/cancellation and other canonical reconciliation changes before platform scheduling side effects.
2. Derive scheduling requests from canonical state, never from a previous platform request alone.
3. Use a stable platform identifier derived from the durable occurrence identity; repeated reconciliation updates or retains one item rather than creating a duplicate.
4. On definition deletion/edit, recurrence change, occasion-date change, disablement, Cycle withdrawal/concealment, permission unavailability, reboot or time-zone change, recompute desired state and cancel obsolete work.
5. If canonical storage is unavailable or the security gate is closed, fail closed and do not schedule real notifications or persist reminder metadata in plaintext.
6. Cancellation must not change completion/outcome history or delete canonical reminder records. Scheduling failure must not imply delivery.

## Privacy rules

- Notification title/body default to generic Together reminder copy.
- Do not pass reminder title, Cycle information, occasion name, partner information or other personal text to the visible notification payload by default.
- Keep detail navigation or deep links out of scope until authentication, secure storage and safe entry behavior are approved.
