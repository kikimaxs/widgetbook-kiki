import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';

import 'demo/demo_store.dart';
import 'foundations.dart';
import 'kasir_umkm/core/api/api_exception.dart';
import 'kasir_umkm/core/l10n/strings.dart';
import 'kasir_umkm/features/receipt/data/receipt.dart';
import 'kasir_umkm/features/receipt/presentation/receipt_view.dart';
import 'kasir_umkm/ui/widgets.dart';
import 'templates/cart_template.dart';
import 'templates/cashier_flow.dart';
import 'templates/login_template.dart';
import 'templates/payment_template.dart';
import 'templates/pos_template.dart';
import 'templates/products_template.dart';
import 'templates/report_template.dart';
import 'templates/sale_done_template.dart';

void _nothing() {}

WidgetbookUseCase _case(String name, Widget Function(BuildContext) builder) => WidgetbookUseCase(name: name, builder: builder);

WidgetbookUseCase _small(String name, Widget Function(BuildContext) builder) => _case(
      name,
      (context) => Scaffold(
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Padding(padding: const EdgeInsets.all(16), child: Builder(builder: builder)),
          ),
        ),
      ),
    );

WidgetbookComponent _component(String name, List<WidgetbookUseCase> useCases) => WidgetbookComponent(name: name, useCases: useCases);

final catalog = <WidgetbookNode>[
  WidgetbookCategory(name: 'Fondasi', children: [
    _component('Warna', [_case('Token', (_) => const ColorTokens())]),
    _component('Teks', [_case('Uang', (_) => const MoneyStyles())]),
    _component('Ukuran', [_case('Sudut dan sentuh', (_) => const SizeTokens())]),
  ]),
  WidgetbookCategory(name: 'Komponen', children: [
    _component('Tombol', [
      _small('Semua jenis', (context) {
        final label = context.knobs.string(label: 'Teks', initialValue: 'Simpan');
        final onPressed = context.knobs.boolean(label: 'Aktif', initialValue: true) ? _nothing : null;
        return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 12, children: [
          FilledButton(onPressed: onPressed, child: Text(label)),
          OutlinedButton(onPressed: onPressed, child: Text(label)),
          TextButton(onPressed: onPressed, child: Text(label)),
        ]);
      }),
    ]),
    _component('Isian', [
      _small('Teks', (context) => TextField(
            decoration: InputDecoration(
              labelText: context.knobs.string(label: 'Label', initialValue: 'Nama produk'),
              errorText: context.knobs.boolean(label: 'Salah') ? 'Wajib diisi' : null,
            ),
          )),
    ]),
    _component('Banner', [
      _small('InfoBanner', (context) => InfoBanner(
            context.knobs.string(label: 'Teks', initialValue: 'Stok beberapa barang menipis.'),
            kind: context.knobs.object.dropdown(label: 'Jenis', options: BannerKind.values, labelBuilder: (k) => k.name),
            action: context.knobs.boolean(label: 'Ada aksi') ? 'Periksa' : null,
            onAction: _nothing,
          )),
    ]),
    _component('Keadaan layar', [
      _small('Kosong', (_) => EmptyState(icon: Icons.shopping_cart_outlined, title: S.t('pos.cart.empty'), body: S.t('pos.cart.emptyHint'))),
      _small('Error', (_) => const ErrorState(error: ApiException(code: 'INTERNAL', status: 500, requestId: 'REF-1234'), onRetry: _nothing)),
      _small('Tanpa koneksi', (_) => const ErrorState(offline: true, onRetry: _nothing)),
      _small('Akses ditolak', (_) => const AccessDenied(onBack: _nothing)),
      _small('Memuat', (_) => const Loading()),
    ]),
    _component('Dialog dan pesan', [
      _small('Konfirmasi', (context) => FilledButton(
            onPressed: () => confirmDialog(context, title: S.t('pos.cart.clearTitle'), body: S.t('pos.cart.clearBody'), confirm: S.t('pos.cart.clearConfirm'), danger: true),
            child: const Text('Buka dialog'),
          )),
      _small('Pesan singkat', (context) => FilledButton(onPressed: () => showToast(context, S.t('common.copied')), child: const Text('Tampilkan pesan'))),
    ]),
    _component('Struk', [_small('58 mm', (_) => SingleChildScrollView(child: ReceiptView(data: DemoStore.sold().sales.first)))]),
  ]),
  WidgetbookCategory(name: 'Layar', children: [
    _component('Login', [
      _case('Biasa', (_) => const LoginTemplate(onSignedIn: _nothing)),
      _case('Gagal masuk', (_) => LoginTemplate(onSignedIn: _nothing, error: S.t('auth.login.invalid'))),
    ]),
    _component('Jual', [
      _case('Keranjang kosong', (_) => PosTemplate(store: DemoStore(), onOpenCart: _nothing, onPay: _nothing)),
      _case('Keranjang terisi', (_) => PosTemplate(store: DemoStore.filled(), onOpenCart: _nothing, onPay: _nothing)),
    ]),
    _component('Keranjang', [
      _case('Terisi', (_) => CartTemplate(store: DemoStore.filled(), onPay: _nothing)),
      _case('Kosong', (_) => CartTemplate(store: DemoStore(), onPay: _nothing)),
    ]),
    _component('Bayar', [_case('Tunai, transfer, QRIS', (_) => const _PaymentPreview())]),
    _component('Transaksi tersimpan', [_case('Tunai', (_) => SaleDoneTemplate(receipt: DemoStore.sold().sales.first, onNewSale: _nothing))]),
    _component('Produk', [_case('Daftar', (_) => ProductsTemplate(store: DemoStore()))]),
    _component('Laporan', [
      _case('Ada penjualan', (_) => ReportTemplate(store: DemoStore.sold())),
      _case('Belum ada', (_) => ReportTemplate(store: DemoStore())),
    ]),
  ]),
  WidgetbookCategory(name: 'Alur terhubung', children: [
    _component('Kasir lengkap', [_case('Login sampai struk', (_) => const CashierFlow())]),
  ]),
];

class _PaymentPreview extends StatefulWidget {
  const _PaymentPreview();

  @override
  State<_PaymentPreview> createState() => _PaymentPreviewState();
}

class _PaymentPreviewState extends State<_PaymentPreview> {
  var _store = DemoStore.filled();
  ReceiptData? _receipt;

  @override
  Widget build(BuildContext context) {
    final receipt = _receipt;
    if (receipt == null) return PaymentTemplate(store: _store, onPaid: (r) => setState(() => _receipt = r));
    return SaleDoneTemplate(
      receipt: receipt,
      onNewSale: () => setState(() {
        _store = DemoStore.filled();
        _receipt = null;
      }),
    );
  }
}
