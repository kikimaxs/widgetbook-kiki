import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../base_style.dart';

/// Shows an example the way a phone or a desktop window would, whatever the size of the space around it.
///
/// The example gets its own navigator and messages, so sheets and notices stay inside the frame.
class DemoFrame extends StatelessWidget {
  const DemoFrame.phone({super.key, required this.child}) : desktop = false;
  const DemoFrame.desktop({super.key, required this.child}) : desktop = true;

  static const phoneSize = Size(390, 780);
  static const desktopSize = Size(1120, 720);

  final bool desktop;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final space = constraints.biggest;
          if (desktop) {
            if (space.width >= wideFrom) return _screen(context, space, framed: false);
            // Too narrow for a desktop window: show a smaller picture of one.
            final height = math.max(desktopSize.height, desktopSize.width * space.height / space.width * 0.7);
            return Padding(
              padding: const EdgeInsets.all(12),
              child: Center(
                child: FittedBox(
                  child: _screen(context, Size(desktopSize.width, math.min(height, 900)), framed: true),
                ),
              ),
            );
          }
          if (space.width <= phoneSize.width + 40) return _screen(context, space, framed: false);
          final height = math.min(phoneSize.height, space.height - 32);
          return Center(child: _screen(context, Size(phoneSize.width, height), framed: true));
        },
      );

  Widget _screen(BuildContext context, Size size, {required bool framed}) {
    final media = MediaQuery.of(context);
    final screen = SizedBox.fromSize(
      size: size,
      child: MediaQuery(
        data: framed
            ? media.copyWith(size: size, padding: EdgeInsets.zero, viewPadding: EdgeInsets.zero)
            : media.copyWith(size: size),
        child: Theme(
          data: baseTheme(),
          child: ScrollConfiguration(
            // Lets a mouse pull and swipe like a finger, so every gesture can be tried on a computer.
            behavior: const MaterialScrollBehavior().copyWith(dragDevices: PointerDeviceKind.values.toSet()),
            child: ScaffoldMessenger(
              child: Navigator(
                pages: [MaterialPage<void>(child: child)],
                onDidRemovePage: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    if (!framed) return screen;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(desktop ? 14 : 34),
        border: Border.all(color: const Color(0xFF3A4640), width: desktop ? 1 : 6, strokeAlign: BorderSide.strokeAlignOutside),
      ),
      child: ClipRRect(borderRadius: BorderRadius.circular(desktop ? 14 : 34), child: screen),
    );
  }
}
