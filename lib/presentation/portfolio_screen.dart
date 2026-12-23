import 'package:material_ui/material_ui.dart';

import '../domain/grain.dart';
import '../state/grain_store.dart';
import 'shared_widgets.dart';

class PortfolioScreen extends StatelessWidget {
  const PortfolioScreen({
    required this.store,
    required this.onOpenGrain,
    super.key,
  });

  final GrainStore store;
  final ValueChanged<Grain> onOpenGrain;

  @override
  Widget build(BuildContext context) {
    final entries = store.holdings.entries.toList()
      ..sort(
        (a, b) => (b.value.units * store.currentPrice(b.key)).compareTo(
          a.value.units * store.currentPrice(a.key),
        ),
      );
    return ListView(
      padding: pagePadding,
      children: [
        const SizedBox(height: 8),
        const Text(
          'Portfolio',
          style: TextStyle(
            color: inkColor,
            fontSize: 26,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Track your units, cost basis and simulated performance.',
          style: TextStyle(color: mutedColor),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: MetricTile(
                label: 'Market value',
                value: formatGc(store.marketValue),
                icon: Icons.pie_chart_outline,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: MetricTile(
                label: 'Cost basis',
                value: formatGc(store.costBasis),
                icon: Icons.receipt_long_outlined,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: MetricTile(
                label: 'Unrealized P/L',
                value: formatGc(store.unrealizedProfitLoss),
                valueColor: pnlColor(store.unrealizedProfitLoss),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: MetricTile(
                label: 'Realized P/L',
                value: formatGc(store.realizedProfitLoss),
                valueColor: pnlColor(store.realizedProfitLoss),
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        const SectionHeading('Portfolio allocation'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(17),
            child: entries.isEmpty
                ? const Text(
                    'Your allocation will appear here after your first grain purchase.',
                    style: TextStyle(color: mutedColor, height: 1.4),
                  )
                : Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: SizedBox(
                          height: 11,
                          child: Row(
                            children: [
                              for (
                                var index = 0;
                                index < entries.length;
                                index++
                              )
                                Expanded(
                                  flex:
                                      (entries[index].value.units *
                                              store.currentPrice(
                                                entries[index].key,
                                              ) *
                                              1000 /
                                              store.marketValue)
                                          .round()
                                          .clamp(1, 1000),
                                  child: ColoredBox(
                                    color:
                                        _allocationColors[index %
                                            _allocationColors.length],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),
                      for (var index = 0; index < entries.length; index++)
                        _AllocationRow(
                          grain: Grain.byId(entries[index].key),
                          value:
                              entries[index].value.units *
                              store.currentPrice(entries[index].key),
                          marketValue: store.marketValue,
                          color:
                              _allocationColors[index %
                                  _allocationColors.length],
                        ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 20),
        const SectionHeading('Your holdings'),
        if (entries.isEmpty)
          const EmptyState(
            icon: Icons.inventory_2_outlined,
            title: 'No holdings yet',
            message: 'Explore the grain market and buy your first units to see your portfolio here.',
          )
        else
          ...entries.map((entry) {
            final grain = Grain.byId(entry.key);
            final holding = entry.value;
            final price = store.currentPrice(grain.id);
            final marketValue = holding.units * price;
            final costBasis = holding.units * holding.averageBuyPrice;
            final pnl = marketValue - costBasis;
            return Padding(
              padding: const EdgeInsets.only(bottom: 11),
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => onOpenGrain(grain),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            GrainAvatar(grain: grain, size: 44),
                            const SizedBox(width: 11),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    grain.name,
                                    style: const TextStyle(
                                      color: inkColor,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    '${holding.units} units · ${grain.symbol}',
                                    style: const TextStyle(
                                      color: mutedColor,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  formatGc(marketValue),
                                  style: const TextStyle(
                                    color: inkColor,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '${pnl >= 0 ? '+' : ''}${formatGc(pnl)}',
                                  style: TextStyle(
                                    color: pnlColor(pnl),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 14),
                          child: Divider(height: 1, color: Color(0xFFE9EEE9)),
                        ),
                        Row(
                          children: [
                            _HoldingMetric(
                              label: 'Avg. buy',
                              value: formatGc(holding.averageBuyPrice),
                            ),
                            _HoldingMetric(
                              label: 'Market price',
                              value: formatGc(price),
                            ),
                            _HoldingMetric(
                              label: 'Cost basis',
                              value: formatGc(costBasis),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        const SizedBox(height: 14),
        const Text(
          'Realized P/L is locked in from completed sales. Unrealized P/L reflects current demo prices.',
          textAlign: TextAlign.center,
          style: TextStyle(color: mutedColor, fontSize: 11, height: 1.4),
        ),
      ],
    );
  }
}

const _allocationColors = [
  Color(0xFF176B43),
  Color(0xFF62A178),
  Color(0xFF9DC8A7),
  Color(0xFFB78845),
  Color(0xFF507A89),
  Color(0xFF879761),
];

class _AllocationRow extends StatelessWidget {
  const _AllocationRow({
    required this.grain,
    required this.value,
    required this.marketValue,
    required this.color,
  });

  final Grain grain;
  final double value;
  final double marketValue;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(grain.name, style: const TextStyle(color: inkColor)),
        ),
        Text(
          '${(value / marketValue * 100).toStringAsFixed(1)}%',
          style: const TextStyle(color: mutedColor, fontSize: 12),
        ),
        const SizedBox(width: 12),
        Text(
          formatGc(value),
          style: const TextStyle(color: inkColor, fontWeight: FontWeight.w600),
        ),
      ],
    ),
  );
}

class _HoldingMetric extends StatelessWidget {
  const _HoldingMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: mutedColor, fontSize: 10)),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: const TextStyle(
              color: inkColor,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
}
