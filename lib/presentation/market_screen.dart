import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../domain/grain.dart';
import '../state/grain_store.dart';
import 'shared_widgets.dart';
import 'transaction_flows.dart';

class MarketScreen extends StatefulWidget {
  const MarketScreen({
    required this.store,
    required this.onOpenGrain,
    super.key,
  });

  final GrainStore store;
  final ValueChanged<Grain> onOpenGrain;

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  GrainSort _sort = GrainSort.name;
  bool _ascending = true;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final grains = Grain.all
        .where(
          (grain) =>
              grain.name.toLowerCase().contains(_query) ||
              grain.symbol.toLowerCase().contains(_query),
        )
        .toList();
    grains.sort((a, b) {
      final comparison = switch (_sort) {
        GrainSort.name => a.name.compareTo(b.name),
        GrainSort.price =>
          widget.store
              .currentPrice(a.id)
              .compareTo(widget.store.currentPrice(b.id)),
        GrainSort.change =>
          widget.store
              .changePercent(a.id)
              .compareTo(widget.store.changePercent(b.id)),
      };
      return _ascending ? comparison : -comparison;
    });

    return ListView(
      padding: pagePadding,
      children: [
        const SizedBox(height: 8),
        const Text(
          'Grain market',
          style: TextStyle(
            color: inkColor,
            fontSize: 26,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Explore simulated commodity prices and market movement.',
          style: TextStyle(color: mutedColor),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _searchController,
                onChanged: (value) =>
                    setState(() => _query = value.trim().toLowerCase()),
                decoration: const InputDecoration(
                  hintText: 'Search name or symbol',
                  prefixIcon: Icon(Icons.search),
                  isDense: true,
                ),
              ),
            ),
            const SizedBox(width: 8),
            PopupMenuButton<GrainSort>(
              tooltip: 'Sort market',
              initialValue: _sort,
              onSelected: (value) => setState(() => _sort = value),
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: GrainSort.name,
                  child: Text('Sort by name'),
                ),
                PopupMenuItem(
                  value: GrainSort.price,
                  child: Text('Sort by price'),
                ),
                PopupMenuItem(
                  value: GrainSort.change,
                  child: Text('Sort by change'),
                ),
              ],
              child: Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE9EEE9)),
                ),
                child: const Icon(Icons.sort),
              ),
            ),
            IconButton(
              tooltip: _ascending ? 'Ascending order' : 'Descending order',
              onPressed: () => setState(() => _ascending = !_ascending),
              icon: Icon(
                _ascending ? Icons.arrow_upward : Icons.arrow_downward,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          '${grains.length} grains · prices update about every 5 seconds',
          style: const TextStyle(color: mutedColor, fontSize: 12),
        ),
        const SizedBox(height: 10),
        if (grains.isEmpty)
          const EmptyState(
            icon: Icons.search_off,
            title: 'No grains found',
            message: 'Try another grain name or ticker symbol.',
          )
        else
          ...grains.map(
            (grain) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _MarketGrainCard(
                grain: grain,
                store: widget.store,
                onTap: () => widget.onOpenGrain(grain),
              ),
            ),
          ),
        const SizedBox(height: 10),
        const Text(
          'Prices are generated for this demo only and do not represent live markets.',
          textAlign: TextAlign.center,
          style: TextStyle(color: mutedColor, fontSize: 11),
        ),
      ],
    );
  }
}

class _MarketGrainCard extends StatelessWidget {
  const _MarketGrainCard({
    required this.grain,
    required this.store,
    required this.onTap,
  });

  final Grain grain;
  final GrainStore store;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Row(
          children: [
            GrainAvatar(grain: grain, size: 46),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    grain.name,
                    style: const TextStyle(
                      color: inkColor,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    grain.symbol,
                    style: const TextStyle(color: mutedColor, fontSize: 11),
                  ),
                  if (store.holdings[grain.id] case final holding?)
                    Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Text(
                        '${holding.units} units owned',
                        style: const TextStyle(color: greenColor, fontSize: 11),
                      ),
                    ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  formatGc(store.currentPrice(grain.id)),
                  style: const TextStyle(
                    color: inkColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                PriceChange(store.changePercent(grain.id)),
              ],
            ),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right, color: mutedColor, size: 19),
          ],
        ),
      ),
    ),
  );
}

class GrainDetailScreen extends StatelessWidget {
  const GrainDetailScreen({
    required this.store,
    required this.grain,
    super.key,
  });

