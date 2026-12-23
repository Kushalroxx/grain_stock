import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../domain/formatting.dart';
import '../domain/portfolio.dart';
import 'trade_dialog.dart';
import 'widgets.dart';

class PortfolioScreen extends StatelessWidget {
  final GrainStockController controller;
  final ValueChanged<String> onOpenGrain;
  final VoidCallback onGoToMarket;

  const PortfolioScreen({
    super.key,
    required this.controller,
    required this.onOpenGrain,
    required this.onGoToMarket,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final summary = summarizePortfolio(controller.state);

    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1040),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: .stretch,
              children: [
                Text(
                  'Portfolio',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Track what you own and how your simulated trades are doing.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: .start,
                      children: [
                        Text(
                          'Total account value',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${formatGc(summary.totalAccountValue)} GC',
                          key: const ValueKey('portfolio-account-value'),
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Wallet balance + market value of holdings. This is not profit.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth < 48) {
                      return const SizedBox.shrink();
                    }
                    final narrow = constraints.maxWidth < 720;
                    final width = narrow
                        ? (constraints.maxWidth - 12) / 2
                        : (constraints.maxWidth - 36) / 4;
                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        SizedBox(
                          width: width,
                          child: MetricCard(
                            label: 'Wallet balance',
                            value: '${formatGc(summary.wallet)} GC',
                          ),
                        ),
                        SizedBox(
                          width: width,
                          child: MetricCard(
                            label: 'Holdings market value',
                            value: '${formatGc(summary.totalMarketValue)} GC',
                          ),
                        ),
                        SizedBox(
                          width: width,
                          child: MetricCard(
                            label: 'Realized P/L',
                            value: formatSignedGc(summary.realizedPl),
                            valueColor: pnlColor(context, summary.realizedPl),
                            subtitle: 'From completed sales',
                          ),
                        ),
                        SizedBox(
                          width: width,
                          child: MetricCard(
                            label: 'Unrealized P/L',
                            value: formatSignedGc(summary.unrealizedPl),
                            valueColor: pnlColor(context, summary.unrealizedPl),
                            subtitle: 'On holdings you still own',
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Text(
                      'Holdings',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${summary.holdings.length}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (summary.holdings.isEmpty)
                  EmptyStateCard(
                    icon: Icons.inventory_2_outlined,
                    title: 'No holdings yet',
                    message:
                        'Go to the Market and buy grain with your GC. '
                        'Your holdings, allocation and profit or loss will appear here.',
                    action: FilledButton(
                      onPressed: onGoToMarket,
                      child: const Text('Go to Market'),
                    ),
                  )
                else
                  ...summary.holdings.map((view) {
                    final holding = view.holding;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Card(
                        key: ValueKey('holding-${view.grain.symbol}'),
                        margin: EdgeInsets.zero,
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => onOpenGrain(view.grain.symbol),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: .stretch,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: .start,
                                        children: [
                                          Text(
                                            view.grain.name,
                                            style: theme.textTheme.titleMedium
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${view.grain.symbol} · '
                                            '${holding.units} '
                                            '${holding.units == 1 ? 'unit' : 'units'} · '
                                            '${formatGc(view.currentPrice)} GC each',
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                                  color: theme
                                                      .colorScheme
                                                      .onSurfaceVariant,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    OutlinedButton(
                                      onPressed: () => showTradeDialog(
                                        context: context,
                                        controller: controller,
                                        side: .sell,
                                        symbol: view.grain.symbol,
                                      ),
                                      child: const Text('Sell'),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 20,
                                  runSpacing: 8,
                                  children: [
                                    _HoldingStat(
                                      label: 'Average buy price',
                                      value:
                                          '${formatGc(holding.averageBuyPrice)} GC',
                                    ),
                                    _HoldingStat(
                                      label: 'Market value',
                                      value: '${formatGc(view.marketValue)} GC',
                                    ),
                                    _HoldingStat(
                                      label: 'Cost basis',
                                      value: '${formatGc(view.costBasis)} GC',
                                    ),
                                    _HoldingStat(
                                      label: 'Unrealized P/L',
                                      value: formatSignedGc(view.unrealizedPl),
                                      color: pnlColor(
                                        context,
                                        view.unrealizedPl,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Text(
                                      'Allocation',
                                      style: theme.textTheme.labelMedium
                                          ?.copyWith(
                                            color: theme
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      '${(view.allocation * 100).toStringAsFixed(1)}% of account',
                                      style: theme.textTheme.labelMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    minHeight: 7,
                                    value: view.allocation.clamp(0.0, 1.0),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HoldingStat extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;

  const _HoldingStat({required this.label, required this.value, this.color});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: .start,
      mainAxisSize: .min,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}
