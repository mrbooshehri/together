import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;

import '../domain/availability_models.dart';
import '../domain/calendar_source.dart';
import '../domain/canonical_serializers.dart';
import '../domain/currency_catalog.dart';
import '../domain/planning_models.dart';
import '../domain/plan_inspiration_link.dart';
import '../domain/planning_budget.dart';
import '../domain/recorded_actions.dart';
import '../domain/reminder_models.dart';
import '../domain/reminder_reconciliation.dart';
import '../domain/repository_contracts.dart';
import '../domain/value_types.dart';
import 'activity_action_repositories.dart';
import 'repository_access.dart';
import 'together_foundation_database.dart';

final class DriftReminderRepository implements ReminderRepository {
  DriftReminderRepository(
    this.database,
    this.accessGuard,
    this.actions, {
    UuidV4Generator? uuidGenerator,
  }) : _uuidGenerator = uuidGenerator ?? SecureUuidV4Generator();

  final TogetherFoundationDatabase database;
  final RepositoryAccessGuard accessGuard;
  final DriftRecordedActionRepository actions;
  final UuidV4Generator _uuidGenerator;

  @override
  Future<ReminderDefinition?> findDefinition(UuidV4 id) => _guarded(
    accessGuard,
    () async {
      final row = await (database.select(
        database.reminderDefinitions,
      )..where((table) => table.id.equals(id.value))).getSingleOrNull();
      return row == null
          ? null
          : _decode(row.payloadJson, CanonicalDeserializer.reminderDefinition);
    },
  );

  @override
  Stream<List<ReminderDefinition>> watchDefinitions() {
    accessGuard.ensureReady();
    return _safeStream(
      accessGuard,
      database.select(database.reminderDefinitions).watch(),
      (rows) => List.unmodifiable(
        rows.map(
          (row) => _decode(
            row.payloadJson,
            CanonicalDeserializer.reminderDefinition,
          ),
        ),
      ),
    );
  }

  @override
  Future<void> saveDefinition(ReminderDefinition definition) => _guarded(
    accessGuard,
    () async {
      final existing = await (database.select(
        database.reminderDefinitions,
      )..where((row) => row.id.equals(definition.id.value))).getSingleOrNull();
      var value = definition;
      if (existing != null) {
        final old = _decode(
          existing.payloadJson,
          CanonicalDeserializer.reminderDefinition,
        );
        if (definition.modifiedAt.compareTo(old.modifiedAt) < 0) {
          throw const RepositoryFailure(RepositoryFailureCode.conflict);
        }
        value = ReminderDefinition(
          id: definition.id,
          title: definition.title,
          trigger: definition.trigger,
          recurrence: definition.recurrence,
          enabled: definition.enabled,
          createdAt: old.createdAt,
          modifiedAt: definition.modifiedAt,
        );
      }
      await database
          .into(database.reminderDefinitions)
          .insertOnConflictUpdate(_reminderCompanion(value));
    },
  );

  @override
  Future<void> disableDefinition(UuidV4 id) => _guarded(accessGuard, () async {
    final old = await (database.select(
      database.reminderDefinitions,
    )..where((row) => row.id.equals(id.value))).getSingleOrNull();
    if (old == null) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
    final definition = _decode(
      old.payloadJson,
      CanonicalDeserializer.reminderDefinition,
    );
    await saveDefinition(
      ReminderDefinition(
        id: definition.id,
        title: definition.title,
        trigger: definition.trigger,
        recurrence: definition.recurrence,
        enabled: false,
        createdAt: definition.createdAt,
        modifiedAt: definition.modifiedAt,
      ),
    );
  });

  @override
  Future<ReminderOccurrence?> findOccurrence(UuidV4 id) => _guarded(
    accessGuard,
    () async {
      final row = await (database.select(
        database.reminderOccurrences,
      )..where((table) => table.id.equals(id.value))).getSingleOrNull();
      return row == null
          ? null
          : _decode(row.payloadJson, CanonicalDeserializer.reminderOccurrence);
    },
  );

  @override
  Stream<List<ReminderOccurrence>> watchOccurrences(
    ReminderOccurrenceQuery query,
  ) {
    accessGuard.ensureReady();
    final source = database.select(database.reminderOccurrences).watch();
    return _safeStream(accessGuard, source, (rows) {
      final values =
          rows
              .where(
                (row) =>
                    row.recurrenceDate.compareTo(
                          query.dateRange.startInclusive.toJson(),
                        ) >=
                        0 &&
                    row.recurrenceDate.compareTo(
                          query.dateRange.endInclusive.toJson(),
                        ) <=
                        0 &&
                    (query.reminderId == null ||
                        row.reminderId == query.reminderId!.value),
              )
              .map(
                (row) => _decode(
                  row.payloadJson,
                  CanonicalDeserializer.reminderOccurrence,
                ),
              )
              .toList()
            ..sort((a, b) {
              final byDate = a.recurrenceDate.compareTo(b.recurrenceDate);
              return byDate != 0 ? byDate : a.id.value.compareTo(b.id.value);
            });
      return List.unmodifiable(values);
    });
  }

  @override
  Future<void> appendOccurrence(ReminderOccurrence occurrence) =>
      _guarded(accessGuard, () async {
        await database
            .into(database.reminderOccurrences)
            .insert(_occurrenceCompanion(occurrence));
      });

  @override
  Future<ReminderOccurrenceReconciliationResult> reconcileOccurrenceWindow({
    required LocalDate startInclusive,
    required LocalDate endInclusive,
    required bool cycleConsentGranted,
  }) => _guarded(
    accessGuard,
    () => database.transaction(() async {
      final definitionRows = await database
          .select(database.reminderDefinitions)
          .get();
      final definitions = definitionRows
          .map(
            (row) => _decode(
              row.payloadJson,
              CanonicalDeserializer.reminderDefinition,
            ),
          )
          .toList(growable: false);
      final occurrenceRows = await database
          .select(database.reminderOccurrences)
          .get();
      final existing = occurrenceRows
          .map(
            (row) => _decode(
              row.payloadJson,
              CanonicalDeserializer.reminderOccurrence,
            ),
          )
          .toList(growable: false);
      final occasionRows = await database.select(database.occasions).get();
      final occasions = occasionRows
          .map(
            (row) => _decode(row.payloadJson, CanonicalDeserializer.occasion),
          )
          .toList(growable: false);
      final outcomeRows = await database
          .select(database.reminderOutcomeRevisions)
          .get();
      final plan = planReminderOccurrenceReconciliation(
        definitions: definitions,
        occasions: occasions,
        existing: existing,
        startInclusive: startInclusive,
        endInclusive: endInclusive,
        cycleConsentGranted: cycleConsentGranted,
        outcomeOccurrenceIds: outcomeRows.map(
          (row) => UuidV4.parse(row.occurrenceId),
        ),
      );
      final reactivated = <ReminderOccurrence>[];
      for (final occurrence in plan.reactivations) {
        final value = occurrence.reactivatePending();
        await (database.update(database.reminderOccurrences)
              ..where((row) => row.id.equals(occurrence.id.value)))
            .write(_occurrenceCompanion(value));
        reactivated.add(value);
      }
      final cancelled = <ReminderOccurrence>[];
      for (final occurrence in plan.cancellations) {
        final value = occurrence.transitionDeliveryTo(
          ReminderDeliveryState.cancelled,
        );
        await (database.update(database.reminderOccurrences)
              ..where((row) => row.id.equals(occurrence.id.value)))
            .write(_occurrenceCompanion(value));
        cancelled.add(value);
      }
      final created = <ReminderOccurrence>[];
      for (final candidate in plan.additions) {
        final value = ReminderOccurrence(
          id: _uuidGenerator.next(),
          reminderId: candidate.reminderId,
          recurrenceDate: candidate.recurrenceDate,
          stageId: candidate.stageId,
        );
        await database
            .into(database.reminderOccurrences)
            .insert(_occurrenceCompanion(value));
        created.add(value);
      }
      return ReminderOccurrenceReconciliationResult(
        created: created,
        reactivated: reactivated,
        cancelled: cancelled,
      );
    }),
  );

  @override
  Future<void> updateOccurrence(ReminderOccurrence occurrence) =>
      _guarded(accessGuard, () async {
        final row =
            await (database.select(database.reminderOccurrences)
                  ..where((item) => item.id.equals(occurrence.id.value)))
                .getSingleOrNull();
        if (row == null) {
          throw const RepositoryFailure(RepositoryFailureCode.notFound);
        }
        final old = _decode(
          row.payloadJson,
          CanonicalDeserializer.reminderOccurrence,
        );
        if (old.logicalIdentity != occurrence.logicalIdentity ||
            (old.notificationId != null &&
                old.notificationId != occurrence.notificationId)) {
          throw const RepositoryFailure(RepositoryFailureCode.conflict);
        }
        if (old.deliveryState != occurrence.deliveryState) {
          try {
            old.transitionDeliveryTo(occurrence.deliveryState);
          } on StateError {
            throw const RepositoryFailure(RepositoryFailureCode.conflict);
          }
        }
        await (database.update(database.reminderOccurrences)
              ..where((item) => item.id.equals(occurrence.id.value)))
            .write(_occurrenceCompanion(occurrence));
      });

  @override
  Future<ReminderOutcomeHistory?> findOutcomeHistory(UuidV4 occurrenceId) =>
      _guarded(accessGuard, () async => _outcomeHistory(occurrenceId));

  Future<ReminderOutcomeHistory?> _outcomeHistory(UuidV4 occurrenceId) async {
    final rows =
        await (database.select(database.reminderOutcomeRevisions)
              ..where((row) => row.occurrenceId.equals(occurrenceId.value))
              ..orderBy([
                (row) => OrderingTerm.asc(row.recordedAtMicros),
                (row) => OrderingTerm.asc(row.id),
              ]))
            .get();
    if (rows.isEmpty) return null;
    return ReminderOutcomeHistory(
      rows.map(
        (row) => _decode(
          row.payloadJson,
          CanonicalDeserializer.reminderOutcomeRevision,
        ),
      ),
    );
  }

  @override
  Future<void> appendOutcomeRevision(ReminderOutcomeRevision revision) =>
      _guarded(accessGuard, () async {
        final history = await _outcomeHistory(revision.occurrenceId);
        try {
          if (history == null) {
            if (revision.correctsRevisionId != null) {
              throw const RepositoryFailure(RepositoryFailureCode.notFound);
            }
            ReminderOutcomeHistory([revision]);
          } else {
            history.appendCorrection(revision);
          }
        } on RepositoryFailure {
          rethrow;
        } on ArgumentError {
          throw const RepositoryFailure(RepositoryFailureCode.conflict);
        } on StateError {
          throw const RepositoryFailure(RepositoryFailureCode.conflict);
        }
        await database
            .into(database.reminderOutcomeRevisions)
            .insert(_outcomeCompanion(revision));
      });

  @override
  Future<void> deleteOccurrenceHistory(UuidV4 occurrenceId) =>
      _guarded(accessGuard, () async {
        final count = await (database.delete(
          database.reminderOccurrences,
        )..where((row) => row.id.equals(occurrenceId.value))).go();
        if (count == 0) {
          throw const RepositoryFailure(RepositoryFailureCode.notFound);
        }
      });

  @override
  Future<void> deleteReminderAndHistory(UuidV4 reminderId) =>
      _guarded(accessGuard, () async {
        final count = await (database.delete(
          database.reminderDefinitions,
        )..where((row) => row.id.equals(reminderId.value))).go();
        if (count == 0) {
          throw const RepositoryFailure(RepositoryFailureCode.notFound);
        }
      });

