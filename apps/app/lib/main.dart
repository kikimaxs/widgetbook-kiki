import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';

import 'catalog.dart';

void main() => runApp(const DocsWidgetbook());

class DocsWidgetbook extends StatelessWidget {
  const DocsWidgetbook({super.key});

  @override
  Widget build(BuildContext context) => Widgetbook.material(
        directories: catalog,
        home: const Material(
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('Pilih contoh di daftar.', textAlign: TextAlign.center),
            ),
          ),
        ),
        addons: [
          ViewportAddon([Viewports.none, AndroidViewports.samsungGalaxyA50, IosViewports.iPhone13, MacosViewports.desktop]),
        ],
      );
}
