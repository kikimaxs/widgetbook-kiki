import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:widgetbook_kiki/micro/cart_stepper.dart';
import 'package:widgetbook_kiki/micro/elastic_volume.dart';
import 'package:widgetbook_kiki/micro/glass.dart';
import 'package:widgetbook_kiki/micro/hold_to_delete.dart';
import 'package:widgetbook_kiki/micro/live_search.dart';
import 'package:widgetbook_kiki/micro/share_bloom.dart';
import 'package:widgetbook_kiki/micro/slide_to_pay.dart';
import 'package:widgetbook_kiki/micro/theme_switch.dart';
import 'package:widgetbook_kiki/micro/voice_note.dart';

Future<void> pump(WidgetTester tester, Widget child) =>
    tester.pumpWidget(MaterialApp(home: Material(child: Center(child: child))));

Finder hot(String name) => find.byKey(ValueKey(name));

Future<TestGesture> slowDrag(WidgetTester tester, String name, double distance) async {
  final gesture = await tester.startGesture(tester.getCenter(hot(name)));
  for (var i = 0; i < 20; i++) {
    await gesture.moveBy(Offset(distance / 20, 0));
    await tester.pump(const Duration(milliseconds: 16));
  }
  return gesture;
}

void main() {
  test('finishing fills, then shrinks, then shows the result', () {
    final start = FinishFrame.at(0);
    expect(start.fill, 0);
    expect(start.shrink, 0);
    expect(start.label, 0);
    final middle = FinishFrame.at(0.3);
    expect(middle.fill, 1);
    expect(middle.label, 0);
    final end = FinishFrame.at(FinishFrame.duration);
    expect(end.shrink, 1);
    expect(end.label, 1);
  });

  group('Hold to Delete', () {
    testWidgets('deletes after being held long enough', (tester) async {
      await pump(tester, const HoldToDelete());
      final press = await tester.press(hot('hold'));
      await tester.pumpAndSettle();
      await press.up();
      await tester.pumpAndSettle();
      expect(find.text('Deleted'), findsOneWidget);

      await tester.tap(hot('hold'));
      await tester.pumpAndSettle();
      expect(find.text('Hold to delete'), findsOneWidget);
    });

    testWidgets('does nothing when released early', (tester) async {
      await pump(tester, const HoldToDelete());
      final press = await tester.press(hot('hold'));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.textContaining('%'), findsOneWidget);
      await press.up();
      await tester.pumpAndSettle();
      expect(find.text('Deleted'), findsNothing);
      expect(find.textContaining('%'), findsNothing);
    });
  });

  group('Slide to Pay', () {
    testWidgets('springs back when dragged slowly and released before the end', (tester) async {
      await pump(tester, const SlideToPay());
      await (await slowDrag(tester, 'knob', 200)).up();
      await tester.pumpAndSettle();
      expect(find.text('Release to confirm'), findsNothing);
      expect(find.text('Slide to pay · \$48'), findsOneWidget);
    });

    testWidgets('pays when the knob reaches the end', (tester) async {
      await pump(tester, const SlideToPay());
      await tester.drag(hot('knob'), const Offset(300, 0));
      await tester.pumpAndSettle();
      expect(find.text('Paid · \$48'), findsOneWidget);
    });

    testWidgets('springs back when released half way', (tester) async {
      await pump(tester, const SlideToPay());
      await tester.drag(hot('knob'), const Offset(100, 0));
      await tester.pumpAndSettle();
      expect(find.text('Paid · \$48'), findsNothing);
      expect(find.text('Slide to pay · \$48'), findsOneWidget);
    });
  });

  testWidgets('Voice Note listens and then sends', (tester) async {
    await pump(tester, const VoiceNote());
    expect(find.text('Listening'), findsNothing);
    await tester.tap(hot('voice'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 900));
    expect(find.text('Listening'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Sent · 0:02'), findsOneWidget);
  });

  testWidgets('Elastic Volume follows the drag to both ends', (tester) async {
    await pump(tester, const ElasticVolume());
    expect(find.text('40%'), findsOneWidget);
    await tester.drag(hot('volume'), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(find.text('0%'), findsOneWidget);
    expect(find.text('Muted'), findsOneWidget);
    await tester.drag(hot('volume'), const Offset(300, 0));
    await tester.pumpAndSettle();
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('Max boost'), findsOneWidget);
  });

  testWidgets('Elastic Volume keeps following after passing an end', (tester) async {
    await pump(tester, const ElasticVolume());
    final gesture = await slowDrag(tester, 'volume', -200);
    expect(find.text('0%'), findsOneWidget);
    for (var i = 0; i < 20; i++) {
      await gesture.moveBy(const Offset(20, 0));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.text('100%'), findsOneWidget);
  });

  group('Share Bloom', () {
    testWidgets('blooms into four buttons and sends', (tester) async {
      await pump(tester, const ShareBloom());
      expect(hot('share-send'), findsNothing);
      await tester.tap(hot('share'));
      await tester.pumpAndSettle();
      expect(find.text('Close'), findsOneWidget);
      for (final name in ['share-link', 'share-mail', 'share-send', 'share-chat']) {
        expect(hot(name), findsOneWidget);
      }
      await tester.tap(hot('share-send'));
      await tester.pumpAndSettle();
      expect(find.text('Air sent'), findsOneWidget);
    });

    testWidgets('closes again', (tester) async {
      await pump(tester, const ShareBloom());
      await tester.tap(hot('share'));
      await tester.pumpAndSettle();
      await tester.tap(hot('share'));
      await tester.pumpAndSettle();
      expect(find.text('Share'), findsOneWidget);
      expect(hot('share-send'), findsNothing);
    });
  });

  group('Live Search', () {
    Future<void> open(WidgetTester tester) async {
      await pump(tester, const LiveSearch());
      await tester.tap(hot('search'));
      await tester.pumpAndSettle();
    }

    Future<void> type(WidgetTester tester, String value) async {
      await tester.enterText(find.byType(TextField), value);
      await tester.pumpAndSettle();
    }

    String typed(WidgetTester tester) => tester.widget<EditableText>(find.byType(EditableText)).controller.text;

    testWidgets('waits for the user to type', (tester) async {
      await open(tester);
      await tester.pump(const Duration(seconds: 5));
      expect(typed(tester), '');
      expect(find.textContaining('match'), findsNothing);
      expect(find.textContaining('found'), findsNothing);
      expect(tester.testTextInput.isVisible, isTrue);
    });

    testWidgets('counts matches for what was typed', (tester) async {
      await open(tester);
      await type(tester, 'liquid glass');
      expect(find.text('3 matches'), findsOneWidget);
      await type(tester, 'card');
      expect(find.text('1 match'), findsOneWidget);
      await type(tester, 'zzz');
      expect(find.text('No matches'), findsOneWidget);
      expect(typed(tester), 'zzz');
    });

    testWidgets('reports the matches on submit and starts over on tap', (tester) async {
      await open(tester);
      await type(tester, 'Liquid');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(find.text('3 found'), findsOneWidget);
      await tester.tap(hot('search'));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNothing);
      expect(find.text('3 found'), findsNothing);
    });

    testWidgets('stays open on submit without matches', (tester) async {
      await open(tester);
      await type(tester, 'zzz');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(find.textContaining('found'), findsNothing);
      expect(typed(tester), 'zzz');
      expect(tester.testTextInput.isVisible, isTrue);
    });

    testWidgets('the cross clears the text, then closes', (tester) async {
      await open(tester);
      await type(tester, 'glass');
      await tester.tap(hot('search-clear'));
      await tester.pumpAndSettle();
      expect(typed(tester), '');
      expect(find.textContaining('match'), findsNothing);
      await tester.tap(hot('search-clear'));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNothing);
    });
  });

  testWidgets('Cart Stepper counts up and down and confirms', (tester) async {
    await pump(tester, const CartStepper());
    expect(find.text('Add to bag · \$24'), findsOneWidget);
    Future<void> tap(String name) async {
      await tester.tap(hot(name));
      await tester.pumpAndSettle();
    }

    await tap('cart');
    expect(find.text('1 · \$24'), findsOneWidget);
    await tap('minus');
    expect(find.text('1 · \$24'), findsOneWidget);
    await tap('plus');
    await tap('plus');
    expect(find.text('3 · \$72'), findsOneWidget);
    await tap('minus');
    expect(find.text('2 · \$48'), findsOneWidget);
    await tap('plus');
    await tap('confirm');
    expect(find.text('3 in bag'), findsOneWidget);
  });

  testWidgets('Theme Switch goes from Solar to Lunar and back', (tester) async {
    await pump(tester, const ThemeSwitch());
    expect(find.text('Solar'), findsOneWidget);
    await tester.tap(hot('theme'));
    await tester.pumpAndSettle();
    expect(find.text('Lunar'), findsOneWidget);
    await tester.tap(hot('theme'));
    await tester.pumpAndSettle();
    expect(find.text('Solar'), findsOneWidget);
  });
}
