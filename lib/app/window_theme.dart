import 'package:flutter/material.dart';
import 'package:ledger_zero/presentation/widgets/common/adaptive.dart';

/// The parts of the theme that follow the window's width. From the medium
/// width class up, snack bars keep a readable width, centered, instead of
/// running from edge to edge of a tablet; on compact windows the theme is
/// unchanged. It sits in the `MaterialApp`'s `builder`, so it covers every
/// route (and the lock screen over them) and follows the window when it is
/// resized, folded or unfolded.
///
/// Dialogs and bottom sheets need nothing here: their widths are capped in
/// `AppTheme` (dialogs) and by Material 3 (sheets, 640 dp).
///
/// A theme width asserts against a snack bar with its own `margin` or a
/// fixed `behavior`; no snack bar in the app sets either (the theme makes
/// them all floating).
class WindowTheme extends StatelessWidget {
  const WindowTheme({required this.child, super.key});

  final Widget child;

  /// What a floating snack bar spans on a medium or expanded window: the
  /// widest a dialog gets.
  static const double snackBarWidth = 560;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Only floating snack bars take a width (the app's theme makes them
    // all floating; a fixed one spans the window by design).
    final wide =
        !WindowWidth.ofWindow(context).isCompact &&
        theme.snackBarTheme.behavior == SnackBarBehavior.floating;
    // Always a `Theme`, so a resize across 600 dp changes only its data
    // and never rebuilds the app below it from scratch.
    return Theme(
      data: wide
          ? theme.copyWith(
              snackBarTheme: theme.snackBarTheme.copyWith(width: snackBarWidth),
            )
          : theme,
      child: child,
    );
  }
}
