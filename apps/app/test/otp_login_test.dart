import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:widgetbook_kiki/login/code_field.dart';
import 'package:widgetbook_kiki/login/otp_login.dart';

Finder hot(String name) => find.byKey(ValueKey(name));

Future<void> open(WidgetTester tester) =>
    tester.pumpWidget(const MaterialApp(home: Material(child: Center(child: OtpLogin()))));

Future<void> logIn(WidgetTester tester) async {
  await tester.tap(hot('primary'));
  await tester.pumpAndSettle();
}

Future<void> typeCode(WidgetTester tester, String value) async {
  await tester.enterText(hot('code'), value);
  await tester.pumpAndSettle();
}

void main() {
  group('code field cuts', () {
    test('start closed, open from left to right and end open', () {
      expect([for (var i = 0; i < 5; i++) splitCut(i, 0)], everyElement(0));
      expect(splitCut(0, 0.4), greaterThan(splitCut(4, 0.4)));
      expect([for (var i = 0; i < 5; i++) splitCut(i, 1)], everyElement(1));
    });

    test('close from both ends towards the middle', () {
      expect([for (var i = 0; i < 5; i++) mergeCut(i, 0)], everyElement(1));
      expect(mergeCut(0, 0.5), lessThan(mergeCut(2, 0.5)));
      expect(mergeCut(4, 0.5), mergeCut(0, 0.5));
      expect([for (var i = 0; i < 5; i++) mergeCut(i, 1)], everyElement(0));
    });
  });

  testWidgets('starts on the password step', (tester) async {
    await open(tester);
    expect(find.text('Log in to Vela'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(hot('code'), findsNothing);
  });

  testWidgets('needs an email and a password', (tester) async {
    await open(tester);
    await tester.enterText(hot('password'), '');
    await logIn(tester);
    expect(find.text('Log in to Vela'), findsOneWidget);
  });

  testWidgets('asks for the code and waits for the user to type it', (tester) async {
    await open(tester);
    await logIn(tester);
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('Two-step verification'), findsOneWidget);
    expect(find.text('Verification code'), findsOneWidget);
    expect(find.text('Verify'), findsOneWidget);
    expect(tester.widget<TextField>(hot('code')).controller!.text, '');
    expect(tester.testTextInput.isVisible, isTrue);
  });

  testWidgets('shows typed digits and ignores Verify while incomplete', (tester) async {
    await open(tester);
    await logIn(tester);
    await typeCode(tester, '48');
    expect(find.text('4'), findsOneWidget);
    expect(find.text('8'), findsOneWidget);
    await tester.tap(hot('primary'));
    await tester.pumpAndSettle();
    expect(find.text('Verify'), findsOneWidget);
  });

  testWidgets('rejects a wrong code and lets the user try again', (tester) async {
    await open(tester);
    await logIn(tester);
    await typeCode(tester, '000000');
    expect(find.text('That code is not right. Try again.'), findsOneWidget);
    expect(tester.widget<TextField>(hot('code')).controller!.text, '');
    expect(tester.testTextInput.isVisible, isTrue);
  });

  testWidgets('accepts the right code, signs in, then signs out', (tester) async {
    await open(tester);
    await logIn(tester);
    await tester.enterText(hot('code'), '482917');
    await tester.pump();
    expect(find.text('Verifying'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.text('Verified'), findsOneWidget);
    expect(find.text('Code accepted.'), findsOneWidget);
    expect(find.text('Signing you in'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Two-step verification'), findsNothing);
    expect(find.text('Total balance'), findsOneWidget);

    await tester.tap(hot('sign-out'));
    await tester.pumpAndSettle();
    expect(find.text('Log in to Vela'), findsOneWidget);
  });

  testWidgets('goes back to the password step', (tester) async {
    await open(tester);
    await logIn(tester);
    await tester.tap(hot('back'));
    await tester.pumpAndSettle();
    expect(find.text('Log in to Vela'), findsOneWidget);
    expect(hot('code'), findsNothing);
  });
}
