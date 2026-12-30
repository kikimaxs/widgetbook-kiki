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

  test('catalog lists the base components, the micro-interactions and the screens', () {
    final folders = catalog.cast<WidgetbookFolder>();
    expect(folders.map((f) => f.name), ['Base components', 'Shop effects', 'Micro-interactions', 'Screens']);
    expect(folders.first.children!.map((c) => c.name), [
      'Bottom Sheet',
      'Bottom Navigation',
      'Scroll Snap',
      'Swipe to Dismiss',
      'Pull to Refresh',
      'Skeleton Loading',
      'Floating Action Button',
      'Sticky Header',
    ]);
    expect(folders[1].children!.map((c) => c.name), [
      'Liquid Glass',
      'Shimmer Button',
      'Fly to Cart',
      'Image Hover Swap',
      'Marquee',
      'Quick View',
      'Sticky Add to Cart',
    ]);
    expect(folders[2].children!.map((c) => c.name), [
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
    expect(folders.last.children!.map((c) => c.name), [
      'OTP Login',
      'Catch the Button',
      'Aurora Login',
      'Slingshot Password',
      'Dots to OTP',
      'Live Profile Sign-up',
    ]);
  });

  testWidgets('shaders compile', (tester) async {
    for (final name in ['glass', 'aurora']) {
      await tester.runAsync(() => ui.FragmentProgram.fromAsset('shaders/$name.frag'));
    }
  });
}
