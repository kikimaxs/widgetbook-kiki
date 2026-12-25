import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../login/login_parts.dart' show fill, shade, stroke;

/// The posts on the cards. Every picture is painted in a box of [pictureSize].
enum Post {
  lake('Dawn on the lake', 'Arun Pillai', '2.4k', _paintLake),
  ribbons('Loose ribbons', 'Kenta Mori', '5.1k', _paintRibbons),
  reader('Evening pages', 'Orla Quinn', '3.8k', _paintReader),
  villa('Soft corners', 'Ama Boateng', '1.9k', _paintVilla),
  mug('Speckled cup', 'Rafi Noor', '980', _paintMug);

  const Post(this.title, this.author, this.likes, this.paint);

  final String title;
  final String author;
  final String likes;
  final void Function(Canvas canvas, Size size) paint;
}

const pictureSize = Size(194, 133);

class PostPainter extends CustomPainter {
  const PostPainter(this.post);

  final Post post;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(size.width / pictureSize.width, size.height / pictureSize.height);
    post.paint(canvas, pictureSize);
    canvas.restore();
  }

  @override
  bool shouldRepaint(PostPainter old) => old.post != post;
}

Paint _soft(int color, double blur) => fill(color)..maskFilter = MaskFilter.blur(BlurStyle.normal, blur);

Paint _across(Rect rect, List<int> colors, [Alignment from = Alignment.topCenter, Alignment to = Alignment.bottomCenter]) =>
    Paint()..shader = LinearGradient(begin: from, end: to, colors: [for (final c in colors) Color(c)]).createShader(rect);

Paint _round(Offset centre, double radius, List<int> colors, [List<double>? stops]) =>
    Paint()..shader = ui.Gradient.radial(centre, radius, [for (final c in colors) Color(c)], stops ?? [0, 1]);

/// A closed shape through the given corners, with soft bends.
Path _blob(List<Offset> points) {
  final path = Path();
  for (var i = 0; i < points.length; i++) {
    final a = points[i];
    final b = points[(i + 1) % points.length];
    final middle = (a + b) / 2;
    if (i == 0) path.moveTo(middle.dx, middle.dy);
    final c = points[(i + 2) % points.length];
    final next = (b + c) / 2;
    path.quadraticBezierTo(b.dx, b.dy, next.dx, next.dy);
  }
  return path..close();
}

Path _polygon(List<Offset> points) => Path()..addPolygon(points, true);

void _paintLake(Canvas canvas, Size size) {
  shade(
    canvas,
    size,
    const [Color(0xFFE8A469), Color(0xFFF6D3A6), Color(0xFFE9D9CF), Color(0xFFB9BEC9)],
    const [0, 0.22, 0.42, 1],
  );
  canvas
    ..drawCircle(const Offset(38, 26), 44, _soft(0x99FFE2A8, 16))
    ..drawCircle(const Offset(38, 28), 6, _soft(0xFFFFFBEA, 2.5))
    // Far and near mountains.
    ..drawPath(
      _polygon(const [
        Offset(60, 66), Offset(84, 40), Offset(97, 33), Offset(108, 40), Offset(121, 24), Offset(134, 34), Offset(146, 28),
        Offset(163, 42), Offset(194, 33), Offset(194, 72), Offset(60, 72), //
      ]),
      _across(const Rect.fromLTWH(60, 24, 134, 46), const [0xFF8A94AC, 0xFFC4C2CC]),
    )
    ..drawPath(
      _polygon(const [
        Offset(0, 24), Offset(18, 30), Offset(42, 42), Offset(70, 50), Offset(100, 56), Offset(140, 62), Offset(194, 52),
        Offset(194, 74), Offset(0, 74), //
      ]),
      _across(const Rect.fromLTWH(0, 24, 194, 50), const [0xFF4F5058, 0xFF8B8A92]),
    )
    ..drawRect(const Rect.fromLTWH(0, 62, 194, 16), _soft(0x88F3E4DA, 5));
  // Water with the glow of the sun in it.
  const water = Rect.fromLTWH(0, 72, 194, 61);
  canvas
    ..drawRect(water, _across(water, const [0xFFC9BFC0, 0xFF9A98A4, 0xFF5D606E]))
    ..drawRect(const Rect.fromLTWH(26, 74, 26, 59), _soft(0xAAF5C187, 9))
    ..drawOval(const Rect.fromLTWH(33, 104, 14, 22), _soft(0xDDFFE3AE, 4));
  for (var i = 0; i < 9; i++) {
    final y = 80.0 + i * 5.6;
    canvas.drawLine(Offset(60 + (i * 37) % 60, y), Offset(110 + (i * 53) % 80, y), stroke(0x40FFFFFF, 0.7));
  }
  // The shore and its trees, mirrored in the water.
  final shore = _blob(const [
    Offset(-10, 60), Offset(24, 64), Offset(56, 68), Offset(86, 72), Offset(98, 77), Offset(70, 82), Offset(40, 90),
    Offset(16, 100), Offset(-10, 108), //
  ]);
  canvas
    ..drawPath(shore.shift(const Offset(0, 9)), _soft(0x99292A30, 4))
    ..drawPath(shore, fill(0xFF23241F));
  for (final (x, foot, tall) in [
    (6.0, 70.0, 46.0),
    (20.0, 72.0, 33.0),
    (55.0, 72.0, 30.0),
    (84.0, 75.0, 36.0),
    (74.0, 75.0, 22.0),
    (97.0, 77.0, 16.0),
  ]) {
    _pine(canvas, Offset(x, foot), tall, 0xFF1D211D);
    canvas
      ..save()
      ..translate(0, foot * 2 + 7)
      ..scale(1, -1);
    _pine(canvas, Offset(x, foot), tall * 0.8, 0x4D22252C);
    canvas.restore();
  }
}

void _pine(Canvas canvas, Offset foot, double tall, int color) {
  final path = Path()..moveTo(foot.dx, foot.dy - tall);
  const tiers = 6;
  for (final side in [1, -1]) {
    for (var i = 1; i <= tiers; i++) {
      final k = side == 1 ? i : tiers + 1 - i;
      final y = foot.dy - tall + tall * k / tiers;
      final half = tall * 0.2 * k / tiers + 0.6;
      if (side == 1) {
        path
          ..lineTo(foot.dx + half, y)
          ..lineTo(foot.dx + half * 0.45, y - 0.6);
      } else {
        path
          ..lineTo(foot.dx - half * 0.45, y - 0.6)
          ..lineTo(foot.dx - half, y);
      }
    }
  }
  canvas.drawPath(path..close(), fill(color));
}

