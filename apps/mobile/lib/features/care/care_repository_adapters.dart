import '../../domain/canonical_care_models.dart' as canonical_preferences;
import '../../domain/inventory_item.dart' as canonical_inventory;
import '../../domain/repository_contracts.dart';
import '../../domain/value_types.dart';
import 'care_inventory.dart' as care_inventory;
import 'care_preferences_model.dart' as care_preferences;

/// Maps canonical shared preferences to the existing Care presentation value.
/// Unrecognized category/context codes remain attached for an unchanged edit.
care_preferences.CarePreference preferenceForCare(
  canonical_preferences.PartnerPreference value,
) {
  final recognizedContexts = <care_preferences.PreferenceContext>{};
  final otherContexts = <ActivityContextCode>{};
  for (final code in value.contextCodes) {
    final mapped = switch (code.value) {
      'care.any_time' => care_preferences.PreferenceContext.anyTime,
      'care.everyday' => care_preferences.PreferenceContext.everyday,
      'care.period_preparation' =>
        care_preferences.PreferenceContext.preparation,
      'care.recorded_period' =>
        care_preferences.PreferenceContext.recordedPeriod,
      _ => null,
    };
    if (mapped == null) {
      otherContexts.add(code);
    } else {
      recognizedContexts.add(mapped);
    }
  }
  final orderedContexts = recognizedContexts.toList()
    ..sort((a, b) => a.index.compareTo(b.index));
  final category = switch (value.categoryCode.value) {
    'preference.food' => care_preferences.PreferenceCategory.food,
    'preference.comfort' => care_preferences.PreferenceCategory.comfort,
    'preference.practical' => care_preferences.PreferenceCategory.practical,
    'preference.boundaries' => care_preferences.PreferenceCategory.boundaries,
    _ => care_preferences.PreferenceCategory.practical,
  };
  return care_preferences.CarePreference(
    id: value.id.value,
    title: value.title,
    category: category,
    canonicalCategoryCode: value.categoryCode,
    type: switch (value.type) {
      canonical_preferences.PartnerPreferenceType.like =>
        care_preferences.PreferenceType.like,
      canonical_preferences.PartnerPreferenceType.dislike =>
        care_preferences.PreferenceType.dislike,
      canonical_preferences.PartnerPreferenceType.boundary =>
        care_preferences.PreferenceType.boundary,
    },
    context:
        orderedContexts.firstOrNull ??
        care_preferences.PreferenceContext.anyTime,
    contexts: recognizedContexts,
    otherContextCodes: otherContexts,
    duration: value.expiresOn == null
        ? care_preferences.PreferenceDuration.untilChanged
        : care_preferences.PreferenceDuration.temporary,
    expiresOn: value.expiresOn == null
        ? null
        : DateTime(
            value.expiresOn!.year,
            value.expiresOn!.month,
            value.expiresOn!.day,
          ),
    notes: value.notes,
    authoredBy: value.authoredBy,
    provenance: value.provenance,
    createdAt: value.createdAt.toDateTime().toLocal(),
    updatedAt: value.modifiedAt.toDateTime().toLocal(),
  );
}

