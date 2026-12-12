import 'package:flutter_test/flutter_test.dart';
import 'package:together/domain/canonical_serializers.dart';
import 'package:together/domain/planning_models.dart';
import 'package:together/domain/serialization_contract.dart';
import 'package:together/domain/value_types.dart';

void main() {
  final planId = UuidV4.parse('00000000-0000-4000-8000-000000000201');
  final taskId = UuidV4.parse('00000000-0000-4000-8000-000000000202');
  final created = UtcInstant.fromMicrosecondsSinceEpoch(1_800_000_000_000);

  test('v3 task payload round-trips organization and nullable metadata', () {
    final task = PlanStep(
      id: taskId,
      planId: planId,
      title: 'Choose a place',
      notes: 'Keep it close by.',
      isRequired: false,
      sequence: 3,
      createdAt: created,
      updatedAt: UtcInstant.fromMicrosecondsSinceEpoch(
        created.microsecondsSinceEpoch + 5,
      ),
      priority: PlanStepPriority.high,
      deadline: LocalDate(2027, 2, 4),
    );

    final decoded = CanonicalDeserializer.planStep(task.toCanonicalJson());

    expect(decoded.id, task.id);
    expect(decoded.planId, task.planId);
    expect(decoded.notes, task.notes);
    expect(decoded.createdAt, task.createdAt);
    expect(decoded.updatedAt, task.updatedAt);
    expect(decoded.hasCompletionHistory, isFalse);
    expect(decoded.sequence, task.sequence);
    expect(decoded.priority, PlanStepPriority.high);
    expect(decoded.deadline, LocalDate(2027, 2, 4));
  });

  test('legacy v1 task retains unknown metadata as null', () {
    final legacy = <String, Object?>{
      'entityType': 'PlanStep',
      'schemaVersion': 1,
      'id': taskId.toJson(),
      'planId': planId.toJson(),
      'title': 'Choose a place',
      'isRequired': true,
      'sequence': 0,
      'status': 'pending',
      'requiredSkipApproved': false,
      'relativeOffsetMinutes': null,
      'scheduleRevisions': const <Object?>[],
      'recordedActionId': null,
    };

    final decoded = CanonicalDeserializer.planStep(legacy);

    expect(decoded.notes, isNull);
    expect(decoded.createdAt, isNull);
    expect(decoded.updatedAt, isNull);
    expect(decoded.hasCompletionHistory, isFalse);
  });

  test('legacy completed task keeps a protected completion marker', () {
    final legacy = <String, Object?>{
      'entityType': 'PlanStep',
      'schemaVersion': 1,
      'id': taskId.toJson(),
      'planId': planId.toJson(),
      'title': 'Choose a place',
      'isRequired': true,
      'sequence': 0,
      'status': 'completed',
      'requiredSkipApproved': false,
      'relativeOffsetMinutes': null,
      'scheduleRevisions': const <Object?>[],
      'recordedActionId': null,
    };

    final decoded = CanonicalDeserializer.planStep(legacy);

    expect(decoded.createdAt, isNull);
    expect(decoded.hasCompletionHistory, isTrue);
    expect(decoded.reopen(at: created).hasCompletionHistory, isTrue);
  });

  test(
    'legacy v2 defaults organization fields and rejects future versions',
    () {
      final task = PlanStep(
        id: taskId,
        planId: planId,
        title: 'Choose a place',
        isRequired: true,
      ).toCanonicalJson();
      final missingMetadata = Map<String, Object?>.of(task)
        ..remove('updatedAtMicros');
      expect(
        () => CanonicalDeserializer.planStep(missingMetadata),
        throwsFormatException,
      );

      final legacyV2 = Map<String, Object?>.of(task)
        ..['schemaVersion'] = 2
        ..remove('priority')
        ..remove('deadline');
      final decodedV2 = CanonicalDeserializer.planStep(legacyV2);
      expect(decodedV2.priority, PlanStepPriority.normal);
      expect(decodedV2.deadline, isNull);

      final future = Map<String, Object?>.of(task)..['schemaVersion'] = 4;
      expect(
        () => CanonicalDeserializer.planStep(future),
        throwsA(isA<UnsupportedEntityVersion>()),
      );
    },
  );
}
