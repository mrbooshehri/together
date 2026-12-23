# Research: Care Activity Reminder Access

- The approved Activity Library design leaves planning-eligibility evaluation and reminder/scheduling integration deferred.
- Feature 008 is accepted: Care Overview already opens the canonical Reminders destination, and reminder create/edit/delete stays in that destination. No Care-only collection exists or is needed.
- Care Activity Details renders user-authored preparation requirements but currently has no route to reminders.
- The app shell already owns `openReminders`; Care Overview passes this callback to its current reminder entry.
- Decision: pass the same callback through the Care Activity route and return a navigation action from activity details. Do not copy activity text, create reminders, add a relationship, or request notification permission.
- Existing session/repository boundaries and production delivery gate remain unchanged.
