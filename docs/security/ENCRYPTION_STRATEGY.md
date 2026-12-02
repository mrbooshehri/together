# Encryption strategy — proposed

Before production records, evaluate the approved Drift candidate with SQLCipher first and SQLite3MultipleCiphers as an alternative. Protect a cryptographically random database key using Android platform secure storage/Keystore with device-bound semantics. Define migrations, key rotation, non-destructive recovery, explicit deletion and backup exclusion; test failure modes. No custom cryptography. No encryption, key management, biometric app access control or backup exclusion is implemented. Automatic personal-data backups are approved to remain disabled. The retained iOS scaffold is not in the active platform scope.

## Cycle data boundary

Phase 3.4.4 Cycle records, notes, settings, privacy preference and consent authorization currently exist only in the in-memory `CycleSession`; they are discarded when the process ends. The UI's concealment control is visual concealment, not encryption or authentication. Do not persist real sensitive cycle information until the storage decision and key lifecycle are implemented and reviewed.

Before persistence, define durable consent records and revocation behavior, authentication/biometric protection, backup/journal handling, and verifiable secure deletion for individual records and full history. Secure deletion must cover all copies and storage artifacts that can retain sensitive values; clearing an in-memory list is not secure erasure. Notification and care-planning integrations must avoid exposing sensitive data and require separately approved designs.
