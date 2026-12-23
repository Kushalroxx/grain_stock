import 'dart:convert';

import 'catalog.dart';
import 'models.dart';
import 'result.dart';

const int stateSchemaVersion = 1;

String encodeState(AppState state) {
  return jsonEncode({
    'version': stateSchemaVersion,
    'wallet': state.wallet,
    'holdings': {
      for (final entry in state.holdings.entries)
        entry.key: {
          'units': entry.value.units,
          'averageBuyPrice': entry.value.averageBuyPrice,
        },
    },
    'realizedPl': state.realizedPl,
    'prices': state.prices,
    'priceHistory': {
      for (final entry in state.priceHistory.entries)
        entry.key: [for (final point in entry.value) point.toJson()],
    },
    'history': [for (final entry in state.history) entry.toJson()],
    'nextHistoryId': state.nextHistoryId,
    'lastPriceTickAt': state.lastPriceTickAt.millisecondsSinceEpoch,
    'preferences': {
      'hideBalances': state.preferences.hideBalances,
      'showSparklines': state.preferences.showSparklines,
      'showHelperText': state.preferences.showHelperText,
      'showDemoBanner': state.preferences.showDemoBanner,
    },
  });
}

Outcome<AppState> decodeState(String raw) {
  try {
    final decoded = jsonDecode(raw);
    final root = _asMap(decoded);
    if (_asInt(root['version']) != stateSchemaVersion) {
      throw const _Corrupt();
    }

    final wallet = _asInt(root['wallet']);
    if (wallet < 0) throw const _Corrupt();

    final realizedPl = _asDouble(root['realizedPl']);
    final nextHistoryId = _asInt(root['nextHistoryId']);
    if (nextHistoryId < 1) throw const _Corrupt();
    final lastPriceTickAt = DateTime.fromMillisecondsSinceEpoch(
      _asInt(root['lastPriceTickAt']),
    );

    final rawPrices = _asMap(root['prices']);
    if (rawPrices.length != grains.length) throw const _Corrupt();
    final prices = <String, int>{};
    for (final grain in grains) {
      final price = _asInt(rawPrices[grain.symbol]);
      if (price < grain.minPrice || price > grain.maxPrice) {
        throw const _Corrupt();
      }
      prices[grain.symbol] = price;
    }

    final rawHistoryPrices = _asMap(root['priceHistory']);
    if (rawHistoryPrices.length != grains.length) throw const _Corrupt();
    final priceHistory = <String, List<PricePoint>>{};
    for (final grain in grains) {
      final rawPoints = _asList(rawHistoryPrices[grain.symbol]);
      if (rawPoints.isEmpty) throw const _Corrupt();
      final points = <PricePoint>[];
      for (final rawPoint in rawPoints) {
        final map = _asMap(rawPoint);
        final price = _asInt(map['price']);
        if (price < grain.minPrice || price > grain.maxPrice) {
          throw const _Corrupt();
        }
        points.add(
          PricePoint(
            at: DateTime.fromMillisecondsSinceEpoch(_asInt(map['at'])),
            price: price,
          ),
        );
      }
      if (points.last.price != prices[grain.symbol]) {
        throw const _Corrupt();
      }
      priceHistory[grain.symbol] = points;
    }

    final rawHoldings = _asMap(root['holdings']);
    final holdings = <String, Holding>{};
    for (final entry in rawHoldings.entries) {
      final grain = grainBySymbol(entry.key);
      if (grain == null) throw const _Corrupt();
      final map = _asMap(entry.value);
      final units = _asInt(map['units']);
      final average = _asDouble(map['averageBuyPrice']);
      if (units <= 0 || average <= 0) throw const _Corrupt();
      holdings[entry.key] = Holding(units: units, averageBuyPrice: average);
    }

    var preferences = const AppPreferences();
    final rawPreferences = root['preferences'];
    if (rawPreferences != null) {
      final map = _asMap(rawPreferences);
      final hideBalances = map['hideBalances'];
      final showSparklines = map['showSparklines'];
      final showHelperText = map['showHelperText'];
      final showDemoBanner = map['showDemoBanner'];
      if (hideBalances is! bool ||
          showSparklines is! bool ||
          showHelperText is! bool ||
          showDemoBanner is! bool) {
        throw const _Corrupt();
      }
      preferences = AppPreferences(
        hideBalances: hideBalances,
        showSparklines: showSparklines,
        showHelperText: showHelperText,
        showDemoBanner: showDemoBanner,
      );
    }

    final rawHistory = _asList(root['history']);
    final history = <HistoryEntry>[];
    final seenIds = <int>{};
    for (final rawEntry in rawHistory) {
      final map = _asMap(rawEntry);
      final id = _asInt(map['id']);
      if (id < 1 || id >= nextHistoryId || !seenIds.add(id)) {
        throw const _Corrupt();
      }
      final at = DateTime.fromMillisecondsSinceEpoch(_asInt(map['at']));
      final amount = _asInt(map['amount']);
      if (amount <= 0) throw const _Corrupt();
      final type = map['type'];
      switch (type) {
        case 'deposit':
          if (amount > maxDepositGc ||
              map['symbol'] != null ||
              map['quantity'] != null ||
              map['unitPrice'] != null ||
              map['realizedPl'] != null) {
            throw const _Corrupt();
          }
          history.add(HistoryEntry.deposit(id: id, at: at, amount: amount));
        case 'buy':
          final symbol = map['symbol'];
          final quantity = _asInt(map['quantity']);
          final unitPrice = _asInt(map['unitPrice']);
          if (symbol is! String ||
              !_validTrade(symbol, quantity, unitPrice, amount) ||
              map['realizedPl'] != null) {
            throw const _Corrupt();
          }
          history.add(
            HistoryEntry.buy(
              id: id,
              at: at,
              symbol: symbol,
              quantity: quantity,
              unitPrice: unitPrice,
              amount: amount,
            ),
          );
        case 'sell':
          final symbol = map['symbol'];
          final quantity = _asInt(map['quantity']);
          final unitPrice = _asInt(map['unitPrice']);
          final realized = _asDouble(map['realizedPl']);
          if (symbol is! String ||
              !_validTrade(symbol, quantity, unitPrice, amount)) {
            throw const _Corrupt();
          }
          history.add(
            HistoryEntry.sell(
              id: id,
              at: at,
              symbol: symbol,
              quantity: quantity,
              unitPrice: unitPrice,
              amount: amount,
              realizedPl: realized,
            ),
          );
        default:
          throw const _Corrupt();
      }
    }

    return Ok(
      AppState(
        wallet: wallet,
        holdings: holdings,
        realizedPl: realizedPl,
        prices: prices,
        priceHistory: priceHistory,
        history: history,
        nextHistoryId: nextHistoryId,
        lastPriceTickAt: lastPriceTickAt,
        preferences: preferences,
      ),
    );
  } on _Corrupt {
    return const Err(
      'corrupt_save',
      'Saved progress could not be read. Starting fresh with 5,000 coins.',
    );
  } on FormatException {
    return const Err(
      'corrupt_save',
      'Saved progress could not be read. Starting fresh with 5,000 coins.',
    );
  } catch (_) {
    return const Err(
      'corrupt_save',
      'Saved progress could not be read. Starting fresh with 5,000 coins.',
    );
  }
}

bool _validTrade(String symbol, int quantity, int unitPrice, int amount) {
  final grain = grainBySymbol(symbol);
  if (grain == null || quantity <= 0) return false;
  if (unitPrice < grain.minPrice || unitPrice > grain.maxPrice) return false;
  return quantity * unitPrice == amount;
}

class _Corrupt implements Exception {
  const _Corrupt();
}

Map<String, Object?> _asMap(Object? value) {
  if (value is! Map) throw const _Corrupt();
  final result = <String, Object?>{};
  for (final entry in value.entries) {
    final key = entry.key;
    if (key is! String) throw const _Corrupt();
    result[key] = entry.value;
  }
  return result;
}

List<Object?> _asList(Object? value) {
  if (value is! List) throw const _Corrupt();
  return value;
}

int _asInt(Object? value) {
  if (value is! int) throw const _Corrupt();
  return value;
}

double _asDouble(Object? value) {
  if (value is! num || !value.isFinite) throw const _Corrupt();
  return value.toDouble();
}
