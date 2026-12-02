// Settings and its pages of text on phones, foldables and tablets: no
// overflow at any window size, one centered column on wide windows, and
// scroll positions and open dialogs that survive a resize.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_zero/core/providers/shared_preferences_provider.dart';
import 'package:ledger_zero/core/utils/log_level.dart';
import 'package:ledger_zero/data/models/log_entry.dart';
import 'package:ledger_zero/presentation/providers/app_info_providers.dart';
import 'package:ledger_zero/presentation/providers/database_provider.dart';
import 'package:ledger_zero/presentation/providers/pro_provider.dart';
import 'package:ledger_zero/presentation/screens/settings/about_screen.dart';
import 'package:ledger_zero/presentation/screens/settings/accessibility_settings_screen.dart';
import 'package:ledger_zero/presentation/screens/settings/budget_basics_screen.dart';
import 'package:ledger_zero/presentation/screens/settings/diagnostics_screen.dart';
import 'package:ledger_zero/presentation/screens/settings/faq_screen.dart';
import 'package:ledger_zero/presentation/screens/settings/help_screen.dart';
import 'package:ledger_zero/presentation/screens/settings/legal_document_screen.dart';
import 'package:ledger_zero/presentation/screens/settings/pro_screen.dart';
import 'package:ledger_zero/presentation/screens/settings/security_settings_screen.dart';
import 'package:ledger_zero/presentation/screens/settings/settings_screen.dart';
import 'package:ledger_zero/presentation/screens/settings/user_guide_screen.dart';
import 'package:ledger_zero/presentation/screens/settings/widgets/settings_section.dart';
import 'package:ledger_zero/services/error/diagnostic_environment.dart';
import 'package:ledger_zero/services/error/local_error_reporting_service.dart';
import 'package:ledger_zero/services/legal/legal_documents.dart';
import 'package:ledger_zero/services/purchases/age_signals.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/app_directories.dart';
import '../../../helpers/fake_age_signals.dart';
import '../../../helpers/fake_pro_store.dart';
import '../../../helpers/test_database.dart';
import '../../../helpers/window_size.dart';
import 'adaptive_settings_harness.dart';

