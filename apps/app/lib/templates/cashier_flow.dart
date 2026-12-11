import 'package:flutter/material.dart';

import '../demo/demo_store.dart';
import '../kasir_umkm/core/l10n/strings.dart';
import 'cart_template.dart';
import 'login_template.dart';
import 'payment_template.dart';
import 'pos_template.dart';
import 'products_template.dart';
import 'report_template.dart';
import 'sale_done_template.dart';

class CashierFlow extends StatefulWidget {
  const CashierFlow({super.key});

  @override
  State<CashierFlow> createState() => _CashierFlowState();
}

class _CashierFlowState extends State<CashierFlow> {
  final _store = DemoStore();
  final _navigator = GlobalKey<NavigatorState>();

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  void _push(Widget page) => _navigator.currentState!.push(MaterialPageRoute<void>(builder: (_) => page));

  Widget _home() => _Home(store: _store, onOpenCart: _openCart, onPay: _openPayment);

  void _openCart() => _push(CartTemplate(store: _store, onPay: _openPayment));

  void _openPayment() => _push(PaymentTemplate(
        store: _store,
        onPaid: (receipt) => _navigator.currentState!.pushAndRemoveUntil(
          MaterialPageRoute<void>(
            builder: (_) => SaleDoneTemplate(
              receipt: receipt,
              onNewSale: () => _navigator.currentState!.pushAndRemoveUntil(MaterialPageRoute<void>(builder: (_) => _home()), (_) => false),
            ),
          ),
          (_) => false,
        ),
      ));

  @override
  Widget build(BuildContext context) => ScaffoldMessenger(
        child: Navigator(
          key: _navigator,
          onGenerateRoute: (_) => MaterialPageRoute<void>(
            builder: (_) => LoginTemplate(
              onSignedIn: () => _navigator.currentState!.pushReplacement(MaterialPageRoute<void>(builder: (_) => _home())),
            ),
          ),
        ),
      );
}

class _Home extends StatefulWidget {
  const _Home({required this.store, required this.onOpenCart, required this.onPay});
  final DemoStore store;
  final VoidCallback onOpenCart;
  final VoidCallback onPay;

  @override
  State<_Home> createState() => _HomeState();
}

class _HomeState extends State<_Home> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: switch (_tab) {
          0 => PosTemplate(store: widget.store, onOpenCart: widget.onOpenCart, onPay: widget.onPay),
          1 => ProductsTemplate(store: widget.store),
          _ => ReportTemplate(store: widget.store),
        },
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (i) => setState(() => _tab = i),
          destinations: [
            NavigationDestination(icon: const Icon(Icons.point_of_sale_outlined), label: S.t('pos.title')),
            NavigationDestination(icon: const Icon(Icons.inventory_2_outlined), label: S.t('product.title')),
            NavigationDestination(icon: const Icon(Icons.bar_chart_outlined), label: S.t('report.title')),
          ],
        ),
      );
}
