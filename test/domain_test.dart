import 'package:flutter_test/flutter_test.dart';
import 'package:grain_stock/domain/formatting.dart';
import 'package:grain_stock/domain/input_validation.dart';
import 'package:grain_stock/domain/models.dart';
import 'package:grain_stock/domain/portfolio.dart';
import 'package:grain_stock/domain/result.dart';
import 'package:grain_stock/domain/trading.dart';
import 'package:grain_stock/domain/wallet.dart';

void main() {
  final t0 = DateTime(2026, 12, 23, 12);

  AppState stateAt(int price, {int? wallet}) {
    return startingState(t0).copyWith(
      wallet: wallet ?? 10000,
      prices: {...startingState(t0).prices, 'RICE': price},
    );
  }

  group('starting state', () {
    test('starts with 5,000 GC, six grains and no history', () {
      final state = startingState(t0);
      expect(state.wallet, 5000);
      expect(state.holdings, isEmpty);
      expect(state.history, isEmpty);
      expect(state.realizedPl, 0);
      expect(state.prices, {
        'RICE': 120,
        'WHEAT': 95,
        'MAIZE': 75,
        'BARLEY': 65,
        'SOYA': 140,
        'MILLET': 85,
      });
      expect(state.priceHistory.length, 6);
      expect(state.priceHistory['RICE']!.single.price, 120);
      expect(state.totalAccountValue, 5000);
    });
  });

  group('worked example', () {
    test('final account value is 6,020 GC', () {
      var state = startingState(t0);

      state = (deposit(state, 1000, t0) as Ok<AppState>).value;
      expect(state.wallet, 6000);
      expect(summarizePortfolio(state).totalAccountValue, 6000);

      final buyQuote =
          (createBuyQuote(state, 'RICE', 2, t0) as Ok<TradeQuote>).value;
      state = (confirmBuy(state, buyQuote, t0) as Ok<AppState>).value;
      expect(state.wallet, 5760);
      expect(state.holdings['RICE']!.units, 2);
      expect(state.holdings['RICE']!.averageBuyPrice, 120);
      expect(summarizePortfolio(state).realizedPl, 0);
      expect(summarizePortfolio(state).unrealizedPl, 0);

      state = state.copyWith(
        prices: {...state.prices, 'RICE': 130},
        priceHistory: {
          ...state.priceHistory,
          'RICE': [
            ...state.priceHistory['RICE']!,
            PricePoint(at: t0, price: 130),
          ],
        },
      );
      var summary = summarizePortfolio(state);
      expect(summary.unrealizedPl, 20);
      expect(summary.realizedPl, 0);
      expect(summary.totalAccountValue, 6020);

      final sellQuote =
          (createSellQuote(state, 'RICE', 1, t0) as Ok<TradeQuote>).value;
      state = (confirmSell(state, sellQuote, t0) as Ok<AppState>).value;
      summary = summarizePortfolio(state);

      expect(state.wallet, 5890);
      expect(state.holdings['RICE']!.units, 1);
      expect(state.holdings['RICE']!.averageBuyPrice, 120);
      expect(summary.realizedPl, 10);
      expect(summary.unrealizedPl, 10);
      expect(summary.totalAccountValue, 6020);
      expect(state.history.map((entry) => entry.type), [
        HistoryType.deposit,
        HistoryType.buy,
        HistoryType.sell,
      ]);
      expect(state.history.map((entry) => entry.id), [1, 2, 3]);
    });
  });

  group('deposit', () {
    test('accepts whole rupees up to 100,000 and previews 1:1 GC', () {
      expect((parseDepositInput('1000') as Ok<int>).value, 1000);
      expect((parseDepositInput(' 100000 ') as Ok<int>).value, 100000);
      expect((parseDepositInput('000100') as Ok<int>).value, 100);
    });

    test(
      'rejects empty, non-numeric, zero, negative, decimal and over-max',
      () {
        for (final raw in [
          '',
          '   ',
          'abc',
          '10abc',
          '0',
          '-5',
          '10.5',
          '₹100',
          '1,000',
          '100001',
        ]) {
          expect(parseDepositInput(raw), isA<Err<int>>(), reason: raw);
        }
        expect((parseDepositInput('100001') as Err<int>).code, 'too_large');
        expect((parseDepositInput('10.5') as Err<int>).code, 'decimal');
        expect((parseDepositInput('-5') as Err<int>).code, 'negative');
      },
    );

    test('invalid deposit changes nothing', () {
      final state = startingState(t0);
      for (final raw in ['', '-1', '0', '1.5', '100001', 'wat']) {
        final result = depositFromInput(state, raw, t0);
        expect(result, isA<Err<AppState>>());
      }
      expect(state.wallet, 5000);
      expect(state.history, isEmpty);
      expect(state.nextHistoryId, 1);
    });

    test('deposit is not profit and creates one history record', () {
      final state = startingState(t0);
      final next = (deposit(state, 1000, t0) as Ok<AppState>).value;
      final summary = summarizePortfolio(next);
      expect(next.wallet, 6000);
      expect(summary.totalAccountValue, 6000);
      expect(summary.realizedPl, 0);
      expect(summary.unrealizedPl, 0);
      expect(next.history, hasLength(1));
      expect(next.history.single.type, HistoryType.deposit);
      expect(next.history.single.amount, 1000);
    });
  });

  group('quantity validation', () {
    test('rejects invalid quantities', () {
      for (final raw in ['', '0', '-2', '1.5', 'abc', '2x']) {
        expect(parseQuantityInput(raw), isA<Err<int>>(), reason: raw);
      }
      expect((parseQuantityInput('3') as Ok<int>).value, 3);
    });
  });

  group('buy', () {
    test('not enough balance blocks the purchase', () {
      final state = startingState(t0).copyWith(wallet: 239);
      final result = createBuyQuote(state, 'RICE', 2, t0);
      expect(result, isA<Err<TradeQuote>>());
      expect((result as Err<TradeQuote>).code, 'insufficient_balance');
      expect(state.wallet, 239);
      expect(state.holdings, isEmpty);
    });

    test('weighted average updates and costs stay unrounded', () {
      var state = stateAt(120);
      state = (confirmBuy(
        state,
        (createBuyQuote(state, 'RICE', 2, t0) as Ok<TradeQuote>).value,
        t0,
      ) as Ok<AppState>).value;

      state = state.copyWith(prices: {...state.prices, 'RICE': 150});
      state = (confirmBuy(
        state,
        (createBuyQuote(state, 'RICE', 1, t0) as Ok<TradeQuote>).value,
        t0,
      ) as Ok<AppState>).value;

      final holding = state.holdings['RICE']!;
      expect(holding.units, 3);
      expect(holding.averageBuyPrice, closeTo(130, 1e-9));
      expect(holding.costBasis, closeTo(390, 1e-9));
      expect(holding.unrealizedPl(150), closeTo(60, 1e-9));
      expect(state.history.where((e) => e.type == HistoryType.buy).length, 2);
    });

    test('quote is held for 10 seconds then expires', () {
      final state = stateAt(120, wallet: 5000);
      final quote =
          (createBuyQuote(state, 'RICE', 1, t0) as Ok<TradeQuote>).value;
      expect(quote.expiresAt, t0.add(const Duration(seconds: 10)));
      expect(
        confirmBuy(state, quote, t0.add(const Duration(seconds: 9))),
        isA<Ok<AppState>>(),
      );
      final expired = confirmBuy(
        state,
        quote,
        t0.add(const Duration(seconds: 10)),
      );
      expect(expired, isA<Err<AppState>>());
      expect((expired as Err<AppState>).code, 'quote_expired');
      expect(state.wallet, 5000);
      expect(state.holdings, isEmpty);
    });

    test('held quote price is honoured even if market price moves', () {
      final state = stateAt(120, wallet: 5000);
      final quote =
          (createBuyQuote(state, 'RICE', 2, t0) as Ok<TradeQuote>).value;
      final moved = state.copyWith(prices: {...state.prices, 'RICE': 130});
      final next = (confirmBuy(
        moved,
        quote,
        t0.add(const Duration(seconds: 5)),
      ) as Ok<AppState>).value;
      expect(quote.unitPrice, 120);
      expect(next.wallet, 5000 - 240);
      expect(next.holdings['RICE']!.averageBuyPrice, 120);
      expect(next.prices['RICE'], 130);
    });

    test('confirmation rechecks latest balance', () {
      final state = stateAt(120, wallet: 5000);
      final quote =
          (createBuyQuote(state, 'RICE', 10, t0) as Ok<TradeQuote>).value;
      final spentElsewhere = state.copyWith(wallet: 500);
      final result = confirmBuy(spentElsewhere, quote, t0);
      expect(result, isA<Err<AppState>>());
      expect((result as Err<AppState>).code, 'insufficient_balance');
      expect(spentElsewhere.wallet, 500);
      expect(spentElsewhere.holdings, isEmpty);
    });

    test('rejects a sell quote passed to buy confirmation', () {
      final state = stateAt(120, wallet: 10000);
      final sellSetup = (confirmBuy(
        state,
        (createBuyQuote(state, 'RICE', 1, t0) as Ok<TradeQuote>).value,
        t0,
      ) as Ok<AppState>).value;
      final sellQuote =
          (createSellQuote(sellSetup, 'RICE', 1, t0) as Ok<TradeQuote>).value;
      final result = confirmBuy(sellSetup, sellQuote, t0);
      expect(result, isA<Err<AppState>>());
      expect((result as Err<AppState>).code, 'wrong_side');
    });
  });

  group('sell', () {
    test('nothing owned or more than owned is blocked', () {
      final state = stateAt(120);
      expect(createSellQuote(state, 'RICE', 1, t0), isA<Err<TradeQuote>>());

      final owned = (confirmBuy(
        state,
        (createBuyQuote(state, 'RICE', 2, t0) as Ok<TradeQuote>).value,
        t0,
      ) as Ok<AppState>).value;
      final tooMany = createSellQuote(owned, 'RICE', 3, t0);
      expect(tooMany, isA<Err<TradeQuote>>());
      expect((tooMany as Err<TradeQuote>).code, 'insufficient_holdings');
      expect(owned.holdings['RICE']!.units, 2);
    });

    test('remaining average is unchanged and realized P/L is unrounded', () {
      var state = stateAt(120, wallet: 10000);
      // Buy 3 units at mixed prices: 1 @ 120, 2 @ 121 -> average 120.666...
      state = (confirmBuy(
        state,
        (createBuyQuote(state, 'RICE', 1, t0) as Ok<TradeQuote>).value,
        t0,
      ) as Ok<AppState>).value;
      state = state.copyWith(prices: {...state.prices, 'RICE': 121});
      state = (confirmBuy(
        state,
        (createBuyQuote(state, 'RICE', 2, t0) as Ok<TradeQuote>).value,
        t0,
      ) as Ok<AppState>).value;

      final average = state.holdings['RICE']!.averageBuyPrice;
      expect(average, closeTo(362 / 3, 1e-12));

      state = state.copyWith(prices: {...state.prices, 'RICE': 130});
      final sellQuote =
          (createSellQuote(state, 'RICE', 1, t0) as Ok<TradeQuote>).value;
      state = (confirmSell(state, sellQuote, t0) as Ok<AppState>).value;

      expect(state.holdings['RICE']!.units, 2);
      expect(state.holdings['RICE']!.averageBuyPrice, closeTo(average, 1e-12));
      expect(state.realizedPl, closeTo(130 - average, 1e-12));
      expect(
        state.holdings['RICE']!.unrealizedPl(130),
        closeTo(2 * (130 - average), 1e-9),
      );
    });

    test('selling all units closes holding but keeps history and realized', () {
      var state = stateAt(120, wallet: 10000);
      state = (confirmBuy(
        state,
        (createBuyQuote(state, 'RICE', 2, t0) as Ok<TradeQuote>).value,
        t0,
      ) as Ok<AppState>).value;
      state = state.copyWith(prices: {...state.prices, 'RICE': 130});
      state = (confirmSell(
        state,
        (createSellQuote(state, 'RICE', 2, t0) as Ok<TradeQuote>).value,
        t0,
      ) as Ok<AppState>).value;

      expect(state.holdings.containsKey('RICE'), isFalse);
      expect(state.realizedPl, closeTo(20, 1e-9));
      expect(state.wallet, 10000 - 240 + 260);
      expect(state.history.length, 2);
      expect(createSellQuote(state, 'RICE', 1, t0), isA<Err<TradeQuote>>());
    });

    test('confirmation rechecks latest holdings', () {
      final state = stateAt(120, wallet: 10000);
      final owned = (confirmBuy(
        state,
        (createBuyQuote(state, 'RICE', 2, t0) as Ok<TradeQuote>).value,
        t0,
      ) as Ok<AppState>).value;
      final quote =
          (createSellQuote(owned, 'RICE', 2, t0) as Ok<TradeQuote>).value;
      final onlyOneLeft = owned.copyWith(
        holdings: {'RICE': const Holding(units: 1, averageBuyPrice: 120)},
      );
      final result = confirmSell(onlyOneLeft, quote, t0);
      expect(result, isA<Err<AppState>>());
      expect((result as Err<AppState>).code, 'insufficient_holdings');
      expect(onlyOneLeft.holdings['RICE']!.units, 1);
    });

    test('expired sell quote changes nothing', () {
      final state = stateAt(120, wallet: 10000);
      final owned = (confirmBuy(
        state,
        (createBuyQuote(state, 'RICE', 2, t0) as Ok<TradeQuote>).value,
        t0,
      ) as Ok<AppState>).value;
      final quote =
          (createSellQuote(owned, 'RICE', 1, t0) as Ok<TradeQuote>).value;
      final result = confirmSell(
        owned,
        quote,
        t0.add(const Duration(seconds: 11)),
      );
      expect(result, isA<Err<AppState>>());
      expect((result as Err<AppState>).code, 'quote_expired');
      expect(owned.holdings['RICE']!.units, 2);
    });
  });

  group('portfolio summary', () {
    test('separates realized and unrealized P/L and allocation', () {
      var state = startWithDeposit(1000);
      state = (confirmBuy(
        state,
        (createBuyQuote(state, 'RICE', 2, t0) as Ok<TradeQuote>).value,
        t0,
      ) as Ok<AppState>).value;
      state = state.copyWith(prices: {...state.prices, 'RICE': 130});
      state = (confirmSell(
        state,
        (createSellQuote(state, 'RICE', 1, t0) as Ok<TradeQuote>).value,
        t0,
      ) as Ok<AppState>).value;

      final summary = summarizePortfolio(state);
      expect(summary.wallet, 5890);
      expect(summary.totalMarketValue, 130);
      expect(summary.totalAccountValue, 6020);
      expect(summary.realizedPl, 10);
      expect(summary.unrealizedPl, 10);
      expect(summary.holdings.single.allocation, closeTo(130 / 6020, 1e-12));
    });

    test('empty portfolio has zero allocation rows', () {
      final summary = summarizePortfolio(startingState(t0));
      expect(summary.holdings, isEmpty);
      expect(summary.totalMarketValue, 0);
      expect(summary.totalAccountValue, 5000);
    });
  });

  group('formatting', () {
    test('shows up to two decimals without trailing zeros', () {
      expect(formatGc(6020), '6,020');
      expect(formatGc(120.666666), '120.67');
      expect(formatGc(10.5), '10.5');
      expect(formatGc(0.004), '0');
      expect(formatGc(1234567.891), '1,234,567.89');
      expect(formatGc(-0.001), '0');
      expect(formatCoinAmount(1), '1 coin');
      expect(formatCoinAmount(20), '20 coins');
      expect(formatSignedGc(1), '+1 coin');
      expect(formatSignedGc(20), '+20 coins');
      expect(formatSignedGc(-10.5), '-10.5 coins');
      expect(formatSignedGc(0), '0 coins');
      expect(formatPercent(2.5), '+2.5%');
      expect(formatPercent(-1.25), '-1.25%');
      expect(formatPercent(0), '0%');
    });
  });
}

AppState startWithDeposit(int amount) {
  final start = startingState(DateTime(2026, 12, 23, 12));
  return (deposit(
    start,
    amount,
    DateTime(2026, 12, 23, 12),
  ) as Ok<AppState>).value;
}
