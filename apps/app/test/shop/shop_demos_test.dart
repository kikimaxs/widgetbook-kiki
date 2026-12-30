import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:widgetbook_kiki/base/demo/demo_frame.dart';
import 'package:widgetbook_kiki/shop/demo/plants.dart';
import 'package:widgetbook_kiki/shop/demo/shop_demos.dart';
import 'package:widgetbook_kiki/shop/hover_swap.dart';

const demos = <String, Widget>{
  'glass': GlassDemo(),
  'shimmer': ShimmerDemo(),
  'fly to cart': FlyToCartDemo(),
  'hover swap': HoverSwapDemo(),
  'marquee': MarqueeDemo(),
  'quick view': QuickViewDemo(),
  'sticky buy': StickyBuyDemo(),
};

Future<void> pump(WidgetTester tester, Widget child, Size size, {double text = 1, bool still = true}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(text), disableAnimations: still),
        child: app!,
      ),
      home: child,
    ),
  );
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  for (final MapEntry(key: name, value: demo) in demos.entries) {
    testWidgets('$name fits every size, also with large letters', (tester) async {
      for (final size in const [Size(320, 568), Size(360, 740), Size(768, 1024), Size(1280, 800)]) {
        for (final text in [1.0, 2.0]) {
          for (final still in [true, false]) {
            await pump(
              tester,
              DemoFrame.phone(child: demo),
              size,
              text: text,
              still: still,
            );
            expect(tester.takeException(), isNull, reason: 'phone, $size, letters x$text, still $still');
            await pump(
              tester,
              DemoFrame.desktop(child: demo),
              size,
              text: text,
              still: still,
            );
            expect(tester.takeException(), isNull, reason: 'desktop, $size, letters x$text, still $still');
          }
        }
      }
    });

    testWidgets('$name meets the contrast and label guidelines', (tester) async {
      final handle = tester.ensureSemantics();
      for (final frame in [DemoFrame.phone(child: demo), DemoFrame.desktop(child: demo)]) {
        await pump(tester, frame, const Size(1280, 800));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      }
      handle.dispose();
    });
  }

  testWidgets('the basket counts what has landed in it', (tester) async {
    await pump(tester, const DemoFrame.phone(child: FlyToCartDemo()), const Size(390, 780), still: false);
    await tester.tap(find.text('Add to basket').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(PlantPicture), findsAtLeastNWidgets(2));
    expect(find.text('1'), findsNothing);
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('the picture swaps while the pointer is on it', (tester) async {
    await pump(tester, const DemoFrame.desktop(child: HoverSwapDemo()), const Size(1280, 800));
    double shown() => tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity).first).opacity;
    expect(shown(), 0);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.byType(HoverSwap).first));
    await tester.pumpAndSettle();
    expect(shown(), 1);
    await mouse.moveTo(Offset.zero);
    await tester.pumpAndSettle();
    expect(shown(), 0);
    await mouse.removePointer();
  });

  testWidgets('the offers run, and stop when paused', (tester) async {
    await pump(tester, const DemoFrame.phone(child: MarqueeDemo()), const Size(390, 780), still: false);
    final line = find.textContaining('Free delivery').first;
    final start = tester.getTopLeft(line).dx;
    await tester.pump(const Duration(seconds: 1));
    expect(tester.getTopLeft(line).dx, lessThan(start));
    await tester.tap(find.byTooltip('Pause the offers'));
    await tester.pumpAndSettle();
    final held = tester.getTopLeft(line).dx;
    await tester.pump(const Duration(seconds: 1));
    expect(tester.getTopLeft(line).dx, held);
    expect(find.byTooltip('Play the offers'), findsOneWidget);
  });

  testWidgets('quick view adds to the basket without leaving the shop', (tester) async {
    for (final frame in const [DemoFrame.phone(child: QuickViewDemo()), DemoFrame.desktop(child: QuickViewDemo())]) {
      await tester.pumpWidget(const SizedBox());
      await pump(tester, frame, const Size(1280, 800));
      await tester.tap(find.text('Quick view').first);
      await tester.pumpAndSettle();
      expect(find.text(plants.first.about), findsOneWidget);
      await tester.tap(find.text('Add to basket'));
      await tester.pumpAndSettle();
      expect(find.text(plants.first.about), findsNothing);
      expect(find.text('Parlour Palm is in your basket'), findsOneWidget);
    }
  });

  testWidgets('the buying button stays while the details scroll', (tester) async {
    await pump(tester, const DemoFrame.phone(child: StickyBuyDemo()), const Size(390, 780));
    final before = tester.getTopLeft(find.text('Add to basket'));
    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('Add to basket')), before);
    await tester.tap(find.text('Add to basket'));
    await tester.pumpAndSettle();
    expect(find.text('Parlour Palm is in your basket'), findsOneWidget);
  });

  testWidgets('the light crosses the button only when motion is welcome', (tester) async {
    for (final still in [false, true]) {
      await tester.pumpWidget(const SizedBox());
      await pump(tester, const DemoFrame.phone(child: ShimmerDemo()), const Size(390, 780), still: still);
      await tester.pump(const Duration(seconds: 3));
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.hasRunningAnimations, !still);
      await tester.pumpAndSettle();
    }
  });
}