  @override
  Future<CompleteAndLogResult> completeAndLog(
    CompleteReminderAndLogCommand command,
  ) => _guarded(accessGuard, () async {
    return database.transaction(() async {
      final previous =
          await (database.select(database.completionIdempotency)..where(
                (row) =>
                    row.idempotencyKey.equals(command.idempotencyKey.value),
              ))
              .getSingleOrNull();
      if (previous != null) {
        await _checkReplay(
          previous,
          operationKind: 'reminder_occurrence',
          aggregateId: command.occurrenceId.value,
          childId: command.occurrenceId.value,
          action: command.action,
          completedAtMicros: command.completedAt.microsecondsSinceEpoch,
          revisionId: command.outcomeRevision.id.value,
        );
        final previousRevision =
            await (database.select(database.reminderOutcomeRevisions)..where(
                  (row) => row.id.equals(command.outcomeRevision.id.value),
                ))
                .getSingleOrNull();
        if (previousRevision != null &&
            previousRevision.payloadJson !=
                jsonEncode(command.outcomeRevision.toCanonicalJson())) {
          throw const RepositoryFailure(RepositoryFailureCode.conflict);
        }
        return CompleteAndLogResult.alreadyApplied;
      }
      final occurrence =
          await (database.select(database.reminderOccurrences)
                ..where((row) => row.id.equals(command.occurrenceId.value)))
              .getSingleOrNull();
      if (occurrence == null) {
        throw const RepositoryFailure(RepositoryFailureCode.notFound);
      }
      await actions.append(command.action);
      await appendOutcomeRevision(command.outcomeRevision);
      await database
          .into(database.completionIdempotency)
          .insert(
            CompletionIdempotencyCompanion.insert(
              idempotencyKey: command.idempotencyKey.value,
              operationKind: 'reminder_occurrence',
              aggregateId: command.occurrenceId.value,
              childId: command.occurrenceId.value,
              actionId: command.action.id.value,
              completedAtMicros: command.completedAt.microsecondsSinceEpoch,
              revisionId: Value(command.outcomeRevision.id.value),
            ),
          );
      return CompleteAndLogResult.applied;
    });
  });

  Future<void> _checkReplay(
    CompletionIdempotencyRow previous, {
    required String operationKind,
    required String aggregateId,
    required String childId,
    required RecordedAction action,
    required int completedAtMicros,
    required String? revisionId,
  }) async {
    if (previous.operationKind != operationKind ||
        previous.aggregateId != aggregateId ||
        previous.childId != childId ||
        previous.actionId != action.id.value ||
        previous.completedAtMicros != completedAtMicros ||
        previous.revisionId != revisionId) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    final existing = await actions.findEffectiveForAnyVersionId(action.id);
    if (existing != null &&
        jsonEncode(existing.toJson()) != jsonEncode(action.toJson())) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
  }

  ReminderOccurrencesCompanion _occurrenceCompanion(ReminderOccurrence value) =>
      ReminderOccurrencesCompanion(
        id: Value(value.id.value),
        reminderId: Value(value.reminderId.value),
        recurrenceDate: Value(value.recurrenceDate.toJson()),
        stageId: Value(value.stageId),
        notificationId: Value(value.notificationId),
        deliveryStateCode: Value(_deliveryCode(value.deliveryState)),
        payloadJson: Value(jsonEncode(value.toCanonicalJson())),
      );

  ReminderOutcomeRevisionsCompanion _outcomeCompanion(
    ReminderOutcomeRevision value,
  ) => ReminderOutcomeRevisionsCompanion.insert(
    id: value.id.value,
    occurrenceId: value.occurrenceId.value,
    outcomeCode: _outcomeCode(value.outcome),
    recordedAtMicros: value.recordedAt.microsecondsSinceEpoch,
    correctsRevisionId: Value(value.correctsRevisionId?.value),
    payloadJson: jsonEncode(value.toCanonicalJson()),
  );
}

final class DriftPlanningRepository implements PlanningRepository {
  DriftPlanningRepository(this.database, this.accessGuard, this.actions);

  final TogetherFoundationDatabase database;
  final RepositoryAccessGuard accessGuard;
  final DriftRecordedActionRepository actions;

  @override
  Future<MomentPlan?> findPlan(UuidV4 id) => _guarded(accessGuard, () async {
    final row = await (database.select(
      database.momentPlans,
    )..where((item) => item.id.equals(id.value))).getSingleOrNull();
    return row == null ? null : _decodePlanRow(row);
  });

  @override
  Stream<List<MomentPlan>> watchPlans(MomentPlanQuery query) {
    accessGuard.ensureReady();
    final source = database
        .customSelect(
          'SELECT COUNT(*) AS value FROM moment_plans',
          readsFrom: {
            database.momentPlans,
            database.planSteps,
            database.planStepDependencies,
          },
        )
        .watch();
    return _safeAsyncStream(accessGuard, source, (_) async {
      final rows = await database.select(database.momentPlans).get();
      final values =
          rows
              .map(_decodePlanRow)
              .where(
                (plan) =>
                    query.statuses.isEmpty ||
                    query.statuses.contains(plan.status),
              )
              .toList()
            ..sort((a, b) {
              final dateA = a.scheduleAnchor.date?.toJson() ?? '';
              final dateB = b.scheduleAnchor.date?.toJson() ?? '';
              final byDate = dateA.compareTo(dateB);
              return byDate != 0 ? byDate : a.id.value.compareTo(b.id.value);
            });
      return List.unmodifiable(values);
    });
  }

  @override
  Stream<List<PlanInspirationLink>> watchPlanInspirationLinks(UuidV4 planId) {
    accessGuard.ensureReady();
    final source =
        (database.select(database.planInspirationLinks)
              ..where((row) => row.planId.equals(planId.value))
              ..orderBy([
                (row) => OrderingTerm.asc(row.linkedAtMicros),
                (row) => OrderingTerm.asc(row.id),
              ]))
            .watch();
    return _safeStream(
      accessGuard,
      source,
      (rows) => List.unmodifiable(
        rows.map(
          (row) => PlanInspirationLink(
            id: UuidV4.parse(row.id),
            planId: UuidV4.parse(row.planId),
            source: PlanInspirationSource.parse(row.sourceCode),
            sourceId: UuidV4.parse(row.sourceId),
            linkedAt: UtcInstant.fromMicrosecondsSinceEpoch(row.linkedAtMicros),
          ),
        ),
      ),
    );
  }

  @override
  Future<void> addPlanInspirationLink(PlanInspirationLink link) =>
      _guarded(accessGuard, () async {
        final plan = await findPlan(link.planId);
        if (plan == null) {
          throw const RepositoryFailure(RepositoryFailureCode.notFound);
        }
        if (plan.planType != PlanType.special) {
          throw const RepositoryFailure(RepositoryFailureCode.conflict);
        }
        await database
            .into(database.planInspirationLinks)
            .insert(
              PlanInspirationLinksCompanion.insert(
                id: link.id.value,
                planId: link.planId.value,
                sourceCode: link.source.code,
                sourceId: link.sourceId.value,
                linkedAtMicros: link.linkedAt.microsecondsSinceEpoch,
              ),
            );
      });

  @override
  Future<void> deletePlanInspirationLink({
    required UuidV4 planId,
    required UuidV4 linkId,
  }) => _guarded(accessGuard, () async {
    final deleted =
        await (database.delete(database.planInspirationLinks)..where(
              (row) =>
                  row.planId.equals(planId.value) & row.id.equals(linkId.value),
            ))
            .go();
    if (deleted == 0) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
  });

  @override
  Stream<List<PlanMilestone>> watchPlanMilestones(UuidV4 specialPlanId) {
    accessGuard.ensureReady();
    final source =
        (database.select(database.planMilestones)
              ..where((row) => row.planId.equals(specialPlanId.value))
              ..orderBy([
                (row) => OrderingTerm.asc(row.targetDate),
                (row) => OrderingTerm.asc(row.name),
                (row) => OrderingTerm.asc(row.id),
              ]))
            .watch();
    return _safeStream(
      accessGuard,
      source,
      (rows) => List.unmodifiable(rows.map(_decodePlanMilestoneRow)),
    );
  }

  @override
  Stream<List<PlanMilestoneEvent>> watchPlanMilestoneEvents(
    UuidV4 milestoneId,
  ) {
    accessGuard.ensureReady();
    final source =
        (database.select(database.planMilestoneEvents)
              ..where((row) => row.milestoneId.equals(milestoneId.value))
              ..orderBy([(row) => OrderingTerm.asc(row.sequence)]))
            .watch();
    return _safeStream(
      accessGuard,
      source,
      (rows) => List.unmodifiable(rows.map(_decodePlanMilestoneEventRow)),
    );
  }

  @override
  Future<PlanMilestone> createPlanMilestone(PlanMilestone milestone) =>
      _guarded(accessGuard, () async {
        return database.transaction(() async {
          final plan = await _milestonePlan(milestone.planId);
          _ensureMilestoneMutationAllowed(plan);
          if (milestone.status != PlanMilestoneStatus.upcoming ||
              milestone.createdAt != milestone.updatedAt) {
            throw const RepositoryFailure(
              RepositoryFailureCode.constraintViolation,
            );
          }
          final duplicate =
              await (database.select(database.planMilestones)
                    ..where((row) => row.id.equals(milestone.id.value)))
                  .getSingleOrNull();
          if (duplicate != null) {
            throw const RepositoryFailure(RepositoryFailureCode.conflict);
          }
          await database
              .into(database.planMilestones)
              .insert(_planMilestoneCompanion(milestone));
          return milestone;
        });
      });

  @override
  Future<PlanMilestone> updatePlanMilestone(PlanMilestone milestone) =>
      _guarded(accessGuard, () async {
        return database.transaction(() async {
          final plan = await _milestonePlan(milestone.planId);
          _ensureMilestoneMutationAllowed(plan);
          final row =
              await (database.select(database.planMilestones)
                    ..where((item) => item.id.equals(milestone.id.value)))
                  .getSingleOrNull();
          if (row == null || row.planId != milestone.planId.value) {
            throw const RepositoryFailure(RepositoryFailureCode.notFound);
          }
          final old = _decodePlanMilestoneRow(row);
          if (old.createdAt != milestone.createdAt ||
              old.status != milestone.status ||
              milestone.updatedAt.compareTo(old.updatedAt) < 0 ||
              (milestone.updatedAt == old.updatedAt &&
                  (old.name != milestone.name ||
                      old.targetDate != milestone.targetDate ||
                      old.notes != milestone.notes))) {
            throw const RepositoryFailure(RepositoryFailureCode.conflict);
          }
          await database
              .into(database.planMilestones)
              .insertOnConflictUpdate(_planMilestoneCompanion(milestone));
          return milestone;
        });
      });

  @override
  Future<PlanMilestone> reachPlanMilestone({
    required UuidV4 planId,
    required UuidV4 milestoneId,
    required UuidV4 eventId,
    required UtcInstant at,
  }) => _transitionPlanMilestone(
    planId: planId,
    milestoneId: milestoneId,
    eventId: eventId,
    at: at,
    type: PlanMilestoneEventType.reached,
  );

  @override
  Future<PlanMilestone> reopenPlanMilestone({
    required UuidV4 planId,
    required UuidV4 milestoneId,
    required UuidV4 eventId,
    required UtcInstant at,
  }) => _transitionPlanMilestone(
    planId: planId,
    milestoneId: milestoneId,
    eventId: eventId,
    at: at,
    type: PlanMilestoneEventType.reopened,
  );

