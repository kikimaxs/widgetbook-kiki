import 'package:flutter/material.dart';

import 'dots_to_otp_motion.dart';

typedef FieldShape = ({Path path, Color border, Color fill, double glow});
typedef FieldDot = ({Offset at, double stretch, double radius, Color color});

/// The password field in every form it takes. [Offset.zero] is the left edge of the card at the middle of the field.
class DotsToOtpPainter extends CustomPainter {
  const DotsToOtpPainter({
    required this.shapes,
    this.dots = const [],
    this.flashes = const [],
    this.tick = 0,
    this.tickColor = const Color(0x00000000),
  });

  final List<FieldShape> shapes;
  final List<FieldDot> dots;

  /// Strength of the light in each gap between two boxes.
  final List<double> flashes;

  /// How much of the tick is drawn, from 0 to 1.
  final double tick;
  final Color tickColor;

  @override
  void paint(Canvas canvas, Size size) {
    for (final (:path, :border, :fill, :glow) in shapes) {
      if (glow > 0) {
        canvas.drawPath(
          path,
          Paint()
            ..color = border.withValues(alpha: border.a * 0.4 * glow)
            ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 5),
        );
      }
      canvas
        ..drawPath(path, Paint()..color = fill)
        ..drawPath(
          path,
          Paint()
            ..color = border
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2,
        );
    }

    for (final (i, strength) in flashes.indexed) {
      if (strength == 0) continue;
      final x = boxCentre(i) + (boxWidth + boxGap) / 2;
      final light = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(x, 0), width: 2.4, height: 27),
        const Radius.circular(1.2),
      );
      canvas
        ..drawRRect(
          light,
          Paint()
            ..color = const Color(0xFF6FD6F0).withValues(alpha: 0.8 * strength)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.5),
        )
        ..drawRRect(light, Paint()..color = const Color(0xFF9DF0F8).withValues(alpha: strength));
    }

    for (final (:at, :stretch, :radius, :color) in dots) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: at, width: radius * 2 * stretch, height: radius * 2 / (1 + (stretch - 1) * 0.35)),
          Radius.circular(radius),
        ),
        Paint()..color = color,
      );
    }

    if (tick > 0) {
      final metric = Collapse.tick.computeMetrics().first;
      final line = metric.extractPath(0, metric.length * tick);
      final paint = Paint()
        ..color = tickColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7.6 + tick
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas
        ..drawPath(
          line,
          Paint.from(paint)
            ..color = tickColor.withValues(alpha: 0.35)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
        )
        ..drawPath(line, paint);
    }
  }

  @override
  bool shouldRepaint(DotsToOtpPainter old) => true;
}
