import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:widgetbook_kiki/base/demo/demo_frame.dart';
import 'package:widgetbook_kiki/base/demo/demos.dart';
import 'package:widgetbook_kiki/base/demo/library.dart';
import 'package:widgetbook_kiki/base/skeleton.dart';

const demos = <String, Widget>{
  'sheet': SheetDemo(),
  'navigation': NavigationDemo(),
  'snap': SnapDemo(),
  'swipe': SwipeDemo(),
  'refresh': RefreshDemo(),
  'skeleton': SkeletonDemo(),
  'floating action': FloatingActionDemo(),
  'sticky': StickyDemo(),
};

Future<void> pump(WidgetTester tester, Widget child, Size size, {double text = 1, bool still = false}) async {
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
  await tester.pump(answerTime);
  await tester.pumpAndSettle();
}

void main() {
  for (final MapEntry(key: name, value: demo) in demos.entries) {
    testWidgets('$name fits every size, also with large letters', (tester) async {
      for (final size in const [Size(320, 568), Size(360, 740), Size(768, 1024), Size(1280, 800)]) {
        for (final text in [1.0, 2.0]) {
          await pump(tester, DemoFrame.phone(child: demo), size, text: text);
          expect(tester.takeException(), isNull, reason: 'phone, $size, letters x$text');
          await pump(tester, DemoFrame.desktop(child: demo), size, text: text);
          expect(tester.takeException(), isNull, reason: 'desktop, $size, letters x$text');
        }
      }
    });

    testWidgets('$name meets the contrast and label guidelines', (tester) async {
      final handle = tester.ensureSemantics();
      for (final frame in [DemoFrame.phone(child: demo), DemoFrame.desktop(child: demo)]) {
        await pump(tester, frame, const Size(1280, 800), still: true);
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      }
      handle.dispose();
    });
  }

  testWidgets('a loan is renewed for the chosen time', (tester) async {
    await pump(tester, const DemoFrame.phone(child: SheetDemo()), const Size(390, 780));
    expect(find.text('Due 11 Jan'), findsOneWidget);
    await tester.tap(find.text('Renew').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('4 weeks'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Renew until 8 Feb'));
    await tester.pumpAndSettle();
    expect(find.text('Due 8 Feb'), findsOneWidget);
    expect(find.text('Due 11 Jan'), findsNothing);
  });

  testWidgets('the search keeps its text while another page is open', (tester) async {
    await pump(tester, const DemoFrame.phone(child: NavigationDemo()), const Size(390, 780));
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'moss');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Loans'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Search').last);
    await tester.pumpAndSettle();
    expect(find.text('moss'), findsOneWidget);
    expect(find.text('Moss').hitTestable(), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.textContaining('No book matches'), findsOneWidget);
  });

  testWidgets('a book that is ready is given up only after a yes', (tester) async {
    await pump(tester, const DemoFrame.phone(child: SwipeDemo()), const Size(390, 780));
    await tester.tap(find.byTooltip('Remove Nine Bridges'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Nine Bridges'), findsOneWidget);
    await tester.drag(find.text('Nine Bridges'), const Offset(-330, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Give it up'));
    await tester.pumpAndSettle();
    expect(find.text('Nine Bridges'), findsNothing);
    expect(find.text('Number 8 in line'), findsOneWidget);
  });

  testWidgets('refreshing moves the lines on, and offline keeps them', (tester) async {
    await pump(tester, const DemoFrame.phone(child: RefreshDemo()), const Size(390, 780));
    expect(find.text('1 reader before you'), findsOneWidget);
    await tester.tap(find.text('Refresh'));
    await tester.pump(answerTime);
    await tester.pumpAndSettle();
    expect(find.text('You are next'), findsOneWidget);
    expect(find.text('Updated at 9:42'), findsOneWidget);
    await pump(tester, const DemoFrame.phone(child: RefreshDemo(offline: true)), const Size(390, 780));
    await tester.tap(find.text('Refresh'));
    await tester.pump(answerTime);
    await tester.pumpAndSettle();
    expect(find.textContaining('Could not update'), findsOneWidget);
    expect(find.text('You are next'), findsOneWidget);
  });

  testWidgets('nothing jumps when the books replace their skeleton', (tester) async {
    for (final text in [1.0, 1.5]) {
      await pump(tester, const DemoFrame.desktop(child: SkeletonDemo()), const Size(1280, 1200), text: text);
      final loaded = tester.getSize(find.byType(RowGroup)).height;
      await tester.tap(find.text('Load again'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(Bone), findsWidgets);
      expect(tester.getSize(find.byType(RowGroup)).height, moreOrLessEquals(loaded, epsilon: 2));
      await tester.pump(answerTime);
      await tester.pumpAndSettle();
    }
  });

  testWidgets('a change of the answer loads again', (tester) async {
    await pump(tester, const DemoFrame.phone(child: SkeletonDemo()), const Size(390, 780));
    await pump(tester, const DemoFrame.phone(child: SkeletonDemo(answer: LoadState.failed)), const Size(390, 780));
    expect(find.textContaining('did not load'), findsOneWidget);
    await pump(tester, const DemoFrame.phone(child: SkeletonDemo(answer: LoadState.empty)), const Size(390, 780));
    expect(find.textContaining('No new books'), findsOneWidget);
  });

  testWidgets('a note is added, but not an empty one', (tester) async {
    for (final frame in const [
      DemoFrame.phone(child: FloatingActionDemo()),
      DemoFrame.desktop(child: FloatingActionDemo()),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await pump(tester, frame, const Size(1280, 800));
      await tester.tap(find.text('Add note'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save note'));
      await tester.pumpAndSettle();
      expect(find.text('Write something first'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Ask about the map');
      await tester.tap(find.text('Save note'));
      await tester.pumpAndSettle();
      expect(find.text('Ask about the map'), findsOneWidget);
      expect(find.text('Just now'), findsOneWidget);
    }
  });
}
