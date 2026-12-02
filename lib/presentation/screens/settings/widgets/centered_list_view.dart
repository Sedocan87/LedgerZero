import 'package:flutter/material.dart';
import 'package:ledger_zero/presentation/widgets/common/adaptive.dart';
import 'package:ledger_zero/presentation/widgets/common/safe_bottom.dart';

/// The list of a Settings page: one column of at most [kContentMaxWidth],
/// centered in the width the page gets. The gutters are part of the list's
/// padding, so they scroll too and the scrollbar stays at the window's
/// edge; on a phone the list looks exactly like a plain [ListView].
///
/// [padding] is the space inside the column; the system navigation bar's
/// inset is added below it. Without it the list keeps [ListView]'s
/// default, which also ends the content above the navigation bar.
class CenteredListView extends StatelessWidget {
  const CenteredListView({
    required this.children,
    this.padding,
    this.controller,
    super.key,
  });

  final List<Widget> children;
  final EdgeInsets? padding;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    return ContentWidthBuilder(
      builder: (context, gutter) {
        final inner =
            padding?.plusSafeBottom(context) ??
            MediaQuery.paddingOf(context).copyWith(left: 0, right: 0);
        return ListView(
          controller: controller,
          padding: inner + EdgeInsets.symmetric(horizontal: gutter),
          children: children,
        );
      },
    );
  }
}
