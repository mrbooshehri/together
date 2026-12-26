import 'dart:convert';
import 'dart:io' show gzip;
import 'dart:isolate';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../modal.dart';
import '../tokens/tokens.dart';
import 'components.dart';

@immutable
class TogetherTimezoneOption {
  TogetherTimezoneOption({
    required this.city,
    required this.asciiName,
    required this.country,
    required this.countryCode,
    required this.region,
    required this.timeZoneId,
    required this.searchAliases,
    this.displayIdentifier,
  }) : normalizedCity = _normalizeTimezoneQuery(city),
       normalizedAscii = _normalizeTimezoneQuery(asciiName),
       normalizedAliases = searchAliases
           .map(_normalizeTimezoneQuery)
           .toList(growable: false),
       normalizedCountry = _normalizeTimezoneQuery(country),
       normalizedRegion = _normalizeTimezoneQuery(region),
       normalizedCountryCode = _normalizeTimezoneQuery(countryCode),
       normalizedIdentifier = _normalizeTimezoneQuery(
         displayIdentifier ?? timeZoneId,
       );

  final String city;
  final String asciiName;
  final String country;
  final String countryCode;
  final String region;
  final String timeZoneId;
  final List<String> searchAliases;
  final String? displayIdentifier;
  final String normalizedCity;
  final String normalizedAscii;
  final List<String> normalizedAliases;
  final String normalizedCountry;
  final String normalizedRegion;
  final String normalizedCountryCode;
  final String normalizedIdentifier;

  String get title => city.isEmpty ? (displayIdentifier ?? timeZoneId) : city;

  String get subtitle => [
    if (country.isNotEmpty) country,
    if (region.isNotEmpty && region != country) region,
    displayIdentifier ?? timeZoneId,
  ].join(' · ');
}

@immutable
class TogetherTimezoneSearchIndex {
  TogetherTimezoneSearchIndex._(this.options, this.identifiers)
    : _labelsByZone = {
        for (final option in options)
          if (option.city.isNotEmpty) option.timeZoneId: option.city,
      };

  final List<TogetherTimezoneOption> options;
  final List<TogetherTimezoneOption> identifiers;
  final Map<String, String> _labelsByZone;

  static Future<TogetherTimezoneSearchIndex>? _loading;

  static Future<TogetherTimezoneSearchIndex> load() => _loading ??= _load();

  static Future<TogetherTimezoneSearchIndex> _load() async {
    final compressed = await rootBundle.load(
      'assets/data/timezones/timezone_locations.json.gz',
    );
    final bytes = compressed.buffer.asUint8List(
      compressed.offsetInBytes,
      compressed.lengthInBytes,
    );
    final text = utf8.decode(gzip.decode(bytes));
    return Isolate.run(() => _parse(text));
  }

  @visibleForTesting
  static TogetherTimezoneSearchIndex parseFixtureJson(String text) =>
      _parse(text);

  static TogetherTimezoneSearchIndex _parse(String text) {
    final payload = jsonDecode(text) as Map<String, Object?>;
    final locations = (payload['locations']! as List<Object?>)
        .cast<List<Object?>>();
    final ids = (payload['timezoneIds']! as List<Object?>)
        .cast<List<Object?>>();
    final options = [
      for (final row in locations)
        TogetherTimezoneOption(
          city: row[0]! as String,
          asciiName: row[1]! as String,
          country: row[3]! as String,
          countryCode: row[6]! as String,
          region: row[4]! as String,
          timeZoneId: row[5]! as String,
          searchAliases: (row[2]! as List<Object?>).cast<String>(),
        ),
    ];
    final identifiers = [
      for (final row in ids)
        TogetherTimezoneOption(
          city: '',
          asciiName: '',
          country: '',
          countryCode: '',
          region: '',
          displayIdentifier: row[0]! as String,
          timeZoneId: row[1]! as String,
          searchAliases: const [],
        ),
    ];
    return TogetherTimezoneSearchIndex._(options, identifiers);
  }

  String labelFor(String id) => _labelsByZone[id] ?? id;

