import 'package:material_ui/material_ui.dart';

import '../domain/grain.dart';
import '../state/grain_store.dart';
import 'dashboard_screen.dart';
import 'history_screen.dart';
import 'market_screen.dart';
import 'portfolio_screen.dart';
import 'shared_widgets.dart';
import 'transaction_flows.dart';

export 'dashboard_screen.dart';
export 'history_screen.dart';
export 'market_screen.dart';
export 'portfolio_screen.dart';

class GrainStockShell extends StatefulWidget {
  const GrainStockShell({required this.store, super.key});

  final GrainStore store;

  @override
  State<GrainStockShell> createState() => _GrainStockShellState();
}

class _GrainStockShellState extends State<GrainStockShell> {
  int _selectedIndex = 0;

  void _openGrain(Grain grain) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) =>
            GrainDetailScreen(store: widget.store, grain: grain),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final pages = [
      DashboardScreen(
        store: store,
        onOpenMarket: () => setState(() => _selectedIndex = 1),
        onOpenWallet: _openWallet,
        onOpenGrain: _openGrain,
        onOpenPortfolio: () => setState(() => _selectedIndex = 2),
        onOpenHistory: () => setState(() => _selectedIndex = 3),
      ),
      MarketScreen(store: store, onOpenGrain: _openGrain),
      PortfolioScreen(store: store, onOpenGrain: _openGrain),
      HistoryScreen(store: store),
    ];
    const titles = ['Overview', 'Grain market', 'Portfolio', 'Activity'];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          children: [
            const GrainStockLogo(size: 30),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Grain Stock',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: inkColor,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    titles[_selectedIndex],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 10, color: mutedColor),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: _openWallet,
            icon: const Icon(Icons.account_balance_wallet_outlined, size: 17),
            label: Text(
              '${formatCompact(store.walletBalance)} GC',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: _openSettings,
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: AppBackdrop(
        child: IndexedStack(index: _selectedIndex, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.space_dashboard_outlined),
            selectedIcon: Icon(Icons.space_dashboard),
            label: 'Home',
          ),
          NavigationDestination(icon: Icon(Icons.show_chart), label: 'Market'),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline),
            selectedIcon: Icon(Icons.pie_chart),
            label: 'Portfolio',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Activity',
          ),
        ],
      ),
    );
  }

  void _openWallet() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => WalletScreen(store: widget.store),
      ),
    );
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => SettingsScreen(store: widget.store),
      ),
    );
  }
}

class WalletScreen extends StatelessWidget {
  const WalletScreen({required this.store, super.key});

  final GrainStore store;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Demo wallet')),
    body: AppBackdrop(
      child: ListView(
        padding: pagePadding,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(22),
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
                          Icons.account_balance_wallet_outlined,
                          color: greenColor,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'AVAILABLE BALANCE',
                        style: TextStyle(
                          color: mutedColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: .7,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    formatGc(store.walletBalance),
                    style: const TextStyle(
                      color: inkColor,
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Virtual GrainCoin for simulated trades',
                    style: TextStyle(color: mutedColor, fontSize: 12),
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: () => showDepositFlow(context, store),
                    icon: const Icon(Icons.add),
                    label: const Text('Add demo coins'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'This wallet is for simulation only',
                    style: TextStyle(
                      color: inkColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Your deposit is pretend value only: ₹1 simulated deposit '
                    '= 1 GC. No real payment is made, and funds have no cash '
                    'value.',
                    style: TextStyle(color: mutedColor, height: 1.5),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Demo deposit limit: ${formatGc(GrainStore.maximumDeposit)} per entry.',
            style: const TextStyle(color: mutedColor),
          ),
        ],
      ),
    ),
  );
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({required this.store, super.key});

  final GrainStore store;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Settings')),
    body: AppBackdrop(
      child: ListView(
        padding: pagePadding,
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.info_outline, color: greenColor),
              title: const Text('About Grain Stock'),
              subtitle: const Text(
                'A virtual grain-trading simulation. No real money or investing.',
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.restart_alt, color: Color(0xFFCB4E45)),
              title: const Text('Reset application'),
              subtitle: const Text(
                'Clear your local wallet, holdings, prices and transaction history.',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                if (!await confirmReset(context) || !context.mounted) return;
                final error = await store.reset();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(error ?? 'Your demo account was reset.'),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}
