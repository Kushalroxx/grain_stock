import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../domain/portfolio.dart';
import 'theme.dart';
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
    final state = controller.state;
    final prefs = state.preferences;
    final hide = prefs.hideBalances;
    final summary = summarizePortfolio(state);

    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: Padding(
            padding: pagePadding,
            child: Column(
              crossAxisAlignment: .stretch,
              children: [
                const Text(
                  'Portfolio',
                  style: TextStyle(
                    color: ink,
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                  ),
                ),
                if (prefs.showHelperText) ...[
                  const SizedBox(height: 4),
                  const Text(
                    'Track what you own and how your simulated trades are doing.',
                    style: TextStyle(color: muted, fontSize: 12, height: 1.4),
                  ),
                ],
                const SizedBox(height: 12),
                const Text(
                  'Total account value',
                  style: TextStyle(color: muted, fontSize: 12),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: .centerLeft,
                  child: Text(
                    gcText(hide, summary.totalAccountValue),
                    key: const ValueKey('portfolio-account-value'),
                    style: const TextStyle(
                      color: ink,
                      fontSize: 34,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.8,
                      height: 1.1,
                    ),
                  ),
                ),
                if (prefs.showHelperText) ...[
                  const SizedBox(height: 3),
                  const Text(
                    'Wallet balance + market value of holdings. This is not profit.',
                    style: TextStyle(color: muted, fontSize: 11),
                  ),
                ],
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: MetricCard(
                              label: 'Wallet balance',
                              value: gcText(hide, summary.wallet),
                            ),
                          ),
                          Expanded(
                            child: MetricCard(
                              label: 'Holdings market value',
                              value: gcText(hide, summary.totalMarketValue),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 1),
                      Row(
                        children: [
                          Expanded(
                            child: MetricCard(
                              label: 'Realized P/L',
                              value: signedGcText(hide, summary.realizedPl),
                              valueColor: pnlColor(context, summary.realizedPl),
                              subtitle: prefs.showHelperText
                                  ? 'From completed sales'
                                  : null,
                            ),
                          ),
                          Expanded(
                            child: MetricCard(
                              label: 'Unrealized P/L',
                              value: signedGcText(hide, summary.unrealizedPl),
                              valueColor: pnlColor(
                                context,
                                summary.unrealizedPl,
                              ),
                              subtitle: prefs.showHelperText
                                  ? 'On holdings you still own'
                                  : null,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    const Text(
                      'Holdings',
                      style: TextStyle(
                        color: ink,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${summary.holdings.length}',
                      style: const TextStyle(color: muted, fontSize: 13),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (summary.holdings.isEmpty)
                  EmptyStateCard(
                    icon: Icons.inventory_2_outlined,
                    title: 'No holdings yet',
                    message:
                        'Go to the Market and buy grain with your coins. '
                        'Your holdings, allocation and profit or loss will appear here.',
                    action: FilledButton(
                      onPressed: onGoToMarket,
                      child: const Text('Go to Market'),
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: surface,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      children: [
                        for (var i = 0; i < summary.holdings.length; i++) ...[
                          if (i > 0) const Divider(height: 1),
                          _HoldingPanel(
                            key: ValueKey(
                              'holding-${summary.holdings[i].grain.symbol}',
                            ),
                            view: summary.holdings[i],
                            hideBalances: hide,
                            onOpenGrain: onOpenGrain,
                          ),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HoldingPanel extends StatelessWidget {
  final HoldingView view;
  final bool hideBalances;
  final ValueChanged<String> onOpenGrain;

  const _HoldingPanel({
    super.key,
    required this.view,
    required this.hideBalances,
    required this.onOpenGrain,
  });

  @override
  Widget build(BuildContext context) {
    final holding = view.holding;
    return InkWell(
      onTap: () => onOpenGrain(view.grain.symbol),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          crossAxisAlignment: .stretch,
          children: [
            Row(
              children: [
                GrainAvatar(grain: view.grain, size: 38),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      Text(
                        view.grain.name,
                        style: const TextStyle(
                          color: ink,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${view.grain.symbol} · '
                        '${holding.units} '
                        '${holding.units == 1 ? 'unit' : 'units'} · '
                        '${gcText(hideBalances, view.currentPrice)} each',
                        style: const TextStyle(color: muted, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: muted, size: 20),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 22,
              runSpacing: 10,
              children: [
                _HoldingStat(
                  label: 'Average buy price',
                  value: gcText(hideBalances, holding.averageBuyPrice),
                ),
                _HoldingStat(
                  label: 'Market value',
                  value: gcText(hideBalances, view.marketValue),
                ),
                _HoldingStat(
                  label: 'Cost basis',
                  value: gcText(hideBalances, view.costBasis),
                ),
                _HoldingStat(
                  label: 'Unrealized P/L',
                  value: signedGcText(hideBalances, view.unrealizedPl),
                  color: pnlColor(context, view.unrealizedPl),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text(
                  'Allocation',
                  style: TextStyle(color: muted, fontSize: 12),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Align(
                    alignment: .centerRight,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: .centerRight,
                      child: Text(
                        '${(view.allocation * 100).toStringAsFixed(1)}% of account',
                        style: const TextStyle(
                          color: ink,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                minHeight: 6,
                value: view.allocation.clamp(0.0, 1.0),
              ),
            ),
          ],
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
    return Column(
      crossAxisAlignment: .start,
      mainAxisSize: .min,
      children: [
        Text(label, style: const TextStyle(color: muted, fontSize: 11)),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            color: color ?? ink,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
