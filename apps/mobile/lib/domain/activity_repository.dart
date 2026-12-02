import 'activity_definition.dart';

/// Boundary for future local activity storage; no implementation exists yet.
abstract interface class ActivityRepository {
  Future<ActivityDefinition?> findById(String id);
  Future<void> save(ActivityDefinition activity);
}