canonical_preferences.PartnerPreference preferenceToCanonical(
  care_preferences.CarePreference value,
) {
  final category =
      value.canonicalCategoryCode ??
      ActivityCategoryCode(
        'preference.${switch (value.category) {
          care_preferences.PreferenceCategory.food => 'food',
          care_preferences.PreferenceCategory.comfort => 'comfort',
          care_preferences.PreferenceCategory.practical => 'practical',
          care_preferences.PreferenceCategory.boundaries => 'boundaries',
        }}',
      );
  final contexts = <ActivityContextCode>{...value.otherContextCodes};
  for (final context in value.contexts) {
    contexts.add(switch (context) {
      care_preferences.PreferenceContext.everyday =>
        ActivityContextCode.everydayCare,
      care_preferences.PreferenceContext.preparation =>
        ActivityContextCode.periodPreparation,
      care_preferences.PreferenceContext.recordedPeriod =>
        ActivityContextCode.duringRecordedPeriod,
      care_preferences.PreferenceContext.anyTime => ActivityContextCode.anyTime,
    });
  }
  if (contexts.isEmpty) {
    contexts.add(switch (value.context) {
      care_preferences.PreferenceContext.everyday =>
        ActivityContextCode.everydayCare,
      care_preferences.PreferenceContext.preparation =>
        ActivityContextCode.periodPreparation,
      care_preferences.PreferenceContext.recordedPeriod =>
        ActivityContextCode.duringRecordedPeriod,
      care_preferences.PreferenceContext.anyTime => ActivityContextCode.anyTime,
    });
  }
  return canonical_preferences.PartnerPreference(
    id: _requiredUuid(value.id),
    title: value.title,
    type: switch (value.type) {
      care_preferences.PreferenceType.like =>
        canonical_preferences.PartnerPreferenceType.like,
      care_preferences.PreferenceType.dislike =>
        canonical_preferences.PartnerPreferenceType.dislike,
      care_preferences.PreferenceType.boundary =>
        canonical_preferences.PartnerPreferenceType.boundary,
    },
    categoryCode: category,
    contextCodes: contexts,
    authoredBy: value.authoredBy,
    provenance: value.provenance,
    createdAt: UtcInstant.fromDateTime(value.createdAt),
    modifiedAt: UtcInstant.fromDateTime(value.updatedAt),
    notes: value.notes,
    expiresOn: value.expiresOn == null
        ? null
        : LocalDate(
            value.expiresOn!.year,
            value.expiresOn!.month,
            value.expiresOn!.day,
          ),
  );
}

care_inventory.InventoryItem inventoryForCare(
  canonical_inventory.InventoryItem value,
) {
  final category = switch (value.categoryCode.value) {
    'care.inventory.period' => care_inventory.InventoryCategory.period,
    'care.inventory.comfort' => care_inventory.InventoryCategory.comfort,
    'care.inventory.food' => care_inventory.InventoryCategory.food,
    'care.inventory.medication' => care_inventory.InventoryCategory.medication,
    _ => care_inventory.InventoryCategory.other,
  };
  return care_inventory.InventoryItem(
    id: value.id.value,
    name: value.name,
    category: category,
    canonicalCategoryCode: value.categoryCode,
    quantity: value.quantity,
    minimum: value.minimumQuantity,
    unit: value.unitCode,
    brand: value.brand,
    expiry: value.expiryDate == null
        ? null
        : DateTime(
            value.expiryDate!.year,
            value.expiryDate!.month,
            value.expiryDate!.day,
          ),
    checked: value.lastCheckedAt?.toDateTime().toLocal(),
    notes: value.notes,
    createdAt: value.createdAt.toDateTime().toLocal(),
    modifiedAt: value.modifiedAt.toDateTime().toLocal(),
  );
}

canonical_inventory.InventoryItem inventoryToCanonical(
  care_inventory.InventoryItem value, {
  required UtcInstant modifiedAt,
}) {
  final createdAt = value.createdAt;
  if (createdAt == null) {
    throw const RepositoryFailure(RepositoryFailureCode.unsupportedOperation);
  }
  final category =
      value.canonicalCategoryCode ??
      ActivityCategoryCode(
        'care.inventory.${switch (value.category) {
          care_inventory.InventoryCategory.period => 'period',
          care_inventory.InventoryCategory.comfort => 'comfort',
          care_inventory.InventoryCategory.food => 'food',
          care_inventory.InventoryCategory.medication => 'medication',
          care_inventory.InventoryCategory.other => 'other',
        }}',
      );
  return canonical_inventory.InventoryItem(
    id: _requiredUuid(value.id),
    name: value.name,
    categoryCode: category,
    quantity: value.quantity,
    minimumQuantity: value.minimum,
    unitCode: value.unit,
    brand: value.brand,
    notes: value.notes,
    expiryDate: value.expiry == null
        ? null
        : LocalDate(value.expiry!.year, value.expiry!.month, value.expiry!.day),
    lastCheckedAt: value.checked == null
        ? null
        : UtcInstant.fromDateTime(value.checked!),
    createdAt: UtcInstant.fromDateTime(createdAt),
    modifiedAt: modifiedAt,
  );
}

UuidV4 _requiredUuid(String value) {
  try {
    return UuidV4.parse(value);
  } on FormatException {
    throw const RepositoryFailure(RepositoryFailureCode.unsupportedOperation);
  }
}
