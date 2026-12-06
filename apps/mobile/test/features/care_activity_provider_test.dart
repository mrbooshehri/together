import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/application_state.dart';
import 'package:together/app/demo_configuration.dart';
import 'package:together/domain/activity_definition.dart';
import 'package:together/domain/repository_contracts.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/care/care_activity_library.dart';
import 'package:together/features/care/care_activity_providers.dart';
import 'package:together/storage/database_providers.dart';
import 'package:together/storage/repository_providers.dart';

import '../support/activity_definition_builder.dart';

void main() {
  final now = DateTime.utc(2026, 12, 1, 10);

  test(
    'closed gate keeps activity ownership in the session and reacts',
    () async {
      final session = CareActivitySession();
      final container = ProviderContainer(
        overrides: [
          databasePersistenceGateProvider.overrideWithValue(false),
          appClockProvider.overrideWithValue(() => now),
        ],
      );
      addTearDown(container.dispose);
      final emissions = <List<ActivityDefinition>>[];
      final subscription = container.listen(
        careActivityDefinitionsProvider(session),
        (previous, next) => next.whenData(emissions.add),
        fireImmediately: true,
      );
      addTearDown(subscription.close);
      await Future<void>.delayed(Duration.zero);

      final activity = testActivityDefinition(
        id: 'closed',
        name: 'Offer help',
        createdAt: DateTime.utc(2026, 11, 1),
        lastModifiedAt: DateTime.utc(2026, 11, 1),
      );
      await container
          .read(careActivityCommandsProvider(session))
          .save(activity, isNew: true);
      await Future<void>.delayed(Duration.zero);

      expect(session.activities.single.id, activity.id);
      expect(session.activities.single.name, activity.name);
      expect(emissions.last.single.id, activity.id);
      expect(
        () => container.read(activityRepositoryProvider),
        throwsA(
          predicate(
            (error) => error.toString().contains('persistenceDisabled'),
            'closed-gate provider failure',
          ),
        ),
      );
    },
  );

  test(
    'open test provider routes stream and CRUD through ActivityRepository',
    () async {
      final session = CareActivitySession();
      final repository = _MemoryActivityRepository();
      addTearDown(repository.dispose);
      final container = ProviderContainer(
        overrides: [
          databasePersistenceGateProvider.overrideWithValue(true),
          demoSettingsProvider.overrideWithValue(const DemoSettings()),
          appClockProvider.overrideWithValue(() => now),
          activityRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);
      final emissions = <List<ActivityDefinition>>[];
      final subscription = container.listen(
        careActivityDefinitionsProvider(session),
        (previous, next) => next.whenData(emissions.add),
        fireImmediately: true,
      );
      addTearDown(subscription.close);
      await Future<void>.delayed(Duration.zero);

      final activity = testActivityDefinition(
        id: 'repo',
        name: 'Ask what helps',
        createdAt: DateTime.utc(2026, 11, 1),
        lastModifiedAt: DateTime.utc(2026, 11, 1),
      );
      final commands = container.read(careActivityCommandsProvider(session));
      await commands.save(activity, isNew: true);
      await Future<void>.delayed(Duration.zero);
      expect(repository.items[activity.id], activity);
      expect(emissions.last.single, activity);
      await expectLater(
        commands.save(
          testActivityDefinition(
            id: 'repo',
            name: 'Must not overwrite on duplicate creation',
            createdAt: DateTime.utc(2026, 11, 1),
            lastModifiedAt: DateTime.utc(2026, 11, 1),
          ),
          isNew: true,
        ),
        throwsA(
          isA<RepositoryFailure>().having(
            (failure) => failure.code,
            'code',
            RepositoryFailureCode.conflict,
          ),
        ),
      );
      expect((await repository.findById(activity.id))?.name, activity.name);

      final updated = activity.copyWith(
        name: 'Ask what would help',
        modifiedAt: UtcInstant.fromDateTime(now.add(const Duration(hours: 1))),
      );
      await commands.save(updated, isNew: false);
      await Future<void>.delayed(Duration.zero);
      expect(
        (await repository.findById(activity.id))?.name,
        'Ask what would help',
      );

      await commands.delete(activity.id);
      await Future<void>.delayed(Duration.zero);
      expect(await repository.findById(activity.id), isNull);
      expect(session.activities, isEmpty);
    },
  );

  test('Care demo definitions never enter the persistent repository', () async {
    final fixture = testActivityDefinition(
      id: 'demo',
      name: 'Example activity',
      createdAt: DateTime.utc(2026, 11, 1),
      lastModifiedAt: DateTime.utc(2026, 11, 1),
    );
    final session = CareActivitySession(activities: [fixture]);
    final repository = _MemoryActivityRepository();
    addTearDown(repository.dispose);
    final container = ProviderContainer(
      overrides: [
        databasePersistenceGateProvider.overrideWithValue(true),
        demoSettingsProvider.overrideWithValue(const DemoSettings(care: true)),
        appClockProvider.overrideWithValue(() => now),
        activityRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);

    final emissions = <List<ActivityDefinition>>[];
    final subscription = container.listen(
      careActivityDefinitionsProvider(session),
      (previous, next) => next.whenData(emissions.add),
      fireImmediately: true,
    );
    addTearDown(subscription.close);
    await Future<void>.delayed(Duration.zero);
    expect(emissions.last, [fixture]);
    await container
        .read(careActivityCommandsProvider(session))
        .setPlanningAvailable(fixture.id, false);
    expect(session.activities.single.planningAvailable, isFalse);
    expect(repository.items, isEmpty);
  });
}

final class _MemoryActivityRepository implements ActivityRepository {
  final Map<UuidV4, ActivityDefinition> items = {};
  final StreamController<void> _changes = StreamController<void>.broadcast(
    sync: true,
  );

  @override
  Future<ActivityDefinition?> findById(UuidV4 id) async => items[id];

  @override
  Stream<List<ActivityDefinition>> watchDefinitions(
    ActivityDefinitionQuery query,
  ) async* {
    List<ActivityDefinition> select() => items.values
        .where((activity) {
          if (query.categoryCode != null &&
              activity.categoryCode != query.categoryCode) {
            return false;
          }
          if (query.contexts.isNotEmpty &&
              !activity.contextCodes.intersection(query.contexts).isNotEmpty) {
            return false;
          }
          if (query.planningAvailable != null &&
              activity.planningAvailable != query.planningAvailable) {
            return false;
          }
          return true;
        })
        .toList(growable: false);

    yield select();
    await for (final _ in _changes.stream) {
      yield select();
    }
  }

  @override
  Future<void> save(ActivityDefinition activity) async {
    items[activity.id] = activity;
    _changes.add(null);
  }

  @override
  Future<void> deleteById(UuidV4 id) async {
    items.remove(id);
    _changes.add(null);
  }

  Future<void> dispose() => _changes.close();
}
