# D8 Research Notes

## Reused accepted evidence

- C1 / feature 001: application lock, selectable inactivity timeout, Android system-authentication flow, cancel preservation, background concealment with lock off, and `FLAG_SECURE` emulator evidence. Physical-device authentication remains mandatory and deferred.
- C2 / feature 002 and backup/restore record: twelve encrypted repository lifecycle deletion/retention checks and application-managed encrypted backup/restore through DocumentsUI are accepted at the isolated synthetic boundary. Production gate remains closed; SEC-004 is partial and SEC-011 is blocked for Android system backup/data transfer.
- C3 / feature 006: native Android POST_NOTIFICATIONS workflow and status handling are accepted at the isolated synthetic permission/delivery boundary. Permission is separate from the closed normal delivery gate.
- Appearance is stored through its existing non-sensitive preference owner. D8's first-run orientation and Settings disclosures already exist.

## Confirmed gap

Settings → Calendar opened an explanatory status page that correctly stated calendar access is optional/read-only and pointed users to Calendar, but offered no navigation action. It left the existing Jalali/Gregorian display preference and Calendar-source controls disconnected from that Settings entry. The existing unavailable-destination component already supports an optional action. Add an **Open Calendar** action that selects the existing Calendar destination; do not create a duplicate settings store or request permission.

## Deletion/retention decision from approved requirements

The approved lifecycle feature specifies deletion and retention per canonical domain and explicitly disallows inventing unsupported deletion behavior. It does not specify a one-tap delete-all product workflow or retention interval. Therefore accepted D8 behavior is current per-domain operations and explicit session-only process-restart loss while production storage is closed. A universal wipe-all UI remains deferred until an owner-approved policy defines scope, confirmation, and retained security/consent metadata.

## Runtime observation

The installed API 36 app already had Calendar and POST_NOTIFICATIONS grants. Runtime verification must read the Settings status only; it must not repeat a permission request, revoke permission, or touch application lock/appearance preferences.
