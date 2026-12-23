import 'package:material_ui/material_ui.dart';

import '../domain/grain.dart';

const inkColor = Color(0xFF17231C);
const mutedColor = Color(0xFF77827B);
const greenColor = Color(0xFF176B43);
const pagePadding = EdgeInsets.fromLTRB(20, 8, 20, 28);
const pageGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFFEAF2FA), Color(0xFFF3F8F8), Color(0xFFEAF6EF)],
  stops: [0, .54, 1],
);
const grainStockLogoAsset = 'assets/images/grainstock_logo.png';

class AppBackdrop extends StatelessWidget {
  const AppBackdrop({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(gradient: pageGradient),
    child: child,
  );
}

class GrainStockLogo extends StatelessWidget {
  const GrainStockLogo({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Grain Stock logo',
    child: ClipRRect(
      borderRadius: BorderRadius.circular(size * .28),
      child: Image.asset(
        grainStockLogoAsset,
        width: size,
        height: size,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
      ),
    ),
  );
}

String formatGc(num amount) =>
    '${amount < 0 ? '−' : ''}GC ${amount.abs().toStringAsFixed(2)}';

String formatCompact(num amount) {
  if (amount.abs() >= 1000000) {
    return '${(amount / 1000000).toStringAsFixed(1)}M';
  }
  if (amount.abs() >= 10000) {
    return '${(amount / 1000).toStringAsFixed(1)}k';
  }
  return amount.toStringAsFixed(2);
}

Color pnlColor(num amount) =>
    amount >= 0 ? const Color(0xFF177245) : const Color(0xFFCB4E45);

class SectionHeading extends StatelessWidget {
  const SectionHeading(this.title, {super.key, this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12, top: 8),
    child: Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: inkColor,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (action != null)
          TextButton(onPressed: onAction, child: Text(action!)),
      ],
    ),
  );
}

class MetricTile extends StatelessWidget {
  const MetricTile({
    required this.label,
    required this.value,
    super.key,
    this.subtitle,
    this.valueColor,
    this.icon,
    this.onTap,
  });

  final String label;
  final String value;
  final String? subtitle;
  final Color? valueColor;
  final IconData? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    elevation: onTap == null ? 0 : .7,
    shadowColor: const Color(0x12344E4B),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: const BorderSide(color: Color(0xFFE5ECEE)),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (icon != null) ...[
                  Container(
                    width: 27,
                    height: 27,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF4EE),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    alignment: Alignment.center,
                    child: Icon(icon, size: 15, color: greenColor),
                  ),
                  const SizedBox(width: 7),
                ],
                Expanded(
                  child: Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: mutedColor,
                      height: 1.2,
                    ),
                  ),
                ),
                if (onTap != null)
                  const Icon(
                    Icons.arrow_forward,
                    size: 14,
                    color: mutedColor,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: TextStyle(
                  color: valueColor ?? inkColor,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle!,
                style: const TextStyle(fontSize: 11, color: mutedColor),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

class GrainAvatar extends StatelessWidget {
  const GrainAvatar({required this.grain, super.key, this.size = 46});

  final Grain grain;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: const Color(0xFFEAF3EC),
      borderRadius: BorderRadius.circular(size * .34),
    ),
    child: Icon(
      switch (grain.id) {
        'maize' => Icons.agriculture,
        'soybean' => Icons.spa,
        'millet' => Icons.eco,
        _ => Icons.grass,
      },
      color: greenColor,
      size: size * .5,
    ),
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.icon,
    required this.title,
    required this.message,
    super.key,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 28),
    child: Column(
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: const BoxDecoration(
            color: Color(0xFFEAF3EC),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: greenColor, size: 30),
        ),
        const SizedBox(height: 18),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: inkColor,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: mutedColor, height: 1.45),
        ),
        if (actionLabel != null) ...[
          const SizedBox(height: 20),
          FilledButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ],
    ),
  );
}

class PriceChange extends StatelessWidget {
  const PriceChange(this.value, {super.key});

  final double value;

  @override
  Widget build(BuildContext context) {
    final up = value >= 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: up ? const Color(0xFFE8F4EC) : const Color(0xFFFCEDEA),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '${up ? '+' : ''}${value.toStringAsFixed(2)}%',
        style: TextStyle(
          color: up ? greenColor : const Color(0xFFCB4E45),
          fontWeight: FontWeight.w700,
          fontSize: 11,
        ),
      ),
    );
  }
}