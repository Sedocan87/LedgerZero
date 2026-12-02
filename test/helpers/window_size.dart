import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Window sizes in logical pixels: a phone, and the large-screen devices
/// Google Play tests adaptive apps on. Without [setWindowSize] a widget test
/// runs at 800 × 600, which is the medium width class (navigation rail).
abstract final class TestWindows {
  static const phone = Size(360, 780);
  static const phoneLandscape = Size(780, 360);

  /// A small split-screen or desktop window.
  static const smallWindow = Size(400, 320);

  /// Foldable with a 1:1 inner display, open.
  static const foldableSquare = Size(802, 802);

  /// Foldable with a 4:3 inner display, open.
  static const foldableOpen = Size(1024, 768);
  static const foldableOpenPortrait = Size(768, 1024);

  static const tablet8 = Size(1024, 640);
  static const tablet = Size(1280, 800);
  static const tabletPortrait = Size(800, 1280);

  /// The sizes every changed screen is pumped at.
  static const all = <String, Size>{
    'phone': phone,
    'phoneLandscape': phoneLandscape,
    'smallWindow': smallWindow,
    'foldableSquare': foldableSquare,
    'foldableOpen': foldableOpen,
    'tablet': tablet,
  };
}

/// Resizes the test window to [size] at a pixel ratio of 1, as rotating,
/// folding, unfolding or dragging a window edge does, and pumps one frame.
/// The size is reset when the test ends.
Future<void> setWindowSize(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pump();
}
