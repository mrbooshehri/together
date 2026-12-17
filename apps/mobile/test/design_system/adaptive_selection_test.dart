import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/design_system/design_system.dart';

const options = [
  TogetherSelectionOption(
    id: 'one-id',
    label: 'One',
    description: 'First option',
    searchTerms: ['alpha'],
  ),
  TogetherSelectionOption(
    id: 'two-id',
    label: 'Two',
    description: 'Second option',
    searchTerms: ['beta'],
  ),
  TogetherSelectionOption(
    id: 'disabled-id',
    label: 'Unavailable',
    description: 'Already saved but no longer available',
    enabled: false,
  ),
];

Widget _app({
  required Widget child,
  double width = 390,
  double scale = 1,
  TextDirection direction = TextDirection.ltr,
  ThemeData? theme,
}) => MaterialApp(
  theme: theme ?? TogetherTheme.light(),
  home: Directionality(
    textDirection: direction,
    child: Scaffold(
      body: Center(
        child: SizedBox(width: width, child: child),
      ),
    ),
  ),
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
    child: child!,
  ),
);

void main() {
  testWidgets('inline single uses stable IDs and replaces selection', (
    tester,
  ) async {
    String? selected = 'one-id';
    await tester.pumpWidget(
      _app(
        child: StatefulBuilder(
          builder: (context, setState) => TogetherInlineSingleSelection(
            options: options,
            selectedId: selected,
            onChanged: (id) => setState(() => selected = id),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Two'));
    await tester.pumpAndSettle();
    expect(selected, 'two-id');
    expect(
      tester
          .getSemantics(
            find.byKey(const ValueKey('together-selection-option-two-id')),
          )
          .flagsCollection
          .isSelected,
      Tristate.isTrue,
    );
    await tester.tap(find.text('Two'));
    await tester.pumpAndSettle();
    expect(selected, isNull);
  });

  testWidgets('required inline single cannot be cleared', (tester) async {
    String? selected = 'one-id';
    await tester.pumpWidget(
      _app(
        child: StatefulBuilder(
          builder: (context, setState) => TogetherInlineSingleSelection(
            options: options,
            selectedId: selected,
            required: true,
            onChanged: (id) => setState(() => selected = id),
          ),
        ),
      ),
    );
    await tester.tap(find.text('One'));
    await tester.pumpAndSettle();
    expect(selected, 'one-id');
  });

  testWidgets('inline multiple selection toggles independently and caps size', (
    tester,
  ) async {
    var selected = <String>{'one-id'};
    String? error;
    await tester.pumpWidget(
      _app(
        child: StatefulBuilder(
          builder: (context, setState) => TogetherInlineMultiSelection(
            options: options,
            selectedIds: selected,
            maximumSelection: 2,
            minimumSelection: 1,
            onChanged: (ids) => setState(() => selected = ids),
            onValidationError: (message) => setState(() => error = message),
            error: error,
          ),
        ),
      ),
    );
    await tester.tap(find.text('Two'));
    await tester.pumpAndSettle();
    expect(selected, {'one-id', 'two-id'});
    await tester.tap(find.text('One'));
    await tester.pumpAndSettle();
    expect(selected, {'two-id'});
    await tester.tap(find.text('Two'));
    await tester.pumpAndSettle();
    expect(selected, {'two-id'});
    expect(error, contains('at least 1'));
  });

  testWidgets('single sheet keeps changes provisional until Select', (
    tester,
  ) async {
    String? result = 'one-id';
    var completed = false;
    await tester.pumpWidget(
      _app(
        child: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              final selection = await showTogetherSingleSelectionSheet(
                context: context,
                options: options,
                selectedId: result,
                title: 'Choose one',
              );
              if (selection != null) result = selection.id;
              completed = true;
            },
            child: const Text('Open selector'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open selector'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Two'));
    await tester.pumpAndSettle();
    expect(result, 'one-id');
    expect(completed, isFalse);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(result, 'one-id');
    expect(completed, isTrue);
  });

  testWidgets('single sheet Select commits and optional clear is provisional', (
    tester,
  ) async {
    String? result = 'one-id';
    await tester.pumpWidget(
      _app(
        child: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              final selection = await showTogetherSingleSelectionSheet(
                context: context,
                options: options,
                selectedId: result,
                title: 'Choose one',
              );
              if (selection != null) result = selection.id;
            },
            child: const Text('Open selector'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open selector'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear selection'));
    await tester.pumpAndSettle();
    expect(result, 'one-id');
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    expect(result, isNull);
  });

  testWidgets('single required validation preserves the open draft', (
    tester,
  ) async {
    String? result;
    await tester.pumpWidget(
      _app(
        child: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              final selection = await showTogetherSingleSelectionSheet(
                context: context,
                options: options,
                selectedId: null,
                required: true,
                title: 'Required choice',
              );
              result = selection?.id;
            },
            child: const Text('Open required'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open required'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    expect(find.text('Choose an option.'), findsOneWidget);
    expect(find.text('Required choice'), findsOneWidget);
    await tester.tap(find.text('One'));
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    expect(result, 'one-id');
  });

  testWidgets(
    'search matches identifier and caller terms without losing selection',
    (tester) async {
      Set<String>? result;
      await tester.pumpWidget(
        _app(
          child: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await showTogetherMultiSelectionSheet(
                  context: context,
                  options: options,
                  selectedIds: const {'one-id'},
                  title: 'Search choices',
                  searchEnabled: true,
                );
              },
              child: const Text('Search choices'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Search choices'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TogetherTextField), 'beta');
      await tester.pumpAndSettle();
      expect(find.text('Two'), findsOneWidget);
      expect(find.text('One'), findsNothing);
      expect(find.text('1 selected'), findsOneWidget);
      await tester.tap(find.text('Two'));
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      expect(result, {'one-id', 'two-id'});
    },
  );

  testWidgets('empty collection and no-results are distinct', (tester) async {
    await tester.pumpWidget(
      _app(
        child: Builder(
          builder: (context) => Column(
            children: [
              TextButton(
                onPressed: () => showTogetherSingleSelectionSheet(
                  context: context,
                  options: const [],
                  selectedId: null,
                  title: 'Empty',
                  emptyTitle: 'Nothing here',
                ),
                child: const Text('Empty'),
              ),
              TextButton(
                onPressed: () => showTogetherSingleSelectionSheet(
                  context: context,
                  options: options,
                  selectedId: null,
                  title: 'Search',
                  searchEnabled: true,
                  noResultsTitle: 'No matches',
                ),
                child: const Text('Search'),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('Empty'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing here'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TogetherTextField), 'missing-term');
    await tester.pumpAndSettle();
    expect(find.text('No matches'), findsOneWidget);
    expect(find.text('Nothing here'), findsNothing);
  });

  testWidgets(
    'multi sheet cancel discards, Apply commits, and disabled items stay safe',
    (tester) async {
      var committed = <String>{'one-id'};
      await tester.pumpWidget(
        _app(
          child: StatefulBuilder(
            builder: (context, setState) => Column(
              children: [
                Text(committed.join(',')),
                TextButton(
                  onPressed: () async {
                    final result = await showTogetherMultiSelectionSheet(
                      context: context,
                      options: options,
                      selectedIds: committed,
                      title: 'Multiple',
                      maximumSelection: 2,
                    );
                    if (result != null) setState(() => committed = result);
                  },
                  child: const Text('Open multi'),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open multi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Two'));
      await tester.tap(find.text('Unavailable'));
      await tester.pumpAndSettle();
      expect(committed, {'one-id'});
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(committed, {'one-id'});

      await tester.tap(find.text('Open multi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Two'));
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      expect(committed, {'one-id', 'two-id'});
    },
  );

  testWidgets('Android Back cancels provisional single selection', (
    tester,
  ) async {
    String? result = 'one-id';
    await tester.pumpWidget(
      _app(
        child: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              final selected = await showTogetherSingleSelectionSheet(
                context: context,
                options: options,
                selectedId: result,
                title: 'Back behavior',
              );
              if (selected != null) result = selected.id;
            },
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Two'));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(result, 'one-id');
  });

  testWidgets('outside dismissal leaves the committed selection untouched', (
    tester,
  ) async {
    String? result = 'one-id';
    await tester.pumpWidget(
      _app(
        child: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              final selected = await showTogetherSingleSelectionSheet(
                context: context,
                options: options,
                selectedId: result,
                title: 'Outside dismissal',
              );
              if (selected != null) result = selected.id;
            },
            child: const Text('Open outside test'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open outside test'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Two'));
    await tester.tapAt(const Offset(8, 8));
    await tester.pumpAndSettle();
    expect(result, 'one-id');
    expect(find.text('Outside dismissal'), findsNothing);
  });

  testWidgets('clear all is provisional and preserves the original on Cancel', (
    tester,
  ) async {
    Set<String>? result = const {'one-id', 'two-id'};
    await tester.pumpWidget(
      _app(
        child: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              final selected = await showTogetherMultiSelectionSheet(
                context: context,
                options: options,
                selectedIds: result!,
                title: 'Clear examples',
              );
              if (selected != null) result = selected;
            },
            child: const Text('Open clear test'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open clear test'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear all'));
    await tester.pumpAndSettle();
    expect(find.text('0 selected'), findsOneWidget);
    expect(result, {'one-id', 'two-id'});
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(result, {'one-id', 'two-id'});
  });

  testWidgets('selected unavailable IDs are retained and can be replaced', (
    tester,
  ) async {
    String? committed = 'legacy-id';
    await tester.pumpWidget(
      _app(
        child: StatefulBuilder(
          builder: (context, setState) => TogetherSingleSelectionField(
            label: 'Legacy choice',
            selectedId: committed,
            options: options,
            placeholder: 'Choose',
            unavailableLabel: 'Previous choice unavailable',
            onChanged: (id) => setState(() => committed = id),
          ),
        ),
      ),
    );
    expect(find.text('Previous choice unavailable'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey('together-selection-field-Legacy choice')),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('together-selection-option-legacy-id')),
      findsOneWidget,
    );
    await tester.tap(find.text('Two'));
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    expect(committed, 'two-id');
  });

  testWidgets('adaptive control considers option content and layout', (
    tester,
  ) async {
    const short = [
      TogetherSelectionOption(id: 'a', label: 'One'),
      TogetherSelectionOption(id: 'b', label: 'Two'),
      TogetherSelectionOption(id: 'c', label: 'Three'),
    ];
    const medium = [
      TogetherSelectionOption(id: 'a', label: 'One', description: 'First'),
      TogetherSelectionOption(id: 'b', label: 'Two', description: 'Second'),
      TogetherSelectionOption(id: 'c', label: 'Three', description: 'Third'),
      TogetherSelectionOption(id: 'd', label: 'Four', description: 'Fourth'),
      TogetherSelectionOption(id: 'e', label: 'Five', description: 'Fifth'),
      TogetherSelectionOption(id: 'f', label: 'Six', description: 'Sixth'),
    ];
    await tester.pumpWidget(
      _app(
        child: const TogetherAdaptiveSingleSelection(
          label: 'Short',
          options: short,
          selectedId: 'a',
          onChanged: _ignoreSingle,
        ),
      ),
    );
    expect(find.byType(TogetherInlineSingleSelection), findsOneWidget);
    await tester.pumpWidget(
      _app(
        width: 320,
        scale: 1.5,
        child: const TogetherAdaptiveSingleSelection(
          label: 'Medium',
          options: medium,
          selectedId: 'a',
          onChanged: _ignoreSingle,
        ),
      ),
    );
    expect(
      find.byKey(const ValueKey('together-selection-option-f')),
      findsOneWidget,
    );
    await tester.pumpWidget(
      _app(
        child: TogetherAdaptiveSingleSelection(
          label: 'Long',
          options: [
            for (var index = 0; index < 30; index++)
              TogetherSelectionOption(
                id: 'id-$index',
                label: 'Long option $index',
              ),
          ],
          selectedId: null,
          onChanged: _ignoreSingle,
        ),
      ),
    );
    expect(find.byType(TogetherSingleSelectionField), findsOneWidget);
  });

  testWidgets('large searchable collections build lazily', (tester) async {
    final many = [
      for (var index = 0; index < 400; index++)
        TogetherSelectionOption(id: 'id-$index', label: 'Option $index'),
    ];
    await tester.pumpWidget(
      _app(
        child: Builder(
          builder: (context) => TextButton(
            onPressed: () => showTogetherSingleSelectionSheet(
              context: context,
              options: many,
              selectedId: null,
              title: 'Large list',
              searchEnabled: true,
            ),
            child: const Text('Open large list'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open large list'));
    await tester.pumpAndSettle();
    expect(find.text('Option 0'), findsOneWidget);
    expect(find.text('Option 399'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'adaptive component remains usable across themes directions widths and scale',
    (tester) async {
      for (final dark in [false, true]) {
        for (final direction in [TextDirection.ltr, TextDirection.rtl]) {
          for (final width in [320.0, 375.0, 390.0, 430.0]) {
            for (final scale in [1.0, 1.5, 2.0]) {
              await tester.pumpWidget(
                _app(
                  width: width,
                  scale: scale,
                  direction: direction,
                  theme: dark ? TogetherTheme.dark() : TogetherTheme.light(),
                  child: TogetherAdaptiveSingleSelection(
                    label: 'Choice',
                    options: options,
                    selectedId: 'one-id',
                    onChanged: _ignoreSingle,
                  ),
                ),
              );
              await tester.pumpAndSettle();
              expect(tester.takeException(), isNull);
            }
          }
        }
      }
    },
  );

  testWidgets('search and sticky footer remain reachable with keyboard open', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        child: Builder(
          builder: (context) => TextButton(
            onPressed: () => showTogetherMultiSelectionSheet(
              context: context,
              options: options,
              selectedIds: const {},
              title: 'Keyboard selection',
              searchEnabled: true,
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TogetherTextField));
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isTrue);
    expect(tester.getRect(find.text('Apply')).bottom, lessThanOrEqualTo(800));
    expect(tester.takeException(), isNull);
  });
}

void _ignoreSingle(String? value) {}
