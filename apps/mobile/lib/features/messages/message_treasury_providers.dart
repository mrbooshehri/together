import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/application_state.dart';
import '../../domain/personal_message.dart';
import '../../domain/repository_contracts.dart';
import '../../domain/value_types.dart';
import '../scheduling/scheduling_sessions.dart';
import 'message_treasury_session.dart';

final messagesProvider =
    StreamProvider.family<List<PersonalMessage>, ApplicationSessions>(
      (ref, app) => app.messages.watchAll(),
    );

final messageTreasuryCommandsProvider =
    Provider.family<MessageTreasuryCommands, ApplicationSessions>(
      (ref, app) => MessageTreasuryCommands(app.messages, app.scheduling),
    );

/// Session-only commands for this milestone. They intentionally do not
/// resolve or invoke persistent repositories while the production gate is
/// closed; future persistence requires a separately approved repository.
final class MessageTreasuryCommands {
  const MessageTreasuryCommands(this.session, this.scheduling);

  final MessageTreasurySession session;
  final SchedulingApplicationSession scheduling;

  Future<void> save(PersonalMessage message, {required bool isNew}) async =>
      session.save(message, isNew: isNew);

  Future<void> markSent(
    UuidV4 id,
    UtcInstant at, {
    required bool completePendingReminders,
  }) async {
    if (session.findById(id) == null) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
    if (completePendingReminders) {
      await scheduling.completeMessageReminders(id, at);
    }
    session.markSent(id, at);
  }

  Future<void> undoSent(UuidV4 id, UtcInstant at) async =>
      session.undoSent(id, at);
  Future<void> archive(
    UuidV4 id,
    UtcInstant at, {
    required bool cancelPendingReminders,
  }) async {
    if (session.findById(id) == null) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
    if (cancelPendingReminders) {
      await scheduling.cancelMessageReminders(id, at);
    }
    session.archive(id, at);
  }

  Future<void> restore(UuidV4 id, UtcInstant at) async =>
      session.restore(id, at);
  Future<void> delete(UuidV4 id, UtcInstant at) async {
    if (session.findById(id) == null) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
    await scheduling.cancelMessageReminders(id, at);
    session.delete(id);
  }

  MessageCategory addCustomCategory({
    required String name,
    required UuidV4 id,
  }) => session.addCustomCategory(name: name, id: id);
}
