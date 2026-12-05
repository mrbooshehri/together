import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:together/domain/activity_definition.dart';
import 'package:together/domain/repository_contracts.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/storage/database_lifecycle.dart';
import 'package:together/storage/repository_access.dart';
import 'package:together/storage/repository_providers.dart';

void main() {
  group('RepositoryAccessGuard', () {
    test('blocks access while the persistence gate is closed', () {
      var gateOpen = false;
      var phase = DatabaseLifecyclePhase.ready;
      final guard = RepositoryAccessGuard(
        persistenceEnabled: () => gateOpen,
        lifecyclePhase: () => phase,
      );

      expect(
        guard.ensureReady,
        throwsA(
          isA<RepositoryFailure>().having(
            (failure) => failure.code,
            'code',
            RepositoryFailureCode.persistenceDisabled,
          ),
        ),
      );

      gateOpen = true;
      phase = DatabaseLifecyclePhase.uninitialized;
      expect(
        guard.ensureReady,
        throwsA(
          isA<RepositoryFailure>().having(
            (failure) => failure.code,
            'code',
            RepositoryFailureCode.storageNotReady,
          ),
        ),
      );
    });

    test('allows access only while gate and lifecycle are ready', () {
      var phase = DatabaseLifecyclePhase.ready;
      final guard = RepositoryAccessGuard(
        persistenceEnabled: () => true,
        lifecyclePhase: () => phase,
      );

      expect(guard.ensureReady, returnsNormally);
      phase = DatabaseLifecyclePhase.failure;
      expect(
        guard.ensureReady,
        throwsA(
          isA<RepositoryFailure>().having(
            (failure) => failure.code,
            'code',
            RepositoryFailureCode.storageNotReady,
          ),
        ),
      );
    });
  });

  test('repository failures expose typed codes without raw detail', () {
    const failure = RepositoryFailure(RepositoryFailureCode.integrityFailure);

    expect(failure.code, RepositoryFailureCode.integrityFailure);
    expect(failure.toString(), 'RepositoryFailure(integrityFailure)');
  });

  test('repository date ranges are inclusive and reject reversed bounds', () {
    final range = RepositoryDateRange(
      LocalDate(2026, 12, 1),
      LocalDate(2026, 12, 2),
    );

    expect(range.contains(LocalDate(2026, 12, 1)), isTrue);
    expect(range.contains(LocalDate(2026, 12, 2)), isTrue);
    expect(range.contains(LocalDate(2026, 11, 30)), isFalse);
    expect(
      () => RepositoryDateRange(LocalDate(2026, 12, 2), LocalDate(2026, 12, 1)),
      throwsArgumentError,
    );
  });

  test('Riverpod guard uses the closed application persistence gate', () {
    final container = ProviderContainer.test();
    final guard = container.read(repositoryAccessGuardProvider);

    expect(
      guard.ensureReady,
      throwsA(
        isA<RepositoryFailure>().having(
          (failure) => failure.code,
          'code',
          RepositoryFailureCode.persistenceDisabled,
        ),
      ),
    );
  });

  test('repository providers are overrideable with isolated test doubles', () {
    final fake = _InMemoryActivityRepository();
    final container = ProviderContainer.test(
      overrides: [activityRepositoryProvider.overrideWithValue(fake)],
    );

    expect(container.read(activityRepositoryProvider), same(fake));
  });

  test('unbound repository providers respect the closed persistence gate', () {
    final container = ProviderContainer.test();

    expect(
      () => container.read(activityRepositoryProvider),
      throwsA(
        isA<Exception>().having(
          (error) => error.toString(),
          'safe failure',
          contains('RepositoryFailure(persistenceDisabled)'),
        ),
      ),
    );
  });
}

final class _InMemoryActivityRepository implements ActivityRepository {
  @override
  Future<ActivityDefinition?> findById(UuidV4 id) async => null;

  @override
  Stream<List<ActivityDefinition>> watchDefinitions(
    ActivityDefinitionQuery query,
  ) => Stream.value(const []);

  @override
  Future<void> save(ActivityDefinition activity) async {}

  @override
  Future<void> deleteById(UuidV4 id) async {}
}