void _paintRibbons(Canvas canvas, Size size) {
  shade(canvas, size, const [Color(0xFFE6E8EE), Color(0xFFDADDE6)]);
  void ribbon(List<Offset> top, List<Offset> bottom, List<int> colors, {double lines = 7}) {
    Path edge(List<Offset> p) => Path()
      ..moveTo(p[0].dx, p[0].dy)
      ..cubicTo(p[1].dx, p[1].dy, p[2].dx, p[2].dy, p[3].dx, p[3].dy)
      ..cubicTo(2 * p[3].dx - p[2].dx, 2 * p[3].dy - p[2].dy, p[4].dx, p[4].dy, p[5].dx, p[5].dy);
    final band = edge(top)
      ..lineTo(bottom[5].dx, bottom[5].dy)
      ..cubicTo(
        bottom[4].dx,
        bottom[4].dy,
        2 * bottom[3].dx - bottom[2].dx,
        2 * bottom[3].dy - bottom[2].dy,
        bottom[3].dx,
        bottom[3].dy,
      )
      ..cubicTo(bottom[2].dx, bottom[2].dy, bottom[1].dx, bottom[1].dy, bottom[0].dx, bottom[0].dy)
      ..close();
    canvas
      ..drawPath(band.shift(const Offset(2, 6)), _soft(0x33404A78, 5))
      ..drawPath(band, _across(band.getBounds(), colors, Alignment.centerLeft, Alignment.centerRight));
    for (var i = 0; i <= lines; i++) {
      final k = i / lines;
      final line = edge([for (var j = 0; j < 6; j++) Offset.lerp(top[j], bottom[j], k)!]);
      final rim = i == 0 || i == lines;
      canvas.drawPath(line, stroke(rim ? 0xB3FFFFFF : (i.isEven ? 0x40FFFFFF : 0x2E2A2F7A), rim ? 1.1 : 1.6));
    }
  }

  ribbon(
    const [Offset(118, -8), Offset(112, 26), Offset(98, 40), Offset(104, 62), Offset(150, 96), Offset(204, 92)],
    const [Offset(152, -8), Offset(146, 30), Offset(134, 44), Offset(132, 62), Offset(160, 74), Offset(204, 66)],
    const [0xE68FC6E8, 0xE65F9FD8, 0xE6A9D4EE],
  );
  ribbon(
    const [Offset(-8, 30), Offset(30, 60), Offset(44, 96), Offset(78, 88), Offset(150, 24), Offset(204, 30)],
    const [Offset(-8, 62), Offset(26, 86), Offset(50, 124), Offset(88, 112), Offset(160, 60), Offset(204, 62)],
    const [0xF2E9705F, 0xF28E63C4, 0xF25C58B8, 0xF29A7FD6],
  );
  ribbon(
    const [Offset(10, -8), Offset(16, 34), Offset(52, 48), Offset(76, 40), Offset(134, 74), Offset(150, 142)],
    const [Offset(34, -8), Offset(38, 14), Offset(60, 26), Offset(86, 22), Offset(160, 60), Offset(186, 142)],
    const [0xF2F08C74, 0xF2EE6A5C, 0xF2F4A48F, 0xF2E45F63],
  );
  ribbon(
    const [Offset(-8, 78), Offset(26, 72), Offset(40, 50), Offset(66, 52), Offset(82, 76), Offset(110, 80)],
    const [Offset(-8, 104), Offset(30, 98), Offset(48, 78), Offset(66, 76), Offset(84, 92), Offset(112, 94)],
    const [0xE67FB8E2, 0xE66C62C8, 0xE6B487DA],
    lines: 5,
  );
}

void _paintReader(Canvas canvas, Size size) {
  shade(canvas, size, const [Color(0xFFF08A4B), Color(0xFFF6AE72), Color(0xFFFBD9A6)], const [0, 0.45, 0.8]);
  final cloud = fill(0x66FFE3C2);
  canvas
    ..drawRRect(RRect.fromLTRBR(96, 14, 176, 21, const Radius.circular(4)), fill(0x40FFD9AE))
    ..drawRRect(RRect.fromLTRBR(128, 30, 204, 38, const Radius.circular(4)), cloud)
    ..drawRRect(RRect.fromLTRBR(78, 46, 124, 52, const Radius.circular(3)), cloud)
    ..drawCircle(const Offset(133, 82), 30, _soft(0x80FFF1CC, 9))
    ..drawCircle(const Offset(133, 82), 21, fill(0xFFFFF3D3))
    // Hills, field and river.
    ..drawPath(
      _blob(const [
        Offset(60, 92),
        Offset(100, 78),
        Offset(140, 88),
        Offset(180, 72),
        Offset(214, 80),
        Offset(214, 110),
        Offset(60, 110),
      ]),
      fill(0xFF6F9C97),
    )
    ..drawPath(
      _blob(const [Offset(70, 100), Offset(120, 92), Offset(170, 96), Offset(214, 88), Offset(214, 140), Offset(70, 140)]),
      fill(0xFFE98B4C),
    )
    ..drawPath(
      _blob(const [Offset(80, 112), Offset(140, 104), Offset(214, 108), Offset(214, 122), Offset(150, 116), Offset(80, 122)]),
      fill(0xFFF9C68A),
    )
    ..drawPath(
      _blob(const [
        Offset(-10, 112),
        Offset(50, 104),
        Offset(100, 112),
        Offset(150, 124),
        Offset(210, 130),
        Offset(210, 150),
        Offset(-10, 150),
      ]),
      fill(0xFF1F5560),
    )
    ..drawPath(
      _blob(const [Offset(-10, 122), Offset(40, 118), Offset(90, 124), Offset(140, 136), Offset(140, 150), Offset(-10, 150)]),
      fill(0xFF173F4A),
    );
  // The tree.
  canvas
    ..drawPath(
      Path()
        ..moveTo(4, 118)
        ..cubicTo(18, 92, 14, 58, 8, 20)
        ..lineTo(26, 20)
        ..cubicTo(28, 40, 32, 46, 52, 30)
        ..lineTo(56, 35)
        ..cubicTo(40, 50, 32, 58, 34, 76)
        ..cubicTo(35, 94, 40, 106, 52, 116)
        ..close(),
      fill(0xFF17333D),
    )
    ..drawPath(
      _blob(const [
        Offset(-20, -20),
        Offset(60, -24),
        Offset(104, -10),
        Offset(100, 10),
        Offset(78, 16),
        Offset(66, 32),
        Offset(44, 26),
        Offset(30, 38),
        Offset(12, 30),
        Offset(-2, 50),
        Offset(-20, 40),
      ]),
      fill(0xFF2C6E70),
    )
    ..drawPath(
      _blob(const [
        Offset(-20, -20),
        Offset(50, -26),
        Offset(84, -12),
        Offset(66, 8),
        Offset(44, 10),
        Offset(26, 22),
        Offset(8, 14),
        Offset(-14, 28),
      ]),
      fill(0xFF3C8783),
    );
  // Someone reading against the trunk.
  canvas
    ..drawPath(
      Path()
        ..moveTo(40, 112)
        ..cubicTo(38, 92, 40, 80, 50, 76)
        ..cubicTo(60, 76, 64, 86, 63, 104)
        ..lineTo(62, 114)
        ..close(),
      fill(0xFFC8452F),
    )
    ..drawPath(
      Path()
        ..moveTo(42, 116)
        ..lineTo(60, 104)
        ..lineTo(76, 92)
        ..lineTo(82, 95)
        ..lineTo(92, 114)
        ..lineTo(100, 116)
        ..lineTo(99, 119)
        ..lineTo(86, 118)
        ..lineTo(77, 104)
        ..lineTo(64, 118)
        ..close(),
      fill(0xFF1B3B46),
    )
    ..drawPath(
      _polygon(const [Offset(52, 84), Offset(66, 94), Offset(74, 88), Offset(75, 91), Offset(66, 99), Offset(50, 92)]),
      fill(0xFFDA5A3C),
    )
    ..drawPath(
      _polygon(const [Offset(66, 80), Offset(74, 86), Offset(83, 76), Offset(80, 74), Offset(74, 81), Offset(68, 77)]),
      fill(0xFFFFF4DE),
    )
    ..drawRect(const Rect.fromLTWH(50, 70, 5, 8), fill(0xFFC98058))
    ..drawOval(const Rect.fromLTWH(48.5, 60, 10.5, 13), fill(0xFFDB9468))
    ..drawPath(
      _blob(const [Offset(46, 58), Offset(56, 56), Offset(61, 62), Offset(54, 64), Offset(51, 72), Offset(45, 68)]),
      fill(0xFF22201F),
    )
    ..drawCircle(const Offset(47, 58), 3.4, fill(0xFF22201F));
}

