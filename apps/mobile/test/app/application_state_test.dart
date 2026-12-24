import '../support/test_authentication_platform.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:together/app/application_state.dart';
import 'package:together/app/demo_configuration.dart';
import 'package:together/features/care/care_inventory.dart';
import 'package:together/features/space/settings_pages.dart';
import 'package:together/main.dart';

void main() {
  group('application session ownership', () {
    test('one provider container owns stable shared session instances', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final first = container.read(applicationSessionsProvider).sessions;
      final second = container.read(applicationSessionsProvider).sessions;

      expect(identical(first, second), isTrue);
      expect(identical(first.agenda, second.agenda), isTrue);
      expect(identical(first.care.cycle, second.care.cycle), isTrue);
      expect(first.care.cycle.records, isEmpty);
      expect(first.goals.goals, isEmpty);
    });

    test(
      'session changes publish a new revision without replacing sessions',
      () {
        final container = ProviderContainer();
        addTearDown(container.dispose);
        final before = container.read(applicationSessionsProvider);

        container.read(applicationSessionsProvider.notifier).refresh();
        final after = container.read(applicationSessionsProvider);

        expect(after.revision, before.revision + 1);
        expect(identical(after.sessions, before.sessions), isTrue);
      },
    );

    test('separate provider containers do not share personal sessions', () {
      final first = ProviderContainer();
      final second = ProviderContainer();
      addTearDown(first.dispose);
      addTearDown(second.dispose);

      expect(
        identical(
          first.read(applicationSessionsProvider).sessions,
          second.read(applicationSessionsProvider).sessions,
        ),
        isFalse,
      );
    });

    test('a new application session starts without prior personal values', () {
      final previous = ProviderContainer();
      final oldSessions = previous.read(applicationSessionsProvider).sessions;
      oldSessions.care.cycle.hidden = true;
      oldSessions.care.inventory.add(
        const InventoryItem(
          id: 'test-only',
          name: 'Synthetic item',
          category: InventoryCategory.other,
          quantity: 1,
          minimum: 1,
          unit: 'items',
        ),
      );
      previous.dispose();

      final restarted = ProviderContainer();
      addTearDown(restarted.dispose);
      final newSessions = restarted.read(applicationSessionsProvider).sessions;

      expect(newSessions.care.cycle.hidden, isFalse);
      expect(newSessions.care.inventory, isEmpty);
      expect(newSessions.care.cycle.records, isEmpty);
    });

    test('normal mode starts without fictional personal sessions', () {
      final container = ProviderContainer(
        overrides: [
          demoSettingsProvider.overrideWithValue(const DemoSettings()),
        ],
      );
      addTearDown(container.dispose);
      final sessions = container.read(applicationSessionsProvider).sessions;

      expect(sessions.agenda.items, isEmpty);
      expect(sessions.care.cycle.records, isEmpty);
      expect(sessions.care.activities.activities, isEmpty);
      expect(sessions.care.inventory, isEmpty);
      expect(sessions.care.preferences, isEmpty);
      expect(sessions.goals.goals, isEmpty);
      expect(sessions.insightsDemo, isNull);
    });

    test('explicit demo flags build only their shared synthetic sessions', () {
      final container = ProviderContainer(
        overrides: [
          appClockProvider.overrideWithValue(() => DateTime(2026, 12, 3)),
          demoSettingsProvider.overrideWithValue(
            const DemoSettings(today: true, care: true, insights: true),
          ),
        ],
      );
      addTearDown(container.dispose);
      final sessions = container.read(applicationSessionsProvider).sessions;

      expect(sessions.agenda.items, isNotEmpty);
      expect(sessions.care.cycle.records, isNotEmpty);
      expect(sessions.care.activities.activities, isNotEmpty);
      expect(sessions.care.preferences, isNotEmpty);
      expect(sessions.insightsDemo, isNotNull);
      expect(
        identical(sessions.goals, sessions.insightsDemo!.goalSession),
        isTrue,
      );
    });

    test('Today Agenda completion remains in the application session', () {
      final container = ProviderContainer(
        overrides: [
          appClockProvider.overrideWithValue(() => DateTime(2026, 12, 3)),
          demoSettingsProvider.overrideWithValue(
            const DemoSettings(today: true),
          ),
        ],
      );
      addTearDown(container.dispose);
      final owner = container.read(applicationSessionsProvider).sessions;
      final action = owner.agenda.items.firstWhere(
        (item) => item.event.title == 'Give her a call',
      );

      owner.agenda.toggle(action.id);
      container.read(applicationSessionsProvider.notifier).refresh();

      expect(owner.agenda.isCompleted(action.id), isTrue);
      expect(owner.recordedActions.history, isNull);
      expect(
        identical(
          container.read(applicationSessionsProvider).sessions.agenda,
          owner.agenda,
        ),
        isTrue,
      );
    });

    test(
      'provider listeners observe changes without replacing session owner',
      () {
        final container = ProviderContainer();
        addTearDown(container.dispose);
        final original = container.read(applicationSessionsProvider).sessions;
        var notifications = 0;
        final subscription = container.listen(
          applicationSessionsProvider,
          (_, _) => notifications++,
        );
        addTearDown(subscription.close);

        container.read(applicationSessionsProvider.notifier).refresh();

        expect(notifications, 1);
        expect(
          identical(
            container.read(applicationSessionsProvider).sessions,
            original,
          ),
          isTrue,
        );
      },
    );

    testWidgets('restores saved appearance before showing the application', (
      tester,
    ) async {
      final storage = _MemoryAppearanceStorage(value: 'dark');

      await tester.pumpWidget(
        TogetherApp(
          authenticationPlatform: TestAuthenticationPlatform(),
          onboardingStorage: CompletedTestOnboardingStorage(),
          showShowcase: false,
          appearanceStorage: storage,
        ),
      );
      await tester.pumpAndSettle();
      await enterTestApplication(tester);
      await tester.pumpAndSettle();

      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeMode, ThemeMode.dark);
      expect(find.text('Make the little things count.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'Your Space settings appearance selection writes only the chosen mode',
      (tester) async {
        final storage = _MemoryAppearanceStorage();
        await tester.pumpWidget(
          TogetherApp(
            authenticationPlatform: TestAuthenticationPlatform(),
            onboardingStorage: CompletedTestOnboardingStorage(),
            showShowcase: false,
            appearanceStorage: storage,
          ),
        );
        await tester.pumpAndSettle();
        await enterTestApplication(tester);
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Profile and settings'));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey('your-space-settings')),
          120,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.ensureVisible(
          find.byKey(const ValueKey('your-space-settings')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('your-space-settings')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('settings-appearance')));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Dark'));
        await tester.tap(find.text('Dark'));
        await tester.pumpAndSettle();

        expect(storage.value, 'dark');
        expect(
          Theme.of(tester.element(find.byType(AppearanceSettingsPage)))
              .brightness,
          Brightness.dark,
        );
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('appearance persistence', () {
    test('missing and invalid values safely restore System', () async {
      for (final value in <String?>[null, 'invalid']) {
        final storage = _MemoryAppearanceStorage(value: value);
        final container = ProviderContainer(
          overrides: [
            appearanceSettingsStorageProvider.overrideWithValue(storage),
          ],
        );
        addTearDown(container.dispose);
        await container.read(appearanceControllerProvider.notifier).restore();
        expect(container.read(appearanceControllerProvider), ThemeMode.system);
      }
    });

    test('storage read failures safely restore System', () async {
      final container = ProviderContainer(
        overrides: [
          appearanceSettingsStorageProvider.overrideWithValue(
            _MemoryAppearanceStorage(readError: StateError('read failed')),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container.read(appearanceControllerProvider.notifier).restore();

      expect(container.read(appearanceControllerProvider), ThemeMode.system);
    });

    test(
      'mode changes are immediate and latest serialized write wins',
      () async {
        final storage = _MemoryAppearanceStorage();
        final container = ProviderContainer(
          overrides: [
            appearanceSettingsStorageProvider.overrideWithValue(storage),
          ],
        );
        addTearDown(container.dispose);
        final controller = container.read(
          appearanceControllerProvider.notifier,
        );
        await controller.restore();

        controller.setMode(ThemeMode.dark);
        controller.setMode(ThemeMode.light);
        await controller.flushWrites();

        expect(container.read(appearanceControllerProvider), ThemeMode.light);
        expect(storage.value, 'light');
      },
    );

    test('write failures do not throw or roll back active theme', () async {
      final storage = _MemoryAppearanceStorage(
        writeError: StateError('write failed'),
      );
      final container = ProviderContainer(
        overrides: [
          appearanceSettingsStorageProvider.overrideWithValue(storage),
        ],
      );
      addTearDown(container.dispose);
      final controller = container.read(appearanceControllerProvider.notifier);
      await controller.restore();

      controller.setMode(ThemeMode.dark);
      await expectLater(controller.flushWrites(), completes);

      expect(container.read(appearanceControllerProvider), ThemeMode.dark);
    });
  });
}

class _MemoryAppearanceStorage implements AppearanceSettingsStorage {
  _MemoryAppearanceStorage({this.value, this.readError, this.writeError});

  String? value;
  final Object? readError;
  final Object? writeError;

  @override
  Future<String?> readAppearance() async {
    if (readError != null) throw readError!;
    return value;
  }

  @override
  Future<void> writeAppearance(String value) async {
    if (writeError != null) throw writeError!;
    this.value = value;
  }
}
