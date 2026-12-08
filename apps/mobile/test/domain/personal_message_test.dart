import 'package:flutter_test/flutter_test.dart';
import 'package:together/domain/personal_message.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/messages/message_treasury_session.dart';

void main() {
  final created = UtcInstant.fromMicrosecondsSinceEpoch(1);
  final modified = UtcInstant.fromMicrosecondsSinceEpoch(2);

  test('built-in message categories have stable names and codes', () {
    expect(MessageBuiltInCategory.values.map((category) => category.name), [
      'Love & Affection',
      'Appreciation',
      'Encouragement',
      'Memories',
      'Just Because',
    ]);
    expect(MessageBuiltInCategory.values.map((category) => category.code), [
      'message.love_affection',
      'message.appreciation',
      'message.encouragement',
      'message.memories',
      'message.just_because',
    ]);
  });

  test('saved messages require a nonblank body', () {
    expect(
      () => PersonalMessage(
        id: UuidV4.parse('123e4567-e89b-42d3-a456-426614174000'),
        title: null,
        body: '  ',
        category: MessageCategory.builtIn(MessageBuiltInCategory.justBecause),
        privateNote: null,
        occasionId: null,
        status: MessageStatus.saved,
        createdAt: created,
        modifiedAt: modified,
      ),
      throwsArgumentError,
    );
  });

  test('sent and archived lifecycle metadata is independent', () {
    final session = MessageTreasurySession();
    final message = PersonalMessage(
      id: UuidV4.parse('123e4567-e89b-42d3-a456-426614174000'),
      title: 'A note',
      body: 'Thank you.',
      category: MessageCategory.builtIn(MessageBuiltInCategory.appreciation),
      privateNote: null,
      occasionId: null,
      status: MessageStatus.saved,
      createdAt: created,
      modifiedAt: modified,
    );
    session.save(message, isNew: true);
    session.markSent(message.id, UtcInstant.fromMicrosecondsSinceEpoch(3));
    session.archive(message.id, UtcInstant.fromMicrosecondsSinceEpoch(4));
    expect(session.findById(message.id)!.sentAt, isNotNull);
    expect(session.findById(message.id)!.status, MessageStatus.archived);
    session.restore(message.id, UtcInstant.fromMicrosecondsSinceEpoch(5));
    expect(session.findById(message.id)!.status, MessageStatus.saved);
    session.undoSent(message.id, UtcInstant.fromMicrosecondsSinceEpoch(6));
    expect(session.findById(message.id)!.sentAt, isNull);
  });
}
