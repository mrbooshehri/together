import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/application_state.dart';
import 'package:together/app/shell_widgets.dart';
import 'package:together/app/demo_configuration.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/domain/activity_definition.dart';
import 'package:together/domain/activity_snapshot.dart';
import 'package:together/domain/recorded_actions.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/insights/recorded_actions_page.dart';
import 'package:together/features/insights/recorded_action_providers.dart';
import 'package:together/features/insights/recorded_action_time_zone.dart';
import 'package:together/l10n/app_localizations.dart';
import 'package:together/storage/database_providers.dart';

void main() {
  final now = DateTime(2026, 12, 6, 14, 30);
  final createdAt = UtcInstant.fromDateTime(now);
  final activity = ActivityDefinition(
    id: UuidV4.parse('11111111-1111-4111-8111-111111111111'),
    name: 'Prepare a warm drink',
    categoryCode: ActivityGeneralCategory.care.categoryCode,
    careCategoryCode: ActivityCategoryCode.careComfort,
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

  Widget app(
    ApplicationSessions application,
    Widget child, {
    int nextId = 2,
    RecordedActionCommands? commands,
  }) => ProviderScope(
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
      if (commands != null)
        recordedActionCommandsProvider(application).overrideWithValue(commands),
    ],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: TogetherTheme.light(),
      darkTheme: TogetherTheme.dark(),
      home: child,
    ),
  );

  Future<void> openCapture(
    WidgetTester tester,
    ApplicationSessions application, {
    RecordedAction? correction,
    int nextId = 2,
    RecordedActionCommands? commands,
  }) async {
    await tester.pumpWidget(
      app(
        application,
        _CaptureLauncher(application: application, correction: correction),
        nextId: nextId,
        commands: commands,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('open-action-capture')));
    await tester.pumpAndSettle();
  }

  testWidgets('capture opens as a protected root modal with fixed actions', (
    tester,
  ) async {
    final application = createApplication();
    await openCapture(tester, application);

    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('Log an action'), findsOneWidget);
    expect(find.byKey(const ValueKey('action-form-footer')), findsOneWidget);
    expect(find.byKey(const ValueKey('cancel-action')), findsOneWidget);
    expect(find.byKey(const ValueKey('save-action')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('cancel-action')));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
    expect(application.recordedActions.history, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Quick Log creates an activity in its canonical editor before recording',
    (tester) async {
      final application = ApplicationSessions.create(
        clock: () => now,
        demoSettings: const DemoSettings(),
      );
      await openCapture(tester, application);
      expect(find.text('No activities available'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('quick-log-create-activity')));
      await tester.pumpAndSettle();
      final name = find.byKey(const ValueKey('activity-name-field'));
      await tester.enterText(name, 'A calm walk together');
      await tester.tap(find.text('Save activity'));
      await tester.pumpAndSettle();

      expect(application.care.activities.activities, hasLength(1));
      expect(find.text('A calm walk together'), findsOneWidget);
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(application.recordedActions.history, isNull);

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('action-notes')),
        240,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.enterText(
        find.byKey(const ValueKey('action-notes')),
        'We chose this ourselves.',
      );
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('save-action')),
        240,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const ValueKey('save-action')));
      await tester.pumpAndSettle();

      expect(application.recordedActions.history, isNotNull);
      expect(
        application
            .recordedActions
            .history!
            .effectiveActions
            .single
            .snapshot
            .activityName,
        'A calm walk together',
      );
      expect(
        application
            .recordedActions
            .history!
            .effectiveActions
            .single
            .actionNotes,
        'We chose this ourselves.',
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('cancelling Quick Log activity creation returns to recording', (
    tester,
  ) async {
    final application = ApplicationSessions.create(
      clock: () => now,
      demoSettings: const DemoSettings(),
    );
    await openCapture(tester, application);
    await tester.tap(find.byKey(const ValueKey('quick-log-create-activity')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel').last);
    await tester.pumpAndSettle();

    expect(find.text('No activities available'), findsOneWidget);
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(application.care.activities.activities, isEmpty);
    expect(application.recordedActions.history, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('unsaved action notes require discard confirmation', (
    tester,
  ) async {
    final application = createApplication();
    await openCapture(tester, application);
    await tester.enterText(
      find.byKey(const ValueKey('action-notes')),
      'Keep this draft',
    );

    await tester.tap(find.byKey(const ValueKey('cancel-action')));
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('keep-action-editing')));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('action-notes')))
          .controller!
          .text,
      'Keep this draft',
    );

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('discard-action')));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
    expect(application.recordedActions.history, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('failed save keeps the unsaved action draft in the sheet', (
    tester,
  ) async {
    final application = createApplication();
    await openCapture(
      tester,
      application,
      commands: RecordedActionCommands(
        session: application.recordedActions,
        repository: () => throw StateError('synthetic repository failure'),
      ),
    );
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
      'Preserve this after failure',
    );
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('save-action')),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const ValueKey('save-action')));
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsOneWidget);
    expect(
      find.text('The action could not be saved. Try again.'),
      findsOneWidget,
    );
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('action-notes')))
          .controller!
          .text,
      'Preserve this after failure',
    );
    expect(application.recordedActions.history, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'capture snapshots omit definition notes and retain local provenance',
    (tester) async {
      final application = createApplication();
      await openCapture(tester, application);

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
          onCorrect: (value) {
            expect(find.byType(BottomSheet), findsNothing);
            correctionTarget = value;
            unawaited(
              showTogetherModal<void>(
                tester.element(find.byType(RecordedActionsPage)),
                (_) => RecordedActionCaptureSheet(
                  application: application,
                  correction: value,
                ),
                isDismissible: false,
                enableDrag: false,
              ),
            );
          },
          bottomPadding: 24,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text('Prepare a warm drink'), findsOneWidget);
    await tester.tap(find.text('Prepare a warm drink'));
    await tester.pumpAndSettle();
    expect(find.text('Original explicit note'), findsOneWidget);
    expect(find.text('Private definition note'), findsNothing);
    expect(find.text('Private preparation note'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('correct-action')));
    await tester.pumpAndSettle();
    expect(correctionTarget, same(original));
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('Correct action'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('cancel-action')));
    await tester.pumpAndSettle();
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
          _CaptureLauncher(application: application, correction: original),
          nextId: 3,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('open-action-capture')));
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
      expect(find.textContaining('Corrected note'), findsNothing);
      await tester.tap(find.text('Prepare a warm drink'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Corrected note'), findsOneWidget);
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

class _CaptureLauncher extends StatelessWidget {
  const _CaptureLauncher({required this.application, this.correction});

  final ApplicationSessions application;
  final RecordedAction? correction;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: FilledButton(
        key: const ValueKey('open-action-capture'),
        onPressed: () => unawaited(
          showTogetherModal<void>(
            context,
            (_) => RecordedActionCaptureSheet(
              application: application,
              correction: correction,
            ),
            isDismissible: false,
            enableDrag: false,
          ),
        ),
        child: const Text('Open action form'),
      ),
    ),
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
