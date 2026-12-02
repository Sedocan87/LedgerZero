// The CSV import, the review of the parsed rows and the export dialogs at
// phone, landscape, split-screen, foldable and tablet sizes.
import 'dart:convert';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_zero/core/providers/shared_preferences_provider.dart';
import 'package:ledger_zero/domain/models/import_transaction.dart';
import 'package:ledger_zero/presentation/providers/database_provider.dart';
import 'package:ledger_zero/presentation/screens/import/csv_import_screen.dart';
import 'package:ledger_zero/presentation/screens/import/import_confirmation_screen.dart';
import 'package:ledger_zero/presentation/widgets/common/adaptive.dart';
import 'package:ledger_zero/presentation/widgets/filtered_export_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/adaptive_reports_harness.dart';
import '../../../helpers/memory_platform_file.dart';
import '../../../helpers/test_database.dart';
import '../../../helpers/window_size.dart';

/// A bank file with more columns than fit the column of a phone or tablet.
final _csv = [
  'Date,Description,Amount,Reference,Counterparty IBAN,Booking text,'
      'Creditor ID,Mandate,Balance',
  for (var i = 1; i <= 12; i++)
    '2026-10-${i.toString().padLeft(2, '0')},Bakery Schmidt $i,-2.50,'
        'REF-0000-$i,DE00 1234 5678 9012 3456 78,Card payment,'
        'DE98ZZZ09999999999,M-$i,1000.00',
].join('\n');

