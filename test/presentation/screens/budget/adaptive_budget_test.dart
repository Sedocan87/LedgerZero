// The Budget tab at phone, foldable and tablet sizes: one centered column
// of at most kContentMaxWidth (banner, cards, headings and rows), nothing
// overflows on short windows or at 200 % text, and resizing keeps the
// screen's state, scroll position and open search.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_zero/core/providers/shared_preferences_provider.dart';
import 'package:ledger_zero/l10n/app_localizations.dart';
import 'package:ledger_zero/presentation/providers/budget_provider.dart';
import 'package:ledger_zero/presentation/providers/database_provider.dart';
import 'package:ledger_zero/presentation/providers/formatter_provider.dart';
import 'package:ledger_zero/presentation/screens/budget/budget_screen.dart';
import 'package:ledger_zero/presentation/screens/budget/widgets/budget_category_list.dart';
import 'package:ledger_zero/presentation/screens/budget/widgets/budget_category_row.dart';
import 'package:ledger_zero/presentation/screens/budget/widgets/budget_tutorial_banner.dart';
import 'package:ledger_zero/presentation/screens/budget/widgets/salary_prompt.dart';
import 'package:ledger_zero/presentation/screens/budget/widgets/to_be_budgeted_banner.dart';
import 'package:ledger_zero/presentation/widgets/common/adaptive.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/test_database.dart';
import '../../../helpers/window_size.dart';

void main() {
  late TestDatabase t;
  late SharedPreferences prefs;

  /// [cards]: the tutorial banner and the salary prompt show above the
  /// list (a new user's screen); else the list starts under the banner.
  Future<void> setPrefs({bool cards = false}) async {
    SharedPreferences.setMockInitialValues({
      'tutorial_completed_budget_screen_intro': true,
      if (!cards) ...{
        'budget_tutorial_dismissed': true,
        SalaryPrompt.handledKey: true,
      },
    });
    prefs = await SharedPreferences.getInstance();
  }

  setUp(() async {
    await setPrefs();
    t = TestDatabase();
    await t.addAccount(id: 'a', startingBalance: 100000);
  });

  tearDown(() => t.close());

  Future<void> pump(WidgetTester tester, {double textScale = 1}) async {
    // Haptic feedback goes through the platform channel.
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => null,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(t.db),
          sharedPreferencesProvider.overrideWithValue(prefs),
          selectedBudgetMonthProvider.overrideWith(
            (ref) => DateTime.utc(2024, 5),
          ),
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
          home: const BudgetScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  }

  final budgetScrollable = find.descendant(
    of: find.byType(CustomScrollView),
    matching: find.byType(Scrollable),
  );

  ScrollPosition position(WidgetTester tester) =>
      tester.state<ScrollableState>(budgetScrollable.first).position;

  for (final MapEntry(key: name, value: size) in TestWindows.all.entries) {
    testWidgets('fits a $name window and scrolls to its end', (tester) async {
      await setPrefs(cards: true);
      await setWindowSize(tester, size);
      await pump(tester);
      expect(tester.takeException(), isNull);
      expect(find.byType(BudgetTutorialBanner), findsOneWidget);

      // The end of the list is reachable (totals footer).
      await tester.scrollUntilVisible(
        find.byType(BudgetSummaryFooter),
        300,
        scrollable: budgetScrollable.first,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await unmount(tester);
    });
  }

  testWidgets('on a tablet the banner, headings and rows share one centered '
      'column of kContentMaxWidth; the scroll view spans the window', (
    tester,
  ) async {
    await setWindowSize(tester, TestWindows.tablet);
    await pump(tester);
    const width = 1280.0;
    const left = (width - kContentMaxWidth) / 2;

    final row = tester.getRect(find.byType(BudgetCategoryRow).first);
    expect(row.width, kContentMaxWidth);
    expect(row.left, left);
    final header = tester.getRect(find.byType(BudgetListHeader));
    expect(header.left, left);
    expect(header.width, kContentMaxWidth);
    // The banner keeps its 16 dp inset inside the column.
    final banner = tester.getRect(find.byType(ToBeBudgetedBanner));
    expect(banner.left, left + 16);
    expect(banner.right, left + kContentMaxWidth - 16);
    // The gutters belong to the scroll view (they scroll; the scrollbar is
    // at the window's edge).
    expect(tester.getRect(find.byType(CustomScrollView)).width, width);
    // Wide enough for the Activity column.
    expect(find.text('ACTIVITY'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('on a phone the rows span the window as before', (tester) async {
    await setWindowSize(tester, TestWindows.phone);
    await pump(tester);
    final row = tester.getRect(find.byType(BudgetCategoryRow).first);
    expect(row.left, 0);
    expect(row.width, TestWindows.phone.width);
    expect(find.text('ACTIVITY'), findsNothing);
    await unmount(tester);
  });

  // The amount columns are measured from the width the rows get: from a
  // narrow 320 dp window to the full column, at normal and double text.
  for (final (size, scale) in [
    (TestWindows.foldableOpen, 2.0),
    (TestWindows.smallWindow, 2.0),
    (const Size(320, 640), 2.0),
    (const Size(320, 640), 1.0),
    (const Size(800, 640), 2.0),
  ]) {
    testWidgets('text at ${(scale * 100).toInt()} % at '
        '${size.width.toInt()}x${size.height.toInt()} does not overflow', (
      tester,
    ) async {
      await setWindowSize(tester, size);
      await pump(tester, textScale: scale);
      expect(tester.takeException(), isNull);
      await tester.scrollUntilVisible(
        find.byType(BudgetSummaryFooter),
        300,
        scrollable: budgetScrollable.first,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await unmount(tester);
    });
  }

  testWidgets('the bottom padding includes the system navigation bar '
      '(the rail does not take it)', (tester) async {
    await setWindowSize(tester, TestWindows.tablet);
    tester.view.padding = const FakeViewPadding(bottom: 48);
    addTearDown(tester.view.resetPadding);
    await pump(tester);
    await tester.scrollUntilVisible(
      find.byType(BudgetSummaryFooter),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    final scroll = position(tester);
    scroll.jumpTo(scroll.maxScrollExtent);
    await tester.pumpAndSettle();
    final footer = tester.getRect(find.byType(BudgetSummaryFooter));
    // 80 dp of room under the totals, above the 48 dp bar.
    expect(footer.bottom, TestWindows.tablet.height - 48 - 80);
    await unmount(tester);
  });

  testWidgets('resizing phone -> foldable -> phone keeps the State, the '
      'scroll offset, a collapsed group and the search', (tester) async {
    await setWindowSize(tester, TestWindows.phone);
    await pump(tester);
    final state = tester.state(find.byType(BudgetScreen));

    // Search open with a query, a group folded away, scrolled a little.
    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'e');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Immediate Obligations'));
    await tester.pumpAndSettle();
    position(tester).jumpTo(100);
    await tester.pumpAndSettle();
    final offset = position(tester).pixels;
    expect(offset, 100);
    // The folded group stays folded (Rent/Mortgage matches the search).
    expect(find.text('Immediate Obligations'), findsOneWidget);
    expect(find.text('Rent/Mortgage'), findsNothing);

    for (final size in [TestWindows.foldableOpen, TestWindows.phone]) {
      await setWindowSize(tester, size);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(identical(tester.state(find.byType(BudgetScreen)), state), isTrue);
      expect(position(tester).pixels, offset);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'e',
      );
      expect(find.text('Immediate Obligations'), findsOneWidget);
      expect(find.text('Rent/Mortgage'), findsNothing);
    }
    await unmount(tester);
  });
}
