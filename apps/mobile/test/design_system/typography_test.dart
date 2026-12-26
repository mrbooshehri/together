import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/design_system/design_system.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'DM Sans and Vazirmatn assets are locally registered at real weights',
    () async {
      final manifest = jsonDecode(
        await rootBundle.loadString('FontManifest.json'),
      ) as List<dynamic>;
      Map<String, dynamic> family(String name) => manifest
          .cast<Map<String, dynamic>>()
          .singleWhere((entry) => entry['family'] == name);

      for (final (name, expectedWeights) in [
        ('DMSans', [400, 500, 600, 700]),
        ('Vazirmatn', [400, 500, 600, 700]),
      ]) {
        final fonts = family(name)['fonts'] as List<dynamic>;
        expect(fonts.map((font) => (font as Map)['weight']), expectedWeights);
        for (final font in fonts.cast<Map>()) {
          final bytes = await rootBundle.load(font['asset'] as String);
          expect(bytes.lengthInBytes, greaterThan(10_000));
        }
      }
    },
  );

  test('Together semantic typography roles use bundled family and weights', () {
    final body = TogetherTheme.light().textTheme.bodyMedium!;
    expect(body.fontFamily, TogetherTypography.primaryFontFamily);
    expect(
      body.fontFamilyFallback,
      contains(TogetherTypography.arabicScriptFallbackFamily),
    );
    expect(TogetherTypography.display.fontSize, 40);
    expect(TogetherTypography.display.fontWeight, FontWeight.w700);
    expect(TogetherTypography.section.fontSize, 24);
    expect(TogetherTypography.section.fontWeight, FontWeight.w600);
    expect(TogetherTypography.body.fontSize, 16);
    expect(TogetherTypography.body.height, 1.5);
    expect(TogetherTypography.record.fontWeight, FontWeight.w600);
  });

  for (final width in [320.0, 360.0, 393.0, 430.0, 600.0]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets(
        'Latin, Persian and mixed copy render at $width dp / $scale',
        (tester) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = Size(width, 900);
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

          await tester.pumpWidget(
            MaterialApp(
              theme: TogetherTheme.light(),
              home: Scaffold(
                body: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: ListView(
                      children: const [
                        Text('Together', style: TogetherTypography.display),
                        Text(
                          'A thoughtful moment',
                          style: TogetherTypography.section,
                        ),
                        Directionality(
                          textDirection: TextDirection.rtl,
                          child: Text(
                            'یادآوری فردا',
                            style: TogetherTypography.body,
                          ),
                        ),
                        Text(
                          'Together · یادآوری ۱۴۰۵',
                          style: TogetherTypography.record,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text('Together'), findsOneWidget);
          expect(find.text('A thoughtful moment'), findsOneWidget);
          expect(find.text('یادآوری فردا'), findsOneWidget);
          expect(find.text('Together · یادآوری ۱۴۰۵'), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
