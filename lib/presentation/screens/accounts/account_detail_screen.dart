import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ledger_zero/presentation/providers/budget_currency_provider.dart';
import 'package:ledger_zero/presentation/providers/database_provider.dart';
import 'package:ledger_zero/presentation/providers/repository_providers.dart';
import 'package:ledger_zero/presentation/providers/transactions_provider.dart';
import 'package:ledger_zero/presentation/widgets/common/adaptive.dart';
import 'package:ledger_zero/presentation/widgets/common/app_loading_indicator.dart';
import 'package:ledger_zero/presentation/widgets/common/empty_state.dart';
import 'package:ledger_zero/presentation/widgets/common/load_error_view.dart';
import 'package:ledger_zero/presentation/widgets/common/safe_bottom.dart';
import 'package:ledger_zero/app/theme.dart';
import 'package:ledger_zero/domain/entities/transaction_filter.dart';
import 'package:ledger_zero/domain/entities/account.dart';
import 'package:ledger_zero/domain/entities/card_payments.dart';
import 'package:ledger_zero/presentation/providers/budget_provider.dart';
import 'package:ledger_zero/presentation/widgets/help/help_topics.dart';
import 'package:ledger_zero/presentation/widgets/help/info_button.dart';
import 'package:ledger_zero/presentation/widgets/charts/balance_trend_chart.dart';
import 'package:go_router/go_router.dart';
import 'package:ledger_zero/presentation/widgets/budget_currency_dialogs.dart';
import 'package:ledger_zero/presentation/widgets/csv_export_format_dialog.dart';
import 'package:ledger_zero/services/csv/transaction_export_service.dart';
import 'package:ledger_zero/l10n/app_localizations.dart';
import 'package:ledger_zero/presentation/providers/formatter_provider.dart';
import 'package:ledger_zero/presentation/providers/service_providers.dart';
import 'package:ledger_zero/presentation/providers/backup_providers.dart';
import 'package:ledger_zero/core/utils/logger.dart';
import 'package:ledger_zero/domain/entities/transaction.dart';
import 'package:ledger_zero/presentation/screens/transactions/widgets/transaction_list_item.dart';
import 'package:ledger_zero/presentation/screens/transactions/widgets/transaction_list_parts.dart';

final accountDetailProvider = StreamProvider.family
    .autoDispose<Account?, String>((ref, id) {
      return ref.watch(accountRepositoryProvider).watchAccount(id);
    });

/// The account's transactions, newest first, in pages like the
/// Transactions tab ([TransactionsNotifier.loadMore]); a split is listed
/// once, by its parent (which carries the account-side amount). Rebuilt
/// with the repository when the database is reopened.
final accountTransactionsProvider = StateNotifierProvider.autoDispose
    .family<TransactionsNotifier, TransactionsState, String>((ref, accountId) {
      ref.watch(transactionRepositoryProvider);
      return TransactionsNotifier.fixed(
        ref,
        TransactionFilter(accountIds: [accountId]),
      );
    });

/// The account's balance change per day, summed in SQL, for the balance
/// chart (which so never loads the account's rows).
final accountDailyTotalsProvider = StreamProvider.autoDispose
    .family<List<({DateTime date, int total})>, String>((ref, accountId) {
      return ref.watch(transactionsDaoProvider).watchDailyTotals(accountId);
    });

enum _DeleteAccountChoice { close, delete }

class AccountDetailScreen extends ConsumerWidget {
  final String accountId;

  const AccountDetailScreen({super.key, required this.accountId});

