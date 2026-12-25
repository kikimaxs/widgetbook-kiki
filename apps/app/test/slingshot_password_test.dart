import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:widgetbook_kiki/login/slingshot_motion.dart';
import 'package:widgetbook_kiki/login/slingshot_password.dart';

const strong = 'paper lamp river';

Finder byKey(String name) => find.byKey(ValueKey(name));

Future<void> open(WidgetTester tester, {bool still = false}) => tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: still),
          child: const Material(child: Center(child: SlingshotPassword())),
        ),
      ),
    );

Future<void> submit(WidgetTester tester, String password) async {
  await tester.enterText(byKey('password'), password);
  await tester.pump(const Duration(milliseconds: 400));
  await tester.tap(byKey('create'));
  await tester.pump();
}

String typed(WidgetTester tester) => tester.widget<TextField>(byKey('password')).controller!.text;

void main() {
  test('judges a password by length and pattern', () {
    expect(judge('').$2, '15+ characters, like 3 words.');
    expect(judge('pap').$2, 'Weak. Add 3 more words.');
    expect(judge('paper ').$2, 'Weak. Add 2 more words.');
    expect(judge('paper lamp').$2, 'Weak. Add 1 more word.');
    expect(judge(strong), (Strength.strong, 'Strong. Long beats clever.'));
    for (final common in ['Summer2', 'Summer2026!', 'password', '12345678', 'aaaa', 'abababababababab', 'Summer2026!!!!!!']) {
      expect(judge(common).$1, Strength.common, reason: common);
    }
  });

  test('the line hangs lower the weaker the password is', () {
    expect(restingSag(Strength.empty, 0), 0);
    expect(restingSag(Strength.strong, 16), 0);
    expect(restingSag(Strength.weak, 12), lessThan(restingSag(Strength.weak, 4)));
    expect(restingSag(Strength.common, 11), greaterThan(restingSag(Strength.weak, 4)));
  });

  test('thrown characters go up, stay between the walls, and fall to the floor', () {
    final thrown = Throw(from: [for (var i = 0; i < 11; i++) 66 + i * 10.77], startSag: 13.6);
    for (var i = 0; i < 11; i++) {
      final heights = <double>[];
      for (var t = Throw.release; t <= Throw.end; t += 1 / 60) {
        final (at, _) = thrown.dot(i, t);
        expect(at.dx, inInclusiveRange(8, 352));
        expect(at.dy, lessThanOrEqualTo(632));
        heights.add(at.dy);
      }
      expect(heights.reduce((a, b) => a < b ? a : b), lessThan(230), reason: 'character $i flies above the field');
      expect(thrown.dot(i, Throw.end).$2, 0, reason: 'character $i is gone at the end');
    }
  });

  test('the strong line closes into a ring', () {
    expect((Curl.point(0, 0) - const Offset(lineLeft, lineRest)).distance, lessThan(0.5));
    expect((Curl.point(Curl.closed, 0) - Curl.point(Curl.closed, 1)).distance, lessThan(0.5));
    expect(Curl.radius(Curl.end), greaterThan(410), reason: 'the ring clears the corners of the screen');
  });

  for (final (password, reason) in [('Summer2026!', 'too common'), ('paper', 'too short')]) {
    testWidgets('throws out "$password": $reason', (tester) async {
      await open(tester);
      await submit(tester, password);
      expect(typed(tester), password);
      await tester.pump(const Duration(milliseconds: 600));
      expect(typed(tester), isEmpty);
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Thrown out: $reason. Try 3 or 4 words.'), findsOneWidget);
      expect(tester.widget<TextField>(byKey('password')).focusNode!.hasFocus, isTrue);
      await tester.pumpAndSettle();
      expect(byKey('password'), findsOneWidget, reason: 'still on the form');
      expect(tester.takeException(), isNull);
    });
  }

  for (final gap in [1100, 3000]) {
    testWidgets('a weak password is thrown even when $gap ms pass without a frame', (tester) async {
      await open(tester);
      await submit(tester, 'Summer2026!');
      await tester.pump(Duration(milliseconds: gap));
      await tester.pumpAndSettle();
      expect(typed(tester), isEmpty);
      expect(find.text('Thrown out: too common. Try 3 or 4 words.'), findsOneWidget);
    });
  }

  testWidgets('a new password can be typed while the old one is still falling', (tester) async {
    await open(tester);
    await submit(tester, 'Summer2026!');
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.enterText(byKey('password'), 'pap');
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Weak. Add 3 more words.'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(typed(tester), 'pap');
  });

  testWidgets('a strong password opens the app, and Log out comes back to an empty form', (tester) async {
    await open(tester);
    await submit(tester, strong);
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Creating account'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Account created'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(byKey('create'), findsNothing);
    expect(find.text('Welcome, Mina'), findsOneWidget);

    await tester.tap(byKey('log-out'));
    await tester.pumpAndSettle();
    expect(byKey('create'), findsOneWidget);
    expect(typed(tester), isEmpty);
    expect(find.text('15+ characters, like 3 words.'), findsOneWidget);
  });

  testWidgets('the app greets the name in the email', (tester) async {
    await open(tester);
    await tester.enterText(byKey('email'), 'rafa.p@example.com');
    await submit(tester, strong);
    await tester.pumpAndSettle();
    expect(find.text('Welcome, Rafa'), findsOneWidget);
  });

  testWidgets('an empty password is not thrown', (tester) async {
    await open(tester);
    await tester.tap(byKey('create'));
    await tester.pumpAndSettle();
    expect(find.text('15+ characters, like 3 words.'), findsOneWidget);
  });

  testWidgets('the eye shows and hides the password', (tester) async {
    await open(tester);
    await tester.enterText(byKey('password'), 'paper lamp');
    expect(tester.widget<TextField>(byKey('password')).obscureText, isTrue);
    await tester.tap(byKey('eye'));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(byKey('password')).obscureText, isFalse);
  });

  testWidgets('the longest password still fits in the field', (tester) async {
    await open(tester);
    await tester.enterText(byKey('password'), 'paper lamp river ' * 6);
    await tester.pumpAndSettle();
    expect(typed(tester).length, 64);
    await tester.tap(byKey('eye'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('with reduced motion the result shows at once', (tester) async {
    await open(tester, still: true);
    await submit(tester, 'Summer2026!');
    expect(find.text('Thrown out: too common. Try 3 or 4 words.'), findsOneWidget);
    await submit(tester, strong);
    expect(find.text('Welcome, Mina'), findsOneWidget);
    expect(byKey('create'), findsNothing);
  });
}
