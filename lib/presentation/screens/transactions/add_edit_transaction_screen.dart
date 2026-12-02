import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ledger_zero/core/providers/shared_preferences_provider.dart';
import 'package:ledger_zero/core/utils/form_utils.dart';
import 'package:ledger_zero/core/utils/logger.dart';
import 'package:ledger_zero/domain/entities/account.dart';
import 'package:ledger_zero/domain/entities/payee.dart';
import 'package:ledger_zero/domain/entities/scheduled_transaction.dart';
import 'package:ledger_zero/domain/entities/transaction.dart';
import 'package:ledger_zero/domain/services/transaction_service.dart';
import 'package:ledger_zero/domain/undo/transaction_undo_actions.dart';
import 'package:ledger_zero/l10n/app_localizations.dart';
import 'package:ledger_zero/presentation/providers/data_providers.dart';
import 'package:ledger_zero/presentation/providers/formatter_provider.dart';
import 'package:ledger_zero/presentation/providers/repository_providers.dart';
import 'package:ledger_zero/presentation/providers/service_providers.dart';
import 'package:ledger_zero/presentation/providers/settings_provider.dart';
import 'package:ledger_zero/presentation/screens/transactions/form/transaction_dialogs.dart';
import 'package:ledger_zero/presentation/screens/transactions/form/transaction_draft.dart';
import 'package:ledger_zero/presentation/screens/transactions/form/transaction_form_body.dart';
import 'package:ledger_zero/presentation/screens/transactions/form/transaction_form_controller.dart';
import 'package:ledger_zero/presentation/screens/transactions/transaction_tutorial_manager.dart';
import 'package:ledger_zero/presentation/widgets/common/adaptive.dart';
import 'package:ledger_zero/presentation/widgets/common/error_view.dart';
import 'package:ledger_zero/presentation/widgets/common/load_error_view.dart';
import 'package:ledger_zero/presentation/widgets/common/safe_bottom.dart';
import 'package:ledger_zero/presentation/widgets/common/unsaved_changes_guard.dart';
import 'package:uuid/uuid.dart';

export 'package:ledger_zero/presentation/screens/transactions/form/transaction_draft.dart'
    show TransactionDraft, TransactionFormType;

/// Adds or edits a normal, transfer or split transaction.
///
/// The screen only collects input; every write goes through
/// [TransactionService] (transfer counterparts, split children, undo,
/// reconciled-change confirmation). For an existing transfer the form
/// always edits the outflow leg (opening the inflow leg follows its link),
/// so "From" and "To" keep their meaning and the direction is preserved;
/// both legs' cleared flags are shown and saved. A new transaction starts
/// with the Settings default account and, for an outflow, the Settings
/// default category (unless the caller or a draft gives one); a payee's own
/// default category replaces the Settings default. An inflow starts
/// without a category ("To Be Budgeted"): neither default is applied to
/// it, and becoming an inflow drops the category the outflow had (see
/// [TransactionFormController.setFormType]).
class AddEditTransactionScreen extends ConsumerStatefulWidget {
  final String? transactionId;
  final String? initialAccountId;

  /// Pre-filled values (e.g. from quick-add's "Edit details").
  final TransactionDraft? draft;

  const AddEditTransactionScreen({
    super.key,
    this.transactionId,
    this.initialAccountId,
    this.draft,
  });

  @override
  ConsumerState<AddEditTransactionScreen> createState() =>
      _AddEditTransactionScreenState();
}

