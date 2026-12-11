import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';

import 'catalog.dart';
import 'kasir_umkm/app/theme.dart';
import 'kasir_umkm/core/l10n/strings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await S.load();
  runApp(const DocsWidgetbook());
}

class DocsWidgetbook extends StatelessWidget {
  const DocsWidgetbook({super.key});

  @override
  Widget build(BuildContext context) => Widgetbook.material(
        directories: catalog,
        home: const Center(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Text('Dokumentasi tampilan. Pilih contoh di daftar.', textAlign: TextAlign.center),
          ),
        ),
        addons: [
          ViewportAddon([Viewports.none, AndroidViewports.samsungGalaxyA50, IosViewports.iPhone13, MacosViewports.desktop]),
          ThemeAddon<ThemeData>(
            themes: [WidgetbookTheme(name: 'Kasir UMKM', data: buildTheme())],
            themeBuilder: (context, theme, child) => Theme(data: theme, child: child),
          ),
        ],
      );
}