  Future<PlanMilestone> _transitionPlanMilestone({
    required UuidV4 planId,
    required UuidV4 milestoneId,
    required UuidV4 eventId,
    required UtcInstant at,
    required PlanMilestoneEventType type,
  }) => _guarded(accessGuard, () async {
    return database.transaction(() async {
      final plan = await _milestonePlan(planId);
      _ensureMilestoneMutationAllowed(plan, allowActive: true);
      final row = await (database.select(
        database.planMilestones,
      )..where((item) => item.id.equals(milestoneId.value))).getSingleOrNull();
      if (row == null || row.planId != planId.value) {
        throw const RepositoryFailure(RepositoryFailureCode.notFound);
      }
      final old = _decodePlanMilestoneRow(row);
      final eventRows =
          await (database.select(database.planMilestoneEvents)
                ..where((item) => item.milestoneId.equals(milestoneId.value))
                ..orderBy([(item) => OrderingTerm.asc(item.sequence)]))
              .get();
      final events = eventRows.map(_decodePlanMilestoneEventRow).toList();
      _validatePlanMilestoneHistory(old, events);
      final expected = type == PlanMilestoneEventType.reached
          ? PlanMilestoneStatus.upcoming
          : PlanMilestoneStatus.reached;
      if (old.status != expected) return old;
      if (at.compareTo(old.updatedAt) < 0 ||
          (events.isNotEmpty && at.compareTo(events.last.occurredAt) < 0)) {
        throw const RepositoryFailure(RepositoryFailureCode.conflict);
      }
      final duplicateId = await (database.select(
        database.planMilestoneEvents,
      )..where((item) => item.id.equals(eventId.value))).getSingleOrNull();
      if (duplicateId != null) {
        throw const RepositoryFailure(RepositoryFailureCode.conflict);
      }
      final status = type == PlanMilestoneEventType.reached
          ? PlanMilestoneStatus.reached
          : PlanMilestoneStatus.upcoming;
      final updated = PlanMilestone(
        id: old.id,
        planId: old.planId,
        name: old.name,
        targetDate: old.targetDate,
        notes: old.notes,
        status: status,
        createdAt: old.createdAt,
        updatedAt: at,
      );
      final event = PlanMilestoneEvent(
        id: eventId,
        milestoneId: milestoneId,
        sequence: events.length + 1,
        type: type,
        occurredAt: at,
      );
      await database
          .into(database.planMilestoneEvents)
          .insert(_planMilestoneEventCompanion(event));
      await database
          .into(database.planMilestones)
          .insertOnConflictUpdate(_planMilestoneCompanion(updated));
      return updated;
    });
  });

  @override
  Future<void> deletePlanMilestone({
    required UuidV4 planId,
    required UuidV4 milestoneId,
  }) => _guarded(accessGuard, () async {
    await database.transaction(() async {
      final plan = await _milestonePlan(planId);
      _ensureMilestoneMutationAllowed(plan);
      final row = await (database.select(
        database.planMilestones,
      )..where((item) => item.id.equals(milestoneId.value))).getSingleOrNull();
      if (row == null || row.planId != planId.value) {
        throw const RepositoryFailure(RepositoryFailureCode.notFound);
      }
      // Lifecycle events are exclusively owned; other references are
      // intentionally not cascaded. A future reference table must add a guard.
      final deleted = await (database.delete(
        database.planMilestones,
      )..where((item) => item.id.equals(milestoneId.value))).go();
      if (deleted != 1) {
        throw const RepositoryFailure(RepositoryFailureCode.conflict);
      }
    });
  });

  @override
  Stream<List<PlanMilestoneTaskAssociation>> watchPlanMilestoneTaskAssociations(
    UuidV4 planId,
  ) {
    accessGuard.ensureReady();
    final source =
        (database.select(database.planMilestoneTaskAssociations)
              ..where((row) => row.planId.equals(planId.value))
              ..orderBy([
                (row) => OrderingTerm.asc(row.milestoneId),
                (row) => OrderingTerm.asc(row.stepId),
              ]))
            .watch();
    return _safeStream(
      accessGuard,
      source,
      (rows) => List.unmodifiable(
        rows.map(
          (row) => PlanMilestoneTaskAssociation(
            planId: UuidV4.fromJson(row.planId),
            milestoneId: UuidV4.fromJson(row.milestoneId),
            stepId: UuidV4.fromJson(row.stepId),
          ),
        ),
      ),
    );
  }

  @override
  Future<void> replaceMilestoneTasks({
    required UuidV4 planId,
    required UuidV4 milestoneId,
    required List<UuidV4> stepIds,
  }) => _guarded(accessGuard, () async {
    await database.transaction(() async {
      final plan = await _milestonePlan(planId);
      _ensureMilestoneMutationAllowed(plan);
      final milestone = await (database.select(
        database.planMilestones,
      )..where((row) => row.id.equals(milestoneId.value))).getSingleOrNull();
      final steps = await (database.select(
        database.planSteps,
      )..where((row) => row.planId.equals(planId.value))).get();
      if (milestone == null || milestone.planId != planId.value) {
        throw const RepositoryFailure(RepositoryFailureCode.notFound);
      }
      if (stepIds.toSet().length != stepIds.length ||
          stepIds.any((id) => !steps.any((row) => row.id == id.value))) {
        throw const RepositoryFailure(
          RepositoryFailureCode.constraintViolation,
        );
      }
      await (database.delete(database.planMilestoneTaskAssociations)
            ..where((row) => row.planId.equals(planId.value))
            ..where((row) => row.milestoneId.equals(milestoneId.value)))
          .go();
      for (final stepId in stepIds) {
        await database
            .into(database.planMilestoneTaskAssociations)
            .insert(
              PlanMilestoneTaskAssociationsCompanion.insert(
                planId: planId.value,
                milestoneId: milestoneId.value,
                stepId: stepId.value,
              ),
            );
      }
    });
  });

  @override
  Future<void> replaceStepMilestones({
    required UuidV4 planId,
    required UuidV4 stepId,
    required List<UuidV4> milestoneIds,
  }) => _guarded(accessGuard, () async {
    await database.transaction(() async {
      final plan = await _milestonePlan(planId);
      _ensureMilestoneMutationAllowed(plan);
      final step = await (database.select(
        database.planSteps,
      )..where((row) => row.id.equals(stepId.value))).getSingleOrNull();
      final milestones = await (database.select(
        database.planMilestones,
      )..where((row) => row.planId.equals(planId.value))).get();
      if (step == null || step.planId != planId.value) {
        throw const RepositoryFailure(RepositoryFailureCode.notFound);
      }
      if (milestoneIds.toSet().length != milestoneIds.length ||
          milestoneIds.any(
            (id) => !milestones.any((row) => row.id == id.value),
          )) {
        throw const RepositoryFailure(
          RepositoryFailureCode.constraintViolation,
        );
      }
      await (database.delete(database.planMilestoneTaskAssociations)
            ..where((row) => row.planId.equals(planId.value))
            ..where((row) => row.stepId.equals(stepId.value)))
          .go();
      for (final milestoneId in milestoneIds) {
        await database
            .into(database.planMilestoneTaskAssociations)
            .insert(
              PlanMilestoneTaskAssociationsCompanion.insert(
                planId: planId.value,
                milestoneId: milestoneId.value,
                stepId: stepId.value,
              ),
            );
      }
    });
  });

  @override
  Stream<PlanBudget?> watchPlanBudget(UuidV4 specialPlanId) {
    accessGuard.ensureReady();
    return _safeStream(
      accessGuard,
      (database.select(
        database.planBudgets,
      )..where((row) => row.planId.equals(specialPlanId.value))).watch(),
      (rows) => rows.isEmpty ? null : _decodePlanBudgetRow(rows.single),
    );
  }

  @override
  Stream<List<PlanExpense>> watchPlanExpenses(UuidV4 specialPlanId) {
    accessGuard.ensureReady();
    final source =
        (database.select(database.planExpenses)
              ..where((row) => row.planId.equals(specialPlanId.value))
              ..orderBy([
                (row) => OrderingTerm.asc(row.categoryCode),
                (row) => OrderingTerm.asc(row.name),
                (row) => OrderingTerm.asc(row.id),
              ]))
            .watch();
    return _safeStream(
      accessGuard,
      source,
      (rows) => List.unmodifiable(rows.map(_decodePlanExpenseRow)),
    );
  }

  @override
  Future<void> savePlanBudget(PlanBudget budget) => _guarded(
    accessGuard,
    () async {
      await database.transaction(() async {
        final plan = await _budgetPlan(budget.planId);
        _ensureBudgetMutationAllowed(plan);
        final existingRow =
            await (database.select(database.planBudgets)
                  ..where((row) => row.planId.equals(budget.planId.value)))
                .getSingleOrNull();
        if (existingRow == null) {
          if (budget.createdAt != budget.updatedAt) {
            throw const RepositoryFailure(
              RepositoryFailureCode.constraintViolation,
            );
          }
          await database
              .into(database.planBudgets)
              .insert(_planBudgetCompanion(budget));
          return;
        }
        final existing = _decodePlanBudgetRow(existingRow);
        if (existing.createdAt != budget.createdAt ||
            budget.updatedAt.compareTo(existing.updatedAt) < 0) {
          throw const RepositoryFailure(RepositoryFailureCode.conflict);
        }
        if (existing.currencyCode != budget.currencyCode) {
          final count = await database
              .customSelect(
                'SELECT COUNT(*) AS value FROM plan_expenses WHERE plan_id = ?',
                variables: [Variable<String>(budget.planId.value)],
                readsFrom: {database.planExpenses},
              )
              .getSingle();
          if (count.read<int>('value') != 0) {
            throw const RepositoryFailure(RepositoryFailureCode.conflict);
          }
        }
        await (database.update(database.planBudgets)
              ..where((row) => row.planId.equals(budget.planId.value)))
            .write(_planBudgetCompanion(budget));
      });
    },
  );

  @override
  Future<PlanExpense> createPlanExpense(PlanExpense expense) =>
      _guarded(accessGuard, () async {
        return database.transaction(() async {
          final plan = await _budgetPlan(expense.planId);
          _ensureBudgetMutationAllowed(plan);
          final budget =
              await (database.select(database.planBudgets)
                    ..where((row) => row.planId.equals(expense.planId.value)))
                  .getSingleOrNull();
          if (budget == null) {
            throw const RepositoryFailure(RepositoryFailureCode.conflict);
          }
          if (expense.createdAt != expense.updatedAt) {
            throw const RepositoryFailure(
              RepositoryFailureCode.constraintViolation,
            );
          }
          final duplicate = await (database.select(
            database.planExpenses,
          )..where((row) => row.id.equals(expense.id.value))).getSingleOrNull();
          if (duplicate != null) {
            throw const RepositoryFailure(
              RepositoryFailureCode.constraintViolation,
            );
          }
          await database
              .into(database.planExpenses)
              .insert(_planExpenseCompanion(expense));
          return expense;
        });
      });

  @override
  Future<PlanExpense> updatePlanExpense(PlanExpense expense) =>
      _guarded(accessGuard, () async {
        return database.transaction(() async {
          final plan = await _budgetPlan(expense.planId);
          _ensureBudgetMutationAllowed(plan);
          final currentRow = await (database.select(
            database.planExpenses,
          )..where((row) => row.id.equals(expense.id.value))).getSingleOrNull();
          if (currentRow == null || currentRow.planId != expense.planId.value) {
            throw const RepositoryFailure(RepositoryFailureCode.notFound);
          }
          final current = _decodePlanExpenseRow(currentRow);
          if (current.createdAt != expense.createdAt ||
              expense.updatedAt.compareTo(current.updatedAt) < 0) {
            throw const RepositoryFailure(RepositoryFailureCode.conflict);
          }
          await (database.update(database.planExpenses)
                ..where((row) => row.id.equals(expense.id.value)))
              .write(_planExpenseCompanion(expense));
          return expense;
        });
      });

  @override
  Future<void> deletePlanExpense({
    required UuidV4 planId,
    required UuidV4 expenseId,
  }) => _guarded(accessGuard, () async {
    await database.transaction(() async {
      final plan = await _budgetPlan(planId);
      _ensureBudgetMutationAllowed(plan);
      final row = await (database.select(
        database.planExpenses,
      )..where((item) => item.id.equals(expenseId.value))).getSingleOrNull();
      if (row == null || row.planId != planId.value) {
        throw const RepositoryFailure(RepositoryFailureCode.notFound);
      }
      await (database.delete(
        database.planExpenses,
      )..where((item) => item.id.equals(expenseId.value))).go();
    });
  });

