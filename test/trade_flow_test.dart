import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:grain_stock/domain/grain.dart';
import 'package:grain_stock/presentation/transaction_flows.dart';
import 'package:grain_stock/state/grain_store.dart';

void main() {
  testWidgets('explains a changed quote before asking for confirmation again', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final store = GrainStore();
    await store.initialize();
    store.pauseMarket();
    addTearDown(store.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: FilledButton(
                onPressed: () => showTradeFlow(
                  context,
                  store,
                  Grain.byId('rice'),
                  selling: false,
                ),
                child: const Text('Start trade'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Start trade'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '1');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    store.prices['rice'] = 121;
    await tester.tap(find.text('Buy units'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'The price changed from GC 120.00 to GC 121.00. The updated '
        'total cost is GC 121.00; review it and confirm again.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Buy units'));
    await tester.pumpAndSettle();
    expect(store.currentPrice('rice'), 121);
    expect(store.holdings['rice']!.units, 1);
    expect(store.walletBalance, 4879);
    expect(store.transactions, hasLength(1));
  });
}
