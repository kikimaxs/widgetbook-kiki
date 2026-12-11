import 'package:flutter_test/flutter_test.dart';
import 'package:widgetbook_kiki/demo/demo_store.dart';
import 'package:widgetbook_kiki/kasir_umkm/core/money/pricing.dart';

void main() {
  late DemoStore store;
  late int notified;
  setUp(() {
    store = DemoStore();
    notified = 0;
    store.addListener(() => notified++);
  });

  DemoProduct product(String name) => store.products.firstWhere((p) => p.name.startsWith(name));

  test('add dan setQty menjaga batas stok', () {
    final gula = product('Gula');
    expect(store.setQty(gula, 4), isTrue);
    expect(store.add(gula), isFalse);
    expect(store.cart[gula], 4);
    expect(notified, 1);
    expect(store.add(product('Air')), isFalse);
    expect(store.itemCount, 4);
    expect(store.total, 68000);
  });

  test('jumlah 0 atau negatif menghapus baris; clear mengosongkan', () {
    store.add(product('Beras'));
    store.setQty(product('Beras'), 0);
    expect(store.cart, isEmpty);
    store.add(product('Beras'));
    store.setQty(product('Beras'), -1);
    expect(store.cart, isEmpty);
    store.add(product('Beras'));
    store.clear();
    expect(store.total, 0);
  });

  test('pay menolak keranjang kosong dan uang kurang tanpa efek', () {
    expect(store.pay(PaymentMethod.cash, 100000), isNull);
    store.add(product('Beras'));
    expect(store.pay(PaymentMethod.cash, 71999), isNull);
    expect(store.cart, isNotEmpty);
    expect(store.sales, isEmpty);
    expect(product('Beras').stock, 12);
  });

  test('pay membuat struk, mengurangi stok, menomori berurutan', () {
    final now = DateTime.utc(2026, 12, 10, 18); // 11 Des 01.00 WIB
    store.setQty(product('Beras'), 2);
    final first = store.pay(PaymentMethod.cash, 150000, now: now)!;
    expect(first.grandTotal, 144000);
    expect(first.changeAmount, 6000);
    expect(first.items.single.quantity, 2);
    expect(first.receiptNumber, 'T00126121100001');
    expect(product('Beras').stock, 10);
    expect(store.cart, isEmpty);
    store.add(product('Teh'));
    final second = store.pay(PaymentMethod.qris, 7500, now: now)!;
    expect(second.receiptNumber, 'T00126121100002');
    expect(second.changeAmount, 0);
    expect(store.salesTotal, 151500);
  });

  test('isLow: 0 sampai 5 (barang habis ikut menipis)', () {
    expect(DemoProduct('a', 1, 0).isLow, isTrue);
    expect(DemoProduct('a', 1, 1).isLow, isTrue);
    expect(DemoProduct('a', 1, 5).isLow, isTrue);
    expect(DemoProduct('a', 1, 6).isLow, isFalse);
  });

  test('data pratinjau filled dan sold', () {
    expect(DemoStore.filled().total, 109000);
    final sold = DemoStore.sold();
    expect(sold.sales.single.changeAmount, 41000);
    expect(sold.cart, isEmpty);
    expect(sold.products[0].stock, 11);
  });
}