  List<TogetherTimezoneOption> search(String input, {int limit = 80}) {
    final query = _normalizeTimezoneQuery(input);
    if (query.isEmpty) return const [];
    final candidates = <({int score, TogetherTimezoneOption option})>[];

    for (final option in identifiers) {
      final id = option.normalizedIdentifier;
      final score = id == query
          ? 0
          : id.startsWith(query)
          ? 10
          : id.contains(query)
          ? 30
          : 1000;
      if (score < 1000) candidates.add((score: score, option: option));
    }

    for (final option in options) {
      var score = 1000;
      final city = option.normalizedCity;
      final ascii = option.normalizedAscii;
      if (city == query || ascii == query) {
        score = 1;
      } else if (option.normalizedAliases.contains(query)) {
        score = 2;
      } else if (city.startsWith(query) || ascii.startsWith(query)) {
        score = 11;
      } else if (option.normalizedAliases.any(
        (alias) => alias.startsWith(query),
      )) {
        score = 12;
      } else if (city.contains(query) || ascii.contains(query)) {
        score = 31;
      } else if (_hasNormalizedTokenPrefix(option.normalizedCountry, query)) {
        score = 15;
      } else if (_hasNormalizedTokenPrefix(option.normalizedRegion, query)) {
        score = 16;
      } else if (_hasNormalizedTokenPrefix(
        option.normalizedCountryCode,
        query,
      )) {
        score = 17;
      } else if (query.length >= 4 &&
          (_withinOneEdit(city, query) ||
              _withinOneEdit(ascii, query) ||
              option.normalizedAliases.any(
                (alias) => _withinOneEdit(alias, query),
              ) ||
              _withinOneEdit(option.normalizedCountry, query) ||
              _withinOneEdit(option.normalizedRegion, query) ||
              _withinOneEdit(option.normalizedIdentifier, query))) {
        score = 50;
      }
      if (score < 1000) candidates.add((score: score, option: option));
    }

    candidates.sort((a, b) {
      final score = a.score.compareTo(b.score);
      if (score != 0) return score;
      final title = a.option.title.toLowerCase().compareTo(
        b.option.title.toLowerCase(),
      );
      if (title != 0) return title;
      final country = a.option.country.toLowerCase().compareTo(
        b.option.country.toLowerCase(),
      );
      return country != 0
          ? country
          : a.option.timeZoneId.compareTo(b.option.timeZoneId);
    });
    final result = <TogetherTimezoneOption>[];
    final seen = <String>{};
    for (final candidate in candidates) {
      final option = candidate.option;
      final key =
          '${option.title}|${option.country}|${option.region}|${option.displayIdentifier ?? option.timeZoneId}';
      if (seen.add(key)) result.add(option);
      if (result.length == limit) break;
    }
    return result;
  }
}

String _normalizeTimezoneQuery(String input) {
  const latinFold = {
    'á': 'a',
    'à': 'a',
    'â': 'a',
    'ä': 'a',
    'ã': 'a',
    'å': 'a',
    'ç': 'c',
    'ć': 'c',
    'č': 'c',
    'ď': 'd',
    'é': 'e',
    'è': 'e',
    'ê': 'e',
    'ë': 'e',
    'í': 'i',
    'ì': 'i',
    'î': 'i',
    'ï': 'i',
    'ñ': 'n',
    'ń': 'n',
    'ó': 'o',
    'ò': 'o',
    'ô': 'o',
    'ö': 'o',
    'õ': 'o',
    'ř': 'r',
    'š': 's',
    'ś': 's',
    'ť': 't',
    'ú': 'u',
    'ù': 'u',
    'û': 'u',
    'ü': 'u',
    'ý': 'y',
    'ž': 'z',
    'ź': 'z',
  };
  final output = StringBuffer();
  var pendingSpace = false;
  for (final rune in input.toLowerCase().runes) {
    final normalized = switch (rune) {
      0x064A || 0x0649 || 0x06CC => 0x06CC, // Arabic/Persian yeh.
      0x0643 || 0x06AA => 0x06A9, // Arabic/Persian kaf.
      0x0622 || 0x0623 || 0x0625 => 0x0627,
      _ => rune,
    };
    if (normalized >= 0x00C0 && normalized <= 0x00FF) {
      final folded = latinFold[String.fromCharCode(normalized)];
      if (folded != null) {
        output.write(folded);
        continue;
      }
    }
    if ((normalized >= 0x064B && normalized <= 0x065F) ||
        normalized == 0x0670 ||
        normalized == 0x200C ||
        normalized == 0x200D) {
      continue;
    }
    final isWord =
        (normalized >= 0x30 && normalized <= 0x39) ||
        (normalized >= 0x61 && normalized <= 0x7A) ||
        (normalized >= 0x0600 && normalized <= 0x06FF) ||
        normalized >= 0x4E00;
    if (!isWord) {
      pendingSpace = output.length > 0;
      continue;
    }
    if (pendingSpace && output.length > 0) output.write(' ');
    pendingSpace = false;
    output.writeCharCode(normalized);
  }
  return output.toString().trim();
}

bool _hasNormalizedTokenPrefix(String value, String query) =>
    value.split(' ').any((token) => token.startsWith(query));

bool _withinOneEdit(String value, String query) {
  if (value.isEmpty ||
      query.isEmpty ||
      (value.length - query.length).abs() > 1) {
    return false;
  }
  var left = 0;
  var right = 0;
  var edits = 0;
  while (left < value.length && right < query.length) {
    if (value.codeUnitAt(left) == query.codeUnitAt(right)) {
      left++;
      right++;
      continue;
    }
    edits++;
    if (edits > 1) return false;
    if (left + 1 < value.length &&
        right + 1 < query.length &&
        value.codeUnitAt(left) == query.codeUnitAt(right + 1) &&
        value.codeUnitAt(left + 1) == query.codeUnitAt(right)) {
      left += 2;
      right += 2;
    } else if (value.length > query.length) {
      left++;
    } else if (query.length > value.length) {
      right++;
    } else {
      left++;
      right++;
    }
  }
  if (left < value.length || right < query.length) edits++;
  return edits <= 1;
}

