import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_zero/presentation/screens/settings/widgets/centered_list_view.dart';

void main() {
  Future<EdgeInsetsGeometry?> listPadding(
    WidgetTester tester, {
    EdgeInsets? padding,
  }) async {
    // 1000 dp wide: a 100 dp gutter at each side of the 800 dp column.
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(1000, 600);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(1000, 600),
          padding: EdgeInsets.only(top: 24, bottom: 48),
        ),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: CenteredListView(
            padding: padding,
            children: const [SizedBox(height: 10)],
          ),
        ),
      ),
    );
    return tester.widget<ListView>(find.byType(ListView)).padding;
  }

  testWidgets('a page\'s own padding gets the gutter and ends above the '
      'system navigation bar', (tester) async {
    expect(
      await listPadding(tester, padding: const EdgeInsets.all(16)),
      const EdgeInsets.fromLTRB(116, 16, 116, 64),
    );
  });

  testWidgets('without padding it keeps what a ListView does by itself', (
    tester,
  ) async {
    expect(
      await listPadding(tester),
      const EdgeInsets.fromLTRB(100, 24, 100, 48),
    );
  });
}
