import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ledger_zero/core/money/currency.dart';
import 'package:ledger_zero/domain/entities/account.dart';
import 'package:ledger_zero/l10n/app_localizations.dart';
import 'package:ledger_zero/presentation/providers/budget_currency_provider.dart';
import 'package:ledger_zero/presentation/providers/formatter_provider.dart';
import 'package:ledger_zero/presentation/screens/settings/import/ynab/ynab_import_state.dart';
import 'package:ledger_zero/presentation/screens/settings/import/ynab/ynab_import_view_model.dart';
import 'package:ledger_zero/presentation/widgets/common/adaptive.dart';
import 'package:ledger_zero/services/import/ynab_data_mapper.dart';

/// The widest a step of the YNAB import gets, except the preview: a short
/// text over a few buttons (like an onboarding page).
const double kYnabStepMaxWidth = 560;

class YnabImportScreen extends ConsumerWidget {
  const YnabImportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(ynabImportViewModelProvider);
    final viewModel = ref.read(ynabImportViewModelProvider.notifier);
    final l10n = AppLocalizations.of(context)!;

    return PopScope(
      canPop: !state.isImporting,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.ynabImportTitle),
          leading:
              state.currentStep != YnabImportStep.selectMethod &&
                  state.currentStep != YnabImportStep.success
              ? IconButton(
                  icon: const Icon(Icons.arrow_back),
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: state.isImporting ? null : viewModel.goBack,
                )
              : null,
          actions: [
            if (!state.isImporting &&
                state.currentStep != YnabImportStep.success)
              TextButton(
                onPressed: () {
                  viewModel.cancel();
                  context.pop();
                },
                child: Text(l10n.cancel),
              ),
          ],
        ),
        // A centered column on a wide window; the gutter is part of the
        // step's scroll padding, so the whole width scrolls. The preview
        // (lists and mappings) takes the full content width; the other
        // steps are a line or two of text over a few buttons and keep to
        // a narrower column, so the buttons are not stretched across a
        // tablet.
        body: SafeArea(
          child: ContentWidthBuilder(
            maxWidth: state.currentStep == YnabImportStep.preview
                ? kContentMaxWidth
                : kYnabStepMaxWidth + 32,
            builder: (context, gutter) => Column(
              children: [
                Expanded(
                  child: _FillOrScroll(
                    padding: EdgeInsets.fromLTRB(
                      16 + gutter,
                      16,
                      16 + gutter,
                      state.error == null ? 16 : 0,
                    ),
                    measure: state.currentStep == YnabImportStep.preview,
                    child: _buildStepContent(
                      context,
                      ref,
                      l10n,
                      state,
                      viewModel,
                    ),
                  ),
                ),
                if (state.error != null)
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      24 + gutter,
                      8,
                      24 + gutter,
                      24,
                    ),
                    child: Text(
                      _errorText(l10n, state),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _errorText(AppLocalizations l10n, YnabImportState state) {
    switch (state.error!) {
      case YnabImportError.filePickFailed:
        return l10n.ynabImportErrorFilePick;
      case YnabImportError.folderPickFailed:
        return l10n.ynabImportErrorFolderPick;
      case YnabImportError.filesMissing:
        return l10n.ynabImportErrorFilesMissing;
      case YnabImportError.folderMissing:
        return l10n.ynabImportErrorFolderMissing;
      case YnabImportError.missingColumns:
        return l10n.ynabImportErrorMissingColumns(state.errorDetail ?? '');
      case YnabImportError.invalidYnab4Folder:
        return l10n.ynabImportErrorInvalidYnab4;
      case YnabImportError.invalidYnab4Zip:
        return l10n.ynabImportErrorInvalidYnab4Zip;
      case YnabImportError.invalidExportZip:
        return l10n.ynabImportErrorInvalidZip;
      case YnabImportError.invalidDates:
        return l10n.ynabImportErrorInvalidDates(state.errorDetail ?? '');
      case YnabImportError.missingBudgetColumns:
        return l10n.ynabImportErrorMissingBudgetColumns(
          state.errorDetail ?? '',
        );
      case YnabImportError.invalidAmount:
        return l10n.ynabImportErrorInvalidAmount(state.errorDetail ?? '');
      case YnabImportError.unreadableFiles:
        return l10n.ynabImportErrorUnreadable;
      case YnabImportError.importFailed:
        return l10n.ynabImportErrorImportFailed;
    }
  }

  static String _accountTypeLabel(AppLocalizations l10n, AccountType type) {
    switch (type) {
      case AccountType.checking:
        return l10n.ynabImportAccountTypeChecking;
      case AccountType.savings:
        return l10n.ynabImportAccountTypeSavings;
      case AccountType.credit:
        return l10n.ynabImportAccountTypeCredit;
      case AccountType.cash:
        return l10n.ynabImportAccountTypeCash;
      case AccountType.investment:
        return l10n.accountTypeInvestment;
    }
  }

  Widget _buildStepContent(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    YnabImportState state,
    YnabImportViewModel viewModel,
  ) {
    switch (state.currentStep) {
      case YnabImportStep.selectMethod:
        return _buildMethodSelection(context, l10n, viewModel);
      case YnabImportStep.selectFiles:
        return _buildFileSelection(context, l10n, state, viewModel);
      case YnabImportStep.preview:
        return _buildPreview(context, ref, l10n, state, viewModel);
      case YnabImportStep.importing:
        return _buildImporting(context, l10n);
      case YnabImportStep.success:
        return _buildSuccess(context, l10n, state);
    }
  }

  Widget _buildMethodSelection(
    BuildContext context,
    AppLocalizations l10n,
    YnabImportViewModel viewModel,
  ) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          l10n.ynabImportSelectVersion,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 32),
        ElevatedButton.icon(
          onPressed: () => viewModel.setMethod(YnabImportMethod.nynabCsv),
          icon: const Icon(Icons.table_chart),
          label: Text(l10n.ynabImportMethodCsv),
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 50),
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: () => viewModel.setMethod(YnabImportMethod.ynab4),
          icon: const Icon(Icons.folder),
          label: Text(l10n.ynabImportMethodYnab4),
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 50),
          ),
        ),
        const SizedBox(height: 32),
        Text(
          l10n.ynabImportMethodHint,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildFileSelection(
    BuildContext context,
    AppLocalizations l10n,
    YnabImportState state,
    YnabImportViewModel viewModel,
  ) {
    if (state.method == YnabImportMethod.nynabCsv) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        // The button sits at the bottom of the step; on a short window
        // it follows the files and the step scrolls.
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.ynabImportUploadCsvTitle,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              ListTile(
                key: const Key('ynab_export_zip'),
                title: Text(l10n.ynabImportZipTile),
                subtitle: Text(l10n.ynabImportZipHint),
                leading: const Icon(Icons.folder_zip),
                trailing: const Icon(Icons.upload_file),
                onTap: viewModel.pickExportZip,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: const BorderSide(color: Colors.grey),
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                title: const Text('Register.csv'),
                subtitle: Text(
                  state.registerName ?? l10n.ynabImportNotSelected,
                ),
                leading: const Icon(Icons.receipt_long),
                trailing: const Icon(Icons.upload_file),
                onTap: viewModel.pickRegisterFile,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: const BorderSide(color: Colors.grey),
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                title: const Text('Budget.csv'),
                subtitle: Text(state.budgetName ?? l10n.ynabImportNotSelected),
                leading: const Icon(Icons.pie_chart),
                trailing: const Icon(Icons.upload_file),
                onTap: viewModel.pickBudgetFile,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: const BorderSide(color: Colors.grey),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: state.isLoading
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton(
                    onPressed:
                        (state.registerName != null && state.budgetName != null)
                        ? viewModel.validateAndParse
                        : null,
                    child: Text(l10n.ynabImportNextPreview),
                  ),
          ),
        ],
      );
    } else {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        // The button sits at the bottom of the step; on a short window
        // it follows the files and the step scrolls.
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.ynabImportSelectFolderTitle,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              ListTile(
                title: Text(l10n.ynabImportBudgetFolder),
                subtitle: Text(
                  state.ynab4FolderPath ?? l10n.ynabImportNotSelected,
                ),
                leading: const Icon(Icons.folder_open),
                trailing: const Icon(Icons.folder),
                onTap: viewModel.pickYnab4Folder,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: const BorderSide(color: Colors.grey),
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                key: const Key('ynab4_zip'),
                title: Text(l10n.ynabImportYnab4Zip),
                subtitle: Text(
                  state.ynab4Zip?.name ?? l10n.ynabImportNotSelected,
                ),
                leading: const Icon(Icons.folder_zip),
                trailing: const Icon(Icons.upload_file),
                onTap: viewModel.pickYnab4Zip,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: const BorderSide(color: Colors.grey),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.ynabImportYnab4ZipHint,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: state.isLoading
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton(
                    onPressed: state.hasYnab4Source
                        ? viewModel.validateAndParse
                        : null,
                    child: Text(l10n.ynabImportNextPreview),
                  ),
          ),
        ],
      );
    }
  }

  Widget _buildPreview(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    YnabImportState state,
    YnabImportViewModel viewModel,
  ) {
    final data = state.parsedData!;
    final scheme = Theme.of(context).colorScheme;
    final previous = state.previousImportAt;
    final dateFormat = data.registerDateFormat;
    final dateFormatChoices = {
      ...data.dateFormatCandidates,
      ?dateFormat,
    }.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.ynabImportPreviewTitle,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.ynabImportPreviewSubtitle,
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
        if (previous != null) ...[
          const SizedBox(height: 8),
          Container(
            key: const Key('ynab_already_imported'),
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: scheme.errorContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(Icons.warning, color: scheme.onErrorContainer),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.ynabImportAlreadyImported(
                      ref.watch(appFormatterProvider).formatDate(previous),
                    ),
                    style: TextStyle(color: scheme.onErrorContainer),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (state.accountMerges.isNotEmpty) ...[
          const SizedBox(height: 8),
          _mergeWarning(context, ref, l10n, state.accountMerges),
        ],
        if (dateFormat != null && dateFormatChoices.length > 1) ...[
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            key: const Key('ynab_date_format'),
            initialValue: dateFormat,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.ynabImportDateFormat),
            items: [
              for (final f in dateFormatChoices)
                DropdownMenuItem(value: f, child: Text(f)),
            ],
            onChanged: state.isLoading
                ? null
                : (f) {
                    if (f != null && f != dateFormat) {
                      viewModel.setRegisterDateFormat(f);
                    }
                  },
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              l10n.ynabImportDateFormatAmbiguous,
              style: TextStyle(color: scheme.error, fontSize: 12),
            ),
          ),
        ],
        const SizedBox(height: 16),
        Expanded(
          // On a short window the step scrolls and the lists keep this.
          child: _ScrollingPart(
            height: 240,
            child: DefaultTabController(
              length: 2,
              child: Column(
                children: [
                  TabBar(
                    tabs: [
                      Tab(text: l10n.accounts),
                      Tab(text: l10n.categories),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        // Accounts Tab
                        ListView.builder(
                          itemCount: data.accounts.length + 1,
                          itemBuilder: (context, index) {
                            if (index == data.accounts.length) {
                              return Padding(
                                padding: const EdgeInsets.all(12),
                                child: Text(
                                  l10n.ynabImportTrackingHint,
                                  style: TextStyle(
                                    color: scheme.onSurfaceVariant,
                                    fontSize: 12,
                                  ),
                                ),
                              );
                            }
                            final acc = data.accounts[index];
                            final merged = state.accountMerges.any(
                              (m) => m.ynabAccountId == acc.id,
                            );
                            return SwitchListTile(
                              key: Key('ynab_tracking_${acc.id}'),
                              secondary: const Icon(
                                Icons.account_balance_wallet,
                              ),
                              title: Text(acc.name),
                              subtitle: Text(
                                merged
                                    ? l10n.ynabImportMergedAccount
                                    : acc.onBudget
                                    ? l10n.ynabImportAccountSubtitle(
                                        _accountTypeLabel(l10n, acc.type),
                                        acc.isClosed
                                            ? l10n.ynabImportAccountClosed
                                            : l10n.ynabImportAccountActive,
                                      )
                                    : l10n.ynabImportTrackingAccount,
                              ),
                              value: !acc.onBudget,
                              // An existing account keeps its setting.
                              onChanged: merged
                                  ? null
                                  : (tracking) =>
                                        viewModel.setTracking(acc.id, tracking),
                            );
                          },
                        ),
                        // Categories Tab
                        ListView.builder(
                          itemCount: data.categoryGroups.length,
                          itemBuilder: (context, index) {
                            final group = data.categoryGroups[index];
                            final cats = data.categories
                                .where((c) => c.groupId == group.id)
                                .toList();

                            if (cats.isEmpty) {
                              return const SizedBox.shrink();
                            }

                            return ExpansionTile(
                              title: Text(group.name),
                              subtitle: Text(
                                l10n.ynabImportCategoryCount(cats.length),
                              ),
                              children: cats
                                  .map(
                                    (c) => ListTile(
                                      title: Text(c.name),
                                      dense: true,
                                      leading: const Icon(
                                        Icons.category,
                                        size: 16,
                                      ),
                                    ),
                                  )
                                  .toList(),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Once accounts are in the budget, the imported ones use its
        // currency (the view model enforces it at import).
        Consumer(
          builder: (context, ref, _) {
            final budget = ref.watch(budgetCurrencyProvider);
            final currency = budget.isFixed ? budget.currency : state.currency;
            return DropdownButtonFormField<String>(
              key: ValueKey('ynab_import_currency-${budget.isFixed}'),
              initialValue: currency,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: l10n.ynabImportCurrency,
                helperText: budget.isFixed
                    ? l10n.ynabImportCurrencyFixed(budget.currency)
                    : null,
                helperMaxLines: 3,
              ),
              items: [
                for (final code
                    in budget.isFixed
                        ? {currency}
                        : {...supportedCurrencyCodes, currency})
                  DropdownMenuItem(value: code, child: Text(code)),
              ],
              onChanged: budget.isFixed
                  ? null
                  : (code) {
                      if (code != null) {
                        viewModel.setCurrency(code);
                      }
                    },
            );
          },
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              _buildStatRow(
                context,
                l10n.ynabImportTotalTransactions,
                data.transactions.length,
              ),
              _buildStatRow(
                context,
                l10n.ynabImportCategoriesCount,
                data.categories.length,
              ),
              if (data.categoriesOnlyInBudget > 0)
                _buildStatRow(
                  context,
                  l10n.ynabImportCategoriesOnlyInBudget,
                  data.categoriesOnlyInBudget,
                ),
              _buildStatRow(
                context,
                l10n.ynabImportBudgetEntries,
                data.budgetEntries.length,
              ),
              if (data.scheduledTransactions.isNotEmpty)
                _buildStatRow(
                  context,
                  l10n.ynabImportScheduledTransactions,
                  data.scheduledTransactions.length,
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: viewModel.startImport,
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Theme.of(context).colorScheme.onPrimary,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: Text(l10n.ynabImportConfirm),
          ),
        ),
      ],
    );
  }

  /// Which accounts go into existing ones, and whose starting balance the
  /// import sets to 0 (YNAB's own starting balance replaces it).
  Widget _mergeWarning(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    List<YnabAccountMerge> merges,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final fmt = ref.watch(appFormatterProvider);
    final style = TextStyle(color: scheme.onErrorContainer);
    return Container(
      key: const Key('ynab_merged_accounts'),
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning, color: scheme.onErrorContainer),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.ynabImportMergedAccounts(
                    {for (final m in merges) m.name}.join(', '),
                  ),
                  style: style,
                ),
                for (final m in merges)
                  if (m.replacedStartingBalance != 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        l10n.ynabImportMergedStartingBalance(
                          m.name,
                          fmt.formatMoney(
                            m.replacedStartingBalance,
                            currencyCode: m.currency,
                          ),
                        ),
                        key: Key('ynab_merged_start_${m.ynabAccountId}'),
                        style: style,
                      ),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(BuildContext context, String label, int count) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // A long label wraps instead of pushing the count out.
          Expanded(child: Text(label)),
          Text(
            AppLocalizations.of(context)!.integerValue(count),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildImporting(BuildContext context, AppLocalizations l10n) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(
          width: 64,
          height: 64,
          child: CircularProgressIndicator(strokeWidth: 6),
        ),
        const SizedBox(height: 32),
        Text(
          l10n.ynabImportInProgressTitle,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.ynabImportInProgressBody,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 48),
        const Icon(Icons.warning_amber_rounded, color: Colors.amber, size: 32),
        const SizedBox(height: 8),
        Text(
          l10n.ynabImportDoNotClose,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildSuccess(
    BuildContext context,
    AppLocalizations l10n,
    YnabImportState state,
  ) {
    final summary = state.summary;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.green.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_circle,
              color: Colors.green,
              size: 80,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            l10n.ynabImportSuccessTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.ynabImportSuccessBody,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(16),
            constraints: const BoxConstraints(maxWidth: 400),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
            child: Column(
              children: [
                _buildSuccessStat(
                  context,
                  Icons.account_balance,
                  l10n.integerValue(summary?.accounts ?? 0),
                  l10n.accounts,
                ),
                const Divider(height: 24),
                _buildSuccessStat(
                  context,
                  Icons.category,
                  l10n.integerValue(summary?.categories ?? 0),
                  l10n.categories,
                ),
                const Divider(height: 24),
                _buildSuccessStat(
                  context,
                  Icons.receipt_long,
                  l10n.integerValue(summary?.transactions ?? 0),
                  l10n.transactions,
                ),
              ],
            ),
          ),
          if ((summary?.trackingAccounts ?? 0) > 0) ...[
            const SizedBox(height: 16),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Text(
                l10n.ynabImportTrackingSkipped(summary!.trackingAccounts),
                key: const Key('ynab_tracking_skipped'),
                textAlign: TextAlign.center,
              ),
            ),
          ],
          const SizedBox(height: 40),
          ElevatedButton(
            onPressed: () {
              // Go to budget screen or home
              context.go('/budget');
            },
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(200, 50),
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Theme.of(context).colorScheme.onPrimary,
            ),
            child: Text(l10n.ynabImportStartBudgeting),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessStat(
    BuildContext context,
    IconData icon,
    String count,
    String label,
  ) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: Theme.of(context).colorScheme.primary),
        ),
        const SizedBox(width: 16),
        // Large text wraps instead of overflowing the card.
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                count,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                label,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A step of the import: it fills the height it gets, as the steps are laid
/// out for a phone; on a window too short for it (a phone in landscape, a
/// small split-screen window) it keeps the height it needs and scrolls.
class _FillOrScroll extends StatelessWidget {
  const _FillOrScroll({
    required this.padding,
    required this.child,
    this.measure = false,
  });

  final EdgeInsets padding;
  final Widget child;

  /// [child] has a flexible part (the preview's tabs), so its height is
  /// measured ([IntrinsicHeight]). Without it, [child] gets at least the
  /// height there is and must not use `Expanded` or `Spacer`.
  final bool measure;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      padding: padding,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: math.max(0.0, constraints.maxHeight - padding.vertical),
        ),
        child: measure ? IntrinsicHeight(child: child) : child,
      ),
    ),
  );
}

/// Reports [height] as its child's intrinsic height, for a part that
/// scrolls by itself (and cannot be measured): in an [IntrinsicHeight]
/// column it gets at least [height], and all that is left over.
class _ScrollingPart extends SingleChildRenderObjectWidget {
  const _ScrollingPart({required this.height, required super.child});

  final double height;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderScrollingPart(height);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderScrollingPart renderObject,
  ) => renderObject.height = height;
}

class _RenderScrollingPart extends RenderProxyBox {
  _RenderScrollingPart(this._height);

  double _height;
  set height(double value) {
    if (value != _height) {
      _height = value;
      markNeedsLayout();
    }
  }

  @override
  double computeMinIntrinsicHeight(double width) => _height;

  @override
  double computeMaxIntrinsicHeight(double width) => _height;
}
