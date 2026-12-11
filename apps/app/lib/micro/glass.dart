import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

const stageSize = Size(360, 260);
const pillCenter = Offset(180, 180);
const pillHeight = 66.0;

double span(double t, double from, double to, [Curve curve = Curves.linear]) =>
    curve.transform(((t - from) / (to - from)).clamp(0.0, 1.0));

double lerp(double a, double b, double t) => a + (b - a) * t;

Rect pillRect(double width, [double height = pillHeight]) =>
    Rect.fromCenter(center: pillCenter, width: width, height: height);

class Glass {
  const Glass({
    required this.pill,
    this.blobs = const [],
    this.raised = false,
    this.color = const Color(0xFF3F40A8),
    this.fillFrom = 0,
    this.fillTo = 0,
    this.tint = 1,
    this.line = 0,
    this.smooth = 1,
    this.shine = 0,
    this.glow = 0,
  });

  final Rect pill;
  final List<Rect> blobs;
  final bool raised;
  final Color color;
  final double fillFrom;
  final double fillTo;
  final double tint;
  final double line;
  final double smooth;
  final double shine;
  final double glow;

  List<double> get uniforms => [
        for (final r in [pill, for (var i = 0; i < 4; i++) i < blobs.length ? blobs[i] : Rect.zero]) ...[
          r.center.dx,
          r.center.dy,
          r.width / 2,
          r.height / 2,
        ],
        color.r, color.g, color.b,
        fillFrom, fillTo, tint, line,
        raised ? 1 : 0, math.max(smooth, 0.5), shine, glow,
      ];
}

class GlassStage extends StatefulWidget {
  const GlassStage({super.key, required this.glass, required this.children});

  final Glass glass;
  final List<Widget> children;

  @override
  State<GlassStage> createState() => _GlassStageState();
}

class _GlassStageState extends State<GlassStage> {
  static final Future<ui.FragmentProgram> _program = ui.FragmentProgram.fromAsset('shaders/glass.frag');
  ui.FragmentShader? _shader;

  @override
  void initState() {
    super.initState();
    _program.then((program) {
      if (mounted) setState(() => _shader = program.fragmentShader());
    });
  }

  @override
  void dispose() {
    _shader?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox.fromSize(
          size: stageSize,
          child: Stack(
            children: [
              Positioned.fill(child: CustomPaint(painter: _GlassPainter(widget.glass, _shader))),
              ...widget.children,
            ],
          ),
        ),
      );
}

class _GlassPainter extends CustomPainter {
  const _GlassPainter(this.glass, this.shader);

  final Glass glass;
  final ui.FragmentShader? shader;

  @override
  void paint(Canvas canvas, Size size) {
    final program = shader;
    if (program == null) {
      for (final r in [glass.pill, ...glass.blobs]) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(r, Radius.circular(r.shortestSide / 2)),
          Paint()..color = const Color(0xFF16171C),
        );
      }
      return;
    }
    final values = glass.uniforms;
    for (var i = 0; i < values.length; i++) {
      program.setFloat(i, values[i]);
    }
    canvas.drawRect(Offset.zero & size, Paint()..shader = program);
  }

  @override
  bool shouldRepaint(_GlassPainter old) => true;
}

Widget at(Offset center, Widget child) => Positioned(
      left: center.dx,
      top: center.dy,
      child: IgnorePointer(child: FractionalTranslation(translation: const Offset(-0.5, -0.5), child: child)),
    );

Key slot(String name) => ValueKey('slot-$name');

Widget hotArea(String name, Rect rect, VoidCallback onTap) => Positioned.fromRect(
      key: slot(name),
      rect: rect,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(key: ValueKey(name), behavior: HitTestBehavior.opaque, onTap: onTap),
      ),
    );

Widget glassText(String value, double size, Color color, {double opacity = 1, FontWeight weight = FontWeight.w400}) =>
    ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 220),
      child: Text(
        value,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: size,
          fontWeight: weight,
          color: color.withValues(alpha: color.a * opacity),
          decoration: TextDecoration.none,
        ),
      ),
    );

Widget glassIcon(IconData icon, {double size = 20, Color color = Colors.white, double opacity = 1}) =>
    Icon(icon, size: size, color: color.withValues(alpha: color.a * opacity));

class FinishFrame {
  const FinishFrame._(this.fill, this.fade, this.check, this.shrink, this.label, this.bubbles);

  factory FinishFrame.at(double t) => FinishFrame._(
        span(t, 0, 0.28, Curves.easeInOut),
        span(t, 0, 0.15),
        span(t, 0.24, 0.4),
        span(t, 0.4, 0.65, Curves.easeOutCubic),
        span(t, 0.55, 0.7),
        span(t, 0.7, duration),
      );

  static const duration = 1.7;

  final double fill;
  final double fade;
  final double check;
  final double shrink;
  final double label;
  final double bubbles;

  (double, double) sweep(Rect pill) =>
      fill == 0 ? (0, 0) : (lerp(pill.right + 30, pill.left - 30, fill), pill.right + 60);

  List<Widget> result(String text, Color bubbleColor, double width) => [
        if (check > 0 && label == 0) at(pillCenter, glassIcon(Icons.check_rounded, opacity: check)),
        if (label > 0)
          at(
            pillCenter,
            Opacity(
              opacity: label,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  glassIcon(Icons.check_rounded),
                  const SizedBox(width: 6),
                  glassText(text, 16, Colors.white, weight: FontWeight.w600),
                ],
              ),
            ),
          ),
        Bubbles(origin: pillCenter + Offset(width / 2, -48), progress: bubbles, color: bubbleColor),
      ];
}

mixin Finishing<T extends StatefulWidget> on State<T>, TickerProviderStateMixin<T> {
  late final finish = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: (FinishFrame.duration * 1000).round()),
  );

  FinishFrame get finishFrame => FinishFrame.at(finish.value * FinishFrame.duration);

  bool get finishing => finish.isAnimating || finish.value > 0;

  @override
  void dispose() {
    finish.dispose();
    super.dispose();
  }
}

AnimationController controllerOf(TickerProvider vsync, int milliseconds) =>
    AnimationController(vsync: vsync, duration: Duration(milliseconds: milliseconds));

class Bubbles extends StatelessWidget {
  const Bubbles({super.key, required this.origin, required this.progress, required this.color});

  final Offset origin;
  final double progress;
  final Color color;

  @override
  Widget build(BuildContext context) =>
      Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _BubblePainter(origin, progress, color))));
}

class _BubblePainter extends CustomPainter {
  const _BubblePainter(this.origin, this.progress, this.color);

  final Offset origin;
  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final fade = math.sin(math.pi * progress);
    for (final (dx, dy, r) in const [(8.0, -4.0, 4.0), (0.0, 10.0, 2.6), (16.0, 12.0, 2.2)]) {
      final c = origin + Offset(dx + 6 * progress, dy - 22 * progress);
      canvas
        ..drawCircle(c, r, Paint()..color = color.withValues(alpha: 0.4 * fade))
        ..drawCircle(c - Offset(r / 3, r / 3), r / 3, Paint()..color = Colors.white.withValues(alpha: 0.8 * fade));
    }
  }

  @override
  bool shouldRepaint(_BubblePainter old) => old.progress != progress;
}
