import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/application_state.dart';
import 'package:together/app/demo_configuration.dart';
import 'package:together/domain/insights_goals.dart';
import 'package:together/domain/insights_models.dart';
import 'package:together/domain/repository_contracts.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/insights/personal_goal_providers.dart';
import 'package:together/storage/database_providers.dart';
import 'package:together/storage/repository_providers.dart';

void main() {
  final createdAt = UtcInstant.fromDateTime(DateTime.utc(2026, 12, 1));

  PersonalGoal goal({
    String title = 'Care goal',
    String id = '00000000-0000-4000-8000-000000000001',
    UtcInstant? createdAtValue,
  }) => PersonalGoal(
    id: _id(id),
    title: title,
    targetCount: 2,
    frequency: InsightsGoalFrequency.weekly,
    category: InsightsCategory.care,
    createdAt: createdAtValue ?? createdAt,
  );

  ApplicationSessions application([DemoSettings demo = const DemoSettings()]) =>
      ApplicationSessions.create(
        clock: () => DateTime.utc(2026, 12, 6),
        demoSettings: demo,
      );

  test('closed persistence gate keeps goals reactive in the session', () async {
    final app = application();
    final container = ProviderContainer(
      overrides: [
        databasePersistenceGateProvider.overrideWithValue(false),
        demoSettingsProvider.overrideWithValue(const DemoSettings()),
        personalGoalRepositoryProvider.overrideWith(
          (_) => throw StateError('closed gate must not access repository'),
        ),
      ],
    );
    addTearDown(container.dispose);

    final updates = <List<PersonalGoal>>[];
    final subscription = container.listen(
      personalGoalDefinitionsProvider(app),
      (_, next) => next.whenData(updates.add),
      fireImmediately: true,
    );
    addTearDown(subscription.close);
    await Future<void>.delayed(Duration.zero);

    final commands = container.read(personalGoalCommandsProvider(app));
    await commands.save(goal(), isNew: true);
    await Future<void>.delayed(Duration.zero);
    expect(updates.last.single.title, 'Care goal');

    final originalCreation = app.goals.goals.single.createdAt;
    await commands.save(goal(title: 'Updated care goal'), isNew: false);
    expect(app.goals.goals.single.title, 'Updated care goal');
    expect(app.goals.goals.single.createdAt, originalCreation);
    expect(app.goals.goals.single.id, goal().id);

    await commands.delete(goal().id);
    expect(app.goals.goals, isEmpty);
  });

  test('repository boundary preserves creation timestamp on edits', () async {
    final app = application();
    final repository = _MemoryGoalRepository([goal()]);
    final container = ProviderContainer(
      overrides: [
        databasePersistenceGateProvider.overrideWithValue(true),
        demoSettingsProvider.overrideWithValue(const DemoSettings()),
        personalGoalRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);

    final commands = container.read(personalGoalCommandsProvider(app));
    final loaded = Completer<List<PersonalGoal>>();
    final subscription = container.listen(
      personalGoalDefinitionsProvider(app),
      (_, next) {
        next.when(
          data: (values) {
            if (values.isNotEmpty && !loaded.isCompleted) {
              loaded.complete(values);
            }
          },
          error: (error, stackTrace) {},
          loading: () {},
        );
      },
      fireImmediately: true,
    );
    addTearDown(subscription.close);
    expect((await loaded.future).single.createdAt, createdAt);

    await commands.save(
      goal(
        title: 'Renamed',
        createdAtValue: UtcInstant.fromDateTime(DateTime.utc(2026, 12, 5)),
      ),
      isNew: false,
    );
    expect(repository.values.single.title, 'Renamed');
    expect(repository.values.single.createdAt, createdAt);
    expect(repository.values.single.id, goal().id);
  });

  test('duplicate creation and missing edit are typed failures', () async {
    final app = application();
    final container = ProviderContainer(
      overrides: [
        databasePersistenceGateProvider.overrideWithValue(false),
        demoSettingsProvider.overrideWithValue(const DemoSettings()),
      ],
    );
    addTearDown(container.dispose);
    final commands = container.read(personalGoalCommandsProvider(app));
    await commands.save(goal(), isNew: true);
    await expectLater(
      commands.save(goal(), isNew: true),
      throwsA(
        isA<RepositoryFailure>().having(
          (failure) => failure.code,
          'code',
          RepositoryFailureCode.conflict,
        ),
      ),
    );
    await expectLater(
      commands.save(
        goal(title: 'Missing', id: '00000000-0000-4000-8000-000000000002'),
        isNew: false,
      ),
      throwsA(
        isA<RepositoryFailure>().having(
          (failure) => failure.code,
          'code',
          RepositoryFailureCode.notFound,
        ),
      ),
    );
  });
}

class _MemoryGoalRepository implements PersonalGoalRepository {
  _MemoryGoalRepository(Iterable<PersonalGoal> initial)
    : values = List.of(initial);
  List<PersonalGoal> values;
  final _changes = StreamController<void>.broadcast(sync: true);

  @override
  Future<PersonalGoal?> findById(UuidV4 id) async =>
      values.where((value) => value.id == id).isEmpty
      ? null
      : values.firstWhere((value) => value.id == id);
  @override
  Stream<List<PersonalGoal>> watchAll() => watch(PersonalGoalQuery());
  @override
  Stream<List<PersonalGoal>> watch(PersonalGoalQuery query) =>
      Stream.multi((output) {
        void emit() => output.add(List.unmodifiable(values));
        emit();
        final subscription = _changes.stream.listen((_) => emit());
        output.onCancel = subscription.cancel;
      });
  @override
  Future<void> save(PersonalGoal goal) async {
    final index = values.indexWhere((value) => value.id == goal.id);
    if (index < 0) {
      values = [...values, goal];
    } else {
      final existing = values[index];
      values[index] = PersonalGoal(
        id: existing.id,
        title: goal.title,
        description: goal.description,
        category: goal.category,
        targetCount: goal.targetCount,
        frequency: goal.frequency,
        createdAt: existing.createdAt,
        status: goal.status,
        completionMetadata: goal.completionMetadata,
      );
    }
    _changes.add(null);
  }

  @override
  Future<void> delete(UuidV4 id) async {
    values = values.where((value) => value.id != id).toList();
    _changes.add(null);
  }

  @override
  Future<InsightsGoalProgress?> progressFor(
    UuidV4 id, {
    required DateTime now,
  }) async => null;
  @override
  Stream<InsightsGoalProgress?> watchProgress(
    UuidV4 id, {
    required DateTime now,
  }) => const Stream.empty();
}

UuidV4 _id(String value) => UuidV4.parse(value);
