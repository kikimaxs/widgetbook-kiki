import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_kiki/catalog.dart';
import 'package:widgetbook_kiki/kasir_umkm/app/theme.dart';
import 'package:widgetbook_kiki/kasir_umkm/core/l10n/strings.dart';
import 'package:widgetbook_kiki/main.dart';

import 'helpers.dart';

Future<void> openUseCase(WidgetTester tester, String path, Size size, {String? knobs}) async {
  useSize(tester, size);
  final route = Uri(path: '/', queryParameters: {'path': path, 'preview': '', 'knobs': ?knobs});
  await tester.pumpWidget(Widgetbook.material(
    directories: catalog,
    home: const SizedBox(),
    initialRoute: route.toString(),
    addons: [
      ThemeAddon<ThemeData>(
        themes: [WidgetbookTheme(name: 'Kasir UMKM', data: buildTheme())],
        themeBuilder: (context, theme, child) => Theme(data: theme, child: child),
      ),
    ],
  ));
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUpAll(loadAssets);

  final paths = WidgetbookRoot(children: catalog).leaves.map((n) => n.path).toList();

  test('katalog berisi use case', () => expect(paths.length, greaterThanOrEqualTo(24)));

  testWidgets('aplikasi DocsWidgetbook bisa dibuka', (tester) async {
    useSize(tester, desktop);
    await tester.pumpWidget(const DocsWidgetbook());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('halaman awal DocsWidgetbook di HP 360x800', (tester) async {
    useSize(tester, phone);
    await tester.pumpWidget(const DocsWidgetbook());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  for (final size in sizes.entries) {
    group('render ${size.key}', () {
      for (final path in paths) {
        testWidgets(path, (tester) async {
          await openUseCase(tester, path, size.value);
          expect(tester.takeException(), isNull);
          expect(find.byType(Scaffold), findsAtLeastNWidgets(2));
        });
      }

      testWidgets('knob: banner semua jenis dengan aksi', (tester) async {
        for (final kind in const ['info', 'warning', 'danger', 'success']) {
          await openUseCase(tester, 'komponen/banner/infobanner', size.value, knobs: '{Jenis:$kind,Ada aksi:true}');
          expect(find.text('Periksa'), findsOneWidget);
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox());
        }
      });

      testWidgets('knob: isian salah dan tombol nonaktif', (tester) async {
        await openUseCase(tester, 'komponen/isian/teks', size.value, knobs: '{Salah:true}');
        expect(find.text('Wajib diisi'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
        await openUseCase(tester, 'komponen/tombol/semua-jenis', size.value, knobs: '{Aktif:false}');
        expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull);
        expect(tester.takeException(), isNull);
      });

      testWidgets('dialog dan pesan singkat bisa dibuka', (tester) async {
        await openUseCase(tester, 'komponen/dialog-dan-pesan/konfirmasi', size.value);
        await tester.tap(find.text('Buka dialog'));
        await tester.pumpAndSettle();
        expect(find.text(S.t('pos.cart.clearTitle')), findsOneWidget);
        await tester.tap(find.text(S.t('common.cancel')));
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsNothing);
        await tester.pumpWidget(const SizedBox());
        await openUseCase(tester, 'komponen/dialog-dan-pesan/pesan-singkat', size.value);
        await tester.tap(find.text('Tampilkan pesan'));
        await tester.pump();
        expect(find.text(S.t('common.copied')), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    });
  }
}
