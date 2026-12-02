import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ledger_zero/l10n/app_localizations.dart';

/// The drag handle of a row in a reorderable list, usable with touch, mouse
/// and keyboard:
///
/// - dragging it moves the row at once (no long-press), and a mouse shows
///   the grab cursor over it;
/// - it takes keyboard focus (Tab) with a visible highlight, and Alt or
///   Ctrl with arrow up / arrow down moves the row one place. The focus
///   follows the row, so it can be moved several places in a row;
/// - it has a name ("Reorder") for screen readers and as a tooltip under
///   the mouse.
///
/// Use it inside a `ReorderableListView` or `SliverReorderableList` item
/// (set `buildDefaultDragHandles: false` if the row should not also start a
/// drag from a long-press anywhere on it). [onMove] gets the row's index
/// and the index it ends up at, like the list's `onReorderItem`, so the
/// same function serves both.
class ReorderHandle extends StatefulWidget {
  const ReorderHandle({
    required this.index,
    required this.count,
    required this.onMove,
    this.icon = Icons.drag_handle,
    super.key,
  });

  /// The row's place in the list, and how many rows the list has.
  final int index;
  final int count;

  final void Function(int oldIndex, int newIndex) onMove;
  final IconData icon;

  @override
  State<ReorderHandle> createState() => _ReorderHandleState();
}

/// The list and the place whose handle takes the focus when it is built
/// next: the row that was just moved with the keyboard. A reorderable list
/// keys its rows by their place, so the moved row's handle is a new State.
({Object list, int index})? _focusAfterMove;

class _ReorderHandleState extends State<ReorderHandle> {
  final FocusNode _focusNode = FocusNode(debugLabel: 'ReorderHandle');
  bool _focused = false;
  bool _hovered = false;

  static const Map<ShortcutActivator, Intent> _shortcuts = {
    SingleActivator(LogicalKeyboardKey.arrowUp, alt: true): _MoveRowIntent(-1),
    SingleActivator(LogicalKeyboardKey.arrowDown, alt: true): _MoveRowIntent(1),
    SingleActivator(LogicalKeyboardKey.arrowUp, control: true): _MoveRowIntent(
      -1,
    ),
    SingleActivator(LogicalKeyboardKey.arrowDown, control: true):
        _MoveRowIntent(1),
  };

  /// What tells this handle's list from another one on screen.
  Object get _list => SliverReorderableList.maybeOf(context) ?? widget.onMove;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _takeFocusAfterMove();
  }

  @override
  void didUpdateWidget(ReorderHandle oldWidget) {
    super.didUpdateWidget(oldWidget);
    _takeFocusAfterMove();
  }

  void _takeFocusAfterMove() {
    final pending = _focusAfterMove;
    if (pending == null ||
        pending.index != widget.index ||
        pending.list != _list) {
      return;
    }
    _focusAfterMove = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _focusNode.requestFocus();
      }
    });
  }

  void _move(int delta) {
    final target = widget.index + delta;
    if (target < 0 || target >= widget.count) {
      return;
    }
    _focusAfterMove = (list: _list, index: target);
    widget.onMove(widget.index, target);
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final highlight = _focused
        ? scheme.onSurface.withValues(alpha: 0.12)
        : _hovered
        ? scheme.onSurface.withValues(alpha: 0.08)
        : null;
    // Without the app's localizations (a bare test app) it has no name.
    final name = AppLocalizations.of(context)?.reorderHandle;
    final handle = ReorderableDragStartListener(
      index: widget.index,
      child: FocusableActionDetector(
        focusNode: _focusNode,
        mouseCursor: SystemMouseCursors.grab,
        shortcuts: _shortcuts,
        actions: {
          _MoveRowIntent: CallbackAction<_MoveRowIntent>(
            onInvoke: (intent) {
              _move(intent.delta);
              return null;
            },
          ),
        },
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        onShowHoverHighlight: (value) => setState(() => _hovered = value),
        child: SizedBox.square(
          dimension: kMinInteractiveDimension,
          child: Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: highlight,
                shape: BoxShape.circle,
                border: _focused
                    ? Border.all(color: scheme.primary, width: 2)
                    : null,
              ),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Icon(widget.icon),
              ),
            ),
          ),
        ),
      ),
    );
    if (name == null) {
      return handle;
    }
    return Tooltip(
      message: name,
      // Under the mouse and for screen readers; a finger on the handle
      // drags the row.
      triggerMode: TooltipTriggerMode.manual,
      child: handle,
    );
  }
}

class _MoveRowIntent extends Intent {
  const _MoveRowIntent(this.delta);

  final int delta;
}
