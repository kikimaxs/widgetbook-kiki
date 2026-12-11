import 'package:flutter/material.dart';

const codeLength = 6;
const codeBoxWidth = 36.0;
const codeBoxGap = 7.0;
const codeFieldSize = Size(251, 43);

double _span(double t, double from, double to) => ((t - from) / (to - from)).clamp(0.0, 1.0);

double splitCut(int index, double t) => _span(t, index * 0.15, index * 0.15 + 0.4);

double mergeCut(int index, double t) {
  final order = index < codeLength - 2 - index ? index : codeLength - 2 - index;
  return 1 - _span(t, order * 0.2, order * 0.2 + 0.6);
}

double codeBoxCenter(int index) => index * (codeBoxWidth + codeBoxGap) + codeBoxWidth / 2;

class CodeFieldPainter extends CustomPainter {
  const CodeFieldPainter({required this.cuts, required this.border, required this.fill, this.sweep});

  final List<double> cuts;
  final Color border;
  final Color fill;
  final double? sweep;

  @override
  void paint(Canvas canvas, Size size) {
    final inside = Paint()..color = fill;
    final line = Paint()
      ..color = border
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    var first = 0;
    for (var last = 0; last < codeLength; last++) {
      if (last < codeLength - 1 && cuts[last] < 1) continue;
      final shape = _shape(first, last, size.height);
      canvas
        ..drawPath(shape, inside)
        ..drawPath(shape, line);
      first = last + 1;
    }

    final x = sweep;
    if (x != null) {
      final glow = Paint()
        ..color = const Color(0xFF8CC8FF)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
      canvas
        ..drawRect(Rect.fromLTWH(x - 2.5, 0, 5, size.height), glow)
        ..drawRect(Rect.fromLTWH(x - 0.75, 0, 1.5, size.height), Paint()..color = const Color(0xFFCDE7FF));
    }
  }

  Path _shape(int first, int last, double height) {
    const radius = Radius.circular(10);
    final left = codeBoxCenter(first) - codeBoxWidth / 2;
    final right = codeBoxCenter(last) + codeBoxWidth / 2;
    var shape = Path()..addRRect(RRect.fromLTRBR(left, 0, right, height, radius));
    for (var i = first; i < last; i++) {
      if (cuts[i] == 0) continue;
      final x = codeBoxCenter(i) + (codeBoxWidth + codeBoxGap) / 2;
      const half = codeBoxGap / 2 + 7;
      final depth = cuts[i] * height / 2;
      final notches = Path();
      for (final (edge, inward) in [(0.0, depth), (height, -depth)]) {
        final outside = edge - inward.sign * 2;
        notches
          ..moveTo(x - half, outside)
          ..lineTo(x - half, edge)
          ..cubicTo(x - half * 0.3, edge, x - half * 0.3, edge + inward, x, edge + inward)
          ..cubicTo(x + half * 0.3, edge + inward, x + half * 0.3, edge, x + half, edge)
          ..lineTo(x + half, outside)
          ..close();
      }
      shape = Path.combine(PathOperation.difference, shape, notches);
    }
    return shape;
  }

  @override
  bool shouldRepaint(CodeFieldPainter old) => true;
}