void main() {
  late SharedPreferences prefs;
  late TestDatabase t;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    t = TestDatabase();
  });

  tearDown(() => t.close());

  List<Override> overrides() => [
    sharedPreferencesProvider.overrideWithValue(prefs),
    databaseProvider.overrideWithValue(t.db),
    packageInfoProvider.overrideWith(
      (ref) async => PackageInfo(
        appName: 'LedgerZero',
        packageName: 'com.ledgerzero.app',
        version: '1.0.0',
        buildNumber: '1',
      ),
    ),
    legalTextProvider.overrideWith(
      (ref, key) async => [
        '# Privacy policy',
        for (var i = 1; i <= 12; i++) ...[
          '## Section $i',
          'A paragraph with **bold** text and a link to '
              'https://example.com/privacy that wraps over several lines '
              'on a phone.',
          '- A bullet point',
        ],
      ].join('\n\n'),
    ),
    publisherProvider.overrideWith((ref) async => const Publisher()),
    proStoreProvider.overrideWithValue(FakeProStore()),
    ageSignalsGateProvider.overrideWithValue(AgeSignalsGate(FakeAgeSignals())),
  ];

  Future<void> pump(
    WidgetTester tester,
    Widget page, {
    Size size = TestWindows.phone,
    double textScale = 1,
  }) => pumpSettingsPage(
    tester,
    page,
    size: size,
    overrides: overrides(),
    textScale: textScale,
  );

  group('Settings', () {
    testSettingsPage('fits every window size', (tester) async {
      await pump(tester, const SettingsScreen());
      await expectFitsEverySize(tester);
    });

    testSettingsPage(
      'is one centered column on a tablet and the whole width on '
      'a phone; the list itself spans the window',
      (tester) async {
        await pump(tester, const SettingsScreen(), size: TestWindows.tablet);
        expectContentColumn(
          tester,
          find.byType(SettingsSection).first,
          window: TestWindows.tablet,
        );
        // The section's card inside its 16 dp margins, the Pro tile too.
        expectContentColumn(
          tester,
          find.byType(Card).first,
          window: TestWindows.tablet,
          inset: 16,
        );
        expectContentColumn(
          tester,
          find.byKey(const Key('settings.pro')),
          window: TestWindows.tablet,
          inset: 16,
        );
        // The gutters scroll, and the scrollbar is at the window's edge.
        expect(
          tester.getRect(find.byType(Scrollable).first).width,
          TestWindows.tablet.width,
        );

        await setWindowSize(tester, TestWindows.phone);
        await tester.pumpAndSettle();
        expectContentColumn(
          tester,
          find.byType(SettingsSection).first,
          window: TestWindows.phone,
        );
      },
    );

    testSettingsPage('keeps its scroll position and an open dialog when the '
        'window is resized', (tester) async {
      await pump(tester, const SettingsScreen());
      final scrollable = find.byType(Scrollable).first;
      final state = tester.state<ScrollableState>(scrollable);
      state.position.jumpTo(400);
      await tester.pump();

      await setWindowSize(tester, TestWindows.foldableOpen);
      await tester.pumpAndSettle();
      expect(tester.state<ScrollableState>(scrollable), same(state));
      expect(state.position.pixels, 400);

      await setWindowSize(tester, TestWindows.phone);
      await tester.pumpAndSettle();
      expect(tester.state<ScrollableState>(scrollable), same(state));
      expect(state.position.pixels, 400);

      // A choice dialog stays open across a fold.
      await tester.ensureVisible(find.text('Theme'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Theme'));
      await tester.pumpAndSettle();
      expect(find.byType(SimpleDialog), findsOneWidget);
      await setWindowSize(tester, TestWindows.foldableOpen);
      await tester.pumpAndSettle();
      expect(find.byType(SimpleDialog), findsOneWidget);
      await setWindowSize(tester, TestWindows.phone);
      await tester.pumpAndSettle();
      expect(find.byType(SimpleDialog), findsOneWidget);
    });

    testSettingsPage('fits a tablet at 200 % text', (tester) async {
      await pump(
        tester,
        const SettingsScreen(),
        size: TestWindows.tablet,
        textScale: 2,
      );
      await scrollThrough(tester);
      expect(tester.takeException(), isNull);
      expectContentColumn(
        tester,
        find.byType(SettingsSection).first,
        window: TestWindows.tablet,
      );
    });

    testSettingsPage('the factory reset warning scrolls in a small window', (
      tester,
    ) async {
      await pump(tester, const SettingsScreen(), size: TestWindows.smallWindow);
      await tester.scrollUntilVisible(
        find.text('Factory Reset'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Factory Reset'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Factory Reset'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        tester.widget<AlertDialog>(find.byType(AlertDialog)).scrollable,
        isTrue,
      );
    });
  });

  group('list pages', () {
    for (final (name, page) in [
      ('About', const AboutScreen()),
      ('Accessibility', const AccessibilitySettingsScreen()),
      ('Security', const SecuritySettingsScreen()),
      ('Help', const HelpScreen()),
      ('FAQ', const FaqScreen()),
    ]) {
      testSettingsPage('$name fits every window size', (tester) async {
        await pump(tester, page);
        await expectFitsEverySize(tester);
      });
    }

    testSettingsPage(
      'About is one centered column on a tablet, the whole width '
      'on a phone',
      (tester) async {
        await pump(tester, const AboutScreen(), size: TestWindows.tablet);
        final row = find.byKey(const Key('about.version'));
        expectContentColumn(tester, row, window: TestWindows.tablet);
        await setWindowSize(tester, TestWindows.phone);
        await tester.pumpAndSettle();
        expectContentColumn(tester, row, window: TestWindows.phone);
      },
    );

    testSettingsPage('an open FAQ answer stays open across a resize', (
      tester,
    ) async {
      await pump(tester, const FaqScreen());
      await tester.tap(find.byType(ExpansionTile).first);
      await tester.pumpAndSettle();
      final tile = find.byType(ExpansionTile).first;
      final state = tester.state(tile);
      final closedHeight = tester.getSize(find.byType(ExpansionTile).at(1));
      expect(tester.getSize(tile).height, greaterThan(closedHeight.height));
      await setWindowSize(tester, TestWindows.tablet);
      await tester.pumpAndSettle();
      expect(tester.state(tile), same(state));
      // Still open: taller than a closed question.
      expect(tester.getSize(tile).height, greaterThan(closedHeight.height));
      expectContentColumn(
        tester,
        find.byType(ExpansionTile).first,
        window: TestWindows.tablet,
        inset: 16,
      );
    });
  });

  group('pages of text', () {
    for (final (name, page) in [
      ('User guide', const UserGuideScreen()),
      ('Budget basics', const BudgetBasicsScreen()),
      ('Privacy policy', const LegalDocumentScreen(LegalDocument.privacy)),
    ]) {
      testSettingsPage('$name fits every window size', (tester) async {
        await pump(tester, page);
        await expectFitsEverySize(tester);
      });
    }

    testSettingsPage(
      'the user guide is a readable centered column on a tablet',
      (tester) async {
        await pump(tester, const UserGuideScreen(), size: TestWindows.tablet);
        final section = find.byType(UserGuideSection).first;
        expectContentColumn(
          tester,
          section,
          window: TestWindows.tablet,
          inset: 16,
        );
        expect(
          tester.getRect(find.byType(Scrollable).first).width,
          TestWindows.tablet.width,
        );
        await setWindowSize(tester, TestWindows.phone);
        await tester.pumpAndSettle();
        expectContentColumn(
          tester,
          section,
          window: TestWindows.phone,
          inset: 16,
        );
      },
    );

    testSettingsPage(
      'the user guide keeps its scroll position across a resize',
      (tester) async {
        await pump(tester, const UserGuideScreen());
        final scrollable = find.byType(Scrollable).first;
        final state = tester.state<ScrollableState>(scrollable);
        state.position.jumpTo(1500);
        await tester.pump();

        await setWindowSize(tester, TestWindows.foldableOpen);
        await tester.pumpAndSettle();
        expect(tester.state<ScrollableState>(scrollable), same(state));
        expect(state.position.pixels, 1500);

        await setWindowSize(tester, TestWindows.phone);
        await tester.pumpAndSettle();
        expect(tester.state<ScrollableState>(scrollable), same(state));
        expect(state.position.pixels, 1500);
      },
    );

    testSettingsPage('budget basics lines its button up with the text', (
      tester,
    ) async {
      await pump(tester, const BudgetBasicsScreen(), size: TestWindows.tablet);
      expectContentColumn(
        tester,
        find.byKey(const Key('budgetBasics.done')),
        window: TestWindows.tablet,
        inset: 24,
      );
    });

    testSettingsPage('a legal page is a centered column on a tablet', (
      tester,
    ) async {
      await pump(
        tester,
        const LegalDocumentScreen(LegalDocument.privacy),
        size: TestWindows.tablet,
      );
      expectContentColumn(
        tester,
        find.text('Section 1'),
        window: TestWindows.tablet,
        inset: 16,
      );
    });
  });

  group('Diagnostics', () {
    setUp(() {
      mockAppDirectories();
      LocalErrorReportingService().resetForTesting();
      LocalErrorReportingService.loadEnvironment = () async =>
          const DiagnosticEnvironment(
            appName: 'LedgerZero',
            version: '1.0.0',
            buildNumber: '1',
            androidSdk: 36,
            androidRelease: '16',
            deviceModel: 'Pixel',
            locale: 'en_US',
            schemaVersion: 20,
          );
      addTearDown(
        () => LocalErrorReportingService.loadEnvironment =
            DiagnosticEnvironment.fromPlatform,
      );
    });

    testSettingsPage('the report fits every window size', (tester) async {
      await tester.runAsync(
        () => LocalErrorReportingService().log(
          LogEntry(
            timestamp: DateTime.utc(2026, 11, 1),
            level: LogLevel.error,
            message: 'Something failed',
          ),
        ),
      );
      await pumpSettingsPage(
        tester,
        const DiagnosticsScreen(),
        overrides: overrides(),
        settle: false,
      );
      // The report is read from files (real I/O, outside the fake clock).
      for (
        var i = 0;
        i < 50 && find.byType(SelectableText).evaluate().isEmpty;
        i++
      ) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump();
      }
      expect(find.byType(SelectableText), findsOneWidget);
      await expectFitsEverySize(tester);

      await setWindowSize(tester, TestWindows.tablet);
      await tester.pumpAndSettle();
      expectContentColumn(
        tester,
        find.byType(SelectableText),
        window: TestWindows.tablet,
        inset: 16,
      );
    });
  });

  group('Pro', () {
    testSettingsPage('fits every window size', (tester) async {
      await pump(tester, const ProScreen());
      await expectFitsEverySize(tester);
    });

    testSettingsPage(
      'the buy button lines up with the centered list on a tablet '
      'and spans a phone',
      (tester) async {
        await pump(tester, const ProScreen(), size: TestWindows.tablet);
        final buy = find.byKey(const Key('pro.buy'));
        expectContentColumn(tester, buy, window: TestWindows.tablet, inset: 16);
        final feature = find.byWidgetPredicate(
          (w) =>
              w is ListTile &&
              (w.key as ValueKey<String>?)?.value.startsWith('pro.feature.') ==
                  true,
        );
        expectContentColumn(
          tester,
          feature.first,
          window: TestWindows.tablet,
          inset: 16,
        );

        await setWindowSize(tester, TestWindows.phone);
        await tester.pumpAndSettle();
        expectContentColumn(tester, buy, window: TestWindows.phone, inset: 16);
      },
    );

    testSettingsPage('fits a tablet at 200 % text', (tester) async {
      await pump(
        tester,
        const ProScreen(),
        size: TestWindows.tablet,
        textScale: 2,
      );
      await scrollThrough(tester);
      expect(tester.takeException(), isNull);
      expectContentColumn(
        tester,
        find.byKey(const Key('pro.buy')),
        window: TestWindows.tablet,
        inset: 16,
      );
    });
  });
}
