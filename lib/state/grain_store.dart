import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../data/grain_repository.dart';
import '../domain/grain.dart';

enum GrainSort { name, price, change }

class GrainStore extends ChangeNotifier {
  GrainStore({GrainRepository? repository, Random? random})
    : _repository = repository ?? GrainRepository(),
      _random = random ?? Random() {
    _resetToInitialState();
  }

  static const startingWallet = 5000.0;
  static const maximumDeposit = 100000;
  static const historyLimit = 200;
  final GrainRepository _repository;
  final Random _random;

  double walletBalance = startingWallet;
  double realizedProfitLoss = 0;
  final Map<String, Holding> holdings = {};
  final Map<String, double> prices = {};
  final Map<String, List<PricePoint>> priceHistory = {};
  final List<GrainTransaction> transactions = [];
  Timer? _timer;
  bool _initialized = false;
  bool get initialized => _initialized;

  double get marketValue => holdings.entries.fold(
    0,
    (total, entry) => total + entry.value.units * (prices[entry.key] ?? 0),
  );

  double get costBasis => holdings.values.fold(
    0,
    (total, holding) => total + holding.units * holding.averageBuyPrice,
  );

  double get unrealizedProfitLoss => marketValue - costBasis;
  double get accountValue => walletBalance + marketValue;
  double get totalProfitLoss => realizedProfitLoss + unrealizedProfitLoss;

  double currentPrice(String grainId) => prices[grainId]!;

  double changePercent(String grainId) {
    final start = Grain.byId(grainId).startingPrice;
    return (currentPrice(grainId) - start) / start * 100;
  }

  Future<void> initialize() async {
    try {
      final saved = await _repository.load();
      if (saved != null) _restore(saved);
    } on Object catch (error) {
      debugPrint('Unable to restore GrainStock state; starting fresh: $error');
      _resetToInitialState();
    }
    _initialized = true;
    _startMarket();
    notifyListeners();
  }

  Future<String?> deposit(int amount) async {
    if (amount <= 0 || amount > maximumDeposit) {
      return 'Enter a whole amount between 1 and $maximumDeposit.';
    }
    final previousState = _toJson();
    walletBalance += amount;
    transactions.insert(
      0,
      GrainTransaction(
        type: TransactionType.deposit,
        amount: amount.toDouble(),
        timestamp: DateTime.now(),
      ),
    );
    return _commit(previousState);
  }

  Future<String?> buy(String grainId, int quantity) async {
    if (quantity <= 0) return 'Enter a quantity of at least 1 unit.';
    final price = currentPrice(grainId);
    final cost = price * quantity;
    if (cost > walletBalance) return 'Your wallet balance is too low.';
    final previousState = _toJson();
    final existing = holdings[grainId];
    final oldUnits = existing?.units ?? 0;
    final newUnits = oldUnits + quantity;
    final average =
        ((oldUnits * (existing?.averageBuyPrice ?? 0)) + cost) / newUnits;
    walletBalance -= cost;
    holdings[grainId] = Holding(units: newUnits, averageBuyPrice: average);
    transactions.insert(
      0,
      GrainTransaction(
        type: TransactionType.buy,
        amount: cost,
        timestamp: DateTime.now(),
        grainId: grainId,
        quantity: quantity,
        unitPrice: price,
      ),
    );
    return _commit(previousState);
  }

  Future<String?> sell(String grainId, int quantity) async {
    if (quantity <= 0) return 'Enter a quantity of at least 1 unit.';
    final holding = holdings[grainId];
    if (holding == null || quantity > holding.units) {
      return 'You do not own enough units to complete this sale.';
    }
    final previousState = _toJson();
    final price = currentPrice(grainId);
    final proceeds = price * quantity;
    realizedProfitLoss += (price - holding.averageBuyPrice) * quantity;
    walletBalance += proceeds;
    if (quantity == holding.units) {
      holdings.remove(grainId);
    } else {
      holdings[grainId] = Holding(
        units: holding.units - quantity,
        averageBuyPrice: holding.averageBuyPrice,
      );
    }
    transactions.insert(
      0,
      GrainTransaction(
        type: TransactionType.sell,
        amount: proceeds,
        timestamp: DateTime.now(),
        grainId: grainId,
        quantity: quantity,
        unitPrice: price,
      ),
    );
    return _commit(previousState);
  }

  void updateMarket() {
    final timestamp = DateTime.now();
    for (final grain in Grain.all) {
      final oldPrice = prices[grain.id]!;
      final movement = (_random.nextDouble() * 2 - 1) * 0.01;
      final roundedPrice = max(
        0.01,
        (oldPrice * (1 + movement) * 100).round() / 100,
      );
      final nextPrice = (roundedPrice - oldPrice).abs() / oldPrice > 0.01
          ? oldPrice
          : roundedPrice;
      prices[grain.id] = nextPrice;
      final history = priceHistory[grain.id]!
        ..add(PricePoint(timestamp: timestamp, price: nextPrice));
      if (history.length > historyLimit) history.removeAt(0);
    }
    notifyListeners();
    unawaited(_persist());
  }

