import 'canonical_care_models.dart';
import 'planning_models.dart';
import 'recorded_actions.dart';
import 'reminder_models.dart';

/// Explicit cross-entity checks for import and future repository boundaries.
/// These checks do not imply database foreign keys or transaction guarantees.
abstract final class CanonicalRelationshipValidation {
  static void plan({
    required MomentPlan plan,
    Iterable<Occasion> occasions = const [],
    PlanDependencyGraph? graph,
  }) {
    final occasionIds = occasions.map((item) => item.id).toSet();
    if (plan.scheduleAnchor.kind == PlanAnchorKind.occasion &&
        !occasionIds.contains(plan.scheduleAnchor.occasionId)) {
      throw ArgumentError('An occasion-anchored plan requires its occasion.');
    }
    if (graph != null && graph.planId != plan.id) {
      throw ArgumentError('Plan dependency graph belongs to another plan.');
    }
  }

  static void reminder({
    required ReminderDefinition definition,
    Iterable<ReminderOccurrence> occurrences = const [],
    Iterable<Occasion> occasions = const [],
  }) {
    final seen = <String>{};
    final stageIds = definition.trigger is EventReminderTrigger
        ? (definition.trigger as EventReminderTrigger).stages
              .map((stage) => stage.id)
              .toSet()
        : const <String>{};
    if (definition.enabled && definition.trigger is EventReminderTrigger) {
      final occasionId =
          (definition.trigger as EventReminderTrigger).occasionId;
      if (!occasions.any((occasion) => occasion.id == occasionId)) {
        throw ArgumentError('An enabled event reminder requires its occasion.');
      }
    }
    for (final occurrence in occurrences) {
      if (occurrence.reminderId != definition.id) {
        throw ArgumentError(
          'Reminder occurrence belongs to another definition.',
        );
      }
      if (!seen.add(occurrence.logicalIdentity)) {
        throw ArgumentError(
          'Reminder logical occurrence identity is duplicated.',
        );
      }
      if (stageIds.isNotEmpty && !stageIds.contains(occurrence.stageId)) {
        throw ArgumentError(
          'Event occurrence references an unknown trigger stage.',
        );
      }
    }
  }

  static void actionReferences({
    required Iterable<RecordedAction> actions,
    Iterable<PlanStep> planSteps = const [],
    Iterable<ReminderOccurrence> reminderOccurrences = const [],
  }) {
    final stepIds = planSteps.map((step) => step.id).toSet();
    final occurrenceIds = reminderOccurrences.map((item) => item.id).toSet();
    for (final action in actions) {
      if (action.planStepId != null && !stepIds.contains(action.planStepId)) {
        throw ArgumentError('Action references an unavailable plan step.');
      }
      if (action.reminderOccurrenceId != null &&
          !occurrenceIds.contains(action.reminderOccurrenceId)) {
        throw ArgumentError(
          'Action references an unavailable reminder occurrence.',
        );
      }
    }
  }

  static void consentReferences({
    required Iterable<CycleRecord> records,
    required CycleConsentHistory consentHistory,
  }) {
    for (final record in records) {
      final consentId = record.consentEventId;
      if (consentId == null) continue; // Explicitly unverified legacy record.
      if (!record.wasRecordedUnder(consentHistory)) {
        throw ArgumentError(
          'Cycle record references a grant that was not active at creation.',
        );
      }
    }
  }
}
