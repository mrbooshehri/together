import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/insights_demo_fixtures.dart';
import '../domain/insights_goals.dart';
import '../features/agenda/agenda_data.dart';
import '../features/care/care_activity_library.dart';
import '../features/care/care_fixtures.dart';
import '../features/care/care_inventory.dart';
import '../features/care/care_preferences_fixtures.dart';
import '../features/care/care_preferences_model.dart';
import '../features/insights/recorded_action_session.dart';
import '../features/ideas/saved_idea_session.dart';
import '../features/messages/message_treasury_session.dart';
import '../features/scheduling/scheduling_sessions.dart';
import '../domain/jalali_calendar.dart';
import 'demo_configuration.dart';

typedef AppClock = DateTime Function();

final appClockProvider = Provider<AppClock>((ref) => DateTime.now);

final demoSettingsProvider = Provider<DemoSettings>(
  (ref) => DemoConfiguration.current,
);

abstract interface class AppearanceSettingsStorage {
  Future<String?> readAppearance();
  Future<void> writeAppearance(String value);
}

final appearanceSettingsStorageProvider = Provider<AppearanceSettingsStorage>(
  (ref) => SharedPreferencesAppearanceStorage(),
);

final appearanceControllerProvider =
    NotifierProvider<AppearanceController, ThemeMode>(AppearanceController.new);

abstract interface class CalendarDateSystemStorage {
  Future<String?> readCalendarDateSystem();
  Future<void> writeCalendarDateSystem(String value);
}

final calendarDateSystemStorageProvider = Provider<CalendarDateSystemStorage>(
  (ref) => SharedPreferencesCalendarDateSystemStorage(),
);

final calendarDateSystemProvider =
    NotifierProvider<CalendarDateSystemController, CalendarDateSystem>(
      CalendarDateSystemController.new,
    );

final class SharedPreferencesCalendarDateSystemStorage
    implements CalendarDateSystemStorage {
  static const _key = 'together.calendar.dateSystem';
  SharedPreferencesAsync? _preferences;

  SharedPreferencesAsync get _instance =>
      _preferences ??= SharedPreferencesAsync();

  @override
  Future<String?> readCalendarDateSystem() => _instance.getString(_key);

  @override
  Future<void> writeCalendarDateSystem(String value) =>
      _instance.setString(_key, value);
}

/// Global display preference. Canonical dates remain Gregorian civil dates or
/// instants; this controller only selects their user-facing calendar basis.
final class CalendarDateSystemController extends Notifier<CalendarDateSystem> {
  late CalendarDateSystemStorage _storage;
  Future<void> _writes = Future<void>.value();
  bool _restored = false;

  @override
  CalendarDateSystem build() {
    _storage = ref.watch(calendarDateSystemStorageProvider);
    return CalendarDateSystem.gregorian;
  }

  Future<void> restore() async {
    if (_restored) return;
    try {
      state = switch (await _storage.readCalendarDateSystem()) {
        'jalali' => CalendarDateSystem.jalali,
        _ => CalendarDateSystem.gregorian,
      };
    } catch (_) {
      state = CalendarDateSystem.gregorian;
    }
    _restored = true;
  }

  void setSystem(CalendarDateSystem next) {
    if (state == next) return;
    state = next;
    _writes = _writes.catchError((Object _) {}).then((_) async {
      if (state != next) return;
      try {
        await _storage.writeCalendarDateSystem(next.name);
      } catch (_) {
        // A non-sensitive display preference cannot block calendar use.
      }
    });
  }

  Future<void> flushWrites() => _writes;
}

abstract interface class OnboardingSettingsStorage {
  Future<bool> readCompleted();
  Future<void> writeCompleted(bool completed);
}

final onboardingSettingsStorageProvider = Provider<OnboardingSettingsStorage>(
  (ref) => SharedPreferencesOnboardingSettingsStorage(),
);

