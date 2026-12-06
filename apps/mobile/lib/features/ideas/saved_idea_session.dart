import 'dart:async';

import '../../domain/repository_contracts.dart';
import '../../domain/saved_idea.dart';
import '../../domain/value_types.dart';

/// Application-scoped, session-only Saved Ideas owner used while persistence
/// is closed or a demo configuration is active. It starts empty by design.
final class SavedIdeaSession {
  final List<SavedIdea> _ideas = [];
  final Set<void Function(List<SavedIdea>)> _listeners = {};

  List<SavedIdea> get ideas => List.unmodifiable(_ideas);

  Stream<List<SavedIdea>> watchAll() => Stream.multi((output) {
    void listener(List<SavedIdea> value) => output.add(value);
    _listeners.add(listener);
    output.onCancel = () => _listeners.remove(listener);
    output.add(ideas);
  });

  SavedIdea? findById(UuidV4 id) =>
      _ideas.where((idea) => idea.id == id).firstOrNull;

  void save(SavedIdea idea) {
    final index = _ideas.indexWhere((value) => value.id == idea.id);
    if (index < 0) {
      _ideas.add(idea);
    } else {
      final existing = _ideas[index];
      if (idea.modifiedAt.compareTo(existing.modifiedAt) < 0) {
        throw const RepositoryFailure(RepositoryFailureCode.conflict);
      }
      _ideas[index] = _withCreationPreserved(idea, existing);
    }
    _publish();
  }

  void delete(UuidV4 id) {
    final index = _ideas.indexWhere((idea) => idea.id == id);
    if (index < 0) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
    _ideas.removeAt(index);
    _publish();
  }

  void _publish() {
    final snapshot = ideas;
    for (final listener in List.of(_listeners)) {
      listener(snapshot);
    }
  }
}

SavedIdea _withCreationPreserved(SavedIdea incoming, SavedIdea existing) =>
    SavedIdea(
      id: existing.id,
      title: incoming.title,
      type: incoming.type,
      description: incoming.description,
      categoryCode: incoming.categoryCode,
      createdAt: existing.createdAt,
      modifiedAt: incoming.modifiedAt,
    );
