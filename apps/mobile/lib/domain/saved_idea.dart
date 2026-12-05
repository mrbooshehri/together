import 'value_types.dart';

/// Stable kind codes for a saved idea. These classify an idea but do not
/// create a plan, reminder, or recorded action.
enum SavedIdeaType {
  gift('idea.gift'),
  activity('idea.activity'),
  message('idea.message'),
  other('idea.other');

  const SavedIdeaType(this.code);

  final String code;

  static SavedIdeaType fromCode(Object? value) => values.firstWhere(
    (type) => type.code == value,
    orElse: () => throw FormatException('Unknown saved idea type: $value.'),
  );
}

/// A privately saved idea. Saving it does not create a plan, reminder, or
/// recorded action.
final class SavedIdea {
  SavedIdea({
    required this.id,
    required String title,
    required this.createdAt,
    required this.modifiedAt,
    this.type = SavedIdeaType.other,
    String? description,
    this.categoryCode,
  }) : title = _required(title, 'title'),
       description = _optional(description) {
    if (modifiedAt.compareTo(createdAt) < 0) {
      throw ArgumentError('Idea modification cannot predate creation.');
    }
  }

  final UuidV4 id;
  final String title;
  final SavedIdeaType type;
  final String? description;
  final ActivityCategoryCode? categoryCode;
  final UtcInstant createdAt;
  final UtcInstant modifiedAt;
}

String _required(String value, String name) {
  final text = value.trim();
  if (text.isEmpty) throw ArgumentError('$name must not be blank.');
  return text;
}

String? _optional(String? value) {
  final text = value?.trim();
  return text == null || text.isEmpty ? null : text;
}
