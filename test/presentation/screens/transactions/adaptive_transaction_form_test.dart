// The transaction form, its pickers and dialogs, and quick add on tablets,
// foldables and small windows: the centered column, state kept across
// resizes, the keyboard on short windows, and hardware-keyboard input.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ledger_zero/core/providers/shared_preferences_provider.dart';
import 'package:ledger_zero/domain/entities/payee.dart';
import 'package:ledger_zero/domain/services/transaction_service_types.dart';
import 'package:ledger_zero/l10n/app_localizations.dart';
import 'package:ledger_zero/presentation/providers/database_provider.dart';
import 'package:ledger_zero/presentation/screens/transactions/add_edit_transaction_screen.dart';
import 'package:ledger_zero/presentation/screens/transactions/form/pickers.dart';
import 'package:ledger_zero/presentation/screens/transactions/form/transaction_dialogs.dart';
import 'package:ledger_zero/presentation/screens/transactions/natural_language_input_screen.dart';
import 'package:ledger_zero/presentation/widgets/common/adaptive.dart';
import 'package:ledger_zero/presentation/widgets/common/app_text_field.dart';
import 'package:ledger_zero/services/nlp/transaction_parser.dart';

import '../../../helpers/window_size.dart';
import 'form_test_harness.dart';

/// Answers every parse with 15.00 for the shop.
class _FixedParser implements TransactionParser {
  @override
  Future<ParsedTransaction> parse(String input) async =>
      ParsedTransaction(amount: 1500, payeeName: 'Corner Shop', confidence: 1);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  final h = FormHarness();
  setUp(h.setUp);
  tearDown(h.tearDown);

  Finder field(String label) => find.widgetWithText(AppTextField, label);
  Finder payeeField() => find.byKey(const Key('payee_field'));

  Future<void> pumpForm(WidgetTester tester, Size size) async {
    await h.pump(
      tester,
      const AddEditTransactionScreen(initialAccountId: 'checking'),
    );
    await setWindowSize(tester, size);
    await h.settle(tester);
  }

