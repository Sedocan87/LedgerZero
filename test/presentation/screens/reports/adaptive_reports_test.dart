// The Reports tab at phone, landscape, split-screen, foldable and tablet
// sizes, on a real database.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_zero/core/providers/shared_preferences_provider.dart';
import 'package:ledger_zero/presentation/providers/database_provider.dart';
import 'package:ledger_zero/presentation/screens/reports/reports_screen.dart';
import 'package:ledger_zero/presentation/widgets/charts/multi_line_chart.dart';
import 'package:ledger_zero/presentation/widgets/charts/pie_chart.dart';
import 'package:ledger_zero/presentation/widgets/charts/simple_bar_chart.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/adaptive_reports_harness.dart';
import '../../../helpers/test_database.dart';
import '../../../helpers/window_size.dart';

void main() {
  late TestDatabase t;
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    t = TestDatabase();
    final account = await t.addAccount(id: 'acc', name: 'Checking');
    for (final (name, amount) in [
      ('Groceries', -8765),
      ('Rent/Mortgage', -120000),
      ('Dining Out', -4500),
      ('Transportation', -2300),
    ]) {
      await t.addTransaction(
        accountId: account.id,
        amount: amount,
        categoryId: await t.categoryId(name),
      );
    }
    await t.addTransaction(accountId: account.id, amount: 320000);
  });

  tearDown(() => t.close());

  Future<void> pump(WidgetTester tester, {double textScale = 1}) async {
    await pumpRoutedScreen(
      tester,
      const ReportsScreen(),
      overrides: [
        databaseProvider.overrideWithValue(t.db),
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      textScale: textScale,
    );
  }

  /// The column of report cards inside the page's scroll view.
  Finder column() => find
      .descendant(
        of: find.byType(SingleChildScrollView),
        matching: find.byType(Column),
      )
      .first;

  ScrollPosition pagePosition(WidgetTester tester) => tester
      .state<ScrollableState>(
        find
            .descendant(
              of: find.byType(SingleChildScrollView),
              matching: find.byType(Scrollable),
            )
            .first,
      )
      .position;

  testWidgets('fits every window size', (tester) async {
    await setWindowSize(tester, TestWindows.phone);
    await pump(tester);
    await expectFitsEverySize(tester);
    await unmountScreen(tester);
  });

  testWidgets('the cards stay a centered column on a tablet and span the '
      'phone', (tester) async {
    await setWindowSize(tester, TestWindows.tablet);
    await pump(tester);
    // The deliberate 860 dp cap includes the 16 dp padding on each side.
    expectCentered(
      tester,
      column(),
      width: kReportsMaxWidth - 32,
      window: TestWindows.tablet.width,
    );
    // The page itself (and its scrollbar) still spans the window.
    expect(
      tester.getSize(find.byType(SingleChildScrollView)).width,
      TestWindows.tablet.width,
    );

    await setWindowSize(tester, TestWindows.phone);
    await tester.pumpAndSettle();
    expectCentered(
      tester,
      column(),
      width: TestWindows.phone.width - 32,
      window: TestWindows.phone.width,
    );
    await unmountScreen(tester);
  });

  testWidgets('charts keep 200 dp on a phone and a short window and grow '
      'on a tablet', (tester) async {
    double barHeight() => tester
        .getSize(
          find
              .descendant(
                of: find.byType(SimpleBarChart).first,
                matching: find.byType(CustomPaint),
              )
              .first,
        )
        .height;

    await setWindowSize(tester, TestWindows.phone);
    await pump(tester);
    expect(barHeight(), 200);

    // 780 x 360: the chart is no taller than before, so the page scrolls
    // to every chart and none overflows.
    await setWindowSize(tester, TestWindows.phoneLandscape);
    await tester.pumpAndSettle();
    expect(barHeight(), 200);
    for (final chart in [
      find.byType(SimpleBarChart).first,
      find.byType(PieChart),
      find.byType(MultiLineChart).last,
    ]) {
      await tester.ensureVisible(chart);
      await tester.pumpAndSettle();
      final rect = tester.getRect(chart);
      expect(rect.top, greaterThanOrEqualTo(0));
      expect(rect.bottom, lessThanOrEqualTo(TestWindows.phoneLandscape.height));
    }
    expect(tester.takeException(), isNull);

    await setWindowSize(tester, TestWindows.tablet);
    await tester.pumpAndSettle();
    expect(barHeight(), greaterThan(200));
    expect(barHeight(), lessThanOrEqualTo(280));
    await unmountScreen(tester);
  });

  testWidgets('the period, the report chosen for export and the scroll '
      'offset survive phone -> foldable -> phone', (tester) async {
    await setWindowSize(tester, TestWindows.phone);
    await pump(tester);
    final state = tester.state(find.byType(ReportsScreen));

    // Pick a period from the date sheet.
    await tester.tap(find.byTooltip('Date Range'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Last Year'));
    await tester.pumpAndSettle();
    final lastYear = DateTime.now().year - 1;
    // The range capsule: "<1 Jan> - <31 Dec>" of last year.
    final period = find.textContaining(RegExp('$lastYear - .*$lastYear'));
    expect(period, findsOneWidget);

    pagePosition(tester).jumpTo(300);
    await tester.pumpAndSettle();

    // Choose a report in the export dialog, then resize under it.
    await tester.tap(find.byTooltip('Export'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Spending Trends').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Net Worth').last);
    await tester.pumpAndSettle();

    await setWindowSize(tester, TestWindows.foldableOpen);
    await tester.pumpAndSettle();
    await setWindowSize(tester, TestWindows.phone);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(tester.state(find.byType(ReportsScreen)), same(state));
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Net Worth'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(pagePosition(tester).pixels, 300);
    expect(period, findsOneWidget);
    await unmountScreen(tester);
  });

  testWidgets('200 % text on a foldable', (tester) async {
    await setWindowSize(tester, TestWindows.foldableOpen);
    await pump(tester, textScale: 2);
    expect(tester.takeException(), isNull);
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -3000),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await unmountScreen(tester);
  });

  testWidgets('the date sheet and the note dialog fit a 400 x 320 window', (
    tester,
  ) async {
    await setWindowSize(tester, TestWindows.smallWindow);
    await pump(tester);
    await tester.tap(find.byTooltip('Date Range'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    // The last choice is reached by scrolling the sheet.
    await tester.scrollUntilVisible(
      find.text('Custom'),
      50,
      scrollable: find
          .descendant(
            of: find.byType(BottomSheet),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('Custom').hitTestable(), findsOneWidget);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Add Note'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(AlertDialog), findsOneWidget);
    await unmountScreen(tester);
  });
}
