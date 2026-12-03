import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:together/domain/activity_definition.dart';
import 'package:together/domain/activity_snapshot.dart';
import 'package:together/domain/value_types.dart';

void main() {
  group('UuidV4', () {
    test('accepts and normalizes a valid version 4 identifier', () {
      final id = UuidV4.parse('A4C1D55E-89F6-4D0A-9B9A-8118A06F7C01');

      expect(id.toString(), 'a4c1d55e-89f6-4d0a-9b9a-8118a06f7c01');
      expect(UuidV4.fromJson(id.toJson()), id);
      expect(id, UuidV4.parse(id.toString()));
      expect(id.hashCode, UuidV4.parse(id.toString()).hashCode);
    });

    test('rejects malformed, non-v4, and non-RFC-variant identifiers', () {
      for (final value in [
        'not-a-uuid',
        'a4c1d55e-89f6-1d0a-9b9a-8118a06f7c01',
        'a4c1d55e-89f6-4d0a-7b9a-8118a06f7c01',
      ]) {
        expect(() => UuidV4.parse(value), throwsFormatException);
      }
    });

    test('injectable generator creates valid v4 identifiers', () {
      final generator = SecureUuidV4Generator(random: _FixedRandom());

      expect(
        generator.next().toString(),
        '01010101-0101-4101-8101-010101010101',
      );
    });
  });

  group('UtcInstant', () {
    test('round trips UTC microseconds without precision loss', () {
      final local = DateTime(2026, 12, 3, 10, 11, 12, 13, 456);
      final instant = UtcInstant.fromDateTime(local);
      final decoded = UtcInstant.fromJson(instant.toJson());

      expect(instant.toDateTime().isUtc, isTrue);
      expect(
        decoded.microsecondsSinceEpoch,
        local.toUtc().microsecondsSinceEpoch,
      );
      expect(decoded, instant);
    });

    test('rejects non-integer serialized values', () {
      expect(() => UtcInstant.fromJson('123'), throwsFormatException);
      expect(
        () => UtcInstant.fromMicrosecondsSinceEpoch(0x7fffffffffffffff),
        throwsArgumentError,
      );
    });
  });

  group('LocalDate', () {
    test('validates leap days, serializes and orders dates', () {
      final leapDay = LocalDate(2024, 2, 29);
      final nextDay = LocalDate.parse('2024-03-01');

      expect(LocalDate.fromJson(leapDay.toJson()), leapDay);
      expect(leapDay.toString(), '2024-02-29');
      expect(leapDay.compareTo(nextDay), lessThan(0));
      expect(LocalDate(2024, 2, 29).hashCode, leapDay.hashCode);
    });

    test('rejects invalid and non-leap calendar dates', () {
      expect(() => LocalDate(2023, 2, 29), throwsArgumentError);
      expect(() => LocalDate.parse('2024-02-30'), throwsFormatException);
      expect(() => LocalDate.parse('2024-2-03'), throwsFormatException);
    });
  });

  group('LocalTime', () {
    test('serializes valid boundary values', () {
      expect(LocalTime.parse('00:00'), LocalTime(0, 0));
      expect(LocalTime.parse('23:59').toJson(), '23:59');
      expect(LocalTime.fromJson('23:59'), LocalTime(23, 59));
      expect(LocalTime(23, 59).hashCode, LocalTime(23, 59).hashCode);
    });

    test('rejects values outside the local clock range', () {
      expect(() => LocalTime(24, 0), throwsArgumentError);
      expect(() => LocalTime(0, 60), throwsArgumentError);
      expect(() => LocalTime.parse('9:30'), throwsFormatException);
    });
  });

  group('stable codes and time-zone identifiers', () {
    test('serializes namespaced category and context codes as strings', () {
      final category = ActivityCategoryCode('care.comfort');
      final context = ActivityContextCode('care.everyday');

      expect(ActivityCategoryCode.fromJson(category.toJson()), category);
      expect(ActivityContextCode.fromJson(context.toJson()), context);
      expect(category, ActivityCategoryCode('care.comfort'));
      expect(category.hashCode, ActivityCategoryCode('care.comfort').hashCode);
      expect(() => ActivityCategoryCode('comfort'), throwsArgumentError);
      expect(() => ActivityContextCode('care.'), throwsArgumentError);
    });

    test('validates time-zone identifier structure without claiming database validation', () {
      final zone = TimeZoneId.parse('Asia/Tehran');

      expect(zone.toJson(), 'Asia/Tehran');
      expect(TimeZoneId.fromJson('Asia/Tehran'), zone);
      expect(zone.isStructurallyValid, isTrue);
      expect(zone.isIanaDatabaseValidated, isFalse);
      expect(TimeZoneId.parse('UTC').isIanaDatabaseValidated, isFalse);
      expect(() => TimeZoneId.parse('../etc/localtime'), throwsArgumentError);
      expect(() => TimeZoneId.parse(''), throwsArgumentError);
    });
  });

  group('ActivityDefinition', () {
    final id = UuidV4.parse('11111111-1111-4111-8111-111111111111');
    final created = UtcInstant.fromMicrosecondsSinceEpoch(100);
    final modified = UtcInstant.fromMicrosecondsSinceEpoch(200);

    test('validates required fields and positive duration', () {
      expect(
        () => ActivityDefinition(
          id: id,
          name: '  ',
          categoryCode: ActivityCategoryCode.careComfort,
          contextCodes: [ActivityContextCode.anyTime],
          createdAt: created,
          modifiedAt: modified,
        ),
        throwsArgumentError,
      );
      expect(
        () => ActivityDefinition(
          id: id,
          name: 'Make tea',
          categoryCode: ActivityCategoryCode.careComfort,
          contextCodes: [ActivityContextCode.anyTime],
          estimatedDurationMinutes: 0,
          createdAt: created,
          modifiedAt: modified,
        ),
        throwsArgumentError,
      );
    });

    test('normalizes optional text and enforces context rules', () {
      final activity = ActivityDefinition(
        id: id,
        name: '  Make tea  ',
        categoryCode: ActivityCategoryCode.careComfort,
        contextCodes: [ActivityContextCode.everydayCare],
        description: '  ',
        personalNotes: ' keep private ',
        requiresPreparation: false,
        preparationNotes: 'discard from active requirements',
        createdAt: created,
        modifiedAt: modified,
      );

      expect(activity.name, 'Make tea');
      expect(activity.description, isNull);
      expect(activity.personalNotes, 'keep private');
      expect(activity.preparationNotes, isNull);
      expect(activity.contextCodes, {ActivityContextCode.everydayCare});
      expect(
        () => ActivityDefinition(
          id: id,
          name: 'Duplicate contexts',
          categoryCode: ActivityCategoryCode.careComfort,
          contextCodes: [
            ActivityContextCode.everydayCare,
            ActivityContextCode.everydayCare,
          ],
          createdAt: created,
          modifiedAt: modified,
        ),
        throwsArgumentError,
      );
      final multiContext = ActivityDefinition(
        id: id,
        name: 'Flexible care',
        categoryCode: ActivityCategoryCode.careComfort,
        contextCodes: [
          ActivityContextCode.everydayCare,
          ActivityContextCode.periodPreparation,
        ],
        createdAt: created,
        modifiedAt: modified,
      );
      expect(multiContext.contextCodes, hasLength(2));
      expect(
        () => ActivityDefinition(
          id: id,
          name: 'Conflicting contexts',
          categoryCode: ActivityCategoryCode.careComfort,
          contextCodes: [
            ActivityContextCode.anyTime,
            ActivityContextCode.everydayCare,
          ],
          createdAt: created,
          modifiedAt: modified,
        ),
        throwsArgumentError,
      );
      expect(
        () => ActivityDefinition(
          id: id,
          name: 'Missing context',
          categoryCode: ActivityCategoryCode.careComfort,
          contextCodes: [],
          createdAt: created,
          modifiedAt: modified,
        ),
        throwsArgumentError,
      );
    });

    test('preserves creation time while updating modification time', () {
      final activity = ActivityDefinition(
        id: id,
        name: 'Make tea',
        categoryCode: ActivityCategoryCode.careComfort,
        contextCodes: [ActivityContextCode.anyTime],
        createdAt: created,
        modifiedAt: modified,
      );
      final edited = activity.copyWith(
        name: 'Make her tea',
        modifiedAt: UtcInstant.fromMicrosecondsSinceEpoch(300),
      );

      expect(edited.id, id);
      expect(edited.createdAt, created);
      expect(edited.modifiedAt.microsecondsSinceEpoch, 300);
      expect(
        () => ActivityDefinition(
          id: id,
          name: 'Bad timestamps',
          categoryCode: ActivityCategoryCode.careComfort,
          createdAt: modified,
          modifiedAt: created,
        ),
        throwsArgumentError,
      );
    });

    test('defaults omitted contexts to the stable any-time code', () {
      final activity = ActivityDefinition(
        id: id,
        name: 'Make tea',
        categoryCode: ActivityCategoryCode.careComfort,
        createdAt: created,
        modifiedAt: modified,
      );

      expect(activity.contextCodes, {ActivityContextCode.anyTime});
    });

    test('injects identifier generation and clock for creation', () {
      final generated = UuidV4.parse('22222222-2222-4222-8222-222222222222');
      final activity = ActivityDefinition.create(
        name: 'Make tea',
        categoryCode: ActivityCategoryCode.careComfort,
        contextCodes: [ActivityContextCode.anyTime],
        idGenerator: _FixedIdGenerator(generated),
        clock: () => DateTime.utc(2025, 1, 2, 3, 4, 5, 6, 789),
      );

      expect(activity.id, generated);
      expect(activity.createdAt, activity.modifiedAt);
      expect(
        activity.createdAt.toDateTime(),
        DateTime.utc(2025, 1, 2, 3, 4, 5, 6, 789),
      );
    });

    test('round trips explicit JSON fields without enum ordinals', () {
      final activity = ActivityDefinition(
        id: id,
        name: 'Make tea',
        categoryCode: ActivityCategoryCode.careComfort,
        contextCodes: [
          ActivityContextCode.everydayCare,
          ActivityContextCode.periodPreparation,
        ],
        estimatedDurationMinutes: 12,
        requiresPreparation: true,
        preparationNotes: 'Prepare the mug',
        createdAt: created,
        modifiedAt: modified,
      );

      final json = activity.toJson();
      final decoded = ActivityDefinition.fromJson(json);

      expect(json['categoryCode'], 'care.comfort');
      expect(json['contextCodes'], [
        'care.everyday',
        'care.period_preparation',
      ]);
      expect(decoded, activity);
    });
  });

  group('ActivitySnapshot', () {
    test('is independent of edits and excludes private notes', () {
      final source = ActivityDefinition(
        id: UuidV4.parse('33333333-3333-4333-8333-333333333333'),
        name: 'Make tea',
        categoryCode: ActivityCategoryCode.careComfort,
        contextCodes: [ActivityContextCode.everydayCare],
        estimatedDurationMinutes: 8,
        personalNotes: 'private preference',
        requiresPreparation: true,
        preparationNotes: 'private preparation note',
        createdAt: UtcInstant.fromMicrosecondsSinceEpoch(1),
        modifiedAt: UtcInstant.fromMicrosecondsSinceEpoch(1),
      );
      final snapshot = ActivitySnapshot.fromDefinition(source);
      final edited = source.copyWith(
        name: 'Make coffee',
        categoryCode: ActivityCategoryCode.relationshipQualityTime,
        modifiedAt: UtcInstant.fromMicrosecondsSinceEpoch(2),
      );

      expect(snapshot.activityName, 'Make tea');
      expect(snapshot.categoryCode, ActivityCategoryCode.careComfort);
      expect(snapshot, ActivitySnapshot.fromJson(snapshot.toJson()));
      expect(snapshot.toJson().containsKey('personalNotes'), isFalse);
      expect(snapshot.toJson().containsKey('preparationNotes'), isFalse);
      expect(snapshot, isNot(ActivitySnapshot.fromDefinition(edited)));
    });

    test('preserves unsupported snapshot payload in an explicit exception', () {
      final payload = <String, Object?>{
        'formatVersion': 12,
        'futureField': {'kept': true},
      };

      try {
        ActivitySnapshot.fromJson(payload);
        fail('Expected an unsupported-version error.');
      } on UnsupportedActivitySnapshotVersion catch (error) {
        expect(error.version, 12);
        expect(error.rawSnapshot['futureField'], {'kept': true});
      }
    });
  });
}

final class _FixedIdGenerator implements UuidV4Generator {
  _FixedIdGenerator(this.value);

  final UuidV4 value;

  @override
  UuidV4 next() => value;
}

final class _FixedRandom implements Random {
  @override
  bool nextBool() => true;

  @override
  double nextDouble() => 0.5;

  @override
  int nextInt(int max) => 1 % max;
}
