import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:grain_stock/domain/grain.dart';
import 'package:grain_stock/state/grain_store.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test(
    'deposit, purchase, sale and account calculations are consistent',
    () async {
      final store = GrainStore(random: Random(4));
      await store.initialize();
      store.pauseMarket();
      addTearDown(store.dispose);

      expect(store.walletBalance, 5000);
      expect(await store.deposit(1000), isNull);
      expect(await store.deposit(0), isNotNull);
      expect(await store.deposit(-1), isNotNull);
      expect(await store.deposit(GrainStore.maximumDeposit + 1), isNotNull);
      expect(store.walletBalance, 6000);

      expect(await store.buy('rice', 0), isNotNull);
      expect(await store.buy('rice', -1), isNotNull);
      expect(await store.buy('rice', 2), isNull);
      expect(store.walletBalance, 5760);
      expect(store.holdings['rice']!.averageBuyPrice, 120);
      expect(await store.buy('rice', 1000), isNotNull);
      expect(await store.sell('rice', 0), isNotNull);
      expect(await store.sell('rice', 3), isNotNull);
      expect(store.transactions.length, 2);

      store.prices['rice'] = 130;
      expect(await store.buy('rice', 1), isNull);
      expect(
        store.holdings['rice']!.averageBuyPrice,
        closeTo(123.333333, 0.00001),
      );
      expect(store.walletBalance, 5630);

      expect(await store.sell('rice', 1), isNull);
      expect(store.holdings['rice']!.units, 2);
      expect(
        store.holdings['rice']!.averageBuyPrice,
        closeTo(123.333333, 0.00001),
      );
      expect(store.realizedProfitLoss, closeTo(6.666666, 0.00001));
      expect(store.marketValue, 260);
      expect(store.unrealizedProfitLoss, closeTo(13.333333, 0.00001));
      expect(store.accountValue, 6020);

      expect(await store.sell('rice', 2), isNull);
      expect(store.holdings, isEmpty);
      expect(store.realizedProfitLoss, closeTo(20, 0.00001));
      expect(store.marketValue, 0);
      expect(store.walletBalance, 6020);
      expect(store.transactions.length, 5);
    },
  );

  test(
    'market updates are bounded and persistence restores progress',
    () async {
      final store = GrainStore(random: Random(10));
      await store.initialize();
      store.pauseMarket();
      addTearDown(store.dispose);
      final oldPrice = store.currentPrice('wheat');
      final oldHistoryLength = store.priceHistory['wheat']!.length;

      store.updateMarket();
      final updatedPrice = store.currentPrice('wheat');
      expect(updatedPrice, greaterThan(0));
      expect((updatedPrice / oldPrice - 1).abs(), lessThanOrEqualTo(0.01));
      expect(store.priceHistory['wheat']!.length, oldHistoryLength + 1);
      await store.deposit(75);
      await store.buy('wheat', 1);
      final savedBalance = store.walletBalance;

      final restored = GrainStore();
      await restored.initialize();
      restored.pauseMarket();
      addTearDown(restored.dispose);
      expect(restored.walletBalance, savedBalance);
      expect(restored.holdings['wheat']!.units, 1);
      expect(restored.transactions.length, 2);
      expect(restored.currentPrice('wheat'), updatedPrice);
      expect(restored.priceHistory['wheat']!.length, oldHistoryLength + 1);
    },
  );

  test('invalid saved state recovers to the starting account', () async {
    SharedPreferences.setMockInitialValues({
      'grain_stock_state_v1': '{bad json',
    });
    final store = GrainStore();
    await store.initialize();
    store.pauseMarket();
    addTearDown(store.dispose);

    expect(store.walletBalance, GrainStore.startingWallet);
    expect(store.holdings, isEmpty);
    expect(store.transactions, isEmpty);
    expect(store.prices['rice'], Grain.byId('rice').startingPrice);
  });

  test('reset clears the demo account and history', () async {
    final store = GrainStore();
    await store.initialize();
    store.pauseMarket();
    addTearDown(store.dispose);
    await store.deposit(50);
    await store.buy('maize', 1);

    await store.reset();

    expect(store.walletBalance, GrainStore.startingWallet);
    expect(store.holdings, isEmpty);
    expect(store.transactions, isEmpty);
    expect(store.realizedProfitLoss, 0);
  });
}