  @override
  Stream<List<PlanStep>> watchSteps(UuidV4 planId) {
    accessGuard.ensureReady();
    return _safeStream(
      accessGuard,
      (database.select(database.planSteps)
            ..where((row) => row.planId.equals(planId.value))
            ..orderBy([
              (row) => OrderingTerm.asc(row.sequence),
              (row) => OrderingTerm.asc(row.id),
            ]))
          .watch(),
      (rows) => List.unmodifiable(
        rows.map(
          (row) => _decode(row.payloadJson, CanonicalDeserializer.planStep),
        ),
      ),
    );
  }

  @override
  Future<List<PlanStepDependency>> dependenciesForPlan(UuidV4 planId) =>
      _guarded(accessGuard, () async {
        final rows = await (database.select(
          database.planStepDependencies,
        )..where((row) => row.planId.equals(planId.value))).get();
        return List.unmodifiable(
          rows.map(
            (row) => PlanStepDependency(
              planId: UuidV4.fromJson(row.planId),
              prerequisiteStepId: UuidV4.fromJson(row.prerequisiteStepId),
              dependentStepId: UuidV4.fromJson(row.dependentStepId),
            ),
          ),
        );
      });

  @override
  Stream<List<PlanStepDependency>> watchDependenciesForPlan(UuidV4 planId) {
    accessGuard.ensureReady();
    return _safeStream(
      accessGuard,
      (database.select(database.planStepDependencies)
            ..where((row) => row.planId.equals(planId.value))
            ..orderBy([
              (row) => OrderingTerm.asc(row.dependentStepId),
              (row) => OrderingTerm.asc(row.prerequisiteStepId),
            ]))
          .watch(),
      (rows) => List.unmodifiable(
        rows.map(
          (row) => PlanStepDependency(
            planId: UuidV4.fromJson(row.planId),
            prerequisiteStepId: UuidV4.fromJson(row.prerequisiteStepId),
            dependentStepId: UuidV4.fromJson(row.dependentStepId),
          ),
        ),
      ),
    );
  }

  Future<MomentPlan> _milestonePlan(UuidV4 planId) async {
    final row = await (database.select(
      database.momentPlans,
    )..where((item) => item.id.equals(planId.value))).getSingleOrNull();
    if (row == null) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
    final plan = _decodePlanRow(row);
    if (plan.planType != PlanType.special) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    return plan;
  }

  Future<MomentPlan> _budgetPlan(UuidV4 planId) => _milestonePlan(planId);

  @override
  Future<PlanStep> createPlanStep(PlanStep step) => _guarded(
    accessGuard,
    () => database.transaction(() async {
      final context = await _readPlanStepContext(database, step.planId);
      _requireTaskPlanEditable(context.plan);
      final old = context.steps;
      if (old.any((item) => item.id == step.id)) {
        throw const RepositoryFailure(RepositoryFailureCode.conflict);
      }
      if (step.status != PlanStepStatus.pending ||
          step.createdAt == null ||
          step.updatedAt == null ||
          step.createdAt != step.updatedAt ||
          step.scheduleRevisions.isNotEmpty ||
          step.recordedActionId != null) {
        throw const RepositoryFailure(
          RepositoryFailureCode.constraintViolation,
        );
      }
      final sequence = old.isEmpty
          ? 0
          : old.map((item) => item.sequence).reduce((a, b) => a > b ? a : b) +
                1;
      final created = PlanStep(
        id: step.id,
        planId: step.planId,
        title: step.title,
        isRequired: step.isRequired,
        sequence: sequence,
        notes: step.notes,
        priority: step.priority,
        deadline: step.deadline,
        createdAt: step.createdAt,
        updatedAt: step.updatedAt,
      );
      _validateTaskGraph(step.planId, [...old, created], context.dependencies);
      await database.into(database.planSteps).insert(_stepCompanion(created));
      return created;
    }),
  );

  @override
  Future<PlanStep> updatePlanStep(PlanStep step) => _guarded(
    accessGuard,
    () => database.transaction(() async {
      final context = await _readPlanStepContext(database, step.planId);
      _requireTaskPlanEditable(context.plan);
      final old = _requireTask(context.steps, step.id);
      if (!_editableTask(old) ||
          old.createdAt != step.createdAt ||
          old.sequence != step.sequence ||
          old.status != step.status ||
          old.requiredSkipApproved != step.requiredSkipApproved ||
          old.relativeOffsetMinutes != step.relativeOffsetMinutes ||
          !_sameTaskHistory(old, step) ||
          step.updatedAt == null ||
          !_taskTimestampIsMonotonic(old, step.updatedAt!)) {
        throw const RepositoryFailure(RepositoryFailureCode.conflict);
      }
      final updated = old.edit(
        title: step.title,
        notes: step.notes,
        isRequired: step.isRequired,
        at: step.updatedAt!,
        priority: step.priority,
        deadline: step.deadline,
        clearDeadline: step.deadline == null,
      );
      _validateTaskGraph(step.planId, [
        for (final item in context.steps) item.id == old.id ? updated : item,
      ], context.dependencies);
      await database
          .into(database.planSteps)
          .insertOnConflictUpdate(_stepCompanion(updated));
      return updated;
    }),
  );

  @override
  Future<PlanStep> savePlanStepAndDependencies({
    required PlanStep step,
    required List<UuidV4> prerequisiteStepIds,
  }) => _guarded(
    accessGuard,
    () => database.transaction(() async {
      final context = await _readPlanStepContext(database, step.planId);
      _requireTaskPlanEditable(context.plan);
      final existing = context.steps
          .where((item) => item.id == step.id)
          .firstOrNull;
      final PlanStep saved;
      if (existing == null) {
        if (step.status != PlanStepStatus.pending ||
            step.createdAt == null ||
            step.updatedAt == null ||
            step.createdAt != step.updatedAt ||
            step.scheduleRevisions.isNotEmpty ||
            step.recordedActionId != null) {
          throw const RepositoryFailure(
            RepositoryFailureCode.constraintViolation,
          );
        }
        final sequence = context.steps.isEmpty
            ? 0
            : context.steps
                      .map((item) => item.sequence)
                      .reduce((a, b) => a > b ? a : b) +
                  1;
        saved = PlanStep(
          id: step.id,
          planId: step.planId,
          title: step.title,
          isRequired: step.isRequired,
          sequence: sequence,
          notes: step.notes,
          priority: step.priority,
          deadline: step.deadline,
          createdAt: step.createdAt,
          updatedAt: step.updatedAt,
        );
      } else {
        if (!_editableTask(existing) ||
            existing.createdAt != step.createdAt ||
            existing.sequence != step.sequence ||
            existing.status != step.status ||
            existing.requiredSkipApproved != step.requiredSkipApproved ||
            existing.relativeOffsetMinutes != step.relativeOffsetMinutes ||
            !_sameTaskHistory(existing, step) ||
            step.updatedAt == null ||
            !_taskTimestampIsMonotonic(existing, step.updatedAt!)) {
          throw const RepositoryFailure(RepositoryFailureCode.conflict);
        }
        saved = existing.edit(
          title: step.title,
          notes: step.notes,
          isRequired: step.isRequired,
          at: step.updatedAt!,
          priority: step.priority,
          deadline: step.deadline,
          clearDeadline: step.deadline == null,
        );
      }

      final oldPrerequisites = context.dependencies
          .where((edge) => edge.dependentStepId == step.id)
          .map((edge) => edge.prerequisiteStepId)
          .toSet();
      final nextPrerequisites = prerequisiteStepIds.toSet();
      if (nextPrerequisites.length != prerequisiteStepIds.length) {
        throw const RepositoryFailure(
          RepositoryFailureCode.constraintViolation,
        );
      }
      final prerequisitesChanged =
          oldPrerequisites.length != nextPrerequisites.length ||
          !oldPrerequisites.containsAll(nextPrerequisites);
      if (existing != null &&
          prerequisitesChanged &&
          (existing.status != PlanStepStatus.pending ||
              existing.hasCompletionHistory ||
              existing.recordedActionId != null ||
              existing.scheduleRevisions.isNotEmpty)) {
        throw const RepositoryFailure(RepositoryFailureCode.conflict);
      }
      final nextSteps = [
        for (final item in context.steps)
          if (item.id == step.id) saved else item,
        if (existing == null) saved,
      ];
      final nextDependencies = [
        ...context.dependencies.where(
          (edge) => edge.dependentStepId != step.id,
        ),
        for (final prerequisiteId in prerequisiteStepIds)
          PlanStepDependency(
            planId: step.planId,
            prerequisiteStepId: prerequisiteId,
            dependentStepId: step.id,
          ),
      ];
      _validateTaskGraph(step.planId, nextSteps, nextDependencies);

      await database
          .into(database.planSteps)
          .insertOnConflictUpdate(_stepCompanion(saved));
      await (database.delete(database.planStepDependencies)..where(
            (row) =>
                row.planId.equals(step.planId.value) &
                row.dependentStepId.equals(step.id.value),
          ))
          .go();
      if (prerequisiteStepIds.isNotEmpty) {
        await database.batch((batch) {
          batch.insertAll(
            database.planStepDependencies,
            prerequisiteStepIds.map(
              (prerequisiteId) => PlanStepDependenciesCompanion.insert(
                planId: step.planId.value,
                prerequisiteStepId: prerequisiteId.value,
                dependentStepId: step.id.value,
              ),
            ),
          );
        });
      }
      return saved;
    }),
  );

  @override
  Future<void> reorderPlanSteps({
    required UuidV4 planId,
    required List<UuidV4> orderedStepIds,
  }) => _guarded(
    accessGuard,
    () => database.transaction(() async {
      final context = await _readPlanStepContext(database, planId);
      _requireTaskPlanEditable(context.plan);
      final steps = context.steps;
      _validateTaskReorder(steps, orderedStepIds);
      if (steps.isEmpty) return;
      final byId = {for (final item in steps) item.id: item};
      final maximum = steps
          .map((step) => step.sequence)
          .reduce((a, b) => a > b ? a : b);
      // Move into a collision-free positive range before assigning 0..n-1.
      for (var index = 0; index < orderedStepIds.length; index++) {
        final temporary = byId[orderedStepIds[index]]!.withSequence(
          maximum + index + 1,
        );
        await database
            .into(database.planSteps)
            .insertOnConflictUpdate(_stepCompanion(temporary));
      }
      for (var index = 0; index < orderedStepIds.length; index++) {
        final ordered = byId[orderedStepIds[index]]!.withSequence(index);
        await database
            .into(database.planSteps)
            .insertOnConflictUpdate(_stepCompanion(ordered));
      }
    }),
  );

  @override
  Future<PlanStep> startPlanStep({
    required UuidV4 planId,
    required UuidV4 stepId,
    required UtcInstant at,
  }) => _guarded(
    accessGuard,
    () => database.transaction(() async {
      final context = await _readPlanStepContext(database, planId);
      _requireTaskPlanCanChangeStatus(context.plan);
      final old = _requireTask(context.steps, stepId);
      if (old.status != PlanStepStatus.pending ||
          !_taskTimestampIsMonotonic(old, at) ||
          !PlanDependencyGraph(
            planId,
            context.dependencies,
            steps: context.steps,
          ).canStart(stepId, context.steps)) {
        throw const RepositoryFailure(RepositoryFailureCode.conflict);
      }
      final updated = old.start(at: at);
      await database
          .into(database.planSteps)
          .insertOnConflictUpdate(_stepCompanion(updated));
      return updated;
    }),
  );

