class Grain {
  const Grain({
    required this.id,
    required this.name,
    required this.symbol,
    required this.startingPrice,
  });

  final String id;
  final String name;
  final String symbol;
  final double startingPrice;

  static const all = [
    Grain(id: 'rice', name: 'Rice', symbol: 'RICE', startingPrice: 120),
    Grain(id: 'wheat', name: 'Wheat', symbol: 'WHEAT', startingPrice: 95),
    Grain(id: 'maize', name: 'Maize', symbol: 'MAIZE', startingPrice: 75),
    Grain(id: 'barley', name: 'Barley', symbol: 'BARLEY', startingPrice: 65),
    Grain(id: 'soybean', name: 'Soybean', symbol: 'SOYA', startingPrice: 140),
    Grain(id: 'millet', name: 'Millet', symbol: 'MILLET', startingPrice: 85),
  ];

  static Grain byId(String id) => all.firstWhere((grain) => grain.id == id);
}

class Holding {
  const Holding({required this.units, required this.averageBuyPrice});

  final int units;
  final double averageBuyPrice;

  Map<String, Object> toJson() => {
    'units': units,
    'averageBuyPrice': averageBuyPrice,
  };

  factory Holding.fromJson(Map<String, dynamic> json) => Holding(
    units: (json['units'] as num).toInt(),
    averageBuyPrice: (json['averageBuyPrice'] as num).toDouble(),
  );
}

class PricePoint {
  const PricePoint({required this.timestamp, required this.price});

  final DateTime timestamp;
  final double price;

  Map<String, Object> toJson() => {
    'timestamp': timestamp.toIso8601String(),
    'price': price,
  };

  factory PricePoint.fromJson(Map<String, dynamic> json) => PricePoint(
    timestamp: DateTime.parse(json['timestamp'] as String),
    price: (json['price'] as num).toDouble(),
  );
}

enum TransactionType { deposit, buy, sell }

class GrainTransaction {
  const GrainTransaction({
    required this.type,
    required this.amount,
    required this.timestamp,
    this.grainId,
    this.quantity,
    this.unitPrice,
  });

  final TransactionType type;
  final double amount;
  final DateTime timestamp;
  final String? grainId;
  final int? quantity;
  final double? unitPrice;

  Map<String, Object?> toJson() => {
    'type': type.name,
    'amount': amount,
    'timestamp': timestamp.toIso8601String(),
    'grainId': grainId,
    'quantity': quantity,
    'unitPrice': unitPrice,
  };

  factory GrainTransaction.fromJson(Map<String, dynamic> json) =>
      GrainTransaction(
        type: TransactionType.values.byName(json['type'] as String),
        amount: (json['amount'] as num).toDouble(),
        timestamp: DateTime.parse(json['timestamp'] as String),
        grainId: json['grainId'] as String?,
        quantity: (json['quantity'] as num?)?.toInt(),
        unitPrice: (json['unitPrice'] as num?)?.toDouble(),
      );
}
