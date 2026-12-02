// The German CSV format question in a small split-screen window (its width
// on wide windows is capped by the app theme).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_zero/l10n/app_localizations.dart';
import 'package:ledger_zero/presentation/widgets/csv_export_format_dialog.dart';

import '../../helpers/window_size.dart';

void main() {
  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('de'),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => chooseTransactionCsvFormat(context),
            child: const Text('export'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('export'));
    await tester.pumpAndSettle();
  }

  testWidgets('fits 400 x 320: both choices are reached by scrolling', (
    tester,
  ) async {
    await setWindowSize(tester, TestWindows.smallWindow);
    await open(tester);
    expect(tester.takeException(), isNull);
    final last = find.byKey(const Key('csv_format_spreadsheet'));
    await tester.ensureVisible(last);
    await tester.pumpAndSettle();
    expect(last.hitTestable(), findsOneWidget);
  });
}
