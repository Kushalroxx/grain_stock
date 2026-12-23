import 'package:material_ui/material_ui.dart';

import '../domain/grain.dart';
import '../state/grain_store.dart';
import 'shared_widgets.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({required this.store, super.key});

  final GrainStore store;

  @override
  Widget build(BuildContext context) {
    final history = store.transactions.toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return ListView(
      padding: pagePadding,
      children: [
        const SizedBox(height: 8),
        const Text(
          'Activity',
          style: TextStyle(
            color: inkColor,
            fontSize: 26,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'A read-only record of deposits and completed trades.',
          style: TextStyle(color: mutedColor),
        ),
        const SizedBox(height: 18),
        if (history.isEmpty)
          const EmptyState(
            icon: Icons.receipt_long_outlined,
            title: 'No activity yet',
            message: 'Your simulated deposits, purchases and sales will show up here once completed.',
          )
        else
          ...history.map(
            (transaction) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _TransactionCard(transaction: transaction),
            ),
          ),
      ],
    );
  }
}

class _TransactionCard extends StatelessWidget {
  const _TransactionCard({required this.transaction});

  final GrainTransaction transaction;

  @override
  Widget build(BuildContext context) {
    final isDeposit = transaction.type == TransactionType.deposit;
    final grain = transaction.grainId == null
        ? null
        : Grain.byId(transaction.grainId!);
    final title = switch (transaction.type) {
      TransactionType.deposit => 'Demo deposit',
      TransactionType.buy => 'Bought ${grain!.name}',
      TransactionType.sell => 'Sold ${grain!.name}',
    };
    final prefix = transaction.type == TransactionType.buy ? '−' : '+';
    final timestamp = transaction.timestamp;
    final date =
        '${_month(timestamp.month)} ${timestamp.day}, ${timestamp.year} · '
        '${timestamp.hour.toString().padLeft(2, '0')}:'
        '${timestamp.minute.toString().padLeft(2, '0')}';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: isDeposit
                    ? const Color(0xFFEAF3EC)
                    : transaction.type == TransactionType.buy
                    ? const Color(0xFFF0F2EB)
                    : const Color(0xFFE9F2F5),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                isDeposit
                    ? Icons.add
                    : transaction.type == TransactionType.buy
                    ? Icons.north_east
                    : Icons.south_west,
                color: greenColor,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: inkColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isDeposit
                        ? date
                        : '${transaction.quantity} units × ${formatGc(transaction.unitPrice!)} · $date',
                    style: const TextStyle(color: mutedColor, fontSize: 11),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '$prefix${formatGc(transaction.amount)}',
              style: TextStyle(
                color: transaction.type == TransactionType.buy
                    ? inkColor
                    : pnlColor(transaction.amount),
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _month(int month) => const [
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
  ][month - 1];
}