  Future<void> _setClosed(
    BuildContext context,
    WidgetRef ref,
    bool closed,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    if (closed && !await _confirmClosingWithSchedules(context, ref)) {
      return;
    }
    // Reopening a budget account into a budget that has another currency
    // now: refused, or relabelled if the user says so (amounts are never
    // converted).
    String? relabel;
    if (!closed && context.mounted) {
      final account = ref.read(accountDetailProvider(accountId)).valueOrNull;
      final budget = ref.read(budgetCurrencyProvider);
      if (account != null &&
          account.onBudget &&
          budget.isFixed &&
          account.currency != budget.currency) {
        if (!await confirmJoinInBudgetCurrency(
              context,
              accountCurrency: account.currency,
              budgetCurrency: budget.currency,
            ) ||
            !context.mounted) {
          return;
        }
        relabel = budget.currency;
      }
    }
    try {
      final released = await ref
          .read(accountServiceProvider)
          .setClosed(accountId, closed, currency: relabel);
      if (closed) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              released > 0
                  ? l10n.accountReleased(
                      ref.read(appFormatterProvider).formatMoney(released),
                    )
                  : l10n.accountClosedMessage,
            ),
          ),
        );
      }
    } catch (e, st) {
      Logger.error('Closing account $accountId failed', e, st);
      messenger.showSnackBar(SnackBar(content: Text(l10n.accountUpdateFailed)));
    }
  }

  /// Scheduled transactions book nothing into a closed account: when some
  /// target this one, the user is told and asked to confirm.
  Future<bool> _confirmClosingWithSchedules(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final schedules = await ref
        .read(scheduledTransactionRepositoryProvider)
        .getAllScheduledTransactions();
    final active = schedules
        .where((s) => s.accountId == accountId && s.nextDate != null)
        .length;
    if (active == 0 || !context.mounted) {
      return true;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        key: const Key('closeAccount.schedulesWarning'),
        // Scrolls on a short window.
        scrollable: true,
        title: Text(l10n.closeAccount),
        content: Text(l10n.closeAccountSchedulesWarning(active)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.closeAccount),
          ),
        ],
      ),
    );
    return confirmed == true;
  }

  /// Offers closing (recommended) or permanently deleting the account.
  Future<void> _deleteAccount(
    BuildContext context,
    WidgetRef ref,
    Account? account,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final canClose = account != null && !account.isClosed;
    final choice = await showDialog<_DeleteAccountChoice>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteAccount),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (canClose) ...[
                Text(l10n.deleteAccountCloseRecommendation),
                const SizedBox(height: 12),
              ],
              Text(l10n.deleteAccountPermanentWarning),
              const SizedBox(height: 12),
              Text(l10n.deleteAccountTransfersWarning),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          if (canClose)
            FilledButton(
              key: const Key('deleteAccount.close'),
              onPressed: () =>
                  Navigator.pop(context, _DeleteAccountChoice.close),
              child: Text(l10n.closeAccountInstead),
            ),
          TextButton(
            key: const Key('deleteAccount.delete'),
            onPressed: () =>
                Navigator.pop(context, _DeleteAccountChoice.delete),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: Text(l10n.deletePermanently),
          ),
        ],
      ),
    );
    if (choice == null || !context.mounted) {
      return;
    }
    if (choice == _DeleteAccountChoice.close) {
      await _setClosed(context, ref, true);
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    try {
      final converted = await ref
          .read(accountServiceProvider)
          .deleteAccount(accountId);
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.accountDeletedMessage(converted))),
      );
      if (context.mounted) {
        context.pop();
      }
    } catch (e, st) {
      Logger.error('Deleting account $accountId failed', e, st);
      messenger.showSnackBar(SnackBar(content: Text(l10n.deleteAccountFailed)));
    }
  }

  Future<void> _export(
    BuildContext context,
    WidgetRef ref,
    Account account,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final format = await chooseTransactionCsvFormat(context);
    if (format == null) {
      return;
    }
    try {
      final transactions = await ref
          .read(transactionRepositoryProvider)
          .getTransactionsByAccount(accountId);
      final payees = await ref.read(payeeRepositoryProvider).getAllPayees();
      final categories = await ref
          .read(categoryRepositoryProvider)
          .getAllCategories();
      final groups = await ref
          .read(categoryRepositoryProvider)
          .getAllCategoryGroups();
      await TransactionExportService(
        files: ref.read(exportFileServiceProvider),
      ).exportTransactionsToCsv(
        transactions: transactions,
        payeeNames: {for (final p in payees) p.id: p.name},
        categoryNames: TransactionExportService.qualifiedCategoryNames(
          categories,
          groups,
        ),
        accountNames: {account.id: account.name},
        filenamePrefix: 'export_${account.name.replaceAll(' ', '_')}',
        shareText: l10n.transactionsShareText,
        format: format,
      );
    } catch (e, st) {
      Logger.error('Exporting account $accountId failed', e, st);
      messenger.showSnackBar(SnackBar(content: Text(l10n.exportFailedGeneric)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountAsync = ref.watch(accountDetailProvider(accountId));
    final l10n = AppLocalizations.of(context)!;
    // The partner's personal account is read-only here.
    final readOnly = accountAsync.value?.isPartners ?? false;

    return Scaffold(
      appBar: AppBar(
        title: accountAsync.when(
          data: (account) => Text(account?.name ?? l10n.accountDetails),
          loading: () => Text(l10n.loading),
          error: (_, _) => Text(l10n.error),
        ),
        actions: [
          if (!readOnly) ...[
            IconButton(
              icon: const Icon(Icons.edit),
              tooltip: l10n.editAccount,
              onPressed: () => context.goNamed(
                'edit-account',
                pathParameters: {'id': accountId},
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (value) async {
                if (value == 'delete') {
                  await _deleteAccount(context, ref, accountAsync.value);
                } else if (value == 'close') {
                  final account = accountAsync.value;
                  if (account != null) {
                    await _setClosed(context, ref, !account.isClosed);
                  }
                } else if (value == 'reconcile') {
                  context.goNamed(
                    'reconcile-account',
                    pathParameters: {'id': accountId},
                  );
                } else if (value == 'export') {
                  final account = accountAsync.value;
                  if (account != null) {
                    await _export(context, ref, account);
                  }
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'reconcile',
                  child: Text(l10n.reconcileAccount),
                ),
                PopupMenuItem(value: 'export', child: Text(l10n.exportToCsv)),
                PopupMenuItem(
                  value: 'close',
                  child: Text(
                    accountAsync.value?.isClosed == true
                        ? l10n.reopenAccount
                        : l10n.closeAccount,
                  ),
                ),
                PopupMenuItem(value: 'delete', child: Text(l10n.deleteAccount)),
              ],
            ),
          ],
        ],
      ),
      body: accountAsync.when(
        data: (account) {
          if (account == null) {
            return Center(child: Text(l10n.accountNotFound));
          }
          if (account.isPartners) {
            return _PartnerAccountView(account: account);
          }
          return _AccountBody(account: account);
        },
        loading: () => const AppLoadingIndicator(),
        error: (e, s) => LoadErrorView(error: e, stackTrace: s),
      ),
    );
  }
}

/// The room the rows keep below a pinned header: about three rows.
const double _minListHeight = 180;

/// The card payment, the balance chart and the account's transactions, in
/// one centered column.
///
/// As on a phone, the card payment and the chart stay above the list while
/// it scrolls, as long as that leaves the rows [_minListHeight]. On a short
/// window (a phone in landscape, a small split screen) they scroll away
/// with the rows instead, which would otherwise get almost no room.
class _AccountBody extends StatefulWidget {
  const _AccountBody({required this.account});

  final Account account;

  @override
  State<_AccountBody> createState() => _AccountBodyState();
}

class _AccountBodyState extends State<_AccountBody> {
  /// The header's height in the last layout (`null` before the first).
  double? _headerHeight;

  /// Moves the header between the two slivers with its state.
  final _headerKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final account = widget.account;
    return LayoutBuilder(
      builder: (context, constraints) {
        final gutter = contentGutter(constraints.maxWidth);
        final header = _MeasureHeight(
          key: _headerKey,
          onHeight: (height) {
            if (mounted && height != _headerHeight) {
              setState(() => _headerHeight = height);
            }
          },
          child: ColoredBox(
            // The rows scroll under a pinned header.
            color: Theme.of(context).scaffoldBackgroundColor,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: gutter),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (CardPayments.isBudgetCard(account))
                    _CardPaymentCard(account: account),
                  TransactionListChartWrapper(
                    accountId: account.id,
                    startingBalance: account.startingBalance,
                    currencyCode: account.currency,
                  ),
                ],
              ),
            ),
          ),
        );
        final pinned =
            (_headerHeight ?? 0) + _minListHeight <= constraints.maxHeight;
        // Only the header's sliver changes: the list (and the scroll
        // position) stays.
        return CustomScrollView(
          slivers: [
            if (pinned)
              PinnedHeaderSliver(child: header)
            else
              SliverToBoxAdapter(child: header),
            TransactionList(accountId: account.id, currency: account.currency),
          ],
        );
      },
    );
  }
}

