import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/application_state.dart';
import 'package:together/app/demo_configuration.dart';
import 'package:together/domain/repository_contracts.dart';
import 'package:together/domain/saved_idea.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/ideas/saved_idea_providers.dart';
import 'package:together/storage/database_providers.dart';
import 'package:together/storage/repository_providers.dart';

void main() {
  final created = UtcInstant.fromDateTime(DateTime.utc(2026, 12, 1));
  final updated = UtcInstant.fromDateTime(DateTime.utc(2026, 12, 2));

  SavedIdea idea(String id, String title, {UtcInstant? modifiedAt}) =>
      SavedIdea(
        id: UuidV4.parse('00000000-0000-4000-8000-$id'),
        title: title,
        type: SavedIdeaType.gift,
        description: 'A considered idea',
        categoryCode: ActivityCategoryCode.careComfort,
        createdAt: created,
        modifiedAt: modifiedAt ?? created,
      );

  ApplicationSessions app([DemoSettings demo = const DemoSettings()]) =>
      ApplicationSessions.create(
        clock: () => DateTime.utc(2026, 12, 2),
        demoSettings: demo,
      );

  test(
    'closed gate keeps app-scoped ideas reactive and preserves order',
    () async {
      final sessions = app();
      expect(sessions.savedIdeas.ideas, isEmpty);
      expect(app().savedIdeas.ideas, isEmpty);
      final container = ProviderContainer(
        overrides: [
          databasePersistenceGateProvider.overrideWithValue(false),
          demoSettingsProvider.overrideWithValue(const DemoSettings()),
          savedIdeaRepositoryProvider.overrideWith(
            (_) => throw StateError('closed gate must not resolve repository'),
          ),
        ],
      );
      addTearDown(container.dispose);
      final updates = <List<SavedIdea>>[];
      final subscription = container.listen(
        savedIdeasProvider(sessions),
        (_, value) => value.whenData(updates.add),
        fireImmediately: true,
      );
      addTearDown(subscription.close);
      await Future<void>.delayed(Duration.zero);

      final commands = container.read(savedIdeaCommandsProvider(sessions));
      final first = idea('000000000001', 'Tea');
      final second = idea('000000000002', 'Walk');
      await commands.save(first, isNew: true);
      await commands.save(second, isNew: true);
      await Future<void>.delayed(Duration.zero);
      expect(updates.last.map((value) => value.title), ['Tea', 'Walk']);
      expect(await commands.read(first.id), first);

      await commands.save(
        idea('000000000001', 'Herbal tea', modifiedAt: updated),
        isNew: false,
      );
      await Future<void>.delayed(Duration.zero);
      expect(updates.last.map((value) => value.title), ['Herbal tea', 'Walk']);
      expect(updates.last.first.id, first.id);
      expect(updates.last.first.createdAt, created);
      expect(updates.last.first.type, first.type);
      expect(updates.last.first.description, first.description);
      expect(updates.last.first.categoryCode, first.categoryCode);

      await commands.delete(first.id);
      expect(await commands.read(first.id), isNull);
      expect(updates.last.map((value) => value.title), ['Walk']);
    },
  );

  test(
    'repository mode observes CRUD and preserves repository ordering',
    () async {
      final sessions = app();
      final repository = _MemorySavedIdeaRepository();
      final container = ProviderContainer(
        overrides: [
          databasePersistenceGateProvider.overrideWithValue(true),
          demoSettingsProvider.overrideWithValue(const DemoSettings()),
          savedIdeaRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);
      final commands = container.read(savedIdeaCommandsProvider(sessions));
      final updates = <List<SavedIdea>>[];
      final subscription = container.listen(
        savedIdeasProvider(sessions),
        (_, value) => value.whenData(updates.add),
        fireImmediately: true,
      );
      addTearDown(subscription.close);
      await Future<void>.delayed(Duration.zero);

      final first = idea('000000000003', 'Gift');
      final second = idea('000000000004', 'Message');
      await commands.save(first, isNew: true);
      await commands.save(second, isNew: true);
      await Future<void>.delayed(Duration.zero);
      expect(updates.last.map((value) => value.id), [first.id, second.id]);
      expect(await commands.read(first.id), first);

      await commands.save(
        idea('000000000003', 'Updated', modifiedAt: updated),
        isNew: false,
      );
      expect((await commands.read(first.id))!.createdAt, created);
      await commands.delete(first.id);
      expect(await commands.read(first.id), isNull);
      expect(repository.values.single.id, second.id);
    },
  );

  test('demo mode remains in memory when the gate is open', () async {
    final sessions = app(const DemoSettings(care: true));
    final container = ProviderContainer(
      overrides: [
        databasePersistenceGateProvider.overrideWithValue(true),
        demoSettingsProvider.overrideWithValue(const DemoSettings(care: true)),
        savedIdeaRepositoryProvider.overrideWith(
          (_) => throw StateError('demo data must stay in memory'),
        ),
      ],
    );
    addTearDown(container.dispose);
    final commands = container.read(savedIdeaCommandsProvider(sessions));
    final synthetic = idea('000000000005', 'Synthetic idea');
    await commands.save(synthetic, isNew: true);
    expect((await commands.read(synthetic.id))!.title, 'Synthetic idea');
    expect(sessions.savedIdeas.ideas, hasLength(1));
  });

  test('create, update and delete report conflicts and missing IDs', () async {
    final sessions = app();
    final container = ProviderContainer(
      overrides: [
        databasePersistenceGateProvider.overrideWithValue(false),
        demoSettingsProvider.overrideWithValue(const DemoSettings()),
      ],
    );
    addTearDown(container.dispose);
    final commands = container.read(savedIdeaCommandsProvider(sessions));
    final value = idea('000000000006', 'Book');
    await commands.save(value, isNew: true);
    await expectLater(
      commands.save(value, isNew: true),
      throwsA(
        isA<RepositoryFailure>().having(
          (e) => e.code,
          'code',
          RepositoryFailureCode.conflict,
        ),
      ),
    );
    await expectLater(
      commands.save(idea('000000000007', 'Missing'), isNew: false),
      throwsA(
        isA<RepositoryFailure>().having(
          (e) => e.code,
          'code',
          RepositoryFailureCode.notFound,
        ),
      ),
    );
    await commands.save(
      idea('000000000006', 'Book updated', modifiedAt: updated),
      isNew: false,
    );
    await expectLater(
      commands.save(value, isNew: false),
      throwsA(
        isA<RepositoryFailure>().having(
          (e) => e.code,
          'code',
          RepositoryFailureCode.conflict,
        ),
      ),
    );
    await commands.delete(value.id);
    await expectLater(
      commands.delete(value.id),
      throwsA(
        isA<RepositoryFailure>().having(
          (e) => e.code,
          'code',
          RepositoryFailureCode.notFound,
        ),
      ),
    );
  });
}

final class _MemorySavedIdeaRepository implements SavedIdeaRepository {
  final List<SavedIdea> values = [];
  final _changes = StreamController<void>.broadcast(sync: true);

  @override
  Future<SavedIdea?> findById(UuidV4 id) async =>
      values.where((value) => value.id == id).firstOrNull;

  @override
  Stream<List<SavedIdea>> watchAll() => Stream.multi((output) {
    void emit() => output.add(List.unmodifiable(values));
    emit();
    final subscription = _changes.stream.listen((_) => emit());
    output.onCancel = subscription.cancel;
  });

  @override
  Future<void> save(SavedIdea idea) async {
    final index = values.indexWhere((value) => value.id == idea.id);
    if (index < 0) {
      values.add(idea);
    } else {
      final existing = values[index];
      values[index] = SavedIdea(
        id: existing.id,
        title: idea.title,
        type: idea.type,
        description: idea.description,
        categoryCode: idea.categoryCode,
        createdAt: existing.createdAt,
        modifiedAt: idea.modifiedAt,
      );
    }
    _changes.add(null);
  }

  @override
  Future<void> delete(UuidV4 id) async {
    final before = values.length;
    values.removeWhere((value) => value.id == id);
    if (values.length == before) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
    _changes.add(null);
  }
}
