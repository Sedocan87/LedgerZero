import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ledger_zero/app/theme.dart';
import 'package:ledger_zero/core/providers/shared_preferences_provider.dart';
import 'package:ledger_zero/l10n/app_localizations.dart';
import 'package:ledger_zero/presentation/providers/session_provider.dart';
import 'package:ledger_zero/presentation/screens/onboarding/onboarding_slides.dart';
import 'package:ledger_zero/presentation/screens/onboarding/security_setup_screen.dart';
import 'package:ledger_zero/presentation/screens/onboarding_screen.dart';
import 'package:ledger_zero/services/security/app_lock_authenticator.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/security_fakes.dart';
import '../../helpers/window_size.dart';

/// Onboarding at every window size: the slides and the security step are
/// one centered column, scroll on short windows and with large text, and
/// keep their place when the window changes.
void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  Future<GoRouter> pumpOnboarding(
    WidgetTester tester, {
    double textScale = 1,
  }) async {
    final router = GoRouter(
      initialLocation: '/onboarding',
      routes: [
        GoRoute(
          path: '/onboarding',
          builder: (_, _) => const OnboardingScreen(),
          routes: [
            GoRoute(
              path: 'security',
              name: 'security-setup',
              builder: (_, _) => const SecuritySetupScreen(),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          secureStoreProvider.overrideWithValue(InMemorySecureStore()),
          appLockAuthenticatorProvider.overrideWithValue(
            FakeAppLockAuthenticator(),
          ),
        ],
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
    await tester.pumpAndSettle();
    return router;
  }

  final next = find.byType(ElevatedButton);
  final slides = [
    find.byType(WelcomeSlide),
    find.byType(BenefitsSlide),
    find.byType(PrivacySlide),
  ];

  /// Every slide fits or scrolls: its last text and the button below can
  /// be reached; then on to the security step.
  Future<void> walkThrough(WidgetTester tester, Size size) async {
    for (final slide in slides) {
      expect(slide, findsOneWidget, reason: '$size');
      expect(tester.takeException(), isNull, reason: '$size');
      // Scrolled to its end, the slide's last line is above the button.
      final scrollable = tester.state<ScrollableState>(
        find.descendant(of: slide, matching: find.byType(Scrollable)).first,
      );
      scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
      await tester.pumpAndSettle();
      final last = find.descendant(of: slide, matching: find.byType(Text)).last;
      expect(
        tester.getRect(last).bottom,
        lessThanOrEqualTo(tester.getRect(next).top),
        reason: '$size $slide',
      );
      expect(tester.getRect(next).bottom, lessThanOrEqualTo(size.height));
      await tester.tap(next);
      await tester.pumpAndSettle();
    }
    expect(find.byType(SecuritySetupScreen), findsOneWidget, reason: '$size');
    expect(tester.takeException(), isNull, reason: '$size');
    final continueButton = find.byType(ElevatedButton);
    await tester.ensureVisible(continueButton);
    await tester.pumpAndSettle();
    expect(
      tester.getRect(continueButton).bottom,
      lessThanOrEqualTo(size.height),
    );
    expect(tester.takeException(), isNull, reason: '$size');
  }

  for (final MapEntry(key: name, value: size) in TestWindows.all.entries) {
    testWidgets('the slides and the security step fit or scroll at $name', (
      tester,
    ) async {
      await setWindowSize(tester, size);
      await pumpOnboarding(tester);
      await walkThrough(tester, size);
    });
  }

  for (final size in [TestWindows.smallWindow, TestWindows.tablet]) {
    testWidgets('200% text at $size', (tester) async {
      await setWindowSize(tester, size);
      await pumpOnboarding(tester, textScale: 2);
      await walkThrough(tester, size);
    });
  }

  testWidgets('one column, centered on a tablet, with the dots and "Next" '
      'at its edges; on a phone the window less the padding', (tester) async {
    await setWindowSize(tester, TestWindows.tablet);
    await pumpOnboarding(tester);
    await tester.tap(next);
    await tester.pumpAndSettle();
    // The benefit rows span the column.
    final row = tester.getRect(
      find
          .ancestor(
            of: find.byIcon(Icons.attach_money),
            matching: find.byType(Row),
          )
          .first,
    );
    for (final e
        in find
            .ancestor(
              of: find.byIcon(Icons.attach_money),
              matching: find.byType(Row),
            )
            .evaluate()) {
      debugPrint('ROW ${tester.getRect(find.byWidget(e.widget))}');
    }
    for (final e
        in find
            .ancestor(
              of: find.byIcon(Icons.attach_money),
              matching: find.byType(SingleChildScrollView),
            )
            .evaluate()) {
      debugPrint(
        'SCSV ${tester.getRect(find.byWidget(e.widget))} ${(e.widget as SingleChildScrollView).padding}',
      );
    }
    expect(row.width, kOnboardingMaxWidth);
    expect(row.center.dx, TestWindows.tablet.width / 2);
    expect(tester.getRect(next).right, row.right);

    await tester.tap(next);
    await tester.pumpAndSettle();
    await tester.tap(next);
    await tester.pumpAndSettle();
    final security = tester.getRect(find.byKey(const Key('setup_app_lock')));
    expect(security.width, kOnboardingMaxWidth);
    expect(security.center.dx, TestWindows.tablet.width / 2);

    await setWindowSize(tester, TestWindows.phone);
    await pumpOnboarding(tester);
    await tester.tap(next);
    await tester.pumpAndSettle();
    final phoneRow = tester.getRect(
      find
          .ancestor(
            of: find.byIcon(Icons.attach_money),
            matching: find.byType(Row),
          )
          .first,
    );
    expect(phoneRow.left, 32);
    expect(phoneRow.right, TestWindows.phone.width - 32);
    expect(tester.getRect(next).right, TestWindows.phone.width - 24);
  });

  testWidgets('resizing keeps the slide shown and the security step\'s '
      'choice', (tester) async {
    await setWindowSize(tester, TestWindows.phone);
    final router = await pumpOnboarding(tester);
    final onboarding = tester.state(find.byType(OnboardingScreen));
    await tester.tap(next);
    await tester.pumpAndSettle();

    for (final size in [
      TestWindows.foldableOpen,
      TestWindows.phone,
      TestWindows.phoneLandscape,
      TestWindows.smallWindow,
      TestWindows.phone,
    ]) {
      await setWindowSize(tester, size);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$size');
      expect(tester.state(find.byType(OnboardingScreen)), same(onboarding));
      expect(slides[1], findsOneWidget, reason: '$size');
      expect(slides[0], findsNothing, reason: '$size');
    }

    router.goNamed('security-setup');
    await tester.pumpAndSettle();
    final setup = tester.state(find.byType(SecuritySetupScreen));
    final lock = find.byKey(const Key('setup_app_lock'));
    final before = tester.widget<SwitchListTile>(lock).value;
    await tester.ensureVisible(lock);
    await tester.pumpAndSettle();
    await tester.tap(lock);
    await tester.pumpAndSettle();
    final chosen = tester.widget<SwitchListTile>(lock).value;
    expect(chosen, isNot(before));
    for (final size in [TestWindows.foldableOpen, TestWindows.phone]) {
      await setWindowSize(tester, size);
      await tester.pumpAndSettle();
      expect(tester.state(find.byType(SecuritySetupScreen)), same(setup));
      expect(tester.widget<SwitchListTile>(lock).value, chosen);
    }
  });
}