void _paintVilla(Canvas canvas, Size size) {
  shade(canvas, size, const [Color(0xFF5F9CC4), Color(0xFF93BEDA)]);
  const wall = 0xFFE9AEB4, light = 0xFFF6C9CC, dark = 0xFFBF7F8C, deep = 0xFF7D5566;
  canvas
    // The block on the left, with its windows.
    ..drawPath(
      _polygon(const [Offset(8, 66), Offset(84, 30), Offset(84, 133), Offset(0, 133), Offset(0, 78)]),
      _across(const Rect.fromLTWH(0, 30, 84, 103), const [light, wall]),
    )
    ..drawPath(_polygon(const [Offset(8, 66), Offset(84, 30), Offset(84, 35), Offset(8, 71)]), fill(0xFFFBDDDD));
  for (final (x, y) in [(24.0, 72.0), (52.0, 60.0), (24.0, 104.0), (52.0, 97.0)]) {
    canvas
      ..drawPath(_polygon([Offset(x, y), Offset(x + 17, y - 7), Offset(x + 17, y + 11), Offset(x, y + 16)]), fill(deep))
      ..drawPath(
        _polygon([Offset(x + 2, y + 1.5), Offset(x + 8, y - 1), Offset(x + 8, y + 12), Offset(x + 2, y + 13.6)]),
        fill(0xFFB7CEDC),
      );
  }
  // The round tower with three balconies.
  const tower = Rect.fromLTWH(80, 18, 92, 118);
  canvas
    ..drawRRect(
      RRect.fromRectAndCorners(tower, topLeft: const Radius.circular(30), topRight: const Radius.circular(40)),
      _across(tower, const [wall, light, dark], Alignment.centerLeft, Alignment.centerRight),
    )
    ..drawPath(
      Path()
        ..moveTo(80, 44)
        ..quadraticBezierTo(84, 16, 120, 14)
        ..quadraticBezierTo(166, 14, 173, 44)
        ..quadraticBezierTo(126, 60, 80, 44)
        ..close(),
      _across(const Rect.fromLTWH(80, 14, 92, 42), const [0xFFFAD6D6, wall]),
    );
  for (final y in [62.0, 96.0, 130.0]) {
    final gap = Path()
      ..moveTo(82, y - 12)
      ..quadraticBezierTo(126, y + 3, 171, y - 12)
      ..lineTo(171, y + 2)
      ..quadraticBezierTo(126, y + 16, 82, y + 2)
      ..close();
    final rail = Path()
      ..moveTo(72, y - 1)
      ..quadraticBezierTo(124, y + 17, 176, y - 1)
      ..lineTo(176, y + 15)
      ..quadraticBezierTo(124, y + 36, 72, y + 15)
      ..quadraticBezierTo(69, y + 7, 72, y - 1)
      ..close();
    canvas
      ..drawPath(gap, _across(gap.getBounds(), const [deep, 0xFFA76E7E], Alignment.centerLeft, Alignment.centerRight))
      ..drawPath(rail.shift(const Offset(0, 4)), _soft(0x66814E5E, 3))
      ..drawPath(
        rail,
        _across(rail.getBounds(), const [0xFFF4C3C7, 0xFFFBDADA, 0xFFDA9AA4], Alignment.centerLeft, Alignment.centerRight),
      );
  }
  canvas.drawPath(_polygon(const [Offset(172, 60), Offset(194, 66), Offset(194, 133), Offset(172, 133)]), fill(0xFFD79AA4));
}

void _paintMug(Canvas canvas, Size size) {
  shade(canvas, size, const [Color(0xFF8D9481), Color(0xFF9EA491), Color(0xFFB3B6A6)], const [0, 0.55, 1]);
  canvas
    ..drawOval(const Rect.fromLTWH(44, 104, 122, 16), _soft(0x66343A2C, 6))
    ..drawPath(
      Path()
        ..moveTo(130, 48)
        ..cubicTo(172, 32, 172, 92, 124, 92),
      stroke(0xFFD9CEBB, 9)..strokeCap = StrokeCap.round,
    )
    ..drawPath(
      Path()
        ..moveTo(130, 47)
        ..cubicTo(168, 34, 168, 88, 126, 90),
      stroke(0x80FFFFFF, 2),
    );
  final body = Path()
    ..moveTo(54, 40)
    ..cubicTo(54, 76, 58, 100, 74, 110)
    ..quadraticBezierTo(96, 116, 118, 110)
    ..cubicTo(134, 100, 138, 76, 138, 40)
    ..close();
  const bounds = Rect.fromLTWH(54, 38, 84, 76);
  canvas
    ..save()
    ..clipPath(body)
    ..drawRect(
      bounds,
      _across(bounds, const [0xFFB9AC97, 0xFFF1E9DA, 0xFFE3D8C5, 0xFFA59883], Alignment.centerLeft, Alignment.centerRight),
    )
    ..drawRect(
      const Rect.fromLTWH(50, 90, 92, 30),
      _across(bounds, const [0xFF8F6A52, 0xFFC79B7C, 0xFF8A6650], Alignment.centerLeft, Alignment.centerRight),
    );
  final random = math.Random(4);
  for (var i = 0; i < 46; i++) {
    canvas.drawCircle(
      Offset(56 + random.nextDouble() * 80, 48 + random.nextDouble() * 42),
      0.4 + random.nextDouble() * 0.7,
      fill(0x99594A3A),
    );
  }
  canvas
    ..restore()
    ..drawOval(const Rect.fromLTWH(54, 29, 84, 22), fill(0xFFEDE4D4))
    ..drawOval(const Rect.fromLTWH(58, 31.5, 76, 17), fill(0xFF8D7A66))
    ..drawOval(const Rect.fromLTWH(60, 35, 72, 13.5), _round(const Offset(92, 40), 40, const [0xFF6B4028, 0xFF3A2116]))
    // A crumpled napkin.
    ..drawPath(
      _polygon(const [
        Offset(16, 100),
        Offset(26, 92),
        Offset(36, 97),
        Offset(48, 94),
        Offset(58, 104),
        Offset(50, 113),
        Offset(30, 114),
        Offset(18, 110),
      ]),
      fill(0xFFF3F1EC),
    )
    ..drawPath(_polygon(const [Offset(26, 92), Offset(36, 97), Offset(30, 114), Offset(18, 110)]), fill(0xFFDEDBD3))
    ..drawPath(_polygon(const [Offset(48, 94), Offset(58, 104), Offset(44, 106)]), fill(0xFFE4E1DA));
}

