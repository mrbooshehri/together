import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:together/app/application_state.dart';
import 'package:together/app/demo_configuration.dart';
import 'package:together/domain/activity_snapshot.dart';
import 'package:together/domain/insights_calculator.dart';
import 'package:together/domain/insights_models.dart';
import 'package:together/domain/recorded_action_insights_adapter.dart';
import 'package:together/domain/recorded_actions.dart';
import 'package:together/domain/repository_contracts.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/insights/recorded_action_providers.dart';
import 'package:together/storage/database_providers.dart';
import 'package:together/storage/repository_providers.dart';

void main() {
  final instant = UtcInstant.fromDateTime(DateTime.utc(2026, 12, 6, 10));

  test(
    'empty session history is an available source with zero actions',
    () async {
      final app = _application();
      final container = ProviderContainer(
        overrides: [
          databasePersistenceGateProvider.overrideWithValue(false),
          demoSettingsProvider.overrideWithValue(const DemoSettings()),
        ],
      );
      addTearDown(container.dispose);

      final loaded = Completer<RecordedActionHistorySnapshot>();
      final subscription = container.listen(
        recordedActionHistoryProvider(app),
        (_, next) => next.whenData((value) {
          if (!loaded.isCompleted) loaded.complete(value);
        }),
        fireImmediately: true,
      );
      addTearDown(subscription.close);
      final snapshot = await loaded.future.timeout(const Duration(seconds: 2));

      expect(snapshot.history, isNotNull);
      expect(snapshot.history!.effectiveActions, isEmpty);
    },
  );

  test(
    'closed gate keeps explicit actions in the application session',
    () async {
      final app = _application();
      final container = ProviderContainer(
        overrides: [
          databasePersistenceGateProvider.overrideWithValue(false),
          demoSettingsProvider.overrideWithValue(const DemoSettings()),
          recordedActionRepositoryProvider.overrideWith(
            (_) => throw StateError('repository must not be accessed'),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container
          .read(recordedActionCommandsProvider(app))
          .append(_action('00000000-0000-4000-8000-000000000001', instant));
      final loaded = Completer<RecordedActionHistorySnapshot>();
      final subscription = container.listen(
        recordedActionHistoryProvider(app),
        (_, next) => next.whenData((value) {
          if (!loaded.isCompleted) loaded.complete(value);
        }),
        fireImmediately: true,
      );
      addTearDown(subscription.close);
      final history = await loaded.future.timeout(const Duration(seconds: 2));

      expect(history.history?.effectiveActions, hasLength(1));
      expect(app.recordedActions.history?.effectiveActions, hasLength(1));
    },
  );

  test(
    'repository mode observes effective versions and deletes whole chains',
    () async {
      final app = _application();
      final repository = _MemoryRecordedActionRepository();
      final container = ProviderContainer(
        overrides: [
          databasePersistenceGateProvider.overrideWithValue(true),
          demoSettingsProvider.overrideWithValue(const DemoSettings()),
          recordedActionRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);
      final commands = container.read(recordedActionCommandsProvider(app));
      final root = _action('00000000-0000-4000-8000-000000000002', instant);
      final initial = Completer<RecordedActionHistorySnapshot>();
      final updates = <RecordedActionHistorySnapshot>[];
      final subscription = container.listen(
        recordedActionHistoryProvider(app),
        (_, next) => next.whenData((value) {
          updates.add(value);
          if (!initial.isCompleted &&
              value.history?.effectiveActions.isNotEmpty == true) {
            initial.complete(value);
          }
        }),
        fireImmediately: true,
      );
      addTearDown(subscription.close);
      await commands.append(root);
      final canonicalHistory = await initial.future.timeout(
        const Duration(seconds: 2),
      );
      expect(canonicalHistory.history?.effectiveActions, [root]);
      final report = InsightsAnalyticsCalculator.calculate(
        actions: canonicalHistory.history!.effectiveActions.map(
          insightRecordForAction,
        ),
        reminders: const [],
        period: InsightsReportingPeriod.week(),
        now: DateTime(2026, 12, 6),
      );
      expect(report.totalActions, 1);

      final correction = root.corrected(
        id: UuidV4.parse('00000000-0000-4000-8000-000000000003'),
        occurredAt: instant,
        originalLocalDate: root.originalLocalDate,
        timeZoneId: root.timeZoneId,
        snapshot: ActivitySnapshot(
          activityName: 'Make tea together',
          categoryCode: root.categoryCode,
          contextCodes: [ActivityContextCode.anyTime],
          estimatedDurationMinutes: null,
          requiresPreparation: false,
        ),
        categoryCode: root.categoryCode,
        origin: root.origin,
      );
      await commands.append(correction);
      expect(repository.history?.effectiveActions, [correction]);
      expect(repository.history?.correctedVersions, [root]);
      await commands.deleteCorrectionChain(root.id);
      expect(repository.history?.actions, isEmpty);
      expect(updates.last.history?.actions, isEmpty);
    },
  );

  test('demo Insights actions never access the repository', () async {
    final app = _application(const DemoSettings(insights: true));
    final container = ProviderContainer(
      overrides: [
        databasePersistenceGateProvider.overrideWithValue(true),
        demoSettingsProvider.overrideWithValue(
          const DemoSettings(insights: true),
        ),
        recordedActionRepositoryProvider.overrideWith(
          (_) => throw StateError('demo must remain in memory'),
        ),
      ],
    );
    addTearDown(container.dispose);

    await container
        .read(recordedActionCommandsProvider(app))
        .append(_action('00000000-0000-4000-8000-000000000004', instant));

    expect(app.recordedActions.history?.effectiveActions, hasLength(1));
  });
}

ApplicationSessions _application([DemoSettings demo = const DemoSettings()]) =>
    ApplicationSessions.create(
      clock: () => DateTime.utc(2026, 12, 6, 10),
      demoSettings: demo,
    );

RecordedAction _action(String id, UtcInstant instant) => RecordedAction(
  id: UuidV4.parse(id),
  occurredAt: instant,
  originalLocalDate: LocalDate(2026, 12, 6),
  timeZoneId: TimeZoneId.parse('Asia/Tehran'),
  snapshot: ActivitySnapshot(
    activityName: 'Make tea',
    categoryCode: ActivityCategoryCode.careComfort,
    contextCodes: [ActivityContextCode.anyTime],
    estimatedDurationMinutes: null,
    requiresPreparation: false,
  ),
  categoryCode: ActivityCategoryCode.careComfort,
  origin: RecordedActionOrigin.selfInitiated,
);

final class _MemoryRecordedActionRepository
    implements RecordedActionRepository {
  RecordedActionHistory? history;
  final _changes = StreamController<void>.broadcast(sync: true);

  @override
  Future<void> append(RecordedAction action) async {
    final current = history;
    if (current == null) {
      history = RecordedActionHistory([action]);
    } else if (action.correctionOfId == null) {
      history = RecordedActionHistory([...current.actions, action]);
    } else {
      history = current.appendCorrection(action);
    }
    _emit();
  }

  @override
  Future<void> deleteCorrectionChain(UuidV4 anyVersionId) async {
    history = history?.deleteChainFor(anyVersionId);
    _emit();
  }

  @override
  Future<RecordedAction?> findEffectiveForAnyVersionId(UuidV4 actionId) async =>
      history?.effectiveActions.where((action) {
        return action.id == actionId ||
            history!.actions.any(
              (candidate) =>
                  candidate.correctionOfId == actionId &&
                  candidate.id == action.id,
            );
      }).firstOrNull;

  @override
  Future<RecordedActionHistory?> findCorrectionHistory(UuidV4 actionId) async =>
      history?.actions.any((action) => action.id == actionId) == true
      ? history
      : null;

  @override
  Future<List<RecordedAction>> queryEffective(
    RecordedActionQuery query,
  ) async => _query(query);

  @override
  Stream<List<RecordedAction>> watchEffective(RecordedActionQuery query) =>
      Stream.multi((output) {
        output.add(_query(query));
        final subscription = _changes.stream.listen((_) {
          output.add(_query(query));
        });
        output.onCancel = subscription.cancel;
      });

  List<RecordedAction> _query(RecordedActionQuery query) => List.unmodifiable(
    (history?.effectiveActions ?? const <RecordedAction>[]).where(
      (action) =>
          query.dateRange.contains(action.originalLocalDate) &&
          (query.categoryCode == null ||
              action.categoryCode == query.categoryCode),
    ),
  );

  void _emit() => _changes.add(null);
}
