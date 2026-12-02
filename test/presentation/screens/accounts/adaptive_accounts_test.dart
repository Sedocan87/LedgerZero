// The Accounts tab, account detail, reconciliation and the account form on
// tablets, foldables and small windows: the centered column, state kept
// across resizes, the keyboard on short windows, and the colour swatches
// with a hardware keyboard.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ledger_zero/core/providers/shared_preferences_provider.dart';
import 'package:ledger_zero/core/time/calendar_date.dart';
import 'package:ledger_zero/domain/entities/account.dart';
import 'package:ledger_zero/domain/entities/card_payments.dart';
import 'package:ledger_zero/l10n/app_localizations.dart';
import 'package:ledger_zero/presentation/providers/database_provider.dart';
import 'package:ledger_zero/presentation/providers/formatter_provider.dart';
import 'package:ledger_zero/presentation/screens/accounts/account_detail_screen.dart';
import 'package:ledger_zero/presentation/screens/accounts/accounts_screen.dart';
import 'package:ledger_zero/presentation/screens/accounts/add_edit_account_screen.dart';
import 'package:ledger_zero/presentation/screens/accounts/reconciliation_screen.dart';
import 'package:ledger_zero/presentation/screens/accounts/widgets/account_card.dart';
import 'package:ledger_zero/presentation/screens/transactions/widgets/transaction_list_item.dart';
import 'package:ledger_zero/presentation/widgets/common/adaptive.dart';
import 'package:ledger_zero/presentation/widgets/common/app_text_field.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/test_database.dart';
import '../../../helpers/window_size.dart';

