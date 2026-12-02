// The shared transaction row from a narrow phone to the 800 dp column, at
// normal and double text size, and its mouse and keyboard input.
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_zero/app/theme.dart';
import 'package:ledger_zero/domain/entities/transaction.dart';
import 'package:ledger_zero/l10n/app_localizations.dart';
import 'package:ledger_zero/presentation/providers/formatter_provider.dart';
import 'package:ledger_zero/presentation/screens/transactions/widgets/transaction_list_item.dart';

void main() {
  final tx = Transaction(
    id: 't',
    accountId: 'a',
    date: DateTime.utc(2026, 11, 10),
    amount: -123456789,
    approved: false,
  );

  Future<void> pump(
    WidgetTester tester,
    Widget row, {
    double width = 392,
    double textScale = 1,
  }) async {
    tester.view.physicalSize = Size(width, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appFormatterProvider.overrideWithValue(
            AppFormatter(locale: 'en', currency: 'USD', decimalSeparator: '.'),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: Scaffold(body: ListView(children: [row])),
        ),
      ),
    );
    await tester.pump();
  }

  for (final width in [320.0, 360.0, 600.0, 800.0]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('a long row fits at $width dp, text x$scale', (tester) async {
        await pump(
          tester,
          TransactionListItem(
            transaction: tx,
            payeeName: 'A payee with a rather long name indeed',
            categoryName: 'Groceries and household',
            accountName: 'Joint checking account',
            onClearStatusChanged: (_) {},
          ),
          width: width,
          textScale: scale,
        );
        expect(tester.takeException(), isNull);
        expect(tester.getSize(find.byType(TransactionListItem)).width, width);
      });
    }
  }

  testWidgets('right click and the menu key call onLongPress; Delete and '
      'Backspace call onDelete', (tester) async {
    var menus = 0;
    var deletes = 0;
    await pump(
      tester,
      TransactionListItem(
        transaction: tx,
        payeeName: 'Shop',
        onTap: () {},
        onLongPress: () => menus++,
        onDelete: () => deletes++,
      ),
    );
    await tester.tap(
      find.text('Shop'),
      buttons: kSecondaryMouseButton,
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();
    expect(menus, 1);

    Focus.of(
      tester.element(
        find
            .descendant(
              of: find.byType(InkWell),
              matching: find.byType(ConstrainedBox),
            )
            .first,
      ),
    ).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.contextMenu);
    expect(menus, 2);
    await tester.sendKeyEvent(LogicalKeyboardKey.delete);
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    expect(deletes, 2);
  });

  testWidgets('without the callbacks the keys do nothing', (tester) async {
    await pump(
      tester,
      TransactionListItem(transaction: tx, payeeName: 'Shop', onTap: () {}),
    );
    Focus.of(
      tester.element(
        find
            .descendant(
              of: find.byType(InkWell),
              matching: find.byType(ConstrainedBox),
            )
            .first,
      ),
    ).requestFocus();
    await tester.pump();
    expect(await tester.sendKeyEvent(LogicalKeyboardKey.delete), isFalse);
    expect(await tester.sendKeyEvent(LogicalKeyboardKey.contextMenu), isFalse);
  });
}
