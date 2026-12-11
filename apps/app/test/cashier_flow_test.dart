import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:widgetbook_kiki/kasir_umkm/core/l10n/strings.dart';
import 'package:widgetbook_kiki/templates/cashier_flow.dart';

import 'helpers.dart';

Finder filled(String text) => find.widgetWithText(FilledButton, text);

Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> login(WidgetTester tester, Size size) async {
  await pumpScreen(tester, const CashierFlow(), size: size);
  await tester.enterText(find.byType(TextField).at(0), 'kasir');
  await tester.enterText(find.byType(TextField).at(1), 'contoh');
  await tester.ensureVisible(filled(S.t('auth.login.submit')));
  await tapAndSettle(tester, filled(S.t('auth.login.submit')));
}

Future<void> addProduct(WidgetTester tester, String name, [int times = 1]) async {
  for (var i = 0; i < times; i++) {
    await tapAndSettle(tester, find.widgetWithText(ListTile, name));
  }
}

Future<void> openTab(WidgetTester tester, String key) =>
    tapAndSettle(tester, find.widgetWithText(NavigationDestination, S.t(key)));

String stock(int n) => S.t('pos.stock', {'count': n});

Finder inRow(String name, String text) =>
    find.descendant(of: find.widgetWithText(ListTile, name), matching: find.textContaining(text));

