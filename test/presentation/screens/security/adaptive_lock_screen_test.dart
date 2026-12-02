import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ledger_zero/app/theme.dart';
import 'package:ledger_zero/core/providers/shared_preferences_provider.dart';
import 'package:ledger_zero/l10n/app_localizations.dart';
import 'package:ledger_zero/presentation/providers/session_provider.dart';
import 'package:ledger_zero/presentation/screens/lock_screen.dart';
import 'package:ledger_zero/services/security/app_lock_authenticator.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/security_fakes.dart';
import '../../../helpers/window_size.dart';

/// The lock screen at every window size: a narrow column, centered, that
/// scrolls instead of overflowing on short windows and with large text.
void main() {
  late Directory dir;
  late SharedPreferences prefs;
  late FakeAppLockAuthenticator appLock;

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('lz_lock_adaptive_');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => dir.path,
        );
    appLock = FakeAppLockAuthenticator();
    SharedPreferences.setMockInitialValues({'user_onboarded': true});
    prefs = await SharedPreferences.getInstance();
  });

  tearDown(() => dir.deleteSync(recursive: true));

  Future<void> pumpLockScreen(
    WidgetTester tester, {
    double textScale = 1,
  }) async {
    final router = GoRouter(
      routes: [GoRoute(path: '/', builder: (_, _) => const LockScreen())],
    );
    addTearDown(router.dispose);
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        secureStoreProvider.overrideWithValue(InMemorySecureStore()),
        appLockAuthenticatorProvider.overrideWithValue(appLock),
      ],
    );
    addTearDown(() async {
      await container.read(sessionProvider.notifier).close();
      container.dispose();
    });
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          theme: AppTheme.lightTheme,
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
        ),
      ),
    );
    await tester.pump();
  }

  /// Lets real file I/O run until [finder] shows.
  Future<void> waitFor(WidgetTester tester, Finder finder) async {
    for (var i = 0; i < 200 && finder.evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 20));
    }
    await tester.pump(const Duration(milliseconds: 500));
    expect(finder, findsOneWidget);
  }

  final unlock = find.byKey(const Key('lock_unlock'));
  final reset = find.byKey(const Key('login_reset_app'));
  final retry = find.byKey(const Key('lock_retry'));

  /// The app lock is on and the prompt failed: the locked state with the
  /// system's reason.
  Future<void> locked(WidgetTester tester, {double textScale = 1}) async {
    await prefs.setBool(kAppLockEnabledKey, true);
    appLock
      ..result = AppLockResult.failed
      ..lastFailure = 'Too many attempts, try again in 30 seconds';
    await pumpLockScreen(tester, textScale: textScale);
    await waitFor(tester, find.byKey(const Key('lock_auth_failed')));
  }

  /// A damaged database: the longest state, Retry and the reset.
  Future<void> damaged(WidgetTester tester, {double textScale = 1}) async {
    File('${dir.path}/db.sqlite').writeAsStringSync('not a database');
    await pumpLockScreen(tester, textScale: textScale);
    await waitFor(tester, reset);
  }

  /// [button] can be scrolled to and is then fully inside the window.
  Future<void> reachable(WidgetTester tester, Finder button, Size size) async {
    await tester.ensureVisible(button);
    await tester.pump();
    final rect = tester.getRect(button);
    expect(rect.top, greaterThanOrEqualTo(0), reason: '$size');
    expect(rect.bottom, lessThanOrEqualTo(size.height), reason: '$size');
  }

  for (final MapEntry(key: name, value: size) in TestWindows.all.entries) {
    testWidgets('locked and damaged fit at $name', (tester) async {
      await setWindowSize(tester, size);
      await locked(tester);
      expect(tester.takeException(), isNull);
      await reachable(tester, unlock, size);

      await tester.pumpWidget(const SizedBox());
      await damaged(tester);
      expect(tester.takeException(), isNull);
      await reachable(tester, retry, size);
      await reachable(tester, reset, size);
    });
  }

  testWidgets('a narrow column, centered on a tablet; the window\'s width '
      'less the padding on a phone', (tester) async {
    await setWindowSize(tester, TestWindows.tablet);
    await locked(tester);
    final button = tester.getRect(unlock);
    expect(button.width, 400);
    expect(button.center.dx, TestWindows.tablet.width / 2);

    await tester.pumpWidget(const SizedBox());
    await setWindowSize(tester, TestWindows.phone);
    await locked(tester);
    expect(tester.getRect(unlock).width, TestWindows.phone.width - 48);
  });

  for (final size in [TestWindows.smallWindow, TestWindows.tablet]) {
    testWidgets('200% text at $size: the buttons stay reachable', (
      tester,
    ) async {
      await setWindowSize(tester, size);
      await damaged(tester, textScale: 2);
      expect(tester.takeException(), isNull);
      await reachable(tester, retry, size);
      await reachable(tester, reset, size);
    });
  }

  testWidgets('resizing keeps the screen and what it says', (tester) async {
    await setWindowSize(tester, TestWindows.phone);
    await locked(tester);
    final state = tester.state(find.byType(LockScreen));
    for (final size in [
      TestWindows.foldableOpen,
      TestWindows.phone,
      TestWindows.phoneLandscape,
      TestWindows.phone,
    ]) {
      await setWindowSize(tester, size);
      await tester.pump();
      expect(tester.takeException(), isNull, reason: '$size');
      expect(tester.state(find.byType(LockScreen)), same(state));
      expect(find.byKey(const Key('lock_auth_failed')), findsOneWidget);
      expect(appLock.prompts, 1, reason: 'no new prompt at $size');
    }
  });
}
