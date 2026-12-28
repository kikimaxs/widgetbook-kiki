import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import 'base_style.dart';

/// A page with one main action.
///
/// On a narrow screen the action floats at the bottom, folds to its icon while the reader scrolls down and unfolds on
/// the way up. On a wide screen it is a button next to the title. The list ends early enough to stay clear of it.
class FloatingActionPage extends StatefulWidget {
  const FloatingActionPage({
    super.key,
    required this.title,
    required this.actionLabel,
    required this.actionIcon,
    required this.onAction,
    required this.slivers,
  });

  final String title;
  final String actionLabel;
  final IconData actionIcon;
  final VoidCallback onAction;
  final List<Widget> slivers;

  @override
  State<FloatingActionPage> createState() => _FloatingActionPageState();
}

class _FloatingActionPageState extends State<FloatingActionPage> {
  var _open = true;

  bool _onScroll(UserScrollNotification scroll) {
    final open = switch (scroll.direction) {
      ScrollDirection.reverse => false,
      ScrollDirection.forward => true,
      ScrollDirection.idle => _open,
    };
    if (open != _open) setState(() => _open = open);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final wide = isWide(context);
    return Scaffold(
      floatingActionButton: wide
          ? null
          : FloatingActionButton.extended(
              heroTag: null,
              tooltip: _open ? null : widget.actionLabel,
              onPressed: widget.onAction,
              isExtended: _open,
              backgroundColor: colors.primary,
              foregroundColor: colors.onPrimary,
              icon: Icon(widget.actionIcon, semanticLabel: _open ? null : widget.actionLabel),
              label: Text(widget.actionLabel, style: theme.textTheme.labelLarge!.copyWith(color: colors.onPrimary)),
            ),
      body: SafeArea(
        bottom: false,
        child: NotificationListener<UserScrollNotification>(
          onNotification: _onScroll,
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    children: [
                      Expanded(
                        child: Semantics(header: true, child: Text(widget.title, style: theme.textTheme.headlineMedium)),
                      ),
                      if (wide)
                        FilledButton.icon(
                          onPressed: widget.onAction,
                          icon: Icon(widget.actionIcon),
                          label: Text(widget.actionLabel),
                        ),
                    ],
                  ),
                ),
              ),
              ...widget.slivers,
              SliverPadding(
                padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + (wide ? 24 : 96)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
