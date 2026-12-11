import 'package:flutter/foundation.dart';

import '../kasir_umkm/core/barcode/barcode_rules.dart';
import '../kasir_umkm/core/money/pricing.dart';
import '../kasir_umkm/core/time/clock.dart';
import '../kasir_umkm/features/receipt/data/receipt.dart';

class DemoProduct {
  DemoProduct(this.name, this.price, this.stock);
  final String name;
  final int price;
  int stock;

  bool get isLow => stock <= 5;
}

class DemoStore extends ChangeNotifier {
  final products = [
    DemoProduct('Beras 5 kg', 72000, 12),
    DemoProduct('Minyak goreng 1 L', 18500, 24),
    DemoProduct('Gula pasir 1 kg', 17000, 4),
    DemoProduct('Kopi bubuk 200 g', 21000, 15),
    DemoProduct('Teh celup isi 25', 7500, 30),
    DemoProduct('Air mineral 600 ml', 4000, 0),
  ];

  final cart = <DemoProduct, int>{};
  final sales = <ReceiptData>[];

  int get itemCount => cart.values.fold(0, (a, b) => a + b);
  int get total => cart.entries.fold(0, (a, e) => a + e.key.price * e.value);
  int get salesTotal => sales.fold(0, (a, s) => a + s.grandTotal);

  bool add(DemoProduct p) => setQty(p, (cart[p] ?? 0) + 1);

  bool setQty(DemoProduct p, int quantity) {
    if (quantity > p.stock) return false;
    if (quantity <= 0) {
      cart.remove(p);
    } else {
      cart[p] = quantity;
    }
    notifyListeners();
    return true;
  }

  void clear() {
    cart.clear();
    notifyListeners();
  }

  ReceiptData? pay(PaymentMethod method, int amountPaid, {DateTime? now}) {
    final grandTotal = total;
    if (cart.isEmpty || amountPaid < grandTotal) return null;
    final soldAt = now ?? DateTime.now();
    final receipt = ReceiptData(
      storeName: 'Toko Contoh',
      address: 'Jl. Contoh No. 1',
      receiptNumber: buildReceiptNumber('001', yymmddOf(soldAt), sales.length + 1)!,
      soldAt: soldAt,
      timezone: defaultTimezone,
      cashierName: 'Kasir',
      items: [
        for (final e in cart.entries)
          ReceiptItem(name: e.key.name, quantity: e.value, unitPrice: e.key.price, lineTotal: e.key.price * e.value, discountAmount: 0),
      ],
      subtotal: grandTotal,
      discountTotal: 0,
      taxEnabled: false,
      taxRateBp: 0,
      taxAmount: 0,
      grandTotal: grandTotal,
      method: method,
      amountPaid: amountPaid,
      changeAmount: amountPaid - grandTotal,
    );
    for (final e in cart.entries) {
      e.key.stock -= e.value;
    }
    cart.clear();
    sales.add(receipt);
    notifyListeners();
    return receipt;
  }

  static DemoStore filled() {
    final s = DemoStore();
    s.setQty(s.products[0], 1);
    s.setQty(s.products[1], 2);
    return s;
  }

  static DemoStore sold() {
    final s = filled();
    s.pay(PaymentMethod.cash, 150000);
    return s;
  }
}
