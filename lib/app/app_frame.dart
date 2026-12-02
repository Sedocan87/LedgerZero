import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:ledger_zero/app/escape_back.dart';
import 'package:ledger_zero/app/window_theme.dart';
import 'package:ledger_zero/presentation/widgets/security/lock_overlay.dart';
import 'package:ledger_zero/presentation/widgets/security/privacy_shield.dart';

/// What every page of the app sits in: the `MaterialApp`'s `builder`, from
/// the outside in the theme that follows the window's width, the privacy
/// cover for the app switcher, the app lock, and Esc as Back.
///
/// Esc goes back inside the lock overlay: while the app lock is up the app
/// is out of focus, so Esc cannot move the router under the lock screen.
class AppFrame extends StatelessWidget {
  const AppFrame({required this.router, required this.child, super.key});

  final GoRouter router;

  /// The router's pages.
  final Widget child;

  @override
  Widget build(BuildContext context) => WindowTheme(
    child: PrivacyShield(
      child: LockOverlay(
        child: EscapeGoesBack(router: router, child: child),
      ),
    ),
  );
}
