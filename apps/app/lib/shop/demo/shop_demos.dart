import 'package:flutter/material.dart';

import '../../base/adaptive_sheet.dart';
import '../../base/base_style.dart';
import '../fly_to_cart.dart';
import '../glass_panel.dart';
import '../hover_swap.dart';
import '../marquee.dart';
import '../shimmer_button.dart';
import '../sticky_buy_bar.dart';
import 'plants.dart';

void _tell(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// The shop's page: a bar with its name and a grid of cards, or one wide column of them.
class _Shop extends StatelessWidget {
  const _Shop({required this.cards, this.top, this.actions});

  final List<Widget> cards;
  final Widget? top;
  final List<Widget>? actions;
  static const tileWidth = 300.0;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Leaf & Pot'), actions: actions),
    body: Column(
      children: [
        ?top,
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final columns = (constraints.maxWidth / tileWidth).floor().clamp(1, 4);
              final width = (constraints.maxWidth - 16 * (columns + 1)) / columns;
              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [for (final card in cards) SizedBox(width: width, child: card)],
                ),
              );
            },
          ),
        ),
      ],
    ),
  );
}

/// A card: the picture, the name and price, and what can be done with it.
class _Card extends StatelessWidget {
  const _Card({required this.plant, required this.action, this.picture});

