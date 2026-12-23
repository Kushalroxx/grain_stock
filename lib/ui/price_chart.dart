import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../domain/models.dart';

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
    final theme = Theme.of(context);
    return Semantics(
      label: 'Session price chart',
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: 220,
            child: CustomPaint(
              painter: _ChartPainter(
                points: points,
                lineColor: lineColor,
                gridColor: theme.colorScheme.outlineVariant,
                textColor: theme.colorScheme.onSurfaceVariant,
                textStyle:
                    theme.textTheme.labelSmall ?? const TextStyle(fontSize: 11),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              mainAxisAlignment: .spaceBetween,
              children: [
                Text(
                  'Session start',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  'Latest',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChartPainter extends CustomPainter {
  final List<PricePoint> points;
  final Color lineColor;
  final Color gridColor;
  final Color textColor;
  final TextStyle textStyle;

  _ChartPainter({
    required this.points,
    required this.lineColor,
    required this.gridColor,
    required this.textColor,
    required this.textStyle,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    const left = 44.0;
    const right = 10.0;
    const top = 12.0;
    const bottom = 10.0;
    final plotWidth = math.max(1.0, size.width - left - right);
    final plotHeight = math.max(1.0, size.height - top - bottom);
    final plotLeft = left;
    final plotRight = left + plotWidth;
    final plotTop = top;
    final plotBottom = top + plotHeight;

    var minPrice = points.first.price;
    var maxPrice = points.first.price;
    for (final point in points) {
      if (point.price < minPrice) minPrice = point.price;
      if (point.price > maxPrice) maxPrice = point.price;
    }
    final range = maxPrice == minPrice ? 1 : maxPrice - minPrice;
    final paddedMin = minPrice - range * 0.12;
    final paddedMax = maxPrice + range * 0.12;
    final paddedRange = paddedMax - paddedMin;

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (var i = 0; i <= 3; i++) {
      final y = plotTop + plotHeight * (i / 3);
      canvas.drawLine(Offset(plotLeft, y), Offset(plotRight, y), gridPaint);
    }

    _paintLabel(canvas, '$maxPrice', Offset(4, plotTop + 2));
    _paintLabel(canvas, '$minPrice', Offset(4, plotBottom - 16));

    final firstAt = points.first.at.millisecondsSinceEpoch;
    final lastAt = points.last.at.millisecondsSinceEpoch;
    final timeSpan = lastAt - firstAt;

    Offset pointOffset(PricePoint point, int index) {
      final double x;
      if (points.length == 1 || timeSpan <= 0) {
        x = plotLeft + plotWidth / 2;
      } else {
        final fraction = (point.at.millisecondsSinceEpoch - firstAt) / timeSpan;
        x = plotLeft + plotWidth * fraction.clamp(0.0, 1.0);
      }
      final fractionY = (point.price - paddedMin) / paddedRange;
      final y = plotBottom - plotHeight * fractionY.clamp(0.0, 1.0);
      return Offset(x, y);
    }

    final offsets = <Offset>[
      for (var i = 0; i < points.length; i++) pointOffset(points[i], i),
    ];

    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    if (offsets.length > 1) {
      final fillPath = Path()..moveTo(offsets.first.dx, plotBottom);
      for (final offset in offsets) {
        fillPath.lineTo(offset.dx, offset.dy);
      }
      fillPath.lineTo(offsets.last.dx, plotBottom);
      fillPath.close();
      canvas.drawPath(
        fillPath,
        Paint()..color = lineColor.withValues(alpha: 0.12),
      );

      final linePath = Path()..moveTo(offsets.first.dx, offsets.first.dy);
      for (var i = 1; i < offsets.length; i++) {
        linePath.lineTo(offsets[i].dx, offsets[i].dy);
      }
      canvas.drawPath(linePath, linePaint);
    }

    final last = offsets.last;
    canvas.drawCircle(last, 4.5, Paint()..color = lineColor);
    canvas.drawCircle(last, 2, Paint()..color = Colors.white);
  }

  void _paintLabel(Canvas canvas, String text, Offset offset) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: textStyle.copyWith(color: textColor),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _ChartPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.gridColor != gridColor ||
        oldDelegate.textColor != textColor;
  }
}
