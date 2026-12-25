import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'slingshot_motion.dart' show span;

/// Changes its child when [id] changes: the old one leaves upwards and the new one comes from below, both out of focus
/// on the way. With a [gap] the old one is mostly gone before the new one shows.
class Swap extends StatelessWidget {
  const Swap({super.key, required this.id, required this.child, this.gap = 0, this.alignment = Alignment.center});

  final Object id;
  final Widget child;
  final double gap;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 160),
        layoutBuilder: (current, previous) => Stack(alignment: alignment, children: [...previous, ?current]),
        transitionBuilder: (child, animation) => AnimatedBuilder(
          animation: animation,
          child: child,
          builder: (context, child) {
            final away = 1 - animation.value;
            final leaving = child!.key != ValueKey(id);
            return Transform.translate(
              offset: Offset(0, (leaving ? -7 : 7) * away),
              child: Opacity(
                opacity: span(animation.value, gap, 1),
                child: ImageFiltered(
                  enabled: away > 0,
                  imageFilter: ui.ImageFilter.blur(sigmaX: 2.5 * away, sigmaY: 2.5 * away, tileMode: TileMode.decal),
                  child: child,
                ),
              ),
            );
          },
        ),
        child: KeyedSubtree(key: ValueKey(id), child: child),
      );
}

/// The label of a button, with a spinner while [waiting].
class SwapLabel extends StatelessWidget {
  const SwapLabel(this.label, {super.key, required this.style, this.waiting = false, this.gap = 0});

  final String label;
  final TextStyle style;
  final bool waiting;
  final double gap;

  @override
  Widget build(BuildContext context) => Swap(
        id: label,
        gap: gap,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (waiting) ...[
              SizedBox.square(dimension: 9, child: CircularProgressIndicator(strokeWidth: 1.3, color: style.color)),
              const SizedBox(width: 6),
            ],
            Text(label, style: style),
          ],
        ),
      );
}

/// Something to press with a pointer or the keyboard. The builder is told when it is hovered or focused.
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.onTap, required this.builder});

  final VoidCallback onTap;
  final Widget Function(bool lit) builder;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  var _lit = false;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        child: FocusableActionDetector(
          mouseCursor: SystemMouseCursors.click,
          onShowHoverHighlight: (on) => setState(() => _lit = on),
          onShowFocusHighlight: (on) => setState(() => _lit = on),
          actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => widget.onTap())},
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTap,
            child: widget.builder(_lit),
          ),
        ),
      );
}

/// A first name to greet someone with, taken from their email address.
String nameFrom(String email, {required String fallback}) {
  final first = email.trim().split(RegExp(r'[@._+-]')).first;
  return first.isEmpty ? fallback : first[0].toUpperCase() + first.substring(1);
}

Paint fill(int color) => Paint()..color = Color(color);

Paint stroke(int color, double width) => Paint()
  ..color = Color(color)
  ..style = PaintingStyle.stroke
  ..strokeWidth = width;

void shade(Canvas canvas, Size size, List<Color> colors, [List<double>? stops]) {
  final rect = Offset.zero & size;
  canvas.drawRect(
    rect,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: colors,
        stops: stops,
      ).createShader(rect),
  );
}
