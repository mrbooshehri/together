import 'package:flutter_test/flutter_test.dart';
import 'package:together/domain/canonical_serializers.dart';
import 'package:together/domain/saved_idea.dart';
import 'package:together/domain/value_types.dart';

void main() {
  test('saved idea normalizes text and remains only an idea value', () {
    final now = UtcInstant.fromMicrosecondsSinceEpoch(1_800_000_000_000);
    final idea = SavedIdea(
      id: UuidV4.parse('00000000-0000-4000-8000-000000000001'),
      title: '  A quiet evening  ',
      description: '   ',
      categoryCode: ActivityCategoryCode('insights.quality_time'),
      createdAt: now,
      modifiedAt: now,
    );
    expect(idea.title, 'A quiet evening');
    expect(idea.description, isNull);
    expect(idea.categoryCode!.toJson(), 'insights.quality_time');
  });

  test('saved idea kinds use stable explicit codes and default to other', () {
    final now = UtcInstant.fromMicrosecondsSinceEpoch(1_800_000_000_000);
    final idea = SavedIdea(
      id: UuidV4.parse('00000000-0000-4000-8000-000000000002'),
      title: 'A message',
      type: SavedIdeaType.message,
      createdAt: now,
      modifiedAt: now,
    );

    expect(idea.type.code, 'idea.message');
    expect(idea.toCanonicalJson()['type'], 'idea.message');
    final legacyJson = Map<String, Object?>.of(idea.toCanonicalJson())
      ..remove('type');
    expect(
      CanonicalDeserializer.savedIdea(legacyJson).type,
      SavedIdeaType.other,
    );
  });
}
