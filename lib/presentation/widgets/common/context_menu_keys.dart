import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Opens a row's or card's actions from the keyboard: the menu key, or
/// Shift+F10, while [child] (or a control in it) has focus. The same
/// actions open on long-press and on right click, so they are reachable
/// with touch, mouse and keyboard alike.
///
/// For the mouse, give the row `onSecondaryTap` with the same callback
/// (`InkWell` has it; around a `ListTile` use
/// `GestureDetector(onSecondaryTap: …, excludeFromSemantics: true)`).
class ContextMenuKeys extends StatelessWidget {
  const ContextMenuKeys({required this.onMenu, required this.child, super.key});

  /// `null` binds nothing (a row whose long-press is off right now).
  final VoidCallback? onMenu;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final onMenu = this.onMenu;
    return CallbackShortcuts(
      bindings: onMenu == null
          ? const {}
          : {
              const SingleActivator(LogicalKeyboardKey.contextMenu): onMenu,
              const SingleActivator(LogicalKeyboardKey.f10, shift: true):
                  onMenu,
            },
      child: child,
    );
  }
}
