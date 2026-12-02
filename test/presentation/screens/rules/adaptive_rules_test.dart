// The rule list and the rule form at phone, landscape, split-screen,
// foldable and tablet sizes, on a real database; reordering rules with the
// keyboard and the mouse.
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_zero/core/providers/shared_preferences_provider.dart';
import 'package:ledger_zero/domain/entities/rule.dart';
import 'package:ledger_zero/domain/entities/rules/rule_action.dart';
import 'package:ledger_zero/domain/entities/rules/rule_condition.dart';
import 'package:ledger_zero/presentation/providers/database_provider.dart';
import 'package:ledger_zero/presentation/screens/rules/add_edit_rule_screen.dart';
import 'package:ledger_zero/presentation/screens/rules/rules_screen.dart';
import 'package:ledger_zero/presentation/widgets/common/adaptive.dart';
import 'package:ledger_zero/presentation/widgets/common/reorder_handle.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/adaptive_reports_harness.dart';
import '../../../helpers/test_database.dart';
import '../../../helpers/window_size.dart';

void main() {
  late TestDatabase t;
  late SharedPreferences prefs;

  Rule rule(String id, int priority) => Rule(
    id: id,
    name: 'Rule $id',
    priority: priority,
    isActive: true,
    matchLogic: RuleMatchLogic.and,
    conditions: const [
      RuleCondition(
        type: RuleConditionType.payee,
        operator: RuleConditionOperator.equals,
        value: 'Market',
      ),
    ],
    actions: [RuleAction(type: RuleActionType.setMemo, value: id)],
  );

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
    // Drift streams and the form's load finish in real time.
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
  }

  /// The rule ids by their saved priority.
  Future<List<String>> savedOrder() async => [
    for (final r
        in (await t.rules.getRules())
          ..sort((a, b) => a.priority.compareTo(b.priority)))
      r.id,
  ];

  group('rule list', () {
    setUp(() async {
      for (final (i, id) in ['a', 'b', 'c'].indexed) {
        await t.rules.createRule(rule(id, i));
      }
    });

    testWidgets('fits every window size', (tester) async {
      await setWindowSize(tester, TestWindows.phone);
      await pump(tester, const RulesScreen());
      await expectFitsEverySize(tester);
      await unmountScreen(tester);
    });

    testWidgets('the rows are a centered column on a tablet, the button at '
        'its corner; they span a phone', (tester) async {
      await setWindowSize(tester, TestWindows.tablet);
      await pump(tester, const RulesScreen());
      expectCentered(
        tester,
        find.byType(ListTile).first,
        width: kContentMaxWidth,
        window: TestWindows.tablet.width,
      );
      final columnEnd = (TestWindows.tablet.width + kContentMaxWidth) / 2;
      expect(
        tester.getRect(find.byType(FloatingActionButton)).right,
        moreOrLessEquals(columnEnd - 16),
      );

      await setWindowSize(tester, TestWindows.phone);
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byType(ListTile).first).width,
        TestWindows.phone.width,
      );
      expect(
        tester.getRect(find.byType(FloatingActionButton)).right,
        moreOrLessEquals(TestWindows.phone.width - 16),
      );
      await unmountScreen(tester);
    });

    testWidgets('the list ends above the system navigation bar', (
      tester,
    ) async {
      // 48 dp, in the test window's physical pixels.
      final insets = FakeViewPadding(bottom: 48 * tester.view.devicePixelRatio);
      tester.view
        ..padding = insets
        ..viewPadding = insets;
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.view.resetViewPadding);
      await pump(tester, const RulesScreen());
      final list = tester.widget<ReorderableListView>(
        find.byType(ReorderableListView),
      );
      expect(list.padding!.bottom, 48);
      expect(find.byTooltip('Reorder'), findsNWidgets(3));
      await unmountScreen(tester);
    });

    testWidgets('Alt + arrow on the handle moves a rule and saves the order '
        'as a drag does; the focus follows the rule', (tester) async {
      await pump(tester, const RulesScreen());
      expect(await tester.runAsync(savedOrder), ['a', 'b', 'c']);

      // The handle's own focus node (Shortcuts inside it has another).
      FocusNode handleFocus(int index) => tester
          .widget<Focus>(
            find.descendant(
              of: find.byType(ReorderHandle).at(index),
              matching: find.byWidgetPredicate(
                (w) => w is Focus && w.focusNode?.debugLabel == 'ReorderHandle',
              ),
            ),
          )
          .focusNode!;

      handleFocus(0).requestFocus();
      await tester.pump();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
      expect(await tester.runAsync(savedOrder), ['b', 'a', 'c']);
      expect(handleFocus(1).hasFocus, isTrue);

      // Once more, with Ctrl: the rule goes on to the end.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
      expect(await tester.runAsync(savedOrder), ['b', 'c', 'a']);
      expect(find.text('Rule a'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Rule a')).dy,
        greaterThan(tester.getTopLeft(find.text('Rule c')).dy),
      );
      await unmountScreen(tester);
    });

    testWidgets('a mouse drags the handle at once, with the grab cursor', (
      tester,
    ) async {
      await pump(tester, const RulesScreen());
      expect(
        tester
            .widget<FocusableActionDetector>(
              find
                  .descendant(
                    of: find.byType(ReorderHandle).first,
                    matching: find.byType(FocusableActionDetector),
                  )
                  .first,
            )
            .mouseCursor,
        SystemMouseCursors.grab,
      );
      final rowHeight = tester.getSize(find.byType(ListTile).first).height;
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(ReorderHandle).first),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump(kLongPressTimeout ~/ 4);
      for (var i = 0; i < 10; i++) {
        await gesture.moveBy(Offset(0, rowHeight / 10));
        await tester.pump(const Duration(milliseconds: 20));
      }
      await gesture.up();
      // The drop animates first; the order is saved when it ends.
      await tester.pumpAndSettle();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
      expect(await tester.runAsync(savedOrder), ['b', 'a', 'c']);
      await unmountScreen(tester);
    });
  });

  group('rule form', () {
    testWidgets('fits every window size, also with a few conditions', (
      tester,
    ) async {
      await t.rules.createRule(
        rule('r', 0).copyWith(
          conditions: [
            for (final value in ['Market', 'Bakery', 'Corner Shop'])
              RuleCondition(
                type: RuleConditionType.description,
                operator: RuleConditionOperator.contains,
                value: value,
              ),
          ],
        ),
      );
      await setWindowSize(tester, TestWindows.phone);
      await pump(tester, const AddEditRuleScreen(ruleId: 'r'));
      await expectFitsEverySize(tester);
      await unmountScreen(tester);
    });

    testWidgets('a centered column on a tablet; 200 % text on a foldable', (
      tester,
    ) async {
      await setWindowSize(tester, TestWindows.tablet);
      await pump(tester, const AddEditRuleScreen());
      expectCentered(
        tester,
        find.byType(TextFormField).first,
        width: kContentMaxWidth - 32,
        window: TestWindows.tablet.width,
      );
      await unmountScreen(tester);

      await setWindowSize(tester, TestWindows.foldableOpen);
      await pump(tester, const AddEditRuleScreen(), textScale: 2);
      expect(tester.takeException(), isNull);
      await unmountScreen(tester);
    });

    testWidgets('the typed name and an added condition survive phone -> '
        'foldable -> phone; Enter adds the condition', (tester) async {
      await setWindowSize(tester, TestWindows.phone);
      await pump(tester, const AddEditRuleScreen());
      final state = tester.state(find.byType(AddEditRuleScreen));

      await tester.enterText(find.byType(TextFormField).first, 'Groceries');
      await tester.tap(find.text('Add condition'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextField),
        ),
        'Market',
      );
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Market'), findsOneWidget);

      await setWindowSize(tester, TestWindows.foldableOpen);
      await tester.pumpAndSettle();
      await setWindowSize(tester, TestWindows.phone);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(tester.state(find.byType(AddEditRuleScreen)), same(state));
      expect(find.text('Groceries'), findsOneWidget);
      expect(find.text('Market'), findsOneWidget);
      await unmountScreen(tester);
    });

    testWidgets('the condition dialog fits 400 x 320 with the keyboard up', (
      tester,
    ) async {
      await setWindowSize(tester, TestWindows.smallWindow);
      await pump(tester, const AddEditRuleScreen());
      await tester.tap(find.text('Add condition'));
      await tester.pumpAndSettle();
      tester.view.viewInsets = const FakeViewPadding(bottom: 150);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final add = find.widgetWithText(TextButton, 'Add');
      expect(add.hitTestable(), findsOneWidget);
      await unmountScreen(tester);
    });
  });
}
