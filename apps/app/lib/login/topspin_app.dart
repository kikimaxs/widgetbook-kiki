import 'package:flutter/material.dart';

const _muted = Color(0xFF93A3B8);

TextStyle topspinStyle(double size, [Color color = Colors.white, FontWeight weight = FontWeight.w400]) =>
    TextStyle(fontSize: size, color: color, fontWeight: weight, height: 1.2, decoration: TextDecoration.none);

class TopspinMark extends StatelessWidget {
  const TopspinMark({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(dimension: size, child: const CustomPaint(painter: _MarkPainter()));
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 31;
    const ink = Color(0xFF10180A);
    canvas
      ..scale(s)
      ..drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(0, 0, 31, 31), const Radius.circular(8)),
        Paint()..color = const Color(0xFFD3EC4C),
      )
      ..drawPath(
        Path()
          ..moveTo(6.5, 22.5)
          ..quadraticBezierTo(9.5, 11.5, 20, 10.2),
        Paint()
          ..color = ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.9
          ..strokeCap = StrokeCap.round,
      )
      ..drawCircle(const Offset(21.4, 10), 3.6, Paint()..color = ink);
  }

  @override
  bool shouldRepaint(_MarkPainter old) => false;
}

/// The app behind the sign-up card. The court pictures are painted, not photos.
class TopspinApp extends StatelessWidget {
  const TopspinApp({super.key, required this.name, required this.onLogOut});

  final String name;
  final VoidCallback onLogOut;

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: const Color(0xFF020B18),
        child: Stack(
          children: [
            const Positioned(left: 15.5, top: 70.6, child: TopspinMark(size: 18.4)),
            Positioned(
              left: 41.6,
              top: 72,
              child: Text('Topspin', style: topspinStyle(12.5, Colors.white, FontWeight.w600)),
            ),
            Positioned(right: 6, top: 67, child: _LogOut(onLogOut)),
            Positioned(
              left: 15.5,
              right: 15.5,
              top: 112,
              child: Text(
                'Welcome, $name',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: topspinStyle(18.5, Colors.white, FontWeight.w600),
              ),
            ),
            Positioned(left: 15.5, top: 140, child: Text('No games booked yet', style: topspinStyle(11, _muted))),
            _picture(const Rect.fromLTRB(15.5, 166.6, 345, 430), 12, const _NetPainter()),
            Positioned(
              left: 31,
              top: 360,
              child: Text('Open game near you', style: topspinStyle(11, const Color(0xFFC3D9EC))),
            ),
            Positioned(
              left: 31,
              top: 377.5,
              child: Text('Tomorrow, 18:30', style: topspinStyle(16, Colors.white, FontWeight.w600)),
            ),
            Positioned(
              left: 31,
              top: 400.5,
              child: Text('Riverside 1, needs one more player', style: topspinStyle(11, const Color(0xFFC3D9EC))),
            ),
            Positioned(
              left: 15.5,
              top: 453,
              child: Text('Free tonight', style: topspinStyle(12.5, Colors.white, FontWeight.w600)),
            ),
            _picture(const Rect.fromLTRB(15.5, 479.3, 175.8, 599.3), 10, const _AerialPainter()),
            _picture(const Rect.fromLTRB(184.7, 479.3, 345, 599.3), 10, const _ServePainter()),
            ..._court(15.5, 'Quayside 2', '€14', 'Hard, 19:00'),
            ..._court(184.7, 'Hillview 3', '€12', 'Hard, 19:30'),
          ],
        ),
      );

  static Widget _picture(Rect rect, double radius, CustomPainter painter) => Positioned.fromRect(
        rect: rect,
        child: ClipRRect(borderRadius: BorderRadius.circular(radius), child: CustomPaint(painter: painter)),
      );

  static List<Widget> _court(double left, String name, String price, String when) => [
        Positioned(
          left: left,
          top: 608,
          width: 160.3,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(name, style: topspinStyle(11, Colors.white, FontWeight.w500)),
              Text(price, style: topspinStyle(11, _muted)),
            ],
          ),
        ),
        Positioned(left: left, top: 623.5, child: Text(when, style: topspinStyle(10.5, _muted))),
      ];
}

class _LogOut extends StatefulWidget {
  const _LogOut(this.onTap);

  final VoidCallback onTap;

