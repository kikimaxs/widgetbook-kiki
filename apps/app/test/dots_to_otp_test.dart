import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:widgetbook_kiki/login/code_field.dart' show codeLength;
import 'package:widgetbook_kiki/login/dots_to_otp.dart';
import 'package:widgetbook_kiki/login/dots_to_otp_motion.dart';

Finder byKey(String name) => find.byKey(ValueKey(name));

Future<void> open(WidgetTester tester, {bool still = false, String code = '123456'}) => tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: still),
          child: Material(child: Center(child: DotsToOtp(code: code))),
        ),
      ),
    );

Future<void> logIn(WidgetTester tester) async {
  await tester.tap(byKey('primary'));
  await tester.pumpAndSettle();
}

String codeIn(WidgetTester tester) => tester.widget<TextField>(byKey('code')).controller!.text;

void main() {
  test('any number of password dots ends up on the six places', () {
    for (final count in [1, 2, 5, 6, 9, 40]) {
      double at(int i) => 40 + i * 5;
      final start = Swell.dots(0, count, at);
      expect(start.map((d) => d.$1).toSet(), {for (var i = 0; i < count; i++) at(i)}, reason: '$count dots at the start');
      final end = Swell.dots(Swell.placed, count, at).map((d) => d.$1);
      for (var i = 0; i < codeLength; i++) {
        expect(end.where((x) => (x - boxCentre(i)).abs() < 0.5), isNotEmpty, reason: '$count dots, place $i');
      }
      expect(end.every((x) => [for (var i = 0; i < codeLength; i++) (x - boxCentre(i)).abs()].any((d) => d < 0.5)), isTrue);
    }
  });

  test('the field is one shape until the boxes come loose one by one', () {
    expect(
      Swell.outline(0).single.getBounds(),
      rectMoreOrLessEquals(const Rect.fromLTRB(fieldLeft, -fieldHeight / 2, fieldRight, fieldHeight / 2), epsilon: 0.01),
    );
    expect(Swell.outline(Swell.cut(0) - 0.01), hasLength(1));
    for (var i = 0; i < codeLength - 1; i++) {
      expect(Swell.outline(Swell.cut(i) + 0.01), hasLength(i + 2));
    }
    final boxes = Swell.outline(Swell.ready);
    expect(boxes, hasLength(codeLength));
    for (final (i, box) in boxes.indexed) {
      final bounds = box.getBounds();
      expect(bounds.center.dx, closeTo(boxCentre(i), 0.3));
      expect(bounds.width, closeTo(boxWidth, 0.6));
      expect(bounds.height, closeTo(fieldHeight, 1.5));
    }
  });

  test('the outline never leaves the field sideways and has no gaps in its numbers', () {
    for (var t = 0.0; t <= Swell.end; t += 1 / 240) {
      for (final path in Swell.outline(t)) {
        final bounds = path.getBounds();
        expect(bounds.isFinite, isTrue, reason: 'at $t');
        expect(bounds.left, greaterThanOrEqualTo(fieldLeft - 0.1), reason: 'at $t');
        expect(bounds.right, lessThanOrEqualTo(fieldRight + 0.1), reason: 'at $t');
        expect(bounds.height, lessThan(fieldHeight * 1.25), reason: 'at $t');
      }
    }
  });

  testWidgets('needs an email and a password', (tester) async {
    await open(tester);
    await tester.enterText(byKey('password'), '');
    await logIn(tester);
    expect(find.text('Welcome back'), findsOneWidget);
    await tester.enterText(byKey('password'), 'x');
    await tester.enterText(byKey('email'), ' ');
    await logIn(tester);
    expect(find.text('Welcome back'), findsOneWidget);
    await tester.enterText(byKey('email'), 'sam@example.com');
    await logIn(tester);
    expect(find.text('Two-step verification'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('waits for the user to type the code', (tester) async {
    await open(tester);
    await tester.tap(byKey('primary'));
    await tester.pump();
    expect(find.text('Checking'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Verify'), findsOneWidget);
    expect(tester.widget<TextField>(byKey('code')).focusNode!.hasFocus, isTrue);
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('Verify'), findsOneWidget, reason: 'nothing happens by itself');

    await tester.enterText(byKey('code'), '12a3');
    await tester.pumpAndSettle();
    expect(codeIn(tester), '123');
    for (final digit in ['1', '2', '3']) {
      expect(find.text(digit), findsOneWidget);
    }
    await tester.tap(byKey('primary'));
    await tester.pumpAndSettle();
    expect(find.text('Verify'), findsOneWidget, reason: 'the code is not complete');
  });

  testWidgets('the keyboard keeps talking to the code field while the boxes appear', (tester) async {
    await open(tester);
    await tester.tap(byKey('primary'));
    await tester.pump();
    for (var i = 0; i < 120; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    // Typed on the keyboard, without tapping the field first.
    tester.testTextInput.enterText('12');
    await tester.pumpAndSettle();
    expect(codeIn(tester), '12');
  });

  testWidgets('the right code opens the app, and Sign out comes back', (tester) async {
    await open(tester);
    await logIn(tester);
    await tester.enterText(byKey('code'), '123456');
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Verifying'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Code accepted.'), findsOneWidget);
    expect(find.text('Verified'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(byKey('primary'), findsNothing);
    expect(find.text('Your trips, Sam'), findsOneWidget);
    expect(find.text('Pay my share'), findsOneWidget);

    await tester.tap(byKey('sign-out'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Pay my share'), findsNothing);
    await logIn(tester);
    expect(codeIn(tester), isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a wrong code is refused and can be typed again', (tester) async {
    await open(tester, code: '482917');
    await logIn(tester);
    await tester.enterText(byKey('code'), '123456');
    await tester.pumpAndSettle();
    expect(find.text('That code is not right. Try again.'), findsOneWidget);
    expect(codeIn(tester), isEmpty);
    await tester.enterText(byKey('code'), '4');
    await tester.pumpAndSettle();
    expect(find.text('That code is not right. Try again.'), findsNothing);
    await tester.enterText(byKey('code'), '482917');
    await tester.pumpAndSettle();
    expect(find.text('Your trips, Sam'), findsOneWidget);
    expect(byKey('primary'), findsNothing);
  });

  testWidgets('a code typed before the boxes are done is checked once they are', (tester) async {
    await open(tester);
    await tester.tap(byKey('primary'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.enterText(byKey('code'), '123456');
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Verifying'), findsNothing);
    await tester.pumpAndSettle();
    expect(byKey('primary'), findsNothing);
  });

  testWidgets('goes back to the password, also halfway', (tester) async {
    await open(tester);
    for (final wait in [400, 900, 2500]) {
      await tester.tap(byKey('primary'));
      await tester.pump();
      await tester.pump(Duration(milliseconds: wait));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(byKey('back'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget, reason: 'after $wait ms');
      expect(find.text('Log in'), findsOneWidget);
      expect(tester.widget<TextField>(byKey('password')).controller!.text, 'porto2026');
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('Resend code empties the boxes', (tester) async {
    await open(tester);
    await logIn(tester);
    await tester.enterText(byKey('code'), '12');
    await tester.pump();
    await tester.tap(byKey('resend'));
    await tester.pumpAndSettle();
    expect(codeIn(tester), isEmpty);
  });

  for (final gap in [700, 3000]) {
    testWidgets('still gets to the app when $gap ms pass without a frame', (tester) async {
      await open(tester);
      await tester.tap(byKey('primary'));
      await tester.pump();
      for (var i = 0; i < 4; i++) {
        await tester.pump(Duration(milliseconds: gap));
      }
      await tester.enterText(byKey('code'), '123456');
      for (var i = 0; i < 8; i++) {
        await tester.pump(Duration(milliseconds: gap));
      }
      expect(byKey('primary'), findsNothing);
      expect(find.text('Pay my share'), findsOneWidget);
    });
  }

  testWidgets('with reduced motion every step shows its result at once', (tester) async {
    await open(tester, still: true);
    await tester.tap(byKey('primary'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Two-step verification'), findsOneWidget);
    await tester.enterText(byKey('code'), '000000');
    await tester.pump();
    expect(find.text('That code is not right. Try again.'), findsOneWidget);
    await tester.enterText(byKey('code'), '123456');
    await tester.pump();
    expect(byKey('primary'), findsNothing);
    await tester.tap(byKey('sign-out'));
    await tester.pump();
    expect(find.text('Welcome back'), findsOneWidget);
  });
}
