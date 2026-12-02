import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ledger_zero/domain/entities/payee.dart';
import 'package:ledger_zero/l10n/app_localizations.dart';
import 'package:ledger_zero/presentation/providers/payee_provider.dart';
import 'package:ledger_zero/presentation/widgets/common/app_text_field.dart';

/// Payee input with suggestions.
///
/// The [controller] belongs to the form, so the field shows the payee even
/// when the payee list loads after the transaction, and the form always
/// knows the typed text. Typing anything that is not the selected payee's
/// name reports [onTextChanged] (the form then forgets the selected payee,
/// so a payee can be cleared or replaced by a new name).
///
/// The keyboard's "Next" keeps the typed text: it selects an existing payee
/// only when the text is that payee's name (ignoring case), never the first
/// suggestion, so a new payee whose name is part of an existing one ("Corner"
/// next to "Corner Shop") can be entered.
///
/// With a hardware keyboard, the arrow keys move a highlight through the
/// suggestions (as wide as the field); Enter then takes the highlighted
/// one. Without arrow keys, Enter is the keyboard's "Next" as above.
class PayeeField extends ConsumerStatefulWidget {
  const PayeeField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onSelected,
    required this.onTextChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<Payee> onSelected;
  final ValueChanged<String> onTextChanged;
  final VoidCallback? onSubmitted;

  /// The payee in [payees] named [text] (trimmed, ignoring case), if any.
  static Payee? exactMatch(List<Payee> payees, String text) {
    final query = text.trim().toLowerCase();
    if (query.isEmpty) {
      return null;
    }
    return payees.where((p) => p.name.toLowerCase() == query).firstOrNull;
  }

  @override
  ConsumerState<PayeeField> createState() => _PayeeFieldState();
}

class _PayeeFieldState extends ConsumerState<PayeeField> {
  /// The arrow keys moved the highlight since the text last changed: the
  /// highlight is shown, and Enter takes it.
  final _navigated = ValueNotifier<bool>(false);

  /// A suggestion was taken while the field was being submitted.
  bool _selected = false;

  /// Whether the last text had suggestions.
  bool _hasOptions = false;

  static final _navigationKeys = {
    LogicalKeyboardKey.arrowUp,
    LogicalKeyboardKey.arrowDown,
    LogicalKeyboardKey.pageUp,
    LogicalKeyboardKey.pageDown,
  };

  @override
  void dispose() {
    _navigated.dispose();
    super.dispose();
  }

  void _onSelected(Payee payee) {
    _selected = true;
    _navigated.value = false;
    widget.onSelected(payee);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final payees = ref.watch(suggestedPayeesProvider).valueOrNull ?? const [];
    return RawAutocomplete<Payee>(
      textEditingController: widget.controller,
      focusNode: widget.focusNode,
      displayStringForOption: (option) => option.name,
      optionsBuilder: (value) {
        final query = value.text.trim().toLowerCase();
        final options = query.isEmpty
            ? const <Payee>[]
            : payees
                  .where((p) => p.name.toLowerCase().contains(query))
                  .toList();
        _hasOptions = options.isNotEmpty;
        return options;
      },
      onSelected: _onSelected,
      fieldViewBuilder: (context, textController, node, onFieldSubmitted) {
        // Sees the arrow keys before the suggestions' own shortcuts move
        // the highlight, and lets them through. Except the first arrow
        // down: the suggestions keep a highlight from the start (the first
        // one, or wherever it was left before the text changed) that is
        // not shown yet, and moving on from it would skip a suggestion.
        // That press only shows the highlight, on the first suggestion.
        return Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onKeyEvent: (node, event) {
            if (event is KeyUpEvent ||
                !_navigationKeys.contains(event.logicalKey)) {
              return KeyEventResult.ignored;
            }
            final first =
                !_navigated.value &&
                _hasOptions &&
                event.logicalKey == LogicalKeyboardKey.arrowDown;
            _navigated.value = true;
            if (!first) {
              return KeyEventResult.ignored;
            }
            Actions.maybeInvoke(
              node.context!,
              const AutocompleteFirstOptionIntent(),
            );
            return KeyEventResult.handled;
          },
          child: AppTextField(
            key: const Key('payee_field'),
            controller: textController,
            focusNode: node,
            label: l10n.payee,
            textInputAction: TextInputAction.next,
            onChanged: (text) {
              _navigated.value = false;
              widget.onTextChanged(text);
            },
            onFieldSubmitted: (text) {
              _selected = false;
              if (_navigated.value) {
                // Takes the highlighted suggestion, if they are shown.
                onFieldSubmitted();
              }
              if (!_selected) {
                final match = PayeeField.exactMatch(payees, text);
                if (match != null && match.name != text) {
                  textController.text = match.name;
                }
                if (match != null) {
                  widget.onSelected(match);
                }
              }
              _navigated.value = false;
              widget.onSubmitted?.call();
            },
          ),
        );
      },
      optionsViewBuilder: (context, onOptionSelected, options) {
        final highlighted = AutocompleteHighlightedOption.of(context);
        return Align(
          alignment: AlignmentDirectional.topStart,
          child: Material(
            elevation: 4,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 240),
              child: ValueListenableBuilder<bool>(
                valueListenable: _navigated,
                builder: (context, navigated, _) => ListView(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  children: [
                    for (final (index, option) in options.indexed)
                      Builder(
                        builder: (context) {
                          final isHighlighted =
                              navigated && index == highlighted;
                          if (isHighlighted) {
                            SchedulerBinding.instance.addPostFrameCallback((_) {
                              if (context.mounted) {
                                Scrollable.ensureVisible(context);
                              }
                            });
                          }
                          return ListTile(
                            title: Text(option.name),
                            selected: isHighlighted,
                            selectedTileColor: Theme.of(context).focusColor,
                            onTap: () => onOptionSelected(option),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
