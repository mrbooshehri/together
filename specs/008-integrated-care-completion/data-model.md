# Data Model: Integrated Care Completion

This deliverable uses existing records only.

- **Inventory item**: stable user-authored Care item with optional quantity, unit, minimum stock and optional local expiry. `null` quantity means uncounted; `0` means explicitly out of stock.
- **Readiness summary**: projection of current inventory values, minimums and expiry dates. One item can contribute to multiple issue counts but to one review count; no medical inference is made.
- **Preference**: shared user-authored preference retaining provenance, explicit category/context set, expiry and notes. Unknown authorship/context is not inferred.
- **Care activity**: existing authored activity with explicit Care contexts. Its detail view may show only matching active preferences.
- **Cycle state**: explicit consent history, enabled state, and independent hidden/concealed state. Withdrawal disables tracking and blocks contextual disclosure; history and full-data deletion retain their approved independent semantics.
- **Reminder definition/occurrence**: existing canonical scheduling records managed through the shared Reminders destination. Creation/editing remains explicit. Delivery state is separate and remains disabled in normal mode.

No entity, repository, table, or storage behavior is added by this deliverable.
