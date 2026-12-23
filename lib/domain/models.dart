import 'catalog.dart';

class PricePoint {
  final DateTime at;
  final int price;

  const PricePoint({required this.at, required this.price});

  Map<String, Object?> toJson() => {
    'at': at.millisecondsSinceEpoch,
    'price': price,
  };
}

class Holding {
  final int units;
  final double averageBuyPrice;

  const Holding({required this.units, required this.averageBuyPrice});

  double get costBasis => units * averageBuyPrice;

  int marketValue(int price) => units * price;

  double unrealizedPl(int price) => marketValue(price) - costBasis;

  Holding copyWith({int? units, double? averageBuyPrice}) {
    return Holding(
      units: units ?? this.units,
      averageBuyPrice: averageBuyPrice ?? this.averageBuyPrice,
    );
  }
}

enum HistoryType { deposit, buy, sell }

class HistoryEntry {
  final int id;
  final HistoryType type;
  final DateTime at;

  /// GC added for a deposit, or total GC for a buy/sell.
  final int amount;
  final String? symbol;
  final int? quantity;
  final int? unitPrice;
  final double? realizedPl;

  const HistoryEntry({
    required this.id,
    required this.type,
    required this.at,
    required this.amount,
    this.symbol,
    this.quantity,
    this.unitPrice,
    this.realizedPl,
  });

  const HistoryEntry.deposit({
    required this.id,
    required this.at,
    required this.amount,
  }) : type = HistoryType.deposit,
       symbol = null,
       quantity = null,
       unitPrice = null,
       realizedPl = null;

  const HistoryEntry.buy({
    required this.id,
    required this.at,
    required this.symbol,
    required this.quantity,
    required this.unitPrice,
    required this.amount,
  }) : type = HistoryType.buy,
       realizedPl = null;

  const HistoryEntry.sell({
    required this.id,
    required this.at,
    required this.symbol,
    required this.quantity,
    required this.unitPrice,
    required this.amount,
    required this.realizedPl,
  }) : type = HistoryType.sell;

  Map<String, Object?> toJson() => {
    'id': id,
    'type': type.name,
    'at': at.millisecondsSinceEpoch,
    'amount': amount,
    if (symbol != null) 'symbol': symbol,
    if (quantity != null) 'quantity': quantity,
    if (unitPrice != null) 'unitPrice': unitPrice,
    if (realizedPl != null) 'realizedPl': realizedPl,
  };
}

class AppPreferences {
  final bool hideBalances;
  final bool showSparklines;
  final bool showHelperText;
  final bool showDemoBanner;

  const AppPreferences({
    this.hideBalances = false,
    this.showSparklines = true,
    this.showHelperText = true,
    this.showDemoBanner = true,
  });

  AppPreferences copyWith({
    bool? hideBalances,
    bool? showSparklines,
    bool? showHelperText,
    bool? showDemoBanner,
  }) {
    return AppPreferences(
      hideBalances: hideBalances ?? this.hideBalances,
      showSparklines: showSparklines ?? this.showSparklines,
      showHelperText: showHelperText ?? this.showHelperText,
      showDemoBanner: showDemoBanner ?? this.showDemoBanner,
    );
  }
}

class AppState {
  final int wallet;
  final Map<String, Holding> holdings;
  final double realizedPl;
  final Map<String, int> prices;
  final Map<String, List<PricePoint>> priceHistory;
  final List<HistoryEntry> history;
  final int nextHistoryId;
  final DateTime lastPriceTickAt;
  final AppPreferences preferences;

  AppState({
    required this.wallet,
    required Map<String, Holding> holdings,
    required this.realizedPl,
    required Map<String, int> prices,
    required Map<String, List<PricePoint>> priceHistory,
    required List<HistoryEntry> history,
    required this.nextHistoryId,
    required this.lastPriceTickAt,
    this.preferences = const AppPreferences(),
  }) : holdings = Map<String, Holding>.unmodifiable(holdings),
       prices = Map<String, int>.unmodifiable(prices),
       priceHistory = Map<String, List<PricePoint>>.unmodifiable({
         for (final entry in priceHistory.entries)
           entry.key: List<PricePoint>.unmodifiable(entry.value),
       }),
       history = List<HistoryEntry>.unmodifiable(history);

  int get totalMarketValue {
    var total = 0;
    for (final entry in holdings.entries) {
      total += entry.value.marketValue(prices[entry.key] ?? 0);
    }
    return total;
  }

  int get totalAccountValue => wallet + totalMarketValue;

  double get totalCostBasis {
    var total = 0.0;
    for (final holding in holdings.values) {
      total += holding.costBasis;
    }
    return total;
  }

  double get unrealizedPl => totalMarketValue - totalCostBasis;

  AppState copyWith({
    int? wallet,
    Map<String, Holding>? holdings,
    double? realizedPl,
    Map<String, int>? prices,
    Map<String, List<PricePoint>>? priceHistory,
    List<HistoryEntry>? history,
    int? nextHistoryId,
    DateTime? lastPriceTickAt,
    AppPreferences? preferences,
  }) {
    return AppState(
      wallet: wallet ?? this.wallet,
      holdings: holdings ?? this.holdings,
      realizedPl: realizedPl ?? this.realizedPl,
      prices: prices ?? this.prices,
      priceHistory: priceHistory ?? this.priceHistory,
      history: history ?? this.history,
      nextHistoryId: nextHistoryId ?? this.nextHistoryId,
      lastPriceTickAt: lastPriceTickAt ?? this.lastPriceTickAt,
      preferences: preferences ?? this.preferences,
    );
  }
}

AppState startingState(DateTime now) {
  return AppState(
    wallet: startingWalletGc,
    holdings: const {},
    realizedPl: 0,
    prices: {for (final grain in grains) grain.symbol: grain.startingPrice},
    priceHistory: {
      for (final grain in grains)
        grain.symbol: [PricePoint(at: now, price: grain.startingPrice)],
    },
    history: const [],
    nextHistoryId: 1,
    lastPriceTickAt: now,
  );
}

class TradeQuote {
  final TradeSide side;
  final String symbol;
  final int quantity;
  final int unitPrice;
  final DateTime createdAt;
  final DateTime expiresAt;

  const TradeQuote({
    required this.side,
    required this.symbol,
    required this.quantity,
    required this.unitPrice,
    required this.createdAt,
    required this.expiresAt,
  });

  bool isExpiredAt(DateTime now) => !now.isBefore(expiresAt);

  Duration remainingAt(DateTime now) => expiresAt.difference(now);

  int get total => quantity * unitPrice;
}

enum TradeSide { buy, sell }
