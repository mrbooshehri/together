import 'package:flutter_test/flutter_test.dart';
import 'package:together/domain/public_holiday_streaks.dart';

void main() {
  test('groups unique consecutive holiday dates into inclusive ranges', () {
    final streaks = findPublicHolidayStreaks([
      DateTime(2026, 3, 23),
      DateTime(2026, 3, 21),
      DateTime(2026, 3, 22),
      DateTime(2026, 3, 22),
      DateTime(2026, 4, 1),
    ]);

    expect(streaks, hasLength(1));
    expect(streaks.single.start, DateTime.utc(2026, 3, 21));
    expect(streaks.single.end, DateTime.utc(2026, 3, 23));
    expect(streaks.single.dayCount, 3);
  });

  test('does not join across gaps or count single holidays as streaks', () {
    final streaks = findPublicHolidayStreaks([
      DateTime(2026, 1, 1),
      DateTime(2026, 1, 3),
      DateTime(2026, 1, 4),
      DateTime(2026, 1, 6),
    ]);

    expect(streaks, hasLength(1));
    expect(streaks.single.start, DateTime.utc(2026, 1, 3));
    expect(streaks.single.end, DateTime.utc(2026, 1, 4));
  });

  test(
    'returns empty for no qualifying dates and validates minimum length',
    () {
      expect(findPublicHolidayStreaks([DateTime(2026, 1, 1)]), isEmpty);
      expect(
        () => findPublicHolidayStreaks(const [], minimumLength: 0),
        throwsArgumentError,
      );
    },
  );
}