/// The sample photo: a portrait of someone with long wavy hair, painted in a box of 473.3 by 266.2.
class PortraitPainter extends CustomPainter {
  const PortraitPainter();

  static const box = Size(473.3, 266.2);

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(size.width / box.width, size.height / box.height);
    paintPortrait(canvas);
    canvas.restore();
  }

  @override
  bool shouldRepaint(PortraitPainter old) => false;
}

/// The wall behind the portrait. It goes on past the edges of the photo.
Paint portraitWall(Rect photo) =>
    _across(photo, const [0xFFEFC08A, 0xFFDFA76E, 0xFFC98F5A], Alignment.topLeft, Alignment.bottomRight);

void paintPortrait(Canvas canvas) {
  final box = Offset.zero & PortraitPainter.box;
  canvas
    ..drawRect(box, portraitWall(box))
    ..drawCircle(const Offset(140, 70), 120, _soft(0x40FFE3B8, 40));

  // Hair behind the shoulders.
  final back = Path()
    ..moveTo(238, 9)
    ..cubicTo(196, 6, 172, 34, 170, 72)
    ..cubicTo(170, 98, 158, 112, 152, 132)
    ..cubicTo(142, 150, 150, 166, 142, 184)
    ..cubicTo(138, 202, 152, 226, 170, 232)
    ..lineTo(300, 236)
    ..cubicTo(322, 226, 332, 206, 326, 186)
    ..cubicTo(336, 170, 322, 152, 318, 136)
    ..cubicTo(316, 112, 302, 96, 300, 70)
    ..cubicTo(298, 30, 274, 10, 238, 9)
    ..close();
  canvas
    ..drawPath(back, _soft(0x66532F1C, 9))
    ..drawPath(back, _across(back.getBounds(), const [0xFF23140F, 0xFF35201A, 0xFF2A1711]));

  // Neck.
  final neck = Path()
    ..moveTo(207, 138)
    ..cubicTo(208, 168, 204, 180, 186, 190)
    ..lineTo(196, 222)
    ..lineTo(280, 222)
    ..lineTo(292, 190)
    ..cubicTo(270, 182, 266, 168, 266, 138)
    ..close();
  canvas
    ..drawPath(neck, _across(neck.getBounds(), const [0xFF8F5434, 0xFFB87650, 0xFFC48460]))
    ..drawOval(const Rect.fromLTWH(202, 138, 70, 34), _soft(0x8C5E311C, 8));

  // A cream sweater with a ribbed collar and cables.
  final sweater = Path()
    ..moveTo(94, 272)
    ..cubicTo(104, 234, 128, 218, 164, 208)
    ..cubicTo(182, 203, 190, 198, 196, 191)
    ..quadraticBezierTo(238, 220, 282, 191)
    ..cubicTo(288, 199, 298, 204, 316, 209)
    ..cubicTo(350, 219, 372, 236, 380, 272)
    ..close();
  canvas
    ..drawPath(sweater, _across(sweater.getBounds(), const [0xFFF1E6CF, 0xFFDCCBAA]))
    ..save()
    ..clipPath(sweater);
  for (var i = 0; i < 17; i++) {
    final x = 112.0 + i * 16;
    final wave = Path()..moveTo(x, 200);
    for (var y = 200.0; y < 270; y += 14) {
      wave
        ..quadraticBezierTo(x + (i.isEven ? 6 : 1), y + 3.5, x, y + 7)
        ..quadraticBezierTo(x - (i.isEven ? 6 : 1), y + 10.5, x, y + 14);
    }
    canvas
      ..drawPath(wave, stroke(0x40957C55, 2.2))
      ..drawPath(wave.shift(const Offset(2, 0)), stroke(0x66FFFFFF, 1.4));
  }
  canvas.restore();
  final collar = Path()
    ..moveTo(194, 188)
    ..quadraticBezierTo(238, 222, 284, 188)
    ..lineTo(291, 199)
    ..quadraticBezierTo(238, 240, 187, 199)
    ..close();
  canvas
    ..drawPath(collar.shift(const Offset(0, 3)), _soft(0x55806643, 3))
    ..drawPath(collar, _across(collar.getBounds(), const [0xFFF6ECD8, 0xFFE2D2B4]))
    ..save()
    ..clipPath(collar);
  for (var i = 0; i < 26; i++) {
    final x = 186.0 + i * 4.2;
    canvas.drawLine(Offset(x + (238 - x) * 0.08, 186), Offset(x, 232), stroke(0x4D9C845E, 1.1));
  }
  canvas.restore();

  // Ears, with a small gold ring.
  for (final (rect, ring) in [
    (const Rect.fromLTWH(189, 88, 13, 25), const Offset(195, 114)),
    (const Rect.fromLTWH(272, 88, 13, 25), const Offset(279, 114)),
  ]) {
    canvas
      ..drawOval(rect, _across(rect, const [0xFFC07C54, 0xFFA3623F]))
      ..drawCircle(ring, 2.8, stroke(0xFFE9B95A, 1.3));
  }

  // Face.
  final face = Path()
    ..moveTo(237, 34)
    ..cubicTo(209, 34, 195, 56, 195, 85)
    ..cubicTo(195, 110, 201, 128, 214, 142)
    ..cubicTo(222, 151, 230, 156, 238, 156)
    ..cubicTo(246, 156, 254, 151, 261, 142)
    ..cubicTo(274, 128, 279, 110, 279, 85)
    ..cubicTo(279, 56, 265, 34, 237, 34)
    ..close();
  canvas
    ..drawPath(face, _round(const Offset(228, 90), 74, const [0xFFDDA177, 0xFFCB8A60, 0xFFA5653F], const [0, 0.55, 1]))
    ..save()
    ..clipPath(face)
    ..drawPath(
      Path()
        ..addRect(box)
        ..addPath(face, Offset.zero)
        ..fillType = PathFillType.evenOdd,
      _soft(0x80703A20, 7),
    )
    ..drawOval(const Rect.fromLTWH(212, 48, 44, 24), _soft(0x40FFDDBB, 8))
    ..drawOval(const Rect.fromLTWH(202, 104, 24, 18), _soft(0x4DE07A5F, 7))
    ..drawOval(const Rect.fromLTWH(250, 104, 24, 18), _soft(0x4DE07A5F, 7))
    ..drawOval(const Rect.fromLTWH(206, 98, 20, 10), _soft(0x40FFE0C0, 5))
    ..drawOval(const Rect.fromLTWH(248, 98, 20, 10), _soft(0x40FFE0C0, 5))
    ..drawOval(const Rect.fromLTWH(227, 141, 22, 9), _soft(0x4DFFD9B8, 4))
    // Shade under the brows and beside the nose.
    ..drawOval(const Rect.fromLTWH(206, 80, 26, 13), _soft(0x59703A20, 4))
    ..drawOval(const Rect.fromLTWH(245, 80, 26, 13), _soft(0x59703A20, 4))
    ..drawPath(
      Path()
        ..moveTo(245, 86)
        ..quadraticBezierTo(246, 104, 249, 113),
      stroke(0x47703A20, 4)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.4),
    )
    ..drawLine(
      const Offset(237.5, 84),
      const Offset(237.5, 108),
      stroke(0x52FFE3C6, 4.5)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.2),
    )
    ..restore();

  for (final left in [true, false]) {
    canvas.save();
    if (!left) {
      canvas
        ..translate(475.6, 0)
        ..scale(-1, 1);
    }
    // Brow.
    canvas.drawPath(
      Path()
        ..moveTo(203.5, 81)
        ..cubicTo(209, 73, 219, 71.5, 230.5, 76)
        ..cubicTo(230.8, 78, 230.2, 79, 229.4, 79.6)
        ..cubicTo(219, 76, 211, 76.6, 203.5, 81)
        ..close(),
      fill(0xE62B1711)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.5),
    );
    // Eye.
    final eye = Path()
      ..moveTo(207, 90.5)
      ..cubicTo(211, 83.6, 223, 82.6, 229.4, 91.6)
      ..cubicTo(223, 95.8, 212, 96, 207, 90.5)
      ..close();
    canvas
      ..drawPath(eye, fill(0xFFF6EFE9))
      ..save()
      ..clipPath(eye)
      ..drawCircle(const Offset(218.4, 89.2), 5.4, _round(const Offset(218.4, 90.6), 5.4, const [0xFF7A4A2A, 0xFF2C1710]))
      ..drawCircle(const Offset(218.4, 89.2), 2.5, fill(0xFF120A08))
      ..drawRect(const Rect.fromLTWH(205, 82, 26, 3.6), _soft(0x66381B10, 1.4))
      ..restore()
      ..drawCircle(Offset(left ? 216.8 : 220, 87.4), 1.15, fill(0xFFFFFFFF))
      ..drawPath(
        Path()
          ..moveTo(205.4, 90.2)
          ..cubicTo(210.4, 82.8, 223, 81.8, 229.8, 91.8),
        stroke(0xFF1C0E0A, 1.7)..strokeCap = StrokeCap.round,
      )
      ..drawPath(
        Path()
          ..moveTo(207.4, 83.6)
          ..cubicTo(213, 79.6, 222, 79.6, 228, 84.6),
        stroke(0x73582C1A, 0.9),
      )
      ..drawPath(
        Path()
          ..moveTo(209, 94)
          ..quadraticBezierTo(218, 97.8, 227.4, 93.6),
        stroke(0x59582C1A, 0.8),
      )
      ..restore();
  }

  // Nose.
  canvas
    ..drawPath(
      Path()
        ..moveTo(230.2, 113.4)
        ..quadraticBezierTo(228.2, 118.4, 233, 118.6)
        ..quadraticBezierTo(237.8, 121.6, 242.6, 118.6)
        ..quadraticBezierTo(247.4, 118.4, 245.4, 113.4),
      stroke(0x8C7A3F25, 1.2)..strokeCap = StrokeCap.round,
    )
    ..drawOval(const Rect.fromLTWH(232, 116.8, 3.8, 1.9), fill(0x99522514))
    ..drawOval(const Rect.fromLTWH(239.8, 116.8, 3.8, 1.9), fill(0x99522514))
    ..drawOval(const Rect.fromLTWH(234.6, 109.6, 6, 4.6), _soft(0x66FFE9D2, 1.8));

  // A soft smile.
  final mouth = Path()
    ..moveTo(217.6, 126.6)
    ..cubicTo(226, 126.4, 233, 125.6, 237.6, 127.2)
    ..cubicTo(242.4, 125.6, 249.6, 126.4, 258, 126.6)
    ..cubicTo(252, 138.4, 244.4, 142.4, 237.8, 142.4)
    ..cubicTo(231.2, 142.4, 223.4, 138.4, 217.6, 126.6)
    ..close();
  canvas
    ..drawPath(mouth, _across(mouth.getBounds(), const [0xFFA84E45, 0xFFC96C5F]))
    ..drawPath(
      Path()
        ..moveTo(220.6, 127.9)
        ..quadraticBezierTo(237.8, 131.8, 255, 127.9)
        ..cubicTo(248.6, 137.4, 227.4, 137.4, 220.6, 127.9)
        ..close(),
      fill(0xFFF7EEE8),
    )
    ..drawPath(
      Path()
        ..moveTo(216.4, 125.8)
        ..quadraticBezierTo(237.8, 133.4, 259.2, 125.8),
      stroke(0x997A2E28, 0.9)..strokeCap = StrokeCap.round,
    )
    ..drawOval(const Rect.fromLTWH(231, 136.4, 13, 2.4), _soft(0x59FFFFFF, 1.2));
  for (final (from, to) in [
    (const Offset(214.4, 122.4), const Offset(215.4, 128.6)),
    (const Offset(261.2, 122.4), const Offset(260.2, 128.6)),
  ]) {
    canvas.drawLine(from, to, stroke(0x596E3520, 1.2)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.8));
  }

  // Hair in front, parted on one side, with strands that catch the light.
  final leftLock = Path()
    ..moveTo(247, 16)
    ..cubicTo(212, 14, 184, 34, 180, 74)
    ..cubicTo(180, 100, 164, 114, 162, 136)
    ..cubicTo(154, 154, 162, 170, 154, 190)
    ..cubicTo(154, 206, 164, 222, 180, 226)
    ..cubicTo(194, 214, 202, 194, 198, 176)
    ..cubicTo(204, 158, 194, 140, 197, 120)
    ..cubicTo(192, 96, 198, 74, 210, 62)
    ..cubicTo(224, 52, 240, 42, 247, 16)
    ..close();
  final rightLock = Path()
    ..moveTo(240, 17)
    ..cubicTo(278, 14, 294, 42, 294, 74)
    ..cubicTo(296, 100, 310, 114, 312, 138)
    ..cubicTo(320, 154, 310, 172, 318, 190)
    ..cubicTo(318, 208, 306, 224, 290, 228)
    ..cubicTo(276, 214, 270, 194, 276, 176)
    ..cubicTo(270, 158, 280, 140, 277, 118)
    ..cubicTo(282, 94, 278, 72, 264, 58)
    ..cubicTo(252, 46, 244, 36, 240, 17)
    ..close();
  for (final (lock, mirrored) in [(leftLock, false), (rightLock, true)]) {
    final bounds = lock.getBounds();
    canvas
      ..drawPath(lock.shift(Offset(mirrored ? -3 : 3, 3)), _soft(0x73401F12, 4))
      ..drawPath(lock, _across(bounds, const [0xFF2B1812, 0xFF3D251C, 0xFF2A1711]))
      ..save()
      ..clipPath(lock);
    for (var i = 0; i < 16; i++) {
      final k = i / 15;
      final lean = mirrored ? -1.0 : 1.0;
      final top = Offset(mirrored ? 244 + 40 * k : 244 - 42 * k, 16 + 10 * k);
      final x = mirrored ? 278 + 36 * k : 198 - 40 * k;
      final strand = Path()
        ..moveTo(top.dx, top.dy)
        ..cubicTo(top.dx - lean * (10 + 20 * k), 40, x + lean * 6, 76, x, 112)
        ..cubicTo(x - lean * 9, 134, x + lean * 9, 154, x - lean * 2, 176)
        ..cubicTo(x - lean * 8, 194, x + lean * 7, 208, x + lean * 4, 230);
      canvas.drawPath(strand, stroke(i % 3 == 0 ? 0x66855540 : (i.isEven ? 0x4D6B4130 : 0x59180B07), i % 3 == 0 ? 1.4 : 1.1));
    }
    canvas.restore();
  }
}

