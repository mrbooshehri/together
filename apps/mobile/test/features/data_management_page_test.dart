import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/features/space/data_management_page.dart';
import 'package:together/l10n/app_localizations.dart';

void main() {
  testWidgets('explains backup coverage and keeps controls gated', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: TogetherTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: DataManagementPage(onBack: () {}),
        ),
      ),
    );

    expect(find.text('Data management'), findsOneWidget);
    expect(find.textContaining('Cycle consent history'), findsOneWidget);
    expect(find.textContaining('appearance preferences'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining(
        'Encrypted production storage is currently disabled.',
      ),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(
      find.textContaining(
        'Encrypted production storage is currently disabled.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('limited to 128 MiB'), findsOneWidget);
    final backup = tester.widget<TogetherButton>(
      find.widgetWithText(TogetherButton, 'Create encrypted backup'),
    );
    final restore = tester.widget<TogetherButton>(
      find.widgetWithText(TogetherButton, 'Restore backup'),
    );
    expect(backup.onPressed, isNull);
    expect(restore.onPressed, isNull);
    expect(tester.takeException(), isNull);
  });
}
