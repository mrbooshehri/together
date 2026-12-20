import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'database_key_vault.dart';
import 'database_lifecycle.dart';
import 'sqlcipher_database_opener.dart';
import 'portable_backup_service.dart';

/// Closed until a later security acceptance explicitly enables persistence.
/// Nothing reads or opens the database automatically during application startup.
final databasePersistenceGateProvider = Provider<bool>((ref) => false);

final databaseKeyVaultProvider = Provider<DatabaseKeyVaultPort>(
  (ref) => MethodChannelDatabaseKeyVault(),
);

final encryptedDatabaseOpenerProvider = Provider<EncryptedDatabaseOpener>(
  (ref) => SqlCipherDatabaseOpener(),
);

final databaseLifecycleProvider =
    NotifierProvider<DatabaseLifecycleNotifier, DatabaseLifecycleState>(
      DatabaseLifecycleNotifier.new,
    );

final portableBackupServiceProvider = Provider<PortableBackupService>((ref) {
  final opener = ref.watch(encryptedDatabaseOpenerProvider);
  if (opener is! SqlCipherDatabaseOpener) {
    throw StateError('Portable backup requires the approved SQLCipher opener');
  }
  return PortableBackupService(
    persistenceEnabled: ref.watch(databasePersistenceGateProvider),
    lifecycleState: () => ref.read(databaseLifecycleProvider),
    closeDatabase: () =>
        ref.read(databaseLifecycleProvider.notifier).closeDatabase(),
    openExisting: () =>
        ref.read(databaseLifecycleProvider.notifier).openExisting(),
    keyVault: ref.watch(databaseKeyVaultProvider),
    opener: opener,
  );
});

/// Application-scoped owner. Its initial build is inert and only publishes
/// `uninitialized`; explicit calls are required to touch storage.
final class DatabaseLifecycleNotifier extends Notifier<DatabaseLifecycleState> {
  late DatabaseLifecycleCoordinator _coordinator;

  @override
  DatabaseLifecycleState build() {
    _coordinator = DatabaseLifecycleCoordinator(
      persistenceEnabled: ref.read(databasePersistenceGateProvider),
      keyVault: ref.read(databaseKeyVaultProvider),
      opener: ref.read(encryptedDatabaseOpenerProvider),
      onStateChanged: (next) => state = next,
    );
    ref.onDispose(() => unawaited(_coordinator.dispose()));
    return const DatabaseLifecycleState.uninitialized();
  }

  Future<DatabaseLifecycleState> initializeFresh({
    required FreshDatabaseAuthorization authorization,
  }) => _coordinator.initializeFresh(authorization: authorization);

  Future<DatabaseLifecycleState> openExisting() => _coordinator.openExisting();

  Future<void> closeDatabase() => _coordinator.close();
}
