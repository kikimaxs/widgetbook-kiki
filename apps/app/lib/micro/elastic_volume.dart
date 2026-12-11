import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'glass.dart';

class ElasticVolume extends StatefulWidget {
  const ElasticVolume({super.key});

  @override
  State<ElasticVolume> createState() => _ElasticVolumeState();
}

class _ElasticVolumeState extends State<ElasticVolume> with TickerProviderStateMixin {
  static const _width = 272.0;

  late final _stretch = AnimationController.unbounded(vsync: this);
  late final _bubbles = controllerOf(this, 1000);
  double _position = 0.4;

  @override
  void dispose() {
    _stretch.dispose();
    _bubbles.dispose();
    super.dispose();
  }

  void _drag(DragUpdateDetails details) {
    final before = _position.clamp(0.0, 1.0);
    setState(() => _position += details.delta.dx / _width);
    final value = _position.clamp(0.0, 1.0);
    final over = (_position - value) * _width;
    _stretch.value = over.sign * 14 * (1 - math.exp(-over.abs() / 40));
    if (value == 1 && before < 1) _bubbles.forward(from: 0);
  }

  void _end([DragEndDetails? _]) {
    setState(() => _position = _position.clamp(0.0, 1.0));
    _stretch.animateTo(0, duration: const Duration(milliseconds: 350), curve: Curves.easeOutBack);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([_stretch, _bubbles]),
        builder: (context, _) {
          const blue = Color(0xFF1F409E);
          final value = _position.clamp(0.0, 1.0);
          final s = _stretch.value;
          final rest = pillRect(_width, 60);
          final pill = Rect.fromLTRB(
            rest.left + math.min(s, 0),
            rest.top + s.abs() * 0.12,
            rest.right + math.max(s, 0),
            rest.bottom - s.abs() * 0.12,
          );
          final front = lerp(pill.left, pill.right, value);
          final percent = (value * 100).round();
          final ink = percent == 0 ? const Color(0xFF9EA0AC) : Colors.white;
          final note = percent == 0 ? 'Muted' : (percent == 100 ? 'Max boost' : null);

          return GlassStage(
            glass: Glass(
              pill: pill,
              color: blue,
              fillFrom: value == 0 ? 0 : pill.left - 50,
              fillTo: value == 0 ? 0 : (value == 1 ? pill.right + 50 : front),
              line: value > 0 && value < 1 ? 0.9 : 0,
            ),
            children: [
              at(
                Offset(pill.left + 34, pillCenter.dy),
                glassIcon(percent == 0 ? Icons.volume_off_outlined : Icons.volume_up_outlined, color: ink),
              ),
              at(Offset(pill.left + 82, pillCenter.dy), glassText('Volume', 14.5, ink)),
              at(Offset(pill.right - 34, pillCenter.dy), glassText('$percent%', 14.5, Colors.white)),
              if (note != null)
                at(pillCenter - const Offset(0, 50), glassText(note, 13, const Color(0xFF7EA2F0))),
              Bubbles(origin: pillCenter + const Offset(_width / 2, -48), progress: _bubbles.value, color: const Color(0xFF7EA2F0)),
              Positioned.fromRect(
                key: slot('volume'),
                rect: rest.inflate(10),
                child: MouseRegion(
                  cursor: SystemMouseCursors.resizeLeftRight,
                  child: GestureDetector(
                    key: const ValueKey('volume'),
                    behavior: HitTestBehavior.opaque,
                    onHorizontalDragUpdate: _drag,
                    onHorizontalDragEnd: _end,
                    onHorizontalDragCancel: _end,
                  ),
                ),
              ),
            ],
          );
        },
      );
}
