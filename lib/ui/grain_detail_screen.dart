import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../domain/catalog.dart';
import '../domain/formatting.dart';
import '../domain/models.dart';
import 'price_chart.dart';
import 'trade_dialog.dart';
import 'widgets.dart';

class GrainDetailScreen extends StatelessWidget {
  final GrainStockController controller;
  final String symbol;

  const GrainDetailScreen({
    super.key,
    required this.controller,
    required this.symbol,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final grain = grainBySymbol(symbol);
    if (grain == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Grain')),
        body: const Center(child: Text('That grain is not available.')),
      );
    }

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final state = controller.state;
        final price = state.prices[symbol] ?? grain.startingPrice;
        final change = price - grain.startingPrice;
        final changePercent = change / grain.startingPrice * 100;
        final holding = state.holdings[symbol];
        final points =
            state.priceHistory[symbol] ??
            [PricePoint(at: DateTime.now(), price: price)];
        final changeColor = change > 0
            ? Colors.green.shade700
            : change < 0
            ? theme.colorScheme.error
            : theme.colorScheme.onSurfaceVariant;
        final lineColor = change > 0
            ? Colors.green.shade700
            : change < 0
            ? theme.colorScheme.error
            : theme.colorScheme.primary;

        return Scaffold(
          appBar: AppBar(title: Text(grain.name)),
          body: Column(
            children: [
              const DemoNoticeBanner(),
              Expanded(
                child: SingleChildScrollView(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 900),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: .stretch,
                          children: [
                            Row(
                              crossAxisAlignment: .start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: .start,
                                    children: [
                                      Text(
                                        grain.symbol,
                                        style: theme.textTheme.labelLarge
                                            ?.copyWith(
                                              color: theme
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                              letterSpacing: 0.8,
                                            ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${formatGc(price)} GC',
                                        key: const ValueKey('detail-price'),
                                        style: theme.textTheme.displaySmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: .end,
                                  children: [
                                    Text(
                                      'Since start',
                                      style: theme.textTheme.labelMedium
                                          ?.copyWith(
                                            color: theme
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${formatSignedGc(change)} '
                                      '(${formatPercent(changePercent)})',
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                            color: changeColor,
                                          ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Start ${grain.startingPrice} GC',
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            color: theme
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Card(
                              margin: EdgeInsets.zero,
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: .stretch,
                                  children: [
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 4,
                                      alignment: .spaceBetween,
                                      crossAxisAlignment: .center,
                                      children: [
                                        Text(
                                          'Session price',
                                          style: theme.textTheme.titleMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                        Text(
                                          '${points.length} recorded '
                                          '${points.length == 1 ? 'point' : 'points'}',
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                                color: theme
                                                    .colorScheme
                                                    .onSurfaceVariant,
                                              ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    SessionPriceChart(
                                      points: points,
                                      lineColor: lineColor,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Only prices recorded in this demo session are shown.',
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            color: theme
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Card(
                              margin: EdgeInsets.zero,
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: .stretch,
                                  children: [
                                    Text(
                                      'Your holding',
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    const SizedBox(height: 12),
                                    if (holding == null || holding.units <= 0)
                                      Text(
                                        'You do not own any ${grain.name} yet.',
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              color: theme
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                            ),
                                      )
                                    else ...[
                                      _DetailRow(
                                        label: 'Units',
                                        value: '${holding.units}',
                                      ),
                                      _DetailRow(
                                        label: 'Average buy price',
                                        value:
                                            '${formatGc(holding.averageBuyPrice)} GC',
                                      ),
                                      _DetailRow(
                                        label: 'Market value',
                                        value:
                                            '${formatGc(holding.marketValue(price))} GC',
                                      ),
                                      _DetailRow(
                                        label: 'Cost basis',
                                        value:
                                            '${formatGc(holding.costBasis)} GC',
                                      ),
                                      _DetailRow(
                                        label: 'Unrealized P/L',
                                        value: formatSignedGc(
                                          holding.unrealizedPl(price),
                                        ),
                                        valueColor: pnlColor(
                                          context,
                                          holding.unrealizedPl(price),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: FilledButton.icon(
                                    key: const ValueKey('buy-button'),
                                    onPressed: () => showTradeDialog(
                                      context: context,
                                      controller: controller,
                                      side: .buy,
                                      symbol: symbol,
                                    ),
                                    icon: const Icon(Icons.add_shopping_cart),
                                    label: Text('Buy ${grain.name}'),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    key: const ValueKey('sell-button'),
                                    onPressed:
                                        holding == null || holding.units <= 0
                                        ? null
                                        : () => showTradeDialog(
                                            context: context,
                                            controller: controller,
                                            side: .sell,
                                            symbol: symbol,
                                          ),
                                    icon: const Icon(Icons.sell_outlined),
                                    label: Text('Sell ${grain.name}'),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _DetailRow({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
