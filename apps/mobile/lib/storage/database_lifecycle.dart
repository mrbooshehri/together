import 'dart:async';
import 'dart:typed_data';

/// A short-lived byte-oriented key transfer. Callers must close it promptly.
final class DatabaseKeyLease {
  DatabaseKeyLease({required Uint8List key, required this.databasePath})
    : _key = Uint8List.fromList(key) {
    if (_key.length != 32) {
      _key.fillRange(0, _key.length, 0);
      throw const DatabaseKeyVaultException(
        DatabaseKeyVaultFailureCode.malformedResponse,
      );
    }
    if (databasePath.isEmpty) {
      _key.fillRange(0, _key.length, 0);
      throw const DatabaseKeyVaultException(
        DatabaseKeyVaultFailureCode.malformedResponse,
      );
    }
  }

  final String databasePath;
  Uint8List _key;
  bool _closed = false;

  bool get isClosed => _closed;

  /// Supplies the backing bytes only for the synchronous callback lifetime.
  T useKey<T>(T Function(Uint8List key) callback) {
    if (_closed) throw StateError('Database key lease has been closed');
    return callback(_key);
  }

  void close() {
    if (_closed) return;
    _key.fillRange(0, _key.length, 0);
    _key = Uint8List(0);
    _closed = true;
  }
}

abstract interface class DatabaseKeyVaultPort {
  Future<DatabaseKeyLease> initializeFresh();
  Future<DatabaseKeyLease> retrieveExisting();
}

enum DatabaseKeyVaultFailureCode {
  missingEnvelope,
  missingWrappingKey,
  malformedEnvelope,
  authenticationFailure,
  inconsistentArtifacts,
  orphanedWrappingKey,
  keystoreUnavailable,
  persistenceFailure,
  operationFailure,
  malformedResponse,
  platformUnavailable,
}

final class DatabaseKeyVaultException implements Exception {
  const DatabaseKeyVaultException(this.code);

  final DatabaseKeyVaultFailureCode code;

  @override
  String toString() => 'DatabaseKeyVaultException(${code.name})';
}

abstract interface class ManagedDatabase {
  Future<void> close();
}

abstract interface class EncryptedDatabaseOpener {
  Future<void> verifyEngine();
  Future<ManagedDatabase> initializeFresh(DatabaseKeyLease lease);
  Future<ManagedDatabase> openExisting(DatabaseKeyLease lease);
}

enum DatabaseLifecyclePhase {
  uninitialized,
  initializing,
  opening,
  ready,
  closed,
  failure,
}

enum DatabaseLifecycleFailureCode {
  persistenceGateClosed,
  authorizationRequired,
  missingKeyEnvelope,
  missingWrappingKey,
  malformedKeyEnvelope,
  keyAuthenticationFailure,
  keystoreUnavailable,
  keyPersistenceFailure,
  keyOperationFailed,
  keyUnavailable,
  engineUnavailable,
  inconsistentStorage,
  unsupportedSchemaVersion,
  databaseOpenFailed,
  databaseCloseFailed,
}

final class DatabaseLifecycleFailure {
  const DatabaseLifecycleFailure(this.code);

  final DatabaseLifecycleFailureCode code;

  @override
  String toString() => 'DatabaseLifecycleFailure(${code.name})';
}

final class DatabaseLifecycleState {
  const DatabaseLifecycleState._({
    required this.phase,
    this.database,
    this.failure,
  });

  const DatabaseLifecycleState.uninitialized()
    : this._(phase: DatabaseLifecyclePhase.uninitialized);
  const DatabaseLifecycleState.initializing()
    : this._(phase: DatabaseLifecyclePhase.initializing);
  const DatabaseLifecycleState.opening()
    : this._(phase: DatabaseLifecyclePhase.opening);
  const DatabaseLifecycleState.ready(ManagedDatabase database)
    : this._(phase: DatabaseLifecyclePhase.ready, database: database);
  const DatabaseLifecycleState.closed()
    : this._(phase: DatabaseLifecyclePhase.closed);
  const DatabaseLifecycleState.failure(
    DatabaseLifecycleFailure failure, {
    ManagedDatabase? database,
  }) : this._(
         phase: DatabaseLifecyclePhase.failure,
         failure: failure,
         database: database,
       );

