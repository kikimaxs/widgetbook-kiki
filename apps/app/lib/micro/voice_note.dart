import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'glass.dart';

class VoiceNote extends StatefulWidget {
  const VoiceNote({super.key});

  @override
  State<VoiceNote> createState() => _VoiceNoteState();
}

class _VoiceNoteState extends State<VoiceNote> with TickerProviderStateMixin, Finishing {
  static const _seconds = 2.4;

  late final _listen = controllerOf(this, (_seconds * 1000).round())
    ..addStatusListener((status) {
      if (status == AnimationStatus.completed) finish.forward();
    });

  @override
  void dispose() {
    _listen.dispose();
    super.dispose();
  }

  void _tap() {
    if (finish.isCompleted) {
      finish.reset();
      _listen.reset();
    } else if (!finishing && !_listen.isAnimating) {
      _listen.forward();
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([_listen, finish]),
        builder: (context, _) {
          const crimson = Color(0xFF8E1C38);
          const pink = Color(0xFFD9647C);
          final t = _listen.value * _seconds;
          final live = _listen.isAnimating ? span(t, 0, 0.2) * (1 - span(t, 2.0, 2.3)) : 0.0;
          final f = finishFrame;
          final width = lerp(292, 178, f.shrink);
          final pill = pillRect(width);
          final content = 1 - f.fade;
          final (from, to) = f.sweep(pill);
          final loud = live * (0.6 + 0.4 * math.sin(t * 9).abs());
          final drift = 14 * math.sin(t * 3.3);

          return GlassStage(
            glass: Glass(
              pill: pill,
              blobs: [
                if (loud > 0)
                  Rect.fromCenter(
                    center: pillCenter + Offset(drift, 0),
                    width: 70,
                    height: pillHeight - 8 + 18 * loud,
                  ),
              ],
              smooth: 16,
              color: crimson,
              fillFrom: from,
              fillTo: to,
            ),
            children: [
              if (content > 0) ...[
                at(
                  Offset(pill.left + 36, pillCenter.dy),
                  Container(
                    width: 11,
                    height: 11,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: pink.withValues(alpha: content),
                      boxShadow: [BoxShadow(color: pink.withValues(alpha: 0.7 * content), blurRadius: 8 + 6 * loud)],
                    ),
                  ),
                ),
                at(
                  pillCenter - const Offset(6, 0),
                  SizedBox(
                    width: 112,
                    height: 34,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        for (var i = 0; i < 15; i++)
                          Container(
                            width: 3.5,
                            height: 8 +
                                18 *
                                    live *
                                    math.sin(i * 0.9 - t * 11).abs() *
                                    math.exp(-math.pow((i - 7 - drift / 6) / 4.5, 2)),
                            decoration: BoxDecoration(
                              color: pink.withValues(alpha: content),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                at(
                  Offset(pill.right - 42, pillCenter.dy),
                  glassText('0:0${t.floor()}', 14, const Color(0xFFD8D9E0), opacity: content),
                ),
              ],
              if (live > 0)
                at(pillCenter - const Offset(0, 64), glassText('Listening', 13, const Color(0xFFC05A70), opacity: live)),
              if (finishing) ...f.result('Sent · 0:02', const Color(0xFFB8606A), width),
              hotArea('voice', pill, _tap),
            ],
          );
        },
      );
}
