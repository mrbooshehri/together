import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/application_state.dart';
import '../../domain/personal_message.dart';
import '../../domain/value_types.dart';
import 'message_treasury_session.dart';

final messagesProvider =
    StreamProvider.family<List<PersonalMessage>, ApplicationSessions>(
      (ref, app) => app.messages.watchAll(),
    );

final messageTreasuryCommandsProvider =
    Provider.family<MessageTreasuryCommands, ApplicationSessions>(
      (ref, app) => MessageTreasuryCommands(app.messages),
    );

/// Session-only commands for this milestone. They intentionally do not
/// resolve or invoke persistent repositories while the production gate is
/// closed; future persistence requires a separately approved repository.
final class MessageTreasuryCommands {
  const MessageTreasuryCommands(this.session);

  final MessageTreasurySession session;

  Future<void> save(PersonalMessage message, {required bool isNew}) async =>
      session.save(message, isNew: isNew);

  Future<void> markSent(UuidV4 id, UtcInstant at) async =>
      session.markSent(id, at);
  Future<void> undoSent(UuidV4 id, UtcInstant at) async =>
      session.undoSent(id, at);
  Future<void> archive(UuidV4 id, UtcInstant at) async =>
      session.archive(id, at);
  Future<void> restore(UuidV4 id, UtcInstant at) async =>
      session.restore(id, at);
  Future<void> delete(UuidV4 id) async => session.delete(id);

  MessageCategory addCustomCategory({
    required String name,
    required UuidV4 id,
  }) => session.addCustomCategory(name: name, id: id);
}
