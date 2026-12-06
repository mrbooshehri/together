import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/application_state.dart';
import 'package:together/app/demo_configuration.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/domain/activity_definition.dart';
import 'package:together/domain/activity_snapshot.dart';
import 'package:together/domain/recorded_actions.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/insights/recorded_actions_page.dart';
import 'package:together/features/insights/recorded_action_time_zone.dart';
import 'package:together/l10n/app_localizations.dart';
import 'package:together/storage/database_providers.dart';

void main() {
  final now = DateTime(2026, 12, 6, 14, 30);
  final createdAt = UtcInstant.fromDateTime(now);
  final activity = ActivityDefinition(
    id: UuidV4.parse('11111111-1111-4111-8111-111111111111'),
    name: 'Prepare a warm drink',
    categoryCode: ActivityCategoryCode.careComfort,
    contextCodes: [ActivityContextCode.anyTime],
    personalNotes: 'Private definition note',
    requiresPreparation: true,
    preparationNotes: 'Private preparation note',
    createdAt: createdAt,
    modifiedAt: createdAt,
  );

  ApplicationSessions createApplication() {
    final application = ApplicationSessions.create(
      clock: () => now,
      demoSettings: const DemoSettings(),
    );
    application.care.activities.create(activity, now: now);
    return application;
  }

  UuidV4 parseId(String suffix) =>
      UuidV4.parse('22222222-2222-4222-8222-$suffix');

  RecordedAction action({String? note}) => RecordedAction(
    id: parseId('000000000001'),
    occurredAt: createdAt,
    originalLocalDate: LocalDate(2026, 12, 6),
    timeZoneId: TimeZoneId.parse('Asia/Tehran'),
    snapshot: ActivitySnapshot.fromDefinition(activity),
    categoryCode: activity.categoryCode,
    origin: RecordedActionOrigin.selfInitiated,
    actionNotes: note,
    activityDefinitionId: activity.id,
  );

  Widget app(ApplicationSessions application, Widget child, {int nextId = 2}) =>
      ProviderScope(
        overrides: [
          databasePersistenceGateProvider.overrideWithValue(false),
          demoSettingsProvider.overrideWithValue(const DemoSettings()),
          localTimeZoneIdProvider.overrideWith(
            (_) async => TimeZoneId.parse('Asia/Tehran'),
          ),
          recordedActionLocalTimeFieldsProvider.overrideWith(
            (_, _) async => const LocalDateTimeFields(
              year: 2026,
              month: 12,
              day: 6,
              hour: 14,
              minute: 30,
            ),
          ),
          recordedActionIdGeneratorProvider.overrideWithValue(
            _SequenceIdGenerator(nextId),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: TogetherTheme.light(),
          darkTheme: TogetherTheme.dark(),
          home: child,
        ),
      );

  testWidgets(
    'capture snapshots omit definition notes and retain local provenance',
    (tester) async {
      final application = createApplication();
      await tester.pumpWidget(
        app(
          application,
          RecordedActionCapturePage(
            application: application,
            onBack: () {},
            onProfile: () {},
            bottomPadding: 24,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Log an action'), findsOneWidget);
      expect(find.text('No activities available'), findsNothing);
      await tester.tap(find.text('Choose an activity'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Prepare a warm drink').last);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('action-notes')),
        240,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.enterText(
        find.byKey(const ValueKey('action-notes')),
        'Asked first.',
      );
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('save-action')),
        240,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const ValueKey('save-action')));
      await tester.pumpAndSettle();

      final saved =
          application.recordedActions.history!.effectiveActions.single;
      expect(saved.id, parseId('000000000002'));
      expect(saved.activityDefinitionId, activity.id);
      expect(saved.snapshot, ActivitySnapshot.fromDefinition(activity));
      expect(saved.snapshot.toJson(), isNot(contains('personalNotes')));
      expect(saved.snapshot.toJson(), isNot(contains('preparationNotes')));
      expect(saved.actionNotes, 'Asked first.');
      expect(saved.originalLocalDate, LocalDate(2026, 12, 6));
      expect(saved.timeZoneId, TimeZoneId.parse('Asia/Tehran'));
      expect(saved.occurredAt, createdAt);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('history shows effective actions and correction details', (
    tester,
  ) async {
    final application = createApplication();
    final original = action(note: 'Original explicit note');
    application.recordedActions.append(original);
    RecordedAction? correctionTarget;

    await tester.pumpWidget(
      app(
        application,
        RecordedActionsPage(
          application: application,
          onBack: () {},
          onProfile: () {},
          onCapture: () {},
          onCorrect: (value) => correctionTarget = value,
          bottomPadding: 24,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Prepare a warm drink'), findsOneWidget);
    await tester.tap(find.text('Prepare a warm drink'));
    await tester.pumpAndSettle();
    expect(find.text('Original explicit note'), findsOneWidget);
    expect(find.text('Private definition note'), findsNothing);
    expect(find.text('Private preparation note'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('correct-action')));
    await tester.pumpAndSettle();
    expect(correctionTarget, same(original));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'correction appends a version and deletion removes the whole chain',
    (tester) async {
      final application = createApplication();
      final original = action(note: 'Original note');
      application.recordedActions.append(original);
      application.care.activities.update(
        activity.copyWith(name: 'Renamed after recording'),
        now: now,
      );

      await tester.pumpWidget(
        app(
          application,
          RecordedActionCapturePage(
            application: application,
            correction: original,
            onBack: () {},
            onProfile: () {},
            bottomPadding: 24,
          ),
          nextId: 3,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Correct action'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('action-notes')),
        240,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.enterText(
        find.byKey(const ValueKey('action-notes')),
        'Corrected note',
      );
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('save-action')),
        240,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const ValueKey('save-action')));
      await tester.pumpAndSettle();

      final corrected =
          application.recordedActions.history!.effectiveActions.single;
      expect(corrected.id, parseId('000000000003'));
      expect(corrected.correctionOfId, original.id);
      expect(corrected.actionNotes, 'Corrected note');
      expect(corrected.snapshot, original.snapshot);
      expect(application.recordedActions.history!.actions, hasLength(2));

      await tester.pumpWidget(
        app(
          application,
          RecordedActionsPage(
            application: application,
            onBack: () {},
            onProfile: () {},
            onCapture: () {},
            onCorrect: (_) {},
            bottomPadding: 24,
          ),
          nextId: 4,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Corrected note'), findsOneWidget);
      await tester.tap(find.text('Prepare a warm drink'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('delete-action-chain')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('confirm-delete-action-chain')),
      );
      await tester.pumpAndSettle();

      expect(application.recordedActions.history!.actions, isEmpty);
      expect(find.text('No actions recorded yet'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}

final class _SequenceIdGenerator implements UuidV4Generator {
  _SequenceIdGenerator(this.index);
  int index;

  @override
  UuidV4 next() {
    final value = index++;
    return UuidV4.parse(
      '22222222-2222-4222-8222-${value.toString().padLeft(12, '0')}',
    );
  }
}
