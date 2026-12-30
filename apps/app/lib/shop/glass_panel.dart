import 'dart:ui';

import 'package:flutter/material.dart';

/// A pane of frosted glass to lay over a picture: the picture stays visible, blurred, behind the text on it.
///
/// The fill is kept thick enough for dark text to stay readable on a dark picture.
class GlassPanel extends StatelessWidget {
  const GlassPanel({super.key, required this.child, this.blur = 14, this.radius = 16});

  final Widget child;
  final double blur;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surfaceContainerLowest;
    // High contrast asks for a solid pane.
    final solid = MediaQuery.highContrastOf(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: surface.withValues(alpha: 0.75)),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                surface.withValues(alpha: solid ? 1 : 0.82),
                surface.withValues(alpha: solid ? 1 : 0.64),
              ],
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
