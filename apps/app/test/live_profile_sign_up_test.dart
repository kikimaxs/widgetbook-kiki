import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:widgetbook_kiki/signup/form_parts.dart' show NamedField;
import 'package:widgetbook_kiki/signup/live_profile_sign_up.dart';
import 'package:widgetbook_kiki/signup/panel_parts.dart';
import 'package:widgetbook_kiki/signup/profile_photo.dart';
import 'package:widgetbook_kiki/signup/sign_up_motion.dart';

Finder byKey(String name) => find.byKey(ValueKey(name));

Finder inProfile(Finder finder) => find.descendant(of: find.byType(ProfileCard), matching: finder);

ProfileCard profile(WidgetTester tester) => tester.widget<ProfileCard>(find.byType(ProfileCard));

Future<void> open(WidgetTester tester, {bool still = false, Size size = const Size(1254, 893)}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: still),
          child: const Material(child: Center(child: LiveProfileSignUp())),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Lets a sequence of waits and movements finish. Spinners would keep `pumpAndSettle` busy.
Future<void> pass(WidgetTester tester, double seconds) async {
  for (var i = 0; i < seconds * 20; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> type(WidgetTester tester, String field, String text) async {
  await tester.tap(byKey(field));
  await tester.pump();
  tester.testTextInput.enterText(text);
  await tester.pump();
}

Future<void> toDetails(WidgetTester tester) async {
  await tester.tap(byKey('to-sign-up'));
  await pass(tester, 1.2);
}

Future<void> toCode(WidgetTester tester) async {
  await toDetails(tester);
  await type(tester, 'name', 'Ira Kapoor');
  await type(tester, 'email', 'ira@kapoor.example');
  await type(tester, 'handle', 'ira.kapoor');
  await pass(tester, 1);
  await tester.tap(byKey('continue'));
  await pass(tester, 2);
}

Future<void> toPhoto(WidgetTester tester) async {
  await toCode(tester);
  tester.testTextInput.enterText('482913');
  await pass(tester, 3);
}

Future<void> dropFile(WidgetTester tester, Offset to) async {
  final gesture = await tester.startGesture(tester.getCenter(byKey('file')));
  await gesture.moveBy(const Offset(0, -30));
  await gesture.moveTo(to);
  await tester.pump(const Duration(milliseconds: 50));
  await gesture.up();
  await pass(tester, 1.2);
}

void main() {
  group('motion', () {
    test('the panel changes sides with its right edge in front', () {
      expect(Sides.panel(0), const Rect.fromLTRB(14, 54, 576, 754));
      expect(Sides.panel(Sides.end), const Rect.fromLTRB(604, 54, 1166, 754));
      var widest = 0.0;
      var before = Sides.panel(0);
      for (var t = 0.0; t <= Sides.end; t += 1 / 120) {
        final panel = Sides.panel(t);
        expect(panel.left, greaterThanOrEqualTo(before.left));
        expect(panel.right, greaterThanOrEqualTo(before.right));
        expect(panel.width, greaterThan(561.9));
        widest = math.max(widest, panel.width);
        before = panel;
      }
      expect(widest, greaterThan(640));
    });

    test('at the end the panel fills the window and the pictures spread out', () {
      expect(Opening.panel(0), Sides.panel(Sides.end));
      expect(Opening.panel(Opening.settled).left, 14);
      expect(lakeRoute.at(Sides.end, 0).place, lakeRoute.corner.place);
      expect(lakeRoute.at(Sides.end, Opening.settled).place, lakeRoute.spread.place);
    });

    test('a photo never leaves an empty edge in the round window', () {
      for (final zoom in [1.0, 1.5, 3.0, 9.0]) {
        for (final far in const [Offset(900, 900), Offset(-900, 40), Offset(3, -900)]) {
          final framing = const Framing().zoomedTo(zoom).movedBy(far);
          expect(framing.zoom, inInclusiveRange(1, Framing.maxZoom));
          final photo = Rect.fromCenter(
            center: framing.shift,
            width: Framing.photo.width * framing.zoom,
            height: Framing.photo.height * framing.zoom,
          ).inflate(0.001);
          const hole = Rect.fromLTRB(-Framing.radius, -Framing.radius, Framing.radius, Framing.radius);
          expect(photo.contains(hole.topLeft) && photo.contains(hole.bottomRight), isTrue, reason: '$zoom $far');
        }
      }
    });

    test('the upload only goes up and the confetti fades out', () {
      expect(uploaded(0), 0);
      expect(uploaded(1), 1);
      for (var t = 0.0; t < 1; t += 0.05) {
        expect(uploaded(t + 0.05), greaterThan(uploaded(t)));
      }
      final flake = Flake(math.Random(1));
      expect(flake.place(0), Offset.zero);
      expect(flake.place(0.3).dy, isNegative);
      expect(flake.opacity(Flake.life), 0);
    });
  });

  group('log in', () {
    testWidgets('says what is missing and points to signing up', (tester) async {
      await open(tester);
      await tester.tap(byKey('log-in'));
      await tester.pumpAndSettle();
      expect(find.text('Enter your email address first.'), findsOneWidget);
      await type(tester, 'log-in-email', 'ira@kapoor.example');
      await tester.tap(byKey('log-in'));
      await tester.pumpAndSettle();
      expect(find.text('Enter your password too.'), findsOneWidget);
      await type(tester, 'password', 'secret');
      await tester.tap(byKey('log-in'));
      await pass(tester, 1);
      expect(find.text('No account with that email yet. Sign up first.'), findsOneWidget);
    });

    testWidgets('the switch goes there and back', (tester) async {
      await open(tester);
      expect(find.byType(ProfileCard), findsNothing);
      await toDetails(tester);
      expect(find.byType(ProfileCard), findsOneWidget);
      expect(find.text('Welcome back'), findsNothing);
      await tester.tap(byKey('have-account'));
      await pass(tester, 1.2);
      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.byType(ProfileCard), findsNothing);
      await tester.tap(byKey('create-an-account'));
      await pass(tester, 1.2);
      expect(find.byType(ProfileCard), findsOneWidget);
    });
  });

  group('details', () {
    testWidgets('the profile follows every letter', (tester) async {
      await open(tester);
      await toDetails(tester);
      await type(tester, 'name', 'Ira');
      expect(inProfile(find.text('I')), findsWidgets);
      await type(tester, 'name', 'Ira Kapoor');
      expect(inProfile(find.text('IK')), findsOneWidget);
      expect(inProfile(find.bySemanticsLabel('Ira Kapoor')), findsOneWidget);
      await type(tester, 'email', 'ira@kapoor.example');
      expect(inProfile(find.bySemanticsLabel('ira@kapoor.example')), findsOneWidget);
      expect(inProfile(find.text(' · only you')), findsOneWidget);
      await type(tester, 'handle', 'Ira Kapoor!');
      expect(profile(tester).handle, 'irakapoor');
      expect(inProfile(find.bySemanticsLabel('@irakapoor')), findsOneWidget);
    });

    testWidgets('the username is checked after typing', (tester) async {
      await open(tester);
      await toDetails(tester);
      await type(tester, 'handle', 'ira');
      await pass(tester, 0.4);
      expect(find.text('Checking @ira…'), findsOneWidget);
      expect(profile(tester).handleFree, isFalse);
      await pass(tester, 0.6);
      expect(find.text('Nice, @ira is yours.'), findsOneWidget);
      expect(profile(tester).handleFree, isTrue);
      await type(tester, 'handle', 'ir');
      await pass(tester, 1);
      expect(profile(tester).handleFree, isFalse);
      expect(find.text('3–20 characters: letters, numbers, dots, underscores'), findsOneWidget);
    });

    testWidgets('continuing asks for what is missing', (tester) async {
      await open(tester);
      await toDetails(tester);
      final focus = {for (final name in ['name', 'email', 'handle']) name: tester.widget<NamedField>(byKey(name)).focus};
      for (final (field, text, note) in const [
        ('name', 'Ira', 'Add your full name first.'),
        ('email', 'ira@kapoor.example', 'Enter a full email address, like ira@studio.example.'),
        ('handle', 'ira', 'Pick a username with at least 3 characters.'),
      ]) {
        await tester.tap(byKey('continue'));
        await tester.pumpAndSettle();
        expect(find.text(note), findsOneWidget);
        expect(focus[field]!.hasFocus, isTrue);
        await type(tester, field, text);
      }
      await tester.tap(byKey('continue'));
      await pass(tester, 2);
      expect(find.text('Verify your email'), findsOneWidget);
    });
  });

  group('code', () {
    testWidgets('comes in a message and can be typed right away', (tester) async {
      await open(tester);
      await toCode(tester);
      expect(find.text('Enter the code we sent to ira@kapoor.example'), findsOneWidget);
      expect(find.textContaining('482 913', findRichText: true), findsOneWidget);
      expect(tester.testTextInput.hasAnyClients, isTrue);
      tester.testTextInput.enterText('482913');
      await pass(tester, 3);
      expect(find.text('Add a profile photo'), findsOneWidget);
      expect(inProfile(find.text(' · verified')), findsOneWidget);
      expect(find.textContaining('482 913', findRichText: true), findsNothing);
    });

    testWidgets('a wrong one can be tried again', (tester) async {
      await open(tester);
      await toCode(tester);
      tester.testTextInput.enterText('111111');
      await pass(tester, 1);
      expect(find.text('That code is not right. Try again.'), findsOneWidget);
      expect(tester.widget<TextField>(byKey('code')).controller!.text, isEmpty);
      tester.testTextInput.enterText('482913');
      await pass(tester, 3);
      expect(find.text('Add a profile photo'), findsOneWidget);
    });

    testWidgets('can be sent again when the time is up', (tester) async {
      await open(tester);
      await toCode(tester);
      expect(byKey('resend'), findsNothing);
      await pass(tester, 31);
      await tester.tap(byKey('resend'));
      await pass(tester, 0.5);
      expect(find.text('Resend in 0:30'), findsOneWidget);
    });

    testWidgets('the email address can be changed', (tester) async {
      await open(tester);
      await toCode(tester);
      await tester.tap(byKey('change-email'));
      await pass(tester, 1);
      expect(find.text('Create your account'), findsOneWidget);
      expect(tester.widget<NamedField>(byKey('email')).controller.text, 'ira@kapoor.example');
      expect(find.textContaining('482 913', findRichText: true), findsNothing);
    });
  });

  group('photo', () {
    testWidgets('a file dropped on the circle opens the editor', (tester) async {
      await open(tester);
      await toPhoto(tester);
      final rest = tester.getCenter(byKey('file'));
      await dropFile(tester, tester.getCenter(byKey('circle')) + const Offset(260, 40));
      expect(find.byType(PhotoEditor), findsNothing);
      expect(tester.getCenter(byKey('file')), offsetMoreOrLessEquals(rest, epsilon: 0.5));
      await dropFile(tester, tester.getCenter(byKey('circle')));
      expect(find.byType(PhotoEditor), findsOneWidget);
      expect(byKey('file'), findsNothing);
    });

    testWidgets('the framing is saved and shown in the profile', (tester) async {
      await open(tester);
      await toPhoto(tester);
      await dropFile(tester, tester.getCenter(byKey('circle')));
      await tester.drag(byKey('zoom'), const Offset(0, 0));
      final zoom = tester.getRect(byKey('zoom'));
      await tester.tapAt(Offset(zoom.center.dx, zoom.center.dy));
      await tester.pump();
      expect(find.text('2.0×'), findsOneWidget);
      await tester.drag(byKey('crop'), const Offset(-40, 30));
      await tester.pump();
      final framing = tester.widget<PhotoEditor>(find.byType(PhotoEditor)).framing;
      expect(framing.zoom, closeTo(2, 0.05));
      expect(framing.shift.dx, isNegative);
      expect(framing.shift.dy, isPositive);
      await tester.tap(byKey('editor-save'));
      await pass(tester, 1);
      expect(find.byType(PhotoEditor), findsNothing);
      expect(find.textContaining('Uploading…'), findsOneWidget);
      expect(profile(tester).picture, isNull);
      await pass(tester, 3);
      expect(find.text('Uploaded · looking great'), findsOneWidget);
      expect(profile(tester).picture!.framing, framing);
      // The same framing is there when the photo is changed.
      await tester.tap(byKey('upload'));
      await pass(tester, 1);
      expect(tester.widget<PhotoEditor>(find.byType(PhotoEditor)).framing, framing);
    });

    testWidgets('cancelling puts the file back', (tester) async {
      await open(tester);
      await toPhoto(tester);
      for (final close in ['editor-cancel', 'editor-close', null]) {
        await tester.tap(byKey('upload'));
        await pass(tester, 1.5);
        expect(find.byType(PhotoEditor), findsOneWidget);
        close == null ? await tester.sendKeyEvent(LogicalKeyboardKey.escape) : await tester.tap(byKey(close));
        await pass(tester, 1);
        expect(find.byType(PhotoEditor), findsNothing);
        expect(byKey('file'), findsOneWidget);
      }
      expect(profile(tester).picture, isNull);
    });

    testWidgets('an avatar can be picked instead', (tester) async {
      await open(tester);
      await toPhoto(tester);
      await tester.tap(byKey('avatar-3'));
      await pass(tester, 2);
      expect(find.text('Avatar picked · looking great'), findsOneWidget);
      expect(profile(tester).picture!.avatar, 3);
    });
  });

  group('the end', () {
    testWidgets('welcomes by first name, goes back to editing and starts over', (tester) async {
      await open(tester);
      await toPhoto(tester);
      await tester.tap(byKey('avatar-0'));
      await pass(tester, 2);
      await tester.tap(byKey('create'));
      await pass(tester, 4);
      expect(find.text('Welcome to Moonweave, Ira'), findsOneWidget);
      expect(find.text('Your account is ready · moonweave.example/@ira.kapoor'), findsOneWidget);
      expect(find.text('Add a profile photo'), findsNothing);
      await tester.tap(byKey('edit-profile'));
      await pass(tester, 1.5);
      expect(find.text('Add a profile photo'), findsOneWidget);
      expect(profile(tester).picture!.avatar, 0);
      await tester.tap(byKey('create'));
      await pass(tester, 4);
      await tester.tap(byKey('studio'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);
      await toDetails(tester);
      expect(profile(tester).name, isEmpty);
      expect(profile(tester).picture, isNull);
      expect(profile(tester).emailVerified, isFalse);
    });

    testWidgets('works without a photo and with very long words', (tester) async {
      await open(tester);
      await toDetails(tester);
      await type(tester, 'name', 'Wolfeschlegelsteinhausenbergerdorffwelche Senior');
      await type(tester, 'email', '${'long' * 10}@${'mail' * 3}.example');
      await type(tester, 'handle', 'a.very_long.username1');
      await pass(tester, 1);
      await tester.tap(byKey('continue'));
      await pass(tester, 2);
      tester.testTextInput.enterText('482913');
      await pass(tester, 3);
      await tester.tap(byKey('create'));
      await pass(tester, 4);
      expect(find.textContaining('Welcome to Moonweave'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('leaving in the middle stops what was going on', (tester) async {
    await open(tester);
    await toPhoto(tester);
    await tester.tap(byKey('avatar-1'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(byKey('have-account'));
    await pass(tester, 3);
    expect(find.text('Welcome back'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('with reduced motion every step is still there', (tester) async {
    await open(tester, still: true);
    await tester.tap(byKey('to-sign-up'));
    await tester.pump();
    expect(find.text('Welcome back'), findsNothing);
    await type(tester, 'name', 'Ira Kapoor');
    await type(tester, 'email', 'ira@kapoor.example');
    await type(tester, 'handle', 'ira.kapoor');
    await pass(tester, 1);
    await tester.tap(byKey('continue'));
    await pass(tester, 1);
    tester.testTextInput.enterText('482913');
    await pass(tester, 2);
    await tester.tap(byKey('upload'));
    await pass(tester, 1);
    await tester.tap(byKey('editor-save'));
    await pass(tester, 1);
    expect(profile(tester).picture!.framing, isNotNull);
    await tester.tap(byKey('create'));
    await pass(tester, 1);
    expect(find.text('Welcome to Moonweave, Ira'), findsOneWidget);
    expect(find.byWidgetPredicate((w) => w is CustomPaint && w.painter is ConfettiPainter), findsNothing);
  });

  testWidgets('fits small screens', (tester) async {
    for (final size in const [Size(360, 640), Size(889, 700), Size(1600, 1000)]) {
      await open(tester, size: size);
      expect(tester.takeException(), isNull, reason: '$size');
    }
  });
}
