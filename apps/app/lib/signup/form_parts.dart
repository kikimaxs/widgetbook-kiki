import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../login/login_parts.dart' show Pressable, fill, stroke;

const ink = Color(0xFF14121F);
const muted = Color(0xFF6B6878);
const faint = Color(0xFF9C99A9);
const violet = Color(0xFF6D59F0);
const line = Color(0xFFDFDDE8);
const leaf = Color(0xFF3EA456);
const leafInk = Color(0xFF2C8245);
const alarm = Color(0xFFC8374A);

const warmLine = LinearGradient(colors: [Color(0xFF6E5BF3), Color(0xFFE86DB4)]);

TextStyle words(double size, [Color color = ink, FontWeight weight = FontWeight.w400]) => TextStyle(
  fontSize: size,
  color: color,
  fontWeight: weight,
  height: 1.25,
  letterSpacing: size > 19 ? -0.024 * size : -0.004 * size,
);

Duration paced(BuildContext context, int milliseconds) =>
    MediaQuery.disableAnimationsOf(context) ? Duration.zero : Duration(milliseconds: milliseconds);

/// Grows from 0 to 1 when it appears, and follows [value] after that.
class Ease extends StatelessWidget {
  const Ease({
    super.key,
    this.value = 1,
    this.from = 0,
    this.milliseconds = 180,
    this.curve = Curves.easeOut,
    required this.builder,
    this.child,
  });

  final double value;
  final double from;
  final int milliseconds;
  final Curve curve;
  final Widget Function(double t, Widget? child) builder;
  final Widget? child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: from, end: value),
    duration: paced(context, milliseconds),
    curve: curve,
    builder: (context, t, child) => builder(t, child),
    child: child,
  );
}

/// A line of text that rolls like a counter: the old words leave through the top, the new ones come from below.
class RollText extends StatelessWidget {
  const RollText(this.text, {super.key, required this.style, this.alignment = Alignment.centerLeft});

  final String text;
  final TextStyle style;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: AnimatedSwitcher(
      duration: paced(context, 190),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      layoutBuilder: (current, previous) => Stack(alignment: alignment, children: [...previous, ?current]),
      transitionBuilder: (child, animation) => AnimatedBuilder(
        animation: animation,
        child: child,
        builder: (context, child) => FractionalTranslation(
          translation: Offset(0, (child!.key == ValueKey(text) ? 1 : -1) * (1 - animation.value)),
          child: child,
        ),
      ),
      child: Text(text, key: ValueKey(text), maxLines: 1, overflow: TextOverflow.ellipsis, style: style),
    ),
  );
}

/// Text whose letters rise into place one by one as they are typed.
class RisingLetters extends StatelessWidget {
  const RisingLetters(this.text, {super.key, required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final letters = text.characters.toList();
    return Semantics(
      label: text,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, letter) in letters.indexed)
            Ease(
              key: ValueKey((i, letter)),
              milliseconds: 150,
              builder: (t, child) => Opacity(
                opacity: t,
                child: Transform.translate(offset: Offset(0, 6 * (1 - t)), child: child),
              ),
              child: Text(letter, style: style),
            ),
        ],
      ),
    );
  }
}

/// A grey bar that waits for words. When they come it runs back to the left with the first letter on its end.
class Waiting extends StatelessWidget {
  const Waiting({super.key, required this.filled, required this.width, required this.thickness, required this.child});

  final bool filled;
  final double width;
  final double thickness;
  final Widget child;

  @override
  Widget build(BuildContext context) => Ease(
    value: filled ? 0 : 1,
    from: filled ? 0 : 1,
    milliseconds: 190,
    curve: Curves.easeInOut,
    builder: (t, child) => Stack(
      alignment: Alignment.centerLeft,
      clipBehavior: Clip.none,
      children: [
        if (t > 0)
          Opacity(
            opacity: math.min(1, t * 1.6),
            child: Container(
              width: width * t,
              height: thickness,
              decoration: BoxDecoration(color: const Color(0xFFEBEAEE), borderRadius: BorderRadius.circular(thickness / 2)),
            ),
          ),
        Transform.translate(offset: Offset(width * t, 0), child: child),
      ],
    ),
    child: child,
  );
}

