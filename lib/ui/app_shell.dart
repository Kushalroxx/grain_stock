import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../domain/formatting.dart';
import 'grain_detail_screen.dart';
import 'market_screen.dart';
import 'portfolio_screen.dart';
import 'reset_screen.dart';
import 'wallet_screen.dart';
import 'widgets.dart';

class AppShell extends StatefulWidget {
  final GrainStockController controller;

  const AppShell({super.key, required this.controller});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> with WidgetsBindingObserver {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.controller.start();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    widget.controller.setAppActive(state == AppLifecycleState.resumed);
  }

  void _openGrain(String symbol) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            GrainDetailScreen(controller: widget.controller, symbol: symbol),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final state = widget.controller.state;
        final wide = MediaQuery.sizeOf(context).width >= 800;

        final content = IndexedStack(
          index: _selectedIndex,
          children: [
            MarketScreen(
              key: const PageStorageKey('market'),
              controller: widget.controller,
              onOpenGrain: _openGrain,
            ),
            PortfolioScreen(
              key: const PageStorageKey('portfolio'),
              controller: widget.controller,
              onOpenGrain: _openGrain,
              onGoToMarket: () => setState(() => _selectedIndex = 0),
            ),
            WalletScreen(
              key: const PageStorageKey('wallet'),
              controller: widget.controller,
            ),
            ResetScreen(
              key: const PageStorageKey('reset'),
              controller: widget.controller,
            ),
          ],
        );

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'GrainStock',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${formatGc(state.wallet)} GC',
                      key: const ValueKey('appbar-wallet'),
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: wide
              ? Row(
                  children: [
                    NavigationRail(
                      selectedIndex: _selectedIndex,
                      onDestinationSelected: (index) =>
                          setState(() => _selectedIndex = index),
                      labelType: NavigationRailLabelType.all,
                      destinations: const [
                        NavigationRailDestination(
                          icon: Icon(Icons.storefront_outlined),
                          selectedIcon: Icon(Icons.storefront),
                          label: Text('Market'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.pie_chart_outline),
                          selectedIcon: Icon(Icons.pie_chart),
                          label: Text('Portfolio'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.account_balance_wallet_outlined),
                          selectedIcon: Icon(Icons.account_balance_wallet),
                          label: Text('Wallet'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.restart_alt),
                          label: Text('Reset'),
                        ),
                      ],
                    ),
                    const VerticalDivider(width: 1, thickness: 1),
                    Expanded(
                      child: Column(
                        children: [
                          const DemoNoticeBanner(),
                          Expanded(child: content),
                        ],
                      ),
                    ),
                  ],
                )
              : Column(
                  children: [
                    const DemoNoticeBanner(),
                    Expanded(child: content),
                  ],
                ),
          bottomNavigationBar: wide
              ? null
              : NavigationBar(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (index) =>
                      setState(() => _selectedIndex = index),
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.storefront_outlined),
                      selectedIcon: Icon(Icons.storefront),
                      label: 'Market',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.pie_chart_outline),
                      selectedIcon: Icon(Icons.pie_chart),
                      label: 'Portfolio',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.account_balance_wallet_outlined),
                      selectedIcon: Icon(Icons.account_balance_wallet),
                      label: 'Wallet',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.restart_alt),
                      label: 'Reset',
                    ),
                  ],
                ),
        );
      },
    );
  }
}
