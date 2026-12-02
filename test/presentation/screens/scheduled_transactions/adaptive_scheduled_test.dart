// The scheduled transactions list and form at phone, landscape,
// split-screen, foldable and tablet sizes, on a real database.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_zero/core/providers/shared_preferences_provider.dart';
import 'package:ledger_zero/domain/entities/payee.dart';
import 'package:ledger_zero/domain/entities/scheduled_transaction.dart';
import 'package:ledger_zero/presentation/providers/database_provider.dart';
import 'package:ledger_zero/presentation/screens/scheduled_transactions/add_edit_scheduled_transaction_screen.dart';
import 'package:ledger_zero/presentation/screens/scheduled_transactions/scheduled_transactions_screen.dart';
import 'package:ledger_zero/presentation/screens/scheduled_transactions/widgets/scheduled_transaction_list_item.dart';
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

  group('list', () {
    setUp(() async {
      await t.addAccount(
        id: 'acc',
        name: 'Joint current account with a long name',
      );
      await t.payees.createPayee(
        const Payee(id: 'p', name: 'Landlord Property Management'),
      );
      for (var i = 0; i < 12; i++) {
        await t.scheduledTransactions.createScheduledTransaction(
          ScheduledTransaction(
            id: 's$i',
            accountId: 'acc',
            payeeId: 'p',
            amount: -120000 - i,
            frequency: RecurrenceFrequency.monthly,
            interval: 1,
            nextDate: DateTime.utc(2027, 1, 1 + i),
          ),
        );
      }
    });

    testWidgets('fits every window size', (tester) async {
      await setWindowSize(tester, TestWindows.phone);
      await pump(tester, const ScheduledTransactionsScreen());
      await expectFitsEverySize(tester);
      await unmountScreen(tester);
    });

    testWidgets('rows and tabs are a centered column on a tablet, the '
        'button at its corner; they span a phone', (tester) async {
      await setWindowSize(tester, TestWindows.tablet);
      await pump(tester, const ScheduledTransactionsScreen());
      expectCentered(
        tester,
        find.byType(ScheduledTransactionListItem).first,
        width: kContentMaxWidth,
        window: TestWindows.tablet.width,
      );
      expectCentered(
        tester,
        find.byType(TabBar),
        width: kContentMaxWidth,
        window: TestWindows.tablet.width,
      );
      expect(
        tester.getRect(find.byType(FloatingActionButton)).right,
        moreOrLessEquals(
          (TestWindows.tablet.width + kContentMaxWidth) / 2 - 16,
        ),
      );

      await setWindowSize(tester, TestWindows.phone);
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byType(ScheduledTransactionListItem).first).width,
        TestWindows.phone.width,
      );
      expect(
        tester.getSize(find.byType(TabBar)).width,
        TestWindows.phone.width,
      );
      await unmountScreen(tester);
    });

    testWidgets('the tab and the scroll offset survive phone -> foldable -> '
        'phone', (tester) async {
      await setWindowSize(tester, TestWindows.phone);
      await pump(tester, const ScheduledTransactionsScreen());
      await tester.tap(find.text('All Time'));
      await tester.pumpAndSettle();
      ScrollPosition position() => tester
          .state<ScrollableState>(
            find
                .descendant(
                  of: find.byType(ListView).hitTestable().first,
                  matching: find.byType(Scrollable),
                )
                .first,
          )
          .position;
      position().jumpTo(200);
      await tester.pumpAndSettle();

      await setWindowSize(tester, TestWindows.foldableOpen);
      await tester.pumpAndSettle();
      await setWindowSize(tester, TestWindows.phone);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(
        DefaultTabController.of(tester.element(find.byType(TabBar))).index,
        1,
      );
      expect(position().pixels, 200);
      await unmountScreen(tester);
    });

    testWidgets('a row\'s actions open from its menu button, by mouse or '
        'keyboard (no swipe or long-press needed)', (tester) async {
      await pump(tester, const ScheduledTransactionsScreen());
      await tester.tap(find.byType(PopupMenuButton<String>).first);
      await tester.pumpAndSettle();
      expect(find.text('Skip'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Skip'), findsNothing);

      Focus.of(
        tester.element(
          find.descendant(
            of: find.byType(PopupMenuButton<String>).first,
            matching: find.byType(Icon),
          ),
        ),
      ).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text('Skip'), findsOneWidget);
      await unmountScreen(tester);
    });

    testWidgets('200 % text on a foldable', (tester) async {
      await setWindowSize(tester, TestWindows.foldableOpen);
      await pump(tester, const ScheduledTransactionsScreen(), textScale: 2);
      expect(tester.takeException(), isNull);
      await unmountScreen(tester);
    });
  });

  group('form', () {
    setUp(() async {
      await t.addAccount(id: 'acc', name: 'Checking');
    });

    Finder amountField() => find.byKey(scheduledAmountFieldKey);
    Finder memoField() => find.widgetWithText(TextFormField, 'Memo');
    ScrollPosition position(WidgetTester tester) => tester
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
      await pump(tester, const AddEditScheduledTransactionScreen());
      await expectFitsEverySize(tester);
      await unmountScreen(tester);
    });

    testWidgets('a centered column on a tablet; 200 % text on a foldable', (
      tester,
    ) async {
      await setWindowSize(tester, TestWindows.tablet);
      await pump(tester, const AddEditScheduledTransactionScreen());
      expectCentered(
        tester,
        amountField(),
        width: kContentMaxWidth - 32,
        window: TestWindows.tablet.width,
      );
      await unmountScreen(tester);

      await setWindowSize(tester, TestWindows.foldableOpen);
      await pump(
        tester,
        const AddEditScheduledTransactionScreen(),
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
      await unmountScreen(tester);
    });

    testWidgets('typed text and the scroll offset survive landscape -> '
        'foldable -> landscape', (tester) async {
      await setWindowSize(tester, TestWindows.phoneLandscape);
      await pump(tester, const AddEditScheduledTransactionScreen());
      final state = tester.state(
        find.byType(AddEditScheduledTransactionScreen),
      );
      await tester.enterText(amountField(), '12.50');
      await tester.enterText(memoField(), 'Rent');
      // A focused field scrolls itself into view when the window changes
      // (as with the keyboard); without focus the offset stays put.
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump();
      position(tester).jumpTo(100);
      await tester.pumpAndSettle();

      await setWindowSize(tester, TestWindows.foldableOpen);
      await tester.pumpAndSettle();
      await setWindowSize(tester, TestWindows.phoneLandscape);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(
        tester.state(find.byType(AddEditScheduledTransactionScreen)),
        same(state),
      );
      expect(position(tester).pixels, 100);
      expect(find.text('12.50'), findsOneWidget);
      expect(find.text('Rent'), findsOneWidget);
      await unmountScreen(tester);
    });

    testWidgets('400 x 320 with the keyboard up: the form scrolls to its '
        'end and the amount typed at the top is kept', (tester) async {
      await setWindowSize(tester, TestWindows.smallWindow);
      await pump(tester, const AddEditScheduledTransactionScreen());
      await tester.enterText(amountField(), '12.50');
      tester.view.viewInsets = const FakeViewPadding(bottom: 150);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Far past the amount, then back.
      final autoApprove = find.byType(SwitchListTile);
      await tester.ensureVisible(autoApprove);
      await tester.pumpAndSettle();
      expect(autoApprove.hitTestable(), findsOneWidget);
      await tester.ensureVisible(amountField());
      await tester.pumpAndSettle();
      expect(find.text('12.50'), findsOneWidget);
      await unmountScreen(tester);
    });
  });
}
