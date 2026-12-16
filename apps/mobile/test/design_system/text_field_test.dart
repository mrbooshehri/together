import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/design_system/design_system.dart';

Widget _app(
  Widget child, {
  ThemeData? theme,
  TextDirection direction = TextDirection.ltr,
  double width = 375,
  double textScale = 1,
}) => MaterialApp(
  theme: theme ?? TogetherTheme.light(),
  home: MediaQuery(
    data: MediaQueryData(
      size: Size(width, 800),
      textScaler: TextScaler.linear(textScale),
    ),
    child: Directionality(
      textDirection: direction,
      child: Scaffold(
        body: Align(
          alignment: AlignmentDirectional.topStart,
          child: SizedBox(width: width, child: child),
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('legacy constructor and decoration remain compatible', (
    tester,
  ) async {
    const leading = Icon(Icons.search);
    const trailing = Icon(Icons.info_outline);
    await tester.pumpWidget(
      _app(
        const TogetherTextField(
          label: 'Name',
          hint: 'Enter a name',
          helper: 'Required',
          leading: leading,
          trailing: trailing,
        ),
      ),
    );

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.enabled, isTrue);
    expect(field.maxLines, 1);
    expect(field.decoration!.labelText, 'Name');
    expect(field.decoration!.hintText, 'Enter a name');
    expect(field.decoration!.helperText, 'Required');
    expect(field.decoration!.prefixIcon, same(leading));
    expect(field.decoration!.suffixIcon, same(trailing));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'focused, disabled, read-only and error states use theme tokens',
    (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        _app(TogetherTextField(label: 'Name', focusNode: focusNode)),
      );
      final palette = TogetherTheme.light().extension<TogetherPalette>()!;
      var field = tester.widget<TextField>(find.byType(TextField));
      expect(
        field.decoration!.focusedBorder!.borderSide.color,
        palette.controlOutline,
      );
      expect(field.decoration!.focusedBorder!.borderSide.width, 1.5);
      await tester.tap(find.byType(TextField));
      await tester.pump();
      expect(focusNode.hasFocus, isTrue);

      await tester.pumpWidget(
        _app(
          TogetherTextField(
            label: 'Name',
            focusNode: focusNode,
            error: 'Required',
          ),
        ),
      );
      field = tester.widget<TextField>(find.byType(TextField));
      expect(field.decoration!.enabledBorder!.borderSide.color, palette.error);
      expect(field.decoration!.helperText, isNull);
      expect(field.decoration!.focusedBorder!.borderSide.color, palette.error);

      await tester.pumpWidget(
        _app(const TogetherTextField(label: 'Read only', readOnly: true)),
      );
      field = tester.widget<TextField>(find.byType(TextField));
      expect(field.readOnly, isTrue);
      expect(field.enabled, isTrue);

      await tester.pumpWidget(
        _app(const TogetherTextField(label: 'Disabled', enabled: false)),
      );
      field = tester.widget<TextField>(find.byType(TextField));
      expect(field.enabled, isFalse);
      expect(
        field.decoration!.disabledBorder!.borderSide.color,
        palette.border,
      );
    },
  );

  testWidgets('clear is opt-in, updates callback and preserves field focus', (
    tester,
  ) async {
    final controller = TextEditingController(text: 'Hello');
    final focusNode = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(focusNode.dispose);
    final changes = <String>[];
    var clearCount = 0;
    await tester.pumpWidget(
      _app(
        TogetherTextField(
          controller: controller,
          focusNode: focusNode,
          label: 'Message',
          clearable: true,
          onChanged: changes.add,
          onClear: () => clearCount++,
        ),
      ),
    );
    expect(find.byTooltip('Clear text'), findsOneWidget);
    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(focusNode.hasFocus, isTrue);
    await tester.tap(find.byTooltip('Clear text'));
    await tester.pump();
    expect(controller.text, isEmpty);
    expect(changes, ['']);
    expect(clearCount, 1);
    expect(focusNode.hasFocus, isTrue);
    expect(find.byTooltip('Clear text'), findsNothing);
  });

  testWidgets('clear stays hidden for disabled, read-only and non-clearable', (
    tester,
  ) async {
    final disabledController = TextEditingController(text: 'value');
    final readOnlyController = TextEditingController(text: 'value');
    addTearDown(disabledController.dispose);
    addTearDown(readOnlyController.dispose);
    for (final field in [
      const TogetherTextField(label: 'Ordinary'),
      TogetherTextField(
        label: 'Disabled',
        controller: disabledController,
        enabled: false,
        clearable: true,
      ),
      TogetherTextField(
        label: 'Read only',
        controller: readOnlyController,
        readOnly: true,
        clearable: true,
      ),
    ]) {
      await tester.pumpWidget(_app(field));
      expect(find.byTooltip('Clear text'), findsNothing);
    }
  });

  testWidgets(
    'maximum length counts grapheme clusters and limits pasted text',
    (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _app(
          TogetherTextField(
            controller: controller,
            label: 'Short note',
            maxLength: 5,
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), 'A👨‍👩‍👧‍👦BCDEF');
      await tester.pump();
      expect(controller.text, 'A👨‍👩‍👧‍👦BCD');
      expect(find.text('5 / 5'), findsOneWidget);
    },
  );

  testWidgets('counter is hidden unless enabled for a limited field', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const Column(
          children: [
            TogetherTextField(label: 'No limit'),
            TogetherTextField(
              label: 'Hidden count',
              maxLength: 20,
              showCounter: false,
            ),
            TogetherTextField(label: 'Visible count', maxLength: 10),
          ],
        ),
      ),
    );
    expect(find.text('0 / 10'), findsOneWidget);
    expect(find.text('0 / 20'), findsNothing);
  });

  testWidgets('multiline field grows then scrolls within its maximum height', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _app(
        TogetherTextField(
          controller: controller,
          label: 'Notes',
          minLines: 1,
          maxLines: null,
          maxHeight: 150,
          prefixText: 'Note',
          suffixText: 'Optional',
        ),
      ),
    );
    final fieldFinder = find.byType(TextField);
    final initialHeight = tester.getSize(fieldFinder).height;
    await tester.enterText(fieldFinder, List.filled(18, 'Line').join('\n'));
    await tester.pump();
    final expandedHeight = tester.getSize(fieldFinder).height;
    expect(expandedHeight, greaterThan(initialHeight));
    expect(expandedHeight, lessThanOrEqualTo(150));
    final internalScrollables = find.descendant(
      of: fieldFinder,
      matching: find.byType(Scrollable),
    );
    expect(internalScrollables, findsOneWidget);
    final scrollable = tester.state<ScrollableState>(internalScrollables);
    expect(scrollable.position.maxScrollExtent, greaterThan(0));
    expect(tester.takeException(), isNull);
  });

  testWidgets('editing rebuild preserves controller selection and cursor', (
    tester,
  ) async {
    final controller = TextEditingController(text: 'Together')
      ..selection = const TextSelection.collapsed(offset: 4);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _app(TogetherTextField(controller: controller, label: 'Title')),
    );
    controller.value = controller.value.copyWith(
      text: 'Together!',
      selection: const TextSelection.collapsed(offset: 5),
    );
    await tester.pump();
    expect(controller.selection, const TextSelection.collapsed(offset: 5));
  });

  testWidgets('prefix suffix and semantic icons follow directionality', (
    tester,
  ) async {
    for (final direction in [TextDirection.ltr, TextDirection.rtl]) {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _app(
          TogetherTextField(
            controller: controller,
            label: 'Website',
            prefixText: 'https://',
            suffixText: '.com',
            semanticIcon: TogetherSymbol.globe,
          ),
          direction: direction,
        ),
      );
      var field = tester.widget<TextField>(find.byType(TextField));
      expect(field.decoration!.prefix, isNotNull);
      expect(field.decoration!.suffix, isNotNull);
      expect(find.text('https://'), findsOneWidget);
      expect(find.text('.com'), findsOneWidget);
      expect(
        find.byIcon(TogetherIconography.of(TogetherSymbol.globe)),
        findsOneWidget,
      );
      // Prefix/suffix stay separate from entered text in either direction.
      await tester.enterText(find.byType(TextField), 'example');
      await tester.pump();
      expect(find.text('example'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
    'multiline prefix and suffix keep 8 dp directional gaps at narrow widths',
    (tester) async {
      for (final width in [320.0, 375.0]) {
        for (final direction in [TextDirection.ltr, TextDirection.rtl]) {
          final controller = TextEditingController(text: 'Hello');
          addTearDown(controller.dispose);
          await tester.pumpWidget(
            _app(
              TogetherTextField(
                controller: controller,
                label: 'Message',
                minLines: 1,
                maxLines: null,
                maxHeight: 160,
                prefixText: 'Note',
                suffixText: 'Optional',
              ),
              direction: direction,
              width: width,
            ),
          );

          final editable = tester
              .state<EditableTextState>(find.byType(EditableText))
              .renderEditable;
          final startCaret = editable
              .getLocalRectForCaret(const TextPosition(offset: 0))
              .shift(editable.localToGlobal(Offset.zero));
          final endCaret = editable
              .getLocalRectForCaret(const TextPosition(offset: 5))
              .shift(editable.localToGlobal(Offset.zero));
          final prefix = tester.getRect(find.text('Note'));
          final suffix = tester.getRect(find.text('Optional'));
          final prefixGap = direction == TextDirection.ltr
              ? startCaret.left - prefix.right
              : prefix.left - startCaret.right;
          final suffixGap = direction == TextDirection.ltr
              ? suffix.left - endCaret.right
              : endCaret.left - suffix.right;

          expect(prefixGap, greaterThanOrEqualTo(TogetherSpacing.x8 - 1));
          expect(suffixGap, greaterThanOrEqualTo(TogetherSpacing.x8 - 1));
          expect(controller.text, 'Hello');
          controller.selection = const TextSelection(
            baseOffset: 1,
            extentOffset: 3,
          );
          await tester.pump();
          expect(
            controller.selection,
            const TextSelection(baseOffset: 1, extentOffset: 3),
          );
          expect(tester.takeException(), isNull);
        }
      }
    },
  );

  testWidgets('trailing action is labeled, reachable and disabled with field', (
    tester,
  ) async {
    var activated = 0;
    await tester.pumpWidget(
      _app(
        TogetherTextField(
          label: 'Search',
          semanticIcon: TogetherSymbol.search,
          trailingActionIcon: const TogetherSymbolIcon(TogetherSymbol.close),
          trailingActionLabel: 'Reset search',
          onTrailingAction: () => activated++,
          clearable: true,
        ),
      ),
    );
    expect(
      find.byIcon(TogetherIconography.of(TogetherSymbol.search)),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Reset search'));
    expect(activated, 1);
    await tester.pumpWidget(
      _app(
        TogetherTextField(
          label: 'Disabled',
          enabled: false,
          trailingActionIcon: Icon(Icons.info_outline),
          trailingActionLabel: 'More information',
          onTrailingAction: _noop,
        ),
      ),
    );
    final disabledAction = find.ancestor(
      of: find.byTooltip('More information'),
      matching: find.byType(IconButton),
    );
    expect(tester.widget<IconButton>(disabledAction).onPressed, isNull);
    await tester.pumpWidget(
      _app(
        TogetherTextField(
          label: 'Read only',
          readOnly: true,
          trailingActionIcon: const Icon(Icons.info_outline),
          trailingActionLabel: 'More information',
          onTrailingAction: _noop,
        ),
      ),
    );
    final readOnlyAction = find.ancestor(
      of: find.byTooltip('More information'),
      matching: find.byType(IconButton),
    );
    expect(tester.widget<IconButton>(readOnlyAction).onPressed, isNull);
  });

  testWidgets(
    'password visibility toggle uses semantic icon and preserves text',
    (tester) async {
      final controller = TextEditingController(text: 'private');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _app(
          TogetherTextField(
            controller: controller,
            label: 'Password',
            semanticIcon: TogetherSymbol.lock,
            obscureText: true,
            showObscureTextToggle: true,
          ),
        ),
      );
      expect(
        tester.widget<TextField>(find.byType(TextField)).obscureText,
        isTrue,
      );
      await tester.tap(find.byTooltip('Show password'));
      await tester.pump();
      expect(
        tester.widget<TextField>(find.byType(TextField)).obscureText,
        isFalse,
      );
      expect(controller.text, 'private');
      expect(find.byTooltip('Hide password'), findsOneWidget);
    },
  );

  testWidgets('error and helper text update as the value is corrected', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    var error = 'Required';
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => _app(
          TogetherTextField(
            controller: controller,
            label: 'Name',
            helper: 'A short name',
            error: error,
            onChanged: (value) =>
                setState(() => error = value.isEmpty ? 'Required' : ''),
          ),
        ),
      ),
    );
    expect(find.text('Required'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Together');
    await tester.pumpAndSettle();
    expect(find.text('Required'), findsNothing);
    expect(find.text('A short name'), findsOneWidget);
  });

  testWidgets('keyboard action is configurable without replacing field state', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    String? submitted;
    await tester.pumpWidget(
      _app(
        TogetherTextField(
          controller: controller,
          label: 'Search',
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.search,
          onSubmitted: (value) => submitted = value,
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'a@example.test');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();
    expect(submitted, 'a@example.test');
    expect(controller.text, 'a@example.test');
  });

  testWidgets('Next and Done actions advance and finish field focus', (
    tester,
  ) async {
    final firstFocus = FocusNode();
    final lastFocus = FocusNode();
    addTearDown(firstFocus.dispose);
    addTearDown(lastFocus.dispose);
    await tester.pumpWidget(
      _app(
        Column(
          children: [
            TogetherTextField(
              label: 'First',
              focusNode: firstFocus,
              textInputAction: TextInputAction.next,
            ),
            TogetherTextField(
              label: 'Last',
              focusNode: lastFocus,
              textInputAction: TextInputAction.done,
            ),
          ],
        ),
      ),
    );
    await tester.tap(find.byType(TextField).first);
    await tester.pump();
    expect(firstFocus.hasFocus, isTrue);
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();
    expect(lastFocus.hasFocus, isTrue);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(lastFocus.hasFocus, isFalse);
  });

  testWidgets('text field fits approved widths, scales, themes and RTL', (
    tester,
  ) async {
    for (final width in [320.0, 375.0, 390.0, 430.0]) {
      for (final scale in [1.0, 1.5, 2.0]) {
        for (final direction in [TextDirection.ltr, TextDirection.rtl]) {
          for (final theme in [TogetherTheme.light(), TogetherTheme.dark()]) {
            await tester.pumpWidget(
              _app(
                TogetherTextField(
                  label: 'Personal note',
                  hint: 'A longer optional thought',
                  prefixText: 'https://',
                  suffixText: '.com',
                  semanticIcon: TogetherSymbol.globe,
                  trailingActionIcon: const Icon(Icons.info_outline),
                  trailingActionLabel: 'Website help',
                  onTrailingAction: _noop,
                  clearable: true,
                  maxLength: 80,
                  maxLines: null,
                  minLines: 1,
                  maxHeight: 150,
                ),
                width: width,
                textScale: scale,
                direction: direction,
                theme: theme,
              ),
            );
            expect(tester.takeException(), isNull);
          }
        }
      }
    }
  });
}

void _noop() {}
