// What a budget row opens, with mouse and keyboard and on short or wide
// windows: right click and the menu key open the row's sheet like a
// long-press, Esc closes sheets and dialogs, the calculator takes a
// hardware keyboard, and the sheets and dialogs scroll at 780x360 and
// 400x320 instead of overflowing, also when the window is resized while
// they are open.
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_zero/app/theme.dart';
import 'package:ledger_zero/core/providers/shared_preferences_provider.dart';
import 'package:ledger_zero/core/time/calendar_date.dart';
import 'package:ledger_zero/domain/entities/category.dart';
import 'package:ledger_zero/l10n/app_localizations.dart';
import 'package:ledger_zero/presentation/providers/budget_provider.dart';
import 'package:ledger_zero/presentation/providers/database_provider.dart';
import 'package:ledger_zero/presentation/providers/formatter_provider.dart';
import 'package:ledger_zero/presentation/screens/budget/widgets/budget_calculator.dart';
import 'package:ledger_zero/presentation/screens/budget/widgets/budget_category_row.dart';
import 'package:ledger_zero/presentation/screens/budget/widgets/budget_month_actions.dart';
import 'package:ledger_zero/presentation/screens/budget/widgets/move_money_modal.dart';
import 'package:ledger_zero/presentation/widgets/budget_currency_dialogs.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/test_database.dart';
import '../../../../helpers/window_size.dart';

