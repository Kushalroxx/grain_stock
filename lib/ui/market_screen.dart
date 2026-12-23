import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../domain/catalog.dart';
import '../domain/formatting.dart';

enum _MarketSort { name, price, change }

class MarketScreen extends StatefulWidget {
  final GrainStockController controller;
  final ValueChanged<String> onOpenGrain;

  const MarketScreen({
    super.key,
    required this.controller,
    required this.onOpenGrain,
  });

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  final TextEditingController _search = TextEditingController();
  _MarketSort _sort = .name;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = widget.controller.state;
    final query = _search.text.trim().toLowerCase();

    final visible = grains.where((grain) {
      if (query.isEmpty) return true;
      return grain.name.toLowerCase().contains(query) ||
          grain.symbol.toLowerCase().contains(query);
    }).toList();

    double changeOf(Grain grain) {
      final price = state.prices[grain.symbol] ?? grain.startingPrice;
      return (price - grain.startingPrice) / grain.startingPrice;
    }

    visible.sort((a, b) {
      final result = switch (_sort) {
        .name => a.name.compareTo(b.name),
        .price => (state.prices[a.symbol] ?? 0).compareTo(
          state.prices[b.symbol] ?? 0,
        ),
        .change => changeOf(a).compareTo(changeOf(b)),
      };
      return result != 0 ? result : a.name.compareTo(b.name);
    });

    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: .stretch,
              children: [
                Text(
                  'Market',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Prices update about every 5 seconds. Tap a grain to see its chart and trade.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  key: const ValueKey('market-search'),
                  controller: _search,
                  decoration: InputDecoration(
                    hintText: 'Search by name or symbol',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _search.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear search',
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _search.clear();
                              setState(() {});
                            },
                          ),
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Sort by',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    ChoiceChip(
                      label: const Text('Name'),
                      selected: _sort == .name,
                      onSelected: (_) => setState(() => _sort = .name),
                    ),
                    ChoiceChip(
                      label: const Text('Price'),
                      selected: _sort == .price,
                      onSelected: (_) => setState(() => _sort = .price),
                    ),
                    ChoiceChip(
                      label: const Text('% Change'),
                      selected: _sort == .change,
                      onSelected: (_) => setState(() => _sort = .change),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (visible.isEmpty)
                  Card(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'No grains match "${_search.text.trim()}". '
                        'Try another name or symbol.',
                        textAlign: .center,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  )
                else
                  ...visible.map((grain) {
                    final price =
                        state.prices[grain.symbol] ?? grain.startingPrice;
                    final change = changeOf(grain);
                    final held = state.holdings[grain.symbol]?.units ?? 0;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Card(
                        key: ValueKey('grain-card-${grain.symbol}'),
                        margin: EdgeInsets.zero,
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => widget.onOpenGrain(grain.symbol),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: .start,
                                    children: [
                                      Row(
                                        children: [
                                          Flexible(
                                            child: Text(
                                              grain.name,
                                              style: theme.textTheme.titleMedium
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: theme
                                                  .colorScheme
                                                  .surfaceContainerHighest,
                                              borderRadius:
                                                  BorderRadius.circular(5),
                                            ),
                                            child: Text(
                                              grain.symbol,
                                              style: theme.textTheme.labelSmall
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.w700,
                                                    letterSpacing: 0.4,
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        held > 0
                                            ? 'Start ${grain.startingPrice} GC · You own $held'
                                            : 'Start ${grain.startingPrice} GC',
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                              color: theme
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: .end,
                                  children: [
                                    Text(
                                      '${formatGc(price)} GC',
                                      style: theme.textTheme.titleLarge
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      formatPercent(change * 100),
                                      style: theme.textTheme.labelMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                            color: change > 0
                                                ? Colors.green.shade700
                                                : change < 0
                                                ? theme.colorScheme.error
                                                : theme
                                                      .colorScheme
                                                      .onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  Icons.chevron_right,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
