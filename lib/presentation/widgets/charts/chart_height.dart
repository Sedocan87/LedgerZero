import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// The height of a chart drawn [width] wide.
///
/// [base] is the height on a phone, and the least a chart ever gets. On a
/// wider pane (a tablet, an unfolded foldable) the chart grows with its
/// width, up to [maxHeight], so a wide chart is not a flat strip. It never
/// grows past half of the window's height: on a short window (a phone in
/// landscape, a small split-screen window) it stays at [base] and the page
/// scrolls to it.
double chartHeight(
  BuildContext context,
  double width, {
  double base = 200,
  double maxHeight = 280,
}) {
  if (!width.isFinite) {
    return base;
  }
  final grown = math.min(
    math.min(width * 0.32, maxHeight),
    MediaQuery.sizeOf(context).height / 2,
  );
  return math.max(base, grown);
}
