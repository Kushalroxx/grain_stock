import 'package:material_ui/material_ui.dart';

import '../domain/grain.dart';
import '../state/grain_store.dart';
import 'shared_widgets.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    required this.store,
    required this.onOpenMarket,
    required this.onOpenWallet,
    required this.onOpenGrain,
    required this.onOpenPortfolio,
    required this.onOpenHistory,
    super.key,
  });

  final GrainStore store;
  final VoidCallback onOpenMarket;
  final VoidCallback onOpenWallet;
  final ValueChanged<Grain> onOpenGrain;
  final VoidCallback onOpenPortfolio;
  final VoidCallback onOpenHistory;

  @override
  Widget build(BuildContext context) {
    final holdingsCount = store.holdings.length;
    return ListView(
      padding: pagePadding,
      children: [
        const SizedBox(height: 8),
        const Text(
          'Good to see you',
          style: TextStyle(color: mutedColor, fontSize: 14),
        ),
        const SizedBox(height: 3),
        const Text(
          'Your grain desk',
          style: TextStyle(
            color: inkColor,
            fontSize: 26,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 18),
        _AccountCard(
          totalValue: store.accountValue,
          wallet: store.walletBalance,
          onAdd: onOpenWallet,
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: MetricTile(
                label: 'Market value',
                value: formatGc(store.marketValue),
                icon: Icons.stacked_line_chart,
                onTap: onOpenPortfolio,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: MetricTile(
                label: 'Unrealized P/L',
                value: formatGc(store.unrealizedProfitLoss),
                valueColor: pnlColor(store.unrealizedProfitLoss),
                icon: Icons.trending_up,
                onTap: onOpenPortfolio,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: MetricTile(
                label: 'Realized P/L',
                value: formatGc(store.realizedProfitLoss),
                valueColor: pnlColor(store.realizedProfitLoss),
                icon: Icons.check_circle_outline,
                onTap: onOpenHistory,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: MetricTile(
                label: 'Holdings',
                value: '$holdingsCount grains',
                subtitle:
                    '${store.holdings.values.fold<int>(0, (n, h) => n + h.units)} units owned',
                icon: Icons.inventory_2_outlined,
                onTap: onOpenPortfolio,
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Market watch',
                style: TextStyle(
                  color: inkColor,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TextButton(
              onPressed: onOpenMarket,
              child: const Text('All grains'),
            ),
          ],
        ),
        Card(
          child: Column(
            children: [
              for (final grain in Grain.all.take(4))
                _MarketPreviewRow(
                  grain: grain,
                  price: store.currentPrice(grain.id),
                  change: store.changePercent(grain.id),
                  onTap: () => onOpenGrain(grain),
                ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFEAF3EC),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, color: greenColor, size: 19),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Simulation only. GrainCoin has no real-world value. '
                  'Account value is not profit.',
                  style: TextStyle(
                    color: Color(0xFF345343),
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({
    required this.totalValue,
    required this.wallet,
    required this.onAdd,
  });

  final double totalValue;
  final double wallet;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      color: const Color(0xFF153C2B),
      borderRadius: BorderRadius.circular(23),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(
              Icons.account_balance_outlined,
              color: Colors.white70,
              size: 17,
            ),
            SizedBox(width: 7),
            Text(
              'TOTAL ACCOUNT VALUE',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 11,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          formatGc(totalValue),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 31,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Wallet balance + current grain market value',
          style: TextStyle(color: Colors.white70, fontSize: 12),
        ),
        const SizedBox(height: 20),
        Container(height: 1, color: Colors.white24),
        const SizedBox(height: 14),
        Row(
          children: [
            const Icon(
              Icons.account_balance_wallet_outlined,
              color: Colors.white70,
              size: 17,
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                'Wallet · ${formatGc(wallet)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            TextButton(
              onPressed: onAdd,
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.white.withValues(alpha: .13),
              ),
              child: const Text('Add coins'),
            ),
          ],
        ),
      ],
    ),
  );
}

class _MarketPreviewRow extends StatelessWidget {
  const _MarketPreviewRow({
    required this.grain,
    required this.price,
    required this.change,
    required this.onTap,
  });

  final Grain grain;
  final double price;
  final double change;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      child: Row(
        children: [
          GrainAvatar(grain: grain, size: 40),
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
                  grain.symbol,
                  style: const TextStyle(color: mutedColor, fontSize: 11),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatGc(price),
                style: const TextStyle(
                  color: inkColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${change >= 0 ? '+' : ''}${change.toStringAsFixed(2)}%',
                style: TextStyle(
                  color: pnlColor(change),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right, size: 19, color: mutedColor),
        ],
      ),
    ),
  );
}
