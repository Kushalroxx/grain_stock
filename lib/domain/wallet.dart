import 'catalog.dart';
import 'input_validation.dart';
import 'models.dart';
import 'result.dart';

/// Adds a simulated deposit. Invalid amounts leave the state untouched.
Outcome<AppState> deposit(AppState state, int amount, DateTime now) {
  if (amount <= 0) {
    return const Err('zero', 'Amount must be greater than zero.');
  }
  if (amount > maxDepositGc) {
    return const Err('too_large', 'Maximum is 100,000 coins per transaction.');
  }
  final entry = HistoryEntry.deposit(
    id: state.nextHistoryId,
    at: now,
    amount: amount,
  );
  return Ok(
    state.copyWith(
      wallet: state.wallet + amount,
      history: [...state.history, entry],
      nextHistoryId: state.nextHistoryId + 1,
    ),
  );
}

Outcome<AppState> depositFromInput(AppState state, String raw, DateTime now) {
  final parsed = parseDepositInput(raw);
  return switch (parsed) {
    Err(:final code, :final message) => Err(code, message),
    Ok(:final value) => deposit(state, value, now),
  };
}
