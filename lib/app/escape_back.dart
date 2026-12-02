import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Esc on a hardware keyboard does what Back does: closes the page, leaves
/// a tab's search or selection mode, or asks before discarding changes
/// (every `PopScope` and `UnsavedChangesGuard` gets its say, as with the
/// Back button). At a tab's first page it does nothing, where Back would
/// leave the app.
///
/// Flutter's own use of Esc comes first: it closes dialogs, sheets, menus
/// and a text field's selection toolbar (`DismissIntent` from the app's
/// default shortcuts). Those shortcuts sit above the `MaterialApp`'s
/// `builder`, where this widget is, so it steps aside whenever the focused
/// widget has an enabled dismiss action and lets them run. Android turns an
/// Esc nobody used into Back; handled here, it never leaves the app.
///
/// It sits inside `LockOverlay`: while the app lock is up the app below is
/// excluded from focus, so no key reaches this widget and the router
/// cannot move under the lock screen.
///
/// A focus scope, not a plain `Focus`: a screen that hides the keyboard
/// with `unfocus()` moves the focus up to the nearest scope, which would
/// otherwise be above this widget, where no key reaches it.
class EscapeGoesBack extends StatelessWidget {
  const EscapeGoesBack({required this.router, required this.child, super.key});

  final GoRouter router;
  final Widget child;

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    final keyboard = HardwareKeyboard.instance;
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape ||
        keyboard.isShiftPressed ||
        keyboard.isControlPressed ||
        keyboard.isAltPressed ||
        keyboard.isMetaPressed) {
      return KeyEventResult.ignored;
    }
    if (_dismissesSomething()) {
      return KeyEventResult.ignored;
    }
    // The router's own Back: a dialog or sheet that cannot be dismissed by
    // a tap outside, the page in front, or the tab's PopScope.
    unawaited(router.routerDelegate.popRoute());
    return KeyEventResult.handled;
  }

  /// Whether Flutter's Esc shortcut (`DismissIntent`) would do something
  /// for the focused widget: the same lookup `Shortcuts` makes, the
  /// nearest dismiss action, if it is enabled.
  static bool _dismissesSomething() {
    final context = primaryFocus?.context;
    if (context == null) {
      return false;
    }
    const intent = DismissIntent();
    final action = Actions.maybeFind<Intent>(context, intent: intent);
    return switch (action) {
      null => false,
      final ContextAction<Intent> action => action.isEnabled(intent, context),
      final action => action.isEnabled(intent),
    };
  }

  @override
  Widget build(BuildContext context) =>
      FocusScope(skipTraversal: true, onKeyEvent: _onKeyEvent, child: child);
}
