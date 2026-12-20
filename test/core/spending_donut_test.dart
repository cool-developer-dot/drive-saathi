import 'package:drive_saathi/core/theme/app_theme.dart';
import 'package:drive_saathi/core/widgets/spending_donut.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pump(WidgetTester tester, List<int> amounts) =>
      tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(
            brightness: Brightness.light,
            languageCode: 'en',
          ),
          home: Scaffold(
            body: SingleChildScrollView(
              child: SpendingDonut(
                total: 'total',
                money: (m) => 'm$m',
                percent: (p) => '$p%',
                underOnePercent: '<1%',
                slices: [
                  for (final (i, a) in amounts.indexed)
                    DonutSlice(
                      label: 'slice $i',
                      amountMinor: a,
                      color: const Color(0xFF00897B),
                    ),
                ],
              ),
            ),
          ),
        ),
      );

  testWidgets('a small but real share reads <1%, never 0%', (tester) async {
    // Rs 200 of Rs 137,978, as on the Galaxy A17.
    await pump(tester, [13777783, 20000]);
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('<1%'), findsOneWidget);
    expect(find.text('0%'), findsNothing);
  });

  testWidgets('a share of exactly 0.5% rounds up to 1%', (tester) async {
    await pump(tester, [995, 5]);
    expect(find.text('1%'), findsOneWidget);
    expect(find.text('<1%'), findsNothing);
  });
}
