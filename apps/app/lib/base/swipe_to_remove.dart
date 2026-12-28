import 'package:flutter/material.dart';

import 'base_style.dart';

/// A row that is removed by swiping it to the left or with its button. The swipe is never the only way.
///
/// Give it a key that belongs to the item. [onRemove] has to take the item out of the list straight away; offer a way
/// back with [showUndo]. For something that cannot be brought back, ask first in [confirm].
class SwipeToRemove extends StatefulWidget {
  const SwipeToRemove({
    required super.key,
    required this.name,
    required this.onRemove,
    required this.child,
    this.confirm,
  });

  final String name;
  final VoidCallback onRemove;
  final Future<bool> Function()? confirm;
  final Widget child;

  @override
  State<SwipeToRemove> createState() => _SwipeToRemoveState();
}

class _SwipeToRemoveState extends State<SwipeToRemove> with SingleTickerProviderStateMixin {
  late final _size = AnimationController(vsync: this, value: 1);
  var _reached = false;
  var _busy = false;

  @override
  void dispose() {
    _size.dispose();
    super.dispose();
  }

  Future<bool> _mayRemove() async {
    if (_busy) return false;
    if (widget.confirm == null) return true;
    _busy = true;
    try {
      return await widget.confirm!();
    } finally {
      _busy = false;
    }
  }

  Future<void> _removeWithButton() async {
    if (!await _mayRemove() || !mounted) return;
    _busy = true;
    await _size.animateBack(0, duration: motion(context, 200), curve: Curves.easeOut);
    if (mounted) widget.onRemove();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SizeTransition(
      sizeFactor: _size,
      child: Dismissible(
        key: const ValueKey('swipe'),
        direction: DismissDirection.endToStart,
        movementDuration: motion(context, 200),
        resizeDuration: MediaQuery.disableAnimationsOf(context) ? null : const Duration(milliseconds: 200),
        confirmDismiss: (_) => _mayRemove(),
        onUpdate: (details) {
          if (details.reached != _reached) setState(() => _reached = details.reached);
        },
        onDismissed: (_) => widget.onRemove(),
        background: AnimatedContainer(
          duration: motion(context, 140),
          color: _reached ? colors.error : colors.surfaceContainerHighest,
          alignment: AlignmentDirectional.centerEnd,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: AnimatedScale(
            duration: motion(context, 140),
            scale: _reached ? 1.2 : 1,
            child: Icon(Icons.delete_outline_rounded, color: _reached ? colors.onError : colors.onSurfaceVariant),
          ),
        ),
        child: Material(
          color: colors.surfaceContainerLowest,
          child: Row(
            children: [
              Expanded(child: widget.child),
              IconButton(
                tooltip: 'Remove ${widget.name}',
                onPressed: _removeWithButton,
                color: colors.onSurfaceVariant,
                icon: const Icon(Icons.close_rounded),
              ),
              const SizedBox(width: 8),
            ],
          ),
        ),
      ),
    );
  }
}

/// Says what was removed and offers to bring it back.
void showUndo(BuildContext context, {required String message, required VoidCallback onUndo}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 6),
        persist: false,
        action: SnackBarAction(label: 'Undo', onPressed: onUndo),
      ),
    );
}