  Future<String?> reset() async {
    final previousState = _toJson();
    _resetToInitialState();
    try {
      await _repository.save(_toJson());
    } on Object catch (error) {
      _restore(previousState);
      notifyListeners();
      debugPrint('Unable to reset GrainStock state: $error');
      return 'Your data could not be reset. Please try again.';
    }
    notifyListeners();
    return null;
  }

  void pauseMarket() => _timer?.cancel();

  void resumeMarket() {
    if (_initialized) _startMarket();
  }

  void _startMarket() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => updateMarket());
  }

  void _resetToInitialState() {
    walletBalance = startingWallet;
    realizedProfitLoss = 0;
    holdings.clear();
    prices.clear();
    priceHistory.clear();
    transactions.clear();
    final now = DateTime.now();
    for (final grain in Grain.all) {
      prices[grain.id] = grain.startingPrice;
      priceHistory[grain.id] = [
        PricePoint(timestamp: now, price: grain.startingPrice),
      ];
    }
  }

  Future<String?> _commit(Map<String, dynamic> previousState) async {
    try {
      await _repository.save(_toJson());
    } on Object catch (error) {
      _restore(previousState);
      notifyListeners();
      debugPrint('Unable to save GrainStock transaction: $error');
      return 'Your change could not be saved. No transaction was completed.';
    }
    notifyListeners();
    return null;
  }

  Future<void> _persist() async {
    try {
      await _repository.save(_toJson());
    } on Object catch (error) {
      debugPrint('Unable to save GrainStock state: $error');
    }
  }

  Map<String, dynamic> _toJson() => {
    'walletBalance': walletBalance,
    'realizedProfitLoss': realizedProfitLoss,
    'holdings': holdings.map((key, value) => MapEntry(key, value.toJson())),
    'prices': prices,
    'priceHistory': priceHistory.map(
      (key, value) =>
          MapEntry(key, value.map((point) => point.toJson()).toList()),
    ),
    'transactions': transactions.map((item) => item.toJson()).toList(),
  };

  void _restore(Map<String, dynamic> json) {
    final loadedWallet = (json['walletBalance'] as num).toDouble();
    final loadedRealized = (json['realizedProfitLoss'] as num).toDouble();
    final loadedHoldings = (json['holdings'] as Map<String, dynamic>).map(
      (key, value) => MapEntry(
        key,
        Holding.fromJson(Map<String, dynamic>.from(value as Map)),
      ),
    );
    final loadedPrices = (json['prices'] as Map<String, dynamic>).map(
      (key, value) => MapEntry(key, (value as num).toDouble()),
    );
    final loadedHistory = (json['priceHistory'] as Map<String, dynamic>).map(
      (key, value) => MapEntry(
        key,
        (value as List<dynamic>)
            .map(
              (point) =>
                  PricePoint.fromJson(Map<String, dynamic>.from(point as Map)),
            )
            .toList(),
      ),
    );
    final loadedTransactions = (json['transactions'] as List<dynamic>)
        .map(
          (item) =>
              GrainTransaction.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
    final grainIds = Grain.all.map((grain) => grain.id).toSet();

    if (!loadedWallet.isFinite ||
        loadedWallet < 0 ||
        !loadedRealized.isFinite ||
        loadedPrices.length != Grain.all.length ||
        loadedPrices.values.any((price) => !price.isFinite || price <= 0) ||
        loadedHistory.length != Grain.all.length ||
        Grain.all.any(
          (grain) =>
              !loadedPrices.containsKey(grain.id) ||
              loadedPrices[grain.id]! <= 0 ||
              !loadedHistory.containsKey(grain.id) ||
              loadedHistory[grain.id]!.isEmpty ||
              loadedHistory[grain.id]!.any(
                (point) => !point.price.isFinite || point.price <= 0,
              ),
        ) ||
        loadedHoldings.keys.any((id) => !grainIds.contains(id)) ||
        loadedHoldings.values.any(
          (holding) =>
              holding.units <= 0 ||
              !holding.averageBuyPrice.isFinite ||
              holding.averageBuyPrice <= 0,
        ) ||
        loadedTransactions.any(
          (transaction) =>
              !transaction.amount.isFinite ||
              transaction.amount <= 0 ||
              (transaction.type == TransactionType.deposit
                  ? transaction.grainId != null ||
                        transaction.quantity != null ||
                        transaction.unitPrice != null
                  : transaction.grainId == null ||
                        !grainIds.contains(transaction.grainId) ||
                        transaction.quantity == null ||
                        transaction.quantity! <= 0 ||
                        transaction.unitPrice == null ||
                        !transaction.unitPrice!.isFinite ||
                        transaction.unitPrice! <= 0),
        )) {
      throw const FormatException('Saved GrainStock data failed validation.');
    }

    walletBalance = loadedWallet;
    realizedProfitLoss = loadedRealized;
    holdings
      ..clear()
      ..addAll(loadedHoldings);
    prices
      ..clear()
      ..addAll(loadedPrices);
    priceHistory
      ..clear()
      ..addAll(loadedHistory);
    transactions
      ..clear()
      ..addAll(loadedTransactions);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
