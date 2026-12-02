// The ⓘ buttons and their help sheets on phones, foldables, tablets and
// small windows: a 48 dp target that works with the keyboard, and sheets
// that scroll where the window is short.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_zero/presentation/widgets/help/help_topics.dart';
import 'package:ledger_zero/presentation/widgets/help/info_button.dart';

import '../../helpers/window_size.dart';
import '../screens/settings/adaptive_settings_harness.dart';

void main() {
  Future<void> pump(WidgetTester tester, {Size size = TestWindows.phone}) =>
      pumpSettingsPage(
        tester,
        Scaffold(
          appBar: AppBar(actions: const [InfoButton(HelpTopic.sync)]),
          body: const Center(child: InfoButton(HelpTopic.saving)),
        ),
        size: size,
      );

  testWidgets('the info button is a 48 dp target', (tester) async {
    await pump(tester);
    for (final button in find.byType(InfoButton).evaluate()) {
      final size = tester.getSize(find.byWidget(button.widget));
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    }
  });

  testWidgets('the info button takes the keyboard focus and opens its '
      'sheet with Enter', (tester) async {
    await pump(tester, size: TestWindows.tablet);
    for (var i = 0; i < 4 && find.byType(BottomSheet).evaluate().isEmpty; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final focused = FocusManager.instance.primaryFocus?.context;
      if (focused != null &&
          find
              .ancestor(
                of: find.byWidget(focused.widget),
                matching: find.byKey(Key('info.${HelpTopic.saving.name}')),
              )
              .evaluate()
              .isNotEmpty) {
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
      }
    }
    expect(find.byKey(Key('help.${HelpTopic.saving.name}')), findsOneWidget);
  });

  testWidgets('every help sheet fits every window size, scrolling where '
      'it is taller than the window', (tester) async {
    for (final MapEntry(key: name, value: size) in TestWindows.all.entries) {
      await pump(tester, size: size);
      for (final topic in HelpTopic.values) {
        final context = tester.element(find.byType(Scaffold).first);
        unawaited(showHelpSheet(context, topic));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$topic at $name');
        final sheet = find.byKey(Key('help.${topic.name}'));
        final scrollable = find.descendant(
          of: sheet,
          matching: find.byType(Scrollable),
        );
        // Inside the window, scrolling what does not fit.
        expect(
          tester.getRect(sheet).bottom,
          lessThanOrEqualTo(size.height),
          reason: '$topic at $name',
        );
        await scrollThrough(
          tester,
          scrollable: scrollable,
          reason: '$topic $name',
        );
        // Its close button can be reached.
        final close = find.descendant(
          of: sheet,
          matching: find.byType(FilledButton),
        );
        await tester.ensureVisible(close);
        await tester.pumpAndSettle();
        expect(tester.getRect(close).bottom, lessThanOrEqualTo(size.height));
        await tester.tap(close);
        await tester.pumpAndSettle();
        expect(sheet, findsNothing);
      }
    }
  });
}
