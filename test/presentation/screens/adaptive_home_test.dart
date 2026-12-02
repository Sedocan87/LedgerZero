import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_zero/app/theme.dart';
import 'package:ledger_zero/core/constants/dimensions.dart';
import 'package:ledger_zero/core/providers/shared_preferences_provider.dart';
import 'package:ledger_zero/domain/entities/account.dart';
import 'package:ledger_zero/domain/entities/transaction.dart';
import 'package:ledger_zero/l10n/app_localizations.dart';
import 'package:ledger_zero/presentation/providers/backup_providers.dart';
import 'package:ledger_zero/presentation/providers/budget_provider.dart';
import 'package:ledger_zero/presentation/providers/data_providers.dart';
import 'package:ledger_zero/presentation/screens/home_screen.dart';
import 'package:ledger_zero/presentation/widgets/common/adaptive.dart';
import 'package:ledger_zero/presentation/widgets/home/dashboard_stats_widget.dart';
import 'package:ledger_zero/presentation/widgets/home/home_empty_state.dart';
import 'package:ledger_zero/presentation/widgets/home/recent_transactions_widget.dart';
import 'package:ledger_zero/presentation/widgets/home/to_be_budgeted_widget.dart';
import 'package:ledger_zero/services/backup/backup_scheduler.dart';
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/window_size.dart';

class _FakeBackupScheduler extends Mock implements BackupScheduler {
  @override
  Future<void> checkBackupDue() async {}
}

const _checking = Account(
  id: 'a1',
  name: 'Checking',
  type: AccountType.checking,
  balance: 120000,
);