  final DatabaseLifecyclePhase phase;
  final ManagedDatabase? database;
  final DatabaseLifecycleFailure? failure;
}

enum FreshDatabaseAuthorization { explicitUserApproval }

/// Serializes all database operations for the application process.
///
/// This object never runs automatically. The caller must pass the closed
/// persistence gate and explicitly authorize fresh initialization.
final class DatabaseLifecycleCoordinator {
  DatabaseLifecycleCoordinator({
    required this.persistenceEnabled,
    required this.keyVault,
    required this.opener,
    this.onStateChanged,
  });

  final bool persistenceEnabled;
  final DatabaseKeyVaultPort keyVault;
  final EncryptedDatabaseOpener opener;
  final void Function(DatabaseLifecycleState state)? onStateChanged;
  DatabaseLifecycleState _state = const DatabaseLifecycleState.uninitialized();
  Future<void> _tail = Future<void>.value();
  bool _disposed = false;

  DatabaseLifecycleState get state => _state;

  Future<DatabaseLifecycleState> initializeFresh({
    FreshDatabaseAuthorization? authorization,
  }) => _serialized(() async {
    if (_state.database != null) return _state;
    if (!_gateOpen()) return _state;
    if (authorization != FreshDatabaseAuthorization.explicitUserApproval) {
      return _fail(DatabaseLifecycleFailureCode.authorizationRequired);
    }

    _emit(const DatabaseLifecycleState.initializing());
    DatabaseKeyLease? lease;
    try {
      await opener.verifyEngine();
      lease = await keyVault.initializeFresh();
      _emit(const DatabaseLifecycleState.opening());
      final database = await opener.initializeFresh(lease);
      _emit(DatabaseLifecycleState.ready(database));
    } catch (error) {
      _emit(DatabaseLifecycleState.failure(_classify(error)));
    } finally {
      lease?.close();
    }
    return _state;
  });

  Future<DatabaseLifecycleState> openExisting() => _serialized(() async {
    if (_state.database != null) return _state;
    if (!_gateOpen()) return _state;

    _emit(const DatabaseLifecycleState.opening());
    DatabaseKeyLease? lease;
    try {
      await opener.verifyEngine();
      lease = await keyVault.retrieveExisting();
      final database = await opener.openExisting(lease);
      _emit(DatabaseLifecycleState.ready(database));
    } catch (error) {
      _emit(DatabaseLifecycleState.failure(_classify(error)));
    } finally {
      lease?.close();
    }
    return _state;
  });

  Future<void> close() => _serialized(() async {
    final database = _state.database;
    if (database != null) {
      try {
        await database.close();
        _emit(const DatabaseLifecycleState.closed());
      } on Object {
        _emit(
          DatabaseLifecycleState.failure(
            DatabaseLifecycleFailure(
              DatabaseLifecycleFailureCode.databaseCloseFailed,
            ),
            database: database,
          ),
        );
      }
    } else if (_state.phase != DatabaseLifecyclePhase.closed) {
      _emit(const DatabaseLifecycleState.closed());
    }
  });

  Future<void> dispose() async {
    _disposed = true;
    try {
      await close();
    } on Object {
      // Disposal has no presentation surface; preserve closure without logging.
    }
  }

  bool _gateOpen() {
    if (persistenceEnabled) return true;
    _emit(
      const DatabaseLifecycleState.failure(
        DatabaseLifecycleFailure(
          DatabaseLifecycleFailureCode.persistenceGateClosed,
        ),
      ),
    );
    return false;
  }

  DatabaseLifecycleState _fail(DatabaseLifecycleFailureCode code) {
    final next = DatabaseLifecycleState.failure(DatabaseLifecycleFailure(code));
    _emit(next);
    return next;
  }

