/// Formats a GC amount with up to two decimals and thousands separators.
/// Internal cost figures remain unrounded; rounding only happens here for display.
String formatGc(num value) {
  final negative = value < 0;
  final fixed = value.abs().toStringAsFixed(2);
  final parts = fixed.split('.');
  final whole = _groupThousands(parts[0]);
  final fraction = parts[1].replaceFirst(RegExp(r'0+$'), '');
  final number = fraction.isEmpty ? whole : '$whole.$fraction';
  if (number == '0') return '0';
  return negative ? '-$number' : number;
}

String formatCoinAmount(num value) {
  final unit = value.abs() == 1 ? 'coin' : 'coins';
  return '${formatGc(value)} $unit';
}

/// Formats P/L figures with an explicit sign, except zero.
String formatSignedGc(num value) {
  if (value == 0) return formatCoinAmount(0);
  final formatted = formatCoinAmount(value.abs());
  return value > 0 ? '+$formatted' : '-$formatted';
}

String formatPercent(double percent) {
  if (percent == 0) return '0%';
  final fixed = percent.abs().toStringAsFixed(2);
  final trimmed = fixed
      .replaceFirst(RegExp(r'0+$'), '')
      .replaceFirst(RegExp(r'\.$'), '');
  return percent > 0 ? '+$trimmed%' : '-$trimmed%';
}

String formatRupees(int amount) => '₹${_groupThousands(amount.toString())}';

String formatTimestamp(DateTime at) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  String two(int value) => value.toString().padLeft(2, '0');
  return '${at.day} ${months[at.month - 1]} ${at.year}, '
      '${two(at.hour)}:${two(at.minute)}:${two(at.second)}';
}

String _groupThousands(String digits) {
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}
