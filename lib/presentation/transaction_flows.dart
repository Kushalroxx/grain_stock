import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../domain/grain.dart';
import '../state/grain_store.dart';
import 'shared_widgets.dart';

Future<void> showDepositFlow(BuildContext context, GrainStore store) async {
  final amount = await showDialog<int>(
    context: context,
    builder: (context) => _IntegerEntryDialog(
      title: 'Add demo coins',
      description: 'Enter a simulated deposit amount in rupees.',
      label: 'Amount in ₹',
      maximum: GrainStore.maximumDeposit,
    ),
  );
  if (amount == null || !context.mounted) return;

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Confirm demo deposit'),
      content: Text(
        'Add ₹$amount of simulated value to your wallet? You will receive '
        '$amount GC. No real payment will be made.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Add demo coins'),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;
  final error = await store.deposit(amount);
  if (!context.mounted) return;
  _showMessage(context, error ?? 'Added $amount GC to your demo wallet.');
}

Future<void> showTradeFlow(
  BuildContext context,
  GrainStore store,
  Grain grain, {
  required bool selling,
}) async {
  final holding = store.holdings[grain.id];
  if (selling && (holding == null || holding.units == 0)) {
    _showMessage(context, 'There are no ${grain.name} units to sell.');
    return;
  }
  final quantity = await showDialog<int>(
    context: context,
    builder: (context) => _IntegerEntryDialog(
      title: selling ? 'Sell ${grain.name}' : 'Buy ${grain.name}',
      description: selling
          ? 'You own ${holding!.units} units.'
          : 'Enter the number of whole units to buy.',
      label: 'Quantity',
      maximum: selling ? holding!.units : null,
    ),
  );
  if (quantity == null || !context.mounted) return;

  double? previousQuote;
  while (context.mounted) {
    final quotedPrice = store.currentPrice(grain.id);
    final total = quotedPrice * quantity;
    final affordable = selling || total <= store.walletBalance;
    final quoteNotice = previousQuote == null
        ? null
        : 'The price changed from ${formatGc(previousQuote)} to '
              '${formatGc(quotedPrice)}. The updated '
              '${selling ? 'estimated proceeds' : 'total cost'} is '
              '${formatGc(total)}; review it and confirm again.';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(selling ? 'Confirm sale' : 'Confirm purchase'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${grain.name} · $quantity units'),
            const SizedBox(height: 12),
            if (quoteNotice != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF5E5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline,
                      color: Color(0xFF9A6500),
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        quoteNotice,
                        style: const TextStyle(
                          color: Color(0xFF76500B),
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            _QuoteLine(label: 'Current price', value: formatGc(quotedPrice)),
            _QuoteLine(
              label: selling ? 'Estimated proceeds' : 'Total cost',
              value: formatGc(total),
            ),
            if (!selling)
              _QuoteLine(
                label: 'Wallet after purchase',
                value: formatGc(store.walletBalance - total),
              ),
            if (!affordable) ...[
              const SizedBox(height: 12),
              const Text(
                'Your wallet balance is not enough for this purchase.',
                style: TextStyle(color: Color(0xFFCB4E45)),
              ),
            ],
            const SizedBox(height: 12),
            const Text(
              'This is a simulated trade. Prices may change before confirmation.',
              style: TextStyle(color: mutedColor, fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: affordable ? () => Navigator.pop(context, true) : null,
            child: Text(selling ? 'Sell units' : 'Buy units'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    if (store.currentPrice(grain.id) != quotedPrice) {
      previousQuote = quotedPrice;
      continue;
    }

    final error = selling
        ? await store.sell(grain.id, quantity)
        : await store.buy(grain.id, quantity);
    if (!context.mounted) return;
    _showMessage(
      context,
      error ??
          (selling
              ? 'Sale completed for ${grain.name}.'
              : 'Purchase completed for ${grain.name}.'),
    );
    return;
  }
}

Future<bool> confirmReset(BuildContext context) async {
  return await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Reset Grain Stock?'),
          content: const Text(
            'This permanently clears your demo wallet, holdings, price history '
            'and transactions on this device. This cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Keep my data'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFCB4E45),
              ),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Reset app'),
            ),
          ],
        ),
      ) ??
      false;
}

class _IntegerEntryDialog extends StatefulWidget {
  const _IntegerEntryDialog({
    required this.title,
    required this.description,
    required this.label,
    this.maximum,
  });

  final String title;
  final String description;
  final String label;
  final int? maximum;

  @override
  State<_IntegerEntryDialog> createState() => _IntegerEntryDialogState();
}

class _IntegerEntryDialogState extends State<_IntegerEntryDialog> {
  final TextEditingController _controller = TextEditingController();
  String? _error;

  void _continue() {
    final value = int.tryParse(_controller.text.trim());
    if (value == null || value <= 0) {
      setState(() => _error = 'Enter a whole number greater than zero.');
      return;
    }
    if (widget.maximum != null && value > widget.maximum!) {
      setState(() => _error = 'Maximum allowed is ${widget.maximum}.');
      return;
    }
    Navigator.pop(context, value);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.description),
        const SizedBox(height: 16),
        TextField(
          controller: _controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            labelText: widget.label,
            errorText: _error,
          ),
          onSubmitted: (_) => _continue(),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(onPressed: _continue, child: const Text('Continue')),
    ],
  );
}

class _QuoteLine extends StatelessWidget {
  const _QuoteLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Expanded(
          child: Text(label, style: const TextStyle(color: mutedColor)),
        ),
        Text(
          value,
          style: const TextStyle(color: inkColor, fontWeight: FontWeight.w600),
        ),
      ],
    ),
  );
}

void _showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
