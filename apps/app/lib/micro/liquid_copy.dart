import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const _stage = Size(360, 260);
const _pillCenter = Offset(180, 180);
const _pillHeight = 66.0;
const _chipRise = 107.0;

double _span(double t, double from, double to, [Curve curve = Curves.linear]) =>
    curve.transform(((t - from) / (to - from)).clamp(0.0, 1.0));

class LiquidCopyFrame {
  const LiquidCopyFrame._({
    required this.press,
    required this.chipLift,
    required this.chipContent,
    required this.hint,
    required this.shine,
    required this.linkOpacity,
    required this.fill,
    required this.iconSlide,
    required this.check,
    required this.pillWidth,
    required this.copied,
    required this.bubbles,
  });

  factory LiquidCopyFrame.at(double t) => LiquidCopyFrame._(
        press: math.sin(math.pi * _span(t, 0, 0.35)),
        chipLift: _span(t, 0.08, 0.65, Curves.easeInOutCubic),
        chipContent: _span(t, 0.24, 0.45),
        hint: _span(t, 0.55, 0.68) * (1 - _span(t, 1.5, 1.8)),
        shine: _span(t, 0.75, 1.1),
        linkOpacity: 1 - _span(t, 0.82, 1.0),
        fill: _span(t, 1.05, 1.35, Curves.easeInOut),
        iconSlide: _span(t, 1.15, 1.45, Curves.easeInOut),
        check: _span(t, 1.52, 1.72),
        pillWidth: ui.lerpDouble(292, 156, _span(t, 1.8, 2.05, Curves.easeOutCubic))!,
        copied: _span(t, 1.95, 2.1),
        bubbles: _span(t, 2.05, 2.95),
      );

  static const duration = 3.0;

  final double press;
  final double chipLift;
  final double chipContent;
  final double hint;
  final double shine;
  final double linkOpacity;
  final double fill;
  final double iconSlide;
  final double check;
  final double pillWidth;
  final double copied;
  final double bubbles;
}

class LiquidCopy extends StatefulWidget {
  const LiquidCopy({super.key, required this.link});

  final String link;

  @override
  State<LiquidCopy> createState() => _LiquidCopyState();
}

class _LiquidCopyState extends State<LiquidCopy> with SingleTickerProviderStateMixin {
  static final Future<ui.FragmentProgram> _program = ui.FragmentProgram.fromAsset('shaders/glass.frag');

  late final _controller = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: (LiquidCopyFrame.duration * 1000).round()),
  );
  ui.FragmentShader? _shader;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _program.then((program) {
      if (mounted) setState(() => _shader = program.fragmentShader());
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _shader?.dispose();
    super.dispose();
  }

  void _tap() {
    if (_controller.isAnimating) return;
    if (_controller.isCompleted) {
      _controller.reset();
      return;
    }
    _copy();
    _controller.forward();
  }

  Future<void> _copy() async {
    var failed = false;
    try {
      await Clipboard.setData(ClipboardData(text: widget.link));
    } on PlatformException {
      failed = true;
    }
    if (mounted) setState(() => _failed = failed);
  }

  @override
  Widget build(BuildContext context) => FittedBox(
        fit: BoxFit.scaleDown,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _tap,
            child: SizedBox.fromSize(
              size: _stage,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => _frame(LiquidCopyFrame.at(_controller.value * LiquidCopyFrame.duration)),
              ),
            ),
          ),
        ),
      );

  Widget _frame(LiquidCopyFrame f) {
    final chipCenter = _pillCenter - Offset(0, _chipRise * f.chipLift);
    final pillLeft = _pillCenter.dx - f.pillWidth / 2;
    final iconX = ui.lerpDouble(pillLeft + 31, _pillCenter.dx, f.iconSlide)!;

    return Stack(
      children: [
        Positioned.fill(child: CustomPaint(painter: _GlassPainter(f, chipCenter, _shader))),
        if (f.linkOpacity > 0) ...[
          _at(
            Offset(pillLeft + 65, _pillCenter.dy),
            Container(width: 1, height: 34, color: Colors.white.withValues(alpha: 0.08 * f.linkOpacity)),
          ),
          _at(_pillCenter + const Offset(22, 0), _text(widget.link, 16, Colors.white, f.linkOpacity)),
        ],
        if (f.copied == 0) ...[
          _at(
            Offset(iconX, _pillCenter.dy),
            Transform.flip(flipX: true, child: _icon(Icons.filter_none_rounded, const Color(0xFFC9CBD6), 1 - f.check)),
          ),
          if (f.check > 0) _at(_pillCenter, _icon(_resultIcon, Colors.white, f.check)),
        ],
        if (f.copied > 0)
          _at(
            _pillCenter,
            Opacity(
              opacity: f.copied,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(_resultIcon, color: Colors.white, size: 20),
                  const SizedBox(width: 6),
                  _text(_failed ? 'Not copied' : 'Copied', 16, Colors.white, 1, FontWeight.w600),
                ],
              ),
            ),
          ),
        if (f.chipContent > 0)
          _at(
            chipCenter,
            Opacity(
              opacity: f.chipContent,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFF9296F5),
                      boxShadow: [BoxShadow(color: Color(0x999296F5), blurRadius: 6)],
                    ),
                  ),
                  const SizedBox(width: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 125),
                    child: _text(widget.link, 13.5, const Color(0xFFE8E9EF), 1),
                  ),
                ],
              ),
            ),
          ),
        if (f.hint > 0 && !_failed)
          _at(chipCenter - const Offset(0, 42), _text('Clipboard ready', 13, const Color(0xFFA5A8EE), f.hint)),
      ],
    );
  }

  IconData get _resultIcon => _failed ? Icons.close_rounded : Icons.check_rounded;

  Widget _at(Offset center, Widget child) => Positioned(
        left: center.dx,
        top: center.dy,
        child: FractionalTranslation(translation: const Offset(-0.5, -0.5), child: child),
      );

  Widget _icon(IconData icon, Color color, double opacity) =>
      Icon(icon, size: 20, color: color.withValues(alpha: opacity));

  Widget _text(String value, double size, Color color, double opacity, [FontWeight weight = FontWeight.w400]) =>
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 190),
        child: Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: size,
            fontWeight: weight,
            color: color.withValues(alpha: opacity),
            decoration: TextDecoration.none,
          ),
        ),
      );
}

