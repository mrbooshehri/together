# D8 Requirement-Level Acceptance Status

| Approved area | Status | Evidence / limit |
|---|---|---|
| First-run orientation | **Accepted** | Existing dismissible orientation/widget evidence reused; only its non-sensitive completion flag is retained. No personal data is collected. |
| Settings organization and navigation | **Accepted** | Your Space → Settings integrated test passed; installed app exposed the Settings route, Privacy & security, Application lock, and More settings sections. |
| Appearance preferences | **Accepted** | Existing System/Light/Dark controller and storage tests plus the integrated Settings shell test reused; no owner appearance value was changed during runtime review. |
| Optional lock, timeout, authentication | **Accepted** | C1 fake-clock, system-authentication, cancel-preservation, timeout persistence and emulator evidence reused. After data-preserving update, read-only UI confirmed the existing lock remained off and its selected timeout remained 1 minute. Neither was changed. |
| Background and sensitive-content concealment | **Accepted** | C1 accepted lock-independent concealment and `FLAG_SECURE` evidence reused; `FLAG_SECURE` remained active. |
| Notification settings and permission management | **Accepted** | C3 native Android permission workflow/status-state evidence reused. Installed Settings reported Android notifications allowed and explicitly said delivery remains disabled. No permission request, revoke, or system-settings change was performed. |
| Calendar settings | **Accepted** | Settings Calendar route now offers **Open Calendar**. Focused shell test passed. Installed app navigated to existing Calendar, exposing Gregorian/Jalali and Month/Year controls; existing permissions and date preference were not changed. |
| Data management | **Accepted at gated boundary** | Installed UI disclosed session-only content and closed persistence gate. Backup/restore buttons were disabled; Android automatic backup exclusion was described separately. |
| Encrypted backup and restore | **Accepted synthetic; production UI gated** | Accepted C2 encrypted SQLCipher/SAF synthetic archive, wrong-passphrase/corruption rejection, replacement, restart and canonical-link evidence reused. No archive workflow was repeated. SEC-004 remains partial; SEC-011 system backup/data transfer remains blocked. |
| Domain deletion and retention | **Accepted synthetic** | C2 twelve-repository lifecycle evidence reused; Cycle history-only and full-data deletion semantics remain distinct. Production deletion remains gated with production storage. |
| Universal delete-all UI / global retention policy | **Deferred** | No approved D8 requirement specifies a one-tap global wipe or global retention interval. Do not invent scope that could override Cycle consent/history semantics. |
| About Together | **Accepted** | Installed route displayed accurate offline-first, AI-free, non-monitoring, human-action description; no external integration. |
| Production persistence and normal notification delivery | **Gated** | Remain disabled; not activated or bypassed. |
| Physical-device authentication/Keystore and system Backup Manager/data transfer | **Deferred / blocked** | Physical hardware unavailable; SEC-012/SEC-020 and SEC-004/SEC-011 criteria remain mandatory and are not waived by emulator or SAF evidence. |

## Focused D8 verification

- Focused Settings → Calendar shell regression: **1 passed**.
- Existing Your Space → Settings → privacy/application lock/appearance/notification panel/Data management shell test: **1 passed**.
- Data-management gated-controls test: **1 passed**.
- Managed Flutter reload rebuilt and installed the updated debug APK in place using the existing session; no uninstall, clear-data, reset, permission mutation or destructive runner occurred. Read-only runtime checks confirmed the app package remained installed, Calendar and notification permissions remained granted, application lock remained off with the 1-minute timeout selected, and `FLAG_SECURE` remained active. Emulator runtime page size was **16384**.
- Encrypted backup/restore and C1/C3 acceptance workflows were not repeated.

## Review result

The source change only adds a route from the already explanatory Calendar status page to the existing Calendar destination. No permission, owner setting, persistent-data behavior, backup implementation, deletion semantics, or production gate changed.
