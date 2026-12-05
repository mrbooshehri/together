import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/storage/database_lifecycle.dart';
import 'package:together/storage/database_providers.dart';

void main() {
  group('DatabaseLifecycleCoordinator', () {
    test(
      'normal provider startup stays uninitialized and does no storage work',
      () {
        var vaultCalls = 0;
        var openerCalls = 0;
        final container = ProviderContainer(
          overrides: [
            databasePersistenceGateProvider.overrideWithValue(false),
            databaseKeyVaultProvider.overrideWithValue(
              CallbackDatabaseKeyVault(
                onInitialize: () async {
                  vaultCalls++;
                  throw StateError('must not initialize');
                },
                onRetrieve: () async {
                  vaultCalls++;
                  throw StateError('must not retrieve');
                },
              ),
            ),
            encryptedDatabaseOpenerProvider.overrideWithValue(
              CallbackEncryptedDatabaseOpener(
                onInitialize: (_) async {
                  openerCalls++;
                  throw StateError('must not open');
                },
                onOpenExisting: (_) async {
                  openerCalls++;
                  throw StateError('must not open');
                },
              ),
            ),
          ],
        );
        addTearDown(container.dispose);

        expect(
          container.read(databaseLifecycleProvider).phase,
          DatabaseLifecyclePhase.uninitialized,
        );
        expect(vaultCalls, 0);
        expect(openerCalls, 0);
      },
    );

    test('fresh initialization requires an open persistence gate and authorization', () async {
      final vault = _FakeVault();
      final opener = _FakeOpener();
      final coordinator = DatabaseLifecycleCoordinator(
        persistenceEnabled: false,
        keyVault: vault,
        opener: opener,
      );

      final gated = await coordinator.initializeFresh(
        authorization: FreshDatabaseAuthorization.explicitUserApproval,
      );
      expect(gated.phase, DatabaseLifecyclePhase.failure);
      expect(
        gated.failure!.code,
        DatabaseLifecycleFailureCode.persistenceGateClosed,
      );
      expect(vault.initializeCalls, 0);

      final enabledCoordinator = DatabaseLifecycleCoordinator(
        persistenceEnabled: true,
        keyVault: vault,
        opener: opener,
      );
      final unauthorized = await enabledCoordinator.initializeFresh();
      expect(unauthorized.phase, DatabaseLifecyclePhase.failure);
      expect(
        unauthorized.failure!.code,
        DatabaseLifecycleFailureCode.authorizationRequired,
      );
      expect(vault.initializeCalls, 0);
    });

    test(
      'successful fresh then existing open retains one database owner',
      () async {
        final vault = _FakeVault();
        final opener = _FakeOpener();
        final coordinator = DatabaseLifecycleCoordinator(
          persistenceEnabled: true,
          keyVault: vault,
          opener: opener,
        );

        final fresh = await coordinator.initializeFresh(
          authorization: FreshDatabaseAuthorization.explicitUserApproval,
        );
        expect(fresh.phase, DatabaseLifecyclePhase.ready);
        expect(opener.created, 1);

        await coordinator.close();
        expect(opener.handles.single.closed, isTrue);

        final reopened = await coordinator.openExisting();
        expect(reopened.phase, DatabaseLifecyclePhase.ready);
        expect(opener.opened, 1);
        expect(opener.handles.first.closed, isTrue);
        expect(opener.handles.last.closed, isFalse);

        await coordinator.close();
        expect(opener.handles.last.closed, isTrue);
        expect(coordinator.state.phase, DatabaseLifecyclePhase.closed);
      },
    );

    test(
      'serialized concurrent initialization creates at most one handle',
      () async {
        final vault = _FakeVault(delay: const Duration(milliseconds: 5));
        final opener = _FakeOpener(delay: const Duration(milliseconds: 5));
        final coordinator = DatabaseLifecycleCoordinator(
          persistenceEnabled: true,
          keyVault: vault,
          opener: opener,
        );

        final results = await Future.wait([
          coordinator.initializeFresh(
            authorization: FreshDatabaseAuthorization.explicitUserApproval,
          ),
          coordinator.openExisting(),
        ]);

        expect(
          results.map((result) => result.phase),
          everyElement(DatabaseLifecyclePhase.ready),
        );
        expect(vault.initializeCalls, 1);
        expect(vault.retrieveCalls, 0);
        expect(opener.created, 1);
        expect(opener.opened, 0);
        expect(opener.handles.where((handle) => !handle.closed), hasLength(1));
      },
    );

    test(
      'failed opening reports a safe typed failure and preserves key lease',
      () async {
        final vault = _FakeVault();
        final opener = _FakeOpener(failExisting: true);
        final coordinator = DatabaseLifecycleCoordinator(
          persistenceEnabled: true,
          keyVault: vault,
          opener: opener,
        );

        final state = await coordinator.openExisting();
        expect(state.phase, DatabaseLifecyclePhase.failure);
        expect(
          state.failure!.code,
          DatabaseLifecycleFailureCode.databaseOpenFailed,
        );
        expect(state.failure.toString(), isNot(contains('synthetic-secret')));
        expect(vault.latestLease!.isClosed, isTrue);
        expect(opener.handles, isEmpty);
      },
    );

    test('failed close retains the owner for a later safe retry', () async {
      final vault = _FakeVault();
      final opener = _FakeOpener(failCloseOnce: true);
      final coordinator = DatabaseLifecycleCoordinator(
        persistenceEnabled: true,
        keyVault: vault,
        opener: opener,
      );
      final opened = await coordinator.initializeFresh(
        authorization: FreshDatabaseAuthorization.explicitUserApproval,
      );
      final handle = opened.database! as _FakeDatabase;

      await coordinator.close();
      expect(coordinator.state.phase, DatabaseLifecyclePhase.failure);
      expect(
        coordinator.state.failure!.code,
        DatabaseLifecycleFailureCode.databaseCloseFailed,
      );
      expect(identical(coordinator.state.database, handle), isTrue);

      final duplicateOpen = await coordinator.openExisting();
      expect(identical(duplicateOpen.database, handle), isTrue);
      expect(opener.opened, 0);

      await coordinator.close();
      expect(coordinator.state.phase, DatabaseLifecyclePhase.closed);
      expect(handle.closeCalls, 2);
    });
  });
}

