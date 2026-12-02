import 'package:flutter/material.dart';

/// A picker sheet's fixed top ([header]: a title, a search field) above
/// its list ([body]), which takes the rest of the sheet.
///
/// The header keeps its height. Only when the sheet is shorter than the
/// header (a small window with the keyboard up) does the header scroll by
/// itself, instead of overflowing the sheet.
class PickerSheetLayout extends StatelessWidget {
  const PickerSheetLayout({
    required this.header,
    required this.body,
    super.key,
  });

  final Widget header;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => Column(
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: constraints.maxHeight),
            child: SingleChildScrollView(child: header),
          ),
          Expanded(child: body),
        ],
      ),
    );
  }
}
