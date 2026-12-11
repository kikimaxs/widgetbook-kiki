import 'dart:ui' as ui;

import 'package:flutter/material.dart';

class AuroraScene extends StatefulWidget {
  const AuroraScene({super.key, required this.time, this.pulse = 0, this.alarm = 0, this.burst = 0});

  final double time;
  final double pulse;
  final double alarm;
  final double burst;

  @override
  State<AuroraScene> createState() => _AuroraSceneState();
}

class _AuroraSceneState extends State<AuroraScene> {
  static final Future<ui.FragmentProgram> _program = ui.FragmentProgram.fromAsset('shaders/aurora.frag');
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
  Widget build(BuildContext context) => CustomPaint(painter: _ScenePainter(widget, _shader), size: Size.infinite);
}

class _ScenePainter extends CustomPainter {
  const _ScenePainter(this.scene, this.shader);

  final AuroraScene scene;
  final ui.FragmentShader? shader;

  @override
  void paint(Canvas canvas, Size size) {
    final program = shader;
    if (program == null) {
      canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFF0D1B2A));
      return;
    }
    final values = [size.width, size.height, scene.time, scene.pulse, scene.alarm, scene.burst];
    for (var i = 0; i < values.length; i++) {
      program.setFloat(i, values[i]);
    }
    canvas.drawRect(Offset.zero & size, Paint()..shader = program);
  }

  @override
  bool shouldRepaint(_ScenePainter old) => true;
}
