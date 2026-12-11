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

  test('catalog lists the micro-interactions and the login screen', () {
    final folders = catalog.cast<WidgetbookFolder>();
    expect(folders.map((f) => f.name), ['Micro-interactions', 'Screens']);
    expect(folders.first.children!.map((c) => c.name), [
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
    expect(folders.last.children!.map((c) => c.name), ['OTP Login']);
  });

  testWidgets('glass shader compiles', (tester) async {
    await tester.runAsync(() => ui.FragmentProgram.fromAsset('shaders/glass.frag'));
  });
}
