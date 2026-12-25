import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'login_parts.dart';
import 'topspin_app.dart' show topspinStyle;

const driftwayStyle = topspinStyle;
const _muted = Color(0xFF85868C);

class DriftwayMark extends StatelessWidget {
  const DriftwayMark({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(dimension: size, child: const CustomPaint(painter: _MarkPainter()));
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter();

  @override
  void paint(Canvas canvas, Size size) => canvas
    ..scale(size.width / 18)
    ..drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(0, 0, 18, 18), const Radius.circular(5)),
      fill(0xFFC4702F),
    )
    ..drawCircle(const Offset(9, 6), 1.7, fill(0xFFFDF6EF))
    ..drawPath(
      Path()
        ..moveTo(3.9, 11.8)
        ..cubicTo(6, 9.3, 7.4, 9.9, 9, 11.4)
        ..cubicTo(10.6, 12.9, 12, 13.4, 14.1, 11),
      stroke(0xFFFDF6EF, 1.7)..strokeCap = StrokeCap.round,
    );

  @override
  bool shouldRepaint(_MarkPainter old) => false;
}

/// The app behind the login card. The travel pictures are painted, not photos.
class DriftwayApp extends StatelessWidget {
  const DriftwayApp({super.key, required this.name, required this.onSignOut, required this.bill});

  final String name;
  final VoidCallback onSignOut;

  /// How far the bill has come up from below the screen, from 0 to 1.
  final double bill;

  static const _stays = [('Casa do Rio', '\$128', '4.9'), ('Cliff House', '\$214', '4.8'), ('Blue Door', '\$186', '4.9')];

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: const Color(0xFF08090B),
        child: Stack(
          children: [
            const Positioned(left: 12.5, top: 15.4, child: DriftwayMark(size: 21.4)),
            _text(42, 25.7, 'Driftway', driftwayStyle(13, Colors.white, FontWeight.w600)),
            Positioned(
              right: 12,
              top: 14.5,
              height: 23,
              child: Pressable(
                key: const ValueKey('sign-out'),
                onTap: onSignOut,
                builder: (lit) => AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 11),
                  decoration: BoxDecoration(
                    color: lit ? const Color(0xFF34363B) : const Color(0xFF1E2024),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text('Sign out', style: driftwayStyle(10, Colors.white, FontWeight.w500)),
                ),
              ),
            ),
            _text(12.5, 63.3, 'Plan trips with friends and book stays in one place.', driftwayStyle(10.8, _muted)),
            _text(12.5, 87.5, 'Your trips, $name', driftwayStyle(21, Colors.white, FontWeight.w600)),
            _picture(const Rect.fromLTRB(12.5, 116, 348, 367), 18, const _RiverTownPainter()),
            _text(28, 306, 'Next trip · in 12 days', driftwayStyle(10, const Color(0xFFC4CBD2))),
            _text(28, 324.5, 'Porto', driftwayStyle(18, Colors.white, FontWeight.w600)),
            _text(28, 344.3, 'Mar 14 – 19 · 4 friends', driftwayStyle(10.8, const Color(0xFFAEB6BE))),
            _text(12.5, 388.4, 'Stays you saved', driftwayStyle(12, Colors.white, FontWeight.w600)),
            for (final (i, (stay, price, stars)) in _stays.indexed) ...[
              _picture(Rect.fromLTWH(12.5 + 115 * i, 406.8, 105.5, 105.5), 9, _StayPainter(i)),
              _text(12.5 + 115 * i, 523.8, stay, driftwayStyle(10.3, Colors.white, FontWeight.w500)),
              Positioned(
                left: 12.5 + 115 * i,
                top: 531,
                child: Row(
                  children: [
                    Text('$price · ', style: driftwayStyle(9.8, _muted)),
                    const Icon(Icons.star_rounded, size: 10, color: _muted),
                    Text(' $stars', style: driftwayStyle(9.8, _muted)),
                  ],
                ),
              ),
              _picture(Rect.fromLTWH(12.5 + 115 * i, 552.5, 105.5, 105.5), 9, _StayPainter(3 + i)),
            ],
            if (bill > 0)
              Positioned(
                left: 12.5,
                right: 12,
                top: 580.5 + 66 * (1 - bill),
                height: 46.5,
                child: _bill(),
              ),
          ],
        ),
      );

  static Widget _text(double left, double middle, String text, TextStyle style) => Positioned(
        left: left,
        right: 0,
        top: middle - 15,
        height: 30,
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: style),
        ),
      );

  static Widget _picture(Rect rect, double radius, CustomPainter painter) => Positioned.fromRect(
        rect: rect,
        child: RepaintBoundary(
          child: ClipRRect(borderRadius: BorderRadius.circular(radius), child: CustomPaint(painter: painter)),
        ),
      );

  static Widget _bill() => DecoratedBox(
        decoration: BoxDecoration(color: const Color(0xEB1D2322), borderRadius: BorderRadius.circular(11)),
        child: Stack(
          children: [
            _picture(const Rect.fromLTWH(6.5, 6.2, 34, 34), 7, const _StayPainter(0)),
            _text(49.3, 17.5, 'Casa do Rio · 5 nights', driftwayStyle(10.8, Colors.white, FontWeight.w600)),
            _text(49.3, 31.8, 'Split 4 ways · \$160 each', driftwayStyle(9.8, const Color(0xFF9BA3A2))),
            Positioned(
              right: 9.6,
              top: 11,
              child: Container(
                height: 25,
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 10.5),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(13)),
                child: Text('Pay my share', style: driftwayStyle(9.8, const Color(0xFF111214), FontWeight.w600)),
              ),
            ),
          ],
        ),
      );
}

