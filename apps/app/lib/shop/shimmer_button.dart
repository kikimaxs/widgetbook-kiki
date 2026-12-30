import 'dart:async';

import 'package:flutter/material.dart';

/// A filled button that a band of light crosses now and then. For the one buying button of a screen.
///
/// The light stays away when the button is disabled or the reader asked for less motion.
class ShimmerButton extends StatefulWidget {
  const ShimmerButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.every = const Duration(seconds: 3),
  });

  final VoidCallback? onPressed;
  final Widget child;
  final Duration every;

  @override
  State<ShimmerButton> createState() => _ShimmerButtonState();
}

class _ShimmerButtonState extends State<ShimmerButton> with SingleTickerProviderStateMixin {
  late final _sweep = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _schedule();
  }

  @override
  void didUpdateWidget(ShimmerButton old) {
    super.didUpdateWidget(old);
    _schedule();
  }

  void _schedule() {
    _timer?.cancel();
    _timer = null;
    if (widget.onPressed == null || MediaQuery.disableAnimationsOf(context)) {
      _sweep.reset();
      return;
    }
    _timer = Timer.periodic(widget.every, (_) => _sweep.forward(from: 0));
  }

  @override
  void dispose() {
    _timer?.cancel();
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final light = Theme.of(context).colorScheme.onPrimary;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        FilledButton(onPressed: widget.onPressed, child: widget.child),
        Positioned.fill(
          child: IgnorePointer(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: AnimatedBuilder(
                animation: _sweep,
                builder: (context, _) {
                  if (!_sweep.isAnimating) return const SizedBox.shrink();
                  return Align(
                    alignment: Alignment(-2.2 + 4.4 * _sweep.value, 0),
                    child: FractionallySizedBox(
                      widthFactor: 0.4,
                      heightFactor: 1,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: const Alignment(-1, -0.6),
                            end: const Alignment(1, 0.6),
                            colors: [
                              light.withValues(alpha: 0),
                              light.withValues(alpha: 0.42),
                              light.withValues(alpha: 0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}
