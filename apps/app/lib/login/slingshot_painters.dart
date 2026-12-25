import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'slingshot_motion.dart';

/// One character of the password: a glyph that turns into a dot as [masked] goes from 0 to 1.
class SlingChar {
  const SlingChar(this.at, {this.glyph = '', this.masked = 1, this.radius = 3.5, this.opacity = 1});

  final Offset at;
  final String glyph;
  final double masked;
  final double radius;
  final double opacity;
}

const _ink = Color(0xFFF3F8FF);

void _paintChars(Canvas canvas, List<SlingChar> chars, {TextStyle? style, bool shadow = false}) {
  for (final c in chars) {
    if (c.masked < 1 && c.glyph.trim().isNotEmpty) {
      final text = TextPainter(
        text: TextSpan(text: c.glyph, style: style?.copyWith(color: _ink.withValues(alpha: 1 - c.masked))),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(canvas, c.at - Offset(text.width / 2, text.height / 2));
      text.dispose();
    }
    if (c.masked <= 0 || c.opacity <= 0) continue;
    if (shadow) {
      canvas.drawCircle(
        c.at + const Offset(0, 2),
        c.radius,
        Paint()
          ..color = Colors.black.withValues(alpha: 0.3 * c.opacity)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
      );
    }
    canvas.drawCircle(
      c.at,
      c.radius * (0.45 + 0.55 * c.masked),
      Paint()..color = _ink.withValues(alpha: c.masked * c.opacity),
    );
  }
}

/// The dark body of the password field, with sides and top border. Its bottom follows the line.
class FieldPainter extends CustomPainter {
  const FieldPainter({required this.line, required this.focus, required this.gap});

  final SlingLine line;
  final double focus;
  final double gap;

  static const top = 320.6;
  static const _corner = 7.0;

  @override
  void paint(Canvas canvas, Size size) {
    const middle = (lineLeft + lineRight) / 2;
    final body = Path()
      ..moveTo(lineLeft, lineRest)
      ..lineTo(lineLeft, top + _corner)
      ..quadraticBezierTo(lineLeft, top, lineLeft + _corner, top)
      ..lineTo(lineRight - _corner, top)
      ..quadraticBezierTo(lineRight, top, lineRight, top + _corner)
      ..lineTo(lineRight, lineRest);
    for (var x = lineRight; x >= lineLeft; x -= 4) {
      body.lineTo(x, line.yAt(x));
    }

    final open = (middle - lineLeft - _corner) * gap;
    final border = Path()
      ..moveTo(lineLeft, lineRest)
      ..lineTo(lineLeft, top + _corner)
      ..quadraticBezierTo(lineLeft, top, lineLeft + _corner, top)
      ..lineTo(middle - open, top)
      ..moveTo(middle + open, top)
      ..lineTo(lineRight - _corner, top)
      ..quadraticBezierTo(lineRight, top, lineRight, top + _corner)
      ..lineTo(lineRight, lineRest);

    Paint stroke(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;

    if (focus > 0) canvas.drawPath(border, stroke(const Color(0xFF2E86DE).withValues(alpha: 0.6 * focus), 5));
    canvas
      ..drawPath(
        body,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0C2850), Color(0xFF071A38)],
          ).createShader(const Rect.fromLTRB(lineLeft, top, lineRight, lineRest + 10)),
      )
      ..drawPath(
        border,
        stroke(Color.lerp(Colors.white.withValues(alpha: 0.18), const Color(0xFF78BBF5), focus)!, 1),
      );
  }

  @override
  bool shouldRepaint(FieldPainter old) => old.line != line || old.focus != focus || old.gap != gap;
}

/// The line itself with the characters standing above it.
class LinePainter extends CustomPainter {
  const LinePainter({required this.line, required this.tone, required this.chars, required this.style});

  final SlingLine line;
  final Color tone;
  final List<SlingChar> chars;
  final TextStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..moveTo(lineLeft, line.yAt(lineLeft));
    for (var x = lineLeft + 2; x <= lineRight; x += 2) {
      path.lineTo(x, line.yAt(x));
    }
    canvas.drawPath(path, _line(tone));
    _paintChars(canvas, chars, style: style);
  }

  @override
  bool shouldRepaint(LinePainter old) => true;
}

Paint _line(Color color, [double width = 1.6]) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

/// The strong line on its way from the field to the ring with the tick.
class CurlPainter extends CustomPainter {
  const CurlPainter({required this.t, required this.tone, required this.chars});

  final double t;
  final Color tone;
  final List<SlingChar> chars;

  @override
  void paint(Canvas canvas, Size size) {
    if (t < Curl.closed) {
      final path = Path()..moveTo(Curl.point(t, 0).dx, Curl.point(t, 0).dy);
      for (var i = 1; i <= 72; i++) {
        final p = Curl.point(t, i / 72);
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(path, _line(tone));
    } else {
      _ring(canvas);
    }
    final settled = span(t, 1.04, 1.12);
    if (settled < 1) _paintChars(canvas, chars);
    final leaving = 1 - span(t, 1.5, 1.66);
    if (settled > 0 && leaving > 0) {
      final pulse = math.sin(math.pi * span(t, 1.16, 1.42));
      canvas.drawPath(Curl.tick, _line(_ink.withValues(alpha: settled * leaving), 5 + 2.2 * pulse));
    }
  }

  void _ring(Canvas canvas) {
    final radius = Curl.radius(t);
    final fill = span(t, Curl.closed - 0.02, Curl.closed + 0.1) * (1 - span(t, 1.62, Curl.opens));
    final sweep = span(t, Curl.closed - 0.02, Curl.closed + 0.36);
    canvas
      ..drawCircle(Curl.centre, radius, Paint()..color = const Color(0xFF7FD0B0).withValues(alpha: 0.24 * fill))
      ..drawCircle(Curl.centre, radius, _line(tone, 2));
    if (sweep <= 0 || sweep >= 1) return;
    final head = math.pi * sweep;
    final tail = math.max(0.0, head - 0.75);
    final light = _line(Colors.white.withValues(alpha: 1 - span(sweep, 0.8, 1)), 2);
    final box = Rect.fromCircle(center: Curl.centre, radius: radius);
    canvas
      ..drawArc(box, -math.pi / 2 + tail, head - tail, false, light)
      ..drawArc(box, -math.pi / 2 - head, head - tail, false, light);
  }

  @override
  bool shouldRepaint(CurlPainter old) => old.t != t;
}

/// Thrown characters, above everything else on the screen.
class FlightPainter extends CustomPainter {
  const FlightPainter(this.chars);

  final List<SlingChar> chars;

  @override
  void paint(Canvas canvas, Size size) => _paintChars(canvas, chars, shadow: true);

  @override
  bool shouldRepaint(FlightPainter old) => true;
}
