import 'package:flutter/material.dart';

import 'base_style.dart';

/// Opens a sheet from the bottom on a narrow screen and a dialog in the middle on a wide one.
///
/// Both close with the close button, the scrim, Escape and the back button. The [action] stays in view below the
/// scrolling content and above the keyboard.
Future<T?> showAdaptiveSheet<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
  WidgetBuilder? action,
  bool useRootNavigator = false,
}) {
  final colors = Theme.of(context).colorScheme;
  if (isWide(context)) {
    return showDialog<T>(
      context: context,
      useRootNavigator: useRootNavigator,
      builder: (context) => Dialog(
        backgroundColor: colors.surfaceContainerLowest,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Padding(
            padding: const EdgeInsets.only(top: 16),
            child: _SheetContent(title: title, builder: builder, action: action),
          ),
        ),
      ),
    );
  }
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: useRootNavigator,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: colors.surfaceContainerLowest,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
    clipBehavior: Clip.antiAlias,
    sheetAnimationStyle: AnimationStyle(duration: motion(context, 280), reverseDuration: motion(context, 200)),
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(top: false, child: _SheetContent(title: title, builder: builder, action: action)),
    ),
  );
}

class _SheetContent extends StatelessWidget {
  const _SheetContent({required this.title, required this.builder, required this.action});

  final String title;
  final WidgetBuilder builder;
  final WidgetBuilder? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 8, 8),
          child: Row(
            children: [
              Expanded(child: Semantics(header: true, child: Text(title, style: theme.textTheme.titleLarge))),
              IconButton(
                tooltip: 'Close',
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: Builder(builder: builder),
          ),
        ),
        if (action != null)
          DecoratedBox(
            decoration: BoxDecoration(border: Border(top: BorderSide(color: theme.colorScheme.outlineVariant))),
            child: Padding(padding: const EdgeInsets.fromLTRB(20, 12, 20, 16), child: Builder(builder: action!)),
          ),
      ],
    );
  }
}
