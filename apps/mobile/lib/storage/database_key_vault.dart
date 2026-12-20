import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'database_lifecycle.dart';

const databaseKeyVaultChannelName = 'dev.together.together/database_key_v1';

/// Same-app bridge to the Kotlin Android Keystore envelope.
///
/// The test namespace methods are accepted only by debug Android builds and
/// are used by synthetic integration tests. Production calls never pass one.
final class MethodChannelDatabaseKeyVault implements DatabaseKeyVaultPort {
  MethodChannelDatabaseKeyVault({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(databaseKeyVaultChannelName),
      _syntheticNamespace = null;

  @visibleForTesting
  MethodChannelDatabaseKeyVault.synthetic({
    required String namespace,
    MethodChannel? channel,
  }) : _channel = channel ?? const MethodChannel(databaseKeyVaultChannelName),
       _syntheticNamespace = _validateNamespace(namespace);

  final MethodChannel _channel;
  final String? _syntheticNamespace;

  @override
  Future<DatabaseKeyLease> initializeFresh() => _load('initializeFreshKey');

  @override
  Future<DatabaseKeyLease> retrieveExisting() => _load('retrieveExistingKey');

  Future<void> cleanupSynthetic() async {
    final namespace = _syntheticNamespace;
    if (namespace == null) {
      throw StateError('Only a synthetic test vault can be cleaned up');
    }
    try {
      await _channel.invokeMethod<void>('cleanupSynthetic', <String, Object?>{
        'namespace': namespace,
      });
    } on PlatformException catch (error) {
      throw _mapPlatformFailure(error);
    }
  }

  Future<void> deleteSyntheticDatabaseOnly() async {
    final namespace = _syntheticNamespace;
    if (namespace == null) {
      throw StateError('Only a synthetic test vault supports this operation');
    }
    try {
      await _channel.invokeMethod<void>(
        'deleteSyntheticDatabaseOnly',
        <String, Object?>{'namespace': namespace},
      );
    } on PlatformException catch (error) {
      throw _mapPlatformFailure(error);
    }
  }

  Future<void> deleteSyntheticEnvelopeOnly() async {
    final namespace = _syntheticNamespace;
    if (namespace == null) {
      throw StateError('Only a synthetic test vault supports this operation');
    }
    try {
      await _channel.invokeMethod<void>(
        'deleteSyntheticEnvelopeOnly',
        <String, Object?>{'namespace': namespace},
      );
    } on PlatformException catch (error) {
      throw _mapPlatformFailure(error);
    }
  }

  Future<void> deleteSyntheticWrappingAliasOnly() async {
    final namespace = _syntheticNamespace;
    if (namespace == null) {
      throw StateError('Only a synthetic test vault supports this operation');
    }
    try {
      await _channel.invokeMethod<void>(
        'deleteSyntheticWrappingAliasOnly',
        <String, Object?>{'namespace': namespace},
      );
    } on PlatformException catch (error) {
      throw _mapPlatformFailure(error);
    }
  }

  Future<void> malformSyntheticEnvelope() async {
    final namespace = _syntheticNamespace;
    if (namespace == null) {
      throw StateError('Only a synthetic test vault supports this operation');
    }
    try {
      await _channel.invokeMethod<void>(
        'malformSyntheticEnvelope',
        <String, Object?>{'namespace': namespace},
      );
    } on PlatformException catch (error) {
      throw _mapPlatformFailure(error);
    }
  }

  @visibleForTesting
  Future<void> leaveSyntheticEnvelopeWriteAt({required String stage}) async {
    final namespace = _syntheticNamespace;
    if (namespace == null) {
      throw StateError('Only a synthetic test vault supports this operation');
    }
    try {
      await _channel.invokeMethod<void>(
        'leaveSyntheticEnvelopeWriteAt',
        <String, Object?>{'namespace': namespace, 'stage': stage},
      );
    } on PlatformException catch (error) {
      throw _mapPlatformFailure(error);
    }
  }

  Future<DatabaseKeyLease> _load(String method) async {
    final namespace = _syntheticNamespace;
    try {
      final response = await _channel.invokeMapMethod<Object?, Object?>(
        method,
        namespace == null ? null : <String, Object?>{'namespace': namespace},
      );
      final path = response?['databasePath'];
      final rawKey = response?['key'];
      if (path is! String || rawKey is! Uint8List) {
        if (rawKey is Uint8List) _bestEffortClear(rawKey);
        throw const DatabaseKeyVaultException(
          DatabaseKeyVaultFailureCode.malformedResponse,
        );
      }
      final transferKey = Uint8List.fromList(rawKey);
      try {
        return DatabaseKeyLease(key: transferKey, databasePath: path);
      } finally {
        // Some platform codec results are immutable typed-data views. Clear
        // the decoded buffer when supported; the owned transfer copy is always
        // cleared below, and the lease controls its own lifetime.
        _bestEffortClear(rawKey);
        transferKey.fillRange(0, transferKey.length, 0);
      }
    } on PlatformException catch (error) {
      throw _mapPlatformFailure(error);
    } on MissingPluginException {
      throw const DatabaseKeyVaultException(
        DatabaseKeyVaultFailureCode.platformUnavailable,
      );
    }
  }

  DatabaseKeyVaultException _mapPlatformFailure(PlatformException error) {
    final code = switch (error.code) {
      'MissingKeyEnvelope' => DatabaseKeyVaultFailureCode.missingEnvelope,
      'MissingWrappingKey' => DatabaseKeyVaultFailureCode.missingWrappingKey,
      'MalformedKeyEnvelope' => DatabaseKeyVaultFailureCode.malformedEnvelope,
      'EnvelopeAuthenticationFailure' =>
        DatabaseKeyVaultFailureCode.authenticationFailure,
      'InconsistentKeyArtifacts' =>
        DatabaseKeyVaultFailureCode.inconsistentArtifacts,
      'OrphanedWrappingKey' => DatabaseKeyVaultFailureCode.orphanedWrappingKey,
      'KeystoreUnavailable' => DatabaseKeyVaultFailureCode.keystoreUnavailable,
      'KeyEnvelopePersistenceFailure' =>
        DatabaseKeyVaultFailureCode.persistenceFailure,
      _ => DatabaseKeyVaultFailureCode.operationFailure,
    };
    return DatabaseKeyVaultException(code);
  }

  void _bestEffortClear(Uint8List bytes) {
    try {
      bytes.fillRange(0, bytes.length, 0);
    } on UnsupportedError {
      // Flutter may provide an unmodifiable decoder view. It is not safe to
      // fail initialization solely because that framework-owned copy cannot
      // be cleared; minimize the remaining sensitive lifetime instead.
    }
  }

  static String _validateNamespace(String value) {
    if (!RegExp(r'^c3-test-[a-zA-Z0-9-]{1,48}$').hasMatch(value)) {
      throw ArgumentError.value(value, 'namespace', 'Invalid synthetic scope');
    }
    return value;
  }
}