/// Reports its child's height after each layout that changed it.
class _MeasureHeight extends SingleChildRenderObjectWidget {
  const _MeasureHeight({super.key, required this.onHeight, super.child});

  final ValueChanged<double> onHeight;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMeasureHeight(onHeight);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderMeasureHeight renderObject,
  ) {
    renderObject.onHeight = onHeight;
  }
}

class _RenderMeasureHeight extends RenderProxyBox {
  _RenderMeasureHeight(this.onHeight);

  ValueChanged<double> onHeight;
  double? _reported;

  @override
  void performLayout() {
    super.performLayout();
    final height = size.height;
    if (height != _reported) {
      _reported = height;
      // Not during layout: the parent rebuilds with the new height.
      WidgetsBinding.instance.addPostFrameCallback((_) => onHeight(height));
    }
  }
}

/// A budget credit card's payment category: what is set aside to pay the
/// card and what is still missing (see docs/BUDGETING_RULES.md, "Credit
/// cards").
class _CardPaymentCard extends ConsumerWidget {
  const _CardPaymentCard({required this.account});

  final Account account;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(cardPaymentStatusProvider(account.id)).valueOrNull;
    if (status == null) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context)!;
    final fmt = ref.watch(appFormatterProvider);
    String money(int amount) =>
        fmt.formatMoney(amount, currencyCode: account.currency);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Card(
        key: const Key('account.cardPayment'),
        child: ListTile(
          leading: const Icon(Icons.credit_score_outlined),
          title: Text(l10n.accountCardPaymentTitle),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.accountCardPaymentAvailable(money(status.available))),
              Text(
                status.missing > 0
                    ? l10n.cardPaymentMissing(money(status.missing))
                    : l10n.cardPaymentCovered,
                style: TextStyle(
                  color: status.missing > 0
                      ? AppSemanticColors.of(context).warning
                      : AppSemanticColors.of(context).success,
                ),
              ),
            ],
          ),
          trailing: const InfoButton(HelpTopic.cardPayments),
        ),
      ),
    );
  }
}

