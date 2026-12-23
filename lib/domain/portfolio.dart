import 'catalog.dart';
import 'models.dart';

class HoldingView {
  final Grain grain;
  final Holding holding;
  final int currentPrice;
  final int marketValue;
  final double costBasis;
  final double unrealizedPl;

  /// Fraction of total account value (0..1).
  final double allocation;

  const HoldingView({
    required this.grain,
    required this.holding,
    required this.currentPrice,
    required this.marketValue,
    required this.costBasis,
    required this.unrealizedPl,
    required this.allocation,
  });
}

class PortfolioSummary {
  final int wallet;
  final int totalMarketValue;
  final int totalAccountValue;
  final double totalCostBasis;
  final double realizedPl;
  final double unrealizedPl;
  final List<HoldingView> holdings;

  const PortfolioSummary({
    required this.wallet,
    required this.totalMarketValue,
    required this.totalAccountValue,
    required this.totalCostBasis,
    required this.realizedPl,
    required this.unrealizedPl,
    required this.holdings,
  });
}

PortfolioSummary summarizePortfolio(AppState state) {
  final accountValue = state.totalAccountValue;
  final rows = <HoldingView>[];

  for (final grain in grains) {
    final holding = state.holdings[grain.symbol];
    if (holding == null || holding.units <= 0) continue;
    final price = state.prices[grain.symbol] ?? grain.startingPrice;
    final marketValue = holding.marketValue(price);
    final costBasis = holding.costBasis;
    rows.add(
      HoldingView(
        grain: grain,
        holding: holding,
        currentPrice: price,
        marketValue: marketValue,
        costBasis: costBasis,
        unrealizedPl: marketValue - costBasis,
        allocation: accountValue == 0 ? 0 : marketValue / accountValue,
      ),
    );
  }

  return PortfolioSummary(
    wallet: state.wallet,
    totalMarketValue: state.totalMarketValue,
    totalAccountValue: accountValue,
    totalCostBasis: state.totalCostBasis,
    realizedPl: state.realizedPl,
    unrealizedPl: state.unrealizedPl,
    holdings: rows,
  );
}
