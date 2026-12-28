import 'package:flutter/material.dart';

import 'base_style.dart';

class NavDestination {
  const NavDestination({required this.label, required this.icon, required this.selectedIcon, this.badge = 0});

  final String label;
  final IconData icon;
  final IconData selectedIcon;

  /// A count next to the icon. Nothing is shown for 0.
  final int badge;
}

/// The main menu of an app: a bar at the bottom on a narrow screen, a column at the side on a wide one.
///
/// The [body] keeps its state when the width crosses from one form to the other.
class AdaptiveNavigation extends StatefulWidget {
  const AdaptiveNavigation({
    super.key,
    required this.destinations,
    required this.selected,
    required this.onSelected,
    required this.body,
    this.header,
  }) : assert(destinations.length >= 3 && destinations.length <= 5);

  final List<NavDestination> destinations;
  final int selected;
  final ValueChanged<int> onSelected;
  final Widget body;

  /// Shown above the menu in the wide form, for a logo or a name.
  final Widget? header;

  @override
  State<AdaptiveNavigation> createState() => _AdaptiveNavigationState();
}

class _AdaptiveNavigationState extends State<AdaptiveNavigation> {
  final _bodyKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    // The groups keep the Tab key in the menu until its last item, instead of crossing over to the page and back.
    final body = FocusTraversalGroup(key: _bodyKey, child: widget.body);
    if (!isWide(context)) return Scaffold(body: body, bottomNavigationBar: FocusTraversalGroup(child: _bar(context)));
    return Scaffold(body: Row(children: [FocusTraversalGroup(child: _side(context)), Expanded(child: body)]));
  }

  Widget _bar(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final count = widget.destinations.length;
    return Material(
      color: colors.surfaceContainerLowest,
      shape: Border(top: BorderSide(color: colors.outlineVariant)),
      child: SafeArea(
        top: false,
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          child: Stack(
            children: [
              Row(
                children: [
                  for (final (i, item) in widget.destinations.indexed)
                    Expanded(
                      child: _NavItem(
                        item: item,
                        selected: i == widget.selected,
                        onTap: () => widget.onSelected(i),
                        wide: false,
                      ),
                    ),
                ],
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedAlign(
                    duration: motion(context, 260),
                    curve: Curves.easeOutCubic,
                    alignment: AlignmentDirectional(-1 + 2 * widget.selected / (count - 1), -1),
                    child: FractionallySizedBox(
                      widthFactor: 1 / count,
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: Container(
                          key: const ValueKey('nav-marker'),
                          width: 32,
                          height: 3,
                          decoration: BoxDecoration(
                            color: colors.primary,
                            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(3)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _side(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surfaceContainerLowest,
      shape: BorderDirectional(end: BorderSide(color: colors.outlineVariant)),
      child: SafeArea(
        child: SizedBox(
          width: 232,
          child: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              if (widget.header != null) Padding(padding: const EdgeInsets.fromLTRB(12, 12, 12, 24), child: widget.header),
              for (final (i, item) in widget.destinations.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: _NavItem(
                    item: item,
                    selected: i == widget.selected,
                    onTap: () => widget.onSelected(i),
                    wide: true,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.item, required this.selected, required this.onTap, required this.wide});

  final NavDestination item;
  final bool selected;
  final VoidCallback onTap;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final color = selected ? colors.primary : colors.onSurfaceVariant;
    final icon = AnimatedSwitcher(
      duration: motion(context, 160),
      child: Icon(selected ? item.selectedIcon : item.icon, key: ValueKey(selected), color: color),
    );
    final text = Text(
      item.label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: (wide ? theme.textTheme.labelLarge : theme.textTheme.labelMedium)!.copyWith(color: color),
    );
    final badge = Badge(
      label: Text('${item.badge}'),
      isLabelVisible: item.badge > 0,
      backgroundColor: colors.error,
      child: wide ? null : icon,
    );
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: selected,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: wide
              ? Ink(
                  decoration: BoxDecoration(
                    color: selected ? colors.primaryContainer : null,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: Row(children: [icon, const SizedBox(width: 12), Expanded(child: text), badge]),
                )
              : Padding(
                  padding: const EdgeInsets.fromLTRB(4, 11, 4, 9),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [badge, const SizedBox(height: 4), text]),
                ),
        ),
      ),
    );
  }
}
