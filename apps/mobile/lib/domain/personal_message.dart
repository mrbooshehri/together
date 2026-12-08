import 'value_types.dart';

enum MessageBuiltInCategory {
  loveAffection('message.love_affection', 'Love & Affection'),
  appreciation('message.appreciation', 'Appreciation'),
  encouragement('message.encouragement', 'Encouragement'),
  memories('message.memories', 'Memories'),
  justBecause('message.just_because', 'Just Because');

  const MessageBuiltInCategory(this.code, this.name);

  final String code;
  final String name;
}

/// A built-in category has a stable code; a custom category has a UUID.
final class MessageCategory {
  MessageCategory._({required this.id, required this.name, this.builtIn});

  factory MessageCategory.builtIn(MessageBuiltInCategory value) =>
      MessageCategory._(id: value.code, name: value.name, builtIn: value);

  factory MessageCategory.custom({required UuidV4 id, required String name}) {
    final normalized = name.trim();
    if (normalized.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Category name is required.');
    }
    if (normalized.length > 40) {
      throw ArgumentError.value(name, 'name', 'Category name is too long.');
    }
    return MessageCategory._(id: id.value, name: normalized);
  }

  final String id;
  final String name;
  final MessageBuiltInCategory? builtIn;
  bool get isBuiltIn => builtIn != null;

  @override
  bool operator ==(Object other) => other is MessageCategory && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

enum MessageStatus {
  draft('draft', 'Draft'),
  saved('saved', 'Saved'),
  archived('archived', 'Archived');

  const MessageStatus(this.code, this.label);
  final String code;
  final String label;
}

/// Personally authored content. Message bodies and notes are never logged.
final class PersonalMessage {
  PersonalMessage({
    required this.id,
    required String? title,
    required String body,
    required this.category,
    required String? privateNote,
    required this.occasionId,
    required this.status,
    required this.createdAt,
    required this.modifiedAt,
    this.sentAt,
    this.archivedFromStatus,
  }) : title = _optionalText(title),
       body = body,
       privateNote = _optionalText(privateNote) {
    final hasBody = body.trim().isNotEmpty;
    if (status == MessageStatus.saved && !hasBody) {
      throw ArgumentError('Saved messages require message content.');
    }
    if (status == MessageStatus.draft &&
        !hasBody &&
        this.title == null &&
        this.privateNote == null) {
      throw ArgumentError('A draft needs some meaningful content.');
    }
    if (modifiedAt.compareTo(createdAt) < 0) {
      throw ArgumentError('Modification time cannot precede creation time.');
    }
  }

  final UuidV4 id;
  final String? title;
  final String body;
  final MessageCategory category;
  final String? privateNote;
  final UuidV4? occasionId;
  final MessageStatus status;
  final UtcInstant createdAt;
  final UtcInstant modifiedAt;
  final UtcInstant? sentAt;
  final MessageStatus? archivedFromStatus;

  PersonalMessage copyWith({
    String? title,
    String? body,
    MessageCategory? category,
    String? privateNote,
    UuidV4? occasionId,
    MessageStatus? status,
    UtcInstant? createdAt,
    UtcInstant? modifiedAt,
    UtcInstant? sentAt,
    MessageStatus? archivedFromStatus,
    bool clearTitle = false,
    bool clearPrivateNote = false,
    bool clearOccasion = false,
    bool clearSentAt = false,
    bool clearArchivedFromStatus = false,
  }) => PersonalMessage(
    id: id,
    title: clearTitle ? null : title ?? this.title,
    body: body ?? this.body,
    category: category ?? this.category,
    privateNote: clearPrivateNote ? null : privateNote ?? this.privateNote,
    occasionId: clearOccasion ? null : occasionId ?? this.occasionId,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
    modifiedAt: modifiedAt ?? this.modifiedAt,
    sentAt: clearSentAt ? null : sentAt ?? this.sentAt,
    archivedFromStatus: clearArchivedFromStatus
        ? null
        : archivedFromStatus ?? this.archivedFromStatus,
  );
}

String? _optionalText(String? value) {
  final normalized = value?.trim();
  return normalized == null || normalized.isEmpty ? null : normalized;
}
