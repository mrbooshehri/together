import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/application_state.dart';
import '../../storage/database_providers.dart';
import '../../storage/repository_providers.dart';
import '../../domain/personal_message.dart';
import '../../domain/repository_contracts.dart';
import '../../domain/value_types.dart';
import '../scheduling/scheduling_sessions.dart';
import '../scheduling/scheduling_data_providers.dart';
import 'message_treasury_session.dart';

final messagesProvider =
    StreamProvider.family<List<PersonalMessage>, ApplicationSessions>((
      ref,
      app,
    ) {
      if (_usesSession(ref, app)) return app.messages.watchAll();
      return ref.watch(messageTreasuryRepositoryProvider).watchAll();
    });

final messageCategoriesProvider =
    StreamProvider.family<List<MessageCategory>, ApplicationSessions>((
      ref,
      app,
    ) {
      if (_usesSession(ref, app)) return app.messages.watchCategories();
      return ref
          .watch(messageTreasuryRepositoryProvider)
          .watchCustomCategories()
          .map(
            (custom) => List.unmodifiable([
              for (final builtIn in MessageBuiltInCategory.values)
                MessageCategory.builtIn(builtIn),
              ...custom,
            ]),
          );
    });

final messageTreasuryCommandsProvider =
    Provider.family<MessageTreasuryCommands, ApplicationSessions>((ref, app) {
      final useSession = _usesSession(ref, app);
      return MessageTreasuryCommands(
        app.messages,
        app.scheduling,
        repository: useSession
            ? null
            : () => ref.read(messageTreasuryRepositoryProvider),
        persistentScheduling: useSession
            ? null
            : ref.read(schedulingCommandsProvider(app)),
      );
    });

bool _usesSession(Ref ref, ApplicationSessions app) {
  final demo = ref.watch(demoSettingsProvider);
  final appDemo = app.demoSettings;
  final demoActive =
      demo.today ||
      demo.calendar ||
      demo.care ||
      demo.insights ||
      demo.agenda ||
      demo.designSystem ||
      appDemo.today ||
      appDemo.calendar ||
      appDemo.care ||
      appDemo.insights ||
      appDemo.agenda ||
      appDemo.designSystem;
  return !ref.watch(databasePersistenceGateProvider) || demoActive;
}

final class MessageTreasuryCommands {
  const MessageTreasuryCommands(
    this.session,
    this.scheduling, {
    this.repository,
    this.persistentScheduling,
  });

  final MessageTreasurySession session;
  final SchedulingApplicationSession scheduling;
  final MessageTreasuryRepository Function()? repository;
  final SchedulingCommands? persistentScheduling;

  Future<void> _completeReminders(UuidV4 id, UtcInstant at) =>
      _completeWithCancellation(id, at);

  Future<void> _completeWithCancellation(UuidV4 id, UtcInstant at) async {
    await (persistentScheduling?.completeMessageReminders(id, at) ??
        scheduling.completeMessageReminders(id, at));
  }

  Future<void> _cancelReminders(UuidV4 id, UtcInstant at) async {
    await (persistentScheduling?.cancelMessageReminders(id, at) ??
        scheduling.cancelMessageReminders(id, at));
  }

  Future<void> save(PersonalMessage message, {required bool isNew}) async {
    final repo = repository?.call();
    if (repo == null) {
      session.save(message, isNew: isNew);
    } else {
      await repo.save(message, isNew: isNew);
    }
  }

  Future<void> markSent(
    UuidV4 id,
    UtcInstant at, {
    required bool completePendingReminders,
  }) async {
    final repo = repository?.call();
    final message = repo == null
        ? session.findById(id)
        : await repo.findById(id);
    if (message == null) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
    if (completePendingReminders) {
      await _completeReminders(id, at);
    }
    if (repo == null) {
      session.markSent(id, at);
    } else {
      await repo.save(
        message.copyWith(sentAt: at, modifiedAt: at),
        isNew: false,
      );
    }
  }

  Future<void> undoSent(UuidV4 id, UtcInstant at) async {
    final repo = repository?.call();
    if (repo == null) {
      session.undoSent(id, at);
      return;
    }
    final message = await repo.findById(id);
    if (message == null) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
    await repo.save(
      message.copyWith(clearSentAt: true, modifiedAt: at),
      isNew: false,
    );
  }

  Future<void> archive(
    UuidV4 id,
    UtcInstant at, {
    required bool cancelPendingReminders,
  }) async {
    final repo = repository?.call();
    final message = repo == null
        ? session.findById(id)
        : await repo.findById(id);
    if (message == null) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
    if (cancelPendingReminders) {
      await _cancelReminders(id, at);
    }
    if (message.status == MessageStatus.archived) return;
    final archived = message.copyWith(
      status: MessageStatus.archived,
      archivedFromStatus: message.status,
      modifiedAt: at,
    );
    if (repo == null) {
      session.archive(id, at);
    } else {
      await repo.save(archived, isNew: false);
    }
  }

  Future<void> restore(UuidV4 id, UtcInstant at) async {
    final repo = repository?.call();
    if (repo == null) {
      session.restore(id, at);
      return;
    }
    final message = await repo.findById(id);
    if (message == null) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
    if (message.status != MessageStatus.archived) return;
    await repo.save(
      message.copyWith(
        status: message.archivedFromStatus ?? MessageStatus.saved,
        clearArchivedFromStatus: true,
        modifiedAt: at,
      ),
      isNew: false,
    );
  }

  Future<void> delete(UuidV4 id, UtcInstant at) async {
    final repo = repository?.call();
    final message = repo == null
        ? session.findById(id)
        : await repo.findById(id);
    if (message == null) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
    await _cancelReminders(id, at);
    if (repo == null) {
      session.delete(id);
    } else {
      await repo.delete(id);
    }
  }

  Future<MessageCategory> addCustomCategory({
    required String name,
    required UuidV4 id,
  }) async {
    final repo = repository?.call();
    if (repo == null) {
      return session.addCustomCategory(name: name, id: id);
    }
    final category = MessageCategory.custom(id: id, name: name);
    await repo.saveCustomCategory(category);
    return category;
  }
}
