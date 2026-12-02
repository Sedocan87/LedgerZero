import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ledger_zero/app/app_frame.dart';
import 'package:ledger_zero/app/theme.dart';
import 'package:ledger_zero/core/providers/shared_preferences_provider.dart';
import 'package:ledger_zero/l10n/app_localizations.dart';
import 'package:ledger_zero/presentation/providers/auth_provider.dart';
import 'package:ledger_zero/presentation/providers/backup_providers.dart';
import 'package:ledger_zero/presentation/providers/database_provider.dart';
import 'package:ledger_zero/presentation/providers/session_provider.dart';
import 'package:ledger_zero/presentation/router/app_router.dart';
import 'package:ledger_zero/presentation/screens/categories/add_edit_category_screen.dart';
import 'package:ledger_zero/presentation/screens/home_screen.dart';
import 'package:ledger_zero/presentation/screens/lock_screen.dart';
import 'package:ledger_zero/presentation/screens/settings/settings_screen.dart';
import 'package:ledger_zero/presentation/widgets/scaffold_with_navbar.dart';
import 'package:ledger_zero/services/backup/backup_scheduler.dart';
import 'package:ledger_zero/services/security/app_lock_authenticator.dart';
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/app_directories.dart';
import '../helpers/security_fakes.dart';
import '../helpers/test_database.dart';

class _NoBackupReminder extends Mock implements BackupScheduler {
  @override
  Future<void> checkBackupDue() async {}
}