void main() {
  final month = DateTime.utc(2024, 5);
  late TestDatabase t;
  late SharedPreferences prefs;
  late Category groceries;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    t = TestDatabase();
    await t.addAccount(id: 'a', startingBalance: 100000);
    groceries = (await t.categories.getCategoryById(
      await t.categoryId('Groceries'),
    ))!;
  });

  tearDown(() => t.close());

  /// A Groceries row with $10.00 budgeted, or [child] instead.
  Future<void> pump(WidgetTester tester, {Widget? child}) async {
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
          selectedBudgetMonthProvider.overrideWith((ref) => month),
          appFormatterProvider.overrideWithValue(
            AppFormatter(locale: 'en', currency: 'USD', decimalSeparator: '.'),
          ),
        ],
        child: MaterialApp(
          // The app's theme: it caps the width of dialogs.
          theme: AppTheme.lightTheme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Scaffold(
            body:
                child ??
                BudgetCategoryRow(
                  viewModel: BudgetCategoryViewModel(
                    category: groceries,
                    budgeted: 1000,
                    activity: 0,
                    available: 1000,
                    goalTarget: 0,
                  ),
                ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  }

  Future<int> budgeted() async =>
      (await t.budgets.getBudgetByCategoryAndMonth(
        groceries.id,
        CalendarDate.monthKey(month),
      ))?.budgeted ??
      0;

  final quickActions = find.byKey(const Key('budget.rowActivity'));

  group('row sheet', () {
    testWidgets('a right click opens what a long-press opens; Esc closes '
        'it', (tester) async {
      await pump(tester);
      await tester.tap(find.text('Groceries'), buttons: kSecondaryButton);
      await tester.pumpAndSettle();
      expect(quickActions, findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(quickActions, findsNothing);
      await unmount(tester);
    });

    for (final (name, keys) in [
      ('the menu key', [LogicalKeyboardKey.contextMenu]),
      ('Shift+F10', [LogicalKeyboardKey.shift, LogicalKeyboardKey.f10]),
    ]) {
      testWidgets('$name on the focused row opens its sheet', (tester) async {
        await pump(tester);
        // The row's own focus (the InkWell around the name).
        Focus.of(tester.element(find.text('Groceries'))).requestFocus();
        await tester.pump();
        for (final key in keys) {
          await tester.sendKeyDownEvent(key);
        }
        for (final key in keys.reversed) {
          await tester.sendKeyUpEvent(key);
        }
        await tester.pumpAndSettle();
        expect(quickActions, findsOneWidget);
        await unmount(tester);
      });
    }

    for (final size in [TestWindows.phoneLandscape, TestWindows.smallWindow]) {
      testWidgets('at ${size.width.toInt()}x${size.height.toInt()} the sheet '
          'and Move Money scroll instead of overflowing', (tester) async {
        await setWindowSize(tester, size);
        await pump(tester);
        await tester.longPress(find.text('Groceries'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.ensureVisible(find.text('Move Money'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Move Money'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(MoveMoneyModal), findsOneWidget);
        await tester.ensureVisible(find.text('Save'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await unmount(tester);
      });
    }

    testWidgets('on a tablet the sheet keeps Material\'s width', (
      tester,
    ) async {
      await setWindowSize(tester, TestWindows.tablet);
      await pump(tester);
      await tester.tap(find.text('Groceries'));
      await tester.pumpAndSettle();
      expect(tester.getRect(quickActions).width, lessThanOrEqualTo(640));
      await unmount(tester);
    });
  });

  group('calculator', () {
    Future<void> open(WidgetTester tester) async {
      await tester.tap(find.text('\$10.00').first);
      await tester.pumpAndSettle();
      expect(find.byType(BudgetCalculator), findsOneWidget);
    }

    testWidgets('a hardware keyboard types into it and Enter saves', (
      tester,
    ) async {
      await pump(tester);
      await open(tester);
      for (final key in [
        LogicalKeyboardKey.digit1,
        LogicalKeyboardKey.digit2,
        LogicalKeyboardKey.digit5,
        LogicalKeyboardKey.backspace,
        LogicalKeyboardKey.digit0,
        LogicalKeyboardKey.period,
        LogicalKeyboardKey.digit5,
      ]) {
        await tester.sendKeyEvent(key);
        await tester.pump();
      }
      expect(find.text('120.5'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.byType(BudgetCalculator), findsNothing);
      expect(await budgeted(), 12050);
      await unmount(tester);
    });

    testWidgets('a key pressed with Ctrl, Cmd or Alt is a shortcut, not a '
        'digit', (tester) async {
      await pump(tester);
      await open(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.digit7);
      await tester.sendKeyEvent(LogicalKeyboardKey.digit5);
      await tester.pump();
      expect(find.text('75'), findsOneWidget);
      for (final modifier in [
        LogicalKeyboardKey.controlLeft,
        LogicalKeyboardKey.metaLeft,
        LogicalKeyboardKey.altLeft,
      ]) {
        await tester.sendKeyDownEvent(modifier);
        await tester.sendKeyEvent(LogicalKeyboardKey.digit1, character: '1');
        await tester.sendKeyUpEvent(modifier);
        await tester.pump();
        expect(find.text('75'), findsOneWidget, reason: modifier.keyLabel);
        expect(find.text('751'), findsNothing, reason: modifier.keyLabel);
      }
      await unmount(tester);
    });

    testWidgets('typed arithmetic is evaluated on Enter', (tester) async {
      await pump(tester);
      await open(tester);
      // The pre-filled 10.00 plus 5.
      await tester.sendKeyEvent(LogicalKeyboardKey.numpadAdd, character: '+');
      await tester.sendKeyEvent(LogicalKeyboardKey.numpad5, character: '5');
      await tester.pump();
      expect(find.text('10.00+5'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.numpadEnter);
      await tester.pumpAndSettle();
      expect(await budgeted(), 1500);
      await unmount(tester);
    });

    testWidgets('Esc closes it without saving', (tester) async {
      await pump(tester);
      await open(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.digit7);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(BudgetCalculator), findsNothing);
      expect(await budgeted(), 0);
      await unmount(tester);
    });

    for (final size in [TestWindows.phoneLandscape, TestWindows.smallWindow]) {
      testWidgets('at ${size.width.toInt()}x${size.height.toInt()} it '
          'scrolls and OK is reachable', (tester) async {
        await setWindowSize(tester, size);
        await pump(tester);
        await open(tester);
        expect(tester.takeException(), isNull);
        await tester.tap(find.text('3'));
        await tester.ensureVisible(find.text('OK'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();
        expect(find.byType(BudgetCalculator), findsNothing);
        expect(await budgeted(), 300);
        await unmount(tester);
      });
    }

    testWidgets('survives resizing while open, with what was typed', (
      tester,
    ) async {
      await setWindowSize(tester, TestWindows.phone);
      await pump(tester);
      await open(tester);
      await tester.tap(find.text('4'));
      await tester.pump();
      final state = tester.state(find.byType(BudgetCalculator));
      for (final size in [
        TestWindows.tablet,
        TestWindows.smallWindow,
        TestWindows.phone,
      ]) {
        await setWindowSize(tester, size);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(
          identical(tester.state(find.byType(BudgetCalculator)), state),
          isTrue,
        );
        expect(find.text('4'), findsWidgets);
        if (size == TestWindows.tablet) {
          expect(
            tester.getRect(find.byType(BudgetCalculator)).width,
            lessThanOrEqualTo(640),
          );
        }
      }
      await unmount(tester);
    });
  });

  group('dialogs', () {
    /// Opens [show] from a button and returns its result once it closes.
    Future<Future<T>> openDialog<T>(
      WidgetTester tester,
      Future<T> Function(BuildContext context, WidgetRef ref) show,
    ) async {
      late Future<T> result;
      await pump(
        tester,
        child: Consumer(
          builder: (context, ref, _) => TextButton(
            onPressed: () => result = show(context, ref),
            child: const Text('open'),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      return result;
    }

    testWidgets('Esc closes a dialog (as Cancel)', (tester) async {
      final result = await openDialog(
        tester,
        (context, _) =>
            confirmBudgetCurrencyChange(context, from: 'USD', to: 'EUR'),
      );
      expect(find.byType(AlertDialog), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(await result, isFalse);
      await unmount(tester);
    });

    for (final (name, show)
        in <(String, Future<Object?> Function(BuildContext, WidgetRef))>[
          (
            'currency change',
            (context, _) => confirmBudgetCurrencyChange(
              context,
              from: 'USD, CHF',
              to: 'EUR',
            ),
          ),
          (
            'currency join',
            (context, _) => confirmJoinInBudgetCurrency(
              context,
              accountCurrency: 'CHF',
              budgetCurrency: 'EUR',
            ),
          ),
          (
            'overwrite month',
            (context, ref) => confirmMonthOverwrite(
              context,
              ref,
              month: month,
              message: 'Replace the budget of May 2024 with April? ' * 4,
            ),
          ),
        ]) {
      for (final size in [
        TestWindows.smallWindow,
        TestWindows.phoneLandscape,
        TestWindows.tablet,
      ]) {
        testWidgets('the $name dialog fits ${size.width.toInt()}x'
            '${size.height.toInt()}', (tester) async {
          // A month that is not empty, so the overwrite dialog shows.
          await t.budgeting.setCategoryBudgetedAmount(groceries.id, 100, month);
          await setWindowSize(tester, size);
          await openDialog(tester, show);
          expect(find.byType(AlertDialog), findsOneWidget);
          expect(tester.takeException(), isNull);
          // Its last action is reachable.
          final actions = find.descendant(
            of: find.byType(AlertDialog),
            matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
          );
          await tester.ensureVisible(actions.last);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          // Capped by the theme, not stretched across a tablet.
          expect(
            tester
                .getRect(
                  find
                      .descendant(
                        of: find.byType(AlertDialog),
                        matching: find.byType(Material),
                      )
                      .first,
                )
                .width,
            lessThanOrEqualTo(560),
          );
          await unmount(tester);
        });
      }
    }
  });
}