  @override
  State<_LogOut> createState() => _LogOutState();
}

class _LogOutState extends State<_LogOut> {
  var _lit = false;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        child: FocusableActionDetector(
          mouseCursor: SystemMouseCursors.click,
          onShowHoverHighlight: (on) => setState(() => _lit = on),
          onShowFocusHighlight: (on) => setState(() => _lit = on),
          actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => widget.onTap())},
          child: GestureDetector(
            key: const ValueKey('log-out'),
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(horizontal: 9.5, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF1A2C4C).withValues(alpha: _lit ? 1 : 0),
                borderRadius: BorderRadius.circular(7),
              ),
              child: Text('Log out', style: topspinStyle(11, _lit ? Colors.white : _muted)),
            ),
          ),
        ),
      );
}

Paint _fill(int color) => Paint()..color = Color(color);

Paint _stroke(int color, double width) => Paint()
  ..color = Color(color)
  ..style = PaintingStyle.stroke
  ..strokeWidth = width;

void _shade(Canvas canvas, Size size, List<Color> colors, [List<double>? stops]) {
  final rect = Offset.zero & size;
  canvas.drawRect(
    rect,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: colors,
        stops: stops,
      ).createShader(rect),
  );
}

/// A blue court seen from the net post, with the ball in play.
class _NetPainter extends CustomPainter {
  const _NetPainter();

  @override
  void paint(Canvas canvas, Size size) {
    _shade(canvas, size, const [Color(0xFF3380C8), Color(0xFF2769AE)]);
    canvas
      ..drawPath(
        Path()
          ..moveTo(0, 0)
          ..lineTo(219, 0)
          ..lineTo(0, 37)
          ..close(),
        _fill(0xFF4497DC),
      )
      ..drawLine(const Offset(-2, 37.6), const Offset(222, -0.6), _stroke(0xFFF2F8FC, 2))
      ..drawLine(const Offset(-2, 89.9), const Offset(332, 34.2), _stroke(0xFFF2F8FC, 2.2))
      ..drawLine(const Offset(28, 264), const Offset(332, 221), _stroke(0xFFB9AE9E, 2.2));

    final net = Path()
      ..moveTo(331, 74)
      ..lineTo(134, 264)
      ..lineTo(272, 264)
      ..lineTo(331, 214)
      ..close();
    canvas
      ..save()
      ..clipPath(net)
      ..drawPath(net, _fill(0x59081B36));
    final mesh = _stroke(0xB3061226, 0.7);
    for (var i = -10; i < 90; i++) {
      final d = i * 5.0;
      canvas
        ..drawLine(Offset(331, 74 + d), Offset(134, 264 + d), mesh)
        ..drawLine(Offset(120 + d, 60), Offset(200 + d, 264), mesh);
    }
    canvas
      ..restore()
      ..drawLine(const Offset(272, 133), const Offset(312, 222), _stroke(0xFFAEB8C2, 4))
      ..drawLine(const Offset(333, 72), const Offset(131, 266), _stroke(0xFFE9EEF2, 5))
      ..drawLine(const Offset(333, 75), const Offset(133, 267), _stroke(0xFF9FB0C0, 1))
      ..drawCircle(const Offset(251, 81), 4.6, _fill(0x33061226))
      ..drawCircle(const Offset(253.4, 77), 4.9, _fill(0xFFCDE23C))
      ..drawArc(const Rect.fromLTWH(249.5, 74.5, 9, 9), 3.6, 1.9, false, _stroke(0xFFF4FAD0, 0.9));
    _shade(canvas, size, const [Color(0x00041020), Color(0x00041020), Color(0xE6041020)], const [0, 0.5, 1]);
  }

  @override
  bool shouldRepaint(_NetPainter old) => false;
}

/// Two courts from above, split by red walkways.
class _AerialPainter extends CustomPainter {
  const _AerialPainter();

