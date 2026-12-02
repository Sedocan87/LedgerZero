import 'package:flutter/widgets.dart';

/// Scroll padding that ends above the system navigation bar.
///
/// A scroll view keeps its content clear of the navigation bar only when
/// its `padding` is null; with an explicit `padding` the last item would
/// stop under the bar. `padding.plusSafeBottom(context)` adds the bar's
/// height to the bottom padding: the content still scrolls behind the bar,
/// and at the end the screen's own gap shows above it. Without a bar (or
/// under a `SafeArea`) nothing is added.
///
/// This matters on the tab pages from 600 dp up: with the bottom tab bar
/// the `Scaffold` of the shell takes the inset, with the navigation rail
/// nothing does, and the tab's list receives it.
///
/// Not for a `Scaffold` body with a `bottomNavigationBar`: the Scaffold has
/// already taken the inset there, but a `context` above the Scaffold
/// still has it. For the sides (landscape), wrap the body in
/// `SafeArea(top: false, bottom: false)`.
extension SafeBottom on EdgeInsets {
  EdgeInsets plusSafeBottom(BuildContext context) =>
      copyWith(bottom: bottom + MediaQuery.paddingOf(context).bottom);
}