/// A text field with its name inside, which moves up as soon as the field is in use.
class NamedField extends StatelessWidget {
  const NamedField({
    super.key,
    required this.name,
    required this.controller,
    required this.focus,
    this.prefix,
    this.trailing,
    this.obscure = false,
    this.keyboard,
    this.formatters,
    this.hints,
    this.onDone,
  });

  static const height = 55.0;

  final String name;
  final TextEditingController controller;
  final FocusNode focus;
  final String? prefix;
  final Widget? trailing;
  final bool obscure;
  final TextInputType? keyboard;
  final List<TextInputFormatter>? formatters;
  final Iterable<String>? hints;
  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([controller, focus]),
    builder: (context, _) {
      final active = focus.hasFocus;
      final raised = active || prefix != null || controller.text.isNotEmpty;
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: focus.requestFocus,
        child: AnimatedContainer(
          duration: paced(context, 130),
          height: height,
          decoration: BoxDecoration(
            color: active ? Colors.white : const Color(0x8CFAF9FD),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: active ? violet : line, width: active ? 1.8 : 1.1),
            boxShadow: [BoxShadow(color: violet.withValues(alpha: active ? 0.16 : 0), spreadRadius: 3.4)],
          ),
          child: Stack(
            children: [
              Ease(
                value: raised ? 1 : 0,
                from: raised ? 1 : 0,
                milliseconds: 130,
                builder: (t, child) => Align(
                  alignment: Alignment.topLeft,
                  child: Transform.translate(
                    offset: Offset(15, 16.5 - 8.3 * t),
                    child: Transform.scale(scale: 1 - 0.2 * t, alignment: Alignment.topLeft, child: child),
                  ),
                ),
                child: ExcludeSemantics(child: Text(name, style: words(15, active ? violet : faint))),
              ),
              Positioned(
                left: 15,
                right: trailing == null ? 15 : 46,
                top: 24,
                height: 24,
                child: Row(
                  children: [
                    if (prefix != null) Text(prefix!, style: words(15.5, faint)),
                    Expanded(
                      child: Semantics(
                        label: name,
                        child: TextField(
                          controller: controller,
                          focusNode: focus,
                          obscureText: obscure,
                          obscuringCharacter: '•',
                          keyboardType: keyboard,
                          inputFormatters: formatters,
                          autofillHints: hints,
                          autocorrect: false,
                          enableSuggestions: false,
                          onSubmitted: (_) => onDone?.call(),
                          onEditingComplete: () {},
                          cursorColor: violet,
                          cursorWidth: 1.6,
                          cursorHeight: 18,
                          style: words(15.5),
                          decoration: const InputDecoration.collapsed(hintText: ''),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (trailing != null)
                Align(
                  alignment: Alignment.centerRight,
                  child: Padding(padding: const EdgeInsets.only(right: 13), child: trailing),
                ),
            ],
          ),
        ),
      );
    },
  );
}

/// The two words above both forms, with a white thumb under the chosen one.
class SideSwitch extends StatelessWidget {
  const SideSwitch({super.key, required this.signUp, required this.onChanged});

  final bool signUp;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    height: 42,
    padding: const EdgeInsets.all(3.4),
    decoration: BoxDecoration(
      color: const Color(0xFFF1F0F6),
      borderRadius: BorderRadius.circular(13),
      border: Border.all(color: const Color(0xFFE6E4EE)),
    ),
    child: Stack(
      children: [
        AnimatedAlign(
          duration: paced(context, 130),
          curve: Curves.easeInOut,
          alignment: signUp ? Alignment.centerRight : Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: 0.5,
            heightFactor: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: const [
                  BoxShadow(color: Color(0x1F1B1440), blurRadius: 6, offset: Offset(0, 2)),
                  BoxShadow(color: Color(0x0F1B1440), blurRadius: 1, spreadRadius: 0.5),
                ],
              ),
            ),
          ),
        ),
        Row(
          children: [
            for (final (label, value) in const [('Log in', false), ('Sign up', true)])
              Expanded(
                child: Semantics(
                  selected: value == signUp,
                  child: Pressable(
                    key: ValueKey(value ? 'to-sign-up' : 'to-log-in'),
                    onTap: () => onChanged(value),
                    builder: (lit) => Center(
                      child: AnimatedDefaultTextStyle(
                        duration: paced(context, 130),
                        style: DefaultTextStyle.of(
                          context,
                        ).style.merge(words(14, value == signUp || lit ? ink : faint, FontWeight.w600)),
                        child: Text(label),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    ),
  );
}

enum Phase { idle, busy, done }

/// The wide violet button. Its words make way for a spinner, and a tick on green when all went well.
class MainButton extends StatelessWidget {
  const MainButton(
    this.label, {
    super.key,
    this.icon,
    this.phase = Phase.idle,
    this.radius = 14,
    this.size = 15.5,
    required this.onTap,
  });

  final String label;
  final IconData? icon;
  final Phase phase;
  final double radius;
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final done = phase == Phase.done;
    return Pressable(
      onTap: onTap,
      builder: (lit) => AnimatedContainer(
        duration: paced(context, 140),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: done
                ? const [Color(0xFF70D88A), Color(0xFF4CA85C)]
                : [Color.lerp(const Color(0xFF8A73FF), Colors.white, lit ? 0.08 : 0)!, const Color(0xFF7156EE)],
          ),
          boxShadow: [
            BoxShadow(
              color: (done ? leaf : const Color(0xFF6F55F0)).withValues(alpha: lit ? 0.42 : 0.32),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: Stack(
            children: [
              const Align(
                alignment: Alignment.topCenter,
                child: SizedBox(
                  height: 1,
                  width: double.infinity,
                  child: ColoredBox(color: Color(0x47FFFFFF)),
                ),
              ),
              Center(
                child: AnimatedSwitcher(
                  duration: paced(context, 130),
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: AnimatedBuilder(
                      animation: animation,
                      child: child,
                      builder: (context, child) => Transform.translate(
                        offset: Offset(0, (child!.key == ValueKey((phase, label)) ? 9 : -9) * (1 - animation.value)),
                        child: child,
                      ),
                    ),
                  ),
                  child: KeyedSubtree(
                    key: ValueKey((phase, label)),
                    child: switch (phase) {
                      Phase.busy => Semantics(
                        label: 'Working',
                        child: const Spinner(color: Colors.white, size: 15),
                      ),
                      Phase.done => Semantics(
                        label: 'Done',
                        child: Ease(
                          milliseconds: 240,
                          builder: (t, _) => CustomPaint(size: const Size.square(17), painter: TickPainter(t, Colors.white, 2.2)),
                        ),
                      ),
                      Phase.idle => FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(label, style: words(size, Colors.white, FontWeight.w600)),
                            if (icon != null) ...[const SizedBox(width: 7), Icon(icon, size: 17, color: Colors.white)],
                          ],
                        ),
                      ),
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A white button with a thin edge.
class QuietButton extends StatelessWidget {
  const QuietButton(this.label, {super.key, this.icon, this.radius = 12, this.size = 14, required this.onTap});

  final String label;
  final IconData? icon;
  final double radius;
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    builder: (lit) => AnimatedContainer(
      duration: paced(context, 120),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: lit ? const Color(0xFFFAF9FF) : Colors.white,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: lit ? const Color(0xFFC9C2F5) : const Color(0xFFE4E2EC)),
        boxShadow: const [BoxShadow(color: Color(0x0F1B1440), blurRadius: 5, offset: Offset(0, 2))],
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[Icon(icon, size: size + 2.5, color: ink), const SizedBox(width: 8)],
            Text(label, style: words(size, ink, FontWeight.w600)),
          ],
        ),
      ),
    ),
  );
}

/// Words to press.
class LinkWords extends StatelessWidget {
  const LinkWords(this.label, {super.key, this.size = 13.5, required this.onTap});

  final String label;
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    builder: (lit) => Text(
      label,
      style: words(
        size,
        violet,
        FontWeight.w600,
      ).copyWith(decoration: lit ? TextDecoration.underline : null, decorationColor: violet),
    ),
  );
}

/// Where someone is in the three steps.
class StepBars extends StatelessWidget {
  const StepBars({super.key, required this.step});

  static const names = ['Details', 'Verify', 'Photo'];

  final int step;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Step ${step + 1} of 3, ${names[step]}',
    excludeSemantics: true,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, name) in names.indexed) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: SizedBox(
                    width: double.infinity,
                    height: 4.6,
                    child: ColoredBox(
                      color: const Color(0xFFE1DFE9),
                      child: Ease(
                        value: i < step ? 1 : (i == step ? 0.42 : 0),
                        from: i == 0 && step == 0 ? 0.42 : 0,
                        milliseconds: 420,
                        curve: Curves.easeInOutCubic,
                        builder: (t, _) => FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: t,
                          child: const DecoratedBox(decoration: BoxDecoration(gradient: warmLine)),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 17,
                  child: Row(
                    children: [
                      Ease(
                        value: i < step ? 1 : 0,
                        milliseconds: 200,
                        curve: Curves.easeOutBack,
                        builder: (t, child) => SizedBox(
                          width: 20 * t.clamp(0.0, 1.0),
                          child: t <= 0
                              ? null
                              : OverflowBox(
                                  alignment: Alignment.centerLeft,
                                  minWidth: 0,
                                  maxWidth: 24,
                                  child: Transform.scale(scale: t, child: child),
                                ),
                        ),
                        child: const TickBadge(size: 15.5),
                      ),
                      AnimatedDefaultTextStyle(
                        duration: paced(context, 160),
                        style: DefaultTextStyle.of(context).style.merge(words(13, i <= step ? ink : faint, FontWeight.w600)),
                        child: Text(name),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    ),
  );
}

/// A white tick on a round background.
class TickBadge extends StatelessWidget {
  const TickBadge({super.key, required this.size, this.color = leaf});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    alignment: Alignment.center,
    child: CustomPaint(size: Size.square(size * 0.56), painter: TickPainter(1, Colors.white, size * 0.11)),
  );
}

class TickPainter extends CustomPainter {
  const TickPainter(this.t, this.color, this.width);

  final double t;
  final Color color;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * 0.12, size.height * 0.54)
      ..lineTo(size.width * 0.4, size.height * 0.8)
      ..lineTo(size.width * 0.9, size.height * 0.24);
    final metric = path.computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * t),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(TickPainter old) => old.t != t || old.color != color;
}

/// The violet seal with a wavy edge that a finished profile gets.
class SealPainter extends CustomPainter {
  const SealPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final path = Path();
    for (var i = 0; i <= 90; i++) {
      final angle = i / 90 * 2 * math.pi;
      final radius = size.width * (0.45 + 0.035 * math.cos(angle * 9));
      final point = centre + Offset(math.cos(angle), math.sin(angle)) * radius;
      i == 0 ? path.moveTo(point.dx, point.dy) : path.lineTo(point.dx, point.dy);
    }
    canvas
      ..drawPath(path, stroke(0xFFFFFFFF, size.width * 0.16)..strokeJoin = StrokeJoin.round)
      ..drawPath(path, fill(0xFF6F5BF2))
      ..save()
      ..translate(size.width * 0.29, size.height * 0.29);
    TickPainter(1, Colors.white, size.width * 0.085).paint(canvas, size * 0.42);
    canvas.restore();
  }

  @override
  bool shouldRepaint(SealPainter old) => false;
}

class Spinner extends StatefulWidget {
  const Spinner({super.key, required this.color, required this.size});

  final Color color;
  final double size;

  @override
  State<Spinner> createState() => _SpinnerState();
}

class _SpinnerState extends State<Spinner> with SingleTickerProviderStateMixin {
  late final _turn = AnimationController(vsync: this, duration: const Duration(milliseconds: 750))..repeat();

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RotationTransition(
    turns: _turn,
    child: CustomPaint(size: Size.square(widget.size), painter: _ArcPainter(widget.color)),
  );
}

class _ArcPainter extends CustomPainter {
  const _ArcPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(1);
    final brush = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawOval(rect, brush..color = color.withValues(alpha: 0.25))
      ..drawArc(rect, 0, 1.7, false, brush..color = color);
  }

  @override
  bool shouldRepaint(_ArcPainter old) => old.color != color;
}

/// A dashed circle, for a place that is still empty.
class DashedCirclePainter extends CustomPainter {
  const DashedCirclePainter(this.color, {this.dashes = 34, this.width = 1.5});

  final Color color;
  final int dashes;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final brush = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    final step = 2 * math.pi / dashes;
    for (var i = 0; i < dashes; i++) {
      canvas.drawArc((Offset.zero & size).deflate(width / 2), i * step, step * 0.55, false, brush);
    }
  }

  @override
  bool shouldRepaint(DashedCirclePainter old) => old.color != color;
}
