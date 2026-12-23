import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:grain_stock/app.dart';

void main() {
  testWidgets('opens the Grain Stock dashboard and market', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const GrainStockApp());
    await tester.pumpAndSettle();

    expect(find.text('Grain Stock'), findsOneWidget);
    expect(find.text('Your grain desk'), findsOneWidget);
    expect(find.text('GC 5000.00'), findsOneWidget);

    await tester.tap(find.text('5000.00 GC'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add demo coins'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '1000');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add demo coins').last);
    await tester.pumpAndSettle();
    expect(find.text('GC 6000.00'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Market value').first);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.pie_chart), findsOneWidget);

    await tester.tap(find.text('Home').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Market').last);
    await tester.pumpAndSettle();
    expect(find.text('Grain market'), findsWidgets);
    await tester.enterText(find.byType(TextField), 'SOYA');
    await tester.pumpAndSettle();
    expect(find.text('SOYA'), findsWidgets);
    expect(find.byIcon(Icons.spa), findsOneWidget);
  });
}
