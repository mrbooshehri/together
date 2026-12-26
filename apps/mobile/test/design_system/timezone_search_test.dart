import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/design_system/design_system.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'offline timezone index resolves city, country, region and ID queries',
    () async {
      final loadWatch = Stopwatch()..start();
      final index = await TogetherTimezoneSearchIndex.load();
      loadWatch.stop();
      final queryWatch = Stopwatch()..start();

      final tehran = index.search('Tehran');
      queryWatch.stop();
      expect(tehran.first.timeZoneId, 'Asia/Tehran');
      expect(index.search('Asia/Teh').first.timeZoneId, 'Asia/Tehran');
      expect(index.search('Mashhad').first.timeZoneId, 'Asia/Tehran');
      expect(
        index.search('Iran').any((item) => item.country == 'Iran'),
        isTrue,
      );
      expect(index.search('berl').first.title, 'Berlin');
      expect(index.search('Hamburg').first.timeZoneId, 'Europe/Berlin');
      // Keep an explicit performance measurement for this generated index.
      // The limit is deliberately generous for debug/test environments.
      expect(loadWatch.elapsed, lessThan(const Duration(seconds: 5)));
      expect(queryWatch.elapsed, lessThan(const Duration(seconds: 1)));
      // ignore: avoid_print
      print(
        'timezone index load ${loadWatch.elapsedMilliseconds} ms; '
        'first city query ${queryWatch.elapsedMicroseconds} us',
      );
    },
  );

  test(
    'Persian aliases and bounded typo matching return stable zones',
    () async {
      final index = await TogetherTimezoneSearchIndex.load();

      expect(index.search('تهران').first.timeZoneId, 'Asia/Tehran');
      expect(index.search('terhan').first.timeZoneId, 'Asia/Tehran');
      expect(index.search('tehrn').first.timeZoneId, 'Asia/Tehran');
      expect(index.search('a').length, lessThanOrEqualTo(80));
    },
  );

  test('valid legacy IDs resolve to the reviewed canonical ID', () async {
    final index = await TogetherTimezoneSearchIndex.load();
    final legacy = index.search('US/Eastern').first;
    expect(legacy.displayIdentifier, 'US/Eastern');
    expect(legacy.timeZoneId, 'America/New_York');
  });

  test(
    'search output remains deterministic for ambiguous city names',
    () async {
      final index = await TogetherTimezoneSearchIndex.load();

      final first = index
          .search('San José')
          .map((item) => item.subtitle)
          .toList();
      final second = index
          .search('San José')
          .map((item) => item.subtitle)
          .toList();
      expect(first, isNotEmpty);
      expect(first, second);
    },
  );

  testWidgets('timezone field selects a canonical ID from fuzzy search', (
    tester,
  ) async {
    String? selected;
    final index = TogetherTimezoneSearchIndex.parseFixtureJson(
      jsonEncode({
        'locations': [
          [
            'Tehran',
            'Tehran',
            ['تهران'],
            'Iran',
            'Tehran',
            'Asia/Tehran',
            'IR',
          ],
        ],
        'timezoneIds': [
          ['Asia/Tehran', 'Asia/Tehran'],
        ],
      }),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: Scaffold(
          body: TogetherTimezoneField(
            value: 'Asia/Tehran',
            searchIndex: index,
            onChanged: (value) => selected = value,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('together-timezone-field')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump();
    await tester.enterText(
      find.byKey(const ValueKey('together-timezone-search')),
      'tehrn',
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump();
    expect(
      tester
          .widget<TextField>(
            find.byKey(const ValueKey('together-timezone-search')),
          )
          .controller
          ?.text,
      'tehrn',
    );
    expect(find.text('No matching timezones.'), findsNothing);
    expect(find.text('Timezones are unavailable.'), findsNothing);
    expect(
      find.byKey(const ValueKey('timezone-option-Tehran-Asia/Tehran')),
      findsOneWidget,
    );
    await tester.tap(
      find.byKey(const ValueKey('timezone-option-Tehran-Asia/Tehran')),
    );
    await tester.pump(const Duration(milliseconds: 600));
    expect(selected, 'Asia/Tehran');
  });
}
