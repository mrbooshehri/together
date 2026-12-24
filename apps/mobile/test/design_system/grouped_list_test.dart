import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/design_system/modal.dart';

void main() {
  testWidgets('grouped rows keep tap, disabled and status semantics', (
    tester,
  ) async {
    var navigated = 0;
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: Scaffold(
          body: TogetherGroupedSection(
            title: 'Your library',
            showDividers: true,
            rows: [
              TogetherGroupedRow.destination(
                title: 'Message Treasury',
                leading: const Icon(Icons.mail_outline),
                selected: true,
                onTap: () => navigated++,
              ),
              const TogetherGroupedRow.destination(
                title: 'Unavailable destination',
                onTap: null,
                enabled: false,
              ),
              const TogetherGroupedRow.status(
                title: 'Notifications',
                status: 'Permission granted',
              ),
              TogetherGroupedRow.destructive(
                title: 'Delete synthetic records',
                onTap: () => navigated++,
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.byType(Divider), findsNWidgets(3));
    final row = find.text('Message Treasury');
    expect(tester.getSize(row).height, greaterThan(0));
    final selected = tester.getSemantics(
      find.ancestor(of: row, matching: find.byType(Semantics)).first,
    );
    expect(selected.flagsCollection.isSelected, Tristate.isTrue);
    final tapSurface = find.ancestor(of: row, matching: find.byType(InkWell));
    expect(tester.getSize(tapSurface.first).height, greaterThanOrEqualTo(48));
    await tester.tap(row);
    expect(navigated, 1);
    expect(find.text('Permission granted'), findsOneWidget);

    final disabled = tester.getSemantics(
      find
          .ancestor(
            of: find.text('Unavailable destination'),
            matching: find.byType(Semantics),
          )
          .first,
    );
    expect(disabled.flagsCollection.isEnabled, Tristate.isFalse);
    await tester.tap(find.text('Delete synthetic records'));
    expect(navigated, 2);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('grouped separators stay subtle in both appearances', (
    tester,
  ) async {
    for (final theme in [TogetherTheme.light(), TogetherTheme.dark()]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          darkTheme: theme.brightness == Brightness.dark ? theme : null,
          themeMode: theme.brightness == Brightness.dark
              ? ThemeMode.dark
              : ThemeMode.light,
          home: Scaffold(
            body: TogetherGroupedListCard(
              showDividers: true,
              children: const [Text('First'), Text('Second')],
            ),
          ),
        ),
      );
      final divider = tester.widget<Divider>(find.byType(Divider));
      expect(divider.color, isNotNull);
      expect(divider.color!.a, lessThan(1));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('groups can use spaced rows without dividers and themed icons', (
    tester,
  ) async {
    for (final (theme, expectedIcon) in [
      (TogetherTheme.light(), TogetherColors.groupedIconLight),
      (TogetherTheme.dark(), TogetherColors.groupedIconDark),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          darkTheme: theme.brightness == Brightness.dark ? theme : null,
          themeMode: theme.brightness == Brightness.dark
              ? ThemeMode.dark
              : ThemeMode.light,
          home: Scaffold(
            body: Theme(
              data: theme,
              child: TogetherGroupedSection(
                title: 'General',
                showDividers: false,
                rows: [
                  TogetherGroupedRow.destination(
                    title: 'Appearance',
                    leading: const Icon(Icons.palette_outlined),
                    onTap: () {},
                  ),
                  TogetherGroupedRow.destination(
                    title: 'Calendar',
                    leading: const Icon(Icons.calendar_today_outlined),
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      expect(find.byType(Divider), findsNothing);
      final icon = find.byIcon(Icons.palette_outlined);
      expect(IconTheme.of(tester.element(icon)).color, expectedIcon);
    }
  });

  testWidgets('grouped rows adapt to large text and RTL in light and dark', (
    tester,
  ) async {
    for (final theme in [TogetherTheme.light(), TogetherTheme.dark()]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: const Directionality(
              textDirection: TextDirection.rtl,
              child: Scaffold(
                body: SingleChildScrollView(
                  child: TogetherGroupedSection(
                    title: 'الخصوصية والأمان',
                    rows: [
                      TogetherGroupedRow.setting(
                        title: 'إخفاء المحتوى الحساس في الخلفية',
                        subtitle: 'يبقى هذا الإعداد مفعلاً لحماية خصوصيتك.',
                        leading: Icon(Icons.lock_outline),
                        trailing: Icon(Icons.check_circle_outline),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('الخصوصية والأمان'), findsOneWidget);
      expect(find.text('إخفاء المحتوى الحساس في الخلفية'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('shared sheet frame keeps actions scrollable with the keyboard', (
    tester,
  ) async {
    tester.view.viewInsets = const FakeViewPadding(bottom: 320);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: TogetherButton(
                label: 'Open editor',
                onPressed: () => showTogetherModal<void>(
                  context,
                  (_) => const TogetherSheetFrame(
                    title: 'Create a reminder',
                    description: 'Only you can see this reminder.',
                    children: [
                      TextField(
                        decoration: InputDecoration(labelText: 'Reminder'),
                      ),
                      SizedBox(height: 32),
                      TogetherButton(label: 'Save reminder'),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open editor'));
    await tester.pumpAndSettle();
    expect(find.text('Create a reminder'), findsOneWidget);
    final save = find.text('Save reminder');
    expect(save, findsOneWidget);
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('editor footer wraps labeled actions at narrow large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(700, 1600);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var cancelled = 0;
    var saved = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: Scaffold(
            body: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: TogetherEditorActionFooter(
                  secondaryKey: const ValueKey('cancel'),
                  secondaryLabel: 'Cancel changes',
                  onSecondary: () => cancelled++,
                  primaryKey: const ValueKey('save'),
                  primaryLabel: 'Save changes',
                  onPrimary: () => saved++,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.byKey(const ValueKey('cancel')), findsOneWidget);
    expect(find.byKey(const ValueKey('save')), findsOneWidget);
    expect(tester.takeException(), isNull);
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('cancel'))).dy,
      lessThan(tester.getTopLeft(find.byKey(const ValueKey('save'))).dy),
    );
    // Both actions retain the shared 48 dp minimum, even when wrapped.
    expect(
      tester.getSize(find.byKey(const ValueKey('cancel'))).height,
      greaterThanOrEqualTo(48),
    );
    expect(
      tester.getSize(find.byKey(const ValueKey('save'))).height,
      greaterThanOrEqualTo(48),
    );
    await tester.tap(find.byKey(const ValueKey('save')));
    await tester.pump();
    expect(saved, 1);
    expect(cancelled, 0);
  });

  testWidgets('editor footer keeps two normal-scale actions equal width', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(24),
            child: TogetherEditorActionFooter(
              secondaryKey: const ValueKey('cancel'),
              secondaryLabel: 'Cancel',
              onSecondary: () {},
              primaryKey: const ValueKey('save'),
              primaryLabel: 'Save changes',
              onPrimary: () {},
            ),
          ),
        ),
      ),
    );

    final cancel = tester.getRect(find.byKey(const ValueKey('cancel')));
    final save = tester.getRect(find.byKey(const ValueKey('save')));
    expect(cancel.width, closeTo(save.width, 0.1));
    expect(cancel.center.dy, closeTo(save.center.dy, 0.1));
    expect(cancel.right, lessThan(save.left));
    expect(cancel.height, greaterThanOrEqualTo(48));
    expect(save.height, greaterThanOrEqualTo(48));
    expect(tester.takeException(), isNull);
  });
}
