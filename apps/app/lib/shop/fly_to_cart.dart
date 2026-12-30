import 'package:flutter/material.dart';

import '../base/base_style.dart';

/// Sends a copy of [child] on an arc from the widget at [from] into the widget at [to], shrinking on the way.
///
/// Completes when it lands. With less motion asked for, or with one end off screen, it completes at once.
Future<void> flyToCart(
  BuildContext context, {
  required GlobalKey from,
  required GlobalKey to,
  required Widget child,
}) async {
  final overlay = Overlay.of(context);
  final space = overlay.context.findRenderObject()! as RenderBox;
  Rect? rectOf(GlobalKey key) {
    final box = key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.attached) return null;
    return MatrixUtils.transformRect(box.getTransformTo(space), Offset.zero & box.size);
  }

  final start = rectOf(from);
  final end = rectOf(to);
  final time = motion(context, 650);
  if (start == null || end == null || time == Duration.zero) return;

  final flight = AnimationController(vsync: overlay, duration: time);
  final entry = OverlayEntry(
    builder: (context) => AnimatedBuilder(
      animation: flight,
      builder: (context, _) {
        final t = Curves.easeInOutCubic.transform(flight.value);
        final centre = Offset.lerp(start.center, end.center, t)! - Offset(0, 90 * 4 * t * (1 - t));
        final scale = 1 - 0.88 * t;
        return Positioned(
          left: centre.dx - start.width / 2,
          top: centre.dy - start.height / 2,
          width: start.width,
          height: start.height,
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: Transform.scale(scale: scale, child: child),
            ),
          ),
        );
      },
    ),
  );
  overlay.insert(entry);
  try {
    await flight.forward().orCancel;
  } on TickerCanceled {
    // The screen went away mid-flight.
  } finally {
    if (entry.mounted) entry.remove();
    entry.dispose();
    flight.dispose();
  }
}