/// A repeatable pick from 0 to 1, so the houses stand the same way every time.
double _pick(int seed) => (math.sin(seed * 12.9898) * 43758.5453) % 1;

/// Rows of narrow houses, each row standing in front of the one before.
void _houses(Canvas canvas, Rect area, {required int rows, required double unit, required List<int> walls, int? roof}) {
  for (var row = 0; row < rows; row++) {
    final ground = area.top + (area.height) * (row + 1) / rows;
    var x = area.left - unit * _pick(row);
    for (var i = 0; x < area.right; i++) {
      final seed = row * 97 + i * 7 + 3;
      final width = unit * (0.75 + 0.5 * _pick(seed));
      final height = area.height / rows * (1.35 + 0.65 * _pick(seed + 1));
      final top = ground - height;
      canvas.drawRect(Rect.fromLTRB(x, top, x + width, ground), fill(walls[(_pick(seed + 2) * walls.length).floor()]));
      if (roof != null) {
        canvas.drawPath(
          Path()
            ..moveTo(x - 1, top)
            ..lineTo(x + width * 0.2, top - unit * 0.22)
            ..lineTo(x + width * 0.8, top - unit * 0.22)
            ..lineTo(x + width + 1, top)
            ..close(),
          fill(roof),
        );
      }
      final window = unit * 0.13;
      for (var wy = top + unit * 0.25; wy < ground - unit * 0.3; wy += unit * 0.42) {
        for (var wx = x + unit * 0.16; wx < x + width - window * 1.4; wx += unit * 0.3) {
          canvas.drawRect(Rect.fromLTWH(wx, wy, window, window * 1.6), fill(0x99303A48));
        }
      }
      canvas.drawRect(Rect.fromLTRB(x + width - unit * 0.07, top, x + width, ground), fill(0x33101820));
      x += width;
    }
  }
}

/// A hillside of coloured houses above a quay, with two boats on the river.
class _RiverTownPainter extends CustomPainter {
  const _RiverTownPainter();

