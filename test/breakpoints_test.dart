import 'package:boardgames_web/core/breakpoints.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget wrap(double width, Widget child) {
    return MediaQuery(
      data: MediaQueryData(size: Size(width, 800)),
      child: MaterialApp(home: Scaffold(body: child)),
    );
  }

  testWidgets('360 — compact, карточки в 1 колонку, без таблицы', (
    tester,
  ) async {
    late AppLayoutSize size;
    late bool table;
    late int columns;
    await tester.pumpWidget(
      wrap(
        360,
        Builder(
          builder: (context) {
            size = layoutSizeOf(context);
            table = useTableLayout(context);
            columns = cardGridColumns(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(size, AppLayoutSize.compact);
    expect(table, isFalse);
    expect(columns, 1);
  });

  testWidgets('768 — medium, 2 колонки карточек', (tester) async {
    late AppLayoutSize size;
    late int columns;
    await tester.pumpWidget(
      wrap(
        768,
        Builder(
          builder: (context) {
            size = layoutSizeOf(context);
            columns = cardGridColumns(context);
            return Text(useBottomNavigation(context) ? 'bottom' : 'rail');
          },
        ),
      ),
    );
    expect(size, AppLayoutSize.medium);
    expect(columns, 2);
    expect(find.text('rail'), findsOneWidget);
  });

  testWidgets('1280 — expanded, таблицы', (tester) async {
    late bool table;
    late bool extended;
    await tester.pumpWidget(
      wrap(
        1280,
        Builder(
          builder: (context) {
            table = useTableLayout(context);
            extended = useExtendedRail(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(table, isTrue);
    expect(extended, isTrue);
  });
}
