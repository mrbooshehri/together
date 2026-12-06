import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/application_state.dart';
import '../../domain/repository_contracts.dart';
import '../../domain/saved_idea.dart';
import '../../domain/value_types.dart';
import 'saved_idea_session.dart';
import '../../storage/database_providers.dart';
import '../../storage/repository_providers.dart';

/// Reads Saved Ideas from the application session while persistence is closed
/// or a debug demo is active; otherwise it observes the canonical repository.
/// Values are returned in the order supplied by their current owner.
final savedIdeasProvider =
    StreamProvider.family<List<SavedIdea>, ApplicationSessions>((ref, app) {
      if (_usesSession(ref, app)) return app.savedIdeas.watchAll();
      return ref.watch(savedIdeaRepositoryProvider).watchAll();
    });

/// Commands for explicit Saved Idea CRUD. No suggestion or fixture is saved
/// implicitly, and presentation drafts remain outside this boundary.
final savedIdeaCommandsProvider =
    Provider.family<SavedIdeaCommands, ApplicationSessions>((ref, app) {
      final useSession = _usesSession(ref, app);
      return SavedIdeaCommands(
        session: app.savedIdeas,
        repository: useSession
            ? null
            : () => ref.read(savedIdeaRepositoryProvider),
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

final class SavedIdeaCommands {
  const SavedIdeaCommands({required this.session, required this.repository});

  final SavedIdeaSession session;
  final SavedIdeaRepository Function()? repository;

  Future<SavedIdea?> read(UuidV4 id) {
    final repo = repository?.call();
    return repo == null
        ? Future.value(session.findById(id))
        : repo.findById(id);
  }

  Future<void> save(SavedIdea idea, {required bool isNew}) async {
    final repo = repository?.call();
    if (repo == null) {
      final existing = session.findById(idea.id);
      _validateExistence(isNew: isNew, exists: existing != null);
      session.save(_preserveCreation(idea, existing));
      return;
    }

    final existing = await repo.findById(idea.id);
    _validateExistence(isNew: isNew, exists: existing != null);
    if (existing != null &&
        idea.modifiedAt.compareTo(existing.modifiedAt) < 0) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    await repo.save(_preserveCreation(idea, existing));
  }

  Future<void> delete(UuidV4 id) async {
    final repo = repository?.call();
    if (repo != null) {
      await repo.delete(id);
      return;
    }
    session.delete(id);
  }

  void _validateExistence({required bool isNew, required bool exists}) {
    if (isNew && exists) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    if (!isNew && !exists) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
  }

  SavedIdea _preserveCreation(SavedIdea incoming, SavedIdea? existing) =>
      existing == null
      ? incoming
      : SavedIdea(
          id: existing.id,
          title: incoming.title,
          type: incoming.type,
          description: incoming.description,
          categoryCode: incoming.categoryCode,
          createdAt: existing.createdAt,
          modifiedAt: incoming.modifiedAt,
        );
}
