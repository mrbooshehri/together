import 'package:flutter_test/flutter_test.dart';
import 'package:together/domain/activity_snapshot.dart';
import 'package:together/domain/recorded_actions.dart';
import 'package:together/domain/value_types.dart';

void main() {
  final generator = _SequenceIds();
  final occurredAt = UtcInstant.fromMicrosecondsSinceEpoch(1_800_000_000_123);
  final snapshot = ActivitySnapshot(
    activityName: 'Make tea',
    categoryCode: ActivityCategoryCode.careComfort,
    contextCodes: [ActivityContextCode.anyTime],
    estimatedDurationMinutes: null,
    requiresPreparation: false,
  );

  RecordedAction action({
    required UuidV4 id,
    UuidV4? correctionOfId,
    String? actionNotes,
  }) => RecordedAction(
    id: id,
    occurredAt: occurredAt,
    originalLocalDate: LocalDate(2026, 12, 3),
    timeZoneId: TimeZoneId.parse('Asia/Tehran'),
    snapshot: snapshot,
    categoryCode: ActivityCategoryCode.careComfort,
    origin: RecordedActionOrigin.selfInitiated,
    actionNotes: actionNotes,
    correctionOfId: correctionOfId,
  );

  test(
    'correction appends without mutating snapshot and only leaf is effective',
    () {
      final root = action(id: generator.next());
      final editedSnapshot = ActivitySnapshot(
        activityName: 'Bring tea',
        categoryCode: ActivityCategoryCode.careComfort,
        contextCodes: [ActivityContextCode.anyTime],
        estimatedDurationMinutes: null,
        requiresPreparation: false,
      );
      final corrected = root.corrected(
        id: generator.next(),
        occurredAt: occurredAt,
        originalLocalDate: root.originalLocalDate,
        timeZoneId: root.timeZoneId,
        snapshot: editedSnapshot,
        categoryCode: root.categoryCode,
        origin: root.origin,
      );
      final history = RecordedActionHistory([root]).appendCorrection(corrected);

      expect(root.snapshot.activityName, 'Make tea');
      expect(history.effectiveActions, [corrected]);
      expect(history.correctedVersions, contains(root));
    },
  );

  test('rejects branching and cyclic correction chains', () {
    final rootId = generator.next();
    final root = action(id: rootId);
    final first = action(id: generator.next(), correctionOfId: rootId);
    final branch = action(id: generator.next(), correctionOfId: rootId);
    expect(
      () => RecordedActionHistory([root, first, branch]),
      throwsArgumentError,
    );
    final otherId = generator.next();
    final cycleA = action(id: rootId, correctionOfId: otherId);
    final cycleB = action(id: otherId, correctionOfId: rootId);
    expect(() => RecordedActionHistory([cycleA, cycleB]), throwsArgumentError);
    expect(
      () => RecordedActionHistory([
        root,
        action(id: generator.next(), correctionOfId: rootId),
      ]).appendCorrection(root),
      throwsArgumentError,
    );
  });

  test('deleting any version removes the whole correction chain', () {
    final root = action(id: generator.next());
    final correction = root.corrected(
      id: generator.next(),
      occurredAt: occurredAt,
      originalLocalDate: root.originalLocalDate,
      timeZoneId: root.timeZoneId,
      snapshot: root.snapshot,
      categoryCode: root.categoryCode,
      origin: root.origin,
    );
    final history = RecordedActionHistory([root]).appendCorrection(correction);
    expect(history.deleteChainFor(root.id).actions, isEmpty);
    expect(history.deleteChainFor(correction.id).actions, isEmpty);
  });

  test(
    'action notes are normalized and serialized independently of snapshots',
    () {
      final entry = action(
        id: generator.next(),
        actionNotes: '  asked first  ',
      );
      final roundTrip = RecordedAction.fromJson(entry.toJson());
      expect(roundTrip.actionNotes, 'asked first');
      expect(roundTrip.snapshot.toJson(), snapshot.toJson());
      expect(entry.toJson(), isNot(contains('preparationNotes')));
    },
  );

  test('recorded action category cannot diverge from historical snapshot', () {
    expect(
      () => RecordedAction(
        id: generator.next(),
        occurredAt: occurredAt,
        originalLocalDate: LocalDate(2026, 12, 3),
        timeZoneId: TimeZoneId.parse('Asia/Tehran'),
        snapshot: snapshot,
        categoryCode: ActivityCategoryCode.carePreparation,
        origin: RecordedActionOrigin.selfInitiated,
      ),
      throwsArgumentError,
    );
  });
}

final class _SequenceIds implements UuidV4Generator {
  var _value = 1;

  @override
  UuidV4 next() {
    final value = _value++;
    final tail = value.toString().padLeft(12, '0');
    return UuidV4.parse('00000000-0000-4000-8000-$tail');
  }
}
