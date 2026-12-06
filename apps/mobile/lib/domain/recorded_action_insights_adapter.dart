import 'insights_models.dart';
import 'recorded_actions.dart';

/// Adapts one canonical effective action to the existing Insights calculator.
/// Callers must supply effective versions only; corrections are not records
/// of additional actions.
InsightActionRecord insightRecordForAction(RecordedAction action) =>
    InsightActionRecord(
      id: action.id.value,
      occurredAt: action.occurredAt.toDateTime(),
      originalLocalDate: action.originalLocalDate,
      category: insightsCategoryFor(action.categoryCode),
      origin: switch (action.origin) {
        RecordedActionOrigin.selfInitiated => InsightActionOrigin.selfInitiated,
        RecordedActionOrigin.suggested => InsightActionOrigin.suggested,
        RecordedActionOrigin.reminder => InsightActionOrigin.reminder,
        RecordedActionOrigin.planned || RecordedActionOrigin.unknown => null,
      },
    );
