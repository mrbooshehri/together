import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/repository_contracts.dart';
import 'activity_action_repositories.dart';
import 'care_idea_repositories.dart';
import 'database_providers.dart';
import 'repository_access.dart';
import 'scheduling_planning_repositories.dart';
import 'together_foundation_database.dart';

/// Persistent repositories are bound only after the gate and lifecycle are
/// ready. Test containers can override providers with in-memory adapters.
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
final reminderRepositoryProvider = Provider<ReminderRepository>((ref) {
  final (database, guard) = _readyDatabase(ref);
  return DriftReminderRepository(
    database,
    guard,
    DriftRecordedActionRepository(database, guard),
  );
});
final planningRepositoryProvider = Provider<PlanningRepository>((ref) {
  final (database, guard) = _readyDatabase(ref);
  return DriftPlanningRepository(
    database,
    guard,
    DriftRecordedActionRepository(database, guard),
  );
});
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
final availabilityRepositoryProvider = Provider<AvailabilityRepository>((ref) {
  final (database, guard) = _readyDatabase(ref);
  return DriftAvailabilityRepository(database, guard);
});
final calendarSourceRepositoryProvider = Provider<CalendarSourceRepository>((
  ref,
) {
  final (database, guard) = _readyDatabase(ref);
  return DriftCalendarSourceRepository(database, guard);
});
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
