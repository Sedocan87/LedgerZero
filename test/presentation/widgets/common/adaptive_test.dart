import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_zero/presentation/widgets/common/adaptive.dart';
import 'package:ledger_zero/presentation/widgets/common/context_menu_keys.dart';
import 'package:ledger_zero/presentation/widgets/common/reorder_handle.dart';
import 'package:ledger_zero/presentation/widgets/common/safe_bottom.dart';

import '../../../helpers/window_size.dart';

void main() {
  test('window width classes follow the Material breakpoints', () {
    expect(WindowWidth.of(360), WindowWidth.compact);
    expect(WindowWidth.of(599.9), WindowWidth.compact);
    expect(WindowWidth.of(600), WindowWidth.medium);
    expect(WindowWidth.of(802), WindowWidth.medium, reason: '1:1 foldable');
    expect(WindowWidth.of(839.9), WindowWidth.medium);
    expect(WindowWidth.of(840), WindowWidth.expanded);
    expect(WindowWidth.of(1280), WindowWidth.expanded);
  });

  test('contentGutter centers content of the maximum width', () {
    expect(kContentMaxWidth, 800);
    expect(contentGutter(360), 0);
    expect(contentGutter(kContentMaxWidth), 0);
    expect(contentGutter(kContentMaxWidth + 100), 50);
    expect(contentGutter(1000, maxWidth: 600), 200);
    expect(contentGutter(double.infinity), 0);
  });

  testWidgets('ContentWidthBuilder measures its own space, not the screen', (
    tester,
  ) async {
    double? gutter;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 500,
            child: ContentWidthBuilder(
              maxWidth: 400,
              builder: (context, g) {
                gutter = g;
                return const SizedBox.expand();
              },
            ),
          ),
        ),
      ),
    );
    expect(gutter, 50);
  });

  testWidgets('ContentWidth caps and centers its child', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: ContentWidth(
          maxWidth: 300,
          child: SizedBox(key: Key('c'), width: double.infinity, height: 10),
        ),
      ),
    );
    final box = tester.getRect(find.byKey(const Key('c')));
    expect(box.width, 300);
    expect(box.center.dx, 400, reason: 'the test surface is 800 wide');
  });

  testWidgets('ContentWidth with heightFactor 1 takes only its child height', (
    tester,
  ) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          children: [
            ContentWidth(
              key: Key('w'),
              heightFactor: 1,
              child: SizedBox(width: double.infinity, height: 40),
            ),
          ],
        ),
      ),
    );
    expect(tester.getSize(find.byKey(const Key('w'))).height, 40);
  });

  testWidgets('the content column is 800 wide on a tablet, full on a phone', (
    tester,
  ) async {
    Future<Rect> column(Size size) async {
      await setWindowSize(tester, size);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ContentWidthBuilder(
              builder: (context, gutter) => ListView(
                padding: EdgeInsets.symmetric(horizontal: gutter),
                children: const [SizedBox(key: Key('row'), height: 48)],
              ),
            ),
          ),
        ),
      );
      return tester.getRect(find.byKey(const Key('row')));
    }

    final tablet = await column(TestWindows.tablet);
    expect(tablet.width, kContentMaxWidth);
    expect(tablet.center.dx, TestWindows.tablet.width / 2);
    expect((await column(TestWindows.phone)).width, TestWindows.phone.width);
  });

  testWidgets('the FAB stays at the corner of the centered column', (
    tester,
  ) async {
    Future<Rect> fab(Size size, FloatingActionButtonLocation location) async {
      await setWindowSize(tester, size);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            floatingActionButtonLocation: location,
            floatingActionButton: FloatingActionButton(
              onPressed: () {},
              child: const Icon(Icons.add),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return tester.getRect(find.byType(FloatingActionButton));
    }

    const content = ContentEndFloatFabLocation();
    const standard = FloatingActionButtonLocation.endFloat;
    // A phone: exactly where endFloat puts it.
    expect(
      await fab(TestWindows.phone, content),
      await fab(TestWindows.phone, standard),
    );
    // A tablet: moved in by the gutter, 16 dp inside the column's edge.
    final wide = await fab(TestWindows.tablet, content);
    final gutter = contentGutter(TestWindows.tablet.width);
    expect(gutter, 240);
    expect(wide.right, TestWindows.tablet.width - gutter - 16);
    expect(wide.top, (await fab(TestWindows.tablet, standard)).top);
  });

  testWidgets('a tab app bar lines up with the centered column', (
    tester,
  ) async {
    Future<void> pump(Size size, {EdgeInsets insets = EdgeInsets.zero}) async {
      await setWindowSize(tester, size);
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(size: size, padding: insets),
            child: Scaffold(
              appBar: ContentAlignedAppBar(
                appBar: AppBar(
                  title: const TextField(key: Key('search')),
                  actions: [
                    IconButton(
                      key: const Key('action'),
                      icon: const Icon(Icons.settings),
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    await pump(TestWindows.phone);
    final phoneTitle = tester.getRect(find.byKey(const Key('search')));
    final phoneAction = tester.getRect(find.byKey(const Key('action')));
    final state = tester.state(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'rent');

    // A tablet: title and action moved in by the gutter; the bar itself
    // still spans the window, and the field kept its State and text.
    await pump(TestWindows.tablet);
    final gutter = contentGutter(TestWindows.tablet.width);
    expect(
      tester.getRect(find.byKey(const Key('search'))).left,
      phoneTitle.left + gutter,
    );
    expect(
      tester.getRect(find.byKey(const Key('action'))).right,
      TestWindows.tablet.width -
          gutter -
          (TestWindows.phone.width - phoneAction.right),
    );
    expect(tester.getSize(find.byType(AppBar)).width, TestWindows.tablet.width);
    expect(tester.state(find.byType(TextField)), same(state));
    expect(find.text('rent'), findsOneWidget);

    // An inset at one side (a cutout): the gutters are measured inside it.
    await pump(TestWindows.tablet, insets: const EdgeInsets.only(right: 80));
    final inner = contentGutter(TestWindows.tablet.width - 80);
    expect(
      tester.getRect(find.byKey(const Key('search'))).left,
      phoneTitle.left + inner,
    );

    // Back on a phone: exactly where a plain app bar puts them.
    await pump(TestWindows.phone);
    expect(tester.getRect(find.byKey(const Key('search'))), phoneTitle);
    expect(tester.getRect(find.byKey(const Key('action'))), phoneAction);
  });

  testWidgets('plusSafeBottom adds the navigation bar inset', (tester) async {
    late EdgeInsets padding;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(padding: EdgeInsets.only(bottom: 24)),
        child: Builder(
          builder: (context) {
            padding = const EdgeInsets.all(16).plusSafeBottom(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(padding, const EdgeInsets.fromLTRB(16, 16, 16, 40));
  });

  testWidgets('menu key and Shift+F10 open a row\'s actions', (tester) async {
    var opened = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ContextMenuKeys(
            onMenu: () => opened++,
            child: ListTile(
              autofocus: true,
              title: const Text('Row'),
              onTap: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.contextMenu);
    expect(opened, 1);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.f10);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    expect(opened, 2);
  });

  group('ReorderHandle', () {
    Future<List<String>> pumpList(WidgetTester tester) async {
      final items = ['a', 'b', 'c'];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                void move(int from, int to) =>
                    setState(() => items.insert(to, items.removeAt(from)));
                return ReorderableListView(
                  buildDefaultDragHandles: false,
                  onReorderItem: move,
                  children: [
                    for (final (index, item) in items.indexed)
                      ListTile(
                        key: ValueKey(item),
                        title: Text(item),
                        trailing: ReorderHandle(
                          key: ValueKey('handle.$item'),
                          index: index,
                          count: items.length,
                          onMove: move,
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      );
      return items;
    }

    Future<void> chord(
      WidgetTester tester,
      LogicalKeyboardKey modifier,
      LogicalKeyboardKey key,
    ) async {
      await tester.sendKeyDownEvent(modifier);
      await tester.sendKeyEvent(key);
      await tester.sendKeyUpEvent(modifier);
      await tester.pumpAndSettle();
    }

    bool focused(WidgetTester tester, String item) => Focus.of(
      tester.element(
        find.descendant(
          of: find.byKey(ValueKey('handle.$item')),
          matching: find.byType(Icon),
        ),
      ),
    ).hasPrimaryFocus;

    testWidgets('Alt or Ctrl with an arrow moves the row; the focus follows', (
      tester,
    ) async {
      final items = await pumpList(tester);
      // Tab to the first row's handle.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(focused(tester, 'a'), isTrue);

      await chord(
        tester,
        LogicalKeyboardKey.altLeft,
        LogicalKeyboardKey.arrowDown,
      );
      expect(items, ['b', 'a', 'c']);
      expect(focused(tester, 'a'), isTrue, reason: 'focus moved with the row');

      await chord(
        tester,
        LogicalKeyboardKey.controlLeft,
        LogicalKeyboardKey.arrowDown,
      );
      expect(items, ['b', 'c', 'a']);
      expect(focused(tester, 'a'), isTrue);

      // The last row stays where it is.
      await chord(
        tester,
        LogicalKeyboardKey.altLeft,
        LogicalKeyboardKey.arrowDown,
      );
      expect(items, ['b', 'c', 'a']);

      await chord(
        tester,
        LogicalKeyboardKey.altLeft,
        LogicalKeyboardKey.arrowUp,
      );
      expect(items, ['b', 'a', 'c']);
      expect(focused(tester, 'a'), isTrue);
    });

    testWidgets('a mouse drags the row by its handle at once', (tester) async {
      final items = await pumpList(tester);
      final start = tester.getCenter(find.byKey(const ValueKey('handle.a')));
      final gesture = await tester.startGesture(
        start,
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();
      await gesture.moveBy(const Offset(0, 20));
      await tester.pump();
      await gesture.moveBy(const Offset(0, 100));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
      expect(items.first, isNot('a'));
    });

    testWidgets('the handle is a 48 dp target', (tester) async {
      await pumpList(tester);
      expect(
        tester.getSize(find.byKey(const ValueKey('handle.a'))),
        const Size(48, 48),
      );
    });
  });
}
