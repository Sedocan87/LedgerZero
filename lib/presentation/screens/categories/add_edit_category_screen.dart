import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ledger_zero/domain/entities/account.dart';
import 'package:ledger_zero/domain/entities/card_payments.dart';
import 'package:ledger_zero/domain/entities/category.dart';
import 'package:ledger_zero/domain/entities/transaction_filter.dart';
import 'package:ledger_zero/l10n/app_localizations.dart';
import 'package:ledger_zero/presentation/providers/data_providers.dart';
import 'package:ledger_zero/presentation/providers/repository_providers.dart';
import 'package:ledger_zero/core/constants/category_constants.dart';
import 'package:ledger_zero/core/constants/category_icon_resolver.dart';
import 'package:ledger_zero/presentation/widgets/common/adaptive.dart';
import 'package:ledger_zero/presentation/widgets/common/app_text_field.dart';
import 'package:uuid/uuid.dart';
import 'package:ledger_zero/core/utils/logger.dart';
import 'package:ledger_zero/presentation/widgets/common/error_view.dart';
import 'package:ledger_zero/presentation/widgets/common/load_error_view.dart';
import 'package:ledger_zero/presentation/widgets/common/unsaved_changes_guard.dart';
import 'package:ledger_zero/domain/entities/category_group.dart';

class AddEditCategoryScreen extends ConsumerStatefulWidget {
  final String? categoryId;

  const AddEditCategoryScreen({super.key, this.categoryId});

  @override
  ConsumerState<AddEditCategoryScreen> createState() =>
      _AddEditCategoryScreenState();
}

