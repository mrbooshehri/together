import 'package:together/domain/activity_definition.dart';
import 'package:together/features/care/care_activity_adapter.dart';

/// Deterministic UUIDv4-shaped identity adapter for synthetic legacy Care
/// widget/session fixtures. Production identity generation remains secure.
ActivityDefinition testActivityDefinition({
  required String id,
  required String name,
  ActivityCategory category = ActivityCategory.comfort,
  CareContext context = CareContext.anyTime,
  Iterable<CareContext>? contexts,
  int? estimatedDurationMinutes,
  String? description,
  String? personalNotes,
  bool requiresPreparation = false,
  String? preparationNotes,
  bool planningAvailable = true,
  DateTime? createdAt,
  DateTime? lastModifiedAt,
}) {
  return createCareActivityDefinition(
    id: testActivityId(id),
    name: name,
    category: category,
    context: context,
    contexts: contexts,
    estimatedDurationMinutes: estimatedDurationMinutes,
    description: description,
    personalNotes: personalNotes,
    requiresPreparation: requiresPreparation,
    preparationNotes: preparationNotes,
    planningAvailable: planningAvailable,
    createdAt: createdAt,
    lastModifiedAt: lastModifiedAt,
  );
}

String testActivityId(String seed) {
  final first = (_fnv1a64(seed) & 0x7fffffffffffffff)
      .toRadixString(16)
      .padLeft(16, '0');
  final second = (_fnv1a64('together-test:$seed') & 0x7fffffffffffffff)
      .toRadixString(16)
      .padLeft(16, '0');
  final hex = '$first$second'.split('');
  hex[12] = '4';
  final variant = int.parse(hex[16], radix: 16);
  hex[16] = ((variant & 0x3) | 0x8).toRadixString(16);
  final value = hex.join();
  return '${value.substring(0, 8)}-${value.substring(8, 12)}-'
      '${value.substring(12, 16)}-${value.substring(16, 20)}-${value.substring(20)}';
}

int _fnv1a64(String value) {
  var hash = 0xcbf29ce484222325;
  for (final byte in value.codeUnits) {
    hash = ((hash ^ byte) * 0x100000001b3) & 0xffffffffffffffff;
  }
  return hash;
}
