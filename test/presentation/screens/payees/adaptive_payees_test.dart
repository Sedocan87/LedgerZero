// The payee list and a payee's page at phone, landscape, split-screen,
// foldable and tablet sizes, on a real database.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_zero/core/providers/shared_preferences_provider.dart';
import 'package:ledger_zero/domain/entities/payee.dart';
import 'package:ledger_zero/presentation/providers/database_provider.dart';
import 'package:ledger_zero/presentation/screens/payees/payee_detail_screen.dart';
import 'package:ledger_zero/presentation/screens/payees/payees_screen.dart';
import 'package:ledger_zero/presentation/screens/payees/widgets/payee_list_item.dart';
import 'package:ledger_zero/presentation/screens/transactions/widgets/transaction_list_item.dart';
import 'package:ledger_zero/presentation/widgets/common/adaptive.dart';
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
    await t.addAccount(id: 'acc', name: 'Checking');
    for (var i = 0; i < 20; i++) {
      await t.payees.createPayee(Payee(id: 'p$i', name: 'Payee $i'));
    }
    for (var i = 0; i < 25; i++) {
      await t.addTransaction(
        accountId: 'acc',
        amount: -1000 - i,
        payeeId: 'p0',
        date: DateTime.utc(2026, 1, 1 + i),
      );
    }
  });

  tearDown(() => t.close());

  Future<void> pump(
    WidgetTester tester,
    Widget screen, {
    double textScale = 1,
  }) async {
    await pumpRoutedScreen(
      tester,
      screen,
      overrides: [
        databaseProvider.overrideWithValue(t.db),
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      textScale: textScale,
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
  }

  ScrollPosition position(WidgetTester tester) =>
      tester.state<ScrollableState>(find.byType(Scrollable).first).position;

  group('payee list', () {
    testWidgets('fits every window size', (tester) async {
      await setWindowSize(tester, TestWindows.phone);
      await pump(tester, const PayeesScreen());
      await expectFitsEverySize(tester);
      await unmountScreen(tester);
    });

    testWidgets('search and rows are a centered column on a tablet; the '
        'list still scrolls from the window edge', (tester) async {
      await setWindowSize(tester, TestWindows.tablet);
      await pump(tester, const PayeesScreen());
      expectCentered(
        tester,
        find.byType(PayeeListItem).first,
        width: kContentMaxWidth,
        window: TestWindows.tablet.width,
      );
      expectCentered(
        tester,
        find.byType(TextField),
        width: kContentMaxWidth - 32,
        window: TestWindows.tablet.width,
      );
      expect(
        tester.getSize(find.byType(ListView)).width,
        TestWindows.tablet.width,
      );

      await setWindowSize(tester, TestWindows.phone);
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byType(PayeeListItem).first).width,
        TestWindows.phone.width,
      );
      await unmountScreen(tester);
    });

    testWidgets('the search text and the scroll offset survive phone -> '
        'foldable -> phone', (tester) async {
      await setWindowSize(tester, TestWindows.phone);
      await pump(tester, const PayeesScreen());
      await tester.enterText(find.byType(TextField), 'Payee');
      await tester.pumpAndSettle();
      FocusManager.instance.primaryFocus?.unfocus();
      final list = find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      );
      tester.state<ScrollableState>(list).position.jumpTo(150);
      await tester.pumpAndSettle();

      await setWindowSize(tester, TestWindows.foldableOpen);
      await tester.pumpAndSettle();
      await setWindowSize(tester, TestWindows.phone);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Payee'), findsOneWidget);
      expect(tester.state<ScrollableState>(list).position.pixels, 150);
      await unmountScreen(tester);
    });
  });

  group('payee page', () {
    testWidgets('fits every window size', (tester) async {
      await setWindowSize(tester, TestWindows.phone);
      await pump(tester, const PayeeDetailScreen(payeeId: 'p0'));
      await expectFitsEverySize(tester);
      await unmountScreen(tester);
    });

    testWidgets('a centered column on a tablet; 200 % text on a foldable', (
      tester,
    ) async {
      await setWindowSize(tester, TestWindows.tablet);
      await pump(tester, const PayeeDetailScreen(payeeId: 'p0'));
      expectCentered(
        tester,
        find.byType(TransactionListItem).first,
        width: kContentMaxWidth,
        window: TestWindows.tablet.width,
      );
      // The stats card (its 16 dp margin included).
      expectCentered(
        tester,
        find.byType(Card).first,
        width: kContentMaxWidth,
        window: TestWindows.tablet.width,
      );
      expect(
        tester.getSize(find.byType(CustomScrollView)).width,
        TestWindows.tablet.width,
      );
      await unmountScreen(tester);

      await setWindowSize(tester, TestWindows.foldableOpen);
      await pump(tester, const PayeeDetailScreen(payeeId: 'p0'), textScale: 2);
      expect(tester.takeException(), isNull);
      await unmountScreen(tester);
    });

    testWidgets('the notes being typed and the scroll offset survive phone '
        '-> foldable -> phone', (tester) async {
      await setWindowSize(tester, TestWindows.phone);
      await pump(tester, const PayeeDetailScreen(payeeId: 'p0'));
      final state = tester.state(find.byType(PayeeDetailScreen));
      final notes = find.widgetWithText(TextFormField, 'Notes');
      await tester.enterText(notes, 'Corner shop');
      await tester.pump();

      await setWindowSize(tester, TestWindows.foldableOpen);
      await tester.pumpAndSettle();
      await setWindowSize(tester, TestWindows.phone);
      await tester.pumpAndSettle();
      expect(tester.state(find.byType(PayeeDetailScreen)), same(state));
      expect(find.text('Corner shop'), findsOneWidget);

      // Saved when the field lets go of the focus; then scroll and resize.
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
      position(tester).jumpTo(400);
      await tester.pumpAndSettle();
      await setWindowSize(tester, TestWindows.foldableOpen);
      await tester.pumpAndSettle();
      await setWindowSize(tester, TestWindows.phone);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(position(tester).pixels, 400);
      expect(
        (await tester.runAsync(() => t.payees.getPayeeById('p0')))!.notes,
        'Corner shop',
      );
      await unmountScreen(tester);
    });

    testWidgets('Enter saves a new name', (tester) async {
      await pump(tester, const PayeeDetailScreen(payeeId: 'p0'));
      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rename'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byType(TextField),
        ),
        'Corner Shop',
      );
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
      expect(
        (await tester.runAsync(() => t.payees.getPayeeById('p0')))!.name,
        'Corner Shop',
      );
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byType(TextField),
        ),
        findsNothing,
      );
      await unmountScreen(tester);
    });
  });
}
