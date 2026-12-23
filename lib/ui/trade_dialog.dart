import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../domain/catalog.dart';
import '../domain/formatting.dart';
import '../domain/input_validation.dart';
import '../domain/models.dart';
import '../domain/result.dart';

Future<void> showTradeDialog({
  required BuildContext context,
  required GrainStockController controller,
  required TradeSide side,
  required String symbol,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) =>
        TradeDialog(controller: controller, side: side, symbol: symbol),
  );
}

class TradeDialog extends StatefulWidget {
  final GrainStockController controller;
  final TradeSide side;
  final String symbol;

  const TradeDialog({
    super.key,
    required this.controller,
    required this.side,
    required this.symbol,
  });

  @override
  State<TradeDialog> createState() => _TradeDialogState();
}

class _TradeDialogState extends State<TradeDialog> {
  final TextEditingController _quantity = TextEditingController();
  Timer? _countdown;
  TradeQuote? _quote;
  String? _error;
  String? _expiryNotice;

  bool get _isBuy => widget.side == TradeSide.buy;

  @override
  void dispose() {
    _countdown?.cancel();
    _quantity.dispose();
    super.dispose();
  }

  void _startCountdown() {
    _countdown?.cancel();
    _countdown = Timer.periodic(
      const Duration(milliseconds: 200),
      (_) => _checkExpiry(),
    );
  }

  void _stopCountdown() {
    _countdown?.cancel();
    _countdown = null;
  }

  void _checkExpiry() {
    final quote = _quote;
    if (quote == null) return;
    if (quote.isExpiredAt(widget.controller.now())) {
      final newPrice =
          widget.controller.state.prices[widget.symbol] ??
          grainBySymbol(widget.symbol)?.startingPrice ??
          0;
      _stopCountdown();
      if (!mounted) return;
      setState(() {
        _quote = null;
        _error = null;
        _expiryNotice =
            'Quote expired. New price: ${formatGc(newPrice)} GC. '
            'Review the order and confirm again.';
      });
    } else if (mounted) {
      setState(() {});
    }
  }

  void _review() {
    final parsed = parseQuantityInput(_quantity.text);
    switch (parsed) {
      case Err(:final message):
        setState(() {
          _error = message;
          _expiryNotice = null;
        });
      case Ok(:final value):
        final result = _isBuy
            ? widget.controller.createBuyQuote(widget.symbol, value)
            : widget.controller.createSellQuote(widget.symbol, value);
        switch (result) {
          case Err(:final message):
            setState(() {
              _error = message;
              _expiryNotice = null;
            });
          case Ok(:final value):
            setState(() {
              _quote = value;
              _error = null;
              _expiryNotice = null;
            });
            _startCountdown();
        }
    }
  }

  void _editQuantity() {
    _stopCountdown();
    setState(() {
      _quote = null;
      _error = null;
      _expiryNotice = null;
    });
  }