final class SharedPreferencesOnboardingSettingsStorage
    implements OnboardingSettingsStorage {
  static const _key = 'together.onboarding.completed';
  SharedPreferencesAsync? _preferences;

  SharedPreferencesAsync get _instance =>
      _preferences ??= SharedPreferencesAsync();

  @override
  Future<bool> readCompleted() async => await _instance.getBool(_key) ?? false;

  @override
  Future<void> writeCompleted(bool completed) =>
      _instance.setBool(_key, completed);
}

final class SharedPreferencesAppearanceStorage
    implements AppearanceSettingsStorage {
  SharedPreferencesAppearanceStorage();

  static const _key = 'together.appearance.mode';
  SharedPreferencesAsync? _preferences;

  SharedPreferencesAsync get _instance =>
      _preferences ??= SharedPreferencesAsync();

  @override
  Future<String?> readAppearance() => _instance.getString(_key);

  @override
  Future<void> writeAppearance(String value) async {
    await _instance.setString(_key, value);
  }
}

/// Applies appearance changes immediately and serializes best-effort writes.
/// A storage failure never prevents the in-memory theme from changing.
final class AppearanceController extends Notifier<ThemeMode> {
  late AppearanceSettingsStorage _storage;
  Future<void> _writes = Future<void>.value();
  bool _restored = false;

  @override
  ThemeMode build() {
    _storage = ref.watch(appearanceSettingsStorageProvider);
    return ThemeMode.system;
  }

  bool get isRestored => _restored;

  Future<void> restore() async {
    if (_restored) return;
    try {
      final stored = await _storage.readAppearance();
      state = switch (stored) {
        'system' => ThemeMode.system,
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };
    } catch (_) {
      state = ThemeMode.system;
    }
    _restored = true;
  }

  void setMode(ThemeMode mode) {
    state = mode;
    final requestedValue = mode.name;
    _writes = _writes.catchError((Object _) {}).then((_) async {
      if (state.name == requestedValue) {
        try {
          await _storage.writeAppearance(requestedValue);
        } catch (_) {
          // The active theme remains valid even when persistence fails.
        }
      }
    });
  }

  Future<void> flushWrites() => _writes;
}

/// Existing session owners assembled at application scope.
final class CareApplicationSession {
  CareApplicationSession({
    required this.fixture,
    required this.demoSettings,
    required this.cycle,
    required this.activities,
    required this.inventory,
    required this.preferences,
    required this.completedSuggestionIds,
    this.hasFixtureOverride = false,
  });

  final CareFixture fixture;
  final DemoSettings demoSettings;
  final CycleSession cycle;
  final CareActivitySession activities;
  final List<InventoryItem> inventory;
  final List<CarePreference> preferences;
  final Set<int> completedSuggestionIds;
  final bool hasFixtureOverride;

  final Set<void Function(List<InventoryItem>)> _inventoryListeners = {};
  final Set<void Function(List<CarePreference>)> _preferenceListeners = {};

  Stream<List<InventoryItem>> watchInventory() => Stream.multi((output) {
    void listener(List<InventoryItem> value) => output.add(value);
    _inventoryListeners.add(listener);
    output.onCancel = () => _inventoryListeners.remove(listener);
    output.add(List.unmodifiable(inventory));
  });

  Stream<List<CarePreference>> watchPreferences() => Stream.multi((output) {
    void listener(List<CarePreference> value) => output.add(value);
    _preferenceListeners.add(listener);
    output.onCancel = () => _preferenceListeners.remove(listener);
    output.add(List.unmodifiable(preferences));
  });

  void publishInventory() {
    final snapshot = List<InventoryItem>.unmodifiable(inventory);
    for (final listener in List.of(_inventoryListeners)) {
      listener(snapshot);
    }
  }

  void publishPreferences() {
    final snapshot = List<CarePreference>.unmodifiable(preferences);
    for (final listener in List.of(_preferenceListeners)) {
      listener(snapshot);
    }
  }
}