  final Plant plant;
  final Widget? picture;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      color: theme.colorScheme.surfaceContainerLowest,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          picture ?? PlantPicture(plant, height: 180),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(plant.name, style: theme.textTheme.titleMedium),
                Text(plant.priceLabel, style: theme.textTheme.bodyLarge),
                const SizedBox(height: 12),
                action,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Name and price on frosted glass over the picture.
class GlassDemo extends StatelessWidget {
  const GlassDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return _Shop(
      cards: [
        for (final plant in plants)
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              children: [
                PlantPicture(plant, height: 320),
                Positioned(
                  left: 10,
                  right: 10,
                  bottom: 10,
                  child: GlassPanel(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(plant.name, style: theme.textTheme.titleMedium),
                              Text(plant.priceLabel, style: theme.textTheme.bodyLarge),
                            ],
                          ),
                          FilledButton(
                            onPressed: () => _tell(context, '${plant.name} is in your basket'),
                            child: const Text('Buy'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// A band of light crosses the buying button.
class ShimmerDemo extends StatelessWidget {
  const ShimmerDemo({super.key});

  @override
  Widget build(BuildContext context) => _Shop(
    cards: [
      for (final plant in plants)
        _Card(
          plant: plant,
          action: ShimmerButton(
            onPressed: () => _tell(context, '${plant.name} is in your basket'),
            child: const Text('Buy now'),
          ),
        ),
    ],
  );
}

/// The picture of what was added flies into the basket, which then counts it.
class FlyToCartDemo extends StatefulWidget {
  const FlyToCartDemo({super.key});

  @override
  State<FlyToCartDemo> createState() => _FlyToCartDemoState();
}

class _FlyToCartDemoState extends State<FlyToCartDemo> {
  final _basket = GlobalKey();
  final _pictures = [for (final _ in plants) GlobalKey()];
  int _count = 0;

  Future<void> _add(BuildContext context, int i) async {
    await flyToCart(context, from: _pictures[i], to: _basket, child: PlantPicture(plants[i]));
    if (mounted) setState(() => _count++);
  }

  @override
  Widget build(BuildContext context) => _Shop(
    actions: [
      Padding(
        padding: const EdgeInsets.only(right: 16),
        child: Semantics(
          liveRegion: true,
          label: 'Basket, $_count',
          excludeSemantics: true,
          child: Badge.count(key: _basket, count: _count, child: const Icon(Icons.shopping_basket_outlined)),
        ),
      ),
    ],
    cards: [
      for (final (i, plant) in plants.indexed)
        _Card(
          plant: plant,
          picture: KeyedSubtree(key: _pictures[i], child: PlantPicture(plant, height: 180)),
          action: Builder(
            builder: (context) => FilledButton(onPressed: () => _add(context, i), child: const Text('Add to basket')),
          ),
        ),
    ],
  );
}

/// Under the pointer the picture changes to a closer one.
class HoverSwapDemo extends StatelessWidget {
  const HoverSwapDemo({super.key});

  @override
  Widget build(BuildContext context) => _Shop(
    cards: [
      for (final plant in plants)
        _Card(
          plant: plant,
          picture: HoverSwap(
            label: '${plant.name}, a closer picture',
            onTap: () {},
            picture: PlantPicture(plant, height: 220),
            closer: PlantPicture(plant, height: 220, closer: true),
          ),
          action: OutlinedButton(
            onPressed: () => _tell(context, '${plant.name} is in your basket'),
            child: const Text('Add to basket'),
          ),
        ),
    ],
  );
}

/// Offers running along the top of the shop.
class MarqueeDemo extends StatelessWidget {
  const MarqueeDemo({super.key});

  static const offers = ['Free delivery over \$40', 'Three small pots for \$30', 'Repotting day every Saturday'];

  @override
  Widget build(BuildContext context) => _Shop(
    top: const Marquee(messages: offers),
    cards: [
      for (final plant in plants)
        _Card(
          plant: plant,
          action: OutlinedButton(
            onPressed: () => _tell(context, '${plant.name} is in your basket'),
            child: const Text('Add to basket'),
          ),
        ),
    ],
  );
}

/// The details of a plant open over the shop, without leaving it.
class QuickViewDemo extends StatelessWidget {
  const QuickViewDemo({super.key});

  Future<void> _open(BuildContext context, Plant plant) async {
    final added = await showAdaptiveSheet<bool>(
      context,
      title: plant.name,
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(borderRadius: BorderRadius.circular(12), child: PlantPicture(plant, height: 220)),
          const SizedBox(height: 16),
          Text(plant.priceLabel, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(plant.about, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
      action: (context) =>
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Add to basket')),
    );
    if (added == true && context.mounted) _tell(context, '${plant.name} is in your basket');
  }

  @override
  Widget build(BuildContext context) => _Shop(
    cards: [
      for (final plant in plants)
        _Card(
          plant: plant,
          action: Builder(
            builder: (context) =>
                OutlinedButton(onPressed: () => _open(context, plant), child: const Text('Quick view')),
          ),
        ),
    ],
  );
}

/// A product page whose buying button stays put while the details scroll.
class StickyBuyDemo extends StatelessWidget {
  const StickyBuyDemo({super.key});

  static const _care = [
    ('Light', 'Bright, out of the midday sun. Turn the pot now and then so it grows evenly.'),
    ('Water', 'When the top of the soil is dry to the touch. Less in winter.'),
    ('Soil', 'A loose potting mix that drains well. The pot has a hole and a saucer.'),
    ('Warmth', 'An ordinary room suits it. Keep it away from cold draughts.'),
    ('Delivery', 'Wrapped upright in paper, with the soil covered, within three days.'),
    ('Returns', 'Arrived unwell? Send a picture within two weeks for a new one.'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final plant = plants.first;
    return Scaffold(
      appBar: AppBar(title: const Text('Leaf & Pot')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ClipRRect(borderRadius: BorderRadius.circular(16), child: PlantPicture(plant, height: 320)),
                  const SizedBox(height: 20),
                  Semantics(header: true, child: Text(plant.name, style: theme.textTheme.headlineMedium)),
                  const SizedBox(height: 8),
                  Text(plant.about, style: theme.textTheme.bodyLarge),
                  for (final (heading, text) in _care) ...[
                    const SizedBox(height: 24),
                    Text(heading, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(text, style: theme.textTheme.bodyLarge),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Builder(
        builder: (context) => StickyBuyBar(
          price: plant.priceLabel,
          action: FilledButton(
            style: FilledButton.styleFrom(minimumSize: Size(isWide(context) ? 240 : 180, 48)),
            onPressed: () => _tell(context, '${plant.name} is in your basket'),
            child: const Text('Add to basket'),
          ),
        ),
      ),
    );
  }
}
