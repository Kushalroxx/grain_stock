import 'dart:math' as math;

import 'catalog.dart';
import 'models.dart';

/// Injectable source of random values in [0, 1).
abstract interface class RandomSource {
  double nextDouble();
}

class MathRandomSource implements RandomSource {
  final math.Random _random;

  MathRandomSource([math.Random? random]) : _random = random ?? math.Random();

  @override
  double nextDouble() => _random.nextDouble();
}

/// Advances every grain independently by up to 2% of its current price,
/// with at least a 1 GC step possible, clamped to 50%-150% of its start price.
AppState advancePrices(AppState state, DateTime now, RandomSource random) {
  final prices = Map<String, int>.of(state.prices);
  final history = Map<String, List<PricePoint>>.of(state.priceHistory);

  for (final grain in grains) {
    final current = prices[grain.symbol] ?? grain.startingPrice;
    final maxStep = math.max(1, (current * 2) ~/ 100);
    final span = 2 * maxStep + 1;
    final index = (random.nextDouble() * span).floor().clamp(0, span - 1);
    final delta = index - maxStep;
    final nextPrice = (current + delta).clamp(grain.minPrice, grain.maxPrice);

    prices[grain.symbol] = nextPrice;
    history[grain.symbol] = [
      ...?history[grain.symbol],
      PricePoint(at: now, price: nextPrice),
    ];
  }

  return state.copyWith(
    prices: prices,
    priceHistory: history,
    lastPriceTickAt: now,
  );
}
