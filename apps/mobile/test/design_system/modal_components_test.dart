import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/design_system/design_system.dart';
import 'package:together/design_system/modal.dart';

void main() {
  testWidgets('confirmation uses one centered surface and safe-first actions', (
    tester,
  ) async {
    bool? result;
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: TogetherButton(
                label: 'Open confirmation',
                onPressed: () async {
                  result = await showTogetherConfirmation(
                    context,
                    title: 'Delete this occasion?',
                    description:
                        'Plans linked to this date may need a new date.',
                    safeLabel: 'Keep occasion',
                    confirmLabel: 'Delete occasion',
                    destructive: true,
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open confirmation'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('together-confirmation-dialog')),
      findsOneWidget,
    );
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.byType(Dialog), findsOneWidget);
    expect(
      find.text('Plans linked to this date may need a new date.'),
      findsOneWidget,
    );

    final safeRect = tester.getRect(
      find.byKey(const ValueKey('confirmation-safe-action')),
    );
    final confirmRect = tester.getRect(
      find.byKey(const ValueKey('confirmation-primary-action')),
    );
    expect(safeRect.height, greaterThanOrEqualTo(48));
    expect(confirmRect.height, greaterThanOrEqualTo(48));
    expect(safeRect.left, lessThan(confirmRect.left));
    await tester.tap(find.byKey(const ValueKey('confirmation-safe-action')));
    await tester.pumpAndSettle();
    expect(result, isFalse);
  });

  testWidgets('large text and compact widths stack actions without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.dark(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2)),
          child: child!,
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: TogetherButton(
                label: 'Open confirmation',
                onPressed: () => showTogetherConfirmation(
                  context,
                  title: 'Discard changes?',
                  description: 'Unsaved changes will be lost.',
                  safeLabel: 'Keep editing',
                  confirmLabel: 'Discard',
                  destructive: true,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open confirmation'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final safeRect = tester.getRect(
      find.byKey(const ValueKey('confirmation-safe-action')),
    );
    final confirmRect = tester.getRect(
      find.byKey(const ValueKey('confirmation-primary-action')),
    );
    expect(confirmRect.top, greaterThan(safeRect.bottom));
    expect(tester.getSize(find.byType(Dialog)).width, lessThanOrEqualTo(320));
  });

  testWidgets('ordinary confirmation keeps semantic neutral and sage actions', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.dark(),
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: TogetherButton(
                label: 'Open confirmation',
                onPressed: () => showTogetherConfirmation(
                  context,
                  title: 'Leave this step?',
                  description: 'Your selection will stay unchanged.',
                  safeLabel: 'Stay here',
                  confirmLabel: 'Continue',
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open confirmation'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TogetherButton>(
            find.byKey(const ValueKey('confirmation-primary-action')),
          )
          .variant,
      TogetherButtonVariant.primary,
    );
    expect(
      tester
          .widget<TogetherButton>(
            find.byKey(const ValueKey('confirmation-safe-action')),
          )
          .variant,
      TogetherButtonVariant.secondary,
    );
    await tester.tap(find.byKey(const ValueKey('confirmation-safe-action')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('confirmation respects platform reduced-motion preference', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: TogetherTheme.light(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: TogetherButton(
                label: 'Open confirmation',
                onPressed: () => showTogetherConfirmation(
                  context,
                  title: 'Leave this step?',
                  description: 'Your selection will stay unchanged.',
                  safeLabel: 'Stay here',
                  confirmLabel: 'Continue',
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open confirmation'));
    await tester.pump();
    expect(find.byType(Dialog), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byKey(const ValueKey('confirmation-safe-action')));
    await tester.pump();
    expect(find.byType(Dialog), findsNothing);
  });
}
