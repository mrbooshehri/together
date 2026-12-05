import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/repository_contracts.dart';
import 'activity_action_repositories.dart';
import 'care_idea_repositories.dart';
import 'database_providers.dart';
import 'repository_access.dart';
import 'together_foundation_database.dart';

/// Stage 3.5.B binds only Activities and Recorded Actions, and both require the
/// existing gate and ready lifecycle. Other domain providers remain
/// unconfigured. Test containers can override any provider with in-memory
/// implementations using `overrideWith`.
final activityRepositoryProvider = Provider<ActivityRepository>((ref) {
  ref.watch(databasePersistenceGateProvider);
  final lifecycle = ref.watch(databaseLifecycleProvider);
  final guard = ref.read(repositoryAccessGuardProvider);
  guard.ensureReady();
  final database = lifecycle.database;
  if (database is! TogetherFoundationDatabase) {
    throw const RepositoryFailure(RepositoryFailureCode.storageNotReady);
  }
  return DriftActivityRepository(database, guard);
});
final recordedActionRepositoryProvider = Provider<RecordedActionRepository>((
  ref,
) {
  ref.watch(databasePersistenceGateProvider);
  final lifecycle = ref.watch(databaseLifecycleProvider);
  final guard = ref.read(repositoryAccessGuardProvider);
  guard.ensureReady();
  final database = lifecycle.database;
  if (database is! TogetherFoundationDatabase) {
    throw const RepositoryFailure(RepositoryFailureCode.storageNotReady);
  }
  return DriftRecordedActionRepository(database, guard);
});
final reminderRepositoryProvider =
    _unconfiguredRepository<ReminderRepository>();
final planningRepositoryProvider =
    _unconfiguredRepository<PlanningRepository>();
final partnerPreferenceRepositoryProvider =
    Provider<PartnerPreferenceRepository>((ref) {
      final (database, guard) = _readyDatabase(ref);
      return DriftPartnerPreferenceRepository(database, guard);
    });
final cycleDataRepositoryProvider = Provider<CycleDataRepository>((ref) {
  final (database, guard) = _readyDatabase(ref);
  return DriftCycleDataRepository(database, guard);
});
final careInventoryRepositoryProvider = Provider<CareInventoryRepository>((
  ref,
) {
  final (database, guard) = _readyDatabase(ref);
  return DriftCareInventoryRepository(database, guard);
});
final savedIdeaRepositoryProvider = Provider<SavedIdeaRepository>((ref) {
  final (database, guard) = _readyDatabase(ref);
  return DriftSavedIdeaRepository(database, guard);
});
final availabilityRepositoryProvider =
    _unconfiguredRepository<AvailabilityRepository>();
final calendarSourceRepositoryProvider =
    _unconfiguredRepository<CalendarSourceRepository>();
final personalGoalRepositoryProvider =
    _unconfiguredRepository<PersonalGoalRepository>();

Provider<T> _unconfiguredRepository<T extends Object>() => Provider<T>((ref) {
  ref.read(repositoryAccessGuardProvider).ensureReady();
  throw const RepositoryFailure(RepositoryFailureCode.unsupportedOperation);
});

(TogetherFoundationDatabase, RepositoryAccessGuard) _readyDatabase(Ref ref) {
  ref.watch(databasePersistenceGateProvider);
  final lifecycle = ref.watch(databaseLifecycleProvider);
  final guard = ref.read(repositoryAccessGuardProvider);
  guard.ensureReady();
  final database = lifecycle.database;
  if (database is! TogetherFoundationDatabase) {
    throw const RepositoryFailure(RepositoryFailureCode.storageNotReady);
  }
  return (database, guard);
}
