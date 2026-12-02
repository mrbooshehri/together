# Encryption strategy — proposed

Before production records, evaluate a maintained encrypted SQLite solution and secure random key lifecycle backed by Android Keystore and iOS Keychain. Define migrations, key rotation, recovery, deletion, backup and extension access; test failure modes. No custom cryptography. No encryption, key management, app lock or backup exclusion is implemented.

## Cycle data boundary

Phase 3.4.4 Cycle records, notes, settings, privacy preference and consent authorization currently exist only in the in-memory `CycleSession`; they are discarded when the process ends. The UI's concealment control is visual concealment, not encryption or authentication. Do not persist real sensitive cycle information until the storage decision and key lifecycle are implemented and reviewed.

Before persistence, define durable consent records and revocation behavior, authentication/biometric protection, backup/journal handling, and verifiable secure deletion for individual records and full history. Secure deletion must cover all copies and storage artifacts that can retain sensitive values; clearing an in-memory list is not secure erasure. Notification and care-planning integrations must avoid exposing sensitive data and require separately approved designs.