void main() {
  late TestDatabase t;
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    t = TestDatabase();
    await t.addAccount(id: 'a', name: 'Checking', startingBalance: 100000);
    await t.addAccount(id: 'b', name: 'Savings', type: AccountType.savings);
    await t.addAccount(
      id: 'visa',
      name: 'Visa',
      type: AccountType.credit,
      startingBalance: -20000,
    );
    await t.addAccount(id: 'c', name: 'Brokerage', onBudget: false);
    await t.budgeting.setCategoryBudgetedAmount(
      CardPayments.categoryId('visa'),
      5000,
      CalendarDate.startOfMonthUtc(CalendarDate.today()),
    );
    for (var i = 0; i < 40; i++) {
      await t.addTransaction(
        accountId: 'visa',
        amount: -100 - i,
        date: DateTime.utc(2026, 1, 1).add(Duration(days: i)),
      );
    }
  });

  tearDown(() => t.close());

  List<Override> overrides() => [
    databaseProvider.overrideWithValue(t.db),
    sharedPreferencesProvider.overrideWithValue(prefs),
    appFormatterProvider.overrideWithValue(
      AppFormatter(locale: 'en', currency: 'USD', decimalSeparator: '.'),
    ),
  ];

  /// Lets database reads finish and the frames after them build.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();
    }
  }

  /// Unmounts the tree (drift streams, timers) before the database closes.
  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  /// Shows [screen] pushed above a plain page, as the app's router does.
  Future<void> pumpPage(
    WidgetTester tester,
    Widget screen, {
    Size size = TestWindows.phone,
    double textScale = 1,
  }) async {
    await setWindowSize(tester, size);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () => context.push('/page'),
              child: const Text('open'),
            ),
          ),
        ),
        GoRoute(path: '/page', builder: (_, _) => screen),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides(),
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await settle(tester);
  }

  final tabletGutter = (TestWindows.tablet.width - kContentMaxWidth) / 2;

  group('accounts tab', () {
    for (final MapEntry(key: name, value: size) in TestWindows.all.entries) {
      testWidgets('no overflow at $name', (tester) async {
        await pumpPage(tester, const AccountsScreen(), size: size);
        expect(tester.takeException(), isNull);
        expect(find.byType(AccountCard), findsWidgets);
        await unmount(tester);
      });
    }

    testWidgets('net worth, headings and rows share the centered column; '
        'the FAB sits at its corner', (tester) async {
      await pumpPage(tester, const AccountsScreen(), size: TestWindows.tablet);
      final row = tester.getRect(find.byType(AccountCard).first);
      expect(row.left, tabletGutter);
      expect(row.width, kContentMaxWidth);
      final netWorth = tester.getRect(
        find.ancestor(of: find.text('Net Worth'), matching: find.byType(Card)),
      );
      expect(netWorth.left, greaterThanOrEqualTo(tabletGutter));
      expect(
        netWorth.right,
        lessThanOrEqualTo(tabletGutter + kContentMaxWidth),
      );
      expect(
        tester.getRect(find.byType(FloatingActionButton)).right,
        TestWindows.tablet.width - tabletGutter - 16,
      );
      // The list spans the window, so the gutters scroll too.
      expect(
        tester.getSize(find.byType(ListView)).width,
        TestWindows.tablet.width,
      );
      await unmount(tester);
    });

    testWidgets('rows span the window on a phone', (tester) async {
      await pumpPage(tester, const AccountsScreen());
      final row = tester.getRect(find.byType(AccountCard).first);
      expect(row.left, 0);
      expect(row.width, TestWindows.phone.width);
      await unmount(tester);
    });

    testWidgets('200 % text on a foldable', (tester) async {
      await pumpPage(
        tester,
        const AccountsScreen(),
        size: TestWindows.foldableOpen,
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
      await unmount(tester);
    });

    testWidgets('resizing keeps the search text and the State', (tester) async {
      await pumpPage(tester, const AccountsScreen());
      await tester.tap(find.byIcon(Icons.search));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'sav');
      await tester.pumpAndSettle();
      final state = tester.state(find.byType(AccountsScreen));
      for (final size in [TestWindows.foldableOpen, TestWindows.phone]) {
        await setWindowSize(tester, size);
        await tester.pumpAndSettle();
        expect(tester.state(find.byType(AccountsScreen)), state);
        expect(find.text('sav'), findsOneWidget);
      }
      await unmount(tester);
    });
  });

  group('account detail', () {
    Widget detail() => const AccountDetailScreen(accountId: 'visa');
    final card = find.byKey(const Key('account.cardPayment'));

    for (final MapEntry(key: name, value: size) in TestWindows.all.entries) {
      testWidgets('no overflow at $name', (tester) async {
        await pumpPage(tester, detail(), size: size);
        expect(tester.takeException(), isNull);
        // The rows are reached by scrolling (below the header on a short
        // window).
        await tester.scrollUntilVisible(
          // The newest row.
          find.byWidgetPredicate(
            (w) => w is TransactionListItem && w.transaction.amount == -139,
          ),
          100,
          scrollable: find.byType(Scrollable).first,
        );
        expect(tester.takeException(), isNull);
        await unmount(tester);
      });
    }

    testWidgets('the header and the rows are centered on a tablet', (
      tester,
    ) async {
      await pumpPage(tester, detail(), size: TestWindows.tablet);
      final row = tester.getRect(find.byType(TransactionListItem).first);
      expect(row.left, tabletGutter);
      expect(row.width, kContentMaxWidth);
      expect(tester.getRect(card).left, tabletGutter + 16);
      expect(tester.getRect(card).width, kContentMaxWidth - 32);
      await unmount(tester);
    });

    testWidgets('on a phone the chart stays above the scrolled list', (
      tester,
    ) async {
      await pumpPage(tester, detail());
      final top = tester.getRect(card).top;
      await tester.drag(
        find.byType(TransactionListItem).first,
        const Offset(0, -400),
      );
      await tester.pumpAndSettle();
      expect(tester.getRect(card).top, top);
      await unmount(tester);
    });

    testWidgets('on a short window the chart scrolls away with the list', (
      tester,
    ) async {
      await pumpPage(tester, detail(), size: TestWindows.phoneLandscape);
      final top = tester.getRect(card).top;
      final scrollable = tester.state<ScrollableState>(
        find.byType(Scrollable).first,
      );
      scrollable.position.jumpTo(300);
      await tester.pumpAndSettle();
      expect(tester.getRect(card).top, top - 300);
      await unmount(tester);
    });

    testWidgets('200 % text on a foldable', (tester) async {
      await pumpPage(
        tester,
        detail(),
        size: TestWindows.foldableOpen,
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
      await unmount(tester);
    });

    testWidgets('resizing keeps the scroll position', (tester) async {
      await pumpPage(tester, detail());
      final scrollable = tester.state<ScrollableState>(
        find.byType(Scrollable).first,
      );
      scrollable.position.jumpTo(250);
      await tester.pumpAndSettle();
      for (final size in [
        TestWindows.foldableOpen,
        TestWindows.phone,
        TestWindows.phoneLandscape,
        TestWindows.phone,
      ]) {
        await setWindowSize(tester, size);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(
          tester.state<ScrollableState>(find.byType(Scrollable).first),
          scrollable,
        );
        expect(scrollable.position.pixels, 250);
      }
      await unmount(tester);
    });

    testWidgets('an empty account scrolls its empty state on a small window', (
      tester,
    ) async {
      await pumpPage(
        tester,
        const AccountDetailScreen(accountId: 'b'),
        size: TestWindows.smallWindow,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('No transactions'), findsOneWidget);
      await unmount(tester);
    });
  });

  group('reconciliation', () {
    Widget reconcile() => const ReconciliationScreen(accountId: 'a');
    final balance = find.byKey(const Key('reconcile.statementBalance'));

    for (final MapEntry(key: name, value: size) in TestWindows.all.entries) {
      testWidgets('no overflow at $name; the button is reachable', (
        tester,
      ) async {
        await pumpPage(tester, reconcile(), size: size);
        expect(tester.takeException(), isNull);
        await tester.scrollUntilVisible(
          find.byKey(const Key('reconcile.confirm')),
          100,
          scrollable: find.byType(Scrollable).first,
        );
        expect(tester.takeException(), isNull);
        await unmount(tester);
      });
    }

    testWidgets('the form is centered on a tablet', (tester) async {
      await pumpPage(tester, reconcile(), size: TestWindows.tablet);
      expect(tester.getRect(balance).left, tabletGutter + 16);
      expect(tester.getRect(balance).width, kContentMaxWidth - 32);
      await unmount(tester);
    });

    testWidgets('the keyboard up on a small window: typing and the button', (
      tester,
    ) async {
      await pumpPage(tester, reconcile(), size: TestWindows.smallWindow);
      tester.view.viewInsets = const FakeViewPadding(bottom: 120);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        balance,
        50,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.enterText(balance, '1000');
      await tester.scrollUntilVisible(
        find.byKey(const Key('reconcile.confirm')),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tester.takeException(), isNull);
      await unmount(tester);
    });

    testWidgets('resizing keeps the typed balance', (tester) async {
      await pumpPage(tester, reconcile());
      await tester.enterText(balance, '1000');
      await tester.pumpAndSettle();
      final state = tester.state(find.byType(ReconciliationScreen));
      for (final size in [TestWindows.foldableOpen, TestWindows.phone]) {
        await setWindowSize(tester, size);
        await tester.pumpAndSettle();
        expect(tester.state(find.byType(ReconciliationScreen)), state);
        expect(find.text('1000'), findsOneWidget);
      }
      await unmount(tester);
    });
  });

  group('account form', () {
    Finder field(String label) => find.widgetWithText(AppTextField, label);
    String fieldText(WidgetTester tester, String label) =>
        tester.widget<AppTextField>(field(label)).controller!.text;
    final create = find.text('Create Account');

    for (final MapEntry(key: name, value: size) in TestWindows.all.entries) {
      testWidgets('no overflow at $name; the button is reachable', (
        tester,
      ) async {
        await pumpPage(tester, const AddEditAccountScreen(), size: size);
        expect(tester.takeException(), isNull);
        await tester.ensureVisible(create);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await unmount(tester);
      });
    }

    for (final (name, size, keyboard) in [
      ('phoneLandscape', TestWindows.phoneLandscape, 150.0),
      ('smallWindow', TestWindows.smallWindow, 120.0),
    ]) {
      testWidgets('with the keyboard up at $name the balance and the button '
          'are reachable', (tester) async {
        await pumpPage(tester, const AddEditAccountScreen(), size: size);
        tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
        addTearDown(tester.view.resetViewInsets);
        await tester.pumpAndSettle();
        await tester.ensureVisible(field('Starting Balance'));
        await tester.enterText(field('Starting Balance'), '12');
        await tester.ensureVisible(create);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await unmount(tester);
      });
    }

    testWidgets('the fields keep to the centered column on a tablet', (
      tester,
    ) async {
      await pumpPage(
        tester,
        const AddEditAccountScreen(),
        size: TestWindows.tablet,
      );
      final name = tester.getRect(field('Account Name'));
      expect(name.left, tabletGutter + 16);
      expect(name.width, kContentMaxWidth - 32);
      await tester.ensureVisible(create);
      await tester.pumpAndSettle();
      expect(tester.getRect(create).center.dx, TestWindows.tablet.width / 2);
      await unmount(tester);
    });

    testWidgets('200 % text on a foldable', (tester) async {
      await pumpPage(
        tester,
        const AddEditAccountScreen(),
        size: TestWindows.foldableOpen,
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(create);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await unmount(tester);
    });

    testWidgets('resizing keeps the State, the typed text, the colour and '
        'the scroll position', (tester) async {
      await pumpPage(tester, const AddEditAccountScreen());
      await tester.enterText(field('Account Name'), 'Wallet');
      await tester.enterText(field('Starting Balance'), '12');
      await tester.ensureVisible(find.byKey(const Key('account.color.2')));
      await tester.tap(find.byKey(const Key('account.color.2')));
      await tester.pumpAndSettle();
      final state = tester.state(find.byType(AddEditAccountScreen));
      final scroll = tester.state<ScrollableState>(
        find.byType(Scrollable).first,
      );
      scroll.position.jumpTo(80);
      await tester.pump();

      for (final size in [
        TestWindows.foldableOpen,
        TestWindows.phone,
        TestWindows.phoneLandscape,
        TestWindows.phone,
      ]) {
        await setWindowSize(tester, size);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(tester.state(find.byType(AddEditAccountScreen)), state);
        expect(fieldText(tester, 'Account Name'), 'Wallet');
        expect(fieldText(tester, 'Starting Balance'), '12');
        expect(
          tester
              .widget<ColorSwatchButton>(
                find.byKey(const Key('account.color.2')),
              )
              .selected,
          isTrue,
        );
        expect(scroll.position.pixels, 80);
      }
      await unmount(tester);
    });

    testWidgets('the colour swatches: 48 dp targets, reached and picked with '
        'the keyboard, a focus ring, their semantics kept', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpPage(tester, const AddEditAccountScreen());
      Finder swatch(int index) => find.byKey(Key('account.color.$index'));
      await tester.ensureVisible(swatch(1));
      await tester.pumpAndSettle();
      expect(tester.getSize(swatch(0)), const Size.square(48));

      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      Focus.of(
        tester.element(
          find
              .descendant(of: swatch(0), matching: find.byType(Container))
              .first,
        ),
      ).requestFocus();
      await tester.pump();
      // Tab moves on to the next swatch; Enter and Space pick it.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final ring = tester.widget<Container>(
        find.descendant(of: swatch(1), matching: find.byType(Container)).first,
      );
      expect(ring.decoration, isA<BoxDecoration>());
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(tester.widget<ColorSwatchButton>(swatch(1)).selected, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(tester.widget<ColorSwatchButton>(swatch(1)).selected, isFalse);

      // Label, button, selected and a tap action, as before.
      await tester.tap(swatch(1));
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.bySemanticsLabel('Color 2')),
        matchesSemantics(
          label: 'Color 2',
          isButton: true,
          isSelected: true,
          hasSelectedState: true,
          isFocusable: true,
          // Still focused from the keyboard above.
          isFocused: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      semantics.dispose();
      await unmount(tester);
    });
  });
}
