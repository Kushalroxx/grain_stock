import 'dart:math' as math;

import 'package:candlesticks/candlesticks.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/models.dart';
import 'theme.dart';

/// Converts recorded simulated price ticks into newest-first OHLC candles.
///
/// The first observation is a doji; each later candle spans the move from the
/// previous recorded price to the current one. No unrecorded prices or volume
/// are invented. [maxCandles] combines older ticks into fewer OHLC bars.
List<Candle> candlesFromPricePoints(
  List<PricePoint> points, {
  int? maxCandles,
}) {
  if (points.isEmpty) return const [];
  if (maxCandles != null && maxCandles <= 0) {
    throw ArgumentError.value(maxCandles, 'maxCandles', 'Must be positive.');
  }

  final orderedPoints = points.toList()..sort((a, b) => a.at.compareTo(b.at));
  final candles = <Candle>[];
  PricePoint? previous;

  for (final point in orderedPoints) {
    final open = (previous?.price ?? point.price).toDouble();
    final close = point.price.toDouble();
    candles.add(
      Candle(
        date: point.at,
        open: open,
        high: math.max(open, close),
        low: math.min(open, close),
        close: close,
        volume: 0,
      ),
    );
    previous = point;
  }

  final visibleCandles = maxCandles == null
      ? candles
      : _aggregateCandles(candles, maxCandles);
  return visibleCandles.reversed.toList(growable: false);
}

List<Candle> _aggregateCandles(List<Candle> candles, int maxCandles) {
  final chunkSize = (candles.length + maxCandles - 1) ~/ maxCandles;
  final grouped = <Candle>[];

  for (var start = 0; start < candles.length; start += chunkSize) {
    final end = math.min(start + chunkSize, candles.length);
    final group = candles.sublist(start, end);
    var high = group.first.high;
    var low = group.first.low;
    for (final candle in group.skip(1)) {
      high = math.max(high, candle.high);
      low = math.min(low, candle.low);
    }
    grouped.add(
      Candle(
        date: group.first.date,
        open: group.first.open,
        high: high,
        low: low,
        close: group.last.close,
        volume: 0,
      ),
    );
  }

  return grouped;
}

/// Draws only the price points recorded in the current demo session.
class SessionPriceChart extends StatelessWidget {
  final List<PricePoint> points;
  final Color lineColor;

  const SessionPriceChart({
    super.key,
    required this.points,
    required this.lineColor,
  });

  @override
  Widget build(BuildContext context) {
    final candles = candlesFromPricePoints(points);
    final chartStyle = CandleSticksStyle.dark(
      chartBackgroundColor: surface,
      gridLineColor: hairline,
      axisTextColor: muted,
      candleBullColor: gain,
      candleBearColor: loss,
      volumeBullColor: gain.withValues(alpha: 0.45),
      volumeBearColor: loss.withValues(alpha: 0.45),
      crosshairLineColor: muted,
      crosshairLabelBackgroundColor: surfaceRaised,
      crosshairLabelTextColor: ink,
      ohlcInfoTextColor: muted,
      ohlcInfoBullColor: gain,
      ohlcInfoBearColor: loss,
      priceIndicatorBullBackgroundColor: gain,
      priceIndicatorBearBackgroundColor: loss,
      priceIndicatorTextColor: background,
      scaleButtonActiveBackgroundColor: amber,
      scaleButtonActiveTextColor: background,
      scaleButtonInactiveBackgroundColor: surfaceRaised,
      scaleButtonInactiveTextColor: ink,
      loadingIndicatorColor: amber,
    );

    return Semantics(
      label: candles.length > 1
          ? 'Session candlestick chart'
          : 'Session candlestick chart waiting for another price tick',
      child: SizedBox(
        width: double.infinity,
        height: 250,
        child: candles.length > 1
            ? ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Candlesticks(candles: candles, style: chartStyle),
              )
            : _SingleCandleView(
                candle: candles.isEmpty ? null : candles.single,
                candleColor: lineColor,
              ),
      ),
    );
  }
}

class _SingleCandleView extends StatelessWidget {
  final Candle? candle;
  final Color candleColor;

  const _SingleCandleView({required this.candle, required this.candleColor});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(
          painter: _SingleCandlePainter(
            candleColor,
            showCandle: candle != null,
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              candle == null
                  ? 'Price history will appear here.'
                  : 'Waiting for another recorded price tick.',
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: muted),
            ),
          ),
        ),
      ],
    );
  }
}

class _SingleCandlePainter extends CustomPainter {
  final Color candleColor;
  final bool showCandle;

  const _SingleCandlePainter(this.candleColor, {required this.showCandle});

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = hairline
      ..strokeWidth = 1;
    for (var i = 0; i < 4; i++) {
      final y = size.height * (0.18 + i * 0.2);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    if (!showCandle) return;

    final x = size.width * 0.58;
    final centerY = size.height * 0.48;
    final candlePaint = Paint()
      ..color = candleColor
      ..strokeWidth = 2;
    canvas.drawLine(
      Offset(x, centerY - 16),
      Offset(x, centerY + 16),
      candlePaint,
    );
    canvas.drawLine(
      Offset(x - 6, centerY),
      Offset(x + 6, centerY),
      candlePaint..strokeWidth = 5,
    );
  }

  @override
  bool shouldRepaint(covariant _SingleCandlePainter oldDelegate) =>
      oldDelegate.candleColor != candleColor ||
      oldDelegate.showCandle != showCandle;
}