class _AddEditCategoryScreenState extends ConsumerState<AddEditCategoryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  String? _selectedGroupId;
  bool _isHidden = false;
  int? _selectedColor;
  String? _selectedIcon;
  bool _isLoading = false;
  Category? _existingCategory;
  int _transactionCount = 0;

  /// The card whose payment category is being edited (see `CardPayments`):
  /// its name follows the card, its group is Credit Card Payments and its
  /// visibility follows the card, so only colour and icon can change.
  Account? _paymentCard;

  /// Why the category being edited could not be loaded (the editor then
  /// shows the error instead of an empty form that would create a new one).
  Object? _loadError;
  StackTrace? _loadStackTrace;
  bool _notFound = false;

  /// [_fingerprint] of the form as it was opened or loaded.
  late String _initial = _fingerprint();

  /// What the user can change, as one string.
  String _fingerprint() => [
    _nameController.text,
    _selectedGroupId,
    _isHidden,
    _selectedColor,
    _selectedIcon,
  ].join('\u0000');

  bool get _isDirty => _fingerprint() != _initial;

  @override
  void initState() {
    super.initState();
    // The unsaved-changes prompt follows the name as it is typed.
    _nameController.addListener(_onNameChanged);
    if (widget.categoryId != null) {
      _loadCategory();
    }
  }

  void _onNameChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _loadCategory() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
      _loadStackTrace = null;
      _notFound = false;
    });
    try {
      final category = await ref
          .read(categoryRepositoryProvider)
          .getCategoryById(widget.categoryId!);
      if (category == null) {
        _notFound = true;
      } else {
        _existingCategory = category;
        _paymentCard = CardPayments.byCategoryId(
          await ref.read(accountRepositoryProvider).getAllAccounts(),
        )[category.id];
        _nameController.text = category.name;
        _selectedGroupId = category.categoryGroupId;
        _isHidden = category.isHidden;
        _selectedColor = category.color;
        // The icon it is shown with, so the picker marks it (a seeded or
        // imported category has no stored icon of its own).
        _selectedIcon = CategoryIconResolver.keyFor(
          icon: category.icon,
          id: category.id,
          name: category.name,
        );
        _initial = _fingerprint();

        // Load stats
        final transactions = await ref
            .read(transactionRepositoryProvider)
            .getTransactions(
              filter: TransactionFilter(categoryIds: [category.id]),
            );
        _transactionCount = transactions.length;
      }
    } catch (e, st) {
      Logger.error('Loading the category failed', e, st);
      _loadError = e;
      _loadStackTrace = st;
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  /// Editing: only once the category is loaded (saving before that would
  /// create a new category).
  bool get _canSave =>
      !_isLoading && (widget.categoryId == null || _existingCategory != null);

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Validate group selection
    if (_selectedGroupId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.categoryGroupRequired),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final repository = ref.read(categoryRepositoryProvider);
      final now = DateTime.now();

      if (widget.categoryId != null && _existingCategory != null) {
        final payment = _paymentCard != null;
        final updatedCategory = _existingCategory!.copyWith(
          // A payment category keeps the card's name, its group and the
          // visibility the card gives it.
          name: payment ? null : _nameController.text.trim(),
          categoryGroupId: payment ? null : _selectedGroupId,
          isHidden: payment ? null : _isHidden,
          color: _selectedColor,
          icon: _selectedIcon,
        );
        await repository.updateCategory(updatedCategory);
      } else {
        final newCategory = Category(
          id: const Uuid().v4(),
          name: _nameController.text.trim(),
          categoryGroupId: _selectedGroupId,
          isHidden: _isHidden,
          color: _selectedColor,
          icon: _selectedIcon,
          createdAt: now,
        );
        await repository.createCategory(newCategory);
      }

      if (mounted) {
        context.pop();
      }
    } catch (e, st) {
      Logger.error('Action failed', e, st);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.errorOccurred)),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final groupsAsync = ref.watch(categoryGroupsProvider);
    final isEditing = widget.categoryId != null;
    final l10n = AppLocalizations.of(context)!;

    return UnsavedChangesGuard(
      dirty: _isDirty && !_notFound && _loadError == null,
      child: _buildScaffold(context, groupsAsync, isEditing, l10n),
    );
  }

  Widget _buildScaffold(
    BuildContext context,
    AsyncValue<List<CategoryGroup>> groupsAsync,
    bool isEditing,
    AppLocalizations l10n,
  ) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? l10n.editCategory : l10n.addCategory),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            tooltip: l10n.save,
            onPressed: _canSave ? _save : null,
          ),
        ],
      ),
      body: _isLoading && _existingCategory == null && isEditing
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
          ? LoadErrorView(
              error: _loadError!,
              stackTrace: _loadStackTrace,
              onRetry: _loadCategory,
            )
          : _notFound
          ? ErrorView(
              key: const Key('category.notFound'),
              title: l10n.editCategory,
              message: l10n.categoryNotFound,
            )
          // A form column of at most kContentMaxWidth, centered; the
          // gutters scroll too.
          : ContentWidthBuilder(
              builder: (context, gutter) => SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: 16.0 + gutter,
                  vertical: 16.0,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (isEditing) ...[
                        Text(
                          l10n.categoryUsage(_transactionCount),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 16),
                      ],
                      if (_paymentCard case final card?) ...[
                        Text(
                          l10n.categoryPaymentLocked(card.name),
                          key: const Key('category.paymentLocked'),
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 16),
                      ],
                      AppTextField(
                        controller: _nameController,
                        readOnly: _paymentCard != null,
                        label: l10n.categoryName,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return l10n.nameRequired;
                          }
                          return null;
                        },
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 16),
                      groupsAsync.when(
                        data: (groups) {
                          return DropdownButtonFormField<String>(
                            key: ValueKey(_selectedGroupId),
                            initialValue: _selectedGroupId,
                            isExpanded: true,
                            decoration: InputDecoration(
                              labelText: l10n.categoryGroup,
                              border: const OutlineInputBorder(),
                            ),
                            items: groups
                                .where(
                                  (group) =>
                                      // Only payment categories live in the
                                      // Credit Card Payments group.
                                      group.id == _selectedGroupId ||
                                      (group.id == CardPayments.groupId) ==
                                          (_paymentCard != null),
                                )
                                .map((group) {
                                  return DropdownMenuItem(
                                    value: group.id,
                                    child: Text(
                                      group.name,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  );
                                })
                                .toList(),
                            onChanged: _paymentCard != null
                                ? null
                                : (value) {
                                    setState(() {
                                      _selectedGroupId = value;
                                    });
                                  },
                            validator: (value) =>
                                value == null ? l10n.fieldRequired : null,
                          );
                        },
                        loading: () => const LinearProgressIndicator(),
                        error: (e, s) => LoadErrorView(
                          error: e,
                          stackTrace: s,
                          compact: true,
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (_paymentCard == null)
                        SwitchListTile(
                          title: Text(l10n.hideCategory),
                          value: _isHidden,
                          onChanged: (val) => setState(() => _isHidden = val),
                        ),
                      const SizedBox(height: 16),
                      Text(
                        l10n.color,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: [
                          for (var i = 0; i < categoryColors.length; i++)
                            Semantics(
                              button: true,
                              selected: _selectedColor == categoryColors[i],
                              label: l10n.colorOption(i + 1),
                              child: InkResponse(
                                onTap: () => setState(
                                  () => _selectedColor = categoryColors[i],
                                ),
                                radius: 24,
                                child: SizedBox(
                                  width: 48,
                                  height: 48,
                                  child: Center(
                                    child: Container(
                                      width: 32,
                                      height: 32,
                                      decoration: BoxDecoration(
                                        color: Color(categoryColors[i]),
                                        shape: BoxShape.circle,
                                        border:
                                            _selectedColor == categoryColors[i]
                                            ? Border.all(
                                                color: Theme.of(
                                                  context,
                                                ).colorScheme.onSurface,
                                                width: 2.5,
                                              )
                                            : null,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l10n.icon,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: categoryIcons.entries.map((entry) {
                          final isSelected = _selectedIcon == entry.key;
                          final primary = Theme.of(context).colorScheme.primary;
                          return IconButton(
                            icon: Icon(entry.value),
                            tooltip: '${l10n.icon}: ${entry.key}',
                            color: isSelected ? primary : null,
                            onPressed: () =>
                                setState(() => _selectedIcon = entry.key),
                            style: isSelected
                                ? IconButton.styleFrom(
                                    backgroundColor: primary.withValues(
                                      alpha: 0.14,
                                    ),
                                  )
                                : null,
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
