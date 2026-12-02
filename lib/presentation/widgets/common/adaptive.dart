import 'dart:math' as math;

import 'package:flutter/material.dart';

/// How wide the app's window is, in the width classes Android and
/// Material 3 use: a phone in portrait is [compact]; a phone in landscape,
/// a small tablet in portrait and an unfolded square foldable are [medium];
/// tablets in landscape, large foldables and desktop windows are
/// [expanded].
///
/// Layout follows the window, never the device or its orientation: the same
/// tablet is compact in a narrow split-screen window, and a foldable changes
/// class when it opens (Google Play's adaptive quality guidelines).
enum WindowWidth {
  compact,
  medium,
  expanded;

  /// The class of a window (or pane) [width] logical pixels wide.
  factory WindowWidth.of(double width) => switch (width) {
    < mediumBreakpoint => WindowWidth.compact,
    < expandedBreakpoint => WindowWidth.medium,
    _ => WindowWidth.expanded,
  };

  /// The class of the whole app window. Rebuilds when the window is
  /// resized, rotated, folded or unfolded.
  factory WindowWidth.ofWindow(BuildContext context) =>
      WindowWidth.of(MediaQuery.sizeOf(context).width);

  /// From here on the tabs are a navigation rail at the side instead of a
  /// bar at the bottom.
  static const double mediumBreakpoint = 600;

  /// From here on there is room for two panes side by side.
  static const double expandedBreakpoint = 840;

  bool get isCompact => this == WindowWidth.compact;
}

/// The widest a single column of content (a list, a form, a page of text)
/// gets. On wider windows it stays this wide and is centered, instead of
/// stretching rows from edge to edge.
const double kContentMaxWidth = 800;

/// The space to leave on each side so that content of at most [maxWidth]
/// is centered in [available] width; zero when it fits.
double contentGutter(double available, {double maxWidth = kContentMaxWidth}) =>
    available.isFinite ? math.max(0, (available - maxWidth) / 2) : 0;

/// Centers a scroll view's content at [maxWidth] while the scroll view
/// itself keeps the full width, so the gutters still scroll (finger, mouse
/// wheel, trackpad) and the scrollbar stays at the window's edge.
///
/// ```dart
/// ContentWidthBuilder(
///   builder: (context, gutter) => ListView(
///     padding: EdgeInsets.fromLTRB(gutter, 8, gutter, 24),
///     children: …,
///   ),
/// )
/// ```
///
/// The gutter is measured from the space this widget gets (the page beside
/// the navigation rail, a pane, a sheet), not from the screen.
class ContentWidthBuilder extends StatelessWidget {
  const ContentWidthBuilder({
    required this.builder,
    this.maxWidth = kContentMaxWidth,
    super.key,
  });

  final Widget Function(BuildContext context, double gutter) builder;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => builder(
      context,
      contentGutter(constraints.maxWidth, maxWidth: maxWidth),
    ),
  );
}

/// Centers [child] at no more than [maxWidth]: for content that doesn't
/// scroll by itself (a bottom button bar, an empty state, a form inside a
/// `SingleChildScrollView`). For a `ListView`, `GridView` or
/// `CustomScrollView` use [ContentWidthBuilder], so the whole width scrolls.
///
/// In a place that gives its child the whole height (a `Scaffold`'s
/// `bottomNavigationBar`, a `Column` slot under `Expanded`), pass
/// `heightFactor: 1` so it takes only the child's height.
class ContentWidth extends StatelessWidget {
  const ContentWidth({
    required this.child,
    this.maxWidth = kContentMaxWidth,
    this.alignment = Alignment.topCenter,
    this.heightFactor,
    super.key,
  });

  final Widget child;
  final double maxWidth;
  final AlignmentGeometry alignment;
  final double? heightFactor;

  @override
  Widget build(BuildContext context) => Align(
    alignment: alignment,
    heightFactor: heightFactor,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}

/// Lines a tab's app bar up with its centered content column: on a wide
/// window the title starts where the column starts and the actions end
/// where it ends, instead of sitting at the two edges of a tablet. The
/// bar's background still spans the whole width. Where the content fills
/// the width (every phone) the bar is unchanged.
///
/// ```dart
/// appBar: ContentAlignedAppBar(appBar: AppBar(title: …, actions: …)),
/// ```
///
/// It works through the side insets the bar already respects (an `AppBar`
/// keeps its title and actions inside `MediaQuery.padding`), so it takes
/// any `AppBar`, also one that swaps its title for a search field.
class ContentAlignedAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const ContentAlignedAppBar({
    required this.appBar,
    this.maxWidth = kContentMaxWidth,
    super.key,
  });

  final PreferredSizeWidget appBar;
  final double maxWidth;

  @override
  Size get preferredSize => appBar.preferredSize;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final media = MediaQuery.of(context);
      // Inside the side insets, as the column itself is measured.
      final gutter = contentGutter(
        constraints.maxWidth - media.padding.horizontal,
        maxWidth: maxWidth,
      );
      // Always a `MediaQuery`, so crossing the width where the gutter
      // appears changes data, not the tree (a search field in the bar
      // keeps its text and focus).
      return MediaQuery(
        data: media.copyWith(
          padding: media.padding.copyWith(
            left: media.padding.left + gutter,
            right: media.padding.right + gutter,
          ),
        ),
        child: appBar,
      );
    },
  );
}

/// Where the floating action button of a screen with a centered content
/// column sits: `endFloat`, moved in by the column's gutter. On a wide
/// window the button stays at the corner of the column instead of far away
/// at the window's corner; where the content fills the width (every phone)
/// it is exactly `FloatingActionButtonLocation.endFloat`.
///
/// ```dart
/// floatingActionButtonLocation: const ContentEndFloatFabLocation(),
/// ```
class ContentEndFloatFabLocation extends StandardFabLocation
    with FabEndOffsetX, FabFloatOffsetY {
  const ContentEndFloatFabLocation({this.maxWidth = kContentMaxWidth});

  final double maxWidth;

  @override
  double getOffsetX(
    ScaffoldPrelayoutGeometry scaffoldGeometry,
    double adjustment,
  ) {
    final x = super.getOffsetX(scaffoldGeometry, adjustment);
    // Inside the side insets, as the column itself is measured.
    final gutter = contentGutter(
      scaffoldGeometry.scaffoldSize.width -
          scaffoldGeometry.minInsets.horizontal,
      maxWidth: maxWidth,
    );
    return switch (scaffoldGeometry.textDirection) {
      TextDirection.rtl => x + gutter,
      TextDirection.ltr => x - gutter,
    };
  }

  @override
  bool operator ==(Object other) =>
      other is ContentEndFloatFabLocation && other.maxWidth == maxWidth;

  @override
  int get hashCode => maxWidth.hashCode;

  @override
  String toString() => 'ContentEndFloatFabLocation($maxWidth)';
}
