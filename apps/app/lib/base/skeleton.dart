import 'package:flutter/material.dart';

import 'base_style.dart';

enum LoadState { loading, ready, empty, failed }

/// Shows the outline of the content while it loads, then the content, a word that there is none, or a way to try again.
class SkeletonLoader extends StatelessWidget {
  const SkeletonLoader({
    super.key,
    required this.state,
    required this.skeleton,
    required this.builder,
    required this.emptyText,
    required this.failedText,
    required this.onRetry,
  });

  final LoadState state;

  /// Drawn with [Bone]s at the size of the content, so that nothing jumps when it arrives.
  final Widget skeleton;
  final WidgetBuilder builder;
  final String emptyText;
  final String failedText;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
        duration: motion(context, 220),
        layoutBuilder: (current, previous) =>
            Stack(alignment: Alignment.topCenter, children: [...previous, ?current]),
        child: KeyedSubtree(
          key: ValueKey(state),
          child: switch (state) {
            LoadState.loading => Semantics(
                label: 'Loading',
                liveRegion: true,
                child: ExcludeSemantics(child: Shimmer(child: skeleton)),
              ),
            LoadState.ready => Builder(builder: builder),
            LoadState.empty => _Message(icon: Icons.inbox_outlined, text: emptyText),
            LoadState.failed => _Message(icon: Icons.cloud_off_rounded, text: failedText, onRetry: onRetry),
          },
        ),
      );
}

/// Sends one band of light across all the [Bone]s below it. It stands still when the reader asked for less motion.
class Shimmer extends StatefulWidget {
  const Shimmer({super.key, required this.child});

  final Widget child;

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final _light = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _light.reset();
    } else if (!_light.isAnimating) {
      _light.repeat();
    }
  }

  @override
  void dispose() {
    _light.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _ShimmerScope(light: _light, area: context, child: widget.child);
}

/// Hands the light and the area it crosses to the bones, which paint their own part of it. What lies between them, such
/// as the white of a card, stays as it is.
class _ShimmerScope extends InheritedWidget {
  const _ShimmerScope({required this.light, required this.area, required super.child});

  final Animation<double> light;
  final BuildContext area;

  @override
  bool updateShouldNotify(_ShimmerScope old) => old.light != light || old.area != area;
}

/// One grey shape of a skeleton.
class Bone extends StatelessWidget {
  const Bone({super.key, this.width, required this.height, this.radius = 6});

  /// A line of text in [style]. It has the height of the real line, also when the reader made the letters larger.
  static Widget line(BuildContext context, TextStyle style, {required double width}) {
    final size = MediaQuery.textScalerOf(context).scale(style.fontSize!);
    return SizedBox(
      height: (size * (style.height ?? 1.2)).roundToDouble(),
      child: Align(alignment: AlignmentDirectional.centerStart, child: Bone(width: width, height: size * 0.72)),
    );
  }

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final scope = context.dependOnInheritedWidgetOfExactType<_ShimmerScope>();
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _BonePainter(
          bone: context,
          area: scope?.area,
          light: scope?.light,
          radius: radius,
          color: colors.surfaceContainerHigh,
          bright: Color.lerp(colors.surfaceContainerHigh, colors.surfaceContainerLowest, 0.65)!,
        ),
      ),
    );
  }
}

class _BonePainter extends CustomPainter {
  _BonePainter({
    required this.bone,
    required this.area,
    required this.light,
    required this.radius,
    required this.color,
    required this.bright,
  }) : super(repaint: light);

  final BuildContext bone;
  final BuildContext? area;
  final Animation<double>? light;
  final double radius;
  final Color color;
  final Color bright;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final light = this.light;
    if (light != null && light.isAnimating) {
      final whole = area!.findRenderObject()! as RenderBox;
      final left = (bone.findRenderObject()! as RenderBox).localToGlobal(Offset.zero, ancestor: whole).dx;
      // The band starts and ends outside the area, so that it does not jump when it begins again.
      final from = whole.size.width * (-1 + 2 * light.value) - left;
      paint.shader = LinearGradient(colors: [color, bright, color], stops: const [0.35, 0.5, 0.65])
          .createShader(Rect.fromLTWH(from, 0, whole.size.width, size.height));
    }
    canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)), paint);
  }

  @override
  bool shouldRepaint(_BonePainter old) =>
      old.light != light || old.radius != radius || old.color != color || old.bright != bright;
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text, this.onRetry});

  final IconData icon;
  final String text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 36, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(height: 12),
          Text(text, textAlign: TextAlign.center, style: theme.textTheme.bodyLarge),
          if (onRetry != null) ...[
            const SizedBox(height: 16),
            OutlinedButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ],
      ),
    );
  }
}
