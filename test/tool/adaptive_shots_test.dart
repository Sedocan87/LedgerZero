// Renders the app with the demo household (lib/demo/) at phone, foldable
// and tablet window sizes and saves each screen as a PNG, to look at the
// layout without a device (docs/PLATFORM_SPECIFICS.md, "Large screens").
//
//   flutter test test/tool/adaptive_shots_test.dart --update-goldens \
//     --dart-define=SHOTS_OUT=/abs/folder \
//     [--dart-define=SHOTS_SIZES=tablet,fold11] \
//     [--dart-define=SHOTS_THEME=dark] [--dart-define=SHOTS_RATIO=2]
//
// Skipped unless SHOTS_OUT is set, so a plain `flutter test` passes over
// it. It draws the real widgets with the app's own font and the Material
// icons. There is no system status bar or navigation bar and no emoji font.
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
import 'package:ledger_zero/presentation/providers/repository_providers.dart';
import 'package:ledger_zero/presentation/providers/session_provider.dart';
import 'package:ledger_zero/presentation/router/app_router.dart';
import 'package:ledger_zero/services/security/app_lock_authenticator.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/app_directories.dart';
import '../helpers/real_fonts.dart';
import '../helpers/security_fakes.dart';

const _out = String.fromEnvironment('SHOTS_OUT');
const _sizes = String.fromEnvironment('SHOTS_SIZES');
const _theme = String.fromEnvironment('SHOTS_THEME', defaultValue: 'light');
const _ratio = String.fromEnvironment('SHOTS_RATIO', defaultValue: '1');

/// Window sizes in dp: a phone, and the devices Google Play tests adaptive
/// apps on.
const _windows = <String, Size>{
  'phone': Size(360, 780),
  'phoneLandscape': Size(780, 360),
  'small': Size(400, 320),
  'fold11': Size(802, 802),
  'fold43': Size(1024, 768),
  'tablet8': Size(1024, 640),
  'tablet': Size(1280, 800),
  'tabletPortrait': Size(800, 1280),
};

/// Full-screen pages, by location.
const _pages = <String, String>{
  'categories': '/budget/categories',
  'category_add': '/budget/categories/add',
  'reorder_groups': '/budget/categories/reorder-groups',
  'account_add': '/accounts/add',
  'transaction_add': '/add-transaction',
  'quick_add': '/quick-add',
  'settings': '/settings',
  'settings_backup': '/settings/backup',
  'settings_security': '/settings/security',
  'settings_sync': '/settings/sync',
  'settings_cards': '/settings/card-notifications',
  'settings_income': '/settings/income',
  'settings_pro': '/settings/pro',
  'help': '/settings/help',
  'user_guide': '/settings/help/user-guide',
  'budget_basics': '/settings/help/budget-basics',
  'rules': '/settings/rules',
  'rule_add': '/settings/rules/add',
  'scheduled': '/settings/scheduled-transactions',
  'scheduled_add': '/settings/scheduled-transactions/add',
  'payees': '/settings/payees',
  'import_csv': '/settings/import-csv',
  'import_ynab': '/settings/import-ynab',
};

Future<void> _loadIcons() async {
  // The icon font ships with the Flutter SDK, not with the app's assets.
  final flutterRoot = Platform.environment['FLUTTER_ROOT']!;
  final icons = File(
    '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  ).readAsBytesSync();
  await (FontLoader(
    'MaterialIcons',
  )..addFont(Future.value(ByteData.sublistView(icons)))).load();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('adaptive shots', skip: _out.isEmpty, (tester) async {
    final ratio = double.parse(_ratio);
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
      await _loadIcons();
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

    Future<void> settle() async {
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        if (!tester.binding.hasScheduledFrame) {
          break;
        }
      }
    }

    Future<void> window(Size size) async {
      tester.view
        ..devicePixelRatio = ratio
        ..physicalSize = size * ratio;
      await settle();
    }

    final problems = <String>[];
    Future<void> shot(String name) async {
      await settle();
      final error = tester.takeException();
      if (error != null) {
        problems.add('$name: ${error.toString().split('\n').first}');
      }
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('$_out/$name.png'),
      );
    }

    addTearDown(tester.view.reset);
    final wanted = _sizes.isEmpty ? _windows.keys.toList() : _sizes.split(',');
    await window(_windows[wanted.first]!);

    SharedPreferences.setMockInitialValues({});
    final prefs = await prepareDemoPreferences();
    await prefs.setString('theme_mode', 'ThemeMode.$_theme');
    final db = demoDatabase();
    final container = ProviderContainer(
      overrides: [
        ...demoOverrides(prefs, db),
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
    await settle();

    final GoRouter router = container.read(routerProvider);
    final accounts = await tester.runAsync(
      () => container.read(accountRepositoryProvider).getAllAccounts(),
    );
    final checking = accounts!.firstWhere((a) => a.name == 'Checking');

    Future<void> back() async {
      await tester.binding.handlePopRoute();
      await settle();
    }

    for (final name in wanted) {
      await window(_windows[name]!);

      // The five tabs.
      for (final (tab, location) in const [
        ('home', '/'),
        ('budget', '/budget'),
        ('accounts', '/accounts'),
        ('transactions', '/transactions'),
        ('reports', '/reports'),
      ]) {
        router.go(location);
        await shot('${name}_tab_$tab');
      }

      // A budget row's sheet (tap, long press, right click, menu key).
      router.go('/budget');
      await settle();
      final groceries = find.text('Groceries');
      if (groceries.evaluate().isNotEmpty) {
        await tester.tap(groceries.first, warnIfMissed: false);
        await shot('${name}_budget_row_sheet');
        await back();
      }

      // The account's own page.
      router.go('/accounts');
      await settle();
      // ignore: unawaited_futures
      router.push('/accounts/${checking.id}');
      await shot('${name}_account_detail');
      await back();

      // Editing a transaction.
      router.go('/transactions');
      await settle();
      final row = find.byType(Dismissible);
      if (row.evaluate().isNotEmpty) {
        await tester.tap(row.first, warnIfMissed: false);
        await shot('${name}_transaction_edit');
        await back();
      }

      router.go('/');
      await settle();
      for (final MapEntry(key: page, value: location) in _pages.entries) {
        // ignore: unawaited_futures
        router.push(location);
        await shot('${name}_$page');
        router.go('/');
        await settle();
      }
    }

    // The in-memory database is not closed: `close()` waits for drift's
    // stream timers, which only run while the test pumps.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    container.dispose();
    await tester.pump(const Duration(minutes: 1));
    debugDisableShadows = true;
    if (problems.isNotEmpty) {
      // Not a failure of the capture: the list of screens to look at first.
      // ignore: avoid_print
      print('Exceptions while rendering:\n${problems.join('\n')}');
    }
  });
}