  @override
  Future<PlanStep> completePlanStep({
    required UuidV4 planId,
    required UuidV4 stepId,
    required UtcInstant at,
  }) => _guarded(
    accessGuard,
    () => database.transaction(() async {
      final context = await _readPlanStepContext(database, planId);
      _requireTaskPlanCanChangeStatus(context.plan);
      final old = _requireTask(context.steps, stepId);
      if (!_taskTimestampIsMonotonic(old, at) ||
          !PlanDependencyGraph(
            planId,
            context.dependencies,
            steps: context.steps,
          ).canStart(stepId, context.steps)) {
        throw const RepositoryFailure(RepositoryFailureCode.conflict);
      }
      final updated = old.complete(at: at);
      final next = [
        for (final item in context.steps)
          if (item.id == stepId) updated else item,
      ];
      _validateTaskGraph(planId, next, context.dependencies);
      await database
          .into(database.planSteps)
          .insertOnConflictUpdate(_stepCompanion(updated));
      return updated;
    }),
  );

  @override
  Future<PlanStep> reopenPlanStep({
    required UuidV4 planId,
    required UuidV4 stepId,
    required UtcInstant at,
  }) => _guarded(
    accessGuard,
    () => database.transaction(() async {
      final context = await _readPlanStepContext(database, planId);
      _requireTaskPlanCanChangeStatus(context.plan);
      final old = _requireTask(context.steps, stepId);
      final hasAdvancedDependent = context.dependencies.any((edge) {
        if (edge.prerequisiteStepId != stepId) return false;
        final dependent = context.steps
            .where((item) => item.id == edge.dependentStepId)
            .firstOrNull;
        return dependent != null &&
            (dependent.status != PlanStepStatus.pending ||
                dependent.hasCompletionHistory ||
                dependent.recordedActionId != null ||
                dependent.scheduleRevisions.isNotEmpty);
      });
      if (context.plan.status == MomentPlanStatus.approved ||
          context.plan.status == MomentPlanStatus.completed ||
          context.plan.status == MomentPlanStatus.cancelled ||
          old.scheduleRevisions.isNotEmpty ||
          !_taskTimestampIsMonotonic(old, at) ||
          hasAdvancedDependent) {
        throw const RepositoryFailure(RepositoryFailureCode.conflict);
      }
      final updated = old.reopen(at: at);
      _validateTaskGraph(planId, [
        for (final item in context.steps) item.id == stepId ? updated : item,
      ], context.dependencies);
      await database
          .into(database.planSteps)
          .insertOnConflictUpdate(_stepCompanion(updated));
      return updated;
    }),
  );

  @override
  Future<void> deletePlanStep({
    required UuidV4 planId,
    required UuidV4 stepId,
  }) => _guarded(
    accessGuard,
    () => database.transaction(() async {
      final context = await _readPlanStepContext(database, planId);
      _requireTaskPlanEditable(context.plan);
      final old = _requireTask(context.steps, stepId);
      final referenced = context.dependencies.any(
        (edge) =>
            edge.prerequisiteStepId == stepId || edge.dependentStepId == stepId,
      );
      if (old.status != PlanStepStatus.pending ||
          old.hasCompletionHistory ||
          old.recordedActionId != null ||
          old.scheduleRevisions.isNotEmpty ||
          referenced) {
        throw const RepositoryFailure(RepositoryFailureCode.conflict);
      }
      final deleted = await (database.delete(
        database.planSteps,
      )..where((row) => row.id.equals(stepId.value))).go();
      if (deleted != 1) {
        throw const RepositoryFailure(RepositoryFailureCode.conflict);
      }
    }),
  );

  @override
  Future<void> savePlanAggregate({
    required MomentPlan plan,
    required List<PlanStep> steps,
    required List<PlanStepDependency> dependencies,
  }) => _guarded(accessGuard, () async {
    await database.transaction(() async {
      final existingRow = await (database.select(
        database.momentPlans,
      )..where((row) => row.id.equals(plan.id.value))).getSingleOrNull();
      if (existingRow == null) {
        try {
          plan.validateForCreation();
        } on ArgumentError {
          throw const RepositoryFailure(
            RepositoryFailureCode.constraintViolation,
          );
        }
      }
      final milestoneCount = await database
          .customSelect(
            'SELECT COUNT(*) AS value FROM plan_milestones WHERE plan_id = ?',
            variables: [Variable<String>(plan.id.value)],
            readsFrom: {database.planMilestones},
          )
          .getSingle();
      if (milestoneCount.read<int>('value') > 0 &&
          plan.planType != PlanType.special) {
        throw const RepositoryFailure(RepositoryFailureCode.conflict);
      }
      if (plan.scheduleAnchor.kind == PlanAnchorKind.occasion) {
        final occasion =
            await (database.select(database.occasions)..where(
                  (row) => row.id.equals(plan.scheduleAnchor.occasionId!.value),
                ))
                .getSingleOrNull();
        if (occasion == null) {
          throw const RepositoryFailure(RepositoryFailureCode.notFound);
        }
      }

      var incomingSteps = [...steps];
      final oldSteps = await (database.select(
        database.planSteps,
      )..where((row) => row.planId.equals(plan.id.value))).get();
      final oldDependencyRows = await (database.select(
        database.planStepDependencies,
      )..where((row) => row.planId.equals(plan.id.value))).get();
      final incomingById = {
        for (final step in incomingSteps) step.id.value: step,
      };
      for (final row in oldSteps) {
        final old = _decode(row.payloadJson, CanonicalDeserializer.planStep);
        final candidate = incomingById[old.id.value];
        if (candidate != null &&
            jsonEncode(candidate.toCanonicalJson()) !=
                jsonEncode(old.toCanonicalJson())) {
          throw const RepositoryFailure(RepositoryFailureCode.conflict);
        }
        if (!incomingById.containsKey(old.id.value) &&
            (old.status != PlanStepStatus.pending ||
                old.hasCompletionHistory ||
                old.recordedActionId != null ||
                old.scheduleRevisions.isNotEmpty ||
                oldDependencyRows.any(
                  (edge) =>
                      edge.prerequisiteStepId == old.id.value ||
                      edge.dependentStepId == old.id.value,
                ))) {
          throw const RepositoryFailure(RepositoryFailureCode.conflict);
        }
      }
      final graph = PlanDependencyGraph(
        plan.id,
        dependencies,
        steps: incomingSteps,
      );
      if (plan.status == MomentPlanStatus.completed &&
          incomingSteps.any(
            (step) =>
                step.isRequired &&
                step.status != PlanStepStatus.completed &&
                !(step.status == PlanStepStatus.skipped &&
                    step.requiredSkipApproved),
          )) {
        throw const RepositoryFailure(RepositoryFailureCode.conflict);
      }
      if (existingRow != null) {
        final oldPlan = _decodePlanRow(existingRow);
        _validatePlanTransition(oldPlan, plan);
        final oldEdges = await (database.select(
          database.planStepDependencies,
        )..where((row) => row.planId.equals(plan.id.value))).get();
        final previousDependencies = oldEdges
            .map(
              (edge) => PlanStepDependency(
                planId: UuidV4.fromJson(edge.planId),
                prerequisiteStepId: UuidV4.fromJson(edge.prerequisiteStepId),
                dependentStepId: UuidV4.fromJson(edge.dependentStepId),
              ),
            )
            .toList();
        if ((oldPlan.status == MomentPlanStatus.approved ||
                oldPlan.status == MomentPlanStatus.active) &&
            _materialPlanChanged(
              existingRow.payloadJson,
              plan,
              oldSteps,
              incomingSteps,
              previousDependencies,
              dependencies,
            ) &&
            plan.status != MomentPlanStatus.reviewRequired) {
          throw const RepositoryFailure(RepositoryFailureCode.conflict);
        }
      }
      await database
          .into(database.momentPlans)
          .insertOnConflictUpdate(_planCompanion(plan));
      final incomingIds = incomingSteps.map((step) => step.id.value).toSet();
      for (final row in oldSteps.where(
        (row) => !incomingIds.contains(row.id),
      )) {
        await (database.delete(
          database.planSteps,
        )..where((item) => item.id.equals(row.id))).go();
      }
      for (final step in graph.orderedSteps) {
        await database
            .into(database.planSteps)
            .insertOnConflictUpdate(_stepCompanion(step));
        for (final revision in step.scheduleRevisions) {
          final revisionRow =
              await (database.select(database.planStepScheduleRevisions)
                    ..where((row) => row.id.equals(revision.id.value)))
                  .getSingleOrNull();
          if (revisionRow == null) {
            await database
                .into(database.planStepScheduleRevisions)
                .insert(_revisionCompanion(revision));
          } else if (revisionRow.payloadJson !=
              jsonEncode(revision.toCanonicalJson())) {
            throw const RepositoryFailure(RepositoryFailureCode.conflict);
          }
        }
      }
      await (database.delete(
        database.planStepDependencies,
      )..where((row) => row.planId.equals(plan.id.value))).go();
      await database.batch((batch) {
        batch.insertAll(
          database.planStepDependencies,
          graph.dependencies
              .map(
                (edge) => PlanStepDependenciesCompanion.insert(
                  planId: edge.planId.value,
                  prerequisiteStepId: edge.prerequisiteStepId.value,
                  dependentStepId: edge.dependentStepId.value,
                ),
              )
              .toList(growable: false),
        );
      });
    });
  });

  @override
  Future<void> deletePlanAggregate(UuidV4 planId) =>
      _guarded(accessGuard, () async {
        await database.transaction(() async {
          final row = await (database.select(
            database.momentPlans,
          )..where((item) => item.id.equals(planId.value))).getSingleOrNull();
          if (row == null) {
            throw const RepositoryFailure(RepositoryFailureCode.notFound);
          }
          // Plan-step, dependency and schedule-revision rows are exclusively
          // owned and cascade atomically. Recorded-action links use SET NULL,
          // preserving those independent historical records.
          final deleted = await (database.delete(
            database.momentPlans,
          )..where((item) => item.id.equals(planId.value))).go();
          if (deleted != 1) {
            throw const RepositoryFailure(RepositoryFailureCode.conflict);
          }
        });
      });

  @override
  Future<CompleteAndLogResult> completeAndLog(
    CompleteAndLogCommand command,
  ) => _guarded(
    accessGuard,
    () async => database.transaction(() async {
      final previous =
          await (database.select(database.completionIdempotency)..where(
                (row) =>
                    row.idempotencyKey.equals(command.idempotencyKey.value),
              ))
              .getSingleOrNull();
      if (previous != null) {
        await _checkReplay(
          previous,
          operationKind: 'plan_step',
          aggregateId: command.planId.value,
          childId: command.stepId.value,
          action: command.action,
          completedAtMicros: command.completedAt.microsecondsSinceEpoch,
          revisionId: null,
        );
        return CompleteAndLogResult.alreadyApplied;
      }
      final planRow = await (database.select(
        database.momentPlans,
      )..where((row) => row.id.equals(command.planId.value))).getSingleOrNull();
      if (planRow == null) {
        throw const RepositoryFailure(RepositoryFailureCode.notFound);
      }
      final plan = _decodePlanRow(planRow);
      if (plan.status != MomentPlanStatus.active) {
        throw const RepositoryFailure(RepositoryFailureCode.conflict);
      }
      final stepRows = await (database.select(
        database.planSteps,
      )..where((row) => row.planId.equals(command.planId.value))).get();
      final steps = stepRows
          .map(
            (row) => _decode(row.payloadJson, CanonicalDeserializer.planStep),
          )
          .toList();
      final target = steps.where((step) => step.id == command.stepId).toList();
      if (target.length != 1) {
        throw const RepositoryFailure(RepositoryFailureCode.notFound);
      }
      final edges = await dependenciesForPlan(command.planId);
      final graph = PlanDependencyGraph(command.planId, edges, steps: steps);
      if (!graph.canStart(command.stepId, steps)) {
        throw const RepositoryFailure(RepositoryFailureCode.conflict);
      }
      final completed = target.single.complete(
        recordedActionId: command.action.id,
        at: command.completedAt,
      );
      await actions.append(command.action);
      // This cross-domain command has already loaded and validated the active
      // plan, target task and dependency graph above. Update the one canonical
      // task row directly inside this transaction: the general aggregate save
      // intentionally rejects edits to existing task payloads so callers
      // cannot bypass task lifecycle/history guards.
      await database
          .into(database.planSteps)
          .insertOnConflictUpdate(_stepCompanion(completed));
      await database
          .into(database.completionIdempotency)
          .insert(
            CompletionIdempotencyCompanion.insert(
              idempotencyKey: command.idempotencyKey.value,
              operationKind: 'plan_step',
              aggregateId: command.planId.value,
              childId: command.stepId.value,
              actionId: command.action.id.value,
              completedAtMicros: command.completedAt.microsecondsSinceEpoch,
              revisionId: const Value.absent(),
            ),
          );
      return CompleteAndLogResult.applied;
    }),
  );

