import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../demo/demo_store.dart';
import '../kasir_umkm/app/theme.dart';
import '../kasir_umkm/core/l10n/strings.dart';
import '../kasir_umkm/core/money/money.dart';
import '../kasir_umkm/core/money/pricing.dart';
import '../kasir_umkm/features/receipt/data/receipt.dart';
import '../kasir_umkm/ui/widgets.dart';

class PaymentTemplate extends StatefulWidget {
  const PaymentTemplate({super.key, required this.store, required this.onPaid});
  final DemoStore store;
  final ValueChanged<ReceiptData> onPaid;

  @override
  State<PaymentTemplate> createState() => _PaymentTemplateState();
}

class _PaymentTemplateState extends State<PaymentTemplate> {
  PaymentMethod _method = PaymentMethod.cash;
  final _received = TextEditingController();
  bool _showShort = false;

  @override
  void dispose() {
    _received.dispose();
    super.dispose();
  }

  int? get _receivedValue {
    final p = parseMoney(_received.text);
    return p is MoneyOk ? p.value : null;
  }

  void _save() {
    final paid = _method == PaymentMethod.cash ? _receivedValue : widget.store.total;
    final receipt = paid == null ? null : widget.store.pay(_method, paid);
    if (receipt == null) {
      setState(() => _showShort = true);
      return;
    }
    widget.onPaid(receipt);
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.store.total;
    if (widget.store.cart.isEmpty) {
      return Scaffold(appBar: AppBar(title: Text(S.t('pay.title'))), body: EmptyState(title: S.t('pos.cart.empty')));
    }
    final received = _receivedValue;
    final cash = _method == PaymentMethod.cash;
    final change = (cash && received != null && received >= total) ? received - total : null;
    final short = cash && received != null && received < total ? total - received : null;

    return Scaffold(
      appBar: AppBar(title: Text(S.t('pay.title'))),
      body: Column(children: [
        Expanded(
          child: ListView(padding: const EdgeInsets.all(Tok.gutter), children: [
            Text(S.t('pay.total'), textAlign: TextAlign.center, style: const TextStyle(color: Tok.onSurfaceMuted)),
            Text(formatRupiah(total), textAlign: TextAlign.center, style: Tok.moneyXl),
            const SizedBox(height: 28),
            SegmentedButton<PaymentMethod>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: PaymentMethod.cash, label: Text(S.t('pay.methodCash'))),
                ButtonSegment(value: PaymentMethod.transfer, label: Text(S.t('pay.methodTransfer'))),
                ButtonSegment(value: PaymentMethod.qris, label: Text(S.t('pay.methodQris'))),
              ],
              selected: {_method},
              onSelectionChanged: (v) => setState(() => _method = v.first),
            ),
            const SizedBox(height: 16),
            if (cash) ...[
              TextField(
                controller: _received,
                keyboardType: TextInputType.number,
                inputFormatters: [_MoneyFormatter()],
                onChanged: (_) => setState(() => _showShort = false),
                style: Tok.moneyLg,
                decoration: InputDecoration(
                  labelText: S.t('pay.received'),
                  prefixText: 'Rp ',
                  errorText: _showShort && (received == null || received < total) ? S.t('pay.shortError', {'amount': formatRupiah(total - (received ?? 0))}) : null,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, children: [
                ActionChip(label: Text(S.t('pay.exact')), onPressed: () => setState(() => _received.text = formatNumber(total))),
                for (final o in quickCashOptions(total)) ActionChip(label: Text(formatNumber(o)), onPressed: () => setState(() => _received.text = formatNumber(o))),
              ]),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(child: Text(short != null ? S.t('pay.short', {'amount': formatRupiah(short)}) : S.t('pay.change'), style: TextStyle(fontWeight: FontWeight.w600, color: short != null ? Tok.danger : Tok.onSurface))),
                Text(short != null ? '' : (change == null ? '-' : formatRupiah(change)), style: Tok.moneyLg),
              ]),
            ] else
              InfoBanner('${S.t('pay.nonCashAmount', {'amount': formatRupiah(total)})}\n${S.t('pay.nonCashNote')}'),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(Tok.gutter),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            FilledButton(onPressed: _save, child: Text(cash ? S.t('pay.save') : S.t('pay.nonCashSave'))),
            if (!cash) ...[
              const SizedBox(height: 8),
              Text(S.t('pay.fundsNotYet'), textAlign: TextAlign.center, style: const TextStyle(color: Tok.onSurfaceMuted, fontSize: 13)),
            ],
          ]),
        ),
      ]),
    );
  }
}

class _MoneyFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final text = formatMoneyInput(newValue.text);
    if (text.length > 15) return oldValue;
    return TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
  }
}
