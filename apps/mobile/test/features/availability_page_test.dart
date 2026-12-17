import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/app/application_state.dart';
import 'package:together/app/demo_configuration.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/domain/availability_models.dart';
import 'package:together/features/space/your_space_page.dart';
import 'package:together/l10n/app_localizations.dart';
import 'package:together/storage/database_providers.dart';

void main() {
  testWidgets('availability page saves and removes working hours', (
    tester,
  ) async {
    final app = ApplicationSessions.create(
      clock: () => DateTime.utc(2026, 12, 17),
      demoSettings: const DemoSettings(),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databasePersistenceGateProvider.overrideWithValue(false)],
        child: MaterialApp(
          theme: TogetherTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AvailabilityPage(application: app, onBack: () {}),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Set my working hours'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save working hours'));
    await tester.pumpAndSettle();
    expect(find.textContaining('09:00–17:00'), findsOneWidget);
    expect(find.textContaining('Timezone: UTC'), findsOneWidget);

    await tester.ensureVisible(find.text('Add hours she shared'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add hours she shared'));
    await tester.pumpAndSettle();
    expect(find.text('Shared working hours'), findsOneWidget);
    await tester.tap(find.text('Save working hours'));
    await tester.pumpAndSettle();
    var values = await app.scheduling.watchAvailability().first;
    expect(values.rules, hasLength(2));
    expect(values.rules.last.subject, AvailabilitySubject.partner);
    expect(
      values.rules.last.provenance,
      AvailabilityProvenance.partnerSharedManually,
    );

    await tester.tap(find.text('Add an unavailable day'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Unavailable'), findsOneWidget);
    values = await app.scheduling.watchAvailability().first;
    expect(values.exceptions, hasLength(1));
    expect(find.byTooltip('Delete exception'), findsOneWidget);

    values = await app.scheduling.watchAvailability().first;
    expect(values.rules, hasLength(2));
    expect(values.exceptions, hasLength(1));
  });
}