void main() {
  late TestDatabase t;
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    t = TestDatabase();
  });

  tearDown(() => t.close());

  Future<void> pump(
    WidgetTester tester,
    Widget screen, {
    double textScale = 1,
  }) => pumpRoutedScreen(
    tester,
    screen,
    overrides: [
      databaseProvider.overrideWithValue(t.db),
      sharedPreferencesProvider.overrideWithValue(prefs),
    ],
    textScale: textScale,
    settle: false,
  );

  group('CSV import', () {
    /// Lets the parsing isolates finish: real time passes until the
    /// configuration card is on screen.
    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 200; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 25)),
        );
        await tester.pump();
        if (find.byKey(const Key('csv_no_header_row')).evaluate().isNotEmpty &&
            find.byType(CircularProgressIndicator).evaluate().isEmpty) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 100)),
          );
          await tester.pumpAndSettle();
          return;
        }
      }
      fail('the CSV screen did not finish loading');
    }

    Future<void> pumpCsv(WidgetTester tester, {double textScale = 1}) async {
      await pump(
        tester,
        CsvImportScreen(
          initialFile: MemoryPlatformFile(
            name: 'bank.csv',
            bytes: utf8.encode(_csv),
          ),
        ),
        textScale: textScale,
      );
      await settle(tester);
    }

    Finder column() => find
        .descendant(
          of: find.byType(SingleChildScrollView).first,
          matching: find.byType(Column),
        )
        .first;

    Finder preview() => find.byWidgetPredicate(
      (w) => w is SingleChildScrollView && w.scrollDirection == Axis.horizontal,
    );

    testWidgets('fits every window size', (tester) async {
      await setWindowSize(tester, TestWindows.phone);
      await pumpCsv(tester);
      await expectFitsEverySize(tester);
      await unmountScreen(tester);
    });

    testWidgets('a centered column on a tablet, spanning a phone; 200 % '
        'text on a foldable', (tester) async {
      await setWindowSize(tester, TestWindows.tablet);
      await pumpCsv(tester);
      expectCentered(
        tester,
        column(),
        width: kContentMaxWidth - 32,
        window: TestWindows.tablet.width,
      );
      await setWindowSize(tester, TestWindows.phone);
      await tester.pumpAndSettle();
      expectCentered(
        tester,
        column(),
        width: TestWindows.phone.width - 32,
        window: TestWindows.phone.width,
      );
      await unmountScreen(tester);

      await setWindowSize(tester, TestWindows.foldableOpen);
      await pumpCsv(tester, textScale: 2);
      expect(tester.takeException(), isNull);
      await unmountScreen(tester);
    });

    testWidgets('the preview wider than the column scrolls sideways inside '
        'it, also by dragging with a mouse', (tester) async {
      await setWindowSize(tester, TestWindows.tablet);
      await pumpCsv(tester);
      await tester.ensureVisible(preview());
      await tester.pumpAndSettle();
      final card = tester.getRect(
        find.ancestor(of: preview(), matching: find.byType(Card)),
      );
      expect(tester.getRect(preview()).right, lessThanOrEqualTo(card.right));

      final position = tester
          .state<ScrollableState>(
            find.descendant(of: preview(), matching: find.byType(Scrollable)),
          )
          .position;
      expect(position.maxScrollExtent, greaterThan(0));
      await tester.dragFrom(
        tester.getCenter(preview()),
        const Offset(-200, 0),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      expect(position.pixels, greaterThan(0));
      await unmountScreen(tester);
    });

    testWidgets('the settings made and the scroll offset survive phone -> '
        'foldable -> phone', (tester) async {
      await setWindowSize(tester, TestWindows.phone);
      await pumpCsv(tester);
      final state = tester.state(find.byType(CsvImportScreen));
      final outflows = find.widgetWithText(
        SwitchListTile,
        'Negative values are outflows',
      );
      await tester.ensureVisible(outflows);
      await tester.pumpAndSettle();
      await tester.tap(outflows);
      await tester.pumpAndSettle();
      final page = tester
          .state<ScrollableState>(
            find
                .descendant(
                  of: find.byType(SingleChildScrollView).first,
                  matching: find.byType(Scrollable),
                )
                .first,
          )
          .position;
      page.jumpTo(250);
      await tester.pumpAndSettle();

      await setWindowSize(tester, TestWindows.foldableOpen);
      await tester.pumpAndSettle();
      await setWindowSize(tester, TestWindows.phone);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(tester.state(find.byType(CsvImportScreen)), same(state));
      expect(page.pixels, 250);
      expect(tester.widget<SwitchListTile>(outflows).value, isFalse);
      await unmountScreen(tester);
    });

    testWidgets('the date format dialog fits 400 x 320 with the keyboard '
        'up; Continue is reached by scrolling', (tester) async {
      await setWindowSize(tester, TestWindows.smallWindow);
      await pumpCsv(tester);
      final continueButton = find.widgetWithText(
        FilledButton,
        'Continue to Review',
      );
      await tester.ensureVisible(continueButton);
      await tester.pumpAndSettle();
      expect(continueButton.hitTestable(), findsOneWidget);

      final other = find.byKey(const Key('csv_other_date_format'));
      await tester.ensureVisible(other);
      await tester.pumpAndSettle();
      await tester.tap(other);
      await tester.pumpAndSettle();
      tester.view.viewInsets = const FakeViewPadding(bottom: 150);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.widgetWithText(FilledButton, 'OK'), findsOneWidget);
      await unmountScreen(tester);
    });
  });

  group('import review', () {
    List<ImportTransaction> rows() => [
      for (var i = 0; i < 30; i++)
        ImportTransaction(
          date: DateTime.utc(2026, 10, 1 + i % 28),
          amount: -100 - i,
          payeeName: 'Payee $i',
          // Not in the budget: a banner and a note on each row.
          categoryName: 'Pastries',
          // Not an account of the budget: another banner.
          accountName: i.isEven ? 'Mystery account' : null,
        ),
    ];

    setUp(() => t.addAccount(id: 'acc', name: 'Checking'));

    Future<void> pumpReview(WidgetTester tester, {double textScale = 1}) async {
      await pump(
        tester,
        ImportConfirmationScreen(transactions: rows()),
        textScale: textScale,
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
    }

    Finder importButton() => find.widgetWithText(FilledButton, 'Import');

    testWidgets('fits every window size; the rows and the Import button '
        'stay on screen on short windows', (tester) async {
      await setWindowSize(tester, TestWindows.phone);
      await pumpReview(tester);
      await expectFitsEverySize(tester);
      for (final size in [
        TestWindows.phoneLandscape,
        TestWindows.smallWindow,
      ]) {
        await setWindowSize(tester, size);
        await tester.pumpAndSettle();
        expect(importButton().hitTestable(), findsOneWidget, reason: '$size');
        expect(
          find.byType(CheckboxListTile).hitTestable(),
          findsWidgets,
          reason: '$size',
        );
      }
      await unmountScreen(tester);
    });

    testWidgets('rows and the bottom bar line up in a centered column on a '
        'tablet and span a phone', (tester) async {
      await setWindowSize(tester, TestWindows.tablet);
      await pumpReview(tester);
      expectCentered(
        tester,
        find.byType(CheckboxListTile).first,
        width: kContentMaxWidth,
        window: TestWindows.tablet.width,
      );
      final bar = find.ancestor(of: importButton(), matching: find.byType(Row));
      expectCentered(
        tester,
        bar.first,
        width: kContentMaxWidth - 32,
        window: TestWindows.tablet.width,
      );
      expectCentered(
        tester,
        find.byKey(const Key('import_account')),
        width: kContentMaxWidth - 32,
        window: TestWindows.tablet.width,
      );

      await setWindowSize(tester, TestWindows.phone);
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byType(CheckboxListTile).first).width,
        TestWindows.phone.width,
      );
      await unmountScreen(tester);

      await setWindowSize(tester, TestWindows.foldableOpen);
      await pumpReview(tester, textScale: 2);
      expect(tester.takeException(), isNull);
      await unmountScreen(tester);
    });

    testWidgets('the rows left out and the list offset survive phone -> '
        'foldable -> phone', (tester) async {
      await setWindowSize(tester, TestWindows.phone);
      await pumpReview(tester);
      final state = tester.state(find.byType(ImportConfirmationScreen));
      await tester.tap(find.byType(Checkbox).first);
      await tester.pumpAndSettle();
      expect(find.text('29 transactions'), findsOneWidget);
      final list = find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      );
      tester.state<ScrollableState>(list).position.jumpTo(300);
      await tester.pumpAndSettle();

      await setWindowSize(tester, TestWindows.foldableOpen);
      await tester.pumpAndSettle();
      await setWindowSize(tester, TestWindows.phone);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(tester.state(find.byType(ImportConfirmationScreen)), same(state));
      expect(find.text('29 transactions'), findsOneWidget);
      expect(tester.state<ScrollableState>(list).position.pixels, 300);
      await unmountScreen(tester);
    });
  });

  testWidgets('the filtered export dialog fits 400 x 320 and scrolls', (
    tester,
  ) async {
    await t.addAccount(id: 'acc', name: 'Checking');
    await setWindowSize(tester, TestWindows.smallWindow);
    await pump(
      tester,
      Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => const FilteredExportDialog(),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('open'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      find.widgetWithText(FilledButton, 'Export').hitTestable(),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.textContaining('Nothing selected'),
      50,
      scrollable: find
          .descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await unmountScreen(tester);
  });
}