  final GrainStore store;
  final Grain grain;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: store,
    builder: (context, _) {
      final holding = store.holdings[grain.id];
      final price = store.currentPrice(grain.id);
      return Scaffold(
        appBar: AppBar(title: Text(grain.name)),
        body: AppBackdrop(
          child: ListView(
            padding: pagePadding,
            children: [
              Row(
                children: [
                  GrainAvatar(grain: grain, size: 58),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          grain.name,
                          style: const TextStyle(
                            color: inkColor,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          grain.symbol,
                          style: const TextStyle(color: mutedColor),
                        ),
                      ],
                    ),
                  ),
                  PriceChange(store.changePercent(grain.id)),
                ],
              ),
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(19),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'CURRENT DEMO PRICE',
                        style: TextStyle(
                          color: mutedColor,
                          fontSize: 11,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        formatGc(price),
                        style: const TextStyle(
                          color: inkColor,
                          fontSize: 29,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Recorded demo prices',
                        style: TextStyle(
                          color: inkColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      GrainPriceChart(
                        points: store.priceHistory[grain.id]!.toList(),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${store.priceHistory[grain.id]!.length} recorded price ${store.priceHistory[grain.id]!.length == 1 ? 'point' : 'points'}',
                        style: const TextStyle(color: mutedColor, fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              if (holding != null)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Your holding',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: inkColor,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _DetailMetric(
                          label: 'Units owned',
                          value: '${holding.units}',
                        ),
                        _DetailMetric(
                          label: 'Average buy price',
                          value: formatGc(holding.averageBuyPrice),
                        ),
                        _DetailMetric(
                          label: 'Market value',
                          value: formatGc(holding.units * price),
                        ),
                        _DetailMetric(
                          label: 'Unrealized P/L',
                          value: formatGc(
                            (price - holding.averageBuyPrice) * holding.units,
                          ),
                          valueColor: pnlColor(
                            (price - holding.averageBuyPrice) * holding.units,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(18),
                    child: Text(
                      'You do not own this grain yet. Choose Buy to start a demo holding.',
                      style: TextStyle(color: mutedColor, height: 1.4),
                    ),
                  ),
                ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () =>
                          showTradeFlow(context, store, grain, selling: true),
                      icon: const Icon(Icons.south_west),
                      label: const Text('Sell'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(50),
                        foregroundColor: inkColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () =>
                          showTradeFlow(context, store, grain, selling: false),
                      icon: const Icon(Icons.north_east),
                      label: const Text('Buy'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(50),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

class GrainPriceChart extends StatelessWidget {
  const GrainPriceChart({required this.points, super.key});

  final List<PricePoint> points;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 150,
    width: double.infinity,
    child: CustomPaint(painter: _PriceChartPainter(points)),
  );
}

class _PriceChartPainter extends CustomPainter {
  const _PriceChartPainter(this.points);

  final List<PricePoint> points;

  @override
  void paint(Canvas canvas, Size size) {
    const horizontalInset = 5.0;
    const verticalInset = 10.0;
    final chartRect = Rect.fromLTRB(
      horizontalInset,
      verticalInset,
      size.width - horizontalInset,
      size.height - verticalInset,
    );
    final grid = Paint()
      ..color = const Color(0xFFE9EEE9)
      ..strokeWidth = 1;
    for (var i = 0; i < 4; i++) {
      final y = chartRect.top + chartRect.height * i / 3;
      canvas.drawLine(
        Offset(chartRect.left, y),
        Offset(chartRect.right, y),
        grid,
      );
    }
    if (points.isEmpty) return;
    final values = points.map((point) => point.price).toList();
    final minPrice = values.reduce(math.min);
    final maxPrice = values.reduce(math.max);
    final spread = math.max(maxPrice - minPrice, 0.1);
    final path = Path();
    for (var index = 0; index < points.length; index++) {
      final x = points.length == 1
          ? chartRect.center.dx
          : chartRect.left + chartRect.width * index / (points.length - 1);
      final y =
          chartRect.bottom -
          ((points[index].price - minPrice) / spread) * chartRect.height;
      if (index == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    final fillPath = Path.from(path)
      ..lineTo(chartRect.right, chartRect.bottom)
      ..lineTo(chartRect.left, chartRect.bottom)
      ..close();
    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0x33176B43), Color(0x00176B43)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(chartRect),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = greenColor
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    final last = points.last;
    final lastY =
        chartRect.bottom -
        ((last.price - minPrice) / spread) * chartRect.height;
    canvas.drawCircle(
      Offset(chartRect.right, lastY),
      4,
      Paint()..color = greenColor,
    );
  }

  @override
  bool shouldRepaint(covariant _PriceChartPainter oldDelegate) =>
      !identical(points, oldDelegate.points);
}

class _DetailMetric extends StatelessWidget {
  const _DetailMetric({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        Expanded(
          child: Text(label, style: const TextStyle(color: mutedColor)),
        ),
        Text(
          value,
          style: TextStyle(
            color: valueColor ?? inkColor,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}