  @override
  Future<Occasion?> findOccasion(UuidV4 id) => _guarded(accessGuard, () async {
    final row = await (database.select(
      database.occasions,
    )..where((item) => item.id.equals(id.value))).getSingleOrNull();
    return row == null
        ? null
        : _decode(row.payloadJson, CanonicalDeserializer.occasion);
  });

  @override
  Stream<List<Occasion>> watchOccasions() {
    accessGuard.ensureReady();
    return _safeStream(
      accessGuard,
      database.select(database.occasions).watch(),
      (rows) => List.unmodifiable(
        rows.map(
          (row) => _decode(row.payloadJson, CanonicalDeserializer.occasion),
        ),
      ),
    );
  }

  @override
  Future<void> saveOccasion(Occasion occasion) => _guarded(
    accessGuard,
    () async {
      await database.transaction(() async {
        final old = await (database.select(
          database.occasions,
        )..where((row) => row.id.equals(occasion.id.value))).getSingleOrNull();
        await database
            .into(database.occasions)
            .insertOnConflictUpdate(_occasionCompanion(occasion));
        if (old == null ||
            old.payloadJson == jsonEncode(occasion.toCanonicalJson())) {
          return;
        }
        final plans = await database.select(database.momentPlans).get();
        for (final row in plans) {
          final plan = _decodePlanRow(row);
          if (plan.scheduleAnchor.kind == PlanAnchorKind.occasion &&
              plan.scheduleAnchor.occasionId == occasion.id &&
              (plan.status == MomentPlanStatus.approved ||
                  plan.status == MomentPlanStatus.active)) {
            final reviewed = plan.requireReviewForMaterialChange();
            await database
                .into(database.momentPlans)
                .insertOnConflictUpdate(_planCompanion(reviewed));
          }
        }
      });
    },
  );

  @override
  Future<void> deleteOccasion(UuidV4 id) => _guarded(accessGuard, () async {
    final references = await database
        .customSelect(
          '''SELECT (SELECT COUNT(*) FROM moment_plans WHERE occasion_id = ?) +
         (SELECT COUNT(*) FROM reminder_definitions WHERE occasion_id = ?) AS count''',
          variables: [
            Variable.withString(id.value),
            Variable.withString(id.value),
          ],
          readsFrom: {database.momentPlans, database.reminderDefinitions},
        )
        .getSingle();
    if (references.read<int>('count') > 0) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    final count = await (database.delete(
      database.occasions,
    )..where((row) => row.id.equals(id.value))).go();
    if (count == 0) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
  });

  Future<void> _checkReplay(
    CompletionIdempotencyRow previous, {
    required String operationKind,
    required String aggregateId,
    required String childId,
    required RecordedAction action,
    required int completedAtMicros,
    required String? revisionId,
  }) async {
    if (previous.operationKind != operationKind ||
        previous.aggregateId != aggregateId ||
        previous.childId != childId ||
        previous.actionId != action.id.value ||
        previous.completedAtMicros != completedAtMicros ||
        previous.revisionId != revisionId) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    final existing = await actions.findEffectiveForAnyVersionId(action.id);
    if (existing != null &&
        jsonEncode(existing.toJson()) != jsonEncode(action.toJson())) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
  }
}

final class DriftAvailabilityRepository implements AvailabilityRepository {
  DriftAvailabilityRepository(this.database, this.accessGuard);
  final TogetherFoundationDatabase database;
  final RepositoryAccessGuard accessGuard;

  @override
  Future<AvailabilityRepositorySnapshot> loadConfiguration() =>
      _guarded(accessGuard, _load);

  Future<AvailabilityRepositorySnapshot> _load() async {
    final rules = await database.select(database.availabilityRules).get();
    final exceptions = await database
        .select(database.availabilityExceptions)
        .get();
    final commitments = await database.select(database.knownCommitments).get();
    return AvailabilityRepositorySnapshot(
      rules: rules.map(
        (row) =>
            _decode(row.payloadJson, CanonicalDeserializer.availabilityRule),
      ),
      exceptions: exceptions.map(
        (row) => _decode(
          row.payloadJson,
          CanonicalDeserializer.availabilityException,
        ),
      ),
      commitments: commitments.map(
        (row) =>
            _decode(row.payloadJson, CanonicalDeserializer.knownCommitment),
      ),
    );
  }

  @override
  Stream<AvailabilityRepositorySnapshot> watchConfiguration() {
    accessGuard.ensureReady();
    final source = database
        .customSelect(
          'SELECT COUNT(*) AS value FROM availability_rules',
          readsFrom: {
            database.availabilityRules,
            database.availabilityExceptions,
            database.knownCommitments,
          },
        )
        .watch();
    return _safeAsyncStream(accessGuard, source, (_) => _load());
  }

  @override
  Future<void> saveRule(AvailabilityRule rule) =>
      _guarded(accessGuard, () async {
        await database
            .into(database.availabilityRules)
            .insertOnConflictUpdate(
              AvailabilityRulesCompanion.insert(
                id: rule.id.value,
                subjectCode: _subjectCode(rule.subject),
                provenanceCode: _availabilityProvenance(rule.provenance),
                effectiveFrom: Value(rule.effectiveFrom?.toJson()),
                expiresOn: Value(rule.expiresOn?.toJson()),
                payloadJson: jsonEncode(rule.toCanonicalJson()),
              ),
            );
      });

  @override
  Future<void> deleteRule(UuidV4 id) => _guarded(accessGuard, () async {
    final count = await (database.delete(
      database.availabilityRules,
    )..where((row) => row.id.equals(id.value))).go();
    if (count == 0) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
  });

  @override
  Future<void> saveException(AvailabilityException exception) =>
      _guarded(accessGuard, () async {
        await database
            .into(database.availabilityExceptions)
            .insertOnConflictUpdate(
              AvailabilityExceptionsCompanion.insert(
                id: exception.id.value,
                subjectCode: _subjectCode(exception.subject),
                provenanceCode: _availabilityProvenance(exception.provenance),
                date: exception.date.toJson(),
                expiresOn: Value(exception.expiresOn?.toJson()),
                payloadJson: jsonEncode(exception.toCanonicalJson()),
              ),
            );
      });

  @override
  Future<void> deleteException(UuidV4 id) => _guarded(accessGuard, () async {
    final count = await (database.delete(
      database.availabilityExceptions,
    )..where((row) => row.id.equals(id.value))).go();
    if (count == 0) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
  });

  @override
  Future<void> saveCommitment(KnownCommitment commitment) =>
      _guarded(accessGuard, () async {
        await database
            .into(database.knownCommitments)
            .insertOnConflictUpdate(
              KnownCommitmentsCompanion.insert(
                id: commitment.id.value,
                subjectCode: _subjectCode(commitment.subject),
                provenanceCode: _availabilityProvenance(commitment.provenance),
                date: commitment.date.toJson(),
                endDate: Value(commitment.effectiveEndDate.toJson()),
                timeZoneId: commitment.timeZoneId.value,
                expiresOn: Value(commitment.expiresOn?.toJson()),
                payloadJson: jsonEncode(commitment.toCanonicalJson()),
              ),
            );
      });

  @override
  Future<void> deleteCommitment(UuidV4 id) => _guarded(accessGuard, () async {
    final count = await (database.delete(
      database.knownCommitments,
    )..where((row) => row.id.equals(id.value))).go();
    if (count == 0) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
  });
}

final class DriftCalendarSourceRepository implements CalendarSourceRepository {
  DriftCalendarSourceRepository(this.database, this.accessGuard);
  final TogetherFoundationDatabase database;
  final RepositoryAccessGuard accessGuard;

  @override
  Future<CalendarSourceConfiguration?> findById(UuidV4 id) =>
      _guarded(accessGuard, () async {
        final row = await (database.select(
          database.calendarSources,
        )..where((item) => item.id.equals(id.value))).getSingleOrNull();
        return row == null
            ? null
            : _decode(row.payloadJson, CanonicalDeserializer.calendarSource);
      });

  @override
  Stream<List<CalendarSourceConfiguration>> watchAll() {
    accessGuard.ensureReady();
    return _safeStream(
      accessGuard,
      database.select(database.calendarSources).watch(),
      (rows) => List.unmodifiable(
        rows.map(
          (row) =>
              _decode(row.payloadJson, CanonicalDeserializer.calendarSource),
        ),
      ),
    );
  }

  @override
  Future<void> save(CalendarSourceConfiguration source) => _guarded(
    accessGuard,
    () async {
      final byIdentity =
          await (database.select(database.calendarSources)..where(
                (row) =>
                    row.providerId.equals(source.providerId) &
                    row.accountScope.equals(source.accountScope) &
                    row.providerCalendarId.equals(source.providerCalendarId),
              ))
              .getSingleOrNull();
      if (byIdentity != null && byIdentity.id != source.id.value) {
        throw const RepositoryFailure(RepositoryFailureCode.conflict);
      }
      final existing = await (database.select(
        database.calendarSources,
      )..where((row) => row.id.equals(source.id.value))).getSingleOrNull();
      var value = source;
      if (existing != null) {
        final old = _decode(
          existing.payloadJson,
          CanonicalDeserializer.calendarSource,
        );
        final confirmedRediscovery =
            old.state == CalendarSourceState.rediscoveredNeedsReview &&
            source.state == CalendarSourceState.available;
        if (old.state != CalendarSourceState.available &&
            source.state != old.state &&
            source.state != CalendarSourceState.rediscoveredNeedsReview &&
            !confirmedRediscovery) {
          throw const RepositoryFailure(RepositoryFailureCode.conflict);
        }
        if (source.state != CalendarSourceState.available && source.enabled) {
          throw const RepositoryFailure(RepositoryFailureCode.conflict);
        }
        final lastSeen =
            old.lastSeenAt == null ||
                (source.lastSeenAt != null &&
                    source.lastSeenAt!.compareTo(old.lastSeenAt!) > 0)
            ? source.lastSeenAt
            : old.lastSeenAt;
        value = CalendarSourceConfiguration(
          id: source.id,
          providerId: source.providerId,
          accountScope: source.accountScope,
          providerCalendarId: source.providerCalendarId,
          displayName: source.displayName,
          enabled: source.enabled,
          state: source.state,
          lastSeenAt: lastSeen,
        );
      }
      await database
          .into(database.calendarSources)
          .insertOnConflictUpdate(
            CalendarSourcesCompanion.insert(
              id: value.id.value,
              providerId: value.providerId,
              accountScope: value.accountScope,
              providerCalendarId: value.providerCalendarId,
              displayName: value.displayName,
              enabled: value.enabled,
              stateCode: _sourceState(value.state),
              lastSeenAtMicros: Value(value.lastSeenAt?.microsecondsSinceEpoch),
              payloadJson: jsonEncode(value.toCanonicalJson()),
            ),
          );
    },
  );

  @override
  Future<void> markRemoved(UuidV4 id) => _guarded(accessGuard, () async {
    final current = await findById(id);
    if (current == null) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
    await save(current.markRemoved());
  });
}

Future<
  ({
    MomentPlan plan,
    List<PlanStep> steps,
    List<PlanStepDependency> dependencies,
  })
