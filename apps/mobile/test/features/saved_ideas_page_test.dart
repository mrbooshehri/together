import 'dart:ui' show SemanticsAction;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/application_state.dart';
import 'package:together/app/demo_configuration.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/domain/repository_contracts.dart';
import 'package:together/domain/saved_idea.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/ideas/saved_idea_providers.dart';
import 'package:together/features/ideas/saved_ideas_page.dart';
import 'package:together/l10n/app_localizations.dart';
import 'package:together/storage/database_providers.dart';

void main() {
  final now = DateTime.utc(2026, 12, 7, 9);

  ApplicationSessions createApplication() => ApplicationSessions.create(
    clock: () => now,
    demoSettings: const DemoSettings(),
  );

  testWidgets('empty collection creates an idea in the closed-gate session', (
    tester,
  ) async {
    final application = createApplication();
    await tester.pumpWidget(_app(application, dark: true));
    await tester.pumpAndSettle();

    expect(find.text('No ideas saved yet'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('No ideas saved yet')).style?.color,
      TogetherColors.ink,
    );
    await tester.tap(find.byKey(const ValueKey('idea-add-first')));
    await tester.pumpAndSettle();

    expect(find.text('What are you thinking?'), findsOneWidget);
    expect(
      find.text('Save a little something for the future.'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('idea-category-gift')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('idea-category-activity')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('idea-category-message')), findsOneWidget);
    expect(find.byKey(const ValueKey('idea-category-other')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('idea-category-activity')));
    await tester.pumpAndSettle();
    expect(find.text('For example, a pottery class'), findsOneWidget);
    expect(find.text('What would make it meaningful?'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('idea-title-field')),
      'Try a pottery class',
    );
    await tester.enterText(
      find.byKey(const ValueKey('idea-notes-field')),
      'Look for a weekend workshop',
    );
    await tester.tap(find.byKey(const ValueKey('idea-save')));
    await tester.pumpAndSettle();

    expect(application.savedIdeas.ideas, hasLength(1));
    final saved = application.savedIdeas.ideas.single;
    expect(saved.title, 'Try a pottery class');
    expect(saved.type, SavedIdeaType.activity);
    expect(saved.description, 'Look for a weekend workshop');
    expect(saved.createdAt, UtcInstant.fromDateTime(now));
    expect(find.text('Try a pottery class'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('category filters and category-specific placeholders work', (
    tester,
  ) async {
    final application = createApplication();
    for (final (index, type) in SavedIdeaType.values.indexed) {
      application.savedIdeas.save(_idea(index, type));
    }
    await tester.pumpWidget(_app(application));
    await tester.pumpAndSettle();

    expect(find.byKey(ValueKey('idea-card-${_ideaId(0)}')), findsOneWidget);
    expect(find.byKey(ValueKey('idea-card-${_ideaId(1)}')), findsOneWidget);
    expect(find.byKey(ValueKey('idea-card-${_ideaId(2)}')), findsOneWidget);
    expect(find.byKey(ValueKey('idea-card-${_ideaId(3)}')), findsOneWidget);
    for (final type in SavedIdeaType.values) {
      await tester.tap(find.byKey(ValueKey('idea-filter-${type.name}')));
      await tester.pumpAndSettle();
      final expectedIndex = SavedIdeaType.values.indexOf(type);
      for (var index = 0; index < SavedIdeaType.values.length; index++) {
        expect(
          find.byKey(ValueKey('idea-card-${_ideaId(index)}')),
          index == expectedIndex ? findsOneWidget : findsNothing,
        );
      }
      await tester.tap(find.byKey(const ValueKey('idea-add')));
      await tester.pumpAndSettle();
      expect(find.text(_titleHint(type)), findsOneWidget);
      expect(find.text(_notesHint(type)), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('idea-cancel')));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byKey(const ValueKey('idea-filter-all')));
    await tester.pumpAndSettle();
    for (var index = 0; index < SavedIdeaType.values.length; index++) {
      expect(
        find.byKey(ValueKey('idea-card-${_ideaId(index)}')),
        findsOneWidget,
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('editing preserves identity and creation time; delete confirms', (
    tester,
  ) async {
    final application = createApplication();
    final original = _idea(9, SavedIdeaType.message);
    application.savedIdeas.save(original);
    await tester.pumpWidget(_app(application));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(ValueKey('idea-card-${original.id}')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('idea-details-title')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('idea-details-edit')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextFormField>(find.byKey(const ValueKey('idea-title-field')))
          .controller!
          .text,
      original.title,
    );
    await tester.enterText(
      find.byKey(const ValueKey('idea-title-field')),
      'A handwritten note',
    );
    await tester.tap(find.byKey(const ValueKey('idea-save')));
    await tester.pumpAndSettle();

    final updated = application.savedIdeas.ideas.single;
    expect(updated.id, original.id);
    expect(updated.createdAt, original.createdAt);
    expect(updated.title, 'A handwritten note');
    expect(updated.type, SavedIdeaType.message);
    expect(updated.categoryCode, original.categoryCode);

    await tester.tap(find.byKey(ValueKey('idea-card-${original.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('idea-details-delete')));
    await tester.pumpAndSettle();
    expect(find.text('Delete idea?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('idea-delete-cancel')));
    await tester.pumpAndSettle();
    expect(application.savedIdeas.ideas, hasLength(1));

    await tester.tap(find.byKey(ValueKey('idea-card-${original.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('idea-details-delete')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('idea-delete-confirm')));
    await tester.pumpAndSettle();
    expect(application.savedIdeas.ideas, isEmpty);
    expect(find.text('No ideas saved yet'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('failed save keeps the form draft available', (tester) async {
    final application = createApplication();
    await tester.pumpWidget(
      _app(
        application,
        commands: SavedIdeaCommands(
          session: application.savedIdeas,
          repository: () => _FailingSavedIdeaRepository(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final addFirst = find.byKey(const ValueKey('idea-add-first'));
    await tester.scrollUntilVisible(
      addFirst,
      250,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('saved-ideas-scroll')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
    await tester.tap(addFirst);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('idea-title-field')),
      'A saved draft',
    );
    await tester.tap(find.byKey(const ValueKey('idea-save')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('idea-save-error')), findsOneWidget);
    expect(
      tester
          .widget<TextFormField>(find.byKey(const ValueKey('idea-title-field')))
          .controller!
          .text,
      'A saved draft',
    );
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('cancel protects an edited draft from accidental dismissal', (
    tester,
  ) async {
    final application = createApplication();
    await tester.pumpWidget(_app(application));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('idea-add-first')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('idea-title-field')),
      'A weekend idea',
    );
    await tester.tap(find.byKey(const ValueKey('idea-cancel')));
    await tester.pumpAndSettle();

    expect(find.text('Discard changes?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('idea-keep-editing')));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(
      tester
          .widget<TextFormField>(find.byKey(const ValueKey('idea-title-field')))
          .controller!
          .text,
      'A weekend idea',
    );
    await tester.tap(find.byKey(const ValueKey('idea-cancel')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('idea-discard')));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
    expect(application.savedIdeas.ideas, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('category tiles fit a narrow 2x dark-mode form', (tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final application = createApplication();
    await tester.pumpWidget(
      _app(
        application,
        dark: true,
        media: const MediaQueryData(
          size: Size(320, 800),
          textScaler: TextScaler.linear(2),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final addFirst = find.byKey(const ValueKey('idea-add-first'));
    await tester.scrollUntilVisible(
      addFirst,
      250,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('saved-ideas-scroll')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
    await tester.tap(addFirst);
    await tester.pumpAndSettle();

    expect(
      Theme.of(tester.element(find.text('What are you thinking?'))).brightness,
      Brightness.dark,
    );
    for (final type in SavedIdeaType.values) {
      final tile = find.byKey(ValueKey('idea-category-${type.name}'));
      expect(tester.getSize(tile).height, greaterThanOrEqualTo(48));
      expect(tester.getSize(tile).width, greaterThanOrEqualTo(48));
      expect(
        tester
            .getSemantics(tile)
            .getSemanticsData()
            .hasAction(SemanticsAction.tap),
        isTrue,
      );
    }
    expect(find.byKey(const ValueKey('idea-form-footer')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('fixed form footer remains above the keyboard inset', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final application = createApplication();
    await tester.pumpWidget(_app(application));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('idea-add-first')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('idea-add-first')));
    await tester.pumpAndSettle();
    await tester.showKeyboard(find.byKey(const ValueKey('idea-notes-field')));
    tester.view.viewInsets = const FakeViewPadding(bottom: 320);
    await tester.pumpAndSettle();

    expect(
      tester.getRect(find.byKey(const ValueKey('idea-form-footer'))).bottom,
      lessThanOrEqualTo(844),
    );
    expect(tester.takeException(), isNull);
  });
}

Widget _app(
  ApplicationSessions application, {
  SavedIdeaCommands? commands,
  bool dark = false,
  MediaQueryData? media,
}) => ProviderScope(
  overrides: [
    databasePersistenceGateProvider.overrideWithValue(false),
    demoSettingsProvider.overrideWithValue(const DemoSettings()),
    appClockProvider.overrideWithValue(application.clock),
    if (commands != null)
      savedIdeaCommandsProvider(application).overrideWithValue(commands),
  ],
  child: MaterialApp(
    theme: TogetherTheme.light(),
    darkTheme: TogetherTheme.dark(),
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Builder(
      builder: (context) => MediaQuery(
        data: media ?? MediaQuery.of(context),
        child: SavedIdeasPage(
          application: application,
          onBack: () => Navigator.of(context).maybePop(),
          onProfile: () {},
          bottomPadding: 32,
        ),
      ),
    ),
  ),
);

SavedIdea _idea(int index, SavedIdeaType type) => SavedIdea(
  id: _ideaId(index),
  title: switch (type) {
    SavedIdeaType.gift => 'A gift to remember',
    SavedIdeaType.activity => 'An activity to try',
    SavedIdeaType.message => 'A message to share',
    SavedIdeaType.other => 'Another idea',
  },
  type: type,
  description: 'A note for later',
  categoryCode: ActivityCategoryCode.careComfort,
  createdAt: UtcInstant.fromDateTime(DateTime.utc(2026, 12, 1)),
  modifiedAt: UtcInstant.fromDateTime(DateTime.utc(2026, 12, 1)),
);

UuidV4 _ideaId(int index) => UuidV4.parse(
  '00000000-0000-4000-8000-${index.toString().padLeft(12, '0')}',
);

String _titleHint(SavedIdeaType type) => switch (type) {
  SavedIdeaType.gift => 'For example, a thoughtful gift',
  SavedIdeaType.activity => 'For example, a pottery class',
  SavedIdeaType.message => 'For example, a note for later',
  SavedIdeaType.other => 'For example, something to revisit',
};

String _notesHint(SavedIdeaType type) => switch (type) {
  SavedIdeaType.gift => 'What would make it meaningful?',
  SavedIdeaType.activity => 'What would make it meaningful?',
  SavedIdeaType.message => 'Words, memories, or details to include',
  SavedIdeaType.other => 'Add a few details for later',
};

final class _FailingSavedIdeaRepository implements SavedIdeaRepository {
  @override
  Future<void> delete(UuidV4 id) async {}

  @override
  Future<SavedIdea?> findById(UuidV4 id) async => null;

  @override
  Future<void> save(SavedIdea idea) async => throw const RepositoryFailure(
    RepositoryFailureCode.temporarilyUnavailable,
  );

  @override
  Stream<List<SavedIdea>> watchAll() => const Stream.empty();
}
