import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/application_state.dart';
import '../../domain/insights_goals.dart';
import '../../domain/repository_contracts.dart';
import '../../domain/value_types.dart';
import '../../storage/database_providers.dart';
import '../../storage/repository_providers.dart';

/// Reads goal definitions from the session until persistence is explicitly
/// enabled. Progress remains derived from the effective action stream.
final personalGoalDefinitionsProvider =
    StreamProvider.family<List<PersonalGoal>, ApplicationSessions>((ref, app) {
      if (_usesSession(ref, app)) return app.goals.watch();
      return ref.watch(personalGoalRepositoryProvider).watchAll();
    });

final personalGoalUsesSessionProvider =
    Provider.family<bool, ApplicationSessions>(
      (ref, app) => _usesSession(ref, app),
    );

/// Commands for existing goal definitions. This does not add a goal editor or
/// persist session/demo data while the production gate is closed.
final personalGoalCommandsProvider =
    Provider.family<PersonalGoalCommands, ApplicationSessions>((ref, app) {
      final useSession = _usesSession(ref, app);
      return PersonalGoalCommands(
        session: app.goals,
        repository: useSession
            ? null
            : () => ref.read(personalGoalRepositoryProvider),
      );
    });

bool _usesSession(Ref ref, ApplicationSessions app) =>
    !ref.watch(databasePersistenceGateProvider) ||
    ref.watch(demoSettingsProvider).insights ||
    app.demoSettings.insights ||
    app.insightsDemo != null;

final class PersonalGoalCommands {
  const PersonalGoalCommands({required this.session, required this.repository});

  final PersonalGoalSession session;
  final PersonalGoalRepository Function()? repository;

  Future<void> save(PersonalGoal goal, {required bool isNew}) async {
    final repo = repository?.call();
    if (repo == null) {
      final existing = session.goals.where((value) => value.id == goal.id);
      if (isNew && existing.isNotEmpty) {
        throw const RepositoryFailure(RepositoryFailureCode.conflict);
      }
      if (!isNew && existing.isEmpty) {
        throw const RepositoryFailure(RepositoryFailureCode.notFound);
      }
      final values = session.goals;
      session.replaceGoals([
        for (final value in values)
          if (value.id != goal.id) value,
        _preserveCreation(goal, existing.isEmpty ? null : existing.first),
      ]);
      return;
    }

    final existing = await repo.findById(goal.id);
    if (isNew && existing != null) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    if (!isNew && existing == null) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
    await repo.save(_preserveCreation(goal, existing));
  }

  Future<void> delete(UuidV4 id) async {
    final repo = repository?.call();
    if (repo != null) {
      await repo.delete(id);
      return;
    }
    final values = session.goals;
    if (!values.any((goal) => goal.id == id)) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
    session.replaceGoals(values.where((goal) => goal.id != id));
  }

  PersonalGoal _preserveCreation(
    PersonalGoal incoming,
    PersonalGoal? current,
  ) => current == null
      ? incoming
      : PersonalGoal(
          id: current.id,
          title: incoming.title,
          description: incoming.description,
          category: incoming.category,
          targetCount: incoming.targetCount,
          frequency: incoming.frequency,
          createdAt: current.createdAt,
          status: incoming.status,
          completionMetadata: incoming.completionMetadata,
        );
}
