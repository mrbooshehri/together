# Internal Scheduler Contract

This is an internal app/platform boundary, not a public API.

## Dart port

The scheduling adapter accepts a stable occurrence key, notification ID, UTC trigger instant, and generic non-sensitive visible content. It supports:

- `schedule(request)` — insert or replace one pending item with the same stable identity.
- `cancel(notificationId)` — remove pending work; repeated cancellation is safe.
- `cancelAllObsolete(desiredIds)` — remove adapter-owned IDs absent from the current canonical desired set.
- `permissionState()` — read current posting eligibility; never prompt.
- `reconcile(lifecycleReason)` — rerun the canonical repository reconciliation on app start/resume or a platform lifecycle signal when the secure repository path is available.

A separate notification-permission controller reports current Android permission state, requests permission only from an explicit Settings/Reminders action, and opens Android notification settings when the request has already been denied or dismissed. This controller never schedules work and is not controlled by the production delivery gate.

The Flutter app owns occurrence generation, Cycle eligibility, bounded horizon and durable state transitions. The platform port must not decide recurrence or infer user intent. It is injected; a recording fake is used in tests.

## Android behavior

- Use one-shot, inexact alarm behavior; do not request exact-alarm special access.
- Check the channel and `POST_NOTIFICATIONS` status before any post.
- Do not request permission from the scheduler adapter. The separate permission controller may show Android's native dialog only after explicit user action, even while the production delivery gate is closed.
- Keep channel and notification content discreet by default.
- Register only lifecycle signals needed for reconciliation. Never include personal reminder fields in broadcast extras, persistent plaintext preferences, logs or diagnostic messages.
- Return explicit unavailable/disabled/rejected results so Dart does not mark a work item scheduled unless scheduling actually succeeds.

## Gate invariant

The production persistence/security gate is a mandatory precondition for all real Android scheduling and posting. The gate is closed in the current normal application build. A closed gate causes the scheduler adapter to return unavailable without creating alarms or posting a notification. Reading/requesting OS notification permission and opening Android settings do not open or bypass this gate. Tests must inject a fake and cannot flip a release/normal-mode gate.