/// Someone made up for the avatars and the authors.
enum Hair { curls, short, scarf, quiff, long, bun }

class Person {
  const Person({
    required this.skin,
    required this.hair,
    required this.hairColor,
    required this.clothes,
    required this.background,
    this.glasses = false,
    this.beard = false,
    this.headphones = false,
    this.older = false,
  });

  final int skin;
  final Hair hair;
  final int hairColor;
  final int clothes;
  final (int, int) background;
  final bool glasses;
  final bool beard;
  final bool headphones;
  final bool older;
}

const avatars = [
  Person(skin: 0xFFC98A5E, hair: Hair.curls, hairColor: 0xFF3A2018, clothes: 0xFFC8443F, background: (0xFFFBD3B4, 0xFFF3AE86)),
  Person(
    skin: 0xFFE2AC82,
    hair: Hair.short,
    hairColor: 0xFF33241D,
    clothes: 0xFF7C8F72,
    background: (0xFFDCCDF6, 0xFFB9A1E8),
    glasses: true,
    beard: true,
  ),
  Person(skin: 0xFFE0A67C, hair: Hair.scarf, hairColor: 0xFFB9656F, clothes: 0xFFC98088, background: (0xFFC6E8D0, 0xFF9AD0AC)),
  Person(
    skin: 0xFFDDA075,
    hair: Hair.quiff,
    hairColor: 0xFF2B1D18,
    clothes: 0xFF35568F,
    background: (0xFFBFE0F8, 0xFF85BCE8),
    headphones: true,
  ),
  Person(
    skin: 0xFFEAB992,
    hair: Hair.short,
    hairColor: 0xFFC2C1C0,
    clothes: 0xFFEFE2CB,
    background: (0xFFFBE9B8, 0xFFF1D183),
    older: true,
  ),
  Person(skin: 0xFFE3AA85, hair: Hair.bun, hairColor: 0xFF3B2520, clothes: 0xFFE58A9E, background: (0xFFF9C2CE, 0xFFEE95A9)),
];