class _AddEditTransactionScreenState
    extends ConsumerState<AddEditTransactionScreen> {
  static const _draftKey = 'draft_transaction_new';

  final _formKey = GlobalKey<FormState>();
  final _form = TransactionFormController();
  final _payeeFocus = FocusNode();
  final _tutorialKeys = TransactionTutorialKeys();
  Timer? _autosaveTimer;
  bool _saving = false;

  /// The transaction touches the partner's personal account (a transfer
  /// into or out of it): shown, not editable here.
  bool _readOnly = false;

  /// The Settings default category, when it was applied to this form. It
  /// counts as "empty" for payee defaults and rule suggestions.
  String? _defaultCategoryId;

  bool get _categoryEmpty =>
      _form.categoryId == null || _form.categoryId == _defaultCategoryId;

  /// The form type last seen by [_onFormTypeChanged].
  late TransactionFormType _lastFormType = _form.formType;

  bool get _isEditing => widget.transactionId != null;

  /// Edit mode: the row is being read (the form is not shown, so Save can
  /// never create a new row from a form that has not loaded yet).
  late bool _loading = _isEditing;

  /// Edit mode: the row does not exist (any more), e.g. deleted on the
  /// partner's phone or gone after restoring a backup.
  bool _notFound = false;
  Object? _loadError;
  StackTrace? _loadStackTrace;

  /// Edit mode: [TransactionFormController.fingerprint] of the loaded row.
  String? _loadedFingerprint;

  /// New transaction: the form was filled from the autosaved draft (shown
  /// with a Discard action).
  bool _draftRestored = false;

  /// Whether leaving now would lose something: an edit of the loaded row,
  /// or anything typed into a new transaction.
  bool get _isDirty => _isEditing
      ? _loadedFingerprint != null && _form.fingerprint() != _loadedFingerprint
      : _form.hasContent;

  @override
  void initState() {
    super.initState();
    _payeeFocus.addListener(_onPayeeFocusChanged);
    if (_isEditing) {
      _load(widget.transactionId!);
    } else {
      _form.accountId = widget.initialAccountId;
      final handOff = widget.draft;
      if (handOff != null) {
        _form.applyDraft(handOff);
      } else {
        final stored = _readAutosavedDraft();
        if (stored != null && stored.hasContent) {
          _form.restoreDraft(stored);
          _draftRestored = true;
        }
      }
      _lastFormType = _form.formType;
      _form.addListener(_scheduleAutosave);
      _form.addListener(_onFormTypeChanged);
      unawaited(_applySettingsDefaults());
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        TransactionTutorialManager.showTutorial(context, ref, _tutorialKeys);
      }
    });
  }

  @override
  void dispose() {
    _autosaveTimer?.cancel();
    _payeeFocus.dispose();
    _form.dispose();
    super.dispose();
  }

  // --- Loading -----------------------------------------------------------

  /// Reads the row; a missing row or a failed read is shown instead of
  /// the form (an empty "Edit transaction" form would save a new row).
  Future<void> _load(String id) async {
    setState(() {
      _loading = true;
      _notFound = false;
      _loadError = null;
      _loadStackTrace = null;
    });
    try {
      final found = await _read(id);
      if (mounted) {
        setState(() => _notFound = !found);
      }
    } catch (e, stackTrace) {
      Logger.error('Loading transaction $id failed', e, stackTrace);
      if (mounted) {
        setState(() {
          _loadError = e;
          _loadStackTrace = stackTrace;
        });
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  /// Fills the form from row [id]; `false` when it does not exist.
  Future<bool> _read(String id) async {
    final repo = ref.read(transactionRepositoryProvider);
    var t = await repo.getTransactionById(id);
    if (t != null && t.transferTransactionId != null && t.amount > 0) {
      // Edit transfers from their outflow leg ("From" -> "To").
      t = await repo.getTransactionById(t.transferTransactionId!) ?? t;
    }
    if (t == null) {
      return false;
    }
    if (t.parentTransactionId != null) {
      // A split line is edited as part of its split.
      t = await repo.getTransactionById(t.parentTransactionId!) ?? t;
    }
    final counterpart = t.transferTransactionId == null
        ? null
        : await repo.getTransactionById(t.transferTransactionId!);
    // A transfer's category sits on its on-budget leg, which is the inflow
    // leg when money comes in from an off-budget account.
    final counterpartCategory = t.categoryId == null
        ? counterpart?.categoryId
        : null;
    final accountRepo = ref.read(accountRepositoryProvider);
    var readOnly = false;
    for (final accountId in {t.accountId, t.transferAccountId}.nonNulls) {
      readOnly |=
          (await accountRepo.getAccountById(accountId))?.isPartners ?? false;
    }
    final children = await repo.getSplitTransactions(t.id);
    final payee = t.payeeId == null
        ? null
        : await ref.read(payeeRepositoryProvider).getPayeeById(t.payeeId!);
    if (!mounted) {
      return true;
    }
    _form.load(
      t,
      children: children,
      payeeName: payee?.name,
      fmt: ref.read(appFormatterProvider),
      counterpart: counterpart,
    );
    if (counterpartCategory != null) {
      _form.categoryId = counterpartCategory;
      _form.changed();
    }
    _loadedFingerprint = _form.fingerprint();
    if (readOnly) {
      setState(() => _readOnly = true);
    }
    return true;
  }

  // --- Settings defaults (new transactions) ------------------------------

  /// Whether a new transaction can be booked into account [id]: it
  /// exists, is open and is not the partner's.
  Future<bool> _isBookable(String id) async {
    final account = await ref
        .read(accountRepositoryProvider)
        .getAccountById(id);
    return account != null && !account.isClosed && !account.isPartners;
  }

  /// Fills an empty account from the Settings default account (if it is
  /// open and not the partner's) and an outflow's empty category from the
  /// Settings default category; with no default and a single bookable
  /// account, that account. An account the form was opened with (the
  /// caller's, a draft's) that takes no new bookings is dropped first, so
  /// the user picks one instead of meeting an error on Save.
  Future<void> _applySettingsDefaults() async {
    final preset = _form.accountId;
    if (preset != null &&
        !await _isBookable(preset) &&
        mounted &&
        _form.accountId == preset) {
      _form.accountId = null;
      _form.changed();
    }
    final presetTarget = _form.transferAccountId;
    if (presetTarget != null &&
        !await _isBookable(presetTarget) &&
        mounted &&
        _form.transferAccountId == presetTarget) {
      _form.transferAccountId = null;
      _form.changed();
    }
    if (!mounted) {
      return;
    }
    final settings = ref.read(settingsProvider);
    final accountId = settings.defaultAccountId;
    if (accountId != null && _form.accountId == null) {
      if (await _isBookable(accountId) && mounted && _form.accountId == null) {
        _form.accountId = accountId;
        _form.changed();
      }
    }
    // Only one account takes bookings: there is nothing to choose.
    if (_form.accountId == null && mounted) {
      final bookable = [
        for (final a
            in await ref.read(accountRepositoryProvider).getAllAccounts())
          if (!a.isClosed && !a.isPartners) a,
      ];
      if (bookable.length == 1 && mounted && _form.accountId == null) {
        _form.accountId = bookable.single.id;
        _form.changed();
      }
    }
    await _applyDefaultCategory();
  }

  /// Fills an empty category of an outflow from the Settings default
  /// category. Never for an inflow: income belongs in To Be Budgeted, and
  /// only an inflow without a category gets there.
  Future<void> _applyDefaultCategory() async {
    final categoryId = ref.read(settingsProvider).defaultCategoryId;
    bool wanted() =>
        _form.categoryId == null &&
        _form.formType == TransactionFormType.expense;
    if (categoryId == null || !wanted()) {
      return;
    }
    final category = await ref
        .read(categoryRepositoryProvider)
        .getCategoryById(categoryId);
    if (category != null && mounted && wanted()) {
      _defaultCategoryId = category.id;
      _form.categoryId = category.id;
      _form.changed();
    }
  }

  /// The form became an outflow again (e.g. Inflow was tapped by mistake):
  /// an empty category gets the Settings default like a fresh form.
  void _onFormTypeChanged() {
    final type = _form.formType;
    if (type == _lastFormType) {
      return;
    }
    _lastFormType = type;
    if (type == TransactionFormType.expense) {
      unawaited(_applyDefaultCategory());
    }
  }

  // --- Draft autosave (new transactions) ---------------------------------

  TransactionDraft? _readAutosavedDraft() {
    try {
      final json = ref.read(sharedPreferencesProvider).getString(_draftKey);
      return json == null
          ? null
          : TransactionDraft.fromJson(jsonDecode(json) as Map<String, dynamic>);
    } catch (e) {
      Logger.warning('Ignoring unreadable transaction draft: $e');
      return null;
    }
  }

  /// Keeps what was typed into a new transaction for the case that the
  /// app is closed while the form is open. A form without content (only
  /// defaults, or everything deleted again) leaves no draft behind.
  void _scheduleAutosave() {
    _autosaveTimer?.cancel();
    _autosaveTimer = Timer(const Duration(seconds: 1), () {
      if (!mounted) {
        return;
      }
      final prefs = ref.read(sharedPreferencesProvider);
      if (_form.hasContent) {
        prefs.setString(_draftKey, jsonEncode(_form.toDraft().toJson()));
      } else {
        prefs.remove(_draftKey);
      }
    });
  }

  Future<void> _clearDraft() async {
    _autosaveTimer?.cancel();
    await ref.read(sharedPreferencesProvider).remove(_draftKey);
  }

  /// "Discard" on the restored draft: an empty form again.
  Future<void> _discardRestoredDraft() async {
    setState(() => _draftRestored = false);
    _form.reset(accountId: widget.initialAccountId);
    _defaultCategoryId = null;
    await _clearDraft();
    await _applySettingsDefaults();
  }

  /// Leaves the form through the unsaved-changes prompt.
  void _close() => Navigator.maybePop(context);

  // --- Suggestions --------------------------------------------------------

  Future<void> _onPayeeSelected(Payee payee) async {
    _form.selectPayee(payee);
    final defaultAccountId = payee.defaultAccountId;
    if (!_isEditing && _form.accountId == null && defaultAccountId != null) {
      // Not when it was closed since (or is the partner's).
      if (await _isBookable(defaultAccountId) &&
          mounted &&
          _form.accountId == null) {
        _form.accountId = defaultAccountId;
        _form.changed();
      }
    }
    if (!mounted) {
      return;
    }
    if (_categoryEmpty && !_form.isSplit) {
      // The payee's remembered category is for spending there: an inflow
      // stays in To Be Budgeted unless the user (or one of their rules)
      // says otherwise.
      if (payee.autoCategoryId != null && !_form.isInflow) {
        _form.categoryId = payee.autoCategoryId;
        _form.changed();
      } else {
        await _suggestFromRules(payee.name);
      }
    }
  }

  void _onPayeeFocusChanged() {
    final name = _form.payeeController.text.trim();
    if (!_payeeFocus.hasFocus &&
        _form.payeeId == null &&
        name.isNotEmpty &&
        _categoryEmpty &&
        !_form.isSplit &&
        !_form.isTransfer) {
      _suggestFromRules(name);
    }
  }

  /// Pre-fills empty fields from the user's rules; never overrides what the
  /// user chose.
  Future<void> _suggestFromRules(String payeeName) async {
    final fmt = ref.read(appFormatterProvider);
    final suggestion = await ref
        .read(transactionServiceProvider)
        .suggestWithRules(
          Transaction(
            id: 'draft',
            accountId: _form.accountId ?? '',
            date: _form.date,
            amount: _form.signedAmount(fmt) ?? 0,
            payeeId: _form.payeeId,
            categoryId: _categoryEmpty ? null : _form.categoryId,
            memo: _form.memoController.text.isEmpty
                ? null
                : _form.memoController.text,
          ),
          payeeName: payeeName,
        );
    if (!mounted) {
      return;
    }
    if (_categoryEmpty && suggestion.categoryId != null) {
      _form.categoryId = suggestion.categoryId;
    }
    if (_form.memoController.text.isEmpty && suggestion.memo != null) {
      _form.memoController.text = suggestion.memo!;
    }
    _form.changed();
  }

  // --- Saving -------------------------------------------------------------

  void _showMessage(String message, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(persist: false, content: Text(message), action: action),
    );
  }

  Future<void> _submit({bool popAfterSave = true}) async {
    if (_saving || _readOnly || _loading || _notFound || _loadError != null) {
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    if (!_formKey.currentState!.validate()) {
      FormUtils.focusFirstError(context);
      return;
    }
    final accounts = <String, Account>{
      for (final a in ref.read(accountsProvider).valueOrNull ?? const [])
        a.id: a,
    };
    final built = _form.buildInput(
      ref.read(appFormatterProvider),
      categoryAllowed: _form.categoryAllowed(accounts),
    );
    final input = built.input;
    if (input == null) {
      _showMessage(switch (built.error!) {
        TransactionFormError.invalidAmount => l10n.invalidAmount,
        TransactionFormError.missingAccount ||
        TransactionFormError.missingTransferAccount => l10n.selectAccount,
        TransactionFormError.sameTransferAccount => l10n.txTransferSameAccount,
        TransactionFormError.splitLineInvalid => l10n.txSplitLineZero,
        TransactionFormError.splitSumMismatch => l10n.txSplitSumMismatch,
      });
      return;
    }

    setState(() => _saving = true);
    try {
      final recurring = _form.isRecurring && !_isEditing;
      TransactionChangeSetAction? change;
      final bool saved;
      if (recurring) {
        saved = await _saveRecurring(input);
      } else {
        change = await _save(input);
        saved = change != null;
      }
      if (!saved || !mounted) {
        return;
      }
      if (!_isEditing) {
        await _clearDraft();
      }
      if (!mounted) {
        return;
      }
      // The snackbar outlives the form (it is shown by the app's
      // messenger), so Undo uses the service read now.
      final undo = ref.read(undoServiceProvider);
      _showMessage(
        recurring ? l10n.txScheduledCreated : l10n.transactionSaved,
        action: change == null
            ? null
            : SnackBarAction(
                label: l10n.undo,
                onPressed: () => undo.undo(change!).catchError((
                  Object e,
                  StackTrace stackTrace,
                ) {
                  Logger.error('Undoing a save failed', e, stackTrace);
                }),
              ),
      );
      if (popAfterSave) {
        // `true` tells a caller awaiting the route that it was saved.
        context.pop(true);
      } else {
        setState(() => _draftRestored = false);
        _form.resetForNext();
        unawaited(_applySettingsDefaults());
      }
    } on ValidationException catch (e) {
      if (mounted) {
        _showMessage(transactionValidationMessage(l10n, e));
      }
    } catch (e, stackTrace) {
      Logger.error('Saving the transaction failed', e, stackTrace);
      if (mounted) {
        _showMessage(l10n.txSaveFailed);
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  /// Saves through the service; asks first if a reconciled row changes.
  /// Returns the recorded change (for Undo), or `null` when the user did
  /// not confirm.
  Future<TransactionChangeSetAction?> _save(TransactionInput input) async {
    final service = ref.read(transactionServiceProvider);
    try {
      return (await service.save(input)).action;
    } on ReconciledTransactionException {
      if (!mounted || !await confirmReconciledChange(context)) {
        return null;
      }
      return (await service.save(input, allowReconciledChange: true)).action;
    }
  }

  Future<bool> _saveRecurring(TransactionInput input) async {
    final l10n = AppLocalizations.of(context)!;
    if (input.isSplit) {
      _showMessage(l10n.txRecurringSplitUnsupported);
      return false;
    }
    if (input.isTransfer) {
      _showMessage(l10n.txRecurringTransferUnsupported);
      return false;
    }
    final payeeId = await ref
        .read(transactionServiceProvider)
        .resolvePayee(payeeId: input.payeeId, name: input.newPayeeName);
    // Through the service: an occurrence due today is booked right away.
    await ref
        .read(scheduledTransactionServiceProvider)
        .saveScheduledTransaction(
          isNew: true,
          ScheduledTransaction(
            id: const Uuid().v4(),
            accountId: input.accountId,
            amount: input.amount,
            payeeId: payeeId,
            categoryId: input.categoryId,
            memo: input.memo,
            frequency: _form.frequency,
            nextDate: input.date,
            anchorDay: input.date.day,
            createdAt: DateTime.now().toUtc(),
          ),
        );
    return true;
  }

  // --- UI -----------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ready = !_loading && !_notFound && _loadError == null;
    final scaffold = Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.editTransaction : l10n.addTransaction),
        leading: IconButton(
          icon: const Icon(Icons.close),
          tooltip: l10n.cancel,
          onPressed: _close,
        ),
        actions: [
          IconButton(
            key: _tutorialKeys.save,
            icon: const Icon(Icons.check),
            tooltip: l10n.save,
            onPressed: _saving || _readOnly || !ready ? null : _submit,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
          ? LoadErrorView(
              error: _loadError!,
              stackTrace: _loadStackTrace,
              onRetry: () => _load(widget.transactionId!),
            )
          : _notFound
          ? ErrorView(
              key: const Key('transaction.notFound'),
              title: l10n.editTransaction,
              message: l10n.transactionNotFound,
            )
          : Form(
              key: _formKey,
              // A centered column on wide windows; the gutters scroll too.
              child: ContentWidthBuilder(
                builder: (context, gutter) => SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    16 + gutter,
                    16,
                    16 + gutter,
                    16,
                  ).plusSafeBottom(context),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_draftRestored)
                        Card(
                          key: const Key('transaction.draftRestored'),
                          color: Theme.of(
                            context,
                          ).colorScheme.secondaryContainer,
                          child: ListTile(
                            leading: const Icon(Icons.restore),
                            title: Text(l10n.draftRestored),
                            trailing: TextButton(
                              key: const Key('transaction.discardDraft'),
                              onPressed: _discardRestoredDraft,
                              child: Text(l10n.discard),
                            ),
                          ),
                        ),
                      if (_readOnly)
                        Card(
                          key: const Key('transaction.partnerNotice'),
                          color: Theme.of(
                            context,
                          ).colorScheme.secondaryContainer,
                          child: ListTile(
                            leading: const Icon(Icons.lock_person_outlined),
                            title: Text(l10n.txPartnerAccount),
                          ),
                        ),
                      AbsorbPointer(
                        absorbing: _readOnly,
                        child: TransactionFormBody(
                          controller: _form,
                          tutorialKeys: _tutorialKeys,
                          payeeFocus: _payeeFocus,
                          onSubmit: _submit,
                          onPayeeSelected: _onPayeeSelected,
                          onSaveAndAddAnother: _isEditing
                              ? null
                              : () => _submit(popAfterSave: false),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyS, control: true): _submit,
        const SingleActivator(LogicalKeyboardKey.escape): _close,
      },
      child: Focus(
        autofocus: true,
        // Rebuilt with the form, so the prompt follows what was typed; the
        // scaffold below is not.
        child: ListenableBuilder(
          listenable: _form,
          child: scaffold,
          builder: (context, child) => UnsavedChangesGuard(
            // The partner's transfer cannot be edited here.
            dirty: _isDirty && !_readOnly,
            onDiscard: _isEditing ? null : _clearDraft,
            child: child!,
          ),
        ),
      ),
    );
  }
}
