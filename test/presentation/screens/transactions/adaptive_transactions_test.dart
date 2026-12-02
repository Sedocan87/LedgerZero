// The Transactions tab on tablets, foldables and small windows: the
// centered column, state kept across resizes, and the mouse and keyboard
// ways to what touch reaches by long press and swipe.
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_zero/core/providers/shared_preferences_provider.dart';
import 'package:ledger_zero/domain/entities/payee.dart';
import 'package:ledger_zero/domain/entities/transaction.dart';
import 'package:ledger_zero/domain/services/transaction_service.dart';
import 'package:ledger_zero/domain/services/undo_service.dart';
import 'package:ledger_zero/l10n/app_localizations.dart';
import 'package:ledger_zero/presentation/providers/database_provider.dart';
import 'package:ledger_zero/presentation/providers/transactions_provider.dart';
import 'package:ledger_zero/presentation/screens/transactions/transactions_screen.dart';
import 'package:ledger_zero/presentation/screens/transactions/widgets/transaction_filter_sheet.dart';
import 'package:ledger_zero/presentation/screens/transactions/widgets/transaction_list_item.dart';
import 'package:ledger_zero/presentation/screens/transactions/widgets/transaction_list_parts.dart';
import 'package:ledger_zero/presentation/widgets/common/adaptive.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/test_database.dart';
import '../../../helpers/window_size.dart';

void dbTestWidgets(String name, Future<void> Function(WidgetTester) body) {
  testWidgets(name, (tester) async {
    await body(tester);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });
}

