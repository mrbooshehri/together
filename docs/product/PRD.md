# Product requirements

Together helps users remember, plan, act, record and reflect on their own thoughtful behavior. Romance, care, planning and analytics are product pillars. Core functions must work offline without an account, backend or AI. Menstrual care is a consent-based optional V1 feature; analytics must not score a partner or relationship. No automatic messages, purchases, calls or reservations. This document includes both intended requirements and implementation status; see the screen inventory and roadmap for delivered scope.


## Scope and principles

Support user-editable profiles, preferences, activities, occasions and plans; manual logging; read-only OS calendar integration; estimated availability; configurable reminders; consent-based care and inventory; and privacy-preserving reports. No automatic purchases, calls, messages, bookings, partner account access or health inference. Care does not replace ordinary romance or assume symptoms. User-defined boundaries override generic suggestions.

The V1 scope includes basic personal analytics and menstrual care, not fertility or medical guidance. Information must be correctable and removable, and recommendations must explain their reasons. The Today, Calendar, Daily Agenda, Care and Phase 3.5.1 Insights Overview UI have been implemented in staged approved scopes. Insights currently calculates only from explicitly provided in-memory history and debug-only synthetic fixtures; the normal shell has no production action/reminder source. Cycle and personal-goal state also remain session-only. This is not a production persistence or logging implementation. Normal mode contains no fictional Insights history, goals, cycle data or implied consent. See SRS.md for current requirements and ROADMAP.md for sequencing.

## Insights — delivered Phase 3.5.1 scope

The accepted Overview summarizes recorded actions over calendar-based reporting periods, provides neutral comparisons, category distribution, elapsed trend buckets, coverage-aware consistency, denominator-aware origin/reminder metrics and a session-only personal-goal preview. These metrics describe the user's recorded behavior; they do not score a partner or relationship. Action logging, reminder outcome capture, full goal management, storage, authentication and scheduling remain future work.
