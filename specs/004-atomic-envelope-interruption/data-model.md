# Evidence Model

No application data model changes are proposed.

| Existing artifact | Relationship required on reopen |
|---|---|
| Android Keystore wrapping alias | Must unwrap the envelope key; missing/unusable key fails closed. |
| Atomic key envelope | Must be the valid prior or committed envelope corresponding to the encrypted database. |
| Synthetic SQLCipher database | Must remain decryptable and retain its synthetic record when a valid envelope is recovered. |
| Synthetic sidecars and AtomicFile temporary/backup files | Must be reconciled or removed by existing recovery and cleanup paths. |
