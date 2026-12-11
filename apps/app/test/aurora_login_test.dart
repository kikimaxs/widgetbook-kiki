import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:widgetbook_kiki/login/aurora_login.dart';
import 'package:widgetbook_kiki/login/aurora_scene.dart';

Finder hot(String name) => find.byKey(ValueKey(name));

Future<void> wait(WidgetTester tester, [int milliseconds = 3000]) async {
  for (var t = 0; t < milliseconds; t += 100) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> open(WidgetTester tester) async {
  await tester.pumpWidget(const MaterialApp(home: Material(child: AuroraLogin())));
  await wait(tester, 2000);
}

AuroraScene scene(WidgetTester tester) => tester.widget<AuroraScene>(find.byType(AuroraScene));

Future<void> signIn(WidgetTester tester, String email, String password) async {
  await tester.enterText(hot('email'), email);
  await tester.enterText(hot('password'), password);
  await tester.tap(hot('sign-in'));
  await wait(tester);
}

void main() {
  testWidgets('shows the card with the demo login', (tester) async {
    await open(tester);
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Demo: aria@example.com / northern-lights'), findsOneWidget);
  });

  testWidgets('every keystroke sends a pulse up the sky', (tester) async {
    await open(tester);
    expect(scene(tester).pulse, 0);
    await tester.enterText(hot('email'), 'a');
    await wait(tester, 300);
    expect(scene(tester).pulse, greaterThan(0));
    await wait(tester, 1500);
    expect(scene(tester).pulse, 0);
  });

  testWidgets('does nothing while a field is empty', (tester) async {
    await open(tester);
    await tester.tap(hot('sign-in'));
    await wait(tester);
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.textContaining('Wrong'), findsNothing);
  });

  testWidgets('a wrong password turns the sky red until the user types again', (tester) async {
    await open(tester);
    await signIn(tester, 'aria@example.com', 'nope');
    expect(find.text('Wrong email or password. Use the demo login below.'), findsOneWidget);
    expect(scene(tester).alarm, 1);
    await tester.enterText(hot('password'), 'northern');
    await wait(tester, 1500);
    expect(find.textContaining('Wrong'), findsNothing);
    expect(scene(tester).alarm, 0);
  });

  testWidgets('the demo login opens the sky and can start over', (tester) async {
    await open(tester);
    await signIn(tester, 'aria@example.com', 'northern-lights');
    await wait(tester, 1000);
    expect(find.text('Welcome back'), findsNothing);
    expect(find.text('Welcome to the sky, Aria', findRichText: true), findsOneWidget);
    await tester.tap(hot('again'));
    await wait(tester);
    expect(find.text('Welcome back'), findsOneWidget);
    expect(tester.widget<TextField>(hot('password')).controller!.text, '');
  });

  testWidgets('the eye shows the password and the box can be unticked', (tester) async {
    await open(tester);
    await tester.tap(hot('eye'));
    await tester.tap(hot('keep'));
    await tester.pump();
    expect(tester.widget<TextField>(hot('password')).obscureText, isFalse);
    expect(find.byIcon(Icons.check_box_outline_blank_rounded), findsOneWidget);
  });
}
