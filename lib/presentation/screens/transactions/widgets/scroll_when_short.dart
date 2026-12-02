import 'package:flutter/material.dart';

/// Centers [child] (an empty state, a message) in the space it gets, and
/// lets it scroll when that space is too short for it (a phone in
/// landscape, a small split-screen window) instead of overflowing.
class ScrollWhenShort extends StatelessWidget {
  const ScrollWhenShort({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: constraints.maxWidth,
            minHeight: constraints.maxHeight,
          ),
          child: Center(child: child),
        ),
      ),
    );
  }
}
