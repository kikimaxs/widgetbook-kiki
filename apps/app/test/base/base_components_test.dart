import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:widgetbook_kiki/base/adaptive_navigation.dart';
import 'package:widgetbook_kiki/base/adaptive_sheet.dart';
import 'package:widgetbook_kiki/base/base_style.dart';
import 'package:widgetbook_kiki/base/floating_action_page.dart';
import 'package:widgetbook_kiki/base/refreshable.dart';
import 'package:widgetbook_kiki/base/skeleton.dart';
import 'package:widgetbook_kiki/base/snap_carousel.dart';
import 'package:widgetbook_kiki/base/sticky_sections.dart';
import 'package:widgetbook_kiki/base/swipe_to_remove.dart';

const phone = Size(390, 780);
const desktop = Size(1280, 800);

void resize(WidgetTester tester, Size size) {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  addTearDown(tester.view.reset);
}

Future<void> pump(WidgetTester tester, Widget child, {Size size = phone, bool still = false}) async {
  resize(tester, size);
  await tester.pumpWidget(
    MaterialApp(
      theme: baseTheme(),
      builder: (context, app) =>
          MediaQuery(data: MediaQuery.of(context).copyWith(disableAnimations: still), child: app!),
      home: child,
    ),
  );
}

void main() {
  group('sheet', () {
    Widget page({void Function(String?)? onResult}) => Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                final result = await showAdaptiveSheet<String>(
                  context,
                  title: 'Pick one',
                  builder: (_) => const Column(children: [TextField(), SizedBox(height: 900, child: Text('Long'))]),
                  action: (context) =>
                      FilledButton(onPressed: () => Navigator.pop(context, 'done'), child: const Text('Done')),
                );
                onResult?.call(result);
              },
              child: const Text('Open'),
            ),
          ),
        );

    Future<void> open(WidgetTester tester) async {
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('Pick one'), findsOneWidget);
    }

    testWidgets('rises from the bottom on a phone and returns a result', (tester) async {
      String? result;
      await pump(tester, page(onResult: (value) => result = value));
      await open(tester);
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(tester.getRect(find.byType(BottomSheet)).bottom, phone.height);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(result, 'done');
      expect(find.text('Pick one'), findsNothing);
    });

    testWidgets('is a dialog in the middle on a desktop', (tester) async {
      await pump(tester, page(), size: desktop);
      await open(tester);
      expect(find.byType(BottomSheet), findsNothing);
      expect(tester.getCenter(find.byType(Dialog)).dx, desktop.width / 2);
    });

    for (final size in [phone, desktop]) {
      testWidgets('closes with the button, Escape, back and the scrim at ${size.width}', (tester) async {
        await pump(tester, page(), size: size);
        final ways = <Future<void> Function()>[
          () => tester.tap(find.byTooltip('Close')),
          () => tester.sendKeyEvent(LogicalKeyboardKey.escape),
          () => tester.binding.handlePopRoute(),
          () => tester.tapAt(const Offset(5, 5)),
        ];
        for (final close in ways) {
          await open(tester);
          await close();
          await tester.pumpAndSettle();
          expect(find.text('Pick one'), findsNothing);
          expect(find.text('Open'), findsOneWidget);
        }
      });
    }

    testWidgets('closes when pulled down', (tester) async {
      await pump(tester, page());
      await open(tester);
      await tester.fling(find.text('Pick one'), const Offset(0, 400), 1500);
      await tester.pumpAndSettle();
      expect(find.text('Pick one'), findsNothing);
    });

    testWidgets('keeps the action above the keyboard', (tester) async {
      await pump(tester, page());
      await open(tester);
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byType(FilledButton)).bottom, lessThanOrEqualTo(phone.height - 300));
      expect(tester.takeException(), isNull);
    });
  });

  group('navigation', () {
    const items = [
      NavDestination(label: 'One', icon: Icons.looks_one_outlined, selectedIcon: Icons.looks_one),
      NavDestination(label: 'Two', icon: Icons.looks_two_outlined, selectedIcon: Icons.looks_two, badge: 3),
      NavDestination(label: 'Three', icon: Icons.looks_3_outlined, selectedIcon: Icons.looks_3),
    ];
    Widget app() {
      var page = 0;
      return StatefulBuilder(
        builder: (context, setState) => AdaptiveNavigation(
          destinations: items,
          selected: page,
          onSelected: (value) => setState(() => page = value),
          header: const Text('Name'),
          body: Column(children: [Text('Page $page'), const TextField()]),
        ),
      );
    }

    testWidgets('is a bar at the bottom on a phone, clear of the system bar', (tester) async {
      tester.view.padding = const FakeViewPadding(bottom: 34);
      await pump(tester, app());
      expect(find.text('Name'), findsNothing);
      final item = tester.getRect(find.text('Two'));
      expect(item.bottom, lessThanOrEqualTo(phone.height - 34));
      expect(item.top, greaterThan(phone.height - 110));
      expect(find.text('3'), findsOneWidget);
    });

    testWidgets('moves the marker above the chosen item', (tester) async {
      await pump(tester, app());
      for (final (i, label) in ['One', 'Two', 'Three'].indexed) {
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(find.text('Page $i'), findsOneWidget);
        expect(
          tester.getCenter(find.byKey(const ValueKey('nav-marker'))).dx,
          moreOrLessEquals(tester.getCenter(find.text(label)).dx, epsilon: 1),
        );
      }
    });

    testWidgets('tells screen readers which item is chosen', (tester) async {
      final handle = tester.ensureSemantics();
      for (final size in [phone, desktop]) {
        await pump(tester, app(), size: size);
        expect(
          tester.getSemantics(find.text('One')),
          isSemantics(isButton: true, isSelected: true, hasTapAction: true),
        );
        expect(tester.getSemantics(find.text('Three')), isSemantics(isButton: true, isSelected: false));
      }
      handle.dispose();
    });

    testWidgets('becomes a side column on a desktop and keeps what was typed', (tester) async {
      await pump(tester, app());
      await tester.tap(find.text('Two'));
      await tester.enterText(find.byType(TextField), 'kept');
      tester.view.physicalSize = desktop;
      await tester.pumpAndSettle();
      expect(find.text('Name'), findsOneWidget);
      expect(tester.getRect(find.text('Three')).right, lessThan(240));
      expect(find.text('Page 1'), findsOneWidget);
      expect(find.text('kept'), findsOneWidget);
      tester.view.physicalSize = phone;
      await tester.pumpAndSettle();
      expect(find.text('kept'), findsOneWidget);
    });

    testWidgets('works with the keyboard alone', (tester) async {
      await pump(tester, app(), size: desktop);
      for (var i = 0; i < 2; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text('Page 1'), findsOneWidget);
    });
  });

  group('snap', () {
    Widget row() => Scaffold(
          body: SnapCarousel(
            label: 'Cards',
            itemCount: 8,
            itemWidth: 200,
            height: 100,
            itemBuilder: (_, i) => ColoredBox(color: Colors.white, child: Text('Card $i')),
          ),
        );
    double offset(WidgetTester tester) =>
        tester.state<ScrollableState>(find.byType(Scrollable).first).position.pixels;

    testWidgets('comes to rest on a card, after a slow drag and after a fling', (tester) async {
      await pump(tester, row());
      await tester.timedDrag(find.byType(ListView), const Offset(-150, 0), const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(offset(tester), moreOrLessEquals(216, epsilon: 1));
      expect(find.text('2 of 8'), findsOneWidget);
      await tester.timedDrag(find.byType(ListView), const Offset(-60, 0), const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(offset(tester), moreOrLessEquals(216, epsilon: 1));
      await tester.fling(find.byType(ListView), const Offset(-120, 0), 900);
      await tester.pumpAndSettle();
      expect(offset(tester) % 216, anyOf(lessThan(1), greaterThan(215)));
      expect(offset(tester), greaterThan(400));
    });

    for (final size in [phone, desktop]) {
      testWidgets('the buttons walk to the end and back at ${size.width}', (tester) async {
        await pump(tester, row(), size: size);
        await tester.pumpAndSettle();
        IconButton button(String name) =>
            tester.widget(find.ancestor(of: find.byTooltip(name), matching: find.byType(IconButton)).first);
        expect(button('Previous').onPressed, isNull);
        var steps = 0;
        while (button('Next').onPressed != null) {
          await tester.tap(find.byTooltip('Next'));
          await tester.pumpAndSettle();
          expect(++steps, lessThan(9));
        }
        expect(find.text('8 of 8'), findsOneWidget);
        while (button('Previous').onPressed != null) {
          await tester.tap(find.byTooltip('Previous'));
          await tester.pumpAndSettle();
          expect(--steps, greaterThan(-9));
        }
        expect(offset(tester), 0);
      });
    }

    testWidgets('moves with the arrow keys', (tester) async {
      await pump(tester, row(), size: desktop);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(offset(tester), moreOrLessEquals(216, epsilon: 1));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(offset(tester), 0);
    });

    testWidgets('has nothing to press when every card fits', (tester) async {
      await pump(tester, row(), size: const Size(2400, 800));
      await tester.pumpAndSettle();
      expect(find.text('8 of 8'), findsNothing);
      for (final name in ['Previous', 'Next']) {
        expect(tester.widget<IconButton>(find.widgetWithIcon(
          IconButton,
          name == 'Next' ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded,
        )).onPressed, isNull);
      }
    });
  });

  group('swipe', () {
    late List<String> items;
    Widget list({Future<bool> Function()? confirm}) {
      items = ['A', 'B', 'C'];
      return Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) => ListView(
            children: [
              for (final item in items)
                SwipeToRemove(
                  key: ValueKey(item),
                  name: item,
                  confirm: confirm,
                  onRemove: () {
                    final at = items.indexOf(item);
                    setState(() => items.remove(item));
                    showUndo(
                      context,
                      message: '$item removed',
                      onUndo: () => setState(() => items.insert(at, item)),
                    );
                  },
                  child: SizedBox(height: 60, child: Text('Row $item')),
                ),
            ],
          ),
        ),
      );
    }

    testWidgets('removes with a swipe and brings it back in its place', (tester) async {
      await pump(tester, list());
      await tester.drag(find.text('Row B'), const Offset(-330, 0));
      await tester.pumpAndSettle();
      expect(items, ['A', 'C']);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(items, ['A', 'B', 'C']);
      expect(find.text('Row B'), findsOneWidget);
    });

    testWidgets('a short swipe or one to the right removes nothing', (tester) async {
      await pump(tester, list());
      for (final by in [-80.0, 330.0]) {
        await tester.timedDrag(find.text('Row B'), Offset(by, 0), const Duration(seconds: 1));
        await tester.pumpAndSettle();
        expect(items, ['A', 'B', 'C']);
      }
    });

    testWidgets('removes once with the button, also when pressed twice', (tester) async {
      await pump(tester, list(), size: desktop);
      await tester.tap(find.byTooltip('Remove B'));
      await tester.pump(const Duration(milliseconds: 20));
      await tester.tap(find.byTooltip('Remove B'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(items, ['A', 'C']);
    });

    testWidgets('asks first and stays when the answer is no', (tester) async {
      var answer = false;
      var asked = 0;
      Future<bool> confirm() async {
        asked++;
        return answer;
      }

      await pump(tester, list(confirm: confirm));
      await tester.drag(find.text('Row B'), const Offset(-330, 0));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Remove B'));
      await tester.pumpAndSettle();
      expect(asked, 2);
      expect(items, ['A', 'B', 'C']);
      answer = true;
      await tester.tap(find.byTooltip('Remove B'));
      await tester.pumpAndSettle();
      expect(items, ['A', 'C']);
    });

    testWidgets('the message leaves by itself', (tester) async {
      await pump(tester, list());
      await tester.tap(find.byTooltip('Remove A'));
      await tester.pumpAndSettle();
      expect(find.text('A removed'), findsOneWidget);
      await tester.pump(const Duration(seconds: 7));
      await tester.pumpAndSettle();
      expect(find.text('A removed'), findsNothing);
    });

    testWidgets('works without motion', (tester) async {
      await pump(tester, list(), still: true);
      await tester.tap(find.byTooltip('Remove A'));
      await tester.pumpAndSettle();
      await tester.drag(find.text('Row B'), const Offset(-330, 0));
      await tester.pumpAndSettle();
      expect(items, ['C']);
      expect(tester.takeException(), isNull);
    });
  });

  group('refresh', () {
    late int calls;
    late Completer<void> answer;
    Widget list() {
      calls = 0;
      answer = Completer();
      return Scaffold(
        body: Refreshable(
          status: 'Fresh',
          onRefresh: () {
            calls++;
            return answer.future;
          },
          slivers: const [SliverToBoxAdapter(child: SizedBox(height: 80, child: Text('Row')))],
        ),
      );
    }

    testWidgets('pulls, waits and tells when it is done', (tester) async {
      await pump(tester, list());
      await tester.fling(find.text('Row'), const Offset(0, 300), 1000);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(calls, 1);
      expect(find.text('Updating…'), findsOneWidget);
      answer.complete();
      await tester.pumpAndSettle();
      expect(find.text('Fresh'), findsOneWidget);
    });

    testWidgets('the button and a pull at the same time ask once', (tester) async {
      await pump(tester, list(), size: desktop);
      await tester.tap(find.text('Refresh'));
      await tester.pump();
      await tester.pump();
      expect(find.text('Updating…'), findsOneWidget);
      await tester.fling(find.text('Row'), const Offset(0, 300), 1000);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(calls, 1);
      answer.complete();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Refresh'));
      await tester.pumpAndSettle();
      expect(calls, 2);
    });

    testWidgets('keeps the list when it fails and tries again', (tester) async {
      await pump(tester, list());
      await tester.tap(find.text('Refresh'));
      await tester.pump();
      answer.completeError(Exception('offline'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Could not update'), findsOneWidget);
      expect(find.text('Row'), findsOneWidget);
      answer = Completer()..complete();
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('Fresh'), findsOneWidget);
    });

    testWidgets('may be closed while it is waiting', (tester) async {
      await pump(tester, list());
      await tester.tap(find.text('Refresh'));
      await tester.pump();
      await tester.pumpWidget(const SizedBox());
      answer.complete();
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });

  group('skeleton', () {
    Widget loader(LoadState state, {VoidCallback? onRetry}) => Scaffold(
          body: SkeletonLoader(
            state: state,
            skeleton: const Bone(width: 200, height: 40),
            builder: (_) => const Text('Content'),
            emptyText: 'Nothing',
            failedText: 'Broken',
            onRetry: onRetry ?? () {},
          ),
        );

    testWidgets('ends in content, in nothing, or in a way to try again', (tester) async {
      var retries = 0;
      await pump(tester, loader(LoadState.loading));
      await tester.pump(const Duration(seconds: 3));
      expect(find.byType(Bone), findsOneWidget);
      expect(find.text('Content'), findsNothing);
      for (final (state, text) in [
        (LoadState.ready, 'Content'),
        (LoadState.empty, 'Nothing'),
        (LoadState.failed, 'Broken'),
      ]) {
        await pump(tester, loader(state, onRetry: () => retries++));
        await tester.pumpAndSettle();
        expect(find.byType(Bone), findsNothing);
        expect(find.text(text), findsOneWidget);
      }
      await tester.tap(find.text('Try again'));
      expect(retries, 1);
    });

    testWidgets('stands still without motion', (tester) async {
      await pump(tester, loader(LoadState.loading), still: true);
      await tester.pumpAndSettle();
      expect(find.byType(Bone), findsOneWidget);
    });

    testWidgets('the light crosses the bones and leaves the card between them alone', (tester) async {
      final area = GlobalKey();
      await pump(
        tester,
        Center(
          child: RepaintBoundary(
            key: area,
            child: const Shimmer(
              child: ColoredBox(
                color: Colors.white,
                child: SizedBox(
                  width: 300,
                  height: 100,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [Bone(width: 300, height: 30, radius: 0), Bone(width: 300, height: 30, radius: 0)],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      Future<List<int>> row(int y) async => (await tester.runAsync(() async {
            final image = await (area.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
            final bytes = (await image.toByteData())!;
            return [for (var x = 5; x < 295; x += 10) bytes.getUint8((y * image.width + x) * 4)];
          }))!;
      await tester.pump(const Duration(milliseconds: 750));
      final bone = await row(15);
      expect(bone.toSet().length, greaterThan(3), reason: 'the band is on the bone');
      for (final (i, value) in (await row(85)).indexed) {
        expect(value, closeTo(bone[i], 2), reason: 'it is one band for all bones');
      }
      expect((await row(50)).toSet(), {255}, reason: 'the card stays white');
    });

    testWidgets('says that it is loading', (tester) async {
      final handle = tester.ensureSemantics();
      await pump(tester, loader(LoadState.loading));
      expect(find.bySemanticsLabel('Loading'), findsOneWidget);
      handle.dispose();
    });
  });

  group('floating action', () {
    late int pressed;
    Widget page() {
      pressed = 0;
      return FloatingActionPage(
        title: 'Things',
        actionLabel: 'Add',
        actionIcon: Icons.add,
        onAction: () => pressed++,
        slivers: [SliverList.list(children: [for (var i = 0; i < 40; i++) SizedBox(height: 50, child: Text('Row $i'))])],
      );
    }

    testWidgets('floats on a phone, folds on the way down and still works', (tester) async {
      await pump(tester, page());
      final fab = find.byType(FloatingActionButton);
      final open = tester.getSize(fab).width;
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(tester.getSize(fab).width, lessThan(open));
      expect(find.byTooltip('Add'), findsOneWidget);
      await tester.tap(fab);
      expect(pressed, 1);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 100));
      await tester.pumpAndSettle();
      expect(tester.getSize(fab).width, open);
    });

    testWidgets('does not cover the last row', (tester) async {
      await pump(tester, page());
      await tester.fling(find.byType(CustomScrollView), const Offset(0, -3000), 9000);
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.text('Row 39')).bottom,
        lessThanOrEqualTo(tester.getRect(find.byType(FloatingActionButton)).top),
      );
    });

    testWidgets('is a button next to the title on a desktop', (tester) async {
      await pump(tester, page(), size: desktop);
      expect(find.byType(FloatingActionButton), findsNothing);
      await tester.tap(find.text('Add'));
      expect(pressed, 1);
    });
  });

  group('sticky header', () {
    Widget list({Widget? columns}) => Scaffold(
          body: StickySections(
            title: 'Everything',
            columns: columns,
            sections: [
              for (final name in ['First', 'Second', 'Third'])
                StickySection(
                  label: name,
                  children: [for (var i = 0; i < 12; i++) SizedBox(height: 60, child: Text('$name $i'))],
                ),
            ],
          ),
        );

    testWidgets('the title shrinks and stays, and each section takes over from the last', (tester) async {
      await pump(tester, list());
      final tall = tester.getSize(find.text('Everything')).height;
      final scroll = tester.state<ScrollableState>(find.byType(Scrollable)).position;
      scroll.jumpTo(300);
      await tester.pump();
      expect(tester.getSize(find.text('Everything')).height, lessThan(tall));
      final title = tester.getRect(find.text('Everything'));
      final first = tester.getRect(find.text('First'));
      expect(title.top, greaterThanOrEqualTo(0));
      expect(first.top, inInclusiveRange(title.bottom, title.bottom + 30));
      scroll.jumpTo(1000);
      await tester.pump();
      expect(tester.getTopLeft(find.text('Second')).dy, moreOrLessEquals(first.top, epsilon: 1));
      expect(find.text('First').hitTestable(), findsNothing);
    });

    testWidgets('the heads of the columns stay between the title and the section', (tester) async {
      await pump(tester, list(columns: const Text('Heads')), size: desktop);
      tester.state<ScrollableState>(find.byType(Scrollable)).position.jumpTo(300);
      await tester.pump();
      final heads = tester.getRect(find.text('Heads'));
      expect(heads.top, greaterThanOrEqualTo(tester.getRect(find.text('Everything')).bottom));
      expect(tester.getRect(find.text('First')).top, greaterThanOrEqualTo(heads.bottom));
    });
  });
}
