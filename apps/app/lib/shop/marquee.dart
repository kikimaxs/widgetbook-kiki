import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// A line of [messages] that runs on, for the top of a shop.
///
/// It can be paused with its button, waits while the pointer is on it, and stands still, wrapped over as many lines as
/// it needs, when the reader asked for less motion.
class Marquee extends StatefulWidget {
  const Marquee({super.key, required this.messages, this.pointsPerSecond = 45});

  final List<String> messages;
  final double pointsPerSecond;

  @override
  State<Marquee> createState() => _MarqueeState();
}

class _MarqueeState extends State<Marquee> with SingleTickerProviderStateMixin {
  static const _gap = '     •     ';
  late final Ticker _ticker;
  final _travelled = ValueNotifier<double>(0);
  Duration _last = Duration.zero;
  bool _paused = false;
  bool _hovered = false;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) {
      _travelled.value += (elapsed - _last).inMicroseconds / 1e6 * widget.pointsPerSecond;
      _last = elapsed;
    });
  }

  void _run() {
    final run = !_paused && !_hovered && !MediaQuery.disableAnimationsOf(context);
    if (run && !_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    } else if (!run && _ticker.isActive) {
      _ticker.stop();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _travelled.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _run();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final style = theme.textTheme.labelLarge!.copyWith(color: colors.onPrimary);
    final all = widget.messages.join(_gap);
    final still = MediaQuery.disableAnimationsOf(context);
    return Material(
      color: colors.primary,
      child: still
          ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Text(all, style: style),
            )
          : Row(
              children: [
                Expanded(
                  child: MouseRegion(
                    onEnter: (_) => setState(() => _hovered = true),
                    onExit: (_) => setState(() => _hovered = false),
                    child: Semantics(
                      label: widget.messages.join('. '),
                      child: ExcludeSemantics(child: _band('$all$_gap', style)),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: _paused ? 'Play the offers' : 'Pause the offers',
                  color: colors.onPrimary,
                  onPressed: () => setState(() => _paused = !_paused),
                  icon: Icon(_paused ? Icons.play_arrow_rounded : Icons.pause_rounded),
                ),
              ],
            ),
    );
  }

  Widget _band(String line, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: line, style: style),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final size = painter.size;
    painter.dispose();
    return SizedBox(
      height: size.height + 16,
      child: ClipRect(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final copies = (constraints.maxWidth / size.width).ceil() + 1;
            return ValueListenableBuilder(
              valueListenable: _travelled,
              builder: (context, travelled, _) => Stack(
                children: [
                  for (var i = 0; i < copies; i++)
                    Positioned(
                      left: i * size.width - travelled % size.width,
                      top: 8,
                      child: Text(line, style: style, maxLines: 1, softWrap: false),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
