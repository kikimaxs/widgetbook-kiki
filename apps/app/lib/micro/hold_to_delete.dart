import 'package:flutter/material.dart';

import 'glass.dart';

class HoldToDelete extends StatefulWidget {
  const HoldToDelete({super.key});

  @override
  State<HoldToDelete> createState() => _HoldToDeleteState();
}

class _HoldToDeleteState extends State<HoldToDelete> with TickerProviderStateMixin, Finishing {
  late final _hold = controllerOf(this, 1200)
    ..addStatusListener((status) {
      if (status == AnimationStatus.completed) finish.forward();
    });

  @override
  void dispose() {
    _hold.dispose();
    super.dispose();
  }

  void _down() {
    if (finish.isCompleted) {
      finish.reset();
      _hold.reset();
    } else if (!finishing) {
      _hold.forward();
    }
  }

  void _up() {
    if (!finishing && !_hold.isCompleted) _hold.reverse();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([_hold, finish]),
        builder: (context, _) {
          const red = Color(0xFF6E2124);
          final held = _hold.value;
          final f = finishFrame;
          final width = lerp(292, 168, f.shrink);
          final pill = pillRect(width);
          final front = lerp(pill.left, pill.right, held);
          final moving = held > 0 && !finishing;
          final content = 1 - f.fade;

          return GlassStage(
            glass: Glass(
              pill: pill,
              blobs: [if (moving && held < 0.97) Rect.fromCircle(center: Offset(front - 4, pillCenter.dy), radius: 36)],
              smooth: 18,
              color: red,
              fillFrom: held == 0 ? 0 : pill.left - 50,
              fillTo: held == 0 ? 0 : (finishing ? pill.right + 50 : front),
              line: moving ? 0.8 : 0,
            ),
            children: [
              if (content > 0) ...[
                at(
                  Offset(pill.left + 36, pillCenter.dy),
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withValues(alpha: (moving ? 0.5 : 0) * content)),
                    ),
                    child: glassIcon(Icons.delete_outline_rounded, color: const Color(0xFFD8D9E0), opacity: content),
                  ),
                ),
                at(
                  pillCenter + const Offset(22, 0),
                  glassText(
                    'Hold to delete',
                    15,
                    Color.lerp(const Color(0xFF9EA0AC), Colors.white, held)!,
                    opacity: content,
                  ),
                ),
              ],
              if (moving)
                at(
                  Offset(front, pillCenter.dy - 57),
                  glassText('${(held * 100).round()}%', 13, const Color(0xFF8E909C)),
                ),
              if (finishing) ...f.result('Deleted', const Color(0xFFB8606A), width),
              Positioned.fromRect(
                key: slot('hold'),
                rect: pill.inflate(6),
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: Listener(
                    key: const ValueKey('hold'),
                    behavior: HitTestBehavior.opaque,
                    onPointerDown: (_) => _down(),
                    onPointerUp: (_) => _up(),
                    onPointerCancel: (_) => _up(),
                  ),
                ),
              ),
            ],
          );
        },
      );
}
