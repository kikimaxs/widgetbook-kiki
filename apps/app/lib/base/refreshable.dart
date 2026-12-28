import 'package:flutter/material.dart';

/// A list that is brought up to date by pulling it down or with the button at its top.
///
/// When [onRefresh] throws an [Exception], the old content stays and the line at the top of the list says so.
class Refreshable extends StatefulWidget {
  const Refreshable({super.key, required this.status, required this.onRefresh, required this.slivers});

  /// How fresh the content is, such as 'Updated at 9:41'.
  final String status;
  final Future<void> Function() onRefresh;
  final List<Widget> slivers;

  @override
  State<Refreshable> createState() => _RefreshableState();
}

class _RefreshableState extends State<Refreshable> {
  Future<void>? _running;
  var _failed = false;

  /// Pulling while the button is at work joins the same refresh instead of starting a second one.
  Future<void> _refresh() => _running ??= _run();

  Future<void> _run() async {
    var failed = false;
    // Lets [_running] be set before the first rebuild.
    await Future<void>.value();
    if (mounted) setState(() => _failed = false);
    try {
      await widget.onRefresh();
    } on Exception {
      failed = true;
    } finally {
      _running = null;
      if (mounted) setState(() => _failed = failed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final busy = _running != null;
    return RefreshIndicator(
      onRefresh: _refresh,
      color: colors.primary,
      backgroundColor: colors.surfaceContainerLowest,
      child: CustomScrollView(
        // A short list has to be able to move too, or it could not be pulled.
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 8, 4),
            sliver: SliverToBoxAdapter(
              // With large letters the button goes below the text.
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      busy
                          ? 'Updating…'
                          : _failed
                              ? 'Could not update. This is the last list.'
                              : widget.status,
                      style: theme.textTheme.bodyMedium!.copyWith(
                        color: _failed && !busy ? colors.error : colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: busy ? null : _refresh,
                    icon: const Icon(Icons.refresh_rounded, size: 20),
                    label: Text(_failed && !busy ? 'Try again' : 'Refresh'),
                  ),
                ],
              ),
            ),
          ),
          ...widget.slivers,
        ],
      ),
    );
  }
}
