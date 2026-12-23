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
                label: 'Unrealized P\u2060/\u2060L',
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
                label: 'Realized P\u2060/\u2060L',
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
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(21),
      border: Border.all(color: const Color(0xFFE2EBED)),
      boxShadow: const [
        BoxShadow(
          color: Color(0x12344E4B),
          blurRadius: 22,
          offset: Offset(0, 8),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: const Color(0xFFEAF4EE),
                borderRadius: BorderRadius.circular(11),
              ),
              child: const Icon(
                Icons.account_balance_outlined,
                color: greenColor,
                size: 18,
              ),
            ),
            const SizedBox(width: 9),
            const Expanded(
              child: Text(
                'TOTAL ACCOUNT VALUE',
                style: TextStyle(
                  color: mutedColor,
                  fontSize: 11,
                  letterSpacing: .8,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF4EE),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'DEMO',
                style: TextStyle(
                  color: greenColor,
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: .7,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 15),
        Text(
          formatGc(totalValue),
          style: const TextStyle(
            color: inkColor,
            fontSize: 30,
            fontWeight: FontWeight.w800,
            letterSpacing: -.5,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Wallet balance + grain market value',
          style: TextStyle(color: mutedColor, fontSize: 12),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 15),
          child: Divider(height: 1, color: Color(0xFFE8EEF0)),
        ),
        Row(
          children: [
            const Icon(
              Icons.account_balance_wallet_outlined,
              color: greenColor,
              size: 18,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Wallet balance',
                style: const TextStyle(
                  color: mutedColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              formatGc(wallet),
              style: const TextStyle(
                color: inkColor,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
            const SizedBox(width: 10),
            TextButton(
              onPressed: onAdd,
              style: TextButton.styleFrom(
                foregroundColor: greenColor,
                backgroundColor: const Color(0xFFEAF4EE),
                padding: const EdgeInsets.symmetric(horizontal: 11),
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
