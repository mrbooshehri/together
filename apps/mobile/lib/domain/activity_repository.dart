import 'activity_definition.dart';
import 'value_types.dart';

/// Boundary for future local activity storage; no implementation exists yet.
abstract interface class ActivityRepository {
  Future<ActivityDefinition?> findById(UuidV4 id);
  Future<void> save(ActivityDefinition activity);
}
