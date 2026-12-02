# Reminder engine — proposed

Maintain a rolling planning horizon, schedule a bounded near-term OS notification set and reconcile after relevant changes, restart, time-zone change or permission changes. Respect quiet hours and platform limits; no exact background execution guarantee. Done actions must be idempotent; skipped and dismissed do not mean completed. Discreet content by default.

```mermaid
stateDiagram-v2
 [*] --> Planned
 Planned --> Scheduled
 Scheduled --> Completed: user confirms
 Scheduled --> Snoozed
 Snoozed --> Scheduled
 Scheduled --> Dismissed
 Scheduled --> Skipped
```
No scheduler exists yet.
