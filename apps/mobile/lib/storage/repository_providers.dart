import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/repository_contracts.dart';
import 'activity_action_repositories.dart';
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
    _unconfiguredRepository<PartnerPreferenceRepository>();
final cycleDataRepositoryProvider =
    _unconfiguredRepository<CycleDataRepository>();
final careInventoryRepositoryProvider =
    _unconfiguredRepository<CareInventoryRepository>();
final savedIdeaRepositoryProvider =
    _unconfiguredRepository<SavedIdeaRepository>();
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
