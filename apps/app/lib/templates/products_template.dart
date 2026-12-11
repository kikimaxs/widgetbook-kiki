import 'package:flutter/material.dart';

import '../demo/demo_store.dart';
import '../kasir_umkm/app/theme.dart';
import '../kasir_umkm/core/l10n/strings.dart';
import '../kasir_umkm/core/money/money.dart';
import '../kasir_umkm/ui/widgets.dart';

class ProductsTemplate extends StatefulWidget {
  const ProductsTemplate({super.key, required this.store});
  final DemoStore store;

  @override
  State<ProductsTemplate> createState() => _ProductsTemplateState();
}

class _ProductsTemplateState extends State<ProductsTemplate> {
  final _search = TextEditingController();
  bool _lowOnly = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) {
          final query = _search.text.trim().toLowerCase();
          final list = widget.store.products.where((p) => p.name.toLowerCase().contains(query) && (!_lowOnly || p.isLow)).toList();
          return Scaffold(
            appBar: AppBar(title: Text(S.t('product.title'))),
            body: Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(Tok.gutter, 8, Tok.gutter, 4),
                child: TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(hintText: S.t('product.searchPlaceholder'), prefixIcon: const Icon(Icons.search)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Tok.gutter),
                child: Row(children: [
                  ChoiceChip(label: Text(S.t('product.filterAll')), selected: !_lowOnly, onSelected: (_) => setState(() => _lowOnly = false)),
                  const SizedBox(width: 8),
                  ChoiceChip(label: Text(S.t('product.filterLow')), selected: _lowOnly, onSelected: (_) => setState(() => _lowOnly = true)),
                ]),
              ),
              Expanded(
                child: list.isEmpty
                    ? EmptyState(icon: Icons.inventory_2_outlined, title: S.t('product.searchEmpty'))
                    : ListView.separated(
                        itemCount: list.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, i) {
                          final p = list[i];
                          final status = p.stock == 0 ? S.t('stock.out') : (p.isLow ? S.t('stock.low') : null);
                          return ListTile(
                            minVerticalPadding: 10,
                            leading: const Icon(Icons.inventory_2_outlined),
                            title: Text(p.name),
                            subtitle: Text(
                              '${S.t('pos.stock', {'count': p.stock})}${status == null ? '' : ' · $status'}',
                              style: TextStyle(color: p.isLow ? Tok.warning : Tok.onSurfaceMuted),
                            ),
                            trailing: Text(formatRupiah(p.price), style: Tok.money),
                          );
                        },
                      ),
              ),
            ]),
          );
        },
      );
}
