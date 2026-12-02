# Software design

The Flutter project lives in apps/mobile. Presentation uses localization resources; domain holds pure Dart models and contracts. Future application services coordinate use cases; data and platform implementations remain absent until needed. Dependencies point toward domain. No database or secure storage exists yet. See SYSTEM_ARCHITECTURE.md and DATA_MODEL.md.
