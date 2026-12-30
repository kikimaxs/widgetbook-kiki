import 'package:flutter/material.dart';

/// The price and the buying button, held at the foot of a product page while its details scroll above.
class StickyBuyBar extends StatelessWidget {
  const StickyBuyBar({super.key, required this.price, required this.action});

  final String price;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surfaceContainerLowest,
      shape: Border(top: BorderSide(color: theme.colorScheme.outlineVariant)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 16,
            runSpacing: 8,
            children: [
              Text(price, style: theme.textTheme.titleLarge),
              action,
            ],
          ),
        ),
      ),
    );
  }
}
