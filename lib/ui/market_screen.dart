import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../domain/catalog.dart';
import '../domain/formatting.dart';
import '../domain/models.dart';
import 'theme.dart';
import 'widgets.dart';

enum _MarketSort { name, price, change }

class MarketScreen extends StatelessWidget {
  final GrainStockController controller;
  final ValueChanged<String> onOpenGrain;

  const MarketScreen({
    super.key,
    required this.controller,
    required this.onOpenGrain,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: Padding(
            padding: pagePadding,
            child: Column(
              crossAxisAlignment: .stretch,
              children: [
                const Text(
                  'Market',
                  style: TextStyle(
                    color: ink,
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                  ),
                ),
                if (controller.state.preferences.showHelperText) ...[
                  const SizedBox(height: 4),
                  const Text(
                    'Prices update about every 5 seconds. Tap a grain to see its chart and trade.',
                    style: TextStyle(color: muted, fontSize: 12, height: 1.4),
                  ),
                ],
                const SizedBox(height: 14),
                MarketContent(controller: controller, onOpenGrain: onOpenGrain),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Search, sort and compact grain rows without an outer scroll view.
class MarketContent extends StatefulWidget {
  final GrainStockController controller;
  final ValueChanged<String> onOpenGrain;

  const MarketContent({
    super.key,
    required this.controller,
    required this.onOpenGrain,
  });

  @override
  State<MarketContent> createState() => _MarketContentState();
}

class _MarketContentState extends State<MarketContent> {
  final TextEditingController _search = TextEditingController();
  _MarketSort _sort = .name;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.controller.state;
    final prefs = state.preferences;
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

    return Column(
      crossAxisAlignment: .stretch,
      children: [
        TextField(
          key: const ValueKey('market-search'),
          controller: _search,
          style: const TextStyle(color: ink, fontSize: 14),
          decoration: InputDecoration(
            hintText: 'Search by name or symbol',
            prefixIcon: const Icon(Icons.search, size: 20, color: muted),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            suffixIcon: _search.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    icon: const Icon(Icons.clear, size: 19, color: muted),
                    onPressed: () {
                      _search.clear();
                      setState(() {});
                    },
                  ),
            border: const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(999)),
              borderSide: BorderSide(color: hairline),
            ),
            enabledBorder: const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(999)),
              borderSide: BorderSide(color: hairline),
            ),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 6),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              const Text('Sort', style: TextStyle(color: muted, fontSize: 12)),
              const SizedBox(width: 8),
              _SortChip(
                label: 'Name',
                selected: _sort == .name,
                onTap: () => setState(() => _sort = .name),
              ),
              const SizedBox(width: 6),
              _SortChip(
                label: 'Price',
                selected: _sort == .price,
                onTap: () => setState(() => _sort = .price),
              ),
              const SizedBox(width: 6),
              _SortChip(
                label: '% Change',
                selected: _sort == .change,
                onTap: () => setState(() => _sort = .change),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        if (visible.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 28),
            child: Text(
              'No grains match "${_search.text.trim()}". '
              'Try another name or symbol.',
              textAlign: .center,
              style: const TextStyle(color: muted, fontSize: 13),
            ),
          )
        else
          for (var i = 0; i < visible.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            _GrainRow(
              key: ValueKey('grain-card-${visible[i].symbol}'),
              grain: visible[i],
              price:
                  state.prices[visible[i].symbol] ?? visible[i].startingPrice,
              change: changeOf(visible[i]),
              points: state.priceHistory[visible[i].symbol] ?? const [],
              held: state.holdings[visible[i].symbol]?.units ?? 0,
              hideBalances: prefs.hideBalances,
              showSparklines: prefs.showSparklines,
              showHelperText: prefs.showHelperText,
              onTap: () => widget.onOpenGrain(visible[i].symbol),
            ),
          ],
      ],
    );
  }
}

class _SortChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SortChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      labelStyle: TextStyle(
        color: selected ? background : ink,
        fontSize: 12,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      ),
      side: BorderSide(color: selected ? amber : hairline),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
  }
}

class _GrainRow extends StatelessWidget {
  final Grain grain;
  final int price;
  final double change;
  final List<PricePoint> points;
  final int held;
  final bool hideBalances;
  final bool showSparklines;
  final bool showHelperText;
  final VoidCallback onTap;

  const _GrainRow({
    super.key,
    required this.grain,
    required this.price,
    required this.change,
    required this.points,
    required this.held,
    required this.hideBalances,
    required this.showSparklines,
    required this.showHelperText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final percent = change * 100;
    final changeColor = percent > 0
        ? gain
        : percent < 0
        ? loss
        : muted;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Row(
            children: [
              GrainAvatar(grain: grain, size: 36),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  mainAxisSize: .min,
                  children: [
                    Text(
                      grain.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      showHelperText && held > 0
                          ? '${grain.symbol} · You own $held'
                          : grain.symbol,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: muted, fontSize: 11),
                    ),
                  ],
                ),
              ),
              if (showSparklines) ...[
                const SizedBox(width: 8),
                SessionSparkline(
                  key: ValueKey('sparkline-${grain.symbol}'),
                  points: points,
                  width: 52,
                  height: 26,
                ),
              ],
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: .end,
                mainAxisSize: .min,
                children: [
                  Text(
                    gcText(hideBalances, price),
                    style: const TextStyle(
                      color: ink,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    formatPercent(percent),
                    style: TextStyle(
                      color: changeColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
