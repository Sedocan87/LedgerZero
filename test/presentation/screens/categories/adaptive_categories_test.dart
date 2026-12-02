// Categories, the category form and the reorder lists on phone, foldable
// and tablet windows: one centered column of at most kContentMaxWidth,
// nothing overflows on short windows, resizing keeps what was typed, and
// rows can be reordered with the keyboard (Alt or Ctrl + arrow keys).
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_zero/l10n/app_localizations.dart';
import 'package:ledger_zero/presentation/providers/database_provider.dart';
import 'package:ledger_zero/presentation/providers/formatter_provider.dart';
import 'package:ledger_zero/presentation/screens/categories/add_edit_category_screen.dart';
import 'package:ledger_zero/presentation/screens/categories/categories_screen.dart';
import 'package:ledger_zero/presentation/screens/categories/reorder_categories_screen.dart';
import 'package:ledger_zero/presentation/screens/categories/reorder_groups_screen.dart';
import 'package:ledger_zero/presentation/widgets/common/adaptive.dart';
import 'package:ledger_zero/presentation/widgets/common/reorder_handle.dart';

import '../../../helpers/test_database.dart';
import '../../../helpers/window_size.dart';

void main() {
  late TestDatabase t;

  setUp(() => t = TestDatabase());
  tearDown(() => t.close());

  /// Pumps a button that opens [screen] (so that its Save can pop), and
  /// opens it.
  Future<void> pump(
    WidgetTester tester,
    Widget screen, {
    double textScale = 1,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(t.db),
          appFormatterProvider.overrideWithValue(
            AppFormatter(locale: 'en', currency: 'USD', decimalSeparator: '.'),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute<void>(builder: (_) => screen)),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  /// Left and width of [finder] on a 1280 dp tablet: the centered column.
  void expectColumn(WidgetTester tester, Finder finder, {double inset = 0}) {
    final rect = tester.getRect(finder);
    const left = (1280 - kContentMaxWidth) / 2;
    expect(rect.left, left + inset);
    expect(rect.width, kContentMaxWidth - 2 * inset);
  }

  final screens = <String, Widget Function()>{
    'categories': () => const CategoriesScreen(),
    'new category': () => const AddEditCategoryScreen(),
    'reorder groups': () => const ReorderGroupsScreen(),
  };

  for (final MapEntry(key: screen, value: build) in screens.entries) {
    for (final MapEntry(key: name, value: size) in TestWindows.all.entries) {
      testWidgets('$screen fits a $name window', (tester) async {
        await setWindowSize(tester, size);
        await pump(tester, build());
        expect(tester.takeException(), isNull);
        // Scrolls to its end.
        await tester.fling(
          find.byType(Scrollable).first,
          const Offset(0, -3000),
          3000,
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await unmount(tester);
      });
    }

    testWidgets('$screen at 200 % text on a foldable', (tester) async {
      await setWindowSize(tester, TestWindows.foldableOpen);
      await pump(tester, build(), textScale: 2);
      expect(tester.takeException(), isNull);
      await unmount(tester);
    });
  }

  testWidgets('categories: one centered column on a tablet, the FAB at its '
      'corner; the list spans a phone', (tester) async {
    await setWindowSize(tester, TestWindows.tablet);
    await pump(tester, const CategoriesScreen());
    expectColumn(tester, find.byType(ExpansionTile).first);
    // The list itself spans the window (its gutters scroll).
    expect(tester.getRect(find.byType(ListView)).width, 1280);
    final fab = tester.getRect(find.byType(FloatingActionButton));
    expect(fab.right, (1280 + kContentMaxWidth) / 2 - 16);

    await setWindowSize(tester, TestWindows.phone);
    await tester.pumpAndSettle();
    final tile = tester.getRect(find.byType(ExpansionTile).first);
    expect(tile.left, 0);
    expect(tile.width, TestWindows.phone.width);
    expect(
      tester.getRect(find.byType(FloatingActionButton)).right,
      TestWindows.phone.width - 16,
    );
    await unmount(tester);
  });

  testWidgets('category form: fields in a centered column on a tablet', (
    tester,
  ) async {
    await setWindowSize(tester, TestWindows.tablet);
    await pump(tester, const AddEditCategoryScreen());
    // 16 dp of padding inside the column, as on a phone.
    expectColumn(tester, find.byType(Form), inset: 16);
    expect(tester.getRect(find.byType(SingleChildScrollView)).width, 1280);
    await unmount(tester);
  });

  testWidgets('category form: resizing phone -> foldable -> phone keeps the '
      'State, the typed name, the picked group and the scroll offset', (
    tester,
  ) async {
    await setWindowSize(tester, TestWindows.phoneLandscape);
    await pump(tester, const AddEditCategoryScreen());
    final state = tester.state(find.byType(AddEditCategoryScreen));
    await tester.enterText(find.byType(TextFormField), 'Pets');
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quality of Life').last);
    await tester.pumpAndSettle();
    final scrollable = find.byType(Scrollable).first;
    tester.state<ScrollableState>(scrollable).position.jumpTo(60);
    await tester.pump();

    // A wider window of the same short height (a window edge dragged):
    // the form still scrolls and keeps its offset.
    for (final size in [const Size(1024, 360), TestWindows.phoneLandscape]) {
      await setWindowSize(tester, size);
      await tester.pumpAndSettle();
      expect(tester.state<ScrollableState>(scrollable).position.pixels, 60);
    }
    // Rotated, unfolded and back: the same State with what was entered.
    for (final size in [
      TestWindows.phone,
      TestWindows.foldableOpen,
      TestWindows.phoneLandscape,
    ]) {
      await setWindowSize(tester, size);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        identical(tester.state(find.byType(AddEditCategoryScreen)), state),
        isTrue,
      );
      expect(find.text('Pets'), findsOneWidget);
      expect(find.text('Quality of Life'), findsOneWidget);
    }
    await unmount(tester);
  });

  group('reorder', () {
    List<String> names(WidgetTester tester) => [
      for (final tile in tester.widgetList<ListTile>(
        find.descendant(
          of: find.byType(ReorderableListView),
          matching: find.byType(ListTile),
        ),
      ))
        (tile.title! as Text).data!,
    ];

    Future<void> moveWithKeys(
      WidgetTester tester,
      String row,
      LogicalKeyboardKey modifier,
      LogicalKeyboardKey arrow,
    ) async {
      final handle = find.descendant(
        of: find.widgetWithText(ListTile, row),
        matching: find.byType(ReorderHandle),
      );
      Focus.of(
        tester.element(
          find.descendant(of: handle, matching: find.byType(Icon)),
        ),
      ).requestFocus();
      await tester.pump();
      await tester.sendKeyDownEvent(modifier);
      await tester.sendKeyEvent(arrow);
      await tester.sendKeyUpEvent(modifier);
      await tester.pumpAndSettle();
    }

    testWidgets('groups: the handle takes focus; Alt+Down moves a group '
        'and Save stores the order', (tester) async {
      await pump(tester, const ReorderGroupsScreen());
      final before = names(tester);
      expect(find.byType(ReorderHandle), findsNWidgets(before.length));

      await moveWithKeys(
        tester,
        before[0],
        LogicalKeyboardKey.altLeft,
        LogicalKeyboardKey.arrowDown,
      );
      // The focus followed the row: a second Alt+Down moves it again.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await tester.pumpAndSettle();
      final moved = [before[1], before[2], before[0], ...before.skip(3)];
      expect(names(tester), moved);

      await tester.tap(find.byTooltip('Save'));
      await tester.pumpAndSettle();
      expect(find.byType(ReorderGroupsScreen), findsNothing);
      final stored = [...await t.categories.getAllCategoryGroups()]
        ..sort((a, b) => (a.sortOrder ?? 0).compareTo(b.sortOrder ?? 0));
      expect([for (final g in stored) g.name], moved);
      await unmount(tester);
    });

    testWidgets('the list ends above the system navigation bar and every '
        'handle has a name', (tester) async {
      // 48 dp, in the test window's physical pixels.
      final insets = FakeViewPadding(bottom: 48 * tester.view.devicePixelRatio);
      tester.view
        ..padding = insets
        ..viewPadding = insets;
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.view.resetViewPadding);
      await pump(tester, const ReorderGroupsScreen());
      final list = tester.widget<ReorderableListView>(
        find.byType(ReorderableListView),
      );
      expect(list.padding!.bottom, 48);
      // Under the mouse and for a screen reader.
      expect(find.byTooltip('Reorder'), findsNWidgets(names(tester).length));
      await unmount(tester);
    });

    testWidgets('categories: Ctrl+Up moves a category and Save stores the '
        'order', (tester) async {
      final groceries = await t.categories.getCategoryById(
        await t.categoryId('Groceries'),
      );
      final groupId = groceries!.categoryGroupId!;
      await pump(tester, ReorderCategoriesScreen(groupId: groupId));
      final before = names(tester);
      final index = before.indexOf('Groceries');
      expect(index, greaterThan(0));

      await moveWithKeys(
        tester,
        'Groceries',
        LogicalKeyboardKey.controlLeft,
        LogicalKeyboardKey.arrowUp,
      );
      final moved = [...before]
        ..removeAt(index)
        ..insert(index - 1, 'Groceries');
      expect(names(tester), moved);

      await tester.tap(find.byTooltip('Save'));
      await tester.pumpAndSettle();
      final stored = [
        for (final c in await t.categories.getAllCategories())
          if (c.categoryGroupId == groupId) c,
      ]..sort((a, b) => (a.sortOrder ?? 0).compareTo(b.sortOrder ?? 0));
      expect([for (final c in stored) c.name], moved);
      await unmount(tester);
    });

    testWidgets('a long-press anywhere on a row still drags it (touch)', (
      tester,
    ) async {
      await pump(tester, const ReorderGroupsScreen());
      final before = names(tester);
      final first = tester.getCenter(find.text(before[0]));
      final second = tester.getRect(find.widgetWithText(ListTile, before[1]));
      final gesture = await tester.startGesture(first);
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 100));
      // One row down, in steps as a finger or mouse moves.
      for (var i = 1; i <= 5; i++) {
        await gesture.moveTo(first + Offset(0, second.height * 1.3 * i / 5));
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.pump(const Duration(milliseconds: 500));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(names(tester).take(2), [before[1], before[0]]);
      await unmount(tester);
    });

    testWidgets('a mouse drags the handle at once (no long-press)', (
      tester,
    ) async {
      await pump(tester, const ReorderGroupsScreen());
      final before = names(tester);
      final handle = find.descendant(
        of: find.widgetWithText(ListTile, before[0]),
        matching: find.byType(ReorderHandle),
      );
      final second = tester.getRect(find.widgetWithText(ListTile, before[1]));
      final start = tester.getCenter(handle);
      final gesture = await tester.startGesture(
        start,
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();
      // One row down, in steps as a finger or mouse moves.
      for (var i = 1; i <= 5; i++) {
        await gesture.moveTo(start + Offset(0, second.height * 1.3 * i / 5));
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.pump(const Duration(milliseconds: 500));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(names(tester).take(2), [before[1], before[0]]);
      await unmount(tester);
    });

    testWidgets('on a tablet the list is a centered column', (tester) async {
      await setWindowSize(tester, TestWindows.tablet);
      await pump(tester, const ReorderGroupsScreen());
      expectColumn(tester, find.byType(ListTile).first);
      await unmount(tester);
    });
  });
}
