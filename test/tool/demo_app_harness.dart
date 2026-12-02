// Boots the whole app with the demo household (lib/demo/) inside a widget
// test, drawn like on a phone: the app's font, the Material icons, real
// shadows. Shared by the scripts in this folder that save screens as PNGs.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ledger_zero/app/app.dart';
import 'package:ledger_zero/core/config/app_config.dart';
import 'package:ledger_zero/demo/demo_data.dart';
import 'package:ledger_zero/demo/demo_mode.dart';
import 'package:ledger_zero/presentation/providers/session_provider.dart';
import 'package:ledger_zero/presentation/router/app_router.dart';
import 'package:ledger_zero/services/security/app_lock_authenticator.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/app_directories.dart';
import '../helpers/real_fonts.dart';
import '../helpers/security_fakes.dart';

/// The running demo app: its providers and its router.
class DemoApp {
  DemoApp(this.container) : router = container.read(routerProvider);

  final ProviderContainer container;
  final GoRouter router;
}

Future<void> _loadSdkFonts() async {
  // These ship with the Flutter SDK, not with the app's assets.
  final fonts = Directory(
    '${Platform.environment['FLUTTER_ROOT']!}'
    '/bin/cache/artifacts/material_fonts',
  );
  ByteData bytes(String name) =>
      ByteData.sublistView(File('${fonts.path}/$name').readAsBytesSync());
  await (FontLoader(
    'MaterialIcons',
  )..addFont(Future.value(bytes('MaterialIcons-Regular.otf')))).load();
}

/// Pumps frames until none is scheduled (at most four seconds: a page with
/// a spinner never settles).
Future<void> settleFrames(WidgetTester tester) async {
  for (var i = 0; i < 40; i++) {
    await tester.pump(const Duration(milliseconds: 100));
    if (!tester.binding.hasScheduledFrame) {
      break;
    }
  }
}

/// Starts the app with a freshly seeded demo household in [theme] (`light`
/// or `dark`). Set the window size first. End the test with [closeDemoApp].
Future<DemoApp> bootDemoApp(
  WidgetTester tester, {
  required String theme,
}) async {
  try {
    AppConfig(environment: AppEnvironment.development, appTitle: 'Test');
  } catch (_) {
    // Already initialised in this isolate.
  }
  PackageInfo.setMockInitialValues(
    appName: 'LedgerZero',
    packageName: 'com.ledgerzero.app.demo',
    version: '0.1.0',
    buildNumber: '1',
    buildSignature: '',
  );
  mockAppDirectories();
  await tester.runAsync(() async {
    await loadInter();
    await _loadSdkFonts();
  });
  // Real, blurred shadows: tests draw them as solid black outlines.
  debugDisableShadows = false;
  // No connectivity plugin in tests: the device is on Wi-Fi.
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(
    const MethodChannel('dev.fluttercommunity.plus/connectivity'),
    (call) async => ['wifi'],
  );
  messenger.setMockMethodCallHandler(
    const MethodChannel('dev.fluttercommunity.plus/connectivity_status'),
    (call) async => null,
  );

  SharedPreferences.setMockInitialValues({});
  final prefs = await prepareDemoPreferences();
  await prefs.setString('theme_mode', 'ThemeMode.$theme');
  final container = ProviderContainer(
    overrides: [
      ...demoOverrides(prefs, demoDatabase()),
      secureStoreProvider.overrideWithValue(InMemorySecureStore()),
      appLockAuthenticatorProvider.overrideWithValue(
        FakeAppLockAuthenticator(),
      ),
    ],
  );
  await tester.runAsync(() => seedDemoData(container));
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const MyApp()),
  );
  await settleFrames(tester);
  return DemoApp(container);
}

/// Ends a test that called [bootDemoApp].
///
/// The in-memory database is not closed: `close()` waits for drift's stream
/// timers, which only run while the test pumps.
Future<void> closeDemoApp(WidgetTester tester, DemoApp app) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  app.container.dispose();
  await tester.pump(const Duration(minutes: 1));
  // In the test body, not a tear-down: the binding checks it before those.
  debugDisableShadows = true;
}