  void _confirm() {
    final quote = _quote;
    if (quote == null) return;
    final result = _isBuy
        ? widget.controller.confirmBuy(quote)
        : widget.controller.confirmSell(quote);
    switch (result) {
      case Ok():
        _stopCountdown();
        final grain = grainBySymbol(quote.symbol);
        final name = grain?.name ?? quote.symbol;
        final verb = _isBuy ? 'Bought' : 'Sold';
        final unit = quote.quantity == 1 ? 'unit' : 'units';
        final message =
            '$verb ${quote.quantity} $unit of $name for '
            '${formatGc(quote.total)} GC (simulated).';
        final messenger = ScaffoldMessenger.of(context);
        Navigator.of(context).pop();
        messenger.showSnackBar(SnackBar(content: Text(message)));
      case Err(:final message):
        _stopCountdown();
        setState(() {
          _quote = null;
          _error = message;
          _expiryNotice = null;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final grain = grainBySymbol(widget.symbol);
    final grainName = grain?.name ?? widget.symbol;

    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final state = widget.controller.state;
        final price = state.prices[widget.symbol] ?? grain?.startingPrice ?? 0;
        final parsedQty = parseQuantityInput(_quantity.text);
        final holding = state.holdings[widget.symbol];
        final owned = holding?.units ?? 0;
        final quote = _quote;

        return Dialog(
          insetPadding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: .min,
                crossAxisAlignment: .stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${_isBuy ? 'Buy' : 'Sell'} $grainName',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close),
                        tooltip: 'Close',
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (quote == null)
                    ..._buildQuoteForm(
                      theme: theme,
                      state: state,
                      price: price,
                      parsedQty: parsedQty,
                      owned: owned,
                    )
                  else
                    ..._buildQuoteConfirmation(
                      theme: theme,
                      state: state,
                      quote: quote,
                      owned: owned,
                    ),
                  const SizedBox(height: 16),
                  Text(
                    'Demo only, no real money',
                    textAlign: .center,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  List<Widget> _buildQuoteForm({
    required ThemeData theme,
    required AppState state,
    required int price,
    required Outcome<int> parsedQty,
    required int owned,
  }) {
    final quantity = switch (parsedQty) {
      Ok(:final value) => value,
      Err() => null,
    };
    final total = quantity == null ? null : quantity * price;

    return [
      _InfoRow(label: 'Current price', value: '${formatGc(price)} GC'),
      const SizedBox(height: 8),
      if (_isBuy)
        _InfoRow(label: 'Wallet balance', value: '${formatGc(state.wallet)} GC')
      else
        _InfoRow(label: 'Units owned', value: '$owned'),
      const SizedBox(height: 16),
      TextField(
        key: const ValueKey('trade-quantity-input'),
        controller: _quantity,
        autofocus: true,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.done,
        decoration: const InputDecoration(
          labelText: 'Quantity (whole units)',
          border: OutlineInputBorder(),
        ),
        onChanged: (_) {
          setState(() {
            _error = null;
            _expiryNotice = null;
          });
        },
        onSubmitted: (_) => _review(),
      ),
      if (total != null && quantity != null) ...[
        const SizedBox(height: 12),
        _InfoRow(
          label: _isBuy ? 'Total cost' : 'Estimated proceeds',
          value: '${formatGc(total)} GC',
          emphasize: true,
        ),
        if (_isBuy) ...[
          const SizedBox(height: 6),
          _InfoRow(
            label: 'Balance after purchase',
            value: '${formatGc(state.wallet - total)} GC',
            valueColor: state.wallet < total ? theme.colorScheme.error : null,
          ),
        ] else ...[
          const SizedBox(height: 6),
          _InfoRow(
            label: 'Units after sale',
            value: '${owned - quantity}',
            valueColor: quantity > owned ? theme.colorScheme.error : null,
          ),
        ],
      ],
      if (_expiryNotice != null) ...[
        const SizedBox(height: 12),
        _MessageBox(
          key: const ValueKey('trade-expiry-notice'),
          message: _expiryNotice!,
          icon: Icons.timer_off_outlined,
          color: theme.colorScheme.tertiaryContainer,
          textColor: theme.colorScheme.onTertiaryContainer,
        ),
      ],
      if (_error != null) ...[
        const SizedBox(height: 12),
        _MessageBox(
          key: const ValueKey('trade-error'),
          message: _error!,
          icon: Icons.error_outline,
          color: theme.colorScheme.errorContainer,
          textColor: theme.colorScheme.onErrorContainer,
        ),
      ],
      const SizedBox(height: 16),
      Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: FilledButton(
              key: const ValueKey('trade-review-button'),
              onPressed: _review,
              child: Text(_isBuy ? 'Review purchase' : 'Review sale'),
            ),
          ),
        ],
      ),
    ];
  }

  List<Widget> _buildQuoteConfirmation({
    required ThemeData theme,
    required AppState state,
    required TradeQuote quote,
    required int owned,
  }) {
    final remaining = quote.remainingAt(widget.controller.now());
    final seconds = remaining.inMilliseconds <= 0
        ? 0
        : (remaining.inMilliseconds / 1000).ceil();

    return [
      _MessageBox(
        message: 'Price held for this order · ${seconds}s left',
        icon: Icons.lock_clock_outlined,
        color: theme.colorScheme.primaryContainer,
        textColor: theme.colorScheme.onPrimaryContainer,
      ),
      const SizedBox(height: 12),
      _InfoRow(label: 'Held price', value: '${formatGc(quote.unitPrice)} GC'),
      const SizedBox(height: 8),
      _InfoRow(label: 'Quantity', value: '${quote.quantity}'),
      const SizedBox(height: 8),
      _InfoRow(
        label: _isBuy ? 'Total cost' : 'Estimated proceeds',
        value: '${formatGc(quote.total)} GC',
        emphasize: true,
      ),
      const SizedBox(height: 8),
      if (_isBuy)
        _InfoRow(
          label: 'Wallet balance now',
          value: '${formatGc(state.wallet)} GC',
        )
      else
        _InfoRow(label: 'Units owned now', value: '$owned'),
      const SizedBox(height: 16),
      Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: _editQuantity,
              child: const Text('Edit quantity'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: FilledButton(
              key: const ValueKey('trade-confirm-button'),
              onPressed: _confirm,
              child: Text(_isBuy ? 'Confirm purchase' : 'Confirm sale'),
            ),
          ),
        ],
      ),
    ];
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool emphasize;
  final Color? valueColor;

  const _InfoRow({
    required this.label,
    required this.value,
    this.emphasize = false,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: .start,
      children: [
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          value,
          style:
              (emphasize
                      ? theme.textTheme.titleMedium
                      : theme.textTheme.bodyMedium)
                  ?.copyWith(
                    fontWeight: emphasize ? FontWeight.w700 : FontWeight.w600,
                    color: valueColor,
                  ),
        ),
      ],
    );
  }
}

class _MessageBox extends StatelessWidget {
  final String message;
  final IconData icon;
  final Color color;
  final Color textColor;

  const _MessageBox({
    super.key,
    required this.message,
    required this.icon,
    required this.color,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: .start,
        children: [
          Icon(icon, size: 18, color: textColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: textColor),
            ),
          ),
        ],
      ),
    );
  }
}
