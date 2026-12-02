// Renders the demo app at the foldable and tablet window sizes of the
// Google Play listing and saves each screen as a PNG: the raw material for
// the large-screen store screenshots (StoreScreenshotKit composes them in
// examples/ledgerzero/render_large.py).
//
//   flutter test test/tool/store_shots_test.dart --update-goldens \
//     --dart-define=SHOTS_OUT=/abs/folder/raw_large
//
// Skipped unless SHOTS_OUT is set, so a plain `flutter test` passes over
// it. Dark theme, like the phone set; three pixels per dp. There is no
// system status bar: the app leaves 24 dp for one and the composer draws it.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_zero/presentation/screens/budget/widgets/budget_calculator.dart';
import 'package:ledger_zero/presentation/screens/reports/reports_screen.dart';

import 'demo_app_harness.dart';

const _out = String.fromEnvironment('SHOTS_OUT');
const _sizes = String.fromEnvironment('SHOTS_SIZES');
const _theme = String.fromEnvironment('SHOTS_THEME', defaultValue: 'dark');

/// Window sizes in dp: Google Play's foldable test devices and two tablets.
const _windows = <String, Size>{
  'fold11': Size(802, 802),
  'fold43': Size(1024, 768),
  'tablet7': Size(960, 600),
  'tablet10': Size(1280, 800),
};

const double _pixelRatio = 3;

/// The height left free at the top for the status bar the composer draws.
const double _statusBar = 24;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('store shots', skip: _out.isEmpty, (tester) async {
    Future<void> window(Size size) async {
      tester.view
        ..devicePixelRatio = _pixelRatio
        ..physicalSize = size * _pixelRatio
        ..padding = const FakeViewPadding(top: _statusBar * _pixelRatio)
        ..viewPadding = const FakeViewPadding(top: _statusBar * _pixelRatio);
      await settleFrames(tester);
    }

    Future<void> shot(String name) async {
      await settleFrames(tester);
      expect(tester.takeException(), isNull, reason: name);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('$_out/$name.png'),
      );
    }

    addTearDown(tester.view.reset);
    final wanted = _sizes.isEmpty ? _windows.keys.toList() : _sizes.split(',');
    final large = wanted.where(_windows.containsKey).toList();
    await window(_windows[large.isEmpty ? 'fold11' : large.first]!);
    final app = await bootDemoApp(tester, theme: _theme);
    final router = app.router;

    Future<void> back() async {
      await tester.binding.handlePopRoute();
      await settleFrames(tester);
    }

    for (final name in large) {
      await window(_windows[name]!);

      // The budget: To Be Budgeted and the first groups.
      router.go('/budget');
      await shot('${name}_a_budget');

      // The amount calculator of the rent (a tap on its budgeted amount,
      // which is on screen at every size without scrolling).
      await tester.tap(find.text(r'$1,650.00').first);
      await settleFrames(tester);
      expect(find.byType(BudgetCalculator), findsOneWidget);
      await shot('${name}_b_calculator');
      await back();

      // The credit card's page: its payment category and balance.
      router.go('/accounts');
      await settleFrames(tester);
      // ignore: unawaited_futures
      router.push('/accounts/demo-visa');
      await shot('${name}_c_card');
      await back();
      await shot('${name}_d_accounts');

      // Reports, from the first chart on.
      router.go('/reports');
      await settleFrames(tester);
      final reports = find.descendant(
        of: find.byType(ReportsScreen),
        matching: find.byType(Scrollable),
      );
      final position = tester.state<ScrollableState>(reports.first).position;
      position.jumpTo(0);
      await settleFrames(tester);
      await shot('${name}_e_reports_top');
      // Past the date range and the notes: the first chart's card starts
      // just under the app bar.
      final title = tester.getRect(find.text('Spending Trends'));
      final viewport = tester.getRect(reports.first);
      position.jumpTo(title.top - viewport.top - 30);
      await settleFrames(tester);
      await shot('${name}_e_reports');
      position.jumpTo(0);

      // The transactions, for a wide "everything in one list" image.
      router.go('/transactions');
      await shot('${name}_f_transactions');

      router.go('/');
      await shot('${name}_g_home');
    }

    // The foldable's outer screen: a phone. 1080 x 2400 px with 80 px for
    // the status bar, the shape the phone set's renderer expects.
    if (_sizes.isEmpty || wanted.contains('outer')) {
      tester.view
        ..devicePixelRatio = _pixelRatio
        ..physicalSize = const Size(1080, 2400)
        ..padding = const FakeViewPadding(top: 80)
        ..viewPadding = const FakeViewPadding(top: 80);
      await settleFrames(tester);
      router.go('/accounts');
      await shot('outer_d_accounts');
      router.go('/budget');
      await shot('outer_a_budget');
    }

    await closeDemoApp(tester, app);
  });
}
