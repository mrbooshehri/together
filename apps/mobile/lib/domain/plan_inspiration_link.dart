import 'value_types.dart';

/// A stable reference from a Special Plan to a canonical personal collection
/// record. The linked record remains owned by Saved Ideas or Message Treasury.
enum PlanInspirationSource {
  savedIdea('saved_idea'),
  message('message');

  const PlanInspirationSource(this.code);

  final String code;

  static PlanInspirationSource parse(String value) => values.firstWhere(
    (source) => source.code == value,
    orElse: () => throw FormatException('Unknown inspiration source: $value.'),
  );
}

final class PlanInspirationLink {
  const PlanInspirationLink({
    required this.id,
    required this.planId,
    required this.source,
    required this.sourceId,
    required this.linkedAt,
  });

  static const serializationVersion = 1;

  final UuidV4 id;
  final UuidV4 planId;
  final PlanInspirationSource source;
  final UuidV4 sourceId;
  final UtcInstant linkedAt;
}
