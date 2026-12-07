import 'dart:async';

import '../../domain/personal_message.dart';
import '../../domain/repository_contracts.dart';
import '../../domain/value_types.dart';

/// One application-scoped, memory-only owner for Message Treasury.
final class MessageTreasurySession {
  final List<PersonalMessage> _messages = [];
  final List<MessageCategory> _customCategories = [];
  final Set<void Function(List<PersonalMessage>)> _listeners = {};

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
      );
    }
    _publish();
  }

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
    _publish();
    return category;
  }

  void _publish() {
    final snapshot = messages;
    for (final listener in List.of(_listeners)) {
      listener(snapshot);
    }
  }
}
