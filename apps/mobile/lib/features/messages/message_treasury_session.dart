import 'dart:async';

import '../../domain/personal_message.dart';
import '../../domain/repository_contracts.dart';
import '../../domain/value_types.dart';

/// One application-scoped, memory-only owner for Message Treasury.
final class MessageTreasurySession {
  final List<PersonalMessage> _messages = [];
  final List<MessageCategory> _customCategories = [];
  final Set<void Function(List<PersonalMessage>)> _listeners = {};
  final Set<void Function(List<MessageCategory>)> _categoryListeners = {};

  List<PersonalMessage> get messages => List.unmodifiable(_messages);
  List<MessageCategory> get customCategories =>
      List.unmodifiable(_customCategories);
  List<MessageCategory> get categories => [
    for (final category in MessageBuiltInCategory.values)
      MessageCategory.builtIn(category),
    ..._customCategories,
  ];

  Stream<List<PersonalMessage>> watchAll() => Stream.multi((output) {
    void listener(List<PersonalMessage> value) => output.add(value);
    _listeners.add(listener);
    output.onCancel = () => _listeners.remove(listener);
    output.add(messages);
  });

  Stream<List<MessageCategory>> watchCategories() => Stream.multi((output) {
    void listener(List<MessageCategory> value) => output.add(value);
    _categoryListeners.add(listener);
    output.onCancel = () => _categoryListeners.remove(listener);
    output.add(List.unmodifiable(categories));
  });

  PersonalMessage? findById(UuidV4 id) =>
      _messages.where((message) => message.id == id).firstOrNull;

  void save(PersonalMessage message, {required bool isNew}) {
    final index = _messages.indexWhere((value) => value.id == message.id);
    if (isNew && index >= 0) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    if (!isNew && index < 0) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
    if (index >= 0 &&
        message.modifiedAt.compareTo(_messages[index].modifiedAt) < 0) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    if (index < 0) {
      _messages.add(message);
    } else {
      final original = _messages[index];
      _messages[index] = PersonalMessage(
        id: original.id,
        title: message.title,
        body: message.body,
        category: message.category,
        privateNote: message.privateNote,
        occasionId: message.occasionId,
        status: message.status,
        createdAt: original.createdAt,
        modifiedAt: message.modifiedAt,
        sentAt: message.sentAt,
        archivedFromStatus: message.archivedFromStatus,
      );
    }
    _publish();
  }

  void markSent(UuidV4 id, UtcInstant at) {
    final message = _require(id);
    save(message.copyWith(sentAt: at, modifiedAt: at), isNew: false);
  }

  void undoSent(UuidV4 id, UtcInstant at) {
    final message = _require(id);
    save(message.copyWith(clearSentAt: true, modifiedAt: at), isNew: false);
  }

  void archive(UuidV4 id, UtcInstant at) {
    final message = _require(id);
    if (message.status == MessageStatus.archived) return;
    save(
      message.copyWith(
        status: MessageStatus.archived,
        archivedFromStatus: message.status,
        modifiedAt: at,
      ),
      isNew: false,
    );
  }

  void restore(UuidV4 id, UtcInstant at) {
    final message = _require(id);
    if (message.status != MessageStatus.archived) return;
    save(
      message.copyWith(
        status: message.archivedFromStatus ?? MessageStatus.saved,
        clearArchivedFromStatus: true,
        modifiedAt: at,
      ),
      isNew: false,
    );
  }

  void delete(UuidV4 id) {
    final index = _messages.indexWhere((message) => message.id == id);
    if (index < 0) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
    _messages.removeAt(index);
    _publish();
  }

  PersonalMessage _require(UuidV4 id) =>
      findById(id) ??
      (throw const RepositoryFailure(RepositoryFailureCode.notFound));

  MessageCategory addCustomCategory({
    required String name,
    required UuidV4 id,
  }) {
    final normalized = name.trim();
    if (normalized.isEmpty) {
      throw const RepositoryFailure(RepositoryFailureCode.constraintViolation);
    }
    final duplicate = categories.any(
      (category) => category.name.toLowerCase() == normalized.toLowerCase(),
    );
    if (duplicate) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    if (categories.any((category) => category.id == id.value)) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    final category = MessageCategory.custom(id: id, name: normalized);
    _customCategories.add(category);
    _publishCategories();
    return category;
  }

  void _publish() {
    final snapshot = messages;
    for (final listener in List.of(_listeners)) {
      listener(snapshot);
    }
  }

  void _publishCategories() {
    final snapshot = List<MessageCategory>.unmodifiable(categories);
    for (final listener in List.of(_categoryListeners)) {
      listener(snapshot);
    }
  }
}
