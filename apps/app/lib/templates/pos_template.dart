import 'package:flutter/material.dart';

import '../demo/demo_store.dart';
import '../kasir_umkm/app/theme.dart';
import '../kasir_umkm/core/l10n/strings.dart';
import '../kasir_umkm/core/money/money.dart';
import '../kasir_umkm/ui/widgets.dart';

class PosTemplate extends StatefulWidget {
  const PosTemplate({super.key, required this.store, required this.onOpenCart, required this.onPay});
  final DemoStore store;
  final VoidCallback onOpenCart;
  final VoidCallback onPay;

  @override
  State<PosTemplate> createState() => _PosTemplateState();
}

class _PosTemplateState extends State<PosTemplate> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) {
          final store = widget.store;
          final query = _search.text.trim();
          final list = store.products.where((p) => p.name.toLowerCase().contains(query.toLowerCase())).toList();
          return Scaffold(
            appBar: AppBar(title: Text(S.t('pos.title'))),
            body: Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(Tok.gutter, 8, Tok.gutter, 8),
                child: TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(hintText: S.t('pos.searchPlaceholder'), prefixIcon: const Icon(Icons.search)),
                ),
              ),
              Expanded(
                child: list.isEmpty
                    ? EmptyState(
                        icon: Icons.search_off,
                        title: S.t('pos.searchEmpty', {'query': query}),
                        action: S.t('pos.clearSearch'),
                        onAction: () => setState(_search.clear),
                      )
                    : ListView.separated(
                        itemCount: list.length,
                        separatorBuilder: (_, _) => const Divider(),
                        itemBuilder: (context, i) => _ProductRow(
                          product: list[i],
                          inCart: store.cart[list[i]] ?? 0,
                          onTap: () {
                            if (!store.add(list[i])) showToast(context, S.t('pos.cart.qtyMax', {'count': list[i].stock}));
                          },
                        ),
                      ),
              ),
              CartBar(store: store, onOpenCart: widget.onOpenCart, onPay: widget.onPay),
            ]),
          );
        },
      );
}

class _ProductRow extends StatelessWidget {
  const _ProductRow({required this.product, required this.inCart, required this.onTap});
  final DemoProduct product;
  final int inCart;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final out = product.stock <= 0;
    return ListTile(
      minTileHeight: 56,
      enabled: !out,
      onTap: onTap,
      leading: const Icon(Icons.inventory_2_outlined),
      title: Text(product.name, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
        Text(formatRupiah(product.price), style: Tok.money.copyWith(fontSize: 14, color: out ? Tok.onDisabled : Tok.onSurface)),
        Text(S.t('pos.stock', {'count': product.stock}), style: const TextStyle(fontSize: 13, color: Tok.onSurfaceMuted)),
        if (out)
          StockChip(S.t('stock.out'), Tok.dangerContainer, Tok.onDangerContainer)
        else if (product.isLow)
          StockChip(S.t('stock.low'), Tok.warningContainer, Tok.onWarningContainer),
      ]),
      trailing: inCart > 0 ? CircleAvatar(radius: 14, backgroundColor: Tok.accent, child: Text('$inCart', style: const TextStyle(color: Colors.white, fontSize: 13))) : null,
    );
  }
}

class StockChip extends StatelessWidget {
  const StockChip(this.text, this.background, this.foreground, {super.key});
  final String text;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(Tok.radiusSm)),
        child: Text(text, style: TextStyle(color: foreground, fontSize: 12, fontWeight: FontWeight.w600)),
      );
}

class CartBar extends StatelessWidget {
  const CartBar({super.key, required this.store, required this.onOpenCart, required this.onPay});
  final DemoStore store;
  final VoidCallback onOpenCart;
  final VoidCallback onPay;

  @override
  Widget build(BuildContext context) {
    final empty = store.cart.isEmpty;
    return Material(
      color: Tok.surface,
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(Tok.gutter),
        child: Row(children: [
          Expanded(
            child: InkWell(
              onTap: empty ? null : onOpenCart,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(empty ? S.t('pos.cart.empty') : S.t('pos.cart.items', {'count': store.itemCount}), style: const TextStyle(color: Tok.onSurfaceMuted)),
                if (!empty) Text(formatRupiah(store.total), style: Tok.moneyLg.copyWith(fontSize: 22)),
                if (!empty) Text(S.t('pos.cart.view'), style: const TextStyle(color: Tok.accent, fontWeight: FontWeight.w600)),
              ]),
            ),
          ),
          FilledButton(onPressed: empty ? null : onPay, child: Text(S.t('pos.cart.pay'))),
        ]),
      ),
    );
  }
}
