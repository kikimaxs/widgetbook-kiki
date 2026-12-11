import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'glass.dart';

const _chipRise = 107.0;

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
        press: math.sin(math.pi * span(t, 0, 0.35)),
        chipLift: span(t, 0.08, 0.65, Curves.easeInOutCubic),
        chipContent: span(t, 0.24, 0.45),
        hint: span(t, 0.55, 0.68) * (1 - span(t, 1.5, 1.8)),
        shine: span(t, 0.75, 1.1),
        linkOpacity: 1 - span(t, 0.82, 1.0),
        fill: span(t, 1.05, 1.35, Curves.easeInOut),
        iconSlide: span(t, 1.15, 1.45, Curves.easeInOut),
        check: span(t, 1.52, 1.72),
        pillWidth: ui.lerpDouble(292, 156, span(t, 1.8, 2.05, Curves.easeOutCubic))!,
        copied: span(t, 1.95, 2.1),
        bubbles: span(t, 2.05, 2.95),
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
  late final _controller = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: (LiquidCopyFrame.duration * 1000).round()),
  );
  bool _failed = false;

  @override
  void dispose() {
    _controller.dispose();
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
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: _controller,
        builder: (context, _) => _frame(LiquidCopyFrame.at(_controller.value * LiquidCopyFrame.duration)),
      );

  Widget _frame(LiquidCopyFrame f) {
    final chipCenter = pillCenter - Offset(0, _chipRise * f.chipLift);
    final pill = pillRect(f.pillWidth, pillHeight - 3 * f.press);
    final chip = Rect.fromCenter(
      center: chipCenter,
      width: lerp(116, 160, f.chipLift),
      height: lerp(34, 46, f.chipLift),
    );
    final glass = Glass(
      pill: pill,
      blobs: [chip],
      raised: true,
      color: const Color(0xFF4143A9),
      fillFrom: f.fill == 0 ? 0 : lerp(pill.right + 30, pill.left - 30, f.fill),
      fillTo: f.fill == 0 ? 0 : pill.right + 60,
      smooth: 0.5 + 38 * span(f.chipLift, 0, 0.2),
      shine: f.shine,
      glow: math.sin(math.pi * span(f.chipLift, 0.1, 1)),
    );
    final pillLeft = pillCenter.dx - f.pillWidth / 2;
    final iconX = ui.lerpDouble(pillLeft + 31, pillCenter.dx, f.iconSlide)!;

    return GlassStage(
      glass: glass,
      children: [
        if (f.press > 0)
          at(
            pillCenter,
            Container(
              width: 18 + 10 * f.press,
              height: 18 + 10 * f.press,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: 0.35 * f.press), width: 1.5),
              ),
            ),
          ),
        if (f.linkOpacity > 0) ...[
          at(
            Offset(pillLeft + 65, pillCenter.dy),
            Container(width: 1, height: 34, color: Colors.white.withValues(alpha: 0.08 * f.linkOpacity)),
          ),
          at(pillCenter + const Offset(22, 0), _text(widget.link, 16, Colors.white, f.linkOpacity)),
        ],
        if (f.copied == 0) ...[
          at(
            Offset(iconX, pillCenter.dy),
            Transform.flip(flipX: true, child: _icon(Icons.filter_none_rounded, const Color(0xFFC9CBD6), 1 - f.check)),
          ),
          if (f.check > 0) at(pillCenter, _icon(_resultIcon, Colors.white, f.check)),
        ],
        if (f.copied > 0)
          at(
            pillCenter,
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
          at(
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
          at(chipCenter - const Offset(0, 42), _text('Clipboard ready', 13, const Color(0xFFA5A8EE), f.hint)),
        Bubbles(origin: pillCenter + const Offset(78, -48), progress: f.bubbles, color: const Color(0xFF6E73C8)),
        Positioned.fill(
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: _tap),
          ),
        ),
      ],
    );
  }

  IconData get _resultIcon => _failed ? Icons.close_rounded : Icons.check_rounded;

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
