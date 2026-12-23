import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../domain/catalog.dart';
import '../domain/formatting.dart';
import '../domain/models.dart';
import '../domain/portfolio.dart';
import 'market_screen.dart';
import 'theme.dart';
import 'widgets.dart';

class HomeScreen extends StatelessWidget {
  final GrainStockController controller;
  final VoidCallback onOpenMarket;
  final VoidCallback onOpenWallet;
  final VoidCallback onOpenSettings;
  final ValueChanged<String> onOpenGrain;

  const HomeScreen({
    super.key,
    required this.controller,
    required this.onOpenMarket,
    required this.onOpenWallet,
    required this.onOpenSettings,
    required this.onOpenGrain,
  });

  @override
  Widget build(BuildContext context) {
    final state = controller.state;
    final prefs = state.preferences;
    final summary = summarizePortfolio(state);
    final totalPl = summary.realizedPl + summary.unrealizedPl;

    final movers = [...grains];
    movers.sort((a, b) {
      final changeA = _changeOf(state, a).abs();
      final changeB = _changeOf(state, b).abs();
      final result = changeB.compareTo(changeA);
      if (result != 0) return result;
      return grains.indexOf(a).compareTo(grains.indexOf(b));
    });
    final topMovers = movers.take(3).toList();
    final recent = state.history.reversed.take(3).toList();

    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
            child: Column(
              crossAxisAlignment: .stretch,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Total account value',
                        style: TextStyle(color: muted, fontSize: 12),
                      ),
                    ),
                    TextButton(
                      onPressed: onOpenSettings,
                      style: TextButton.styleFrom(
                        foregroundColor: muted,
                        minimumSize: const Size(48, 44),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      child: const Text(
                        'Reset',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
                Text(
                  gcText(prefs.hideBalances, summary.totalAccountValue),
                  key: const ValueKey('home-account-value'),
                  style: const TextStyle(
                    color: ink,
                    fontSize: 34,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.8,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: .center,
                  children: [
                    Expanded(
                      child: _HomeStat(
                        label: 'Wallet balance',
                        value: gcText(prefs.hideBalances, summary.wallet),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _HomeStat(
                        label: 'Total profit/loss',
                        value: signedGcText(prefs.hideBalances, totalPl),
                        color: pnlColor(context, totalPl),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      key: const ValueKey('home-add-coins'),
                      onPressed: onOpenWallet,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                      ),
                      child: const Text('Add coins'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const SectionHeader('Top movers'),
                Row(
                  children: [
                    for (var i = 0; i < topMovers.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(
                        child: _MoverTile(
                          key: ValueKey('home-mover-${topMovers[i].symbol}'),
                          grain: topMovers[i],
                          price:
                              state.prices[topMovers[i].symbol] ??
                              topMovers[i].startingPrice,
                          change: _changeOf(state, topMovers[i]),
                          hideBalances: prefs.hideBalances,
                          onTap: () => onOpenGrain(topMovers[i].symbol),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 10),
                MarketContent(controller: controller, onOpenGrain: onOpenGrain),
                const SizedBox(height: 16),
                const SectionHeader('Your holdings'),
                if (summary.holdings.isEmpty)
                  _EmptyBlock(
                    title: 'No holdings yet',
                    message: prefs.showHelperText
                        ? 'Browse the Market to buy grain with your coins.'
                        : null,
                    action: OutlinedButton(
                      key: const ValueKey('home-go-to-market'),
                      onPressed: onOpenMarket,
                      child: const Text('Go to Market'),
                    ),
                  )
                else
                  for (var i = 0; i < summary.holdings.length; i++) ...[
                    if (i > 0) const Divider(height: 1),
                    _HomeHoldingRow(
                      key: ValueKey(
                        'home-holding-${summary.holdings[i].grain.symbol}',
                      ),
                      view: summary.holdings[i],
                      hideBalances: prefs.hideBalances,
                      onTap: () =>
                          onOpenGrain(summary.holdings[i].grain.symbol),
                    ),
                  ],
                const SizedBox(height: 18),
                const SectionHeader('Recent activity'),
                if (recent.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Text(
                      'No transactions yet',
                      style: TextStyle(color: muted, fontSize: 12, height: 1.4),
                    ),
                  )
                else
                  for (var i = 0; i < recent.length; i++) ...[
                    if (i > 0) const Divider(height: 1),
                    HistoryRow(
                      entry: recent[i],
                      hideBalances: prefs.hideBalances,
                      showHelperText: prefs.showHelperText,
                    ),
                  ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  static double _changeOf(AppState state, Grain grain) {
    final price = state.prices[grain.symbol] ?? grain.startingPrice;
    return (price - grain.startingPrice) / grain.startingPrice * 100;
  }
}

class _HomeStat extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;

  const _HomeStat({required this.label, required this.value, this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .start,
      mainAxisSize: .min,
      children: [
        Text(label, style: const TextStyle(color: muted, fontSize: 11)),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: .centerLeft,
          child: Text(
            value,
            style: TextStyle(
              color: color ?? ink,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _MoverTile extends StatelessWidget {
  final Grain grain;
  final int price;
  final double change;
  final bool hideBalances;
  final VoidCallback onTap;

  const _MoverTile({
    super.key,
    required this.grain,
    required this.price,
    required this.change,
    required this.hideBalances,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = change > 0
        ? gain
        : change < 0
        ? loss
        : muted;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: .start,
          mainAxisSize: .min,
          children: [
            Row(
              children: [
                GrainAvatar(grain: grain, size: 23),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    grain.name.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: ink,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              formatPercent(change),
              maxLines: 1,
              style: TextStyle(
                color: color,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              gcText(hideBalances, price),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: muted, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeHoldingRow extends StatelessWidget {
  final HoldingView view;
  final bool hideBalances;
  final VoidCallback onTap;

  const _HomeHoldingRow({
    super.key,
    required this.view,
    required this.hideBalances,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final pl = view.unrealizedPl;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            GrainAvatar(grain: view.grain, size: 34),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: .start,
                children: [
                  Text(
                    view.grain.name,
                    style: const TextStyle(
                      color: ink,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${view.holding.units} '
                    '${view.holding.units == 1 ? 'unit' : 'units'} · '
                    '${gcText(hideBalances, view.currentPrice)} each',
                    style: const TextStyle(color: muted, fontSize: 11),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: .end,
              children: [
                Text(
                  gcText(hideBalances, view.marketValue),
                  style: const TextStyle(
                    color: ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  signedGcText(hideBalances, pl),
                  style: TextStyle(
                    color: pnlColor(context, pl),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyBlock extends StatelessWidget {
  final String title;
  final String? message;
  final Widget? action;

  const _EmptyBlock({required this.title, this.message, this.action});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (message != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    message!,
                    style: const TextStyle(color: muted, fontSize: 12),
                  ),
                ],
              ],
            ),
          ),
          if (action != null) ...[const SizedBox(width: 10), action!],
        ],
      ),
    );
  }
}
