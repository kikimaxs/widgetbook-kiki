import 'package:flutter/material.dart';

import 'glass.dart';

class ShareBloom extends StatefulWidget {
  const ShareBloom({super.key});

  @override
  State<ShareBloom> createState() => _ShareBloomState();
}

class _ShareBloomState extends State<ShareBloom> with TickerProviderStateMixin, Finishing {
  static const _targets = [
    ('share-link', Icons.link_rounded, Offset(-121, -77)),
    ('share-mail', Icons.mail_outline_rounded, Offset(-43, -106)),
    ('share-send', Icons.send_outlined, Offset(42, -106)),
    ('share-chat', Icons.chat_bubble_outline_rounded, Offset(122, -79)),
  ];

  late final _bloom = controllerOf(this, 450);

  @override
  void dispose() {
    _bloom.dispose();
    super.dispose();
  }

  void _toggle() {
    if (finish.isCompleted) {
      finish.reset();
    } else if (!finishing) {
      _bloom.status.isForwardOrCompleted ? _bloom.reverse() : _bloom.forward();
    }
  }

  void _send() {
    if (finishing) return;
    _bloom.reverse().whenComplete(() {
      if (mounted) finish.forward();
    });
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([_bloom, finish]),
        builder: (context, _) {
          const blue = Color(0xFF265C8C);
          final open = Curves.easeInOutCubic.transform(_bloom.value);
          final f = finishFrame;
          final base = finishing ? 150.0 : lerp(180, 150, open);
          final width = lerp(base, 176, f.shrink);
          final pill = pillRect(width, 64);
          final content = 1 - f.fade;
          final (from, to) = f.sweep(pill);
          final spots = [for (final (_, _, offset) in _targets) pillCenter + offset * open];

          return GlassStage(
            glass: Glass(
              pill: pill,
              blobs: [
                if (open > 0)
                  for (final spot in spots) Rect.fromCircle(center: spot, radius: lerp(14, 22, open)),
              ],
              raised: true,
              smooth: 0.5 + 30 * span(open, 0, 0.3),
              color: blue,
              fillFrom: from,
              fillTo: to,
            ),
            children: [
              if (content > 0) ...[
                at(
                  pillCenter - const Offset(32, 0),
                  glassIcon(
                    open > 0.5 ? Icons.close_rounded : Icons.ios_share_rounded,
                    color: const Color(0xFFD8D9E0),
                    opacity: content,
                  ),
                ),
                at(
                  pillCenter + const Offset(13, 0),
                  glassText(open > 0.5 ? 'Close' : 'Share', 15.5, Colors.white, opacity: content),
                ),
              ],
              if (open > 0)
                for (var i = 0; i < _targets.length; i++)
                  at(spots[i], glassIcon(_targets[i].$2, opacity: span(open, 0.5, 1))),
              if (finishing) ...f.result('Air sent', const Color(0xFF7DB4DE), width),
              hotArea('share', pill, _toggle),
              if (open > 0)
                for (var i = 0; i < _targets.length; i++)
                  hotArea(_targets[i].$1, Rect.fromCircle(center: spots[i], radius: 22), _send),
            ],
          );
        },
      );
}
