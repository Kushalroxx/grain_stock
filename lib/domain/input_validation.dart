import 'catalog.dart';
import 'result.dart';

final RegExp _wholeNumber = RegExp(r'^[0-9]+$');

/// Parses and validates a deposit amount entered in rupees.
/// ₹1 of simulated deposit = 1 coin.
Outcome<int> parseDepositInput(String raw) {
  final text = raw.trim();
  if (text.isEmpty) {
    return const Err('empty', 'Enter a rupee amount.');
  }
  if (text.startsWith('-')) {
    return const Err('negative', 'Amount cannot be negative.');
  }
  if (text.contains('.')) {
    return const Err('decimal', 'Use whole rupees only, no decimals.');
  }
  if (!_wholeNumber.hasMatch(text)) {
    return const Err('non_numeric', 'Enter a whole number in rupees.');
  }
  final amount = int.tryParse(text);
  if (amount == null) {
    return const Err('invalid', 'Enter a smaller whole number.');
  }
  if (amount == 0) {
    return const Err('zero', 'Amount must be greater than zero.');
  }
  if (amount > maxDepositGc) {
    return const Err('too_large', 'Maximum is 100,000 coins per transaction.');
  }
  return Ok(amount);
}

/// Parses and validates a whole-unit trade quantity.
Outcome<int> parseQuantityInput(String raw) {
  final text = raw.trim();
  if (text.isEmpty) {
    return const Err('empty', 'Enter a quantity.');
  }
  if (text.startsWith('-')) {
    return const Err('negative', 'Quantity cannot be negative.');
  }
  if (text.contains('.')) {
    return const Err('decimal', 'Use whole units only, no decimals.');
  }
  if (!_wholeNumber.hasMatch(text)) {
    return const Err('non_numeric', 'Enter a whole number of units.');
  }
  final quantity = int.tryParse(text);
  if (quantity == null) {
    return const Err('invalid', 'Enter a smaller whole number.');
  }
  if (quantity == 0) {
    return const Err('zero', 'Quantity must be greater than zero.');
  }
  return Ok(quantity);
}
