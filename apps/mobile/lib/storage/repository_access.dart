import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/repository_contracts.dart';
import 'database_lifecycle.dart';
import 'database_providers.dart';

/// Checks current application persistence authorization immediately before a
/// storage-backed repository operation. It does not open the database.
final class RepositoryAccessGuard {
  const RepositoryAccessGuard({
    required this._persistenceEnabled,
    required this._lifecyclePhase,
  });

  final bool Function() _persistenceEnabled;
  final DatabaseLifecyclePhase Function() _lifecyclePhase;

  void ensureReady() {
    if (!_persistenceEnabled()) {
      throw const RepositoryFailure(RepositoryFailureCode.persistenceDisabled);
    }
    if (_lifecyclePhase() != DatabaseLifecyclePhase.ready) {
      throw const RepositoryFailure(RepositoryFailureCode.storageNotReady);
    }
  }

  Future<T> run<T>(Future<T> Function() operation) {
    ensureReady();
    return operation();
  }
}

/// Shared guard injection point. Reads current gate/lifecycle state each time
/// it is called, so retained repository adapters cannot rely on stale state.
final repositoryAccessGuardProvider = Provider<RepositoryAccessGuard>((ref) {
  return RepositoryAccessGuard(
    persistenceEnabled: () => ref.read(databasePersistenceGateProvider),
    lifecyclePhase: () => ref.read(databaseLifecycleProvider).phase,
  );
});
