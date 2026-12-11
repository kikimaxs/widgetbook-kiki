import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'glass.dart';

class ThemeSwitch extends StatefulWidget {
  const ThemeSwitch({super.key});

  @override
  State<ThemeSwitch> createState() => _ThemeSwitchState();
}

class _ThemeSwitchState extends State<ThemeSwitch> with TickerProviderStateMixin {
  late final _night = controllerOf(this, 550);

  @override
  void dispose() {
    _night.dispose();
    super.dispose();
  }

  void _toggle() => _night.status.isForwardOrCompleted ? _night.reverse() : _night.forward();

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: _night,
        builder: (context, _) {
          final v = Curves.easeInOutCubic.transform(_night.value);
          final tail = Curves.easeInCubic.transform(_night.value);
          final pill = pillRect(190, 80);
          final knob = Offset(lerp(pill.left + 40, pill.right - 40, v), pillCenter.dy);
          final trail = Offset(lerp(pill.left + 40, pill.right - 40, tail), pillCenter.dy);
          final moving = math.sin(math.pi * _night.value);
          final tone = Color.lerp(const Color(0xFFC9942E), const Color(0xFF5560C8), v)!;
          final ink = Color.lerp(const Color(0xFFF3DF8E), const Color(0xFFC3C9FF), v)!;
          final night = v >= 0.5;

          return GlassStage(
            glass: Glass(
              pill: pill,
              blobs: [if (moving > 0.01) Rect.fromCircle(center: trail, radius: 40 + 4 * moving)],
              smooth: 18,
              color: tone,
              tint: 0.16,
              fillFrom: knob.dx - 10,
              fillTo: knob.dx + 60,
            ),
            children: [
              at(
                knob,
                Container(
                  width: 62,
                  height: 62,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0x66101116),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
                    boxShadow: [BoxShadow(color: tone.withValues(alpha: 0.28), blurRadius: 18)],
                  ),
                  child: glassIcon(night ? Icons.dark_mode_rounded : Icons.wb_sunny_rounded, size: 30, color: ink),
                ),
              ),
              at(
                pillCenter + Offset(night ? -34 : 34, 0),
                glassText(night ? 'Lunar' : 'Solar', 15.5, ink, opacity: (2 * v - 1).abs(), weight: FontWeight.w600),
              ),
              hotArea('theme', pill, _toggle),
            ],
          );
        },
      );
}
