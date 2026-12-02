import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_zero/app/startup_error_app.dart';

import '../helpers/window_size.dart';

/// The start-up error page at every window size: its narrow column,
/// centered, scrolls instead of overflowing.
void main() {
  final retry = find.byKey(const Key('startup.retry'));

  for (final MapEntry(key: name, value: size) in TestWindows.all.entries) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('fits at $name, text x$scale', (tester) async {
        await setWindowSize(tester, size);
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        var retries = 0;
        await tester.pumpWidget(StartupErrorApp(onRetry: () => retries++));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.ensureVisible(retry);
        await tester.pumpAndSettle();
        expect(tester.getRect(retry).bottom, lessThanOrEqualTo(size.height));
        await tester.tap(retry);
        expect(retries, 1);
      });
    }
  }

  testWidgets('a narrow column, centered on a tablet', (tester) async {
    await setWindowSize(tester, TestWindows.tablet);
    await tester.pumpWidget(StartupErrorApp(onRetry: () {}));
    await tester.pumpAndSettle();
    final body = tester.getRect(find.text('LedgerZero could not start'));
    expect(body.width, lessThanOrEqualTo(400));
    expect(body.center.dx, TestWindows.tablet.width / 2);
  });
}
