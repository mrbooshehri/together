# Platform capabilities — proposed

Android Calendar Provider and iOS EventKit are candidates for read-only OS calendar access, including OS-synchronized Google calendars. Local notifications, secure keys, background refresh, shortcuts, widgets and offline speech need separate evaluation and permission handling. iOS scheduling and Android exact alarms impose limits; reconcile without assuming background execution. Native watch and widget data must be discreet. No integrations are implemented.


## Future native calendar discovery

The approved future integration uses Android Calendar Provider and iOS EventKit to discover calendars exposed by the operating system, subject to permission. Together will not require separate Google, Microsoft, or Apple account authentication. Discovery and visibility are separate: external calendars newly discovered are disabled by default, clearly identified as new, and enabled only by an explicit user choice. Visibility preferences use stable source identifiers and persist locally.

Refresh discovered calendars when the app returns to the foreground, support manual refresh, and observe native changes where supported. Handle calendars being added, removed, or renamed, and events being added, modified, or deleted. Permission revocation must be handled explicitly. Locally available calendar data must remain accessible offline in accordance with permission and privacy constraints. The implementation remains future work; no native integration has been added.
