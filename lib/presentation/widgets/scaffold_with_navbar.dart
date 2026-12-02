import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:ledger_zero/core/constants/app_icons.dart';
import 'package:ledger_zero/l10n/app_localizations.dart';
import 'package:ledger_zero/presentation/widgets/common/adaptive.dart';
import 'package:ledger_zero/presentation/widgets/common/offline_indicator.dart';

/// The tab shell: Home, Budget, Accounts, Transactions, Reports. A bar at
/// the bottom on compact windows (phones in portrait), a navigation rail at
/// the start side from the medium width class up (landscape, foldables,
/// tablets).
///
/// Switching between the two never rebuilds the page: the tabs keep their
/// place in the tree (the same parents, under a key), so folding,
/// unfolding, rotating or resizing keeps each tab's scroll position, typed
/// text and open sections.
class ScaffoldWithNavBar extends StatefulWidget {
  const ScaffoldWithNavBar({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  State<ScaffoldWithNavBar> createState() => _ScaffoldWithNavBarState();
}

class _ScaffoldWithNavBarState extends State<ScaffoldWithNavBar> {
  final FocusNode _contentFocusNode = FocusNode();
  bool _showSkipLink = false;

  @override
  void dispose() {
    _contentFocusNode.dispose();
    super.dispose();
  }

  /// Tapping the current tab again returns it to its first page.
  void _select(int index) {
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final rail = !WindowWidth.ofWindow(context).isCompact;
    final tabs = [
      (AppIcons.home, l10n.home),
      (AppIcons.budget, l10n.budget),
      (AppIcons.accounts, l10n.accounts),
      (AppIcons.transactions, l10n.transactions),
      (AppIcons.reports, l10n.reports),
    ];
    return _TabShortcuts(
      count: tabs.length,
      onSelect: _select,
      // The skip link first, then the rail (as one group), then the page;
      // without the order the rail's tabs and the page's app bar would be
      // visited in turns, row by row.
      child: FocusTraversalGroup(
        policy: OrderedTraversalPolicy(),
        child: Scaffold(
          body: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (rail)
                FocusTraversalOrder(
                  order: const NumericFocusOrder(1),
                  child: _Rail(
                    selectedIndex: widget.navigationShell.currentIndex,
                    onSelect: _select,
                    tabs: tabs,
                  ),
                ),
              Expanded(
                key: const ValueKey('shell.page'),
                // The Scaffold's context: without a bottom bar it leaves
                // the navigation bar's inset in, and the tabs' lists end
                // above the bar while still scrolling behind it, as on
                // full-screen pages.
                child: Builder(
                  builder: (context) {
                    final rtl = Directionality.of(context) == TextDirection.rtl;
                    // The rail keeps its own side clear of a cutout or a
                    // side navigation bar; the page takes the other side.
                    return MediaQuery.removePadding(
                      context: context,
                      removeLeft: rail && !rtl,
                      removeRight: rail && rtl,
                      child: SafeArea(
                        top: false,
                        bottom: false,
                        child: _page(context, l10n),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          // The bar takes the bottom inset; with the rail the page does.
          bottomNavigationBar: rail ? null : _bar(context, tabs),
        ),
      ),
    );
  }

  Widget _page(BuildContext context, AppLocalizations l10n) {
    return Column(
      children: [
        // Skip to Content Link
        // Visible only when focused
        FocusTraversalOrder(
          order: const NumericFocusOrder(0),
          child: Semantics(
            container: true,
            child: Focus(
              onFocusChange: (hasFocus) {
                setState(() {
                  _showSkipLink = hasFocus;
                });
              },
              child: _showSkipLink
                  ? SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          _contentFocusNode.requestFocus();
                        },
                        child: Text(l10n.skipToContent),
                      ),
                    )
                  : const SizedBox(
                      width: 1,
                      height: 1,
                    ), // Minimal size when hidden
            ),
          ),
        ),
        const OfflineIndicator(),
        Expanded(
          child: FocusTraversalOrder(
            order: const NumericFocusOrder(2),
            child: Focus(
              focusNode: _contentFocusNode,
              child: widget.navigationShell,
            ),
          ),
        ),
      ],
    );
  }

  Widget _bar(BuildContext context, List<(IconData, String)> tabs) {
    return FocusTraversalOrder(
      order: const NumericFocusOrder(3),
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Theme.of(
                context,
              ).colorScheme.outlineVariant.withValues(alpha: 0.4),
              width: 1,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: widget.navigationShell.currentIndex,
          onDestinationSelected: _select,
          destinations: [
            for (final (icon, label) in tabs)
              NavigationDestination(icon: Icon(icon), label: label),
          ],
        ),
      ),
    );
  }
}

/// The tabs at the start side, with a hairline toward the page like the
/// bottom bar's top border. Its background runs under the status bar and
/// any cutout or navigation bar on its side, while the destinations stay
/// clear of them (`NavigationRail` has its own `SafeArea` for the top, the
/// bottom and its side). Colours and labels come from the theme
/// (`navigationRailTheme`, next to the bottom bar's).
class _Rail extends StatelessWidget {
  const _Rail({
    required this.selectedIndex,
    required this.onSelect,
    required this.tabs,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final List<(IconData, String)> tabs;

  /// Labels grow with the text size only as far as the bottom bar's do
  /// (`NavigationBar` stops at 1.3), so with large text a long label like
  /// "Transaktionen" doesn't take a third of a landscape phone.
  static const double maxLabelScale = 1.3;

  /// The 8 dp `NavigationRail` leaves above its first destination.
  static const double _topGap = 8;

  /// Lowers the destinations onto the line of the tab's title: the first
  /// icon would be centered 24 dp below the top inset, the title of the
  /// app bar beside it (56 dp) at 28 to 29 dp. It also keeps the first tab
  /// out of the screen's corner where nothing is above the rail (a
  /// freeform window, a display whose status bar is at the side).
  static const double _titleLineGap = 5;

  /// The height of one destination: the 32 dp indicator around the icon,
  /// 4 dp to the label, the label's line, 12 dp below (Material 3,
  /// `NavigationRailLabelType.all`).
  static double destinationHeight(BuildContext context) {
    final theme = Theme.of(context);
    final style =
        theme.navigationRailTheme.unselectedLabelTextStyle ??
        theme.textTheme.labelMedium!;
    final fontSize = style.fontSize ?? 12;
    // Text lays its lines out in whole pixels.
    final line =
        (MediaQuery.textScalerOf(context).scale(fontSize) *
                (style.height ?? 1.25))
            .ceilToDouble();
    return 32 + 4 + line + 12;
  }

  @override
  Widget build(BuildContext context) {
    return FocusTraversalGroup(
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: BorderDirectional(
            end: BorderSide(
              color: Theme.of(
                context,
              ).colorScheme.outlineVariant.withValues(alpha: 0.4),
            ),
          ),
        ),
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: maxLabelScale,
          // The rail's scroll view must not take the route's primary scroll
          // controller (a tap on the status bar scrolls that one to the
          // top on iOS).
          child: PrimaryScrollController.none(
            // Added to the top inset the rail keeps clear anyway (its own
            // `SafeArea`), so its background still runs to the top.
            child: _TopInset(
              extra: _titleLineGap,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // The destinations scroll only on a window too short for
                  // them (a phone in landscape with large text, a small
                  // split-screen window); otherwise the rail holds no scroll
                  // view, and the page's lists are the only ones in the tab.
                  final insets = MediaQuery.paddingOf(context).vertical;
                  final fits =
                      constraints.maxHeight - insets >=
                      _topGap + tabs.length * destinationHeight(context);
                  return NavigationRail(
                    key: const Key('shell.rail'),
                    scrollable: !fits,
                    selectedIndex: selectedIndex,
                    onDestinationSelected: onSelect,
                    destinations: [
                      for (final (icon, label) in tabs)
                        NavigationRailDestination(
                          icon: Icon(icon),
                          label: Text(label, textAlign: TextAlign.center),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Raises the top inset its [child] sees by [extra].
class _TopInset extends StatelessWidget {
  const _TopInset({required this.extra, required this.child});

  final double extra;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return MediaQuery(
      data: media.copyWith(
        padding: media.padding.copyWith(top: media.padding.top + extra),
      ),
      child: child,
    );
  }
}

/// Ctrl+1 to Ctrl+5 (Cmd on Apple keyboards) switch tabs while the shell
/// is in front; under a full-screen page or a dialog the focus is
/// elsewhere and they do nothing.
///
/// A focus scope, so that they still work after a tab's screen hid the
/// keyboard with `unfocus()`: the focus then moves up to this scope instead
/// of past the shell.
class _TabShortcuts extends StatelessWidget {
  const _TabShortcuts({
    required this.count,
    required this.onSelect,
    required this.child,
  });

  final int count;
  final ValueChanged<int> onSelect;
  final Widget child;

  static const List<LogicalKeyboardKey> _digits = [
    LogicalKeyboardKey.digit1,
    LogicalKeyboardKey.digit2,
    LogicalKeyboardKey.digit3,
    LogicalKeyboardKey.digit4,
    LogicalKeyboardKey.digit5,
  ];

  @override
  Widget build(BuildContext context) {
    final apple = switch (defaultTargetPlatform) {
      TargetPlatform.iOS || TargetPlatform.macOS => true,
      _ => false,
    };
    final keys = [
      for (var i = 0; i < count; i++)
        SingleActivator(_digits[i], control: !apple, meta: apple),
    ];
    return FocusScope(
      skipTraversal: true,
      onKeyEvent: (node, event) {
        for (var i = 0; i < count; i++) {
          if (keys[i].accepts(event, HardwareKeyboard.instance)) {
            onSelect(i);
            return KeyEventResult.handled;
          }
        }
        return KeyEventResult.ignored;
      },
      child: child,
    );
  }
}