const authors = {
  Post.lake: Person(
    skin: 0xFFB97C50,
    hair: Hair.quiff,
    hairColor: 0xFF1E1513,
    clothes: 0xFF3E4B45,
    background: (0xFFB8AFA6, 0xFF7F756C),
    beard: true,
  ),
  Post.ribbons: Person(
    skin: 0xFFE4B48C,
    hair: Hair.short,
    hairColor: 0xFF1C1717,
    clothes: 0xFF2E3646,
    background: (0xFFCFCBC4, 0xFF98928A),
  ),
  Post.reader: Person(
    skin: 0xFFF0C3A2,
    hair: Hair.long,
    hairColor: 0xFF9A4527,
    clothes: 0xFF5F7466,
    background: (0xFFE2D3C4, 0xFFB79F8B),
  ),
  Post.villa: Person(
    skin: 0xFF8D5B3C,
    hair: Hair.curls,
    hairColor: 0xFF1B1210,
    clothes: 0xFFD9A441,
    background: (0xFFD5C8BA, 0xFF9E8D7E),
  ),
  Post.mug: Person(
    skin: 0xFFC48A60,
    hair: Hair.short,
    hairColor: 0xFF241A17,
    clothes: 0xFF6B4A3A,
    background: (0xFFC9C0B4, 0xFF8E8478),
    beard: true,
  ),
};

/// Paints a [Person] in a circle.
class PersonPainter extends CustomPainter {
  const PersonPainter(this.person);

  final Person person;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..clipPath(Path()..addOval(Offset.zero & size));
    paintPerson(canvas, size.width, person);
    canvas.restore();
  }

  @override
  bool shouldRepaint(PersonPainter old) => old.person != person;
}

int _tint(int color, double amount) =>
    Color.lerp(Color(color), amount > 0 ? const Color(0xFFFFFFFF) : const Color(0xFF1A0D0A), amount.abs())!.toARGB32();

