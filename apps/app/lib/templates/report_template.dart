import 'package:flutter/material.dart';

import '../demo/demo_store.dart';
import '../kasir_umkm/app/theme.dart';
import '../kasir_umkm/core/l10n/strings.dart';
import '../kasir_umkm/core/money/money.dart';
import '../kasir_umkm/core/money/pricing.dart';
import '../kasir_umkm/core/time/clock.dart';
import '../kasir_umkm/ui/widgets.dart';

class ReportTemplate extends StatelessWidget {
  const ReportTemplate({super.key, required this.store});
  final DemoStore store;

  String _method(PaymentMethod m) => switch (m) {
        PaymentMethod.cash => S.t('pay.methodCash'),
        PaymentMethod.transfer => S.t('pay.methodTransfer'),
        PaymentMethod.qris => S.t('pay.methodQris'),
      };

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [Expanded(child: Text(label)), Text(value, style: Tok.money)]),
      );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final today = formatBusinessDate(businessDateOf(DateTime.now()));
          final quantities = <String, int>{};
          final totals = <String, int>{};
          for (final sale in store.sales) {
            for (final i in sale.items) {
              quantities[i.name] = (quantities[i.name] ?? 0) + i.quantity;
              totals[i.name] = (totals[i.name] ?? 0) + i.lineTotal;
            }
          }
          final top = quantities.keys.toList()..sort((a, b) => quantities[b]!.compareTo(quantities[a]!));
          return Scaffold(
            appBar: AppBar(title: Text(S.t('report.title'))),
            body: store.sales.isEmpty
                ? EmptyState(icon: Icons.bar_chart_outlined, title: S.t('report.emptyDay', {'date': today}))
                : ListView(padding: const EdgeInsets.all(Tok.gutter), children: [
                    Text(today, style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 12),
                    Text(S.t('report.sales'), style: const TextStyle(color: Tok.onSurfaceMuted)),
                    Text(formatRupiah(store.salesTotal), style: Tok.moneyXl),
                    const Divider(height: 24),
                    _row(S.t('report.count'), '${store.sales.length}'),
                    const SizedBox(height: 16),
                    Text(S.t('report.payments'), style: Theme.of(context).textTheme.titleSmall),
                    for (final m in PaymentMethod.values)
                      if (store.sales.any((s) => s.method == m))
                        _row(
                          '${_method(m)} (${store.sales.where((s) => s.method == m).length})',
                          formatRupiah(store.sales.where((s) => s.method == m).fold(0, (a, s) => a + s.grandTotal)),
                        ),
                    const SizedBox(height: 16),
                    Text(S.t('report.topItems'), style: Theme.of(context).textTheme.titleSmall),
                    for (final name in top.take(5)) _row('$name × ${quantities[name]}', formatRupiah(totals[name]!)),
                  ]),
          );
        },
      );
}
