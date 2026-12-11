import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_kiki/catalog.dart';
import 'package:widgetbook_kiki/main.dart';

void main() {
  testWidgets('opens and asks to pick an example', (tester) async {
    await tester.pumpWidget(const DocsWidgetbook());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Pilih contoh di daftar.'), findsOneWidget);
  });

  test('catalog lists the nine micro-interactions', () {
    final folder = catalog.single as WidgetbookFolder;
    expect(folder.name, 'Micro-interactions');
    expect(folder.children!.map((c) => c.name), [
      'Liquid Copy',
      'Hold to Delete',
      'Slide to Pay',
      'Voice Note',
      'Elastic Volume',
      'Share Bloom',
      'Live Search',
      'Cart Stepper',
      'Theme Switch',
    ]);
  });

  testWidgets('glass shader compiles', (tester) async {
    await tester.runAsync(() => ui.FragmentProgram.fromAsset('shaders/glass.frag'));
  });
}