  @override
  void paint(Canvas canvas, Size size) {
    shade(canvas, size, const [Color(0xFF2E7FD2), Color(0xFF7DB8E8), Color(0xFF7DB8E8)], const [0, 0.35, 1]);
    canvas
      ..drawPath(
        Path()
          ..moveTo(0, 78)
          ..quadraticBezierTo(120, 74, 200, 52)
          ..quadraticBezierTo(270, 28, 336, 10)
          ..lineTo(336, 140)
          ..lineTo(0, 140)
          ..close(),
        fill(0xFF55703F),
      )
      ..drawRect(const Rect.fromLTRB(294, 0, 331, 78), fill(0xFF9C9A94))
      ..drawRect(const Rect.fromLTRB(320, 0, 331, 78), fill(0xFF7F7D78));
    const walls = [0xFFDFA33C, 0xFFA8443A, 0xFFEBDDC4, 0xFFF1ECE2, 0xFFD79B84, 0xFFE7C766, 0xFF9DB2C4, 0xFFC96F3F];
    canvas
      ..save()
      ..translate(0, 0)
      ..skew(0, -0.09);
    _houses(canvas, const Rect.fromLTRB(150, 62, 336, 118), rows: 2, unit: 17, walls: walls, roof: 0xFFB4532F);
    canvas.restore();
    _houses(canvas, const Rect.fromLTRB(0, 66, 336, 132), rows: 2, unit: 21, walls: walls, roof: 0xFFB9582F);
    canvas.drawRect(const Rect.fromLTRB(0, 130, 336, 168), fill(0xFFBBA98A));
    for (var x = 6.0; x < 336; x += 17) {
      canvas
        ..drawRRect(
          RRect.fromRectAndCorners(
            Rect.fromLTWH(x, 136, 10, 14),
            topLeft: const Radius.circular(5),
            topRight: const Radius.circular(5),
          ),
          fill(0xFF5A4B3C),
        )
        ..drawPath(
          Path()
            ..moveTo(x - 4, 150)
            ..lineTo(x + 4, 145.5)
            ..lineTo(x + 12, 150)
            ..close(),
          fill(x % 3 < 1.5 ? 0xFFF4EFE6 : 0xFFC9583C),
        );
    }
    canvas
      ..drawRect(const Rect.fromLTRB(0, 156, 336, 172), fill(0xFF8F7F68))
      ..drawRect(const Rect.fromLTRB(0, 172, 336, 251), fill(0xFF3B5A72));
    for (var i = 0; i < 70; i++) {
      final y = 174 + 76 * _pick(i);
      final x = 336 * _pick(i + 200);
      canvas.drawLine(
        Offset(x, y),
        Offset(x + 10 + 26 * _pick(i + 400), y),
        stroke(const [0x4DE0A85A, 0x40F0E6D6, 0x4D16283A, 0x40B7563C][i % 4], 1.2),
      );
    }
    _boat(canvas, const Offset(152, 192), 0.72);
    _boat(canvas, const Offset(264, 224), 1.15);
    shade(canvas, size, const [Color(0x00060A10), Color(0x00060A10), Color(0xD9060A10)], const [0, 0.5, 1]);
  }

  static void _boat(Canvas canvas, Offset at, double scale) {
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..scale(scale)
      ..drawLine(const Offset(-4, 4), const Offset(-4, -56), stroke(0xFF2A2119, 1.6))
      ..drawLine(const Offset(-4, -52), const Offset(38, 0), stroke(0x992A2119, 0.7))
      ..drawPath(
        Path()
          ..moveTo(-46, -10)
          ..quadraticBezierTo(-30, 14, 0, 14)
          ..quadraticBezierTo(34, 14, 50, -8)
          ..quadraticBezierTo(20, 5, 0, 4)
          ..quadraticBezierTo(-26, 4, -46, -10)
          ..close(),
        fill(0xFF241C16),
      )
      ..drawPath(
        Path()
          ..moveTo(-46, -10)
          ..quadraticBezierTo(-26, 4, 0, 4)
          ..quadraticBezierTo(20, 5, 50, -8),
        stroke(0xFFD9A836, 1.8),
      );
    for (var i = 0; i < 4; i++) {
      canvas.drawOval(Rect.fromLTWH(-16.0 + i * 9, -4, 8, 8), fill(0xFF7A4B2C));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RiverTownPainter old) => false;
}

/// Six small places to stay, drawn on a 105 x 105 canvas.
class _StayPainter extends CustomPainter {
  const _StayPainter(this.place);