void main() {
  setUpAll(loadAssets);

  for (final size in sizes.entries) {
    group(size.key, () {
      testWidgets('login kosong ditolak', (tester) async {
        await pumpScreen(tester, const CashierFlow(), size: size.value);
        await tester.ensureVisible(filled(S.t('auth.login.submit')));
        await tapAndSettle(tester, filled(S.t('auth.login.submit')));
        expect(find.textContaining('Isi nama pengguna'), findsOneWidget);
        expect(find.byType(NavigationBar), findsNothing);
      });

      testWidgets('jual tunai: struk, transaksi baru, stok berkurang, laporan berubah', (tester) async {
        await login(tester, size.value);
        await openTab(tester, 'report.title');
        expect(find.textContaining('Rp'), findsNothing);
        await openTab(tester, 'pos.title');

        await addProduct(tester, 'Beras 5 kg');
        await addProduct(tester, 'Minyak goreng 1 L', 2);
        await tapAndSettle(tester, filled(S.t('pos.cart.pay')));
        await tester.enterText(find.byType(TextField), '150000');
        await tester.pump();
        expect(find.text('150.000'), findsWidgets);
        expect(find.text('Rp41.000'), findsOneWidget);
        await tapAndSettle(tester, filled(S.t('pay.save')));

        expect(find.text(S.t('sale.saved')), findsOneWidget);
        expect(find.text('Rp41.000'), findsOneWidget);
        await tapAndSettle(tester, find.text(S.t('sale.viewReceipt')));
        expect(find.textContaining('TOKO CONTOH'), findsOneWidget);
        await tester.scrollUntilVisible(filled(S.t('sale.newSale')), 200, scrollable: find.byType(Scrollable).first);
        await tapAndSettle(tester, filled(S.t('sale.newSale')));

        expect(find.text(S.t('pos.cart.empty')), findsOneWidget);
        expect(inRow('Beras 5 kg', stock(11)), findsOneWidget);
        expect(inRow('Minyak goreng 1 L', stock(22)), findsOneWidget);

        await openTab(tester, 'product.title');
        expect(inRow('Beras 5 kg', stock(11)), findsOneWidget);

        await openTab(tester, 'report.title');
        expect(find.text('Rp109.000'), findsNWidgets(2)); // penjualan dan tunai
        expect(find.text('${S.t('pay.methodCash')} (1)'), findsOneWidget);
        expect(find.text('Minyak goreng 1 L × 2'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('uang kurang tidak menyimpan transaksi', (tester) async {
        await login(tester, size.value);
        await addProduct(tester, 'Beras 5 kg');
        await tapAndSettle(tester, filled(S.t('pos.cart.pay')));
        await tapAndSettle(tester, filled(S.t('pay.save'))); // kosong
        expect(find.text(S.t('pay.shortError', {'amount': 'Rp72.000'})), findsOneWidget);
        await tester.enterText(find.byType(TextField), '50000');
        await tester.pump();
        expect(find.text(S.t('pay.short', {'amount': 'Rp22.000'})), findsOneWidget);
        await tapAndSettle(tester, filled(S.t('pay.save')));
        expect(find.text(S.t('pay.shortError', {'amount': 'Rp22.000'})), findsOneWidget);
        expect(find.text(S.t('sale.saved')), findsNothing);
        await tapAndSettle(tester, find.widgetWithText(ActionChip, S.t('pay.exact')));
        await tapAndSettle(tester, filled(S.t('pay.save')));
        expect(find.text(S.t('sale.saved')), findsOneWidget);
        expect(find.text('Rp0'), findsOneWidget);
      });

      for (final method in const ['pay.methodTransfer', 'pay.methodQris']) {
        testWidgets('bayar $method', (tester) async {
          await login(tester, size.value);
          await addProduct(tester, 'Kopi bubuk 200 g');
          await tapAndSettle(tester, filled(S.t('pos.cart.pay')));
          await tapAndSettle(tester, find.text(S.t(method)));
          expect(find.byType(TextField), findsNothing);
          expect(find.text(S.t('pay.fundsNotYet')), findsOneWidget);
          await tapAndSettle(tester, filled(S.t('pay.nonCashSave')));
          expect(find.text(S.t('sale.saved')), findsOneWidget);
          expect(find.text('Rp21.000'), findsOneWidget);
          expect(find.text(S.t('sale.change')), findsNothing);
          await tapAndSettle(tester, filled(S.t('sale.newSale')));
          await openTab(tester, 'report.title');
          expect(find.text('${S.t(method)} (1)'), findsOneWidget);
          expect(tester.takeException(), isNull);
        });
      }

      testWidgets('stok habis: tidak bisa melebihi stok, lalu tidak bisa dipilih', (tester) async {
        await login(tester, size.value);
        expect(tester.widget<ListTile>(find.widgetWithText(ListTile, 'Air mineral 600 ml')).enabled, isFalse);
        await addProduct(tester, 'Air mineral 600 ml');
        expect(find.text(S.t('pos.cart.empty')), findsOneWidget);

        await addProduct(tester, 'Gula pasir 1 kg', 5);
        expect(find.text(S.t('pos.cart.qtyMax', {'count': 4})), findsOneWidget);
        expect(find.text(S.t('pos.cart.items', {'count': 4})), findsOneWidget);
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();

        await tapAndSettle(tester, filled(S.t('pos.cart.pay')));
        await tapAndSettle(tester, find.widgetWithText(ActionChip, S.t('pay.exact')));
        await tapAndSettle(tester, filled(S.t('pay.save')));
        await tapAndSettle(tester, filled(S.t('sale.newSale')));
        expect(inRow('Gula pasir 1 kg', stock(0)), findsOneWidget);
        expect(inRow('Gula pasir 1 kg', S.t('stock.out')), findsOneWidget);
        expect(tester.widget<ListTile>(find.widgetWithText(ListTile, 'Gula pasir 1 kg')).enabled, isFalse);
      });

      testWidgets('keranjang: tambah, kurang, hapus, kosongkan (batal lalu ya)', (tester) async {
        await login(tester, size.value);
        await addProduct(tester, 'Beras 5 kg');
        await addProduct(tester, 'Teh celup isi 25');
        await tapAndSettle(tester, find.text(S.t('pos.cart.view')));
        await tapAndSettle(tester, find.byTooltip(S.t('pos.cart.inc', {'name': 'Beras 5 kg'})));
        expect(filled('${S.t('pos.cart.pay')} Rp151.500'), findsOneWidget);
        await tapAndSettle(tester, find.byTooltip(S.t('pos.cart.dec', {'name': 'Beras 5 kg'})));
        await tapAndSettle(tester, find.byTooltip(S.t('pos.cart.removeLine', {'name': 'Teh celup isi 25'})));
        expect(filled('${S.t('pos.cart.pay')} Rp72.000'), findsOneWidget);

        await tapAndSettle(tester, find.text(S.t('pos.cart.clear')));
        await tapAndSettle(tester, find.text(S.t('common.cancel')));
        expect(filled('${S.t('pos.cart.pay')} Rp72.000'), findsOneWidget);
        await tapAndSettle(tester, find.text(S.t('pos.cart.clear')));
        await tapAndSettle(tester, filled(S.t('pos.cart.clearConfirm')));
        expect(find.text(S.t('pos.cart.emptyHint')), findsOneWidget);
        await tapAndSettle(tester, find.byType(BackButton));
        expect(find.text(S.t('pos.cart.empty')), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('cari produk dan saring stok menipis', (tester) async {
        await login(tester, size.value);
        await tester.enterText(find.byType(TextField), 'zzz');
        await tester.pump();
        expect(find.text(S.t('pos.searchEmpty', {'query': 'zzz'})), findsOneWidget);
        await tapAndSettle(tester, filled(S.t('pos.clearSearch')));
        expect(find.widgetWithText(ListTile, 'Beras 5 kg'), findsOneWidget);
        await openTab(tester, 'product.title');
        await tapAndSettle(tester, find.text(S.t('product.filterLow')));
        expect(find.widgetWithText(ListTile, 'Gula pasir 1 kg'), findsOneWidget);
        expect(find.widgetWithText(ListTile, 'Beras 5 kg'), findsNothing);
      });
    });
  }
}
