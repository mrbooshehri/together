import 'value_types.dart';

/// A privately saved idea. Saving it does not create a plan, reminder, or
/// recorded action.
final class SavedIdea {
  SavedIdea({
    required this.id,
    required String title,
    required this.createdAt,
    required this.modifiedAt,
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