  final int place;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 105);
    const square = Size.square(105);
    switch (place) {
      case 0:
        _poolHouse(canvas, square);
      case 1:
        _seaSteps(canvas, square);
      case 2:
        _whiteVillage(canvas, square);
      case 3:
        _lakeTemple(canvas, square);
      case 4:
        _bay(canvas, square);
      default:
        _cliffTown(canvas, square);
    }
  }

  static Path _shape(List<Offset> points) => Path()..addPolygon(points, true);

  static void _poolHouse(Canvas canvas, Size size) {
    shade(canvas, size, const [Color(0xFF8FA6AE), Color(0xFFD8CDB8)]);
    canvas
      ..drawRect(const Rect.fromLTRB(0, 48, 105, 74), fill(0xFF4A2F1E))
      ..drawPath(_shape(const [Offset(-4, 52), Offset(24, 12), Offset(84, 12), Offset(110, 52)]), fill(0xFF6B4630))
      ..drawPath(_shape(const [Offset(50, 40), Offset(70, 16), Offset(90, 40)]), fill(0xFF8A5C3C))
      ..drawPath(_shape(const [Offset(60, 38), Offset(70, 25), Offset(80, 38)]), fill(0xFF2B1B12));
    for (var x = 4.0; x < 105; x += 13) {
      canvas
        ..drawRect(Rect.fromLTWH(x, 52, 2, 22), fill(0xFF8A5C3C))
        ..drawRect(Rect.fromLTWH(x + 4, 57, 6, 9), fill(0x99F2B45E));
    }
    canvas
      ..drawRect(const Rect.fromLTRB(0, 74, 105, 105), fill(0xFF8C6A4E))
      ..drawPath(_shape(const [Offset(0, 80), Offset(46, 80), Offset(66, 105), Offset(0, 105)]), fill(0xFF6FB6BF))
      ..drawPath(_shape(const [Offset(0, 80), Offset(46, 80), Offset(50, 85), Offset(0, 86)]), fill(0xFFA6D6D8))
      ..drawLine(const Offset(52, 0), const Offset(56, 74), stroke(0xFF3A2A1E, 4));
    for (final x in [64.0, 82.0]) {
      canvas.drawPath(
        _shape([Offset(x, 78), Offset(x + 14, 78), Offset(x + 22, 90), Offset(x + 6, 90)]),
        fill(0xFFEFE8DA),
      );
    }
  }

  static void _seaSteps(Canvas canvas, Size size) {
    shade(canvas, size, const [Color(0xFF5FA3DE), Color(0xFF9CCBEC), Color(0xFF1F5FA8), Color(0xFF1B5596)], const [0, 0.36, 0.37, 1]);
    canvas
      ..drawPath(_shape(const [Offset(40, 39), Offset(62, 34), Offset(84, 39)]), fill(0xFF6E8FB0))
      ..drawPath(_shape(const [Offset(0, 16), Offset(20, 22), Offset(30, 60), Offset(40, 105), Offset(0, 105)]), fill(0xFFF1E4DE))
      ..drawPath(_shape(const [Offset(0, 30), Offset(12, 32), Offset(22, 105), Offset(0, 105)]), fill(0xFFD9C3BE))
      ..drawPath(_shape(const [Offset(105, 38), Offset(84, 46), Offset(70, 72), Offset(62, 105), Offset(105, 105)]), fill(0xFFF7EDE6))
      ..drawPath(_shape(const [Offset(105, 60), Offset(92, 66), Offset(80, 105), Offset(105, 105)]), fill(0xFFE3CFC8));
    for (var i = 0; i < 5; i++) {
      canvas.drawPath(
        _shape([
          Offset(36.0 - i * 2, 78.0 + i * 6),
          Offset(68.0 + i, 78.0 + i * 6),
          Offset(69.0 + i, 83.0 + i * 6),
          Offset(34.0 - i * 2, 83.0 + i * 6),
        ]),
        fill(i.isEven ? 0xFFFBF5F0 : 0xFFE6D8D2),
      );
    }
    for (final at in const [Offset(14, 76), Offset(19, 82), Offset(12, 86)]) {
      canvas.drawCircle(at, 4.5, fill(0xFFB23A4C));
    }
  }

  static void _whiteVillage(Canvas canvas, Size size) {
    shade(canvas, size, const [Color(0xFF1E4C97), Color(0xFF6F93C6), Color(0xFFCFC2CE), Color(0xFF7C93AE)], const [0, 0.28, 0.4, 1]);
    _houses(canvas, const Rect.fromLTRB(0, 40, 105, 105), rows: 4, unit: 15, walls: const [0xFFF2EEF0, 0xFFDDDDE6, 0xFFC9D0DE, 0xFFEBD9CE]);
    for (final (at, radius) in const [(Offset(24, 52), 7.0), (Offset(70, 62), 8.0), (Offset(48, 82), 6.0)]) {
      canvas
        ..drawArc(Rect.fromCircle(center: at, radius: radius), math.pi, math.pi, true, fill(0xFF2F62B0))
        ..drawRect(Rect.fromLTWH(at.dx - radius, at.dy, radius * 2, 9), fill(0xFFF6F3F3));
    }
  }

  static void _lakeTemple(Canvas canvas, Size size) {
    shade(canvas, size, const [Color(0xFFD9DCC9), Color(0xFFB9C2AE), Color(0xFF8C9C92)]);
    canvas.drawPath(
      _shape(const [Offset(0, 44), Offset(34, 30), Offset(64, 40), Offset(105, 26), Offset(105, 62), Offset(0, 62)]),
      fill(0xFF8FA08F),
    );
    for (var i = 0; i < 8; i++) {
      final half = 3.0 + i * 1.6;
      canvas.drawPath(
        _shape([Offset(50 - half, 9.0 + i * 6), Offset(50, 4.0 + i * 6), Offset(50 + half, 9.0 + i * 6)]),
        fill(0xFF2C332C),
      );
    }
    canvas
      ..drawRect(const Rect.fromLTRB(44, 54, 56, 64), fill(0xFF4C4A3C))
      ..drawRect(const Rect.fromLTRB(30, 63, 72, 68), fill(0xFF3C4A35))
      ..drawRect(const Rect.fromLTRB(0, 68, 105, 105), fill(0xFF94A39A));
  }

  static void _bay(Canvas canvas, Size size) {
    shade(canvas, size, const [Color(0xFF9FC3DA), Color(0xFFD9E3E2), Color(0xFF2B9A93), Color(0xFF156F72)], const [0, 0.44, 0.45, 1]);
    canvas
      ..drawPath(_shape(const [Offset(30, 48), Offset(56, 18), Offset(74, 30), Offset(105, 14), Offset(105, 48)]), fill(0xFF7F8FA0))
      ..drawPath(_shape(const [Offset(0, 0), Offset(16, 6), Offset(30, 34), Offset(40, 56), Offset(0, 74)]), fill(0xFF6F6A3E))
      ..drawPath(_shape(const [Offset(105, 40), Offset(82, 52), Offset(92, 62), Offset(105, 64)]), fill(0xFF55663F))
      ..drawPath(_shape(const [Offset(24, 74), Offset(48, 74), Offset(44, 79), Offset(28, 79)]), fill(0xFFC98A3A));
  }

  static void _cliffTown(Canvas canvas, Size size) {
    shade(canvas, size, const [Color(0xFF8FB6D4), Color(0xFFBCD2DE), Color(0xFF24506E)], const [0, 0.5, 1]);
    canvas.drawPath(
      _shape(const [Offset(0, 40), Offset(20, 24), Offset(80, 14), Offset(105, 24), Offset(105, 92), Offset(16, 98), Offset(0, 84)]),
      fill(0xFF5D4A3C),
    );
    _houses(
      canvas,
      const Rect.fromLTRB(10, 14, 100, 62),
      rows: 3,
      unit: 12,
      walls: const [0xFFD9663F, 0xFFE8B15A, 0xFFE9D3B4, 0xFFC94F3F, 0xFFE39A7A],
      roof: 0xFF9A4A30,
    );
  }

  @override
  bool shouldRepaint(_StayPainter old) => old.place != place;
}