>
_readPlanStepContext(TogetherFoundationDatabase database, UuidV4 planId) async {
  final planRow = await (database.select(
    database.momentPlans,
  )..where((row) => row.id.equals(planId.value))).getSingleOrNull();
  if (planRow == null) {
    throw const RepositoryFailure(RepositoryFailureCode.notFound);
  }
  final plan = _decodePlanRow(planRow);
  final stepRows = await (database.select(
    database.planSteps,
  )..where((row) => row.planId.equals(planId.value))).get();
  final steps = stepRows
      .map((row) => _decode(row.payloadJson, CanonicalDeserializer.planStep))
      .toList(growable: false);
  final edges = await (database.select(
    database.planStepDependencies,
  )..where((row) => row.planId.equals(planId.value))).get();
  final dependencies = edges
      .map(
        (row) => PlanStepDependency(
          planId: UuidV4.fromJson(row.planId),
          prerequisiteStepId: UuidV4.fromJson(row.prerequisiteStepId),
          dependentStepId: UuidV4.fromJson(row.dependentStepId),
        ),
      )
      .toList(growable: false);
  return (plan: plan, steps: steps, dependencies: dependencies);
}

PlanStep _requireTask(List<PlanStep> steps, UuidV4 stepId) {
  final matches = steps.where((item) => item.id == stepId).toList();
  if (matches.length != 1) {
    throw const RepositoryFailure(RepositoryFailureCode.notFound);
  }
  return matches.single;
}

void _requireTaskPlanEditable(MomentPlan plan) {
  if (plan.status != MomentPlanStatus.draft &&
      plan.status != MomentPlanStatus.planned &&
      plan.status != MomentPlanStatus.reviewRequired) {
    throw const RepositoryFailure(RepositoryFailureCode.conflict);
  }
}

void _requireTaskPlanCanChangeStatus(MomentPlan plan) {
  if (plan.status != MomentPlanStatus.draft &&
      plan.status != MomentPlanStatus.planned &&
      plan.status != MomentPlanStatus.approved &&
      plan.status != MomentPlanStatus.active &&
      plan.status != MomentPlanStatus.reviewRequired) {
    throw const RepositoryFailure(RepositoryFailureCode.conflict);
  }
}

bool _editableTask(PlanStep step) =>
    step.status == PlanStepStatus.pending ||
    step.status == PlanStepStatus.inProgress;

bool _taskTimestampIsMonotonic(PlanStep step, UtcInstant at) =>
    (step.createdAt == null || at.compareTo(step.createdAt!) >= 0) &&
    (step.updatedAt == null || at.compareTo(step.updatedAt!) >= 0);

bool _sameTaskHistory(PlanStep left, PlanStep right) {
  if (left.recordedActionId != right.recordedActionId ||
      left.hasCompletionHistory != right.hasCompletionHistory ||
      left.scheduleRevisions.length != right.scheduleRevisions.length) {
    return false;
  }
  for (var index = 0; index < left.scheduleRevisions.length; index++) {
    final a = left.scheduleRevisions[index];
    final b = right.scheduleRevisions[index];
    if (a.id != b.id ||
        a.planId != b.planId ||
        a.stepId != b.stepId ||
        a.sequence != b.sequence ||
        a.date != b.date ||
        a.time != b.time ||
        a.timeZoneId != b.timeZoneId ||
        a.createdAt != b.createdAt ||
        a.reason != b.reason) {
      return false;
    }
  }
  return true;
}

void _validateTaskGraph(
  UuidV4 planId,
  List<PlanStep> steps,
  List<PlanStepDependency> dependencies,
) {
  try {
    PlanDependencyGraph(planId, dependencies, steps: steps);
  } on ArgumentError {
    throw const RepositoryFailure(RepositoryFailureCode.conflict);
  }
}

void _validateTaskReorder(List<PlanStep> current, List<UuidV4> requested) {
  if (requested.length != current.length ||
      requested.toSet().length != requested.length ||
      !requested.toSet().containsAll(current.map((step) => step.id))) {
    throw const RepositoryFailure(RepositoryFailureCode.constraintViolation);
  }
}

MomentPlan _decodePlanRow(MomentPlanRow row) {
  final value = _decode(row.payloadJson, CanonicalDeserializer.momentPlan);
  if (row.specialPlanCategoryCode != value.specialPlanCategory?.code) {
    throw const FormatException('Stored plan category projections disagree.');
  }
  return value;
}

PlanMilestone _decodePlanMilestoneRow(PlanMilestoneRow row) {
  final value = _decode(row.payloadJson, CanonicalDeserializer.planMilestone);
  if (value.id.value != row.id ||
      value.planId.value != row.planId ||
      value.name != row.name ||
      value.targetDate?.toJson() != row.targetDate ||
      value.notes != row.notes ||
      value.status.code != row.statusCode ||
      value.createdAt.microsecondsSinceEpoch != row.createdAtMicros ||
      value.updatedAt.microsecondsSinceEpoch != row.updatedAtMicros) {
    throw const FormatException('Stored milestone projections disagree.');
  }
  return value;
}

PlanBudget _decodePlanBudgetRow(PlanBudgetRow row) {
  final value = _decode(row.payloadJson, CanonicalDeserializer.planBudget);
  final currency = CurrencyCatalog.find(value.currencyCode);
  if (currency == null ||
      row.planId != value.planId.value ||
      row.currencyCode != value.currencyCode ||
      row.minorUnits != currency.minorUnits ||
      row.spendingLimitMinorUnits != value.spendingLimitMinorUnits ||
      row.createdAtMicros != value.createdAt.microsecondsSinceEpoch ||
      row.updatedAtMicros != value.updatedAt.microsecondsSinceEpoch) {
    throw const FormatException('Stored plan budget projections disagree.');
  }
  return value;
}

PlanExpense _decodePlanExpenseRow(PlanExpenseRow row) {
  final value = _decode(row.payloadJson, CanonicalDeserializer.planExpense);
  if (row.id != value.id.value ||
      row.planId != value.planId.value ||
      row.name != value.name ||
      row.categoryCode != value.category.code ||
      row.estimatedAmountMinorUnits != value.estimatedAmountMinorUnits ||
      row.actualAmountMinorUnits != value.actualAmountMinorUnits ||
      row.actualSpendingDate != value.actualSpendingDate?.toJson() ||
      row.notes != value.notes ||
      row.createdAtMicros != value.createdAt.microsecondsSinceEpoch ||
      row.updatedAtMicros != value.updatedAt.microsecondsSinceEpoch) {
    throw const FormatException('Stored plan expense projections disagree.');
  }
  return value;
}

PlanBudgetsCompanion _planBudgetCompanion(PlanBudget value) =>
    PlanBudgetsCompanion.insert(
      planId: value.planId.value,
      currencyCode: value.currencyCode,
      minorUnits: CurrencyCatalog.find(value.currencyCode)!.minorUnits,
      spendingLimitMinorUnits: Value(value.spendingLimitMinorUnits),
      createdAtMicros: value.createdAt.microsecondsSinceEpoch,
      updatedAtMicros: value.updatedAt.microsecondsSinceEpoch,
      payloadJson: jsonEncode(value.toCanonicalJson()),
    );

PlanExpensesCompanion _planExpenseCompanion(PlanExpense value) =>
    PlanExpensesCompanion.insert(
      id: value.id.value,
      planId: value.planId.value,
      name: value.name,
      categoryCode: value.category.code,
      estimatedAmountMinorUnits: Value(value.estimatedAmountMinorUnits),
      actualAmountMinorUnits: Value(value.actualAmountMinorUnits),
      actualSpendingDate: Value(value.actualSpendingDate?.toJson()),
      notes: Value(value.notes),
      createdAtMicros: value.createdAt.microsecondsSinceEpoch,
      updatedAtMicros: value.updatedAt.microsecondsSinceEpoch,
      payloadJson: jsonEncode(value.toCanonicalJson()),
    );

PlanMilestoneEvent _decodePlanMilestoneEventRow(PlanMilestoneEventRow row) {
  final value = _decode(
    row.payloadJson,
    CanonicalDeserializer.planMilestoneEvent,
  );
  if (value.id.value != row.id ||
      value.milestoneId.value != row.milestoneId ||
      value.sequence != row.sequence ||
      value.type.code != row.typeCode ||
      value.occurredAt.microsecondsSinceEpoch != row.occurredAtMicros) {
    throw const FormatException('Stored milestone event projections disagree.');
  }
  return value;
}

PlanMilestonesCompanion _planMilestoneCompanion(PlanMilestone value) =>
    PlanMilestonesCompanion.insert(
      id: value.id.value,
      planId: value.planId.value,
      name: value.name,
      targetDate: Value(value.targetDate?.toJson()),
      notes: Value(value.notes),
      statusCode: value.status.code,
      createdAtMicros: value.createdAt.microsecondsSinceEpoch,
      updatedAtMicros: value.updatedAt.microsecondsSinceEpoch,
      payloadJson: jsonEncode(value.toCanonicalJson()),
    );

PlanMilestoneEventsCompanion _planMilestoneEventCompanion(
  PlanMilestoneEvent value,
) => PlanMilestoneEventsCompanion.insert(
  id: value.id.value,
  milestoneId: value.milestoneId.value,
  sequence: value.sequence,
  typeCode: value.type.code,
  occurredAtMicros: value.occurredAt.microsecondsSinceEpoch,
  payloadJson: jsonEncode(value.toCanonicalJson()),
);

void _ensureMilestoneMutationAllowed(
  MomentPlan plan, {
  bool allowActive = false,
}) {
  if (plan.planType != PlanType.special) {
    throw const RepositoryFailure(RepositoryFailureCode.conflict);
  }
  if (plan.status == MomentPlanStatus.completed ||
      plan.status == MomentPlanStatus.cancelled ||
      plan.status == MomentPlanStatus.proposed ||
      plan.status == MomentPlanStatus.awaitingApproval ||
      (!allowActive &&
          (plan.status == MomentPlanStatus.approved ||
              plan.status == MomentPlanStatus.active))) {
    throw const RepositoryFailure(RepositoryFailureCode.conflict);
  }
}

void _ensureBudgetMutationAllowed(MomentPlan plan) {
  if (plan.planType != PlanType.special ||
      plan.status == MomentPlanStatus.completed ||
      plan.status == MomentPlanStatus.cancelled ||
      plan.status == MomentPlanStatus.proposed ||
      plan.status == MomentPlanStatus.awaitingApproval ||
      plan.status == MomentPlanStatus.approved) {
    throw const RepositoryFailure(RepositoryFailureCode.conflict);
  }
}

void _validatePlanMilestoneHistory(
  PlanMilestone milestone,
  List<PlanMilestoneEvent> events,
) {
  var status = PlanMilestoneStatus.upcoming;
  var sequence = 0;
  UtcInstant? lastTime;
  for (final event in events) {
    if (event.milestoneId != milestone.id ||
        event.sequence != ++sequence ||
        (lastTime != null && event.occurredAt.compareTo(lastTime) < 0)) {
      throw const RepositoryFailure(RepositoryFailureCode.integrityFailure);
    }
    final expected = status == PlanMilestoneStatus.upcoming
        ? PlanMilestoneEventType.reached
        : PlanMilestoneEventType.reopened;
    if (event.type != expected) {
      throw const RepositoryFailure(RepositoryFailureCode.integrityFailure);
    }
    status = event.type == PlanMilestoneEventType.reached
        ? PlanMilestoneStatus.reached
        : PlanMilestoneStatus.upcoming;
    lastTime = event.occurredAt;
  }
  if (milestone.status != status ||
      (lastTime != null && milestone.updatedAt.compareTo(lastTime) < 0)) {
    throw const RepositoryFailure(RepositoryFailureCode.integrityFailure);
  }
}

