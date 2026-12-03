import 'value_types.dart';

enum InventoryStockStatus { unknown, sufficient, low, out }

/// Canonical inventory value. A null quantity means not counted; zero is a
/// known empty stock level. This value does not replace the current Care UI
/// session model during C.2.
final class InventoryItem {
  InventoryItem({
    required this.id,
    required String name,
    required this.categoryCode,
    required this.quantity,
    required this.minimumQuantity,
    required String unitCode,
    required this.createdAt,
    required this.modifiedAt,
    String? brand,
    String? notes,
    this.expiryDate,
    this.lastCheckedAt,
  }) : name = _required(name, 'name'),
       unitCode = _required(unitCode, 'unitCode'),
       brand = _optional(brand),
       notes = _optional(notes) {
    if (quantity != null && quantity! < 0) {
      throw ArgumentError.value(quantity, 'quantity');
    }
    if (minimumQuantity < 0) {
      throw ArgumentError.value(minimumQuantity, 'minimumQuantity');
    }
    if (modifiedAt.compareTo(createdAt) < 0) {
      throw ArgumentError('Modified time precedes creation.');
    }
  }

  final UuidV4 id;
  final String name;
  final ActivityCategoryCode categoryCode;
  final int? quantity;
  final int minimumQuantity;
  final String unitCode;
  final String? brand;
  final String? notes;
  final LocalDate? expiryDate;
  final UtcInstant? lastCheckedAt;
  final UtcInstant createdAt;
  final UtcInstant modifiedAt;

  InventoryStockStatus get stockStatus {
    final count = quantity;
    if (count == null) return InventoryStockStatus.unknown;
    if (count == 0) return InventoryStockStatus.out;
    return count < minimumQuantity
        ? InventoryStockStatus.low
        : InventoryStockStatus.sufficient;
  }

  InventoryItem copyWith({
    String? name,
    ActivityCategoryCode? categoryCode,
    int? quantity,
    bool clearQuantity = false,
    int? minimumQuantity,
    String? unitCode,
    String? brand,
    bool clearBrand = false,
    String? notes,
    bool clearNotes = false,
    LocalDate? expiryDate,
    bool clearExpiry = false,
    UtcInstant? lastCheckedAt,
    bool clearLastCheckedAt = false,
    required UtcInstant modifiedAt,
  }) => InventoryItem(
    id: id,
    name: name ?? this.name,
    categoryCode: categoryCode ?? this.categoryCode,
    quantity: clearQuantity ? null : quantity ?? this.quantity,
    minimumQuantity: minimumQuantity ?? this.minimumQuantity,
    unitCode: unitCode ?? this.unitCode,
    brand: clearBrand ? null : brand ?? this.brand,
    notes: clearNotes ? null : notes ?? this.notes,
    expiryDate: clearExpiry ? null : expiryDate ?? this.expiryDate,
    lastCheckedAt: clearLastCheckedAt
        ? null
        : lastCheckedAt ?? this.lastCheckedAt,
    createdAt: createdAt,
    modifiedAt: modifiedAt,
  );
}

String _required(String value, String name) {
  final text = value.trim();
  if (text.isEmpty) throw ArgumentError('$name must not be blank.');
  return text;
}

String? _optional(String? value) {
  final text = value?.trim();
  return text == null || text.isEmpty ? null : text;
}
