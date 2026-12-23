import 'catalog.dart';
import 'formatting.dart';
import 'models.dart';
import 'result.dart';

Outcome<TradeQuote> createBuyQuote(
  AppState state,
  String symbol,
  int quantity,
  DateTime now, {
  Duration hold = quoteHoldDuration,
}) {
  if (quantity <= 0) {
    return const Err('invalid_quantity', 'Quantity must be greater than zero.');
  }
  final grain = grainBySymbol(symbol);
  final price = state.prices[symbol];
  if (grain == null || price == null) {
    return const Err('unknown_grain', 'That grain is not available.');
  }
  final total = quantity * price;
  if (state.wallet < total) {
    return Err(
      'insufficient_balance',
      'Not enough coins. You have ${formatCoinAmount(state.wallet)} and this costs '
          '${formatCoinAmount(total)}.',
    );
  }
  return Ok(
    TradeQuote(
      side: .buy,
      symbol: symbol,
      quantity: quantity,
      unitPrice: price,
      createdAt: now,
      expiresAt: now.add(hold),
    ),
  );
}

Outcome<TradeQuote> createSellQuote(
  AppState state,
  String symbol,
  int quantity,
  DateTime now, {
  Duration hold = quoteHoldDuration,
}) {
  if (quantity <= 0) {
    return const Err('invalid_quantity', 'Quantity must be greater than zero.');
  }
  final grain = grainBySymbol(symbol);
  final price = state.prices[symbol];
  if (grain == null || price == null) {
    return const Err('unknown_grain', 'That grain is not available.');
  }
  final holding = state.holdings[symbol];
  if (holding == null || holding.units <= 0) {
    return Err('insufficient_holdings', 'You do not hold any ${grain.name}.');
  }
  if (quantity > holding.units) {
    return Err(
      'insufficient_holdings',
      'You only hold ${holding.units} ${holding.units == 1 ? 'unit' : 'units'} '
          'of ${grain.name}.',
    );
  }
  return Ok(
    TradeQuote(
      side: .sell,
      symbol: symbol,
      quantity: quantity,
      unitPrice: price,
      createdAt: now,
      expiresAt: now.add(hold),
    ),
  );
}

Outcome<AppState> confirmBuy(AppState state, TradeQuote quote, DateTime now) {
  if (quote.side != .buy) {
    return const Err('wrong_side', 'This is not a buy quote.');
  }
  if (quote.isExpiredAt(now)) {
    return const Err(
      'quote_expired',
      'Quote expired. Review the new price and confirm again.',
    );
  }
  final grain = grainBySymbol(quote.symbol);
  if (grain == null || state.prices[quote.symbol] == null) {
    return const Err('unknown_grain', 'That grain is not available.');
  }
  if (quote.quantity <= 0) {
    return const Err('invalid_quantity', 'Quantity must be greater than zero.');
  }
  final total = quote.quantity * quote.unitPrice;
  if (state.wallet < total) {
    return Err(
      'insufficient_balance',
      'Not enough coins. You have ${formatCoinAmount(state.wallet)} and this costs '
          '${formatCoinAmount(total)}.',
    );
  }

  final existing = state.holdings[quote.symbol];
  final oldUnits = existing?.units ?? 0;
  final oldAverage = existing?.averageBuyPrice ?? 0;
  final newUnits = oldUnits + quote.quantity;
  final newAverage =
      (oldUnits * oldAverage + quote.quantity * quote.unitPrice) / newUnits;

  final holdings = Map<String, Holding>.of(state.holdings);
  holdings[quote.symbol] = Holding(
    units: newUnits,
    averageBuyPrice: newAverage,
  );

  final entry = HistoryEntry.buy(
    id: state.nextHistoryId,
    at: now,
    symbol: quote.symbol,
    quantity: quote.quantity,
    unitPrice: quote.unitPrice,
    amount: total,
  );

  return Ok(
    state.copyWith(
      wallet: state.wallet - total,
      holdings: holdings,
      history: [...state.history, entry],
      nextHistoryId: state.nextHistoryId + 1,
    ),
  );
}

Outcome<AppState> confirmSell(AppState state, TradeQuote quote, DateTime now) {
  if (quote.side != .sell) {
    return const Err('wrong_side', 'This is not a sell quote.');
  }
  if (quote.isExpiredAt(now)) {
    return const Err(
      'quote_expired',
      'Quote expired. Review the new price and confirm again.',
    );
  }
  final grain = grainBySymbol(quote.symbol);
  if (grain == null || state.prices[quote.symbol] == null) {
    return const Err('unknown_grain', 'That grain is not available.');
  }
  if (quote.quantity <= 0) {
    return const Err('invalid_quantity', 'Quantity must be greater than zero.');
  }
  final holding = state.holdings[quote.symbol];
  if (holding == null || holding.units < quote.quantity) {
    final owned = holding?.units ?? 0;
    return Err(
      'insufficient_holdings',
      'You only hold $owned ${owned == 1 ? 'unit' : 'units'} of '
          '${grain.name}.',
    );
  }

  final proceeds = quote.quantity * quote.unitPrice;
  final realized = (quote.unitPrice - holding.averageBuyPrice) * quote.quantity;
  final remainingUnits = holding.units - quote.quantity;

  final holdings = Map<String, Holding>.of(state.holdings);
  if (remainingUnits == 0) {
    holdings.remove(quote.symbol);
  } else {
    holdings[quote.symbol] = Holding(
      units: remainingUnits,
      averageBuyPrice: holding.averageBuyPrice,
    );
  }

  final entry = HistoryEntry.sell(
    id: state.nextHistoryId,
    at: now,
    symbol: quote.symbol,
    quantity: quote.quantity,
    unitPrice: quote.unitPrice,
    amount: proceeds,
    realizedPl: realized,
  );

  return Ok(
    state.copyWith(
      wallet: state.wallet + proceeds,
      holdings: holdings,
      realizedPl: state.realizedPl + realized,
      history: [...state.history, entry],
      nextHistoryId: state.nextHistoryId + 1,
    ),
  );
}
