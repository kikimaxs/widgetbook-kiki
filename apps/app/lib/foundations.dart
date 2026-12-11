import 'package:flutter/material.dart';

import 'kasir_umkm/app/theme.dart';
import 'kasir_umkm/core/money/money.dart';

const _colors = <String, Color>{
  'primary': Tok.primary,
  'accent': Tok.accent,
  'primaryContainer': Tok.primaryContainer,
  'background': Tok.background,
  'surface': Tok.surface,
  'surfaceMuted': Tok.surfaceMuted,
  'onSurfaceMuted': Tok.onSurfaceMuted,
  'borderSubtle': Tok.borderSubtle,
  'borderStrong': Tok.borderStrong,
  'success': Tok.success,
  'successContainer': Tok.successContainer,
  'warning': Tok.warning,
  'warningContainer': Tok.warningContainer,
  'danger': Tok.danger,
  'dangerContainer': Tok.dangerContainer,
  'info': Tok.info,
  'infoContainer': Tok.infoContainer,
};

class ColorTokens extends StatelessWidget {
  const ColorTokens({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: ListView(padding: const EdgeInsets.all(Tok.gutter), children: [
          for (final e in _colors.entries)
            ListTile(
              leading: Container(width: 40, height: 40, decoration: BoxDecoration(color: e.value, border: Border.all(color: Tok.borderSubtle), borderRadius: BorderRadius.circular(Tok.radiusSm))),
              title: Text('Tok.${e.key}'),
              subtitle: Text('#${e.value.toARGB32().toRadixString(16).substring(2).toUpperCase()}'),
            ),
        ]),
      );
}

class MoneyStyles extends StatelessWidget {
  const MoneyStyles({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: ListView(padding: const EdgeInsets.all(Tok.gutter), children: [
          const Text('Tok.moneyXl'),
          Text(formatRupiah(1250000), style: Tok.moneyXl),
          const SizedBox(height: 16),
          const Text('Tok.moneyLg'),
          Text(formatRupiah(1250000), style: Tok.moneyLg),
          const SizedBox(height: 16),
          const Text('Tok.money'),
          Text(formatRupiah(1250000), style: Tok.money),
        ]),
      );
}

class SizeTokens extends StatelessWidget {
  const SizeTokens({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: ListView(padding: const EdgeInsets.all(Tok.gutter), children: [
          for (final (name, radius) in const [('radiusSm', Tok.radiusSm), ('radiusMd', Tok.radiusMd), ('radiusLg', Tok.radiusLg)])
            Container(
              height: 56,
              margin: const EdgeInsets.only(bottom: 12),
              alignment: Alignment.center,
              decoration: BoxDecoration(color: Tok.primaryContainer, borderRadius: BorderRadius.circular(radius)),
              child: Text('Tok.$name = ${radius.toInt()}'),
            ),
          Text('Tok.touchMin = ${Tok.touchMin.toInt()} · Tok.controlLg = ${Tok.controlLg.toInt()} · Tok.gutter = ${Tok.gutter.toInt()}'),
        ]),
      );
}
