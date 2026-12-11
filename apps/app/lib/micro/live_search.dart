import 'package:flutter/material.dart';

import 'glass.dart';

class LiveSearch extends StatefulWidget {
  const LiveSearch({super.key});

  @override
  State<LiveSearch> createState() => _LiveSearchState();
}

class _LiveSearchState extends State<LiveSearch> with TickerProviderStateMixin, Finishing {
  static const _query = 'Liquid glass';
  static const _seconds = 3.0;

  late final _run = controllerOf(this, (_seconds * 1000).round())
    ..addStatusListener((status) {
      if (status == AnimationStatus.completed) finish.forward();
    });

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  void _tap() {
    if (finish.isCompleted) {
      finish.reset();
      _run.reset();
    } else if (!finishing && !_run.isAnimating) {
      _run.forward();
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([_run, finish]),
        builder: (context, _) {
          const teal = Color(0xFF276260);
          const mint = Color(0xFF5FD3C4);
          final t = _run.value * _seconds;
          final open = span(t, 0, 0.35, Curves.easeInOutCubic);
          final typed = (span(t, 0.4, 1.5) * _query.length).round();
          final lift = span(t, 1.55, 2.05, Curves.easeInOutCubic);
          final f = finishFrame;
          final width = finishing ? lerp(300, 158, f.shrink) : lerp(80, 300, open);
          final pill = pillRect(width);
          final content = 1 - f.fade;
          final (from, to) = f.sweep(pill);
          final chipCenter = pillCenter + Offset(65 * lift, -80 * lift);
          final icon = Offset(lerp(pillCenter.dx, pill.left + 31, open), pillCenter.dy);

          return GlassStage(
            glass: Glass(
              pill: pill,
              blobs: [
                if (lift > 0 && !finishing)
                  Rect.fromCenter(center: chipCenter, width: lerp(80, 122, lift), height: lerp(28, 40, lift)),
              ],
              raised: true,
              smooth: 0.5 + 34 * span(lift, 0, 0.2),
              glow: lift > 0 && lift < 1 ? 1 - (2 * lift - 1).abs() : 0,
              color: teal,
              fillFrom: from,
              fillTo: to,
            ),
            children: [
              if (content > 0) ...[
                at(icon, glassIcon(Icons.search_rounded, size: 22, opacity: content)),
                if (open == 1) ...[
                  Positioned(
                    left: pill.left + 62,
                    top: pillCenter.dy - 11,
                    height: 22,
                    child: IgnorePointer(
                      child: Row(
                        children: [
                          glassText(_query.substring(0, typed), 15.5, Colors.white, opacity: content),
                          if (_run.isAnimating && (t * 2.5).floor().isEven)
                            Container(width: 2, height: 19, color: mint),
                        ],
                      ),
                    ),
                  ),
                  at(
                    Offset(pill.right - 30, pillCenter.dy),
                    CircleAvatar(
                      radius: 10,
                      backgroundColor: Colors.white.withValues(alpha: 0.08 * content),
                      child: glassIcon(Icons.close_rounded, size: 13, opacity: 0.7 * content),
                    ),
                  ),
                ],
              ],
              if (lift > 0.4 && content > 0)
                at(
                  chipCenter,
                  Opacity(
                    opacity: span(lift, 0.4, 0.8) * content,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircleAvatar(radius: 3.5, backgroundColor: mint),
                        const SizedBox(width: 8),
                        glassText('3 matches', 13.5, const Color(0xFFE8E9EF)),
                      ],
                    ),
                  ),
                ),
              if (finishing) ...f.result('3 found', mint, width),
              hotArea('search', pill, _tap),
            ],
          );
        },
      );
}