class TogetherTimezoneField extends StatefulWidget {
  const TogetherTimezoneField({
    super.key,
    required this.value,
    required this.onChanged,
    this.label = 'Timezone',
    this.required = false,
    this.deviceTimeZoneId,
    this.searchIndex,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final String label;
  final bool required;
  final String? deviceTimeZoneId;
  @visibleForTesting
  final TogetherTimezoneSearchIndex? searchIndex;

  @override
  State<TogetherTimezoneField> createState() => _TogetherTimezoneFieldState();
}

class _TogetherTimezoneFieldState extends State<TogetherTimezoneField> {
  Future<void> _open() async {
    final index =
        widget.searchIndex ?? await TogetherTimezoneSearchIndex.load();
    if (!mounted) return;
    final selected = await showTogetherModal<String>(
      context,
      (_) => _TogetherTimezonePickerSheet(
        index: index,
        selectedId: widget.value,
        deviceTimeZoneId: widget.deviceTimeZoneId,
      ),
    );
    if (selected != null && mounted) widget.onChanged(selected);
  }

  @override
  Widget build(BuildContext context) {
    final index = widget.searchIndex;
    if (index != null) return _field(context, index);
    return FutureBuilder<TogetherTimezoneSearchIndex>(
      future: TogetherTimezoneSearchIndex.load(),
      builder: (context, snapshot) => _field(context, snapshot.data),
    );
  }

  Widget _field(BuildContext context, TogetherTimezoneSearchIndex? index) {
    final title = index?.labelFor(widget.value) ?? widget.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.label, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: TogetherSpacing.x8),
        Material(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(TogetherRadius.medium),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: const ValueKey('together-timezone-field'),
            onTap: _open,
            borderRadius: BorderRadius.circular(TogetherRadius.medium),
            overlayColor: TogetherInteractionFeedback.overlay(context),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    const Icon(Icons.public_outlined, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            title,
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          Text(
                            widget.value,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, size: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TogetherTimezonePickerSheet extends StatefulWidget {
  const _TogetherTimezonePickerSheet({
    required this.index,
    required this.selectedId,
    required this.deviceTimeZoneId,
  });

  final TogetherTimezoneSearchIndex index;
  final String selectedId;
  final String? deviceTimeZoneId;

  @override
  State<_TogetherTimezonePickerSheet> createState() =>
      _TogetherTimezonePickerSheetState();
}

class _TogetherTimezonePickerSheetState
    extends State<_TogetherTimezonePickerSheet> {
  final _query = TextEditingController();
  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(24, 8, 24, 16),
      child: Builder(
        builder: (context) {
          final matches = widget.index.search(_query.text);
          return SizedBox(
            height: (MediaQuery.sizeOf(context).height * .72).clamp(280, 640),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Select timezone',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const ValueKey('together-timezone-search'),
                  autofocus: true,
                  controller: _query,
                  onChanged: (_) => setState(() {}),
                  textInputAction: TextInputAction.search,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search_rounded),
                    hintText: 'Search city, country or timezone',
                  ),
                ),
                const SizedBox(height: 8),
                if (widget.deviceTimeZoneId != null &&
                    widget.deviceTimeZoneId!.isNotEmpty)
                  ListTile(
                    key: const ValueKey('timezone-device-option'),
                    leading: const Icon(Icons.phone_android_rounded),
                    title: const Text('Device timezone'),
                    subtitle: Text(widget.deviceTimeZoneId!),
                    trailing: widget.selectedId == widget.deviceTimeZoneId
                        ? const Icon(Icons.check_rounded)
                        : null,
                    onTap: () =>
                        Navigator.of(context).pop(widget.deviceTimeZoneId),
                  ),
                Expanded(
                  child: matches.isEmpty
                      ? const Center(child: Text('No matching timezones.'))
                      : ListView.builder(
                          itemCount: matches.length,
                          itemBuilder: (context, itemIndex) {
                            final option = matches[itemIndex];
                            final selected =
                                option.timeZoneId == widget.selectedId;
                            return Semantics(
                              selected: selected,
                              button: true,
                              label: '${option.title}, ${option.subtitle}',
                              child: ListTile(
                                key: ValueKey(
                                  'timezone-option-${option.displayIdentifier ?? option.title}-${option.timeZoneId}',
                                ),
                                title: Text(option.title),
                                subtitle: Text(option.subtitle),
                                trailing: selected
                                    ? const Icon(Icons.check_rounded)
                                    : null,
                                onTap: () =>
                                    Navigator.of(context)
                                        .pop(option.timeZoneId),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    ),
  );
}