/// The partner's personal account: its balance as their phone shared it,
/// and why there are no transactions.
class _PartnerAccountView extends ConsumerWidget {
  const _PartnerAccountView({required this.account});

  final Account account;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return ContentWidthBuilder(
      builder: (context, gutter) => ListView(
        padding: EdgeInsets.fromLTRB(
          16 + gutter,
          16,
          16 + gutter,
          16,
        ).plusSafeBottom(context),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.accountBalanceLabel,
                    style: theme.textTheme.labelLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    ref
                        .watch(appFormatterProvider)
                        .formatMoney(
                          account.balance,
                          currencyCode: account.currency,
                        ),
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            key: const Key('account.partnerNotice'),
            color: theme.colorScheme.secondaryContainer,
            child: ListTile(
              leading: Icon(
                Icons.lock_person_outlined,
                color: theme.colorScheme.onSecondaryContainer,
              ),
              title: Text(
                l10n.accountPartnerTitle,
                style: TextStyle(color: theme.colorScheme.onSecondaryContainer),
              ),
              subtitle: Text(
                l10n.accountPartnerBody,
                style: TextStyle(color: theme.colorScheme.onSecondaryContainer),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class TransactionListChartWrapper extends ConsumerWidget {
  final String accountId;
  final int startingBalance;
  final String? currencyCode;
  const TransactionListChartWrapper({
    super.key,
    required this.accountId,
    required this.startingBalance,
    this.currencyCode,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totalsAsync = ref.watch(accountDailyTotalsProvider(accountId));
    return totalsAsync.when(
      data: (totals) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Card(
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: BalanceTrendChart.daily(
              dailyTotals: totals,
              startingBalance: startingBalance,
              currencyCode: currencyCode,
            ),
          ),
        ),
      ),
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
    );
  }
}

/// The account's transactions: a sliver for the detail screen's scroll
/// view, centered at [kContentMaxWidth].
class TransactionList extends ConsumerWidget {
  final String accountId;
  final String currency;

  const TransactionList({
    super.key,
    required this.accountId,
    required this.currency,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(accountTransactionsProvider(accountId));
    final notifier = ref.read(accountTransactionsProvider(accountId).notifier);
    final lookups = ref.watch(transactionLookupsProvider);
    final l10n = AppLocalizations.of(context)!;

    return state.transactions.when(
      data: (transactions) {
        if (transactions.isEmpty) {
          return SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: Icons.receipt_long_outlined,
              title: l10n.noTransactions,
              description: l10n.emptyAccountTransactionsMessage,
              actionLabel: l10n.addTransaction,
              onAction: () =>
                  context.push('/add-transaction?accountId=$accountId'),
            ),
          );
        }

        final hasMore = notifier.hasMore;
        // Newest first, under a heading per day with the day's total.
        final items = flattenByDay(transactions, sort: state.sort);
        final dayTotals = completeDayTotals(
          transactions,
          hasMore: hasMore,
          currencyOf: (_) => currency,
        );
        return SliverLayoutBuilder(
          builder: (context, constraints) {
            final gutter = contentGutter(constraints.crossAxisExtent);
            return SliverPadding(
              padding: EdgeInsets.fromLTRB(
                gutter,
                0,
                gutter,
                8,
              ).plusSafeBottom(context),
              sliver: SliverList.builder(
                // A progress row at the end while more rows may exist.
                itemCount: items.length + (hasMore ? 1 : 0),
                itemBuilder: (context, index) {
                  // Close to the end of the loaded rows: ask for the next page
                  // (ignored while one is on its way).
                  if (hasMore && index >= items.length - 10) {
                    WidgetsBinding.instance.addPostFrameCallback(
                      (_) => notifier.loadMore(),
                    );
                  }
                  if (index == items.length) {
                    return const Padding(
                      key: Key('account.transactions.more'),
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  final item = items[index];
                  if (item is DateTime) {
                    return TransactionDateHeader(
                      date: item,
                      total: dayTotals[item]?.total,
                      currencyCode: currency,
                    );
                  }
                  final t = item as Transaction;
                  final memo = t.memo?.trim();
                  return TransactionListItem(
                    transaction: t,
                    // Without a payee, the memo says what the row is.
                    payeeName:
                        lookups.payeeLabel(t, l10n) ??
                        (memo == null || memo.isEmpty ? null : memo),
                    categoryName: lookups.categoryLabel(t, l10n),
                    category: lookups.categoryOf(t),
                    isSplit: lookups.isSplit(t),
                    currencyCode: currency,
                    showDate: state.sort.field != TransactionSortField.date,
                    showDivider: index > 0 && items[index - 1] is! DateTime,
                    onTap: () => context.push('/edit-transaction/${t.id}'),
                  );
                },
              ),
            );
          },
        );
      },
      loading: () => const SliverFillRemaining(child: AppLoadingIndicator()),
      error: (e, s) => SliverFillRemaining(
        hasScrollBody: false,
        child: LoadErrorView(error: e, stackTrace: s),
      ),
    );
  }
}
