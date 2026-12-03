/// Helpers shared by the explicit, entity-specific JSON contracts. This is
/// deliberately limited to schema envelope validation; field mapping remains
/// next to each domain type rather than being reflection-driven.
abstract final class SerializationContract {
  static const currentVersion = 1;

  static void requireVersion(
    Map<String, Object?> json, {
    required String entity,
    required int supportedVersion,
    String field = 'schemaVersion',
  }) {
    final value = json[field];
    if (value is! int) {
      throw FormatException('$entity $field must be an integer.');
    }
    if (value != supportedVersion) {
      throw UnsupportedEntityVersion(
        entity: entity,
        version: value,
        rawPayload: json,
      );
    }
  }
}

/// Keeps the complete unrecognized payload available to a caller for safe
/// archival or recovery. It must not be decoded by dropping unknown fields.
final class UnsupportedEntityVersion implements Exception {
  UnsupportedEntityVersion({
    required this.entity,
    required this.version,
    required Map<String, Object?> rawPayload,
  }) : rawPayload = _freezeMap(rawPayload);

  final String entity;
  final int version;
  final Map<String, Object?> rawPayload;

  @override
  String toString() => 'Unsupported $entity schema version $version.';
}

Map<String, Object?> _freezeMap(Map<String, Object?> source) =>
    Map.unmodifiable(
      source.map((key, value) => MapEntry(key, _freezeValue(value))),
    );

Object? _freezeValue(Object? value) => switch (value) {
  Map<String, Object?> map => _freezeMap(map),
  List<Object?> list => List<Object?>.unmodifiable(list.map(_freezeValue)),
  _ => value,
};