  @override
  void paint(Canvas canvas, Size size) {
    _shade(canvas, size, const [Color(0xFF4096DA), Color(0xFF3A8ACD)]);
    final line = _stroke(0xE6E8F3FA, 0.8);
    for (final x in [8.0, 27.0, 60.0, 80.0, 101.0, 133.0, 153.0]) {
      canvas.drawLine(Offset(x, 28), Offset(x, 91), line);
    }
    for (final (from, to) in [(0.0, 27.0), (60.0, 101.0), (133.0, 160.3)]) {
      canvas
        ..drawLine(Offset(from, 28), Offset(to, 28), line)
        ..drawLine(Offset(from, 91), Offset(to, 91), line);
    }
    for (final x in [27.0, 60.0, 101.0, 133.0]) {
      canvas.drawLine(Offset(x, 0), Offset(x, 120), line);
    }
    canvas
      ..drawRect(const Rect.fromLTWH(35, 0, 18, 120), _fill(0xFFA3242A))
      ..drawRect(const Rect.fromLTWH(108, 0, 18, 120), _fill(0xFFA3242A))
      ..drawPath(
        Path()
          ..moveTo(53, 0)
          ..lineTo(74, 0)
          ..lineTo(160.3, 40)
          ..lineTo(160.3, 50)
          ..close(),
        _fill(0x2606182E),
      )
      ..drawLine(const Offset(0, 60), const Offset(160.3, 60), _stroke(0xCC0A1A30, 1.4));
  }

  @override
  bool shouldRepaint(_AerialPainter old) => false;
}

/// A player serving on the far court.
class _ServePainter extends CustomPainter {
  const _ServePainter();

  @override
  void paint(Canvas canvas, Size size) {
    _shade(canvas, size, const [Color(0xFF2C6FC0), Color(0xFF1C50A8)]);
    final line = _stroke(0xFFE8F1FA, 1.1);
    canvas
      ..drawRect(const Rect.fromLTWH(0, 0, 160.3, 15), _fill(0xFF16386E))
      ..drawRect(const Rect.fromLTWH(22, 0, 5, 58), _fill(0xFF12305E))
      ..drawRect(const Rect.fromLTWH(110, 2, 24, 10), _fill(0xFF0C1C36))
      ..drawLine(const Offset(0, 24), const Offset(160.3, 20), _stroke(0x99E8F1FA, 0.7))
      ..drawLine(const Offset(98, 21), const Offset(138, 38), _stroke(0xCCE8F1FA, 0.9))
      ..drawLine(const Offset(0, 28), const Offset(20, 48), _stroke(0xCCE8F1FA, 0.9))
      ..drawLine(const Offset(42, 78), const Offset(82, 121), _stroke(0xFFF2F7FC, 2))
      ..drawLine(const Offset(58, 80), const Offset(160.3, 74), line)
      ..drawOval(const Rect.fromLTWH(56, 97, 40, 4), _fill(0x400A1A38));

    Paint limb(int color, double width) => _stroke(color, width)..strokeCap = StrokeCap.round;
    canvas
      // Someone waiting on the bench.
      ..drawLine(const Offset(28, 38), const Offset(29, 48), limb(0xFF10192A, 7))
      ..drawLine(const Offset(29, 50), const Offset(35, 60), limb(0xFF10192A, 3))
      ..drawCircle(const Offset(28, 31), 3, _fill(0xFF2A1C18))
      // The server: legs, shorts, shirt, arms, head, racket.
      ..drawLine(const Offset(58, 80), const Offset(54, 99), limb(0xFF6B4636, 3))
      ..drawLine(const Offset(62, 80), const Offset(64, 90), limb(0xFF6B4636, 3))
      ..drawLine(const Offset(64, 90), const Offset(58, 98), limb(0xFF6B4636, 2.6))
      ..drawLine(const Offset(58, 76), const Offset(62, 78), limb(0xFFD9E2EC, 9))
      ..drawLine(const Offset(55, 58), const Offset(59, 71), limb(0xFFF3F6FA, 10))
      ..drawLine(const Offset(59, 55), const Offset(61, 32), limb(0xFF6B4636, 2.6))
      ..drawLine(const Offset(51, 57), const Offset(43, 52), limb(0xFF6B4636, 2.6))
      ..drawLine(const Offset(43, 52), const Offset(40, 42), limb(0xFF1A2233, 1.4))
      ..drawOval(const Rect.fromLTWH(35.5, 29, 8, 13), _stroke(0xFF1A2233, 1.2))
      ..drawCircle(const Offset(54, 48), 4, _fill(0xFF3A2822))
      ..drawCircle(const Offset(62, 16), 1.5, _fill(0xFFD3EC4C));
  }

  @override
  bool shouldRepaint(_ServePainter old) => false;
}
