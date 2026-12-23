import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:grain_stock/domain/catalog.dart';
import 'package:grain_stock/domain/models.dart';
import 'package:grain_stock/domain/pricing.dart';

import 'support/fakes.dart';

void main() {
  final t0 = DateTime(2026, 12, 23, 12);

  test('moves each grain independently by at most 2% (minimum 1 GC)', () {
    final state = startingState(t0);
    // 0.0 selects the most negative step: RICE -2, WHEAT -1, MAIZE -1,
    // BARLEY -1, SOYA -2, MILLET -1.
    final next = advancePrices(
      state,
      t0.add(const Duration(seconds: 5)),
      ScriptedRandom([0, 0, 0, 0, 0, 0]),
    );
    expect(next.prices, {
      'RICE': 118,
      'WHEAT': 94,
      'MAIZE': 74,
      'BARLEY': 64,
      'SOYA': 138,
      'MILLET': 84,
    });
    expect(next.lastPriceTickAt, t0.add(const Duration(seconds: 5)));
    for (final grain in grains) {
      expect(next.priceHistory[grain.symbol]!.length, 2);
      expect(
        next.priceHistory[grain.symbol]!.last.price,
        next.prices[grain.symbol],
      );
    }
    // Original state is untouched.
    expect(state.prices['RICE'], 120);
    expect(state.priceHistory['RICE']!.length, 1);
  });

  test('each grain consumes its own random value', () {
    final state = startingState(t0);
    // 0.999... selects the most positive step; 0 selects negative.
    final next = advancePrices(
      state,
      t0.add(const Duration(seconds: 5)),
      ScriptedRandom([0.999999, 0, 0.999999, 0, 0.999999, 0]),
    );
    expect(next.prices, {
      'RICE': 122,
      'WHEAT': 94,
      'MAIZE': 76,
      'BARLEY': 64,
      'SOYA': 142,
      'MILLET': 84,
    });
  });

  test('prices stay within 50% to 150% of start and never reach zero', () {
    var state = startingState(t0);
    final random = SeededRandom(42);
    var time = t0;
    for (var i = 0; i < 5000; i++) {
      time = time.add(const Duration(seconds: 5));
      final previous = state.prices;
      state = advancePrices(state, time, random);
      for (final grain in grains) {
        final price = state.prices[grain.symbol]!;
        expect(price, greaterThanOrEqualTo(grain.minPrice));
        expect(price, lessThanOrEqualTo(grain.maxPrice));
        expect(price, greaterThan(0));
        final oldPrice = previous[grain.symbol]!;
        final maxStep = math.max(1, (oldPrice * 2) ~/ 100);
        expect((price - oldPrice).abs(), lessThanOrEqualTo(maxStep));
      }
    }
    expect(state.priceHistory['RICE']!.length, 5001);
  });

  test('clamps at the upper and lower bound', () {
    final start = startingState(t0);
    final atCeiling = start.copyWith(
      prices: {
        ...start.prices,
        for (final grain in grains) grain.symbol: grain.maxPrice,
      },
    );
    final clampedHigh = advancePrices(
      atCeiling,
      t0.add(const Duration(seconds: 5)),
      ScriptedRandom(List.filled(6, 0.999999)),
    );
    for (final grain in grains) {
      expect(clampedHigh.prices[grain.symbol], grain.maxPrice);
    }

    final atFloor = start.copyWith(
      prices: {
        ...start.prices,
        for (final grain in grains) grain.symbol: grain.minPrice,
      },
    );
    final clampedLow = advancePrices(
      atFloor,
      t0.add(const Duration(seconds: 5)),
      ScriptedRandom(List.filled(6, 0.0)),
    );
    for (final grain in grains) {
      expect(clampedLow.prices[grain.symbol], grain.minPrice);
    }
  });

  test('1 GC moves are possible at low prices', () {
    final state = startingState(t0);
    final next = advancePrices(
      state,
      t0.add(const Duration(seconds: 5)),
      // BARLEY starts at 65: 2% is 1.3, so the whole-GC step is 1.
      ScriptedRandom([0.5, 0.5, 0.5, 0.999999, 0.5, 0.5]),
    );
    expect(next.prices['BARLEY'], 66);
  });

  test('bounds are whole GC values inside 50%-150%', () {
    expect(grainBySymbol('RICE')!.minPrice, 60);
    expect(grainBySymbol('RICE')!.maxPrice, 180);
    expect(grainBySymbol('WHEAT')!.minPrice, 48);
    expect(grainBySymbol('WHEAT')!.maxPrice, 142);
    expect(grainBySymbol('MAIZE')!.minPrice, 38);
    expect(grainBySymbol('MAIZE')!.maxPrice, 112);
    expect(grainBySymbol('BARLEY')!.minPrice, 33);
    expect(grainBySymbol('BARLEY')!.maxPrice, 97);
    expect(grainBySymbol('SOYA')!.minPrice, 70);
    expect(grainBySymbol('SOYA')!.maxPrice, 210);
    expect(grainBySymbol('MILLET')!.minPrice, 43);
    expect(grainBySymbol('MILLET')!.maxPrice, 127);
  });
}