CareApplicationSession createCareApplicationSession({
  required AppClock clock,
  required DemoSettings demo,
  CareFixture? fixtureOverride,
  CareActivitySession? activitySessionOverride,
}) {
  final now = clock();
  final scenario =
      fixtureOverride?.scenario ??
      CareScenario.values
          .where((value) => value.name == demo.careStateName)
          .firstOrNull ??
      CareScenario.upcoming;
  final fixture =
      fixtureOverride ??
      (demo.care
          ? CareFixture.example(scenario, now)
          : const CareFixture(scenario: CareScenario.disabled));
  final cycle = demo.care || fixtureOverride != null
      ? exampleCycleSession(fixture.scenario, now)
      : CycleSession();
  final useFixtures = demo.care || fixtureOverride?.restockCount != null;
  return CareApplicationSession(
    fixture: fixture,
    demoSettings: demo,
    cycle: cycle,
    activities:
        activitySessionOverride ??
        CareActivitySession(
          activities: demo.care ? careActivityDemoFixtures(now) : const [],
        ),
    inventory: useFixtures ? exampleInventory(now) : <InventoryItem>[],
    preferences: useFixtures ? examplePreferences(now) : <CarePreference>[],
    completedSuggestionIds: <int>{},
    hasFixtureOverride: fixtureOverride != null,
  );
}

final class ApplicationSessions {
  ApplicationSessions({
    required this.clock,
    required this.demoSettings,
    required this.agenda,
    required this.care,
    required this.goals,
    required this.insightsDemo,
    required this.recordedActions,
    required this.savedIdeas,
    required this.messages,
    required this.scheduling,
  });

  factory ApplicationSessions.create({
    required AppClock clock,
    required DemoSettings demoSettings,
  }) {
    final now = clock();
    final insightsDemo = demoSettings.insights
        ? InsightsDemoFixtures.create(now: now)
        : null;
    final agenda = AgendaSession(
      items: demoSettings.agenda ? demoAgenda(now) : const <AgendaItem>[],
    );
    return ApplicationSessions(
      clock: clock,
      demoSettings: demoSettings,
      agenda: agenda,
      care: createCareApplicationSession(clock: clock, demo: demoSettings),
      goals: insightsDemo?.goalSession ?? PersonalGoalSession(),
      insightsDemo: insightsDemo,
      recordedActions: RecordedActionSession(),
      savedIdeas: SavedIdeaSession(),
      messages: MessageTreasurySession(),
      scheduling: SchedulingApplicationSession(),
    );
  }

  final AppClock clock;
  final DemoSettings demoSettings;
  final AgendaSession agenda;
  final CareApplicationSession care;
  final PersonalGoalSession goals;
  final InsightsDemoFixture? insightsDemo;
  final RecordedActionSession recordedActions;
  final SavedIdeaSession savedIdeas;
  final MessageTreasurySession messages;
  final SchedulingApplicationSession scheduling;
}

final class ApplicationSessionsSnapshot {
  const ApplicationSessionsSnapshot({
    required this.sessions,
    required this.revision,
  });

  final ApplicationSessions sessions;
  final int revision;
}

final applicationSessionsProvider =
    NotifierProvider<ApplicationSessionsNotifier, ApplicationSessionsSnapshot>(
      ApplicationSessionsNotifier.new,
    );

final class ApplicationSessionsNotifier
    extends Notifier<ApplicationSessionsSnapshot> {
  @override
  ApplicationSessionsSnapshot build() {
    final sessions = ApplicationSessions.create(
      clock: ref.watch(appClockProvider),
      demoSettings: ref.watch(demoSettingsProvider),
    );
    return ApplicationSessionsSnapshot(sessions: sessions, revision: 0);
  }

  /// Publishes mutations made through the existing session APIs while
  /// retaining each application-owned session instance.
  void refresh() {
    state = ApplicationSessionsSnapshot(
      sessions: state.sessions,
      revision: state.revision + 1,
    );
  }
}
