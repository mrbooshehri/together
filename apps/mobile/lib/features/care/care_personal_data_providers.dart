import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/application_state.dart';
import '../../domain/repository_contracts.dart';
import '../../domain/value_types.dart';
import '../../storage/database_providers.dart';
import '../../storage/repository_providers.dart';
import 'care_inventory.dart' as care_inventory;
import 'care_preferences_model.dart' as care_preferences;
import 'care_repository_adapters.dart';

final carePreferenceItemsProvider =
    StreamProvider.family<
      List<care_preferences.CarePreference>,
      CareApplicationSession
    >((ref, session) {
      if (_usesSession(ref, session)) {
        return session.watchPreferences().map(
          (items) => List.unmodifiable(
            items.where(
              (item) => _isCareContextPreferenceCategory(
                item.canonicalCategoryCode?.value,
              ),
            ),
          ),
        );
      }
      return ref
          .watch(partnerPreferenceRepositoryProvider)
          .watch(const PartnerPreferenceQuery())
          .map(
            (items) => List.unmodifiable(
              items
                  .where(
                    (item) => _isCareContextPreferenceCategory(
                      item.categoryCode.value,
                    ),
                  )
                  .map(preferenceForCare),
            ),
          );
    });

/// About her is a presentation over the same PartnerPreference aggregate.
/// Existing records remain visible in Likes & dislikes; records explicitly
/// classified for About her retain their category code without a new store.
final aboutHerPreferenceItemsProvider =
    StreamProvider.family<
      List<care_preferences.CarePreference>,
      CareApplicationSession
    >((ref, session) {
      if (_usesSession(ref, session)) {
        return session.watchPreferences().map(
          (items) => List.unmodifiable(items),
        );
      }
      return ref
          .watch(partnerPreferenceRepositoryProvider)
          .watch(const PartnerPreferenceQuery())
          .map((items) => List.unmodifiable(items.map(preferenceForCare)));
    });

final careInventoryItemsProvider =
    StreamProvider.family<
      List<care_inventory.InventoryItem>,
      CareApplicationSession
    >((ref, session) {
      if (_usesSession(ref, session)) return session.watchInventory();
      return ref
          .watch(careInventoryRepositoryProvider)
          .watchAll()
          .map((items) => List.unmodifiable(items.map(inventoryForCare)));
    });

bool _usesSession(Ref ref, CareApplicationSession session) =>
    !ref.watch(databasePersistenceGateProvider) ||
    ref.watch(demoSettingsProvider).care ||
    session.demoSettings.care ||
    session.fixture.restockCount != null;

bool _isCareContextPreferenceCategory(String? code) =>
    code == null ||
    !code.startsWith('about.') ||
    const {
      'about.favorites',
      'about.likes',
      'about.interests',
      'about.boundaries',
    }.contains(code);

final carePersonalDataCommandsProvider =
    Provider.family<CarePersonalDataCommands, CareApplicationSession>((
      ref,
      session,
    ) {
      final useSession = _usesSession(ref, session);
      return CarePersonalDataCommands(
        session: session,
        preferenceRepository: useSession
            ? null
            : () => ref.read(partnerPreferenceRepositoryProvider),
        inventoryRepository: useSession
            ? null
            : () => ref.read(careInventoryRepositoryProvider),
        clock: ref.watch(appClockProvider),
      );
    });

final class CarePersonalDataCommands {
  const CarePersonalDataCommands({
    required this.session,
    required this.preferenceRepository,
    required this.inventoryRepository,
    required this.clock,
  });

  final CareApplicationSession session;
  final PartnerPreferenceRepository Function()? preferenceRepository;
  final CareInventoryRepository Function()? inventoryRepository;
  final DateTime Function() clock;

  Future<void> savePreference(
    care_preferences.CarePreference value, {
    required bool isNew,
  }) async {
    final timestamp = clock();
    final updated = value.copyWith(updatedAt: timestamp);
    final repository = preferenceRepository?.call();
    if (repository == null) {
      final index = session.preferences.indexWhere(
        (item) => item.id == value.id,
      );
      if (isNew && index >= 0) {
        throw const RepositoryFailure(RepositoryFailureCode.conflict);
      }
      if (!isNew && index < 0) {
        throw const RepositoryFailure(RepositoryFailureCode.notFound);
      }
      if (isNew) {
        session.preferences.add(updated);
      } else {
        session.preferences[index] = updated;
      }
      session.publishPreferences();
      return;
    }

    final canonical = preferenceToCanonical(updated);
    final existing = await repository.findById(canonical.id);
    if (isNew && existing != null) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    if (!isNew && existing == null) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
    await repository.save(canonical);
  }

  Future<void> deletePreference(String rawId) async {
    final repository = preferenceRepository?.call();
    if (repository == null) {
      final before = session.preferences.length;
      session.preferences.removeWhere((value) => value.id == rawId);
      if (before == session.preferences.length) {
        throw const RepositoryFailure(RepositoryFailureCode.notFound);
      }
      session.publishPreferences();
      return;
    }
    final id = _parseId(rawId);
    if (await repository.findById(id) == null) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
    await repository.delete(id);
  }

  Future<void> saveInventory(
    care_inventory.InventoryItem value, {
    required bool isNew,
  }) async {
    final timestamp = clock();
    final updated = value.copyWith(modifiedAt: timestamp);
    final repository = inventoryRepository?.call();
    if (repository == null) {
      final index = session.inventory.indexWhere((item) => item.id == value.id);
      if (isNew && index >= 0) {
        throw const RepositoryFailure(RepositoryFailureCode.conflict);
      }
      if (!isNew && index < 0) {
        throw const RepositoryFailure(RepositoryFailureCode.notFound);
      }
      if (isNew) {
        session.inventory.add(updated);
      } else {
        session.inventory[index] = updated;
      }
      session.publishInventory();
      return;
    }

    final canonical = inventoryToCanonical(
      updated,
      modifiedAt: UtcInstant.fromDateTime(timestamp),
    );
    final existing = await repository.findById(canonical.id);
    if (isNew && existing != null) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    if (!isNew && existing == null) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
    await repository.save(canonical);
  }

  Future<void> deleteInventory(String rawId) async {
    final repository = inventoryRepository?.call();
    if (repository == null) {
      final before = session.inventory.length;
      session.inventory.removeWhere((value) => value.id == rawId);
      if (before == session.inventory.length) {
        throw const RepositoryFailure(RepositoryFailureCode.notFound);
      }
      session.publishInventory();
      return;
    }
    final id = _parseId(rawId);
    if (await repository.findById(id) == null) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
    await repository.delete(id);
  }
}

UuidV4 _parseId(String value) {
  try {
    return UuidV4.parse(value);
  } on FormatException {
    throw const RepositoryFailure(RepositoryFailureCode.unsupportedOperation);
  }
}
