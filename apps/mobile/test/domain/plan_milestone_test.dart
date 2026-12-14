import 'package:flutter_test/flutter_test.dart';
import 'package:together/domain/canonical_serializers.dart';
import 'package:together/domain/planning_models.dart';
import 'package:together/domain/serialization_contract.dart';
import 'package:together/domain/value_types.dart';

void main() {
  final milestoneId = UuidV4.parse('00000000-0000-4000-8000-000000000101');
  final planId = UuidV4.parse('00000000-0000-4000-8000-000000000102');
  final eventId = UuidV4.parse('00000000-0000-4000-8000-000000000103');
  final at = UtcInstant.fromMicrosecondsSinceEpoch(1_800_000_000_000);

  test('milestone canonical serialization preserves nullable fields', () {
    final value = PlanMilestone(
      id: milestoneId,
      planId: planId,
      name: 'Choose a date',
      targetDate: null,
      notes: null,
      status: PlanMilestoneStatus.upcoming,
      createdAt: at,
      updatedAt: at,
    );

    final decoded = CanonicalDeserializer.planMilestone(
      value.toCanonicalJson(),
    );
    expect(decoded.id, milestoneId);
    expect(decoded.targetDate, isNull);
    expect(decoded.notes, isNull);
    expect(decoded.status, PlanMilestoneStatus.upcoming);
  });

  test('unknown milestone codes and versions are rejected', () {
    final value = PlanMilestone(
      id: milestoneId,
      planId: planId,
      name: 'Choose a date',
      targetDate: LocalDate(2027, 1, 5),
      notes: 'Together',
      status: PlanMilestoneStatus.upcoming,
      createdAt: at,
      updatedAt: at,
    );
    final unknownStatus = Map<String, Object?>.of(value.toCanonicalJson())
      ..['status'] = 'done';
    expect(
      () => CanonicalDeserializer.planMilestone(unknownStatus),
      throwsFormatException,
    );
    final futureVersion = Map<String, Object?>.of(value.toCanonicalJson())
      ..['schemaVersion'] = 99;
    expect(
      () => CanonicalDeserializer.planMilestone(futureVersion),
      throwsA(isA<UnsupportedEntityVersion>()),
    );
  });

  test('lifecycle events serialize with stable sequence and timestamp', () {
    final event = PlanMilestoneEvent(
      id: eventId,
      milestoneId: milestoneId,
      sequence: 2,
      type: PlanMilestoneEventType.reopened,
      occurredAt: at,
    );
    final decoded = CanonicalDeserializer.planMilestoneEvent(
      event.toCanonicalJson(),
    );
    expect(decoded.id, eventId);
    expect(decoded.sequence, 2);
    expect(decoded.type, PlanMilestoneEventType.reopened);
    expect(decoded.occurredAt, at);
  });

  test('milestone-task association serialization preserves all endpoints', () {
    final value = PlanMilestoneTaskAssociation(
      planId: planId,
      milestoneId: milestoneId,
      stepId: UuidV4.parse('00000000-0000-4000-8000-000000000104'),
    );
    final decoded = CanonicalDeserializer.planMilestoneTaskAssociation(
      value.toCanonicalJson(),
    );
    expect(decoded, value);
    final future = Map<String, Object?>.of(value.toCanonicalJson())
      ..['schemaVersion'] = 99;
    expect(
      () => CanonicalDeserializer.planMilestoneTaskAssociation(future),
      throwsA(isA<UnsupportedEntityVersion>()),
    );
  });
}
