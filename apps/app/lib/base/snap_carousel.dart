import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'base_style.dart';

/// Stops a scroll on a whole number of steps, or at the very end, where the last cards share the screen.
class SnapPhysics extends ScrollPhysics {
  const SnapPhysics({required this.step, super.parent});

  final double step;

  @override
  SnapPhysics applyTo(ScrollPhysics? ancestor) => SnapPhysics(step: step, parent: buildParent(ancestor));

  @override
  Simulation? createBallisticSimulation(ScrollMetrics position, double velocity) {
    if (position.outOfRange) return super.createBallisticSimulation(position, velocity);
    final tolerance = toleranceFor(position);
    final push = velocity.abs() < tolerance.velocity ? 0.0 : 0.5 * velocity.sign;
    final aim = position.pixels + push * step;
    final end = position.maxScrollExtent;
    final card = (aim / step).roundToDouble() * step;
    final target = ((end - aim).abs() < (card - aim).abs() ? end : card).clamp(position.minScrollExtent, end);
    if ((target - position.pixels).abs() < tolerance.distance) return null;
    return ScrollSpringSimulation(spring, position.pixels, target, velocity, tolerance: tolerance);
  }

  @override
  bool get allowImplicitScrolling => false;
}

/// A row of cards that always comes to rest with one card at the start.
///
/// Swipe it, drag it with a mouse, press the buttons, or use the arrow keys while it has the focus.
class SnapCarousel extends StatefulWidget {
  const SnapCarousel({
    super.key,
    required this.label,
    required this.itemCount,
    required this.itemBuilder,
    required this.itemWidth,
    required this.height,
    this.gap = 16,
    this.padding = 20,
  }) : assert(padding >= gap);

  final String label;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final double itemWidth;
  final double height;
  final double gap;
  final double padding;

  @override
  State<SnapCarousel> createState() => _SnapCarouselState();
}

class _SnapCarouselState extends State<SnapCarousel> {
  final _scroll = ScrollController();

  /// Changes when the length of the row or of the window does, which the controller does not tell.
  final _length = ValueNotifier(0);
  var _focused = false;

  double get _step => widget.itemWidth + widget.gap;

  @override
  void dispose() {
    _scroll.dispose();
    _length.dispose();
    super.dispose();
  }

  void _move(int by) {
    if (!_scroll.hasClients) return;
    final position = _scroll.position;
    // At the end the offset may lie between two steps.
    final page = position.pixels / _step;
    final next = by > 0 ? (page + 0.01).floor() + 1 : (page - 0.01).ceil() - 1;
    final target = (next * _step).clamp(position.minScrollExtent, position.maxScrollExtent);
    final duration = motion(context, 320);
    if (duration == Duration.zero) {
      _scroll.jumpTo(target);
    } else {
      _scroll.animateTo(target, duration: duration, curve: Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return FocusableActionDetector(
      onShowFocusHighlight: (on) => setState(() => _focused = on),
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.arrowRight): _MoveIntent(1),
        SingleActivator(LogicalKeyboardKey.arrowLeft): _MoveIntent(-1),
      },
      actions: {_MoveIntent: CallbackAction<_MoveIntent>(onInvoke: (intent) => _move(intent.by))},
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            container: true,
            label: widget.label,
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                border: Border.all(color: _focused ? colors.primary : Colors.transparent, width: 2),
                borderRadius: BorderRadius.circular(14),
              ),
              child: SizedBox(
                height: widget.height,
                child: ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context)
                      .copyWith(dragDevices: PointerDeviceKind.values.toSet(), scrollbars: false),
                  child: NotificationListener<ScrollMetricsNotification>(
                    onNotification: (_) {
                      _length.value++;
                      return false;
                    },
                    child: ListView.builder(
                      controller: _scroll,
                      scrollDirection: Axis.horizontal,
                      physics: SnapPhysics(step: _step),
                      // Every card brings its gap along, so the end of the row is known before it has been drawn.
                      padding: EdgeInsetsDirectional.only(start: widget.padding, end: widget.padding - widget.gap),
                      itemExtent: _step,
                      itemCount: widget.itemCount,
                      itemBuilder: (context, i) => Padding(
                        padding: EdgeInsetsDirectional.only(end: widget.gap),
                        child: widget.itemBuilder(context, i),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(widget.padding, 8, widget.padding - 12, 0),
            child: ListenableBuilder(
              listenable: Listenable.merge([_scroll, _length]),
              builder: (context, _) => _Controls(
                scroll: _scroll,
                step: _step,
                count: widget.itemCount,
                onMove: _move,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MoveIntent extends Intent {
  const _MoveIntent(this.by);

  final int by;
}

class _Controls extends StatelessWidget {
  const _Controls({required this.scroll, required this.step, required this.count, required this.onMove});

  final ScrollController scroll;
  final double step;
  final int count;
  final ValueChanged<int> onMove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final ready = scroll.hasClients && scroll.position.hasContentDimensions;
    final offset = ready ? scroll.offset : 0.0;
    final max = ready ? scroll.position.maxScrollExtent : 0.0;
    final atEnd = offset >= max - 1;
    final current = atEnd && max > 0 ? count : ((offset / step).round() + 1).clamp(1, count);
    final progress = max <= 0 ? 0.0 : (offset / max).clamp(0.0, 1.0);
    return Row(
      children: [
        Text('$current of $count', style: theme.textTheme.labelMedium!.copyWith(color: colors.onSurfaceVariant)),
        const SizedBox(width: 16),
        Expanded(
          child: ExcludeSemantics(
            child: SizedBox(
              height: 3,
              child: DecoratedBox(
                decoration: BoxDecoration(color: colors.surfaceContainerHighest, borderRadius: BorderRadius.circular(2)),
                child: Align(
                  alignment: Alignment(-1 + 2 * progress, 0),
                  child: FractionallySizedBox(
                    widthFactor: 1 / count,
                    heightFactor: 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: colors.primary, borderRadius: BorderRadius.circular(2)),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          tooltip: 'Previous',
          onPressed: offset > 1 ? () => onMove(-1) : null,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        IconButton(
          tooltip: 'Next',
          onPressed: atEnd ? null : () => onMove(1),
          icon: const Icon(Icons.arrow_forward_rounded),
        ),
      ],
    );
  }
}
