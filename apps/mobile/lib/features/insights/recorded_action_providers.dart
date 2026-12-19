import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/application_state.dart';
import '../../domain/recorded_actions.dart';
import '../../domain/repository_contracts.dart';
import '../../domain/value_types.dart';
import '../../storage/database_providers.dart';
import '../../storage/repository_providers.dart';
import 'recorded_action_session.dart';

/// Normal Insights history observes only effective action versions. A null
/// history means the session has no available history source; an empty
/// canonical history means the repository source is available with zero rows.
final recordedActionHistoryProvider =
    StreamProvider.family<RecordedActionHistorySnapshot, ApplicationSessions>((
      ref,
      application,
    ) {
      if (_usesSession(ref, application)) {
        return application.recordedActions.watch().map(
          (history) => RecordedActionHistorySnapshot(
            // A live session is a complete (session-only) history source even
            // before its first action is recorded. Keep measured zero distinct
            // from a source that is still loading or unavailable.
            history ?? RecordedActionHistory(const []),
          ),
        );
      }
      return ref
          .watch(recordedActionRepositoryProvider)
          .watchEffective(_allActionsQuery)
          .map(
            (actions) =>
                RecordedActionHistorySnapshot(RecordedActionHistory(actions)),
          );
    });

final class RecordedActionHistorySnapshot {
  const RecordedActionHistorySnapshot(this.history);

  final RecordedActionHistory? history;
}

/// Command boundary used by explicit action capture/history workflows. The
/// caller supplies the fully validated canonical record and snapshot; this
/// layer never infers occurrence metadata from a suggestion or demo fixture.
final recordedActionCommandsProvider =
    Provider.family<RecordedActionCommands, ApplicationSessions>((
      ref,
      application,
    ) {
      final useSession = _usesSession(ref, application);
      return RecordedActionCommands(
        session: application.recordedActions,
        repository: useSession
            ? null
            : () => ref.read(recordedActionRepositoryProvider),
      );
    });

bool _usesSession(Ref ref, ApplicationSessions application) =>
    !ref.watch(databasePersistenceGateProvider) ||
    ref.watch(demoSettingsProvider).insights ||
    application.demoSettings.insights ||
    application.insightsDemo != null;

final _allActionsQuery = RecordedActionQuery(
  dateRange: _allDates,
  includeCorrectedVersions: false,
);
final _allDates = RepositoryDateRange(
  LocalDate(1, 1, 1),
  LocalDate(9999, 12, 31),
);

final class RecordedActionCommands {
  const RecordedActionCommands({
    required this.session,
    required this.repository,
  });

  final RecordedActionSession session;
  final RecordedActionRepository Function()? repository;

  Future<void> append(RecordedAction action) async {
    final repo = repository?.call();
    if (repo == null) {
      session.append(action);
      return;
    }
    await repo.append(action);
  }

  Future<RecordedAction?> findEffectiveForAnyVersionId(UuidV4 id) {
    final repo = repository?.call();
    return repo == null
        ? Future.value(session.findEffectiveForAnyVersionId(id))
        : repo.findEffectiveForAnyVersionId(id);
  }

  Future<RecordedActionHistory?> findCorrectionHistory(UuidV4 id) {
    final repo = repository?.call();
    return repo == null
        ? Future.value(session.findCorrectionHistory(id))
        : repo.findCorrectionHistory(id);
  }

  Future<void> deleteCorrectionChain(UuidV4 id) async {
    final repo = repository?.call();
    if (repo == null) {
      session.deleteCorrectionChain(id);
      return;
    }
    await repo.deleteCorrectionChain(id);
  }
}
