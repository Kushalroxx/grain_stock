import 'dart:async';

import 'package:flutter/foundation.dart';

import 'data/state_repository.dart';
import 'domain/catalog.dart';
import 'domain/clock.dart';
import 'domain/models.dart';
import 'domain/result.dart';

/// Shared app state, price ticker, and cross-tab subscription.
class GrainStockController extends ChangeNotifier {
  final StateRepository repository;
  final Clock clock;
  final bool enableTicker;

  Timer? _priceTimer;
  StreamSubscription<String>? _storageSubscription;
  bool _started = false;
  bool _active = true;
  bool _disposed = false;

  GrainStockController({
    required this.repository,
    required this.clock,
    this.enableTicker = true,
  });

  AppState get state => repository.state;

  DateTime now() => clock.now();

  void start() {
    if (_started) return;
    _started = true;
    _storageSubscription = repository.storageChanges.listen((key) {
      if (key == storageKey && !_disposed) {
        repository.refreshFromStorage();
        notifyListeners();
      }
    });
    if (enableTicker && _active) _startTimer();
  }

  void _startTimer() {
    _priceTimer?.cancel();
    _priceTimer = Timer.periodic(priceTickInterval, (_) => tick());
  }

  void setAppActive(bool active) {
    if (_active == active) return;
    _active = active;
    if (!enableTicker) return;
    if (active) {
      _startTimer();
      tick();
    } else {
      _priceTimer?.cancel();
      _priceTimer = null;
    }
  }

  /// Advances prices if at least 5 seconds have passed in the saved state.
  void tick() {
    if (_disposed) return;
    repository.tickPrices();
    notifyListeners();
  }

  Outcome<AppState> deposit(String input) {
    final result = repository.depositFromInput(input);
    notifyListeners();
    return result;
  }

  Outcome<TradeQuote> createBuyQuote(String symbol, int quantity) {
    final result = repository.createBuyQuote(symbol, quantity);
    notifyListeners();
    return result;
  }

  Outcome<TradeQuote> createSellQuote(String symbol, int quantity) {
    final result = repository.createSellQuote(symbol, quantity);
    notifyListeners();
    return result;
  }

  Outcome<AppState> confirmBuy(TradeQuote quote) {
    final result = repository.confirmBuy(quote);
    notifyListeners();
    return result;
  }

  Outcome<AppState> confirmSell(TradeQuote quote) {
    final result = repository.confirmSell(quote);
    notifyListeners();
    return result;
  }

  Outcome<AppState> updatePreferences(
    AppPreferences Function(AppPreferences current) update,
  ) {
    final result = repository.updatePreferences(update);
    notifyListeners();
    return result;
  }

  Outcome<AppState> reset() {
    final result = repository.reset();
    notifyListeners();
    return result;
  }

  @override
  void dispose() {
    _disposed = true;
    _priceTimer?.cancel();
    _storageSubscription?.cancel();
    super.dispose();
  }
}
