import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/application_state.dart';
import '../../domain/activity_definition.dart';
import '../../domain/repository_contracts.dart';
import '../../domain/value_types.dart';
import '../../storage/database_providers.dart';
import '../../storage/repository_providers.dart';
import 'care_activity_library.dart';

/// Feature read boundary for the shared activity library.
///
/// The session remains authoritative while persistence is closed and during
/// Care demo previews. No session or fixture values are copied to storage.
final careActivityDefinitionsProvider =
    StreamProvider.family<List<ActivityDefinition>, CareActivitySession>((
      ref,
      session,
    ) {
      final persistent = ref.watch(databasePersistenceGateProvider);
      final demo = ref.watch(demoSettingsProvider).care;
      if (!persistent || demo) return session.watchActivities();
      return ref
          .watch(activityRepositoryProvider)
          .watchDefinitions(ActivityDefinitionQuery());
    });

/// Feature command boundary. It uses the current session until the existing
/// persistence gate is explicitly opened; repository access remains guarded
/// by the application storage providers.
final careActivityCommandsProvider =
    Provider.family<CareActivityCommands, CareActivitySession>((ref, session) {
      final persistent = ref.watch(databasePersistenceGateProvider);
      final demo = ref.watch(demoSettingsProvider).care;
      return CareActivityCommands(
        session: session,
        repository: persistent && !demo
            ? () => ref.read(activityRepositoryProvider)
            : null,
        clock: ref.watch(appClockProvider),
      );
    });

final class CareActivityCommands {
  const CareActivityCommands({
    required this.session,
    required this.repository,
    required this.clock,
  });

  final CareActivitySession session;
  final ActivityRepository Function()? repository;
  final DateTime Function() clock;

  Future<void> save(ActivityDefinition activity, {required bool isNew}) async {
    if (isNew && activity.generalCategory == null) {
      throw const RepositoryFailure(RepositoryFailureCode.constraintViolation);
    }
    final persistentRepository = repository?.call();
    if (persistentRepository == null) {
      final message = isNew
          ? session.create(activity, now: clock())
          : session.update(activity, now: clock());
      if (message != null) {
        throw RepositoryFailure(
          isNew
              ? RepositoryFailureCode.conflict
              : RepositoryFailureCode.notFound,
        );
      }
      return;
    }

    final existing = await persistentRepository.findById(activity.id);
    if (isNew && existing != null) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    if (!isNew && existing == null) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
    await persistentRepository.save(activity);
  }

  Future<void> delete(UuidV4 id) async {
    final persistentRepository = repository?.call();
    if (persistentRepository != null) {
      await persistentRepository.deleteById(id);
      return;
    }
    if (!session.remove(id.toString())) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
  }

  Future<void> setPlanningAvailable(UuidV4 id, bool available) async {
    final persistentRepository = repository?.call();
    if (persistentRepository == null) {
      if (!session.setPlanningAvailable(
        id.toString(),
        available,
        now: clock(),
      )) {
        throw const RepositoryFailure(RepositoryFailureCode.notFound);
      }
      return;
    }

    final existing = await persistentRepository.findById(id);
    if (existing == null) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
    await persistentRepository.save(
      existing.copyWith(
        planningAvailable: available,
        modifiedAt: UtcInstant.fromDateTime(clock()),
      ),
    );
  }
}
