import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:grain_stock/data/memory_key_value_store.dart';
import 'package:grain_stock/data/state_repository.dart';
import 'package:grain_stock/domain/catalog.dart';
import 'package:grain_stock/domain/models.dart';
import 'package:grain_stock/domain/pricing.dart';
import 'package:grain_stock/domain/result.dart';
import 'package:grain_stock/domain/serialization.dart';
import 'package:grain_stock/domain/trading.dart';
import 'package:grain_stock/domain/wallet.dart';

import 'support/fakes.dart';

void main() {
  final t0 = DateTime(2026, 12, 23, 12);

  AppState richState() {
    var state = startingState(t0);
    state = (deposit(state, 1000, t0) as Ok<AppState>).value;
    state = (confirmBuy(
      state,
      (createBuyQuote(state, 'RICE', 2, t0) as Ok<TradeQuote>).value,
      t0.add(const Duration(seconds: 1)),
    ) as Ok<AppState>).value;
    state = state.copyWith(
      prices: {...state.prices, 'RICE': 130},
      priceHistory: {
        ...state.priceHistory,
        'RICE': [
          ...state.priceHistory['RICE']!,
          PricePoint(at: t0.add(const Duration(seconds: 5)), price: 130),
        ],
      },
      lastPriceTickAt: t0.add(const Duration(seconds: 5)),
    );
    state = (confirmSell(
      state,
      (createSellQuote(
        state,
        'RICE',
        1,
        t0.add(const Duration(seconds: 6)),
      ) as Ok<TradeQuote>).value,
      t0.add(const Duration(seconds: 7)),
    ) as Ok<AppState>).value;
    return state;
  }

  group('serialization', () {
    test('round-trips a full state', () {
      final state = richState();
      final decoded = decodeState(encodeState(state));
      expect(decoded, isA<Ok<AppState>>());
      final next = (decoded as Ok<AppState>).value;
      expect(next.wallet, state.wallet);
      expect(next.realizedPl, closeTo(state.realizedPl, 1e-9));
      expect(next.holdings['RICE']!.units, 1);
      expect(next.holdings['RICE']!.averageBuyPrice, closeTo(120, 1e-9));
      expect(next.prices, state.prices);
      expect(next.priceHistory['RICE']!.length, 2);
      expect(next.history.length, 3);
      expect(next.history.map((e) => e.type), [
        HistoryType.deposit,
        HistoryType.buy,
        HistoryType.sell,
      ]);
      expect(next.nextHistoryId, 4);
      expect(next.lastPriceTickAt, state.lastPriceTickAt);
    });

    test('rejects unreadable and structurally damaged saves', () {
      final valid =
          jsonDecode(encodeState(startingState(t0))) as Map<String, dynamic>;
      final corruptRaw = <String>[
        '',
        'not json',
        '[]',
        '{}',
        jsonEncode({...valid, 'version': 2}),
        jsonEncode({...valid, 'wallet': -1}),
        jsonEncode({...valid, 'wallet': 'oops'}),
        jsonEncode({...valid, 'prices': 'oops'}),
        jsonEncode({
          ...valid,
          'prices': {...valid['prices'] as Map, 'RICE': 999},
        }),
        jsonEncode({
          ...valid,
          'holdings': {
            'RICE': {'units': 0, 'averageBuyPrice': 120},
          },
        }),
        jsonEncode({
          ...valid,
          'holdings': {
            'UNKNOWN': {'units': 1, 'averageBuyPrice': 120},
          },
        }),
        jsonEncode({
          ...valid,
          'history': [
            {
              'id': 1,
              'type': 'buy',
              'at': 1,
              'amount': 10,
              'symbol': 'RICE',
              'quantity': 1,
              'unitPrice': 120,
            },
          ],
        }),
        jsonEncode({
          ...valid,
          'history': [
            {'id': 1, 'type': 'deposit', 'at': 1, 'amount': 100001},
          ],
        }),
        jsonEncode({
          ...valid,
          'history': [
            {'id': 1, 'type': 'withdraw', 'at': 1, 'amount': 10},
          ],
        }),
        jsonEncode({
          ...valid,
          'priceHistory': {...valid['priceHistory'] as Map, 'RICE': []},
        }),
      ];
      for (final raw in corruptRaw) {
        final result = decodeState(raw);
        expect(result, isA<Err<AppState>>(), reason: raw);
        expect((result as Err<AppState>).code, 'corrupt_save');
      }
    });
  });

  group('repository', () {
    late MemoryKeyValueStore store;
    late FakeClock clock;

    setUp(() {
      store = MemoryKeyValueStore();
      clock = FakeClock(t0);
    });

    tearDown(() {
      store.dispose();
    });

    StateRepository makeRepo([RandomSource? random]) => StateRepository(
      store: store,
      clock: clock,
      random: random ?? ScriptedRandom([0.5]),
    );

    test('recovers from a damaged save without throwing', () {
      store.write(storageKey, '{not valid json!!!');
      final repo = makeRepo();
      expect(repo.state.wallet, 5000);
      expect(repo.state.holdings, isEmpty);
      expect(repo.state.history, isEmpty);
      expect(repo.state.prices['RICE'], 120);
      // Storage was repaired to a readable starting state.
      expect(decodeState(store.read(storageKey)!), isA<Ok<AppState>>());
    });

    test('loads saved progress on resume', () {
      final repo1 = makeRepo();
      expect(repo1.depositFromInput('1000'), isA<Ok<AppState>>());
      expect(repo1.state.wallet, 6000);

      final repo2 = makeRepo();
      expect(repo2.state.wallet, 6000);
      expect(repo2.state.history.length, 1);
    });

    test('validates against the latest saved state before writing', () {
      final repo1 = makeRepo();
      final repo2 = makeRepo();
      expect(repo2.state.wallet, 5000);

      expect(
        (repo1.depositFromInput('1000') as Ok<AppState>).value.wallet,
        6000,
      );
      // repo2 still has stale in-memory state, but reads storage before writing.
      expect(
        (repo2.depositFromInput('500') as Ok<AppState>).value.wallet,
        6500,
      );
      expect(repo1.refreshFromStorage().wallet, 6500);
    });

    test('confirmation fails if another tab spent the balance', () {
      final repo1 = makeRepo();
      final repo2 = makeRepo();
      final quote = (repo2.createBuyQuote('RICE', 10) as Ok<TradeQuote>).value;
      expect(
        (repo1.createBuyQuote('RICE', 40) as Ok<TradeQuote>).value.quantity,
        40,
      );
      final otherQuote =
          (repo1.createBuyQuote('RICE', 40) as Ok<TradeQuote>).value;
      expect(repo1.confirmBuy(otherQuote), isA<Ok<AppState>>());
      expect(repo1.state.wallet, 200);

      final result = repo2.confirmBuy(quote);
      expect(result, isA<Err<AppState>>());
      expect((result as Err<AppState>).code, 'insufficient_balance');
      expect(repo2.state.wallet, 200);
      expect(repo2.refreshFromStorage().holdings['RICE']!.units, 40);
    });

    test('prices advance once per 5-second interval across tabs', () {
      final repo = makeRepo(ScriptedRandom(List.filled(60, 0.999999)));
      final initial = repo.state.prices['RICE']!;
      clock.advance(const Duration(seconds: 4));
      repo.tickPrices();
      expect(repo.state.prices['RICE'], initial);

      clock.advance(const Duration(seconds: 1));
      final first = repo.tickPrices();
      expect(first, isA<Ok<AppState>>());
      expect(repo.state.prices['RICE'], initial + 2);

      clock.advance(const Duration(seconds: 4));
      repo.tickPrices();
      expect(repo.state.prices['RICE'], initial + 2);

      clock.advance(const Duration(seconds: 1));
      repo.tickPrices();
      // Second repo instance simulates another tab trying to tick too soon.
      final other = makeRepo(ScriptedRandom(List.filled(60, 0.999999)));
      clock.advance(const Duration(milliseconds: 500));
      other.tickPrices();
      expect(repo.refreshFromStorage().prices['RICE'], initial + 4);
    });

    test(
      'reset returns wallet, holdings, history, prices and charts to start',
      () {
        final repo = makeRepo(ScriptedRandom(List.filled(30, 0.999999)));
        repo.depositFromInput('1000');
        final quote = (repo.createBuyQuote('RICE', 2) as Ok<TradeQuote>).value;
        repo.confirmBuy(quote);
        clock.advance(const Duration(seconds: 5));
        repo.tickPrices();

        final reset = repo.reset();
        expect(reset, isA<Ok<AppState>>());
        expect(repo.state.wallet, 5000);
        expect(repo.state.holdings, isEmpty);
        expect(repo.state.history, isEmpty);
        expect(repo.state.realizedPl, 0);
        expect(repo.state.prices['RICE'], 120);
        expect(repo.state.priceHistory['RICE']!.length, 1);
        expect(repo.state.priceHistory['RICE']!.single.price, 120);

        final reloaded = makeRepo();
        expect(reloaded.state.wallet, 5000);
        expect(reloaded.state.holdings, isEmpty);
      },
    );

    test('startup persists starting state on first run', () {
      final repo = makeRepo();
      expect(repo.state.wallet, 5000);
      final raw = store.read(storageKey);
      expect(raw, isNotNull);
      expect((decodeState(raw!) as Ok<AppState>).value.wallet, 5000);
    });
  });

  test('catalog matches spec', () {
    expect(grains.map((g) => g.symbol), [
      'RICE',
      'WHEAT',
      'MAIZE',
      'BARLEY',
      'SOYA',
      'MILLET',
    ]);
    expect(grains.map((g) => g.name), [
      'Rice',
      'Wheat',
      'Maize',
      'Barley',
      'Soybean',
      'Millet',
    ]);
    expect(grains.map((g) => g.startingPrice), [120, 95, 75, 65, 140, 85]);
  });
}
