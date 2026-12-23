import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../domain/formatting.dart';
import '../domain/input_validation.dart';
import '../domain/models.dart';
import '../domain/result.dart';
import 'widgets.dart';

class WalletScreen extends StatefulWidget {
  final GrainStockController controller;

  const WalletScreen({super.key, required this.controller});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  final TextEditingController _amount = TextEditingController();
  String? _error;
  String? _success;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _submit() {
    final parsed = parseDepositInput(_amount.text);
    switch (parsed) {
      case Err(:final message):
        setState(() {
          _error = message;
          _success = null;
        });
      case Ok(:final value):
        final result = widget.controller.deposit(_amount.text);
        switch (result) {
          case Ok():
            _amount.clear();
            setState(() {
              _error = null;
              _success = 'Added ${formatGc(value)} GC (simulated).';
            });
          case Err(:final message):
            setState(() {
              _error = message;
              _success = null;
            });
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = widget.controller.state;
    final parsed = _amount.text.trim().isEmpty
        ? null
        : parseDepositInput(_amount.text);

    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: .stretch,
              children: [
                Text(
                  'Wallet',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: .start,
                      children: [
                        Text(
                          'Wallet balance',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${formatGc(state.wallet)} GC',
                          key: const ValueKey('wallet-balance'),
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '₹1 of simulated deposit = 1 GC. Demo only, no real money.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: .stretch,
                      children: [
                        Text(
                          'Add demo coins',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Enter an amount in rupees. The GC preview updates as you type. '
                          'No payment is made.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          key: const ValueKey('deposit-input'),
                          controller: _amount,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.done,
                          decoration: const InputDecoration(
                            labelText: 'Amount in rupees (₹)',
                            prefixText: '₹ ',
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (_) {
                            setState(() {
                              _error = null;
                              _success = null;
                            });
                          },
                          onSubmitted: (_) => _submit(),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Maximum 100,000 GC per transaction.',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        if (parsed is Ok<int>) ...[
                          const SizedBox(height: 10),
                          Container(
                            key: const ValueKey('deposit-preview'),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.swap_horiz,
                                  size: 18,
                                  color: theme.colorScheme.onPrimaryContainer,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Preview: ${formatRupees(parsed.value)} → '
                                    '${formatGc(parsed.value)} GC',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color:
                                          theme.colorScheme.onPrimaryContainer,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        if (_error != null) ...[
                          const SizedBox(height: 10),
                          Text(
                            _error!,
                            key: const ValueKey('deposit-error'),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.error,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                        if (_success != null) ...[
                          const SizedBox(height: 10),
                          Text(
                            _success!,
                            key: const ValueKey('deposit-success'),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.green.shade700,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        FilledButton(
                          key: const ValueKey('deposit-submit'),
                          onPressed: _submit,
                          child: const Text('Add demo coins'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Text(
                      'History',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Newest first',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (state.history.isEmpty)
                  const EmptyStateCard(
                    icon: Icons.receipt_long_outlined,
                    title: 'No history yet',
                    message:
                        'Add demo coins or buy grain from the Market. '
                        'Your deposits, buys and sells will appear here, newest first.',
                  )
                else
                  ...state.history.reversed.map(
                    (entry) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _HistoryTile(entry: entry),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final HistoryEntry entry;

  const _HistoryTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (
      icon,
      title,
      subtitle,
      trailing,
      trailingColor,
    ) = switch (entry.type) {
      HistoryType.deposit => (
        Icons.account_balance_wallet_outlined,
        'Simulated deposit',
        formatTimestamp(entry.at),
        '+${formatGc(entry.amount)} GC',
        theme.colorScheme.primary,
      ),
      HistoryType.buy => (
        Icons.shopping_cart_outlined,
        'Bought ${entry.quantity} ${entry.symbol}',
        '${formatTimestamp(entry.at)} · ${formatGc(entry.unitPrice ?? 0)} GC each · '
            'Total ${formatGc(entry.amount)} GC',
        '-${formatGc(entry.amount)} GC',
        theme.colorScheme.onSurface,
      ),
      HistoryType.sell => (
        Icons.sell_outlined,
        'Sold ${entry.quantity} ${entry.symbol}',
        '${formatTimestamp(entry.at)} · ${formatGc(entry.unitPrice ?? 0)} GC each · '
            'Realized ${formatSignedGc(entry.realizedPl ?? 0)}',
        '+${formatGc(entry.amount)} GC',
        theme.colorScheme.primary,
      ),
    };

    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.surfaceContainerHighest,
          foregroundColor: theme.colorScheme.onSurfaceVariant,
          child: Icon(icon, size: 20),
        ),
        title: Text(
          title,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(subtitle, style: theme.textTheme.labelSmall),
        trailing: Text(
          trailing,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: trailingColor,
          ),
        ),
      ),
    );
  }
}
