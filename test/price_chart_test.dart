import 'package:flutter_test/flutter_test.dart';
import 'package:grain_stock/domain/models.dart';
import 'package:grain_stock/ui/price_chart.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final start = DateTime(2026, 12, 24, 10);

  test('price ticks become newest-first OHLC candles without fake volume', () {
    final candles = candlesFromPricePoints([
      PricePoint(at: start.add(const Duration(seconds: 10)), price: 125),
      PricePoint(at: start, price: 120),
      PricePoint(at: start.add(const Duration(seconds: 5)), price: 130),
    ]);

    expect(candles, hasLength(3));
    expect(candles.first.date, start.add(const Duration(seconds: 10)));
    expect(candles.first.open, 130);
    expect(candles.first.high, 130);
    expect(candles.first.low, 125);
    expect(candles.first.close, 125);
    expect(candles.first.isBull, isFalse);
    expect(candles.first.volume, 0);

    expect(candles[1].open, 120);
    expect(candles[1].high, 130);
    expect(candles[1].low, 120);
    expect(candles[1].close, 130);
    expect(candles[1].isBull, isTrue);

    expect(candles.last.open, 120);
    expect(candles.last.high, 120);
    expect(candles.last.low, 120);
    expect(candles.last.close, 120);
  });

  test('empty price history does not create candles', () {
    expect(candlesFromPricePoints(const []), isEmpty);
  });

  test('mini charts preserve OHLC ranges while limiting candle count', () {
    final prices = [10, 12, 8, 13, 9, 15, 7, 10, 5, 11, 6];
    final points = [
      for (var i = 0; i < prices.length; i++)
        PricePoint(
          at: start.add(Duration(seconds: i * 5)),
          price: prices[i],
        ),
    ];

    final candles = candlesFromPricePoints(points, maxCandles: 4);

    expect(candles, hasLength(4));
    expect(candles.first.close, 6);
    expect(candles.first.low, 5);
    expect(candles[1].high, 15);
    expect(candles.last.open, 10);
    expect(candles.last.close, 8);
  });

  testWidgets('one recorded price shows a doji until another tick arrives', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SessionPriceChart(
            points: [PricePoint(at: start, price: 120)],
            lineColor: Colors.amber,
          ),
        ),
      ),
    );

    expect(
      find.text('Waiting for another recorded price tick.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
