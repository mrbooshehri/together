import '../../domain/value_types.dart' show ActivityCategoryCode;

/// Care presentation inventory values and calculations, independent of Flutter.
enum InventoryCategory { period, comfort, food, medication, other }

enum StockStatus { sufficient, low, out, unknown }

enum ExpiryStatus { none, valid, soon, expired }

extension InventoryCategoryLabel on InventoryCategory {
  String get label => switch (this) {
    InventoryCategory.period => 'Period supplies',
    InventoryCategory.comfort => 'Comfort supplies',
    InventoryCategory.food => 'Food and snacks',
    InventoryCategory.medication => 'Medication',
    InventoryCategory.other => 'Other',
  };
}

class InventoryItem {
  const InventoryItem({
    required this.id,
    required this.name,
    required this.category,
    required this.quantity,
    required this.minimum,
    required this.unit,
    this.brand,
    this.expiry,
    this.checked,
    this.notes,
    this.createdAt,
    this.modifiedAt,
    this.canonicalCategoryCode,
  });
  final String id, name, unit;
  final InventoryCategory category;
  final int? quantity;
  final int minimum;
  final String? brand, notes;
  final DateTime? expiry, checked;

  /// Present for canonical repository values and newly entered items.
  /// Older in-memory examples may not have these instants and are never
  /// silently converted to persisted records.
  final DateTime? createdAt, modifiedAt;
  final ActivityCategoryCode? canonicalCategoryCode;

  InventoryItem copyWith({
    String? name,
    InventoryCategory? category,
    int? quantity,
    bool clearQuantity = false,
    int? minimum,
    String? unit,
    String? brand,
    DateTime? expiry,
    bool clearExpiry = false,
    DateTime? checked,
    String? notes,
    DateTime? createdAt,
    DateTime? modifiedAt,
    ActivityCategoryCode? canonicalCategoryCode,
  }) => InventoryItem(
    id: id,
    name: name ?? this.name,
    category: category ?? this.category,
    quantity: clearQuantity ? null : quantity ?? this.quantity,
    minimum: minimum ?? this.minimum,
    unit: unit ?? this.unit,
    brand: brand ?? this.brand,
    expiry: clearExpiry ? null : expiry ?? this.expiry,
    checked: checked ?? this.checked,
    notes: notes ?? this.notes,
    createdAt: createdAt ?? this.createdAt,
    modifiedAt: modifiedAt ?? this.modifiedAt,
    canonicalCategoryCode: canonicalCategoryCode ?? this.canonicalCategoryCode,
  );

  StockStatus get stock => quantity == null
      ? StockStatus.unknown
      : quantity == 0
      ? StockStatus.out
      : quantity! < minimum
      ? StockStatus.low
      : StockStatus.sufficient;
  ExpiryStatus expiryStatus(DateTime now, {int soonDays = 30}) {
    if (expiry == null) return ExpiryStatus.none;
    final today = DateTime.utc(now.year, now.month, now.day);
    final date = DateTime.utc(expiry!.year, expiry!.month, expiry!.day);
    final days = date.difference(today).inDays;
    return days < 0
        ? ExpiryStatus.expired
        : days <= soonDays
        ? ExpiryStatus.soon
        : ExpiryStatus.valid;
  }

  bool usable(DateTime now) =>
      stock == StockStatus.sufficient &&
      expiryStatus(now) != ExpiryStatus.expired;
}

class InventorySummary {
  InventorySummary(List<InventoryItem> items, DateTime now)
    : total = items.length,
      restock = items
          .where(
            (i) => i.stock == StockStatus.low || i.stock == StockStatus.out,
          )
          .length,
      expired = items
          .where((item) => item.expiryStatus(now) == ExpiryStatus.expired)
          .length,
      expiringSoon = items
          .where((item) => item.expiryStatus(now) == ExpiryStatus.soon)
          .length,
      unknownQuantity = items
          .where((item) => item.stock == StockStatus.unknown)
          .length,
      reviewCount = items
          .where(
            (item) =>
                item.stock != StockStatus.sufficient ||
                item.expiryStatus(now) == ExpiryStatus.soon ||
                item.expiryStatus(now) == ExpiryStatus.expired,
          )
          .length,
      sufficient = items.where((i) => i.usable(now)).length;

  final int total;
  final int restock;
  final int expired;
  final int expiringSoon;
  final int unknownQuantity;
  final int reviewCount;
  final int sufficient;

  String get reviewSummary {
    if (total == 0) return 'No supplies tracked yet.';
    if (reviewCount == 0) return 'Recorded supplies meet their thresholds.';
    final issues = <String>[
      if (expired > 0) '$expired expired',
      if (expiringSoon > 0) '$expiringSoon expiring within 30 days',
      if (restock > 0) '$restock low or out of stock',
      if (unknownQuantity > 0) '$unknownQuantity with unknown quantity',
    ];
    return issues.join(' · ');
  }

  String get headline => total == 0
      ? 'No supplies tracked yet.'
      : restock == 1
      ? '1 item to restock'
      : restock > 1
      ? '$restock items to restock'
      : expired == 1
      ? '1 item has expired'
      : expired > 1
      ? '$expired items have expired'
      : expiringSoon == 1
      ? '1 item expires soon'
      : expiringSoon > 1
      ? '$expiringSoon items expire soon'
      : unknownQuantity == 1
      ? '1 item needs a quantity check'
      : unknownQuantity > 1
      ? '$unknownQuantity items need quantity checks'
      : sufficient == total
      ? 'All stocked up.'
      : 'Some items need checking.';
}

List<InventoryItem> exampleInventory(DateTime now) {
  final date = DateTime(now.year, now.month, now.day);
  return [
    const InventoryItem(
      id: 'demo-pads',
      name: 'Period supplies',
      category: InventoryCategory.period,
      quantity: 8,
      minimum: 4,
      unit: 'items',
      brand: 'Example brand',
    ),
    const InventoryItem(
      id: 'demo-tea',
      name: 'Favorite tea',
      category: InventoryCategory.food,
      quantity: 1,
      minimum: 3,
      unit: 'packs',
    ),
    const InventoryItem(
      id: 'demo-comfort',
      name: 'Comfort supplies',
      category: InventoryCategory.comfort,
      quantity: 0,
      minimum: 1,
      unit: 'items',
    ),
    const InventoryItem(
      id: 'demo-other',
      name: 'Extra essentials',
      category: InventoryCategory.other,
      quantity: null,
      minimum: 1,
      unit: 'items',
    ),
    InventoryItem(
      id: 'demo-soon',
      name: 'Example snack',
      category: InventoryCategory.food,
      quantity: 2,
      minimum: 1,
      unit: 'packs',
      expiry: date.add(const Duration(days: 10)),
    ),
    InventoryItem(
      id: 'demo-expired',
      name: 'Example medication',
      category: InventoryCategory.medication,
      quantity: 1,
      minimum: 1,
      unit: 'items',
      expiry: date.subtract(const Duration(days: 1)),
    ),
  ];
}