MomentPlansCompanion _planCompanion(MomentPlan value) =>
    MomentPlansCompanion.insert(
      id: value.id.value,
      title: value.title,
      statusCode: _planStatus(value.status),
      planTypeCode: Value(value.planType?.code),
      specialPlanCategoryCode: Value(value.specialPlanCategory?.code),
      anchorKindCode: value.scheduleAnchor.toCanonicalJson()['kind']! as String,
      anchorDate: Value(value.scheduleAnchor.date?.toJson()),
      anchorTime: Value(value.scheduleAnchor.time?.toJson()),
      anchorTimeZoneId: Value(value.scheduleAnchor.timeZoneId?.value),
      occasionId: Value(value.scheduleAnchor.occasionId?.value),
      createdAtMicros: value.createdAt.microsecondsSinceEpoch,
      modifiedAtMicros: value.modifiedAt.microsecondsSinceEpoch,
      payloadJson: jsonEncode(value.toCanonicalJson()),
    );

PlanStepsCompanion _stepCompanion(PlanStep value) => PlanStepsCompanion.insert(
  id: value.id.value,
  planId: value.planId.value,
  title: value.title,
  sequence: value.sequence,
  isRequired: value.isRequired,
  statusCode: _stepStatus(value.status),
  requiredSkipApproved: value.requiredSkipApproved,
  relativeOffsetMinutes: Value(value.relativeOffsetMinutes),
  recordedActionId: Value(value.recordedActionId?.value),
  payloadJson: jsonEncode(value.toCanonicalJson()),
);

PlanStepScheduleRevisionsCompanion _revisionCompanion(
  PlanStepScheduleRevision value,
) => PlanStepScheduleRevisionsCompanion.insert(
  id: value.id.value,
  planId: value.planId.value,
  stepId: value.stepId.value,
  sequence: value.sequence,
  payloadJson: jsonEncode(value.toCanonicalJson()),
);

OccasionsCompanion _occasionCompanion(Occasion value) {
  final reference = value.externalReference;
  return OccasionsCompanion.insert(
    id: value.id.value,
    title: value.title,
    date: value.date.toJson(),
    originCode: value.toCanonicalJson()['origin']! as String,
    time: Value(value.time?.toJson()),
    timeZoneId: Value(value.timeZoneId?.value),
    sourceId: Value(reference?.sourceId.value),
    externalStableKey: Value(reference?.stableKey),
    payloadJson: jsonEncode(value.toCanonicalJson()),
  );
}

ReminderDefinitionsCompanion _reminderCompanion(ReminderDefinition value) {
  final occasionId = value.trigger is EventReminderTrigger
      ? (value.trigger as EventReminderTrigger).occasionId.value
      : null;
  return ReminderDefinitionsCompanion.insert(
    id: value.id.value,
    title: value.title,
    strategyCode: value.trigger.strategyCode,
    recurrenceCode: _recurrenceCode(value.recurrence.frequency),
    recurrenceAnchorDate: value.recurrence.anchorDate.toJson(),
    enabled: value.enabled,
    occasionId: Value(occasionId),
    createdAtMicros: value.createdAt.microsecondsSinceEpoch,
    modifiedAtMicros: value.modifiedAt.microsecondsSinceEpoch,
    payloadJson: jsonEncode(value.toCanonicalJson()),
  );
}

T _decode<T>(String json, T Function(Map<String, Object?>) decode) {
  final value = jsonDecode(json);
  if (value is! Map) {
    throw const FormatException('Stored payload is not an object.');
  }
  return decode(value.map((key, item) => MapEntry(key as String, item)));
}

Future<T> _guarded<T>(
  RepositoryAccessGuard guard,
  Future<T> Function() action,
) async {
  guard.ensureReady();
  try {
    return await action();
  } on RepositoryFailure {
    rethrow;
  } on SqliteException catch (error) {
    throw _classifySqlite(error);
  } on FormatException {
    throw const RepositoryFailure(RepositoryFailureCode.integrityFailure);
  } on TypeError {
    throw const RepositoryFailure(RepositoryFailureCode.integrityFailure);
  } on ArgumentError {
    throw const RepositoryFailure(RepositoryFailureCode.integrityFailure);
  } on StateError {
    throw const RepositoryFailure(RepositoryFailureCode.conflict);
  } on Object {
    throw const RepositoryFailure(RepositoryFailureCode.storageNotReady);
  }
}

Stream<R> _safeStream<S, R>(
  RepositoryAccessGuard guard,
  Stream<S> source,
  R Function(S) map,
) => source.transform(
  StreamTransformer<S, R>.fromHandlers(
    handleData: (value, sink) {
      try {
        guard.ensureReady();
        sink.add(map(value));
      } on Object catch (error, stack) {
        sink.addError(_safeError(error), stack);
      }
    },
    handleError: (error, stack, sink) =>
        sink.addError(_safeError(error), stack),
  ),
);

Stream<R> _safeAsyncStream<S, R>(
  RepositoryAccessGuard guard,
  Stream<S> source,
  Future<R> Function(S) map,
) async* {
  try {
    await for (final value in source) {
      guard.ensureReady();
      yield await map(value);
    }
  } on Object catch (error) {
    throw _safeError(error);
  }
}

Object _safeError(Object error) => error is RepositoryFailure
    ? error
    : error is SqliteException
    ? _classifySqlite(error)
    : error is ArgumentError || error is FormatException || error is TypeError
    ? const RepositoryFailure(RepositoryFailureCode.integrityFailure)
    : const RepositoryFailure(RepositoryFailureCode.storageNotReady);

RepositoryFailure _classifySqlite(SqliteException error) =>
    switch (error.resultCode) {
      19 => const RepositoryFailure(RepositoryFailureCode.constraintViolation),
      5 || 6 => const RepositoryFailure(
        RepositoryFailureCode.temporarilyUnavailable,
      ),
      11 ||
      26 => const RepositoryFailure(RepositoryFailureCode.integrityFailure),
      _ => const RepositoryFailure(RepositoryFailureCode.storageNotReady),
    };

String _recurrenceCode(ReminderRecurrenceFrequency value) => switch (value) {
  ReminderRecurrenceFrequency.once => 'once',
  ReminderRecurrenceFrequency.daily => 'daily',
  ReminderRecurrenceFrequency.weekly => 'weekly',
  ReminderRecurrenceFrequency.monthly => 'monthly',
};

String _deliveryCode(ReminderDeliveryState value) => switch (value) {
  ReminderDeliveryState.pending => 'pending',
  ReminderDeliveryState.scheduled => 'scheduled',
  ReminderDeliveryState.delivered => 'delivered',
  ReminderDeliveryState.cancelled => 'cancelled',
  ReminderDeliveryState.failed => 'failed',
};

String _outcomeCode(ReminderOutcome value) => switch (value) {
  ReminderOutcome.unknown => 'unknown',
  ReminderOutcome.pending => 'pending',
  ReminderOutcome.followedThrough => 'followed_through',
  ReminderOutcome.notFollowedThrough => 'not_followed_through',
  ReminderOutcome.dismissed => 'dismissed',
};

String _planStatus(MomentPlanStatus value) => switch (value) {
  MomentPlanStatus.draft => 'draft',
  MomentPlanStatus.planned => 'planned',
  MomentPlanStatus.proposed => 'proposed',
  MomentPlanStatus.awaitingApproval => 'awaiting_approval',
  MomentPlanStatus.approved => 'approved',
  MomentPlanStatus.active => 'active',
  MomentPlanStatus.reviewRequired => 'review_required',
  MomentPlanStatus.completed => 'completed',
  MomentPlanStatus.cancelled => 'cancelled',
};

String _stepStatus(PlanStepStatus value) => switch (value) {
  PlanStepStatus.pending => 'pending',
  PlanStepStatus.inProgress => 'in_progress',
  PlanStepStatus.completed => 'completed',
  PlanStepStatus.skipped => 'skipped',
  PlanStepStatus.cancelled => 'cancelled',
};

String _subjectCode(AvailabilitySubject value) => switch (value) {
  AvailabilitySubject.user => 'user',
  AvailabilitySubject.partner => 'partner',
};

String _availabilityProvenance(AvailabilityProvenance value) => switch (value) {
  AvailabilityProvenance.userEntered => 'user_entered',
  AvailabilityProvenance.partnerSharedManually => 'partner_shared_manually',
  AvailabilityProvenance.unknownLegacy => 'unknown_legacy',
};

String _sourceState(CalendarSourceState value) => switch (value) {
  CalendarSourceState.available => 'available',
  CalendarSourceState.missing => 'missing',
  CalendarSourceState.removed => 'removed',
  CalendarSourceState.permissionRevoked => 'permission_revoked',
  CalendarSourceState.rediscoveredNeedsReview => 'rediscovered_needs_review',
};

void _validatePlanTransition(MomentPlan old, MomentPlan next) {
  if (old.status == next.status) return;
  final allowed = switch (old.status) {
    MomentPlanStatus.draft => {
      MomentPlanStatus.planned,
      MomentPlanStatus.proposed,
      MomentPlanStatus.awaitingApproval,
      MomentPlanStatus.cancelled,
    },
    MomentPlanStatus.proposed => {
      MomentPlanStatus.awaitingApproval,
      MomentPlanStatus.approved,
      MomentPlanStatus.cancelled,
    },
    MomentPlanStatus.awaitingApproval => {
      MomentPlanStatus.approved,
      MomentPlanStatus.cancelled,
    },
    MomentPlanStatus.approved => {
      MomentPlanStatus.active,
      MomentPlanStatus.reviewRequired,
      MomentPlanStatus.cancelled,
    },
    MomentPlanStatus.active => {
      MomentPlanStatus.reviewRequired,
      MomentPlanStatus.completed,
      MomentPlanStatus.cancelled,
    },
    MomentPlanStatus.reviewRequired => {
      MomentPlanStatus.approved,
      MomentPlanStatus.cancelled,
    },
    MomentPlanStatus.planned => {
      MomentPlanStatus.active,
      MomentPlanStatus.cancelled,
    },
    MomentPlanStatus.completed ||
    MomentPlanStatus.cancelled => {MomentPlanStatus.planned},
  };
  if (!allowed.contains(next.status)) {
    throw const RepositoryFailure(RepositoryFailureCode.conflict);
  }
}

bool _materialPlanChanged(
  String oldJson,
  MomentPlan next,
  List<PlanStepRow> oldStepRows,
  List<PlanStep> nextSteps,
  List<PlanStepDependency> oldDependencies,
  List<PlanStepDependency> nextDependencies,
) {
  final old = jsonDecode(oldJson) as Map<String, Object?>;
  final candidate = next.toCanonicalJson();
  for (final field in ['title', 'description', 'scheduleAnchor']) {
    if (jsonEncode(old[field]) != jsonEncode(candidate[field])) return true;
  }
  final oldById = {
    for (final row in oldStepRows)
      row.id: _decode(row.payloadJson, CanonicalDeserializer.planStep),
  };
  for (final step in nextSteps) {
    final before = oldById[step.id.value];
    if (before == null) return true;
    if (before.title != step.title ||
        before.notes != step.notes ||
        before.priority != step.priority ||
        before.deadline != step.deadline ||
        before.sequence != step.sequence ||
        before.isRequired != step.isRequired ||
        before.relativeOffsetMinutes != step.relativeOffsetMinutes ||
        jsonEncode(
              before.scheduleRevisions
                  .map((value) => value.toCanonicalJson())
                  .toList(),
            ) !=
            jsonEncode(
              step.scheduleRevisions
                  .map((value) => value.toCanonicalJson())
                  .toList(),
            )) {
      return true;
    }
  }
  if (nextSteps.length != oldById.length) return true;
  String edgeKey(PlanStepDependency edge) =>
      '${edge.prerequisiteStepId.value}|${edge.dependentStepId.value}';
  final beforeEdges = oldDependencies.map(edgeKey).toSet();
  final afterEdges = nextDependencies.map(edgeKey).toSet();
  return beforeEdges.length != afterEdges.length ||
      !beforeEdges.containsAll(afterEdges);
}
