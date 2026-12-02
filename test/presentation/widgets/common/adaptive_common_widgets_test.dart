import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_zero/presentation/widgets/common/app_button.dart';
import 'package:ledger_zero/presentation/widgets/common/empty_state.dart';
import 'package:ledger_zero/presentation/widgets/common/error_view.dart';

import '../../../helpers/window_size.dart';
import '../../../widget_test_helpers.dart';

/// The shared empty and error states scroll on windows too short for them
/// instead of overflowing, and look as before where they fit.
void main() {
  Widget empty() => EmptyState(
    icon: Icons.inbox,
    title: 'No transactions yet',
    description:
        'Add your first transaction to see where your money goes each '
        'month.',
    actionLabel: 'Add transaction',
    onAction: () {},
  );

  Widget error() => ErrorView(
    title: 'Error',
    message: 'Something went wrong while loading this page.',
    onRetry: () {},
    retryLabel: 'Retry',
  );

  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    double textScale = 1,
  }) => pumpTestWidget(
    tester,
    child: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: Scaffold(body: child),
      ),
    ),
  );

  for (final (name, build) in [('EmptyState', empty), ('ErrorView', error)]) {
    for (final MapEntry(key: window, value: size) in TestWindows.all.entries) {
      testWidgets('$name fits or scrolls at $window, also at 200% text', (
        tester,
      ) async {
        await setWindowSize(tester, size);
        for (final scale in [1.0, 2.0]) {
          await pump(tester, build(), textScale: scale);
          expect(tester.takeException(), isNull, reason: 'x$scale');
          final button = find.byType(AppButton);
          await tester.ensureVisible(button);
          await tester.pumpAndSettle();
          expect(
            tester.getRect(button).bottom,
            lessThanOrEqualTo(size.height),
            reason: 'x$scale',
          );
        }
      });
    }

    testWidgets('$name where it fits: centered, and its scroll view takes '
        'no drags', (tester) async {
      await setWindowSize(tester, TestWindows.phone);
      await pump(tester, build());
      final scrollable = tester.state<ScrollableState>(find.byType(Scrollable));
      expect(scrollable.position.maxScrollExtent, 0);
      final button = tester.getRect(find.byType(AppButton));
      expect(button.center.dx, TestWindows.phone.width / 2);

      // Inside a list that scrolls already, a drag on it scrolls the list.
      await pumpTestWidget(
        tester,
        child: ListView(
          children: [
            build(),
            for (var i = 0; i < 40; i++) ListTile(title: Text('Row $i')),
          ],
        ),
      );
      expect(tester.takeException(), isNull);
      final outer = tester.state<ScrollableState>(
        find.byType(Scrollable).first,
      );
      await tester.drag(
        find.byType(build().runtimeType),
        const Offset(0, -200),
      );
      await tester.pumpAndSettle();
      expect(outer.position.pixels, greaterThan(0));
    });
  }
}
