import 'package:flutter/material.dart';

/// The stock of a made-up plant shop.
class Plant {
  const Plant(this.name, this.price, this.look, this.about);

  final String name;
  final int price;

  /// Which drawing and colours it wears.
  final int look;
  final String about;

  String get priceLabel => '\$$price';
}

const plants = [
  Plant('Parlour Palm', 24, 0, 'Arching fronds that stay small. Happy a few steps back from a window.'),
  Plant('Snake Plant', 18, 1, 'Upright leaves that cope with a missed watering or three.'),
  Plant('Heartleaf Vine', 15, 2, 'Trails from a shelf and roots from any cutting.'),
  Plant('Rubber Fig', 32, 3, 'Broad glossy leaves. Likes bright light and a steady spot.'),
  Plant('Window Cactus', 12, 4, 'Wants the sunniest sill and very little water.'),
  Plant('Prayer Plant', 21, 5, 'Folds its striped leaves up in the evening.'),
];

/// A painted picture of a plant in its pot. With [closer], the same plant seen up close.
class PlantPicture extends StatelessWidget {
  const PlantPicture(this.plant, {super.key, this.closer = false, this.height});

  final Plant plant;
  final bool closer;
  final double? height;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: height,
      width: double.infinity,
      child: ClipRect(child: CustomPaint(painter: _PlantPainter(plant.look, closer))),
    ),
  );
}

class _PlantPainter extends CustomPainter {
  const _PlantPainter(this.look, this.closer);

  final int look;
  final bool closer;

  static const _walls = [
    Color(0xFFE8DCC4),
    Color(0xFFCFDDE0),
    Color(0xFFEBD3CB),
    Color(0xFFD9E2CC),
    Color(0xFFF1DFB5),
    Color(0xFFDAD6E4),
  ];
  static const _leaves = [
    Color(0xFF2F6B47),
    Color(0xFF47703A),
    Color(0xFF3C7D55),
    Color(0xFF1F4F3C),
    Color(0xFF5B7F3B),
    Color(0xFF2C6357),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = _walls[look]);
    canvas.save();
    // Drawn on a 100 by 100 square that fits the space, so the whole plant shows on a wide card.
    final side = size.shortestSide * (closer ? 1.9 : 1);
    canvas.translate((size.width - side) / 2, closer ? size.height / 2 - side * 0.4 : (size.height - side) / 2);
    canvas.scale(side / 100);
    final leaf = Paint()..color = _leaves[look];
    final vein = Paint()
      ..color = const Color(0x66FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6;
    canvas.drawRect(const Rect.fromLTWH(-100, 82, 300, 100), Paint()..color = const Color(0x2214201B));

    void blade(Offset base, Offset tip, double width) {
      final along = tip - base;
      final across = Offset(-along.dy, along.dx) / along.distance * width;
      final middle = base + along * 0.5;
      canvas.drawPath(
        Path()
          ..moveTo(base.dx, base.dy)
          ..quadraticBezierTo(middle.dx + across.dx, middle.dy + across.dy, tip.dx, tip.dy)
          ..quadraticBezierTo(middle.dx - across.dx, middle.dy - across.dy, base.dx, base.dy),
        leaf,
      );
      canvas.drawLine(base, base + along * 0.85, vein);
    }

    const root = Offset(50, 66);
    switch (look) {
      case 0:
        for (final tip in const [Offset(18, 40), Offset(28, 22), Offset(46, 12), Offset(66, 18), Offset(82, 36)]) {
          blade(root, tip, 9);
        }
      case 1:
        for (final (x, y) in const [(34.0, 28.0), (44.0, 14.0), (54.0, 22.0), (64.0, 34.0)]) {
          blade(Offset(x * 0.3 + 35, 66), Offset(x, y), 8);
        }
      case 2:
        for (final tip in const [Offset(30, 44), Offset(48, 36), Offset(70, 46), Offset(24, 76), Offset(78, 78)]) {
          blade(Offset.lerp(root, tip, 0.45)!, tip, 14);
        }
      case 3:
        canvas.drawRect(const Rect.fromLTWH(49, 24, 2, 42), leaf);
        for (final (y, dx) in const [(52.0, -24.0), (44.0, 24.0), (34.0, -20.0), (28.0, 18.0), (24.0, 0.0)]) {
          blade(Offset(50, y), Offset(50 + dx, y - 12), 16);
        }
      case 4:
        for (final rect in const [
          Rect.fromLTWH(42, 24, 17, 46),
          Rect.fromLTWH(30, 40, 11, 18),
          Rect.fromLTWH(60, 34, 11, 20),
        ]) {
          canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(9)), leaf);
          canvas.drawLine(rect.topCenter + const Offset(0, 3), rect.bottomCenter - const Offset(0, 3), vein);
        }
      default:
        for (final tip in const [Offset(22, 50), Offset(34, 26), Offset(58, 22), Offset(78, 44)]) {
          blade(root, tip, 17);
        }
    }
    canvas.drawPath(
      Path()
        ..moveTo(34, 64)
        ..lineTo(66, 64)
        ..lineTo(61, 88)
        ..lineTo(39, 88)
        ..close(),
      Paint()..color = const Color(0xFFB4623F),
    );
    canvas.drawRect(const Rect.fromLTWH(32, 62, 36, 5), Paint()..color = const Color(0xFF9C5033));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PlantPainter old) => old.look != look || old.closer != closer;
}
