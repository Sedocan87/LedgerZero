// Shared steps of the adaptive layout tests for Reports, import, rules,
// scheduled transactions and payees.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ledger_zero/l10n/app_localizations.dart';

import 'window_size.dart';

/// Pumps [screen] as the only page of a router (the screens push and pop
/// with go_router), in English, at the current window size.
///
/// [textScale] wraps the app in a larger text size.
Future<void> pumpRoutedScreen(
  WidgetTester tester,
  Widget screen, {
  required List<Override> overrides,
  double textScale = 1,
  bool settle = true,
}) async {
  final router = GoRouter(
    initialLocation: '/screen',
    routes: [GoRoute(path: '/screen', builder: (context, state) => screen)],
    errorBuilder: (context, state) => const SizedBox(),
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp.router(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        routerConfig: router,
        builder: textScale == 1
            ? null
            : (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(textScale)),
                child: child!,
              ),
      ),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  }
}

/// Removes the screen so drift's stream timers end before the database
/// closes.
Future<void> unmountScreen(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

/// Resizes the window to every size in [TestWindows.all] and expects no
/// exception (a RenderFlex overflow is one) after each.
Future<void> expectFitsEverySize(WidgetTester tester) async {
  for (final MapEntry(key: name, value: size) in TestWindows.all.entries) {
    await setWindowSize(tester, size);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'at $name ($size)');
  }
}

/// Expects [finder] (one widget) to be [width] wide and centered in a
/// window [window] wide.
void expectCentered(
  WidgetTester tester,
  Finder finder, {
  required double width,
  required double window,
}) {
  final rect = tester.getRect(finder);
  expect(rect.width, moreOrLessEquals(width, epsilon: 0.5));
  expect(rect.center.dx, moreOrLessEquals(window / 2, epsilon: 0.5));
}
