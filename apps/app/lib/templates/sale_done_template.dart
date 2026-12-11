import 'package:flutter/material.dart';

import '../kasir_umkm/app/theme.dart';
import '../kasir_umkm/core/barcode/barcode_rules.dart';
import '../kasir_umkm/core/l10n/strings.dart';
import '../kasir_umkm/core/money/money.dart';
import '../kasir_umkm/core/money/pricing.dart';
import '../kasir_umkm/core/time/clock.dart';
import '../kasir_umkm/features/receipt/data/receipt.dart';
import '../kasir_umkm/features/receipt/presentation/receipt_view.dart';

class SaleDoneTemplate extends StatefulWidget {
  const SaleDoneTemplate({super.key, required this.receipt, required this.onNewSale});
  final ReceiptData receipt;
  final VoidCallback onNewSale;

  @override
  State<SaleDoneTemplate> createState() => _SaleDoneTemplateState();
}

class _SaleDoneTemplateState extends State<SaleDoneTemplate> {
  bool _showReceipt = false;

  @override
  Widget build(BuildContext context) {
    final r = widget.receipt;
    return Scaffold(
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(Tok.gutter), children: [
          const SizedBox(height: 16),
          const Icon(Icons.check_circle, size: 56, color: Tok.success),
          const SizedBox(height: 8),
          Text(S.t('sale.saved'), textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          if (r.method == PaymentMethod.cash) ...[
            Text(S.t('sale.change'), textAlign: TextAlign.center, style: const TextStyle(color: Tok.onSurfaceMuted)),
            Text(formatRupiah(r.changeAmount), textAlign: TextAlign.center, style: Tok.moneyXl),
          ] else ...[
            Text(formatRupiah(r.grandTotal), textAlign: TextAlign.center, style: Tok.moneyXl),
            const SizedBox(height: 8),
            Text(S.t('pay.fundsCheckedBy', {'name': r.cashierName, 'time': formatDateTime(r.soldAt, r.timezone)}), textAlign: TextAlign.center),
          ],
          const SizedBox(height: 8),
          Text(S.t('sale.number', {'number': formatReceiptNumber(r.receiptNumber)}), textAlign: TextAlign.center, style: Tok.money.copyWith(fontSize: 16)),
          const SizedBox(height: 20),
          TextButton(onPressed: () => setState(() => _showReceipt = !_showReceipt), child: Text(S.t('sale.viewReceipt'))),
          if (_showReceipt) ReceiptView(data: r),
          const SizedBox(height: 16),
          FilledButton(onPressed: widget.onNewSale, child: Text(S.t('sale.newSale'))),
        ]),
      ),
    );
  }
}
