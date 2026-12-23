import '../domain/catalog.dart';
import '../domain/clock.dart';
import '../domain/input_validation.dart';
import '../domain/models.dart';
import '../domain/pricing.dart' as pricing;
import '../domain/result.dart';
import '../domain/serialization.dart';
import '../domain/trading.dart' as trading;
import '../domain/wallet.dart' as wallet;
import 'key_value_store.dart';

const String storageKey = 'grainstock.state.v1';

/// Owns the saved state and enforces read-latest-before-write semantics.
class StateRepository {
  final KeyValueStore store;
  final Clock clock;
  final pricing.RandomSource random;

  late AppState _state;

  StateRepository({
    required this.store,
    required this.clock,
    required this.random,
  }) {
    _state = _readLatest();
  }

  AppState get state => _state;

  Stream<String> get storageChanges => store.changes;

  /// Reads the latest saved state. Corrupt or missing save data recovers to
  /// the starting state and repairs storage without blocking the app.
  AppState _readLatest() {
    String? raw;
    try {
      raw = store.read(storageKey);
    } catch (_) {
      raw = null;
    }
    if (raw == null) {
      final start = startingState(clock.now());
      _tryWrite(start);
      return start;
    }
    switch (decodeState(raw)) {
      case Ok(:final value):
        return value;
      case Err():
        final start = startingState(clock.now());
        _tryWrite(start);
        return start;
    }
  }

  bool _tryWrite(AppState state) {
    try {
      store.write(storageKey, encodeState(state));
      return true;
    } catch (_) {
      return false;
    }
  }

  AppState refreshFromStorage() {
    _state = _readLatest();
    return _state;
  }

  Outcome<AppState> _mutate(
    Outcome<AppState> Function(AppState latest) operation,
  ) {
    final latest = _readLatest();
    _state = latest;
    final result = operation(latest);
    switch (result) {
      case Err():
        return result;
      case Ok(:final value):
        if (!_tryWrite(value)) {
          return const Err(
            'storage_error',
            'Could not save progress. Check browser storage settings.',
          );
        }
        _state = value;
        return Ok(value);
    }
  }

  Outcome<AppState> depositFromInput(String raw) {
    final parsed = parseDepositInput(raw);
    return switch (parsed) {
      Err(:final code, :final message) => Err(code, message),
      Ok(:final value) => _mutate(
        (latest) => wallet.deposit(latest, value, clock.now()),
      ),
    };
  }

  Outcome<TradeQuote> createBuyQuote(String symbol, int quantity) {
    final latest = _readLatest();
    _state = latest;
    return trading.createBuyQuote(latest, symbol, quantity, clock.now());
  }

  Outcome<TradeQuote> createSellQuote(String symbol, int quantity) {
    final latest = _readLatest();
    _state = latest;
    return trading.createSellQuote(latest, symbol, quantity, clock.now());
  }

  Outcome<AppState> confirmBuy(TradeQuote quote) {
    return _mutate((latest) => trading.confirmBuy(latest, quote, clock.now()));
  }

  Outcome<AppState> confirmSell(TradeQuote quote) {
    return _mutate((latest) => trading.confirmSell(latest, quote, clock.now()));
  }

  Outcome<AppState> tickPrices() {
    final latest = _readLatest();
    _state = latest;
    final now = clock.now();
    if (now.difference(latest.lastPriceTickAt) < priceTickInterval) {
      return Ok(latest);
    }
    final next = pricing.advancePrices(latest, now, random);
    if (!_tryWrite(next)) {
      return const Err(
        'storage_error',
        'Could not save progress. Check browser storage settings.',
      );
    }
    _state = next;
    return Ok(next);
  }

  Outcome<AppState> updatePreferences(
    AppPreferences Function(AppPreferences current) update,
  ) {
    return _mutate(
      (latest) => Ok(latest.copyWith(preferences: update(latest.preferences))),
    );
  }

  Outcome<AppState> reset() {
    final fresh = startingState(clock.now());
    if (!_tryWrite(fresh)) {
      return const Err(
        'storage_error',
        'Could not save progress. Check browser storage settings.',
      );
    }
    _state = fresh;
    return Ok(fresh);
  }
}
