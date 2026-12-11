import 'package:flutter/material.dart';

import '../demo/demo_store.dart';
import '../kasir_umkm/app/theme.dart';
import '../kasir_umkm/core/l10n/strings.dart';
import '../kasir_umkm/core/money/money.dart';
import '../kasir_umkm/ui/widgets.dart';

class CartTemplate extends StatelessWidget {
  const CartTemplate({super.key, required this.store, required this.onPay});
  final DemoStore store;
  final VoidCallback onPay;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: store,
        builder: (context, _) => Scaffold(
          appBar: AppBar(title: Text(S.t('pos.cart.title')), actions: [
            if (store.cart.isNotEmpty)
              TextButton(
                onPressed: () async {
                  final ok = await confirmDialog(context, title: S.t('pos.cart.clearTitle'), body: S.t('pos.cart.clearBody'), confirm: S.t('pos.cart.clearConfirm'), danger: true);
                  if (ok) store.clear();
                },
                child: Text(S.t('pos.cart.clear')),
              ),
          ]),
          body: store.cart.isEmpty
              ? EmptyState(icon: Icons.shopping_cart_outlined, title: S.t('pos.cart.empty'), body: S.t('pos.cart.emptyHint'))
              : Column(children: [
                  Expanded(
                    child: ListView(padding: const EdgeInsets.symmetric(vertical: 8), children: [
                      for (final e in store.cart.entries.toList()) ...[_Line(store: store, product: e.key, quantity: e.value), const Divider()],
                    ]),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(Tok.gutter),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Row(children: [
                        Expanded(child: Text(S.t('pos.cart.total'), style: const TextStyle(fontWeight: FontWeight.w700))),
                        Text(formatRupiah(store.total), style: Tok.moneyLg.copyWith(fontSize: 22)),
                      ]),
                      const SizedBox(height: 12),
                      FilledButton(onPressed: onPay, child: Text('${S.t('pos.cart.pay')} ${formatRupiah(store.total)}')),
                    ]),
                  ),
                ]),
        ),
      );
}

class _Line extends StatelessWidget {
  const _Line({required this.store, required this.product, required this.quantity});
  final DemoStore store;
  final DemoProduct product;
  final int quantity;

  @override
  Widget build(BuildContext context) {
    final name = product.name;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Tok.gutter, vertical: 4),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(name, style: const TextStyle(fontWeight: FontWeight.w600))),
          Text(formatRupiah(product.price * quantity), style: Tok.money),
        ]),
        Row(children: [
          IconButton(
            tooltip: S.t('pos.cart.dec', {'name': name}),
            onPressed: quantity <= 1 ? null : () => store.setQty(product, quantity - 1),
            icon: const Icon(Icons.remove_circle_outline),
          ),
          Text('$quantity', style: Tok.money.copyWith(fontSize: 18)),
          IconButton(
            tooltip: S.t('pos.cart.inc', {'name': name}),
            onPressed: () {
              if (!store.add(product)) showToast(context, S.t('pos.cart.qtyMax', {'count': product.stock}));
            },
            icon: const Icon(Icons.add_circle_outline),
          ),
          const Spacer(),
          IconButton(tooltip: S.t('pos.cart.removeLine', {'name': name}), onPressed: () => store.setQty(product, 0), icon: const Icon(Icons.delete_outline)),
        ]),
      ]),
    );
  }
}
