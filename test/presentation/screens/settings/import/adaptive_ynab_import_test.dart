// Every step of the YNAB import at phone, landscape, split-screen,
// foldable and tablet sizes.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_zero/core/providers/shared_preferences_provider.dart';
import 'package:ledger_zero/domain/entities/account.dart';
import 'package:ledger_zero/presentation/providers/database_provider.dart';
import 'package:ledger_zero/presentation/screens/settings/import/ynab/ynab_import_screen.dart';
import 'package:ledger_zero/presentation/screens/settings/import/ynab/ynab_import_state.dart';
import 'package:ledger_zero/presentation/screens/settings/import/ynab/ynab_import_view_model.dart';
import 'package:ledger_zero/presentation/widgets/common/adaptive.dart';
import 'package:ledger_zero/services/import/models/ynab_import_data.dart';
import 'package:ledger_zero/services/import/ynab_data_mapper.dart';
import 'package:ledger_zero/services/import/ynab_import_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/adaptive_reports_harness.dart';
import '../../../../helpers/test_database.dart';
import '../../../../helpers/window_size.dart';

/// A view model that shows a given step.
class _StepViewModel extends YnabImportViewModel {
  _StepViewModel(TestDatabase t, YnabImportState step)
    : super(
        importService: YnabImportService(),
        dataMapper: YnabDataMapper(
          accountRepo: t.accounts,
          categoryRepo: t.categories,
          payeeRepo: t.payees,
          transactionRepo: t.transactions,
          budgetRepo: t.budgets,
          scheduledTransactionRepo: t.scheduledTransactions,
          unitOfWork: t.unitOfWork,
        ),
      ) {
    state = step;
  }
}

YnabImportData _data() => YnabImportData(
  accounts: [
    for (var i = 0; i < 6; i++)
      YnabAccount(
        id: 'a$i',
        name: 'Account $i',
        type: AccountType.checking,
        onBudget: i != 5,
      ),
  ],
  categoryGroups: [YnabCategoryGroup(id: 'g', name: 'Everyday')],
  categories: [
    for (var i = 0; i < 5; i++)
      YnabCategory(id: 'c$i', groupId: 'g', name: 'Category $i'),
  ],
  transactions: const [],
  budgetEntries: const [],
  source: 'CSV',
  importedAt: DateTime.utc(2026, 11, 1),
  registerDateFormat: 'MM/dd/yyyy',
  dateFormatCandidates: const ['MM/dd/yyyy', 'dd/MM/yyyy'],
  categoriesOnlyInBudget: 2,
);

void main() {
  late TestDatabase t;
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    t = TestDatabase();
  });

  tearDown(() => t.close());

  final steps = <String, YnabImportState Function()>{
    'method': () => const YnabImportState(),
    'CSV files': () => const YnabImportState(
      currentStep: YnabImportStep.selectFiles,
      method: YnabImportMethod.nynabCsv,
      error: YnabImportError.filesMissing,
    ),
    'YNAB 4 budget': () => const YnabImportState(
      currentStep: YnabImportStep.selectFiles,
      method: YnabImportMethod.ynab4,
    ),
    'preview': () => YnabImportState(
      currentStep: YnabImportStep.preview,
      method: YnabImportMethod.nynabCsv,
      parsedData: _data(),
      previousImportAt: DateTime.utc(2026, 10, 1),
    ),
    'importing': () => const YnabImportState(
      currentStep: YnabImportStep.importing,
      isImporting: true,
    ),
    'success': () => const YnabImportState(
      currentStep: YnabImportStep.success,
      summary: YnabImportSummary(
        accounts: 6,
        categories: 5,
        transactions: 1200,
        trackingAccounts: 1,
      ),
    ),
  };

  Future<void> pump(
    WidgetTester tester,
    YnabImportState step, {
    double textScale = 1,
  }) async {
    await pumpRoutedScreen(
      tester,
      const YnabImportScreen(),
      overrides: [
        databaseProvider.overrideWithValue(t.db),
        sharedPreferencesProvider.overrideWithValue(prefs),
        ynabImportViewModelProvider.overrideWith(
          (ref) => _StepViewModel(t, step),
        ),
      ],
      textScale: textScale,
      // The importing step spins for ever.
      settle: false,
    );
    await tester.pump(const Duration(milliseconds: 500));
  }

  for (final MapEntry(key: name, value: step) in steps.entries) {
    testWidgets('$name: fits every window size and scrolls on short ones', (
      tester,
    ) async {
      await setWindowSize(tester, TestWindows.phone);
      await pump(tester, step());
      for (final MapEntry(key: size, value: window)
          in TestWindows.all.entries) {
        await setWindowSize(tester, window);
        await tester.pump(const Duration(milliseconds: 500));
        expect(tester.takeException(), isNull, reason: '$name at $size');
      }
      await unmountScreen(tester);
    });
  }

  testWidgets('the steps are a centered column on a tablet and span a '
      'phone', (tester) async {
    await setWindowSize(tester, TestWindows.tablet);
    await pump(tester, steps['method']!());
    final button = find.widgetWithIcon(ElevatedButton, Icons.table_chart);
    expectCentered(
      tester,
      button,
      width: kContentMaxWidth - 32,
      window: TestWindows.tablet.width,
    );
    await setWindowSize(tester, TestWindows.phone);
    await tester.pump();
    expectCentered(
      tester,
      button,
      width: TestWindows.phone.width - 32,
      window: TestWindows.phone.width,
    );
    await unmountScreen(tester);
  });

  testWidgets('the preview fills a phone as before: no page scrolling', (
    tester,
  ) async {
    await setWindowSize(tester, TestWindows.phone);
    // Without the banners and the date format choice, as most exports.
    await pump(
      tester,
      YnabImportState(
        currentStep: YnabImportStep.preview,
        method: YnabImportMethod.nynabCsv,
        parsedData: YnabImportData(
          accounts: _data().accounts,
          categoryGroups: _data().categoryGroups,
          categories: _data().categories,
          transactions: const [],
          budgetEntries: const [],
          source: 'CSV',
          importedAt: DateTime.utc(2026, 11, 1),
        ),
      ),
    );
    final page = tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position;
    expect(page.maxScrollExtent, 0);
    await unmountScreen(tester);
  });

  testWidgets('on 780 x 360 the preview scrolls to its Import button and '
      'the tab and its lists keep their state across a resize', (tester) async {
    await setWindowSize(tester, TestWindows.phoneLandscape);
    await pump(tester, steps['preview']!());
    await tester.tap(find.widgetWithText(Tab, 'Categories'));
    await tester.pump(const Duration(milliseconds: 500));

    final confirm = find.byType(ElevatedButton);
    await tester.ensureVisible(confirm);
    await tester.pump(const Duration(milliseconds: 500));
    expect(confirm.hitTestable(), findsOneWidget);

    await setWindowSize(tester, TestWindows.foldableOpen);
    await tester.pump(const Duration(milliseconds: 500));
    await setWindowSize(tester, TestWindows.phoneLandscape);
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
    expect(
      DefaultTabController.of(tester.element(find.byType(TabBar))).index,
      1,
    );
    await unmountScreen(tester);
  });

  testWidgets('200 % text on a foldable', (tester) async {
    await setWindowSize(tester, TestWindows.foldableOpen);
    for (final step in [steps['method']!, steps['success']!]) {
      await pump(tester, step(), textScale: 2);
      expect(tester.takeException(), isNull);
      await unmountScreen(tester);
    }
  });
}