void paintPerson(Canvas canvas, double width, Person p) {
  canvas
    ..save()
    ..scale(width / 100);
  const box = Rect.fromLTWH(0, 0, 100, 100);
  canvas.drawRect(box, _round(const Offset(40, 30), 80, [p.background.$1, p.background.$2]));

  final hairDark = _tint(p.hairColor, -0.3), hairLight = _tint(p.hairColor, 0.16);
  Paint hair(Rect rect) => _round(
    rect.topLeft + Offset(rect.width * 0.4, rect.height * 0.2),
    rect.longestSide * 0.75,
    [hairLight, p.hairColor, hairDark],
    const [0, 0.5, 1],
  );

  // Hair that falls behind.
  switch (p.hair) {
    case Hair.curls:
      for (final (x, y, r) in [
        (30.0, 34.0, 12.0),
        (70.0, 34.0, 12.0),
        (25.0, 48.0, 11.0),
        (75.0, 48.0, 11.0),
        (28.0, 61.0, 10.0),
        (72.0, 61.0, 10.0),
        (40.0, 22.0, 13.0),
        (60.0, 22.0, 13.0),
        (50.0, 19.0, 12.0),
      ]) {
        canvas.drawCircle(Offset(x, y), r, hair(Rect.fromCircle(center: Offset(x, y), radius: r)));
      }
    case Hair.long:
      const rect = Rect.fromLTRB(26, 12, 74, 82);
      canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(24)), hair(rect));
    case Hair.bun:
      canvas
        ..drawCircle(const Offset(52, 12), 9, hair(const Rect.fromLTWH(43, 3, 18, 18)))
        ..drawOval(const Rect.fromLTWH(28, 16, 44, 46), hair(const Rect.fromLTWH(28, 16, 44, 46)));
    case Hair.scarf:
      final scarf = _blob(const [
        Offset(50, 4),
        Offset(74, 8),
        Offset(78, 44),
        Offset(82, 74),
        Offset(100, 104),
        Offset(50, 112),
        Offset(0, 104),
        Offset(18, 74),
        Offset(22, 44),
        Offset(26, 8),
      ]);
      canvas.drawPath(scarf, hair(scarf.getBounds()));
    case Hair.short || Hair.quiff:
      break;
  }

  // Shoulders and neck.
  final shoulders = Path()
    ..moveTo(12, 104)
    ..cubicTo(14, 82, 30, 77, 42, 75)
    ..lineTo(58, 75)
    ..cubicTo(70, 77, 86, 82, 88, 104)
    ..close();
  final cloth = _across(shoulders.getBounds(), [_tint(p.clothes, 0.14), _tint(p.clothes, -0.16)]);
  if (p.hair != Hair.scarf) {
    canvas
      ..drawPath(shoulders, cloth)
      ..drawRRect(RRect.fromLTRBR(42.5, 60, 57.5, 80, const Radius.circular(6)), fill(_tint(p.skin, -0.2)));
    if (p.older) {
      canvas
        ..drawPath(_polygon(const [Offset(40, 74), Offset(60, 74), Offset(56, 100), Offset(44, 100)]), fill(0xFF6E8398))
        ..drawPath(_polygon(const [Offset(41, 73), Offset(50, 82), Offset(44, 87)]), fill(0xFF8BA0B4))
        ..drawPath(_polygon(const [Offset(59, 73), Offset(50, 82), Offset(56, 87)]), fill(0xFF8BA0B4));
    } else {
      canvas.drawArc(const Rect.fromLTWH(39, 68, 22, 15), 0.1, math.pi - 0.2, false, stroke(_tint(p.clothes, 0.28), 3));
    }
    if (p.headphones) {
      canvas
        ..drawArc(const Rect.fromLTWH(30, 58, 40, 30), 0.25, math.pi - 0.5, false, stroke(0xFF22252C, 5))
        ..drawOval(const Rect.fromLTWH(26, 66, 11, 15), fill(0xFF2D3139))
        ..drawOval(const Rect.fromLTWH(63, 66, 11, 15), fill(0xFF2D3139))
        ..drawLine(const Offset(44, 86), const Offset(43, 96), stroke(0xFFF2F4F8, 1.6))
        ..drawLine(const Offset(56, 86), const Offset(57, 96), stroke(0xFFF2F4F8, 1.6));
    }
  }

  // Head.
  final face = Path()
    ..moveTo(50, 20)
    ..cubicTo(35, 20, 31, 32, 31, 43)
    ..cubicTo(31, 56, 39, 67.5, 50, 67.5)
    ..cubicTo(61, 67.5, 69, 56, 69, 43)
    ..cubicTo(69, 32, 65, 20, 50, 20)
    ..close();
  if (p.hair != Hair.scarf) {
    for (final x in [30.6, 69.4]) {
      canvas.drawOval(Rect.fromCenter(center: Offset(x, 46), width: 7, height: 10), fill(_tint(p.skin, -0.1)));
    }
  }
  canvas
    ..drawPath(face.shift(const Offset(0, 2.4)), _soft(0x4D3A1C10, 2.4))
    ..drawPath(face, _round(const Offset(45, 40), 34, [_tint(p.skin, 0.2), p.skin, _tint(p.skin, -0.2)], const [0, 0.55, 1]))
    ..drawOval(const Rect.fromLTWH(34, 49, 9, 6), _soft(0x59E5674F, 2))
    ..drawOval(const Rect.fromLTWH(57, 49, 9, 6), _soft(0x59E5674F, 2));

  if (p.beard) {
    final beard = Path()
      ..moveTo(31.6, 46)
      ..cubicTo(32, 60, 40, 69.6, 50, 69.6)
      ..cubicTo(60, 69.6, 68, 60, 68.4, 46)
      ..cubicTo(66, 54, 61, 54.4, 56, 53)
      ..quadraticBezierTo(50, 51, 44, 53)
      ..cubicTo(39, 54.4, 34, 54, 31.6, 46)
      ..close();
    canvas.drawPath(beard, hair(beard.getBounds()));
  }

  // Eyes, brows, nose and smile.
  for (final x in [42.0, 58.0]) {
    canvas
      ..drawOval(Rect.fromCenter(center: Offset(x, 43.4), width: 7.6, height: p.older ? 5.6 : 7.8), fill(0xFFFFFFFF))
      ..drawCircle(Offset(x + 0.2, 43.7), 2.9, _round(Offset(x, 44.8), 3, const [0xFF7A4B2C, 0xFF24130D]))
      ..drawCircle(Offset(x + 1.1, 42.4), 0.95, fill(0xFFFFFFFF))
      ..drawArc(
        Rect.fromCenter(center: Offset(x, 43.4), width: 8.2, height: p.older ? 6.4 : 8.4),
        math.pi * 1.06,
        math.pi * 0.88,
        false,
        stroke(0xFF2A1712, 1.3),
      )
      ..drawArc(
        Rect.fromCenter(center: Offset(x, 39), width: 10, height: 7),
        math.pi * 1.2,
        math.pi * 0.6,
        false,
        stroke(p.hair == Hair.scarf ? 0xFF4A2D22 : hairDark, 1.9)..strokeCap = StrokeCap.round,
      );
  }
  canvas
    ..drawOval(const Rect.fromLTWH(47, 47.4, 6, 4.6), fill(_tint(p.skin, -0.12)))
    ..drawOval(const Rect.fromLTWH(48, 47.4, 3, 2.2), fill(_tint(p.skin, 0.4)))
    ..drawPath(
      Path()
        ..moveTo(43, 55.6)
        ..quadraticBezierTo(50, 57.4, 57, 55.6)
        ..quadraticBezierTo(50, 65, 43, 55.6)
        ..close(),
      fill(0xFFFFFFFF),
    )
    ..drawPath(
      Path()
        ..moveTo(42.6, 55.4)
        ..quadraticBezierTo(50, 65.4, 57.4, 55.4),
      stroke(0xFF9C4A3E, 1.3)..strokeCap = StrokeCap.round,
    );
  if (p.glasses) {
    for (final x in [41.6, 58.4]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x, 43.6), width: 13.4, height: 11.6), const Radius.circular(5)),
        stroke(0xFF2A2320, 1.7),
      );
    }
    canvas.drawLine(const Offset(48.4, 42.6), const Offset(51.6, 42.6), stroke(0xFF2A2320, 1.7));
  }

  // Hair in front.
  switch (p.hair) {
    case Hair.curls:
      for (final (x, y, r) in [
        (36.0, 25.0, 7.0),
        (45.0, 21.0, 7.5),
        (55.0, 21.0, 7.5),
        (64.0, 25.0, 7.0),
        (31.0, 34.0, 5.6),
        (69.0, 34.0, 5.6),
      ]) {
        canvas.drawCircle(Offset(x, y), r, hair(Rect.fromCircle(center: Offset(x, y), radius: r)));
      }
    case Hair.short || Hair.quiff:
      final tall = p.hair == Hair.quiff;
      final top = Path()
        ..moveTo(30, 42)
        ..cubicTo(26, 26, 34, 14, tall ? 44 : 48, tall ? 9 : 13)
        ..cubicTo(tall ? 60 : 56, tall ? 4 : 11, 76, 14, 70, 42)
        ..cubicTo(69, 34, 67, 31, 63, 29)
        ..cubicTo(55, 31, tall ? 48 : 44, tall ? 24 : 31, 37, 30)
        ..cubicTo(33, 32, 31, 36, 30, 42)
        ..close();
      canvas.drawPath(top, hair(top.getBounds()));
      for (var i = 0; i < 5; i++) {
        canvas.drawPath(
          Path()
            ..moveTo(38 + i * 6, 27)
            ..quadraticBezierTo(38 + i * 6.4, 19, 45 + i * 5, tall ? 13 : 16),
          stroke(_tint(p.hairColor, 0.24), 0.9),
        );
      }
    case Hair.long || Hair.bun:
      final fringe = Path()
        ..moveTo(29, 50)
        ..cubicTo(26, 26, 36, 15, 51, 15)
        ..cubicTo(66, 15, 74, 26, 71, 50)
        ..cubicTo(69, 38, 64, 30, 54, 25)
        ..cubicTo(46, 34, 34, 34, 29, 50)
        ..close();
      canvas.drawPath(fringe, hair(fringe.getBounds()));
    case Hair.scarf:
      final frame = Path()
        ..fillType = PathFillType.evenOdd
        ..addPath(
          _blob(const [
            Offset(50, 5),
            Offset(74, 9),
            Offset(76, 44),
            Offset(69, 76),
            Offset(50, 84),
            Offset(31, 76),
            Offset(24, 44),
            Offset(26, 9),
          ]),
          Offset.zero,
        )
        ..addPath(
          _blob(const [
            Offset(50, 22),
            Offset(69, 26),
            Offset(69, 48),
            Offset(60, 68),
            Offset(50, 72),
            Offset(40, 68),
            Offset(31, 48),
            Offset(31, 26),
          ]),
          Offset.zero,
        );
      canvas.drawPath(frame, hair(frame.getBounds()));
      for (final (a, b, c) in [
        (const Offset(30, 70), const Offset(50, 88), const Offset(72, 70)),
        (const Offset(24, 80), const Offset(50, 100), const Offset(78, 78)),
      ]) {
        canvas.drawPath(
          Path()
            ..moveTo(a.dx, a.dy)
            ..quadraticBezierTo(b.dx, b.dy, c.dx, c.dy),
          stroke(_tint(p.hairColor, -0.22), 1.5),
        );
      }
  }
  canvas.restore();
}

