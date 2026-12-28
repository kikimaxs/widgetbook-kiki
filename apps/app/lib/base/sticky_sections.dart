import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

class StickySection {
  const StickySection({required this.label, required this.children});

  final String label;
  final List<Widget> children;
}

/// A long list whose title shrinks to one line and stays, with the name of the current section below it.
///
/// The next section pushes the name of the one before out of the way.
class StickySections extends StatelessWidget {
  const StickySections({super.key, required this.title, required this.sections, this.columns});

  final String title;
  final List<StickySection> sections;

  /// The heads of the columns when the rows form a table. They stay below the title.
  final Widget? columns;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    double lines(double size) => MediaQuery.textScalerOf(context).scale(size);
    return CustomScrollView(
      slivers: [
        SliverPersistentHeader(
          pinned: true,
          delegate: _Pinned(
            min: 28 + lines(26),
            max: 52 + lines(36),
            builder: (context, shrunk, _) => ColoredBox(
              color: colors.surface,
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: Semantics(
                    header: true,
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.headlineMedium!.copyWith(fontSize: lerpDouble(28, 19, shrunk)),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (columns != null)
          SliverPersistentHeader(
            pinned: true,
            delegate: _Pinned(
              min: 16 + lines(18),
              max: 16 + lines(18),
              builder: (context, _, _) => ColoredBox(color: colors.surface, child: Center(child: columns)),
            ),
          ),
        for (final section in sections)
          SliverMainAxisGroup(
            slivers: [
              SliverPersistentHeader(
                pinned: true,
                delegate: _Pinned(
                  min: 14 + lines(20),
                  max: 14 + lines(20),
                  builder: (context, _, stuck) => DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHigh,
                      boxShadow: [
                        if (stuck) const BoxShadow(color: Color(0x1F14201B), blurRadius: 6, offset: Offset(0, 3)),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          Expanded(
                            child: Semantics(
                              header: true,
                              child: Text(
                                section.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleMedium!.copyWith(fontSize: 15),
                              ),
                            ),
                          ),
                          Text(
                            '${section.children.length}',
                            style: theme.textTheme.labelMedium!.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              SliverList.list(children: section.children),
            ],
          ),
        const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
      ],
    );
  }
}

class _Pinned extends SliverPersistentHeaderDelegate {
  const _Pinned({required this.min, required this.max, required this.builder});

  final double min;
  final double max;
  final Widget Function(BuildContext context, double shrunk, bool stuck) builder;

  @override
  double get minExtent => min;

  @override
  double get maxExtent => max;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) => SizedBox.expand(
        child: builder(
          context,
          max == min ? 1 : (shrinkOffset / (max - min)).clamp(0, 1),
          overlapsContent || shrinkOffset > 0,
        ),
      );

  @override
  bool shouldRebuild(_Pinned old) => true;
}
