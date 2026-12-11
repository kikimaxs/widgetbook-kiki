import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:widgetbook_kiki/login/catch_button_login.dart';

Finder hot(String name) => find.byKey(ValueKey(name));

Future<void> open(WidgetTester tester) =>
    tester.pumpWidget(const MaterialApp(home: Material(child: Center(child: CatchButtonLogin()))));

Future<void> fill(WidgetTester tester, {String? email, String? password}) async {
  if (email != null) await tester.enterText(hot('email'), email);
  if (password != null) await tester.enterText(hot('password'), password);
  await tester.pumpAndSettle();
}

Offset button(WidgetTester tester) => tester.getCenter(hot('catch-button'));

Future<TestGesture> mouse(WidgetTester tester) async {
  final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await gesture.addPointer(location: Offset.zero);
  addTearDown(gesture.removePointer);
  return gesture;
}

Future<double> dodge(WidgetTester tester) async {
  final home = button(tester);
  final pointer = await mouse(tester);
  await pointer.moveTo(home + const Offset(8, 0));
  await tester.pumpAndSettle();
  return (button(tester).dx - home.dx).abs();
}

void main() {
  testWidgets('runs away from the mouse and comes back', (tester) async {
    await open(tester);
    final home = button(tester);
    final pointer = await mouse(tester);
    await pointer.moveTo(home + const Offset(8, 0));
    await tester.pumpAndSettle();
    expect(button(tester).dx, lessThan(home.dx - 40));
    await pointer.moveTo(button(tester) - const Offset(8, 0));
    await tester.pumpAndSettle();
    expect(button(tester).dx, greaterThan(home.dx + 40));
    await pointer.moveTo(Offset.zero);
    await tester.pumpAndSettle();
    expect(button(tester).dx, closeTo(home.dx, 0.5));
  });

  testWidgets('gets tired once one field is filled', (tester) async {
    await open(tester);
    expect(find.text('Fill both fields to calm it down.'), findsOneWidget);
    await fill(tester, email: 'hello@example.com');
    expect(find.text('Almost there — it is getting tired.'), findsOneWidget);
    expect(await dodge(tester), greaterThan(60));
  });

  for (final (name, email) in [('empty', null), ('half filled', 'hello@example.com')]) {
    testWidgets('cannot be cornered while the form is $name', (tester) async {
      await open(tester);
      await fill(tester, email: email);
      final pointer = await mouse(tester);
      for (var i = 0; i < 12; i++) {
        final target = button(tester) + Offset(i % 3 == 0 ? -40 : 40, 0);
        await pointer.moveTo(target);
        await tester.pumpAndSettle();
        expect(tester.getRect(hot('catch-button')).contains(target), isFalse, reason: 'chase $i');
      }
    });
  }

  testWidgets('every click makes it jump somewhere else and never signs in', (tester) async {
    await open(tester);
    await fill(tester, email: 'hello@example.com');
    for (var i = 0; i < 6; i++) {
      final before = button(tester);
      await tester.tapAt(before, kind: PointerDeviceKind.mouse);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect((button(tester).dx - before.dx).abs(), greaterThan(60), reason: 'click $i');
      expect(find.text('Taking you in…'), findsNothing);
    }
    await tester.pumpAndSettle();
  });

  testWidgets('does not come back under a mouse that stays still after a click', (tester) async {
    await open(tester);
    final home = button(tester);
    final pointer = await mouse(tester);
    await pointer.moveTo(home);
    await pointer.down(home);
    await pointer.up();
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(tester.getRect(hot('catch-button')).contains(home), isFalse);
  });

  testWidgets('does not accept a short password or a broken email', (tester) async {
    await open(tester);
    await fill(tester, email: 'hello', password: 'short');
    expect(find.text('Fill both fields to calm it down.'), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsNothing);
  });

  testWidgets('a touch cannot catch it while the form is empty', (tester) async {
    await open(tester);
    final home = button(tester);
    await tester.tap(hot('catch-button'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(button(tester).dx, isNot(closeTo(home.dx, 10)));
    expect(find.text('Taking you in…'), findsNothing);
    await tester.pumpAndSettle();
    expect(button(tester).dx, closeTo(home.dx, 0.5));
  });

  testWidgets('sits still when both fields are valid, signs in and starts over', (tester) async {
    await open(tester);
    await fill(tester, email: 'hello@example.com', password: 'password123');
    expect(find.text('Caught it. Click away.'), findsOneWidget);
    expect(await dodge(tester), 0);
    await tester.tap(hot('catch-button'));
    await tester.pump();
    expect(find.text('Taking you in…'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pump(const Duration(milliseconds: 900));
    expect(find.text("You're in!"), findsOneWidget);
    expect(find.text('hello@example.com', findRichText: true), findsNothing);
    expect(find.textContaining('hello@example.com', findRichText: true), findsOneWidget);
    expect(find.textContaining('Redirecting in'), findsOneWidget);
    await tester.tap(hot('dashboard'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Fill both fields to calm it down.'), findsOneWidget);
  });

  testWidgets('the form fades, lights run around the card, then the success pieces arrive', (tester) async {
    double shown(String text) => tester
        .widget<Opacity>(find.ancestor(of: find.textContaining(text), matching: find.byType(Opacity)).first)
        .opacity;

    await open(tester);
    await fill(tester, email: 'hello@example.com', password: 'password123');
    await tester.tap(hot('catch-button'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1050));
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('Welcome back'), findsOneWidget);
    expect(hot('frame-lights'), paints..line());
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Welcome back'), findsNothing);
    expect(shown("You're in!"), 0);
    await tester.pump(const Duration(milliseconds: 350));
    expect(shown("You're in!"), greaterThan(0));
    expect(shown('Go to dashboard'), 0);
    await tester.pump(const Duration(milliseconds: 600));
    expect(shown('Go to dashboard'), 1);
    expect(shown('Redirecting in'), 1);
    await tester.pumpAndSettle();
  });

  testWidgets('returns to the form when the redirect counts down', (tester) async {
    await open(tester);
    await fill(tester, email: 'hello@example.com', password: 'password123');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text("You're in!"), findsNothing);
  });

  testWidgets('the eye shows the password', (tester) async {
    await open(tester);
    bool hidden() => tester.widget<TextField>(hot('password')).obscureText;
    expect(hidden(), isTrue);
    await tester.tap(hot('eye'));
    await tester.pump();
    expect(hidden(), isFalse);
  });
}
