import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/repository_contracts.dart';
import 'repository_access.dart';

/// Override points for domain repositories. Stage 3.5.A deliberately binds no
/// production implementation; the default refuses access through the closed
/// database gate and remains unconfigured even if the gate is later enabled.
/// Test containers can inject in-memory implementations with `overrideWith`.
final activityRepositoryProvider =
    _unconfiguredRepository<ActivityRepository>();
final recordedActionRepositoryProvider =
    _unconfiguredRepository<RecordedActionRepository>();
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