final class _FakeVault implements DatabaseKeyVaultPort {
  _FakeVault({this.delay = Duration.zero});

  final Duration delay;
  int initializeCalls = 0;
  int retrieveCalls = 0;
  DatabaseKeyLease? latestLease;

  Future<DatabaseKeyLease> _lease() async {
    if (delay != Duration.zero) await Future<void>.delayed(delay);
    latestLease = DatabaseKeyLease(
      key: Uint8List(32),
      databasePath: '/synthetic/test.db',
    );
    return latestLease!;
  }

  @override
  Future<DatabaseKeyLease> initializeFresh() {
    initializeCalls++;
    return _lease();
  }

  @override
  Future<DatabaseKeyLease> retrieveExisting() {
    retrieveCalls++;
    return _lease();
  }
}

final class _FakeOpener implements EncryptedDatabaseOpener {
  _FakeOpener({
    this.delay = Duration.zero,
    this.failExisting = false,
    this.failCloseOnce = false,
  });

  final Duration delay;
  final bool failExisting;
  final bool failCloseOnce;
  int created = 0;
  int opened = 0;
  final handles = <_FakeDatabase>[];

  Future<ManagedDatabase> _open({required bool fresh}) async {
    if (delay != Duration.zero) await Future<void>.delayed(delay);
    if (!fresh && failExisting) {
      throw const DatabaseOpenException(
        DatabaseLifecycleFailureCode.databaseOpenFailed,
        'synthetic-secret',
      );
    }
    if (fresh) {
      created++;
    } else {
      opened++;
    }
    final handle = _FakeDatabase(failCloseOnce: failCloseOnce);
    handles.add(handle);
    return handle;
  }

  @override
  Future<void> verifyEngine() async {}

  @override
  Future<ManagedDatabase> initializeFresh(DatabaseKeyLease lease) =>
      _open(fresh: true);

  @override
  Future<ManagedDatabase> openExisting(DatabaseKeyLease lease) =>
      _open(fresh: false);
}

final class _FakeDatabase implements ManagedDatabase {
  _FakeDatabase({this.failCloseOnce = false});

  final bool failCloseOnce;
  bool closed = false;
  int closeCalls = 0;

  @override
  Future<void> close() async {
    closeCalls++;
    if (failCloseOnce && closeCalls == 1) {
      throw StateError('synthetic close failure');
    }
    closed = true;
  }
}
