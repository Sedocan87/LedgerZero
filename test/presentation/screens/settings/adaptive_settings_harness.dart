import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_zero/l10n/app_localizations.dart';
import 'package:ledger_zero/presentation/widgets/common/adaptive.dart';

import '../../../helpers/window_size.dart';

/// Shared steps of the adaptive layout tests of Settings and its pages.

/// Pumps [home] as the only page of an English app at [size].
/// [textScale] 2 is the 200 % font size of the accessibility checks.
Future<void> pumpSettingsPage(
  WidgetTester tester,
  Widget home, {
  Size size = TestWindows.phone,
  List<Override> overrides = const [],
  double textScale = 1,
  bool settle = true,
}) async {
  await setWindowSize(tester, size);
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        builder: textScale == 1
            ? null
            : (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(textScale)),
                child: child!,
              ),
        home: home,
      ),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await _frames(tester);
  }
}

/// A few frames, for pages with a running progress indicator, where
/// `pumpAndSettle` would never return.
Future<void> _frames(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Resizes the window to every size of [TestWindows.all] and scrolls
/// [scrollable] (the page's first one by default) from top to bottom at
/// each, so that lazily built rows are laid out too. Fails on any
/// exception, such as a RenderFlex overflow.
Future<void> expectFitsEverySize(
  WidgetTester tester, {
  Finder? scrollable,
  bool settle = true,
}) async {
  for (final MapEntry(key: name, value: size) in TestWindows.all.entries) {
    await setWindowSize(tester, size);
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await _frames(tester);
    }
    expect(tester.takeException(), isNull, reason: 'at $name');
    await scrollThrough(tester, scrollable: scrollable, reason: name);
  }
}

/// Scrolls [scrollable] a screen at a time to its end and back, checking
/// for exceptions on the way.
Future<void> scrollThrough(
  WidgetTester tester, {
  Finder? scrollable,
  String reason = '',
}) async {
  final finder = scrollable ?? find.byType(Scrollable);
  if (finder.evaluate().isEmpty) {
    return;
  }
  final position = tester.state<ScrollableState>(finder.first).position;
  for (var i = 0; i < 100 && position.extentAfter > 0; i++) {
    position.jumpTo(
      math.min(
        position.pixels + position.viewportDimension,
        position.maxScrollExtent,
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull, reason: 'scrolled at $reason');
  }
  position.jumpTo(0);
  await tester.pump();
}

/// Expects [finder] to be the content column (less [inset] on each side):
/// [kContentMaxWidth] wide and centered on a wide [window], the window's
/// width where that is narrower.
void expectContentColumn(
  WidgetTester tester,
  Finder finder, {
  required Size window,
  double inset = 0,
}) {
  final rect = tester.getRect(finder);
  expect(
    rect.width,
    moreOrLessEquals(math.min(window.width, kContentMaxWidth) - 2 * inset),
  );
  expect(rect.center.dx, moreOrLessEquals(window.width / 2));
}

/// A widget test of a page over the in-memory database: the page is
/// unmounted at the end of the test body, so that drift's stream queries
/// end before the database is closed in `tearDown`.
void testSettingsPage(
  String description,
  Future<void> Function(WidgetTester tester) body,
) {
  testWidgets(description, (tester) async {
    await body(tester);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });
}