void main() {
  late TestDatabase t;
  late SharedPreferences prefs;
  late TransactionService service;
  final day = DateTime.utc(2024, 3, 15);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    t = TestDatabase();
    service = TransactionService(
      transactionRepository: t.transactions,
      payeeRepository: t.payees,
      accountRepository: t.accounts,
      undoService: UndoService(),
      unitOfWork: t.unitOfWork,
    );
    await t.addAccount(id: 'checking', name: 'Checking');
    await t.addAccount(id: 'savings', name: 'Savings');
    await t.payees.createPayee(
      Payee(id: 'shop', name: 'Corner Shop', createdAt: DateTime.utc(2024)),
    );
    await service.save(
      TransactionInput(
        accountId: 'checking',
        date: day,
        amount: -50000,
        transferAccountId: 'savings',
      ),
    );
    await service.save(
      TransactionInput(
        accountId: 'checking',
        date: day.subtract(const Duration(days: 1)),
        amount: -1234,
        payeeId: 'shop',
        categoryId: await t.categoryId('Groceries'),
      ),
    );
  });

  tearDown(() => t.close());

  /// Forty more rows of the shop, one a day, so the list scrolls.
  Future<void> addManyRows() async {
    for (var i = 0; i < 40; i++) {
      await t.addTransaction(
        accountId: 'checking',
        amount: -100 - i,
        payeeId: 'shop',
        date: DateTime.utc(2024, 1, 1).add(Duration(days: i)),
      );
    }
  }

  Future<void> pump(
    WidgetTester tester, {
    Size size = TestWindows.phone,
    double textScale = 1,
  }) async {
    await setWindowSize(tester, size);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(t.db),
          sharedPreferencesProvider.overrideWithValue(prefs),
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
          home: const TransactionsScreen(),
        ),
      ),
    );
    await settle(tester);
  }

  Future<List<Transaction>> liveRows(WidgetTester tester) async =>
      (await tester.runAsync(() => t.transactions.getAllTransactions()))!;

  Finder row(String text) =>
      find.ancestor(of: find.text(text), matching: find.byType(InkWell)).first;

  /// Gives the row showing [text] keyboard focus, as Tab would.
  Future<void> focusRow(WidgetTester tester, String text) async {
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    final inRow = find.descendant(
      of: row(text),
      matching: find.byType(ConstrainedBox),
    );
    Focus.of(tester.element(inRow.first)).requestFocus();
    await tester.pump();
  }

  Finder appBarTitle(String text) =>
      find.descendant(of: find.byType(AppBar), matching: find.text(text));

  group('layout', () {
    for (final MapEntry(key: name, value: size) in TestWindows.all.entries) {
      dbTestWidgets('no overflow at $name', (tester) async {
        await tester.runAsync(addManyRows);
        await pump(tester, size: size);
        expect(tester.takeException(), isNull);
        expect(find.byType(TransactionListItem), findsWidgets);
        // The filter sheet fits and reaches its buttons too.
        await tester.tap(find.byTooltip('Filter'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.scrollUntilVisible(
          find.text('Apply'),
          100,
          scrollable: find
              .descendant(
                of: find.byType(TransactionFilterSheet),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Apply'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Apply'));
        await tester.pumpAndSettle();
        expect(find.byType(TransactionFilterSheet), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }

    dbTestWidgets('the empty list scrolls on a small window', (tester) async {
      await tester.runAsync(() async {
        for (final tx in await t.transactions.getAllTransactions()) {
          await t.transactions.deleteTransaction(tx.id);
        }
      });
      await pump(tester, size: TestWindows.smallWindow);
      expect(tester.takeException(), isNull);
      expect(find.text('No transactions'), findsOneWidget);
    });

    dbTestWidgets('rows, day headings and the FAB keep to the centered '
        'column on a tablet', (tester) async {
      await pump(tester, size: TestWindows.tablet);
      final gutter = (TestWindows.tablet.width - kContentMaxWidth) / 2;
      final rowRect = tester.getRect(row('Corner Shop'));
      expect(rowRect.left, gutter);
      expect(rowRect.width, kContentMaxWidth);
      final heading = tester.getRect(find.byType(TransactionDateHeader).first);
      expect(heading.left, gutter);
      expect(heading.width, kContentMaxWidth);
      // The FAB sits at the column's corner, not the window's.
      expect(
        tester.getRect(find.byType(FloatingActionButton)).right,
        TestWindows.tablet.width - gutter - 16,
      );
      // The list itself still spans the window (the gutters scroll).
      expect(
        tester.getSize(find.byType(ListView)).width,
        TestWindows.tablet.width,
      );
    });

    dbTestWidgets('rows span the window on a phone', (tester) async {
      await pump(tester);
      final rowRect = tester.getRect(row('Corner Shop'));
      expect(rowRect.left, 0);
      expect(rowRect.width, TestWindows.phone.width);
      expect(
        tester.getRect(find.byType(FloatingActionButton)).right,
        TestWindows.phone.width - 16,
      );
    });

    dbTestWidgets('the search field is not wider than the column', (
      tester,
    ) async {
      await pump(tester, size: TestWindows.tablet);
      await tester.tap(find.byIcon(Icons.search));
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byType(TextField)).width,
        lessThanOrEqualTo(kContentMaxWidth),
      );
    });

    dbTestWidgets('200 % text on a foldable', (tester) async {
      await tester.runAsync(addManyRows);
      await pump(tester, size: TestWindows.foldableOpen, textScale: 2);
      expect(tester.takeException(), isNull);
      expect(find.byType(TransactionListItem), findsWidgets);
    });
  });

  group('resizing keeps the state', () {
    dbTestWidgets('scroll position and search text', (tester) async {
      await tester.runAsync(addManyRows);
      await pump(tester);
      await tester.tap(find.byIcon(Icons.search));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'corner');
      await tester.pump(TransactionsNotifier.searchDebounce);
      await settle(tester);
      final listState = tester.state<ScrollableState>(
        find.byType(Scrollable).first,
      );
      final screenState = tester.state(find.byType(TransactionsScreen));
      listState.position.jumpTo(600);
      await tester.pump();

      for (final size in [TestWindows.foldableOpen, TestWindows.phone]) {
        await setWindowSize(tester, size);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(tester.state(find.byType(TransactionsScreen)), screenState);
        expect(
          tester.state<ScrollableState>(find.byType(Scrollable).first),
          listState,
        );
        expect(listState.position.pixels, 600);
        expect(find.text('corner'), findsOneWidget);
      }
    });

    dbTestWidgets('a multi-selection', (tester) async {
      await pump(tester);
      await tester.longPress(find.text('Corner Shop'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Transfer to Savings'));
      await tester.pumpAndSettle();
      expect(appBarTitle('2 selected'), findsOneWidget);
      final screenState = tester.state(find.byType(TransactionsScreen));

      for (final size in [TestWindows.tablet, TestWindows.phone]) {
        await setWindowSize(tester, size);
        await tester.pumpAndSettle();
        expect(tester.state(find.byType(TransactionsScreen)), screenState);
        expect(appBarTitle('2 selected'), findsOneWidget);
      }
    });
  });

  group('mouse and keyboard', () {
    dbTestWidgets('a right click starts selecting, like a long press', (
      tester,
    ) async {
      await pump(tester, size: TestWindows.tablet);
      await tester.tap(
        find.text('Corner Shop'),
        buttons: kSecondaryMouseButton,
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      expect(appBarTitle('1 selected'), findsOneWidget);
    });

    dbTestWidgets('the menu key and Shift+F10 start selecting', (tester) async {
      await pump(tester, size: TestWindows.tablet);
      await focusRow(tester, 'Corner Shop');
      await tester.sendKeyEvent(LogicalKeyboardKey.contextMenu);
      await tester.pumpAndSettle();
      expect(appBarTitle('1 selected'), findsOneWidget);

      await tester.tap(find.byTooltip('Close selection'));
      await tester.pumpAndSettle();
      await focusRow(tester, 'Transfer to Savings');
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.f10);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();
      expect(appBarTitle('1 selected'), findsOneWidget);
    });

    dbTestWidgets('Delete on the focused row asks like the swipe, deletes '
        'the transfer\'s two legs and offers Undo', (tester) async {
      await pump(tester, size: TestWindows.tablet);
      await focusRow(tester, 'Transfer to Savings');
      await tester.sendKeyEvent(LogicalKeyboardKey.delete);
      await tester.pumpAndSettle();
      expect(find.text('Delete transaction?'), findsOneWidget);
      expect(
        find.textContaining('The other side of the transfer is deleted too.'),
        findsOneWidget,
      );
      await tester.tap(find.widgetWithText(TextButton, 'Delete'));
      await settle(tester);
      expect(await liveRows(tester), hasLength(1));

      await tester.tap(find.text('Undo'));
      await settle(tester);
      expect(await liveRows(tester), hasLength(3));
    });

    dbTestWidgets('Backspace does the same; Cancel keeps the row', (
      tester,
    ) async {
      await pump(tester, size: TestWindows.tablet);
      await focusRow(tester, 'Corner Shop');
      await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
      await tester.pumpAndSettle();
      expect(find.text('Delete transaction?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await settle(tester);
      expect(await liveRows(tester), hasLength(3));
    });

    dbTestWidgets('a reconciled row is guarded: the dialog warns first', (
      tester,
    ) async {
      await tester.runAsync(
        () => t.addTransaction(
          id: 'locked',
          accountId: 'checking',
          amount: -777,
          payeeId: 'shop',
          date: DateTime.utc(2024, 3, 1),
          cleared: TransactionClearStatus.reconciled,
        ),
      );
      await pump(tester, size: TestWindows.tablet);
      final locked = find.ancestor(
        of: find.text(r'-$7.77'),
        matching: find.byType(TransactionListItem),
      );
      final inRow = find.descendant(
        of: locked,
        matching: find.byType(ConstrainedBox),
      );
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      Focus.of(tester.element(inRow.first)).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.delete);
      await tester.pumpAndSettle();
      expect(
        find.textContaining('already reconciled with a bank statement'),
        findsOneWidget,
      );
      await tester.tap(find.widgetWithText(TextButton, 'Delete'));
      await settle(tester);
      expect(
        (await liveRows(tester)).map((r) => r.id),
        isNot(contains('locked')),
      );

      await tester.tap(find.text('Undo'));
      await settle(tester);
      expect((await liveRows(tester)).map((r) => r.id), contains('locked'));
    });

    dbTestWidgets('the mouse path: right click, then Delete selected', (
      tester,
    ) async {
      await pump(tester, size: TestWindows.tablet);
      await tester.tap(
        find.text('Corner Shop'),
        buttons: kSecondaryMouseButton,
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Delete selected'));
      await tester.pumpAndSettle();
      expect(find.text('Delete transaction?'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'Delete'));
      await settle(tester);
      expect(await liveRows(tester), hasLength(2));
      await tester.tap(find.text('Undo'));
      await settle(tester);
      expect(await liveRows(tester), hasLength(3));
    });

    dbTestWidgets('Delete does nothing while selecting', (tester) async {
      await pump(tester, size: TestWindows.tablet);
      await tester.longPress(find.text('Corner Shop'));
      await tester.pumpAndSettle();
      await focusRow(tester, 'Corner Shop');
      await tester.sendKeyEvent(LogicalKeyboardKey.delete);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
    });

    dbTestWidgets('Tab goes from row to row through their buttons, '
        'with the focus highlight on the row', (tester) async {
      await pump(tester, size: TestWindows.tablet);
      await focusRow(tester, 'Transfer to Savings');
      // The highlight fades in.
      await tester.pump(const Duration(milliseconds: 300));
      final inRow = find
          .descendant(
            of: row('Transfer to Savings'),
            matching: find.byType(ConstrainedBox),
          )
          .first;
      expect(Focus.of(tester.element(inRow)).hasPrimaryFocus, isTrue);
      // The row's ink shows the theme's focus colour.
      final context = tester.element(inRow);
      expect(
        Material.of(context),
        paints..rect(color: Theme.of(context).focusColor),
      );
      // Next: the row's cleared button (no invisible stop in between),
      // then the next row.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(
        FocusManager.instance.primaryFocus!.context!
            .findAncestorWidgetOfExactType<IconButton>(),
        isNotNull,
      );
    });
  });
}

/// Lets database reads finish and the frames after them build.
Future<void> settle(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  await tester.pumpAndSettle();
}