class _GlassPainter extends CustomPainter {
  const _GlassPainter(this.frame, this.chipCenter, this.shader);

  final LiquidCopyFrame frame;
  final Offset chipCenter;
  final ui.FragmentShader? shader;

  @override
  void paint(Canvas canvas, Size size) {
    final f = frame;
    final pillHalf = Size(f.pillWidth / 2, _pillHeight / 2 - 1.5 * f.press);
    final chipHalf = Size(ui.lerpDouble(58, 80, f.chipLift)!, ui.lerpDouble(17, 23, f.chipLift)!);
    final smooth = 0.5 + 38 * _span(f.chipLift, 0, 0.2);
    final glow = math.sin(math.pi * _span(f.chipLift, 0.1, 1));

    final glass = shader;
    if (glass != null) {
      final values = [
        _pillCenter.dx, _pillCenter.dy, pillHalf.width, pillHalf.height,
        chipCenter.dx, chipCenter.dy, chipHalf.width, chipHalf.height,
        smooth, f.fill, f.shine, glow,
      ];
      for (var i = 0; i < values.length; i++) {
        glass.setFloat(i, values[i]);
      }
      canvas.drawRect(Offset.zero & size, Paint()..shader = glass);
    } else {
      for (final (center, half) in [(_pillCenter, pillHalf), (chipCenter, chipHalf)]) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: center, width: half.width * 2, height: half.height * 2),
            Radius.circular(half.height),
          ),
          Paint()..color = const Color(0xFF16171C),
        );
      }
    }

    if (f.press > 0) {
      canvas.drawCircle(
        _pillCenter,
        9 + 5 * f.press,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = Colors.white.withValues(alpha: 0.35 * f.press),
      );
    }

    if (f.bubbles > 0 && f.bubbles < 1) {
      final fade = math.sin(math.pi * f.bubbles);
      for (final (dx, dy, r) in const [(86.0, -52.0, 4.0), (78.0, -38.0, 2.6), (94.0, -36.0, 2.2)]) {
        final c = _pillCenter + Offset(dx + 6 * f.bubbles, dy - 22 * f.bubbles);
        canvas
          ..drawCircle(c, r, Paint()..color = const Color(0xFF6E73C8).withValues(alpha: 0.35 * fade))
          ..drawCircle(c - Offset(r / 3, r / 3), r / 3, Paint()..color = Colors.white.withValues(alpha: 0.8 * fade));
      }
    }
  }

  @override
  bool shouldRepaint(_GlassPainter old) => true;
}