  group('transaction form', () {
    for (final MapEntry(key: name, value: size) in TestWindows.all.entries) {
      dbTestWidgets('no overflow at $name, and the end of the form is '
          'reachable', (tester) async {
        await pumpForm(tester, size);
        expect(tester.takeException(), isNull);
        await tester.ensureVisible(find.text('Save & Add Another'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }

    for (final (name, size, keyboard) in [
      ('phoneLandscape', TestWindows.phoneLandscape, 150.0),
      ('smallWindow', TestWindows.smallWindow, 120.0),
    ]) {
      dbTestWidgets('the memo can be reached with the keyboard up at $name', (
        tester,
      ) async {
        await pumpForm(tester, size);
        tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
        addTearDown(tester.view.resetViewInsets);
        await tester.pumpAndSettle();
        await tester.ensureVisible(field('Memo'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.tap(field('Memo'));
        await tester.enterText(field('Memo'), 'bread');
        await tester.pumpAndSettle();
        expect(h.fieldText(tester, 'Memo'), 'bread');
      });
    }

    dbTestWidgets('the fields keep to the centered column on a tablet', (
      tester,
    ) async {
      await pumpForm(tester, TestWindows.tablet);
      final gutter = (TestWindows.tablet.width - kContentMaxWidth) / 2;
      final amount = tester.getRect(field('Amount'));
      expect(amount.left, gutter + 16);
      expect(amount.width, kContentMaxWidth - 32);
      // The scroll view spans the window: its gutters scroll too.
      expect(
        tester.getSize(find.byType(SingleChildScrollView)).width,
        TestWindows.tablet.width,
      );
    });

    dbTestWidgets('the fields span the window on a phone', (tester) async {
      await pumpForm(tester, TestWindows.phone);
      final amount = tester.getRect(field('Amount'));
      expect(amount.left, 16);
      expect(amount.width, TestWindows.phone.width - 32);
    });

    dbTestWidgets('200 % text on a foldable', (tester) async {
      await h.pump(
        tester,
        MediaQuery.withClampedTextScaling(
          minScaleFactor: 2,
          maxScaleFactor: 2,
          child: const AddEditTransactionScreen(initialAccountId: 'checking'),
        ),
      );
      await setWindowSize(tester, TestWindows.foldableOpen);
      await h.settle(tester);
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.text('Save & Add Another'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    dbTestWidgets('resizing keeps the State, the typed text and the scroll '
        'position', (tester) async {
      await pumpForm(tester, TestWindows.phone);
      await tester.enterText(field('Amount'), '12.50');
      await tester.enterText(payeeField(), 'Bakery');
      await tester.enterText(field('Memo'), 'bread');
      await tester.pumpAndSettle();
      final formState = tester.state(find.byType(AddEditTransactionScreen));
      final scroll = tester.state<ScrollableState>(
        find
            .descendant(
              of: find.byType(SingleChildScrollView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      // An offset that stays within the form at every size here (a
      // taller window clamps a larger one).
      scroll.position.jumpTo(60);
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
        expect(tester.state(find.byType(AddEditTransactionScreen)), formState);
        expect(h.fieldText(tester, 'Amount'), '12.50');
        expect(h.fieldText(tester, 'Payee'), 'Bakery');
        expect(h.fieldText(tester, 'Memo'), 'bread');
        expect(scroll.position.pixels, 60);
      }
    });

    dbTestWidgets('the payee suggestions are as wide as the field', (
      tester,
    ) async {
      await pumpForm(tester, TestWindows.tablet);
      await tester.showKeyboard(payeeField());
      await tester.enterText(payeeField(), 'Cor');
      await h.settle(tester);
      final suggestion = find.widgetWithText(ListTile, 'Corner Shop');
      expect(suggestion, findsOneWidget);
      expect(
        tester.getSize(suggestion).width,
        tester.getSize(payeeField()).width,
      );
      expect(
        tester.getTopLeft(suggestion).dx,
        tester.getTopLeft(payeeField()).dx,
      );
    });

    dbTestWidgets('the arrow keys highlight a suggestion and Enter takes it', (
      tester,
    ) async {
      await pumpForm(tester, TestWindows.tablet);
      await tester.showKeyboard(payeeField());
      await tester.enterText(payeeField(), 'Cor');
      await h.settle(tester);
      final suggestion = find.widgetWithText(ListTile, 'Corner Shop');
      expect(tester.widget<ListTile>(suggestion).selected, isFalse);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(tester.widget<ListTile>(suggestion).selected, isTrue);

      await tester.testTextInput.receiveAction(TextInputAction.next);
      await h.settle(tester);
      expect(h.fieldText(tester, 'Payee'), 'Corner Shop');
    });

    dbTestWidgets('with several suggestions the first arrow down highlights '
        'the first one, the next ones move on', (tester) async {
      await h.t.payees.createPayee(
        Payee(id: 'cafe', name: 'Corner Cafe', createdAt: DateTime.utc(2024)),
      );
      await h.t.payees.createPayee(
        Payee(id: 'bar', name: 'Corner Bar', createdAt: DateTime.utc(2024)),
      );
      await pumpForm(tester, TestWindows.tablet);
      await tester.showKeyboard(payeeField());
      await tester.enterText(payeeField(), 'Cor');
      await h.settle(tester);

      // The suggestions in the order they are shown, and which is marked.
      List<ListTile> tiles() => tester
          .widgetList<ListTile>(
            find.descendant(
              of: find.byType(ListView),
              matching: find.byWidgetPredicate(
                (w) =>
                    w is ListTile &&
                    w.title is Text &&
                    (w.title! as Text).data!.startsWith('Corner'),
              ),
            ),
          )
          .toList();
      List<bool> marked() => [for (final t in tiles()) t.selected];
      expect(tiles(), hasLength(3));
      expect(marked(), [false, false, false]);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(marked(), [true, false, false], reason: 'the first one first');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(marked(), [false, true, false]);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(marked(), [false, false, true]);

      // New text hides the highlight; the next arrow down starts at the
      // first suggestion again, not where the highlight was left.
      await tester.enterText(payeeField(), 'Corn');
      await h.settle(tester);
      expect(marked(), [false, false, false]);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(marked(), [true, false, false]);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      final second = (tiles()[1].title! as Text).data!;
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await h.settle(tester);
      expect(h.fieldText(tester, 'Payee'), second);
    });

    dbTestWidgets('typing after the arrows: Enter keeps the typed name', (
      tester,
    ) async {
      await pumpForm(tester, TestWindows.tablet);
      await tester.showKeyboard(payeeField());
      await tester.enterText(payeeField(), 'Cor');
      await h.settle(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.enterText(payeeField(), 'Corn');
      await h.settle(tester);
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await h.settle(tester);
      expect(h.fieldText(tester, 'Payee'), 'Corn');
    });

    dbTestWidgets('Esc goes through the unsaved-changes prompt', (
      tester,
    ) async {
      await pumpForm(tester, TestWindows.tablet);
      await tester.enterText(field('Amount'), '5');
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('unsavedChanges.dialog')), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.byType(AddEditTransactionScreen), findsOneWidget);
    });
  });

  group('pickers', () {
    for (final (name, size) in [
      ('phoneLandscape', TestWindows.phoneLandscape),
      ('smallWindow', TestWindows.smallWindow),
    ]) {
      dbTestWidgets('the category picker fits and scrolls at $name', (
        tester,
      ) async {
        await pumpForm(tester, size);
        await tester.ensureVisible(field('Category'));
        await tester.tap(field('Category'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final rows = find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byType(ListTile),
        );
        expect(rows, findsWidgets);
        for (final row in rows.evaluate()) {
          expect(row.size!.height, greaterThanOrEqualTo(48));
        }
        // The list scrolls to its end.
        final list = find
            .descendant(
              of: find.byType(BottomSheet),
              matching: find.byType(Scrollable),
            )
            .last;
        await tester.drag(list, const Offset(0, -2000));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }

    dbTestWidgets('the picker with the keyboard up on a short window does '
        'not overflow', (tester) async {
      await pumpForm(tester, TestWindows.phoneLandscape);
      await tester.ensureVisible(field('Account'));
      await tester.tap(field('Account'));
      await tester.pumpAndSettle();
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byKey(pickerSearchFieldKey), findsOneWidget);
    });

    dbTestWidgets('an open picker survives a resize with its search text', (
      tester,
    ) async {
      await pumpForm(tester, TestWindows.phone);
      await tester.tap(field('Account'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(pickerSearchFieldKey), 'sav');
      await tester.pumpAndSettle();
      final rows = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(ListTile),
      );
      expect(rows, findsOneWidget);

      for (final size in [TestWindows.tablet, TestWindows.phoneLandscape]) {
        await setWindowSize(tester, size);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('sav'), findsOneWidget);
        expect(rows, findsOneWidget);
        expect(find.widgetWithText(ListTile, 'Savings'), findsOneWidget);
      }
      // Rows are reachable by keyboard: Tab from the search field.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await h.settle(tester);
      expect(h.fieldText(tester, 'Account'), 'Savings');
    });
  });

  group('dialogs', () {
    testWidgets('the delete and reconciled dialogs fit a small window', (
      tester,
    ) async {
      await setWindowSize(tester, TestWindows.smallWindow);
      late BuildContext context;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (c) {
              context = c;
              return const Scaffold();
            },
          ),
        ),
      );
      unawaited(
        confirmTransactionDeletion(
          context,
          selectedCount: 3,
          preview: const DeletionPreview(
            rowCount: 6,
            includesTransfer: true,
            includesSplit: true,
            includesReconciled: true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      unawaited(confirmReconciledChange(context));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
    });
  });

  group('quick add', () {
    Future<void> pumpQuickAdd(WidgetTester tester, Size size) async {
      await setWindowSize(tester, size);
      final router = GoRouter(
        initialLocation: '/quick-add',
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) =>
                const Scaffold(body: Text('list', key: Key('list'))),
            routes: [
              GoRoute(
                path: 'quick-add',
                builder: (context, state) => const NaturalLanguageInputScreen(),
              ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(h.t.db),
            sharedPreferencesProvider.overrideWithValue(h.prefs),
            transactionParserProvider.overrideWithValue(_FixedParser()),
          ],
          child: MaterialApp.router(
            routerConfig: router,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
          ),
        ),
      );
      await h.settle(tester);
    }

    Future<void> typePhrase(WidgetTester tester) async {
      await tester.enterText(find.byType(TextField).first, 'Corner Shop 15');
      await tester.pump(NaturalLanguageInputScreen.parseDelay);
      await h.settle(tester);
    }

    for (final MapEntry(key: name, value: size) in TestWindows.all.entries) {
      dbTestWidgets('no overflow at $name with a preview', (tester) async {
        await pumpQuickAdd(tester, size);
        await typePhrase(tester);
        expect(tester.takeException(), isNull);
        await tester.ensureVisible(find.byKey(quickAddCreateKey));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }

    dbTestWidgets('the column is centered on a tablet', (tester) async {
      await pumpQuickAdd(tester, TestWindows.tablet);
      final gutter = (TestWindows.tablet.width - kContentMaxWidth) / 2;
      final input = tester.getRect(find.byType(TextField).first);
      expect(input.left, gutter + 16);
      expect(input.width, kContentMaxWidth - 32);
    });

    dbTestWidgets('Enter on a hardware keyboard creates the transaction', (
      tester,
    ) async {
      await pumpQuickAdd(tester, TestWindows.tablet);
      await typePhrase(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await h.settle(tester);
      final rows = await h.liveRows(tester);
      expect(rows.single.amount, -1500);
      expect(find.byKey(const Key('list')), findsOneWidget);
    });

    dbTestWidgets('Enter without an amount creates nothing', (tester) async {
      await pumpQuickAdd(tester, TestWindows.tablet);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await h.settle(tester);
      expect(await h.liveRows(tester), isEmpty);
      expect(find.byType(NaturalLanguageInputScreen), findsOneWidget);
    });
  });
}