/// Esc on a hardware keyboard goes back through the app's router, with
/// the real routes, the real frame (`AppFrame`) and the app lock.
void main() {
  late TestDatabase t;

  setUp(() {
    mockAppDirectories();
    t = TestDatabase();
  });
  tearDown(() => t.close());

  /// The real router, onboarded and unlocked, on Home; the app lock is on
  /// and its prompt is dismissed, so a relock stays at the lock screen.
  Future<ProviderContainer> pumpApp(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      'user_onboarded': true,
      kAppLockEnabledKey: true,
      'tutorial_completed_budget_screen_intro': true,
      'tutorial_completed_transaction_entry_intro': true,
      'tutorial_completed_sync_setup_intro': true,
    });
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        databaseProvider.overrideWithValue(t.db),
        secureStoreProvider.overrideWithValue(InMemorySecureStore()),
        backupSchedulerProvider.overrideWithValue(_NoBackupReminder()),
        appLockAuthenticatorProvider.overrideWithValue(
          FakeAppLockAuthenticator(result: AppLockResult.cancelled),
        ),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, _) {
            final router = ref.watch(routerProvider);
            return MaterialApp.router(
              theme: AppTheme.lightTheme,
              routerConfig: router,
              builder: (context, child) =>
                  AppFrame(router: router, child: child!),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: const Locale('en'),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    container.read(authProvider.notifier).setAuthenticated(true);
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    return container;
  }

  Future<void> unmount(WidgetTester tester, ProviderContainer c) async {
    await tester.pumpWidget(const SizedBox());
    c.dispose();
    await tester.pump(const Duration(seconds: 1));
  }

  GoRouter router(ProviderContainer c) => c.read(routerProvider);
  String location(ProviderContainer c) => router(c).state.uri.toString();

  Future<void> esc(WidgetTester tester) async {
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester, ProviderContainer c, String to) async {
    unawaited(router(c).push(to));
    await tester.pumpAndSettle();
  }

  testWidgets('Esc closes a page above the tabs and does nothing at a '
      'tab\'s first page', (tester) async {
    final c = await pumpApp(tester);
    await open(tester, c, '/settings');
    expect(find.byType(SettingsScreen), findsOneWidget);

    await esc(tester);
    expect(find.byType(SettingsScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(location(c), '/');

    // Nothing is left to close; Esc does not leave the app either (it is
    // handled, so Android does not turn it into Back).
    await esc(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(ScaffoldWithNavBar), findsOneWidget);
    expect(location(c), '/');
    await unmount(tester, c);
  });

  testWidgets('Esc on a form with changes asks "Discard changes?"; Cancel '
      'and Esc keep the form, Discard leaves it', (tester) async {
    final c = await pumpApp(tester);
    await open(tester, c, '/budget/categories/add');
    expect(find.byType(AddEditCategoryScreen), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'Pets');
    await tester.pumpAndSettle();

    // In a text field Esc stays the field's (it closes the selection
    // toolbar), as before.
    await esc(tester);
    expect(find.byKey(const Key('unsavedChanges.dialog')), findsNothing);
    expect(find.byType(AddEditCategoryScreen), findsOneWidget);

    // With the field left, Esc asks.
    FocusManager.instance.primaryFocus!.unfocus();
    await tester.pumpAndSettle();
    await esc(tester);
    expect(find.byKey(const Key('unsavedChanges.dialog')), findsOneWidget);
    expect(find.text('Discard changes?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('unsavedChanges.dialog')), findsNothing);
    expect(find.byType(AddEditCategoryScreen), findsOneWidget);
    expect(find.text('Pets'), findsOneWidget);

    // Esc on the question closes only the question.
    await esc(tester);
    expect(find.byKey(const Key('unsavedChanges.dialog')), findsOneWidget);
    await esc(tester);
    expect(find.byKey(const Key('unsavedChanges.dialog')), findsNothing);
    expect(find.byType(AddEditCategoryScreen), findsOneWidget);

    await esc(tester);
    await tester.tap(find.byKey(const Key('unsavedChanges.discard')));
    await tester.pumpAndSettle();
    expect(find.byType(AddEditCategoryScreen), findsNothing);
    expect(location(c), '/');
    await unmount(tester, c);
  });

  testWidgets('Esc with a dialog or a sheet open closes only that', (
    tester,
  ) async {
    final c = await pumpApp(tester);
    for (final above in [false, true]) {
      if (above) {
        await open(tester, c, '/settings');
      }
      final page = above
          ? find.byType(SettingsScreen)
          : find.byType(HomeScreen);
      final context = tester.element(page);

      unawaited(
        showDialog<void>(
          context: context,
          builder: (_) => const AlertDialog(content: Text('A dialog')),
        ),
      );
      await tester.pumpAndSettle();
      await esc(tester);
      expect(find.text('A dialog'), findsNothing);
      expect(page, findsOneWidget, reason: 'above: $above');

      unawaited(
        showModalBottomSheet<void>(
          context: context,
          builder: (_) => const SizedBox(height: 200, child: Text('A sheet')),
        ),
      );
      await tester.pumpAndSettle();
      await esc(tester);
      expect(find.text('A sheet'), findsNothing);
      expect(page, findsOneWidget, reason: 'above: $above');
    }
    expect(location(c), '/settings');
    await unmount(tester, c);
  });

  testWidgets('while the app lock is up, Esc and Back leave the app\'s '
      'routes alone; Esc closes only a dialog of the lock screen', (
    tester,
  ) async {
    final c = await pumpApp(tester);
    await open(tester, c, '/settings');
    expect(location(c), '/settings');

    c.read(authProvider.notifier).setAuthenticated(false);
    await tester.pumpAndSettle();
    expect(c.read(authProvider).isRelocked, isTrue);
    expect(find.byType(LockScreen), findsOneWidget);

    await esc(tester);
    expect(find.byType(LockScreen), findsOneWidget);
    expect(location(c), '/settings');

    // System Back (and an Esc Android turned into Back).
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(LockScreen), findsOneWidget);
    expect(location(c), '/settings');

    // A dialog of the lock screen closes on Esc (Flutter) and on Back
    // (the overlay), the routes below never move.
    for (final viaBack in [false, true]) {
      unawaited(
        showDialog<void>(
          context: tester.element(find.byType(LockScreen)),
          builder: (_) => const AlertDialog(content: Text('Lock dialog')),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Lock dialog'), findsOneWidget);
      if (viaBack) {
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
      } else {
        await esc(tester);
      }
      expect(find.text('Lock dialog'), findsNothing, reason: 'back: $viaBack');
      expect(find.byType(LockScreen), findsOneWidget);
      expect(location(c), '/settings');
    }

    // Unlocked: where the user was, and Esc works again.
    c.read(authProvider.notifier).setAuthenticated(true);
    await tester.pumpAndSettle();
    expect(find.byType(LockScreen), findsNothing);
    expect(find.byType(SettingsScreen), findsOneWidget);
    await esc(tester);
    expect(location(c), '/');
    await unmount(tester, c);
  });
}