/// The mark of the sample brand: a crescent strung like a loom, with a small star.
class MoonweaveMark extends StatelessWidget {
  const MoonweaveMark({super.key, this.size = 28, this.color = const Color(0xFF14121F)});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _MarkPainter(color));
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 28);
    final moon = Path.combine(
      PathOperation.difference,
      Path()..addOval(const Rect.fromLTWH(2, 3, 23, 23)),
      Path()..addOval(const Rect.fromLTWH(10.4, 0.6, 19, 19)),
    );
    canvas
      ..drawPath(moon, Paint()..color = color)
      ..save()
      ..clipPath(Path()..addOval(const Rect.fromLTWH(2, 3, 23, 23)));
    for (var i = 0; i < 3; i++) {
      canvas.drawLine(
        Offset(9.0 + i * 4.4, 10.0 + i * 3.2),
        Offset(17.0 + i * 4.2, 2.0 + i * 3.6),
        Paint()
          ..color = color
          ..strokeWidth = 1.3,
      );
    }
    canvas.restore();
    const star = Offset(24, 5);
    canvas
      ..drawCircle(star, 4, _soft(0x66F5A64A, 2.4))
      ..drawPath(
        Path()
          ..moveTo(star.dx, star.dy - 4)
          ..quadraticBezierTo(star.dx, star.dy, star.dx + 4, star.dy)
          ..quadraticBezierTo(star.dx, star.dy, star.dx, star.dy + 4)
          ..quadraticBezierTo(star.dx, star.dy, star.dx - 4, star.dy)
          ..quadraticBezierTo(star.dx, star.dy, star.dx, star.dy - 4)
          ..close(),
        fill(0xFFF2A044),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.color != color;
}

/// A party popper, painted so that it does not depend on an emoji font.
class PopperPainter extends CustomPainter {
  const PopperPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 40, size.height / 40)
      ..drawPath(
        _polygon(const [Offset(3, 38), Offset(12, 14), Offset(27, 29)]),
        _across(const Rect.fromLTWH(3, 14, 24, 24), const [0xFFFFD766, 0xFFF0A32E]),
      )
      ..drawPath(_polygon(const [Offset(8.6, 23), Offset(18, 32.6), Offset(12, 35), Offset(6, 30)]), fill(0xFFE9854A))
      ..save()
      ..translate(19.5, 21.5)
      ..rotate(math.pi / 4)
      ..drawOval(Rect.fromCenter(center: Offset.zero, width: 21.4, height: 7.4), fill(0xFFB8622A))
      ..restore()
      ..drawPath(
        Path()
          ..moveTo(20, 20)
          ..cubicTo(17, 13, 24, 11, 20, 3),
        stroke(0xFF4FB3F0, 2.4)..strokeCap = StrokeCap.round,
      )
      ..drawPath(
        Path()
          ..moveTo(22, 21)
          ..cubicTo(29, 24, 30, 16, 38, 20),
        stroke(0xFFEF5F8F, 2.4)..strokeCap = StrokeCap.round,
      )
      ..drawPath(
        Path()
          ..moveTo(21, 19)
          ..quadraticBezierTo(28, 15, 30, 7),
        stroke(0xFF8C6CF2, 2.4)..strokeCap = StrokeCap.round,
      );
    for (final (x, y, c) in [
      (12.0, 6.0, 0xFFEF5F5F),
      (27.0, 4.0, 0xFFFFD34E),
      (35.0, 10.0, 0xFF5FD08A),
      (35.0, 29.0, 0xFF4FB3F0),
      (29.0, 34.0, 0xFFFFD34E),
      (6.0, 11.0, 0xFF8C6CF2),
    ]) {
      canvas.drawCircle(Offset(x, y), 1.7, fill(c));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PopperPainter old) => false;
}
