# Feature Specification: D8 Product Readiness Functional Completion

**Feature Branch**: `012-d8-product-readiness`
**Created**: 2026-12-23
**Status**: Accepted at the approved user-facing and gated synthetic boundaries
**Input**: Complete approved D8 user-facing Settings, orientation, appearance, optional lock, privacy, notification permission, Calendar, data-management, backup/restore disclosure, retention/deletion, and About behavior. Reuse accepted C1–C3 evidence. Keep production storage and ordinary notification delivery gated, preserve owner data/settings, and defer physical-device/system-backup requirements without waiving them.

## User stories

### User Story 1 — Understand and reach available settings (P1)

From Your Space, users can reach organized settings, review actual app/privacy status, and navigate to the existing Calendar display preferences and source controls.

### User Story 2 — Control non-sensitive preferences and optional protection (P1)

Users can choose appearance and manage the optional Android-authenticated application lock and inactivity timeout. Background concealment and recent-app screenshot protection remain independent of the optional lock.

### User Story 3 — Understand gated data and notification capabilities (P1)

Users see current Android notification-permission status, can explicitly request OS permission or open Android settings, and are told that permission does not activate gated delivery. Data-management controls accurately disclose and enforce the closed production persistence gate.

### User Story 4 — Review local data boundaries and app information (P1)

Users can review manual encrypted backup/restore behavior where the security gate permits it, existing domain-specific deletion/retention semantics, and About Together information without a fabricated global wipe policy.

## Functional requirements

- **FR-001**: First-run orientation and its non-sensitive completion preference MUST remain dismissible and must not collect personal data.
- **FR-002**: Settings MUST be reachable from the approved Your Space navigation and accurately distinguish active controls from status-only or gated functionality.
- **FR-003**: Appearance choices MUST use the existing independent non-sensitive preference owner.
- **FR-004**: The optional application lock MUST use Android system authentication, retain its approved timeout choices, and remain separate from always-on background concealment and `FLAG_SECURE`.
- **FR-005**: Notification Settings MUST reflect Android permission state and offer the standard permission request only after explicit user action; denied/dismissed/revoked states link to Android settings. Permission grants MUST NOT activate the normal delivery security gate.
- **FR-006**: Calendar Settings MUST lead users to existing date-system and source controls without changing source enablement or OS permission.
- **FR-007**: Data management MUST keep backup/restore disabled when the production persistence gate is closed and explain the actual gate and backup boundary.
- **FR-008**: Existing encrypted backup/restore, repository retention/deletion, and Cycle-specific deletion semantics MUST remain unchanged; no destructive global deletion policy may be invented.
- **FR-009**: About Together MUST provide accurate offline-first, AI-free, non-monitoring, and human-action information.
- **FR-010**: Physical-device authentication and Android system Backup Manager/data-transfer requirements remain separately deferred/blocked; emulator and SAF evidence MUST NOT waive them.

## Boundaries

No production storage/notification gate activation, new deletion policy, cloud/account/recovery service, app redesign, supervisor change, or D9 work.
