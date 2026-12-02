# Platform capabilities — proposed

Together is Android-only. Android Calendar Provider is a future candidate for read-only OS calendar access, including calendars synchronized by the device; it is not implemented. Local notifications, Android secure keys, background refresh, shortcuts, widgets and offline speech need separate evaluation and permission handling. Android scheduling limits must be respected without assuming background execution. Native watch and widget data must be discreet. No integrations are implemented. The retained iOS scaffold is inactive and not a supported target.


## Future native calendar discovery

The proposed Android integration uses Calendar Provider to discover calendars exposed by the operating system, subject to permission. Together will not require separate provider-account authentication. Discovery and visibility are separate: external calendars newly discovered are disabled by default, clearly identified as new, and enabled only by an explicit user choice. Visibility preferences use stable source identifiers and would persist locally after an approved storage implementation.

Refresh discovered calendars when the app returns to the foreground, support manual refresh, and observe native changes where supported. Handle calendars being added, removed, or renamed, and events being added, modified, or deleted. Permission revocation must be handled explicitly. Locally available calendar data must remain accessible offline in accordance with permission and privacy constraints. This Android implementation remains future work; no native integration has been added.
