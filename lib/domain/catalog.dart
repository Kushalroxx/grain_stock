class Grain {
  final String symbol;
  final String name;
  final int startingPrice;

  const Grain({
    required this.symbol,
    required this.name,
    required this.startingPrice,
  });

  /// Smallest whole-GC price at 50% of the starting price.
  int get minPrice => (startingPrice + 1) ~/ 2;

  /// Largest whole-GC price at 150% of the starting price.
  int get maxPrice => (startingPrice * 3) ~/ 2;
}

const List<Grain> grains = [
  Grain(symbol: 'RICE', name: 'Rice', startingPrice: 120),
  Grain(symbol: 'WHEAT', name: 'Wheat', startingPrice: 95),
  Grain(symbol: 'MAIZE', name: 'Maize', startingPrice: 75),
  Grain(symbol: 'BARLEY', name: 'Barley', startingPrice: 65),
  Grain(symbol: 'SOYA', name: 'Soybean', startingPrice: 140),
  Grain(symbol: 'MILLET', name: 'Millet', startingPrice: 85),
];

Grain? grainBySymbol(String symbol) {
  for (final grain in grains) {
    if (grain.symbol == symbol) return grain;
  }
  return null;
}

const int startingWalletGc = 5000;
const int maxDepositGc = 100000;
const Duration priceTickInterval = Duration(seconds: 5);
const Duration quoteHoldDuration = Duration(seconds: 10);
