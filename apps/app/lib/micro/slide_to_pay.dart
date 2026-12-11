import 'package:flutter/material.dart';

import 'glass.dart';

class SlideToPay extends StatefulWidget {
  const SlideToPay({super.key, this.amount = '\$48'});

  final String amount;

  @override
  State<SlideToPay> createState() => _SlideToPayState();
}

class _SlideToPayState extends State<SlideToPay> with TickerProviderStateMixin, Finishing {
  static const _width = 292.0;
  static const _track = _width - 66;

  late final _slide = controllerOf(this, 300);
  bool _dragging = false;

  @override
  void dispose() {
    _slide.dispose();
    super.dispose();
  }

  void _end() {
    setState(() => _dragging = false);
    if (_slide.value >= 0.9) {
      _slide.animateTo(1, duration: const Duration(milliseconds: 120)).whenComplete(() {
        if (mounted) finish.forward();
      });
    } else {
      _slide.animateBack(0, curve: Curves.easeOutBack);
    }
  }

  void _reset() {
    finish.reset();
    _slide.reset();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([_slide, finish]),
        builder: (context, _) {
          const green = Color(0xFF245A45);
          final p = _slide.value.clamp(0.0, 1.0);
          final f = finishFrame;
          final width = lerp(_width, 168, f.shrink);
          final pill = pillRect(width);
          final knob = Offset(pillCenter.dx - _width / 2 + 33 + _track * p, pillCenter.dy);
          final content = 1 - f.fade;
          final near = span(p, 0.55, 0.75);

          return GlassStage(
            glass: Glass(
              pill: pill,
              blobs: [if (!finishing && (p > 0 || _dragging)) Rect.fromCircle(center: knob, radius: 35.5)],
              smooth: 16,
              color: green,
              fillFrom: p == 0 ? 0 : pill.left - 50,
              fillTo: p == 0 ? 0 : (finishing || p > 0.97 ? pill.right + 50 : knob.dx + 22),
            ),
            children: [
              if (content > 0) ...[
                at(
                  Offset(pill.right - 33, pillCenter.dy),
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withValues(alpha: 0.10 * (1 - p) * content)),
                    ),
                  ),
                ),
                at(
                  pillCenter + const Offset(18, 0),
                  glassText(
                    'Slide to pay · ${widget.amount}',
                    15,
                    const Color(0xFF9EA0AC),
                    opacity: (1 - span(p, 0.1, 0.4)) * content,
                  ),
                ),
                if (near > 0)
                  at(
                    pillCenter - const Offset(30, 0),
                    glassText('Release to confirm', 15, const Color(0xFFCDE8DC), opacity: near * content),
                  ),
                at(
                  knob,
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF181A20).withValues(alpha: content),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.22 * content)),
                      boxShadow: [BoxShadow(color: Color.fromRGBO(0, 0, 0, 0.45 * content), blurRadius: 10)],
                    ),
                    child: glassIcon(Icons.arrow_forward_rounded, opacity: content),
                  ),
                ),
              ],
              if (finishing) ...f.result('Paid · ${widget.amount}', const Color(0xFF6FB89B), width),
              if (finish.isCompleted)
                hotArea('done', pill, _reset)
              else if (!finishing)
                Positioned.fromRect(
                  key: slot('knob'),
                  rect: Rect.fromCircle(center: knob, radius: 30),
                  child: MouseRegion(
                    cursor: SystemMouseCursors.grab,
                    child: GestureDetector(
                      key: const ValueKey('knob'),
                      behavior: HitTestBehavior.opaque,
                      onHorizontalDragStart: (_) => setState(() => _dragging = true),
                      onHorizontalDragUpdate: (d) => _slide.value += d.delta.dx / _track,
                      onHorizontalDragEnd: (_) => _end(),
                      onHorizontalDragCancel: _end,
                    ),
                  ),
                ),
            ],
          );
        },
      );
}
