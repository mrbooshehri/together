# Interaction standards

- Global navigation reflects user intent; contextual creation belongs beside the relevant content.
- Secondary pages expose clear parent context and predictable app/system Back behavior.
- Save, cancel, outside dismissal and dirty-state confirmation preserve draft and origin contracts.
- Application modal overlays use the root navigator and cover the full shell.
- Validation errors preserve input. Keyboard-visible editors keep fields and actions reachable; verify with the keyboard actually shown where possible.
- Never report a Recorded Action unless one was created. Never infer partner availability, consent or feelings.
- Cycle participation, concealment, history and independent deletion remain canonical and privacy-safe.
- Calendar, Today and Agenda share the application session's local clock. Current-day state refreshes on local midnight, application resume and parent/root return; deliberate historical dates and browsed periods remain selected until the user chooses Today.
- “Today” period navigation remains available whenever either the selected day differs from today or the displayed period differs in the active calendar system.
- Calendar Month/Year selection switches content in place. Selecting a Year month opens that Month view; it does not open Agenda. Category selection remains unchanged when changing view or period, and `All` restores all sources/categories still allowed by source settings.
- Mutually exclusive selections use one traveling indicator, retarget continuously during rapid changes, preserve stable touch targets and honor reduced-motion settings. The indicator is decorative and adds no accessibility node.
- No automatic interpersonal messages. No user data or production persistence/notification behavior outside approved gates.
- Do not consolidate all modals as incidental UI work; D10.6.H2–H3 is the established modal review/approval boundary.