/// Home at every window size: one column, capped and centered on wide
/// windows, the button at the column's corner, scrolling on short windows.
void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  /// Home with accounts (or without), in a page of [pageInset] beside a
  /// stand-in for the navigation rail.
  Future<void> pumpHome(
    WidgetTester tester, {
    bool hasAccounts = true,
    double pageInset = 0,
    double textScale = 1,
  }) async {
    final now = DateTime(2026, 11, 20);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          backupSchedulerProvider.overrideWithValue(_FakeBackupScheduler()),
          hasAccountsProvider.overrideWithValue(AsyncValue.data(hasAccounts)),
          tbbProvider.overrideWith((ref, month) => Future.value(10000)),
          monthlyStatsProvider.overrideWith(
            (ref, month) =>
                Future.value({'income': 200000, 'spending': -50000}),
          ),
          accountsProvider.overrideWith(
            (ref) => Stream.value(hasAccounts ? [_checking] : []),
          ),
          recentTransactionsProvider.overrideWith(
            (ref) => Stream.value([
              for (var i = 0; i < 5; i++)
                Transaction(
                  id: 't$i',
                  accountId: 'a1',
                  date: now.subtract(Duration(days: i)),
                  amount: -1550 - i,
                  approved: true,
                  isDeleted: false,
                  createdAt: now,
                  updatedAt: now,
                  memo: 'Coffee $i',
                ),
            ]),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(width: pageInset),
              const Expanded(child: HomeScreen()),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  final tbb = find.byType(ToBeBudgetedWidget);
  final fab = find.byType(FloatingActionButton);

  final homeScrollable = find
      .descendant(
        of: find.byType(HomeScreen),
        matching: find.byType(Scrollable),
      )
      .first;

  ScrollPosition list(WidgetTester tester) =>
      tester.state<ScrollableState>(homeScrollable).position;

  for (final MapEntry(key: name, value: size) in TestWindows.all.entries) {
    testWidgets('fits at $name, with and without accounts', (tester) async {
      await setWindowSize(tester, size);
      await pumpHome(tester);
      expect(tester.takeException(), isNull);
      expect(tbb, findsOneWidget);
      // The last of the list is reachable.
      await tester.scrollUntilVisible(
        find.text('Coffee 4'),
        100,
        scrollable: homeScrollable,
      );
      expect(tester.takeException(), isNull);

      await pumpHome(tester, hasAccounts: false);
      expect(tester.takeException(), isNull);
      final create = find.text('Create Account');
      await tester.ensureVisible(create);
      await tester.pumpAndSettle();
      expect(tester.getRect(create).bottom, lessThanOrEqualTo(size.height));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the column is capped and centered in the page on a tablet, '
      'with the button at its corner; on a phone it spans the window', (
    tester,
  ) async {
    await setWindowSize(tester, TestWindows.tablet);
    // Beside the 80 dp rail: centered in the page, not the window.
    await pumpHome(tester, pageInset: 80);
    final page = tester.getRect(find.byType(HomeScreen));
    final block = tester.getRect(tbb);
    expect(block.width, kContentMaxWidth - 2 * AppSpacing.md);
    expect(block.center.dx, closeTo(page.center.dx, 0.5));
    expect(tester.getRect(fab).right, block.right);
    // The scroll view still spans the page (the gutters scroll).
    expect(tester.getRect(find.byType(CustomScrollView)).width, page.width);

    await setWindowSize(tester, TestWindows.phone);
    await pumpHome(tester);
    expect(tester.getRect(tbb).left, AppSpacing.md);
    expect(tester.getRect(tbb).right, TestWindows.phone.width - AppSpacing.md);
    expect(
      tester.getRect(fab).right,
      TestWindows.phone.width - kFloatingActionButtonMargin,
    );
  });

  testWidgets('the list ends above the navigation bar when the page gets '
      'the bottom inset (beside the rail)', (tester) async {
    await setWindowSize(tester, TestWindows.foldableOpen);
    const insets = FakeViewPadding(bottom: 48);
    tester.view
      ..padding = insets
      ..viewPadding = insets;
    await pumpHome(tester, pageInset: 80);
    final position = list(tester);
    position.jumpTo(position.maxScrollExtent);
    await tester.pumpAndSettle();
    // The last row, then the room for the button, then the inset.
    final lastRow = tester.getRect(find.text('Coffee 4'));
    expect(
      lastRow.bottom,
      lessThanOrEqualTo(TestWindows.foldableOpen.height - 48 - 80),
    );
  });

  testWidgets('200% text on a wide and a short window', (tester) async {
    for (final size in [TestWindows.tablet, TestWindows.smallWindow]) {
      await setWindowSize(tester, size);
      await pumpHome(tester, textScale: 2);
      expect(tester.takeException(), isNull, reason: '$size');
      await tester.scrollUntilVisible(
        find.text('Coffee 4'),
        100,
        scrollable: homeScrollable,
      );
      expect(tester.takeException(), isNull, reason: '$size');

      await pumpHome(tester, hasAccounts: false, textScale: 2);
      expect(tester.takeException(), isNull, reason: '$size');
      await tester.ensureVisible(find.text('Create Account'));
      await tester.pumpAndSettle();
      // Scrolled into the window, the button is not cut off.
      final button = tester.getRect(find.byType(FilledButton));
      expect(button.top, greaterThanOrEqualTo(0), reason: '$size');
      expect(button.bottom, lessThanOrEqualTo(size.height), reason: '$size');
      expect(find.byType(HomeEmptyState), findsOneWidget);
    }
  });

  testWidgets('resizing keeps the page, its scroll offset and the total '
      'shown in the banner', (tester) async {
    await setWindowSize(tester, TestWindows.phoneLandscape);
    // Two accounts' worth of totals: the banner has pages.
    await pumpHome(tester);
    final home = tester.state(find.byType(HomeScreen));
    final banner = tester.state(tbb);
    // The next total (net worth), then scrolled down a little.
    await tester.tap(tbb);
    await tester.pumpAndSettle();
    expect(find.text('Net Worth'), findsOneWidget);
    list(tester).jumpTo(40);
    await tester.pumpAndSettle();

    for (final size in [
      TestWindows.smallWindow,
      TestWindows.phoneLandscape,
      TestWindows.foldableOpen,
      TestWindows.phone,
      TestWindows.phoneLandscape,
    ]) {
      await setWindowSize(tester, size);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$size');
      expect(tester.state(find.byType(HomeScreen)), same(home));
      expect(tester.state(tbb), same(banner), reason: '$size');
      expect(find.text('Net Worth'), findsOneWidget, reason: '$size');
      if (size.height < 400) {
        // Short windows, where the list is long enough for the offset.
        expect(list(tester).pixels, 40, reason: '$size');
      }
    }
  });

  testWidgets('the banner shows hover and focus, and Enter shows the next '
      'total', (tester) async {
    await setWindowSize(tester, TestWindows.tablet);
    await pumpHome(tester);
    final theme = Theme.of(tester.element(tbb));
    final ink = find.descendant(of: tbb, matching: find.byType(Material));
    final well = find.descendant(of: tbb, matching: find.byType(InkWell));
    expect(ink, findsOneWidget);
    expect(tester.renderObject(ink), isNot(paints..rect()));

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(tbb));
    await tester.pumpAndSettle();
    expect(tester.renderObject(ink), paints..rect(color: theme.hoverColor));
    await mouse.moveTo(Offset.zero);
    await tester.pumpAndSettle();

    // A key press puts the app in keyboard mode, where focus shows.
    await tester.sendKeyEvent(LogicalKeyboardKey.shiftLeft);
    final node = Focus.of(
      tester.element(
        find.descendant(of: well, matching: find.byType(Padding)).first,
      ),
    );
    node.requestFocus();
    await tester.pumpAndSettle();
    expect(node.hasPrimaryFocus, isTrue);
    expect(tester.renderObject(ink), paints..rect(color: theme.focusColor));

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Net Worth'), findsOneWidget);
  });
}
