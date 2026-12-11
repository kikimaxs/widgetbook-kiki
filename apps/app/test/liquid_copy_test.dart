import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:widgetbook_kiki/micro/liquid_copy.dart';

void main() {
  group('timeline', () {
    test('starts as one pill with the chip hidden inside it', () {
      final f = LiquidCopyFrame.at(0);
      expect(f.chipLift, 0);
      expect(f.pillWidth, 292);
      expect(f.fill, 0);
      expect(f.hint, 0);
      expect(f.copied, 0);
      expect(f.linkOpacity, 1);
    });

    test('splits the chip off before the colour fills', () {
      final f = LiquidCopyFrame.at(0.7);
      expect(f.chipLift, closeTo(1, 0.05));
      expect(f.hint, greaterThan(0.9));
      expect(f.fill, 0);
    });

    test('ends as a short filled pill saying it was copied', () {
      final f = LiquidCopyFrame.at(LiquidCopyFrame.duration);
      expect(f.chipLift, 1);
      expect(f.pillWidth, 156);
      expect(f.fill, 1);
      expect(f.copied, 1);
      expect(f.linkOpacity, 0);
      expect(f.hint, 0);
    });
  });

  group('widget', () {
    late List<String> clipboard;

    setUp(() {
      clipboard = [];
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') clipboard.add((call.arguments as Map)['text'] as String);
          return null;
        },
      );
    });

    Future<void> pump(WidgetTester tester) =>
        tester.pumpWidget(const MaterialApp(home: Material(child: Center(child: LiquidCopy(link: 'example.com/v2')))));

    testWidgets('copies the link when tapped and shows Copied', (tester) async {
      await pump(tester);
      expect(find.text('Copied'), findsNothing);

      await tester.tap(find.byType(LiquidCopy));
      await tester.pumpAndSettle();

      expect(clipboard, ['example.com/v2']);
      expect(find.text('Copied'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('does not claim Copied when the clipboard is blocked', (tester) async {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') throw PlatformException(code: 'copy_fail');
        return null;
      });
      await pump(tester);
      await tester.tap(find.byType(LiquidCopy));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Copied'), findsNothing);
      expect(find.text('Not copied'), findsOneWidget);
    });

    testWidgets('goes back to the start when tapped again', (tester) async {
      await pump(tester);
      await tester.tap(find.byType(LiquidCopy));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(LiquidCopy));
      await tester.pumpAndSettle();

      expect(find.text('Copied'), findsNothing);
      expect(find.text('example.com/v2'), findsOneWidget);
      expect(clipboard, hasLength(1));
    });

    testWidgets('ignores a second tap while it is still moving', (tester) async {
      await pump(tester);
      await tester.tap(find.byType(LiquidCopy));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.byType(LiquidCopy));
      await tester.pumpAndSettle();

      expect(clipboard, hasLength(1));
      expect(find.text('Copied'), findsOneWidget);
    });
  });
}
