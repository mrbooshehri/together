import '../support/test_authentication_platform.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/features/care/care_page.dart';
import 'package:together/features/care/care_inventory.dart';
import 'package:together/features/care/care_kit.dart';
import 'package:together/main.dart';
import 'package:together/features/care/care_fixtures.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/l10n/app_localizations.dart';

void main() {
  testWidgets('inventory form preserves edits after repository failure', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: Scaffold(
          body: CareKit(
            items: const [],
            now: DateTime(2026, 12, 1),
            onSave: (_, {required isNew}) async =>
                throw const FormatException(),
            onDelete: (_) async {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add first item'));
    await tester.pumpAndSettle();
    final name = find.byKey(const ValueKey('inventory-name'));
    await tester.enterText(name, 'Synthetic inventory draft');
    await tester.tap(find.text('Save item'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextFormField>(name).controller!.text,
      'Synthetic inventory draft',
    );
    expect(
      find.text(
        'Could not save this inventory item. Your edits are still here.',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty kit offers a first item', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => ProviderScope(child: child!),
        home: CarePage(
          onProfile: () {},
          bottomPadding: 160,
          fixture: const CareFixture(scenario: CareScenario.disabled),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Care kit').first);
    await tester.pumpAndSettle();
    expect(find.text('Your care kit is empty.'), findsOneWidget);
    expect(find.text('Add first item'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('stock and expiry are independent and use date boundaries', () {
    final now = DateTime(2026, 11, 30, 23);
    final item = InventoryItem(
      id: '1',
      name: 'Sample',
      category: InventoryCategory.food,
      quantity: 3,
      minimum: 2,
      unit: 'packs',
      expiry: DateTime(2026, 12, 30),
    );
    expect(item.stock, StockStatus.sufficient);
    expect(item.expiryStatus(now), ExpiryStatus.soon);
    expect(item.usable(now), isTrue);
    expect(
      item.copyWith(expiry: DateTime(2026, 11, 29)).expiryStatus(now),
      ExpiryStatus.expired,
    );
    expect(item.copyWith(expiry: DateTime(2026, 11, 29)).usable(now), isFalse);
    expect(item.copyWith(clearQuantity: true).stock, StockStatus.unknown);
    expect(item.copyWith(quantity: 0).stock, StockStatus.out);
    expect(item.copyWith(quantity: 1).stock, StockStatus.low);
    expect(InventorySummary([], now).headline, 'No supplies tracked yet.');
    expect(
      InventorySummary([item.copyWith(clearQuantity: true)], now).headline,
      '1 item expires soon',
    );
    final summary = InventorySummary([
      item.copyWith(quantity: 0, expiry: DateTime(2026, 11, 29)),
      item.copyWith(clearQuantity: true),
    ], now);
    expect(summary.expired, 1);
    expect(summary.expiringSoon, 1);
    expect(summary.restock, 1);
    expect(summary.unknownQuantity, 1);
    expect(summary.reviewCount, 2);
    expect(
      summary.reviewSummary,
      '1 expired · 1 expiring within 30 days · 1 low or out of stock · 1 with unknown quantity',
    );
  });

  testWidgets('care readiness names recorded inventory review conditions', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: CareKit(
              items: [
                InventoryItem(
                  id: 'expired-low',
                  name: 'Synthetic supplies',
                  category: InventoryCategory.period,
                  quantity: 0,
                  minimum: 1,
                  unit: 'items',
                  expiry: DateTime(2026, 11, 29),
                ),
                InventoryItem(
                  id: 'unknown-soon',
                  name: 'Synthetic comfort item',
                  category: InventoryCategory.comfort,
                  quantity: null,
                  minimum: 1,
                  unit: 'items',
                  expiry: DateTime(2026, 12, 10),
                ),
              ],
              now: DateTime(2026, 11, 30),
              onSave: (_, {required isNew}) async {},
              onDelete: (_) async {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        '1 expired · 1 expiring within 30 days · 1 low or out of stock · 1 with unknown quantity',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('demo filtering and quantity changes update overview', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => ProviderScope(child: child!),
        home: CarePage(
          onProfile: () {},
          bottomPadding: 160,
          clock: () => DateTime(2026, 11, 30),
          fixture: CareFixture.example(
            CareScenario.upcoming,
            DateTime(2026, 11, 30),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Care kit').first);
    await tester.pumpAndSettle();
    expect(find.text('2 items to restock'), findsOneWidget);
    expect(find.text('Restock 2'), findsOneWidget);
    await tester.tap(find.text('Restock 2'));
    await tester.pumpAndSettle();
    expect(find.text('Favorite tea'), findsOneWidget);
    expect(find.text('Period supplies'), findsNothing);
    final minus = find.byTooltip('Decrease Comfort supplies');
    await tester.ensureVisible(minus);
    expect(
      tester
          .widget<InkResponse>(
            find
                .descendant(of: minus, matching: find.byType(InkResponse))
                .first,
          )
          .onTap,
      isNull,
    );
    await tester.tap(find.byTooltip('Increase Comfort supplies'));
    await tester.pumpAndSettle();
    expect(find.text('Restock 1'), findsOneWidget);
    await tester.drag(find.byType(ListView).first, const Offset(0, 1800));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Overview').first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('1 item to restock'));
    expect(find.text('1 item to restock'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('unknown quantity increment updates shared inventory state', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => ProviderScope(child: child!),
        home: CarePage(
          onProfile: () {},
          bottomPadding: 160,
          clock: () => DateTime(2026, 11, 30),
          fixture: CareFixture.example(
            CareScenario.upcoming,
            DateTime(2026, 11, 30),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Care kit').first);
    await tester.pumpAndSettle();

    final unknown = find.byTooltip('Increase Extra essentials');
    await tester.ensureVisible(unknown);
    final unknownCard = find
        .ancestor(of: unknown, matching: find.byType(TogetherCard))
        .first;
    expect(
      find.descendant(
        of: unknownCard,
        matching: find.text('Quantity · unknown'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: unknownCard, matching: find.text('Not checked')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: unknownCard, matching: find.text('—')),
      findsOneWidget,
    );
    final summaryCard = find.byType(TogetherGradientCard).first;
    expect(
      find.descendant(of: summaryCard, matching: find.text('2')),
      findsOneWidget,
    );
    await tester.tap(unknown);
    await tester.pumpAndSettle();

    expect(
      find.descendant(of: unknownCard, matching: find.text('Quantity · item')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: unknownCard, matching: find.text('In stock')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: summaryCard, matching: find.text('3')),
      findsOneWidget,
    );

    final increaseAgain = find.byTooltip('Increase Extra essentials');
    await tester.ensureVisible(increaseAgain);
    await tester.tap(increaseAgain);
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: unknownCard, matching: find.text('2')),
      findsOneWidget,
    );
    final decrease = find.byTooltip('Decrease Extra essentials');
    await tester.ensureVisible(decrease);
    await tester.tap(decrease);
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: unknownCard, matching: find.text('1')),
      findsOneWidget,
    );

    await tester.ensureVisible(find.text('Extra essentials'));
    await tester.tap(find.text('Extra essentials').last);
    await tester.pumpAndSettle();
    expect(find.text('Quantity: 1 item'), findsOneWidget);
    expect(find.text('Stock status: In stock'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    // A separate custom-unit item remains independent and retains its unit.
    final tea = find.byTooltip('Increase Favorite tea');
    await tester.ensureVisible(tea);
    await tester.tap(tea);
    await tester.pumpAndSettle();
    final teaCard = find
        .ancestor(of: tea, matching: find.byType(TogetherCard))
        .first;
    expect(
      find.descendant(of: teaCard, matching: find.text('2')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: teaCard, matching: find.text('Quantity · packs')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('form validates, protects edits and saves unknown quantity', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => ProviderScope(child: child!),
        home: CarePage(
          onProfile: () {},
          bottomPadding: 100,
          fixture: const CareFixture(scenario: CareScenario.disabled),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Care kit').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add item').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save item'));
    await tester.tap(find.text('Save item'));
    await tester.pumpAndSettle();
    expect(find.text('Enter an item name'), findsOneWidget);
    expect(find.text('Items'), findsOneWidget);
    expect(find.byKey(const ValueKey('inventory-custom-unit')), findsNothing);
    await tester.ensureVisible(find.text('Items'));
    await tester.tap(find.text('Items'));
    await tester.pumpAndSettle();
    expect(find.text('Packs'), findsOneWidget);
    expect(find.text('Boxes'), findsOneWidget);
    await tester.tap(find.text('Custom').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save item'));
    await tester.tap(find.text('Save item'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a unit'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('inventory-name')),
      'Warm blanket',
    );
    await tester.enterText(
      find.byKey(const ValueKey('inventory-custom-unit')),
      'items',
    );
    await tester.ensureVisible(find.text('Cancel'));
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save item'));
    await tester.tap(find.text('Save item'));
    await tester.pumpAndSettle();
    expect(find.text('Warm blanket'), findsOneWidget);
    expect(find.text('Quantity · unknown'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('details edit, confirm quantity and delete', (tester) async {
    tester.view.physicalSize = const Size(390, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => ProviderScope(child: child!),
        home: CarePage(
          onProfile: () {},
          bottomPadding: 160,
          clock: () => DateTime(2026, 11, 30),
          fixture: CareFixture.example(
            CareScenario.upcoming,
            DateTime(2026, 11, 30),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Care kit').first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Favorite tea'));
    await tester.tap(find.text('Favorite tea'));
    await tester.pumpAndSettle();
    expect(find.text('Stock status: Low stock'), findsOneWidget);
    await tester.tap(find.text('Mark as checked'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '2');
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Favorite tea'));
    await tester.pumpAndSettle();
    expect(find.text('Last checked: Nov 30, 2026'), findsOneWidget);
    expect(find.text('Quantity: 2 packs'), findsOneWidget);
    await tester.tap(find.text('Edit item'));
    await tester.pumpAndSettle();
    expect(find.text('Edit essential.'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('inventory-name')),
      'Herbal tea',
    );
    await tester.ensureVisible(find.text('Save item'));
    await tester.tap(find.text('Save item'));
    await tester.pumpAndSettle();
    expect(find.text('Herbal tea'), findsOneWidget);
    await tester.tap(find.text('Herbal tea'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete item'));
    await tester.pumpAndSettle();
    expect(find.text('Delete item?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Herbal tea'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final width in [320.0, 375.0, 390.0, 430.0]) {
    for (final scale in [1.0, 1.5, 2.0]) {
      for (final dark in [false, true]) {
        testWidgets('kit responsive $width $scale dark=$dark', (tester) async {
          tester.view.physicalSize = Size(width, 1200);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          await tester.pumpWidget(
            MaterialApp(
              theme: dark ? TogetherTheme.dark() : TogetherTheme.light(),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: ProviderScope(child: child!),
              ),
              home: CarePage(
                onProfile: () {},
                bottomPadding: 160,
                fixture: CareFixture.example(
                  CareScenario.upcoming,
                  DateTime(2026, 11, 30),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          await tester.tap(find.text('Unlock Together'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Care kit').first);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          await tester.ensureVisible(find.text('Add item'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Add item'));
          await tester.pumpAndSettle();
          expect(find.text('Add an essential.'), findsOneWidget);
          expect(tester.takeException(), isNull);
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
          await tester.drag(find.byType(ListView).first, const Offset(0, -900));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });
      }
    }
  }

  testWidgets(
    'restock filter displays empty state when all restocks resolved',
    (tester) async {
      tester.view.physicalSize = const Size(390, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          theme: TogetherTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => ProviderScope(child: child!),
          home: CarePage(
            onProfile: () {},
            bottomPadding: 160,
            fixture: CareFixture.example(
              CareScenario.upcoming,
              DateTime(2026, 11, 30),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Unlock Together'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Care kit').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Restock 2'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byTooltip('Increase Favorite tea'));
      await tester.tap(find.byTooltip('Increase Favorite tea'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Increase Favorite tea'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byTooltip('Increase Comfort supplies'));
      await tester.tap(find.byTooltip('Increase Comfort supplies'));
      await tester.pumpAndSettle();
      expect(find.text('Restock 0'), findsOneWidget);
      expect(find.text('No items match this filter.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('medication form displays the safety information', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => ProviderScope(child: child!),
        home: CarePage(
          onProfile: () {},
          bottomPadding: 160,
          fixture: const CareFixture(scenario: CareScenario.disabled),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Care kit').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add item').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('inventory-category')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Medication').last);
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Record only medication already approved for her use. Together does not recommend medications, dosages or treatment schedules.',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  if (const bool.fromEnvironment('SHOW_CARE_DEMO')) {
    testWidgets('inventory survives permanent destination switches', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        const TogetherApp(
          authenticationPlatform: const TestAuthenticationPlatform(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Unlock Together'));
      await tester.pumpAndSettle();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Care').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Care kit').first);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byTooltip('Increase Comfort supplies'));
      await tester.tap(find.byTooltip('Increase Comfort supplies'));
      await tester.pumpAndSettle();
      expect(find.text('1 item to restock'), findsOneWidget);
      await tester.tap(find.text('Today').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Care').last);
      await tester.pumpAndSettle();
      expect(find.text('1 item to restock'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('expiry warnings take priority and expired items are excluded', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => ProviderScope(child: child!),
        home: CarePage(
          onProfile: () {},
          bottomPadding: 160,
          clock: () => DateTime(2026, 11, 30),
          fixture: CareFixture.example(
            CareScenario.upcoming,
            DateTime(2026, 11, 30),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Together'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Care kit').first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Example medication'));
    await tester.pumpAndSettle();
    expect(find.text('Expired'), findsOneWidget);
    expect(find.text('Expiring soon'), findsOneWidget);
    await tester.tap(find.text('Example medication'));
    await tester.pumpAndSettle();
    expect(find.text('Quantity: 1 item'), findsOneWidget);
    expect(find.text('Stock status: Expired'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, 1800));
    await tester.pumpAndSettle();
    await tester.tap(find.text('In stock').first);
    await tester.pumpAndSettle();
    expect(find.text('Example medication'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final scale in [1.0, 2.0]) {
    for (final dark in [false, true]) {
      testWidgets(
        'form footer stays above keyboard and independent of scroll scale=$scale dark=$dark',
        (tester) async {
          tester.view.physicalSize = const Size(390, 800);
          tester.view.devicePixelRatio = 1;
          tester.view.padding = const FakeViewPadding(bottom: 24);
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          addTearDown(tester.view.resetPadding);
          addTearDown(tester.view.resetViewInsets);
          await tester.pumpWidget(
            MaterialApp(
              theme: dark ? TogetherTheme.dark() : TogetherTheme.light(),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: ProviderScope(child: child!),
              ),
              home: CarePage(
                onProfile: () {},
                bottomPadding: 160,
                fixture: const CareFixture(scenario: CareScenario.disabled),
              ),
            ),
          );
          await tester.pumpAndSettle();
          await tester.tap(find.text('Unlock Together'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Care kit').first);
          await tester.pumpAndSettle();
          await tester.ensureVisible(find.text('Add item').last);
          await tester.pumpAndSettle();
          await tester.tap(find.text('Add item').last);
          await tester.pumpAndSettle();
          final footer = find.byKey(const ValueKey('inventory-form-footer'));
          final body = find.byKey(const ValueKey('inventory-form-scroll'));
          expect(find.text('Cancel'), findsOneWidget);
          expect(find.text('Save item'), findsOneWidget);
          final before = tester.getRect(footer);
          expect(before.bottom, lessThanOrEqualTo(776));
          await tester.drag(body, const Offset(0, -400));
          await tester.pumpAndSettle();
          expect(tester.getRect(footer), before);
          tester.view.viewInsets = const FakeViewPadding(bottom: 300);
          await tester.pumpAndSettle();
          expect(tester.getRect(footer).bottom, lessThanOrEqualTo(500));
          expect(
            tester.getRect(find.text('Save item')).bottom,
            lessThanOrEqualTo(500),
          );
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
