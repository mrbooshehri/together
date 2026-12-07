import 'package:flutter_test/flutter_test.dart';
import 'package:together/domain/personal_message.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/messages/message_treasury_session.dart';

void main() {
  test(
    'message session publishes saved content and rejects duplicate categories',
    () async {
      final session = MessageTreasurySession();
      final values = <List<PersonalMessage>>[];
      final subscription = session.watchAll().listen(values.add);
      final category = session.addCustomCategory(
        name: 'Letters',
        id: UuidV4.parse('123e4567-e89b-42d3-a456-426614174000'),
      );
      expect(category.name, 'Letters');
      expect(
        () => session.addCustomCategory(
          name: ' letters ',
          id: UuidV4.parse('223e4567-e89b-42d3-a456-426614174000'),
        ),
        throwsA(isA<Exception>()),
      );
      final message = PersonalMessage(
        id: UuidV4.parse('323e4567-e89b-42d3-a456-426614174000'),
        title: 'A note',
        body: 'Thank you.',
        category: category,
        privateNote: null,
        occasionId: null,
        status: MessageStatus.saved,
        createdAt: UtcInstant.fromMicrosecondsSinceEpoch(1),
        modifiedAt: UtcInstant.fromMicrosecondsSinceEpoch(2),
      );
      session.save(message, isNew: true);
      await Future<void>.delayed(Duration.zero);
      expect(values.last.single, message);
      await subscription.cancel();
    },
  );
}
