import 'package:flutter/material.dart';

import '../base/base_style.dart';

/// Shows [picture], and fades to [closer] while the pointer is over it or it has keyboard focus. A desktop effect.
class HoverSwap extends StatefulWidget {
  const HoverSwap({super.key, required this.picture, required this.closer, required this.label, this.onTap});

  final Widget picture;
  final Widget closer;
  final String label;
  final VoidCallback? onTap;

  @override
  State<HoverSwap> createState() => _HoverSwapState();
}

class _HoverSwapState extends State<HoverSwap> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final swapped = _hovered || _focused;
    return Semantics(
      button: widget.onTap != null,
      label: widget.label,
      child: InkWell(
        onTap: widget.onTap,
        onHover: (value) => setState(() => _hovered = value),
        onFocusChange: (value) => setState(() => _focused = value),
        borderRadius: BorderRadius.circular(16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              widget.picture,
              Positioned.fill(
                child: AnimatedOpacity(opacity: swapped ? 1 : 0, duration: motion(context, 220), child: widget.closer),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