  DatabaseLifecycleFailure _classify(Object error) {
    if (error is DatabaseOpenException) {
      return DatabaseLifecycleFailure(error.failureCode);
    }
    if (error is DatabaseKeyVaultException) {
      final code = switch (error.code) {
        DatabaseKeyVaultFailureCode.inconsistentArtifacts ||
        DatabaseKeyVaultFailureCode.orphanedWrappingKey =>
          DatabaseLifecycleFailureCode.inconsistentStorage,
        DatabaseKeyVaultFailureCode.missingEnvelope =>
          DatabaseLifecycleFailureCode.missingKeyEnvelope,
        DatabaseKeyVaultFailureCode.missingWrappingKey =>
          DatabaseLifecycleFailureCode.missingWrappingKey,
        DatabaseKeyVaultFailureCode.malformedEnvelope ||
        DatabaseKeyVaultFailureCode.malformedResponse =>
          DatabaseLifecycleFailureCode.malformedKeyEnvelope,
        DatabaseKeyVaultFailureCode.authenticationFailure =>
          DatabaseLifecycleFailureCode.keyAuthenticationFailure,
        DatabaseKeyVaultFailureCode.keystoreUnavailable =>
          DatabaseLifecycleFailureCode.keystoreUnavailable,
        DatabaseKeyVaultFailureCode.persistenceFailure =>
          DatabaseLifecycleFailureCode.keyPersistenceFailure,
        DatabaseKeyVaultFailureCode.operationFailure ||
        DatabaseKeyVaultFailureCode.platformUnavailable =>
          DatabaseLifecycleFailureCode.keyOperationFailed,
      };
      return DatabaseLifecycleFailure(code);
    }
    return const DatabaseLifecycleFailure(
      DatabaseLifecycleFailureCode.databaseOpenFailed,
    );
  }

  void _emit(DatabaseLifecycleState state) {
    _state = state;
    if (!_disposed) onStateChanged?.call(state);
  }

  Future<T> _serialized<T>(Future<T> Function() operation) {
    final previous = _tail;
    final released = Completer<void>();
    _tail = released.future;
    return () async {
      await previous;
      try {
        return await operation();
      } finally {
        released.complete();
      }
    }();
  }
}

/// Sanitized opener error; [detail] is retained only for local debugging and is
/// deliberately excluded from `toString` and lifecycle state.
final class DatabaseOpenException implements Exception {
  const DatabaseOpenException(this.failureCode, [this.detail]);

  final DatabaseLifecycleFailureCode failureCode;
  final Object? detail;

  @override
  String toString() => 'DatabaseOpenException(${failureCode.name})';
}

/// Small callback adapters keep lifecycle tests independent of native code.
final class CallbackDatabaseKeyVault implements DatabaseKeyVaultPort {
  const CallbackDatabaseKeyVault({
    required this.onInitialize,
    required this.onRetrieve,
  });

  final Future<DatabaseKeyLease> Function() onInitialize;
  final Future<DatabaseKeyLease> Function() onRetrieve;

  @override
  Future<DatabaseKeyLease> initializeFresh() => onInitialize();

  @override
  Future<DatabaseKeyLease> retrieveExisting() => onRetrieve();
}

final class CallbackEncryptedDatabaseOpener implements EncryptedDatabaseOpener {
  const CallbackEncryptedDatabaseOpener({
    required this.onInitialize,
    required this.onOpenExisting,
    this.onVerifyEngine = _noOpVerify,
  });

  final Future<ManagedDatabase> Function(DatabaseKeyLease) onInitialize;
  final Future<ManagedDatabase> Function(DatabaseKeyLease) onOpenExisting;
  final Future<void> Function() onVerifyEngine;

  static Future<void> _noOpVerify() async {}

  @override
  Future<void> verifyEngine() => onVerifyEngine();

  @override
  Future<ManagedDatabase> initializeFresh(DatabaseKeyLease lease) =>
      onInitialize(lease);

  @override
  Future<ManagedDatabase> openExisting(DatabaseKeyLease lease) =>
      onOpenExisting(lease);
}
