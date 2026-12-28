import 'dart:async';

import 'package:flutter/material.dart';

import '../adaptive_navigation.dart';
import '../adaptive_sheet.dart';
import '../base_style.dart';
import '../floating_action_page.dart';
import '../refreshable.dart';
import '../skeleton.dart';
import '../snap_carousel.dart';
import '../sticky_sections.dart';
import '../swipe_to_remove.dart';
import 'library.dart';

/// How long the made-up server takes to answer.
const answerTime = Duration(milliseconds: 1400);

class SheetDemo extends StatefulWidget {
  const SheetDemo({super.key});

  @override
  State<SheetDemo> createState() => _SheetDemoState();
}

class _SheetDemoState extends State<SheetDemo> {
  final _due = {for (final (i, book) in books.skip(5).take(3).indexed) book: DateTime(2027, 1, 11 + 3 * i)};

  Future<void> _renew(Book book) async {
    final due = _due[book]!;
    DateTime until(int weeks) => DateTime(due.year, due.month, due.day + 7 * weeks);
    // The options and the button below them change together.
    final picked = ValueNotifier(2);
    final renewed = await showAdaptiveSheet<bool>(
      context,
      title: 'Renew this loan',
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${book.title} is due on ${dayOf(due)}.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 12),
          ValueListenableBuilder(
            valueListenable: picked,
            builder: (context, value, _) => RadioGroup<int>(
              groupValue: value,
              onChanged: (value) => picked.value = value!,
              child: Column(
                children: [
                  for (final (option, name) in [(1, '1 week'), (2, '2 weeks'), (4, '4 weeks')])
                    RadioListTile<int>(
                      contentPadding: EdgeInsets.zero,
                      value: option,
                      title: Text(name),
                      subtitle: Text('Until ${dayOf(until(option))}'),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const TextField(
            minLines: 2,
            maxLines: 4,
            decoration: InputDecoration(labelText: 'Note for the desk (optional)', alignLabelWithHint: true),
          ),
        ],
      ),
      action: (context) => ValueListenableBuilder(
        valueListenable: picked,
        builder: (context, value, _) => FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text('Renew until ${dayOf(until(value))}'),
        ),
      ),
    );
    if (renewed == true && mounted) setState(() => _due[book] = until(picked.value));
  }

  @override
  Widget build(BuildContext context) => DemoPage(
        child: ListView(
          children: [
            const PageTitle('Your loans'),
            RowGroup(
              children: [
                for (final MapEntry(key: book, value: due) in _due.entries)
                  BookRow(
                    book,
                    note: 'Due ${dayOf(due)}',
                    trailing: OutlinedButton(
                      onPressed: () => _renew(book),
                      child: Text('Renew', semanticsLabel: 'Renew ${book.title}'),
                    ),
                  ),
              ],
            ),
          ],
        ),
      );
}

class NavigationDemo extends StatefulWidget {
  const NavigationDemo({super.key});

  @override
  State<NavigationDemo> createState() => _NavigationDemoState();
}

class _NavigationDemoState extends State<NavigationDemo> {
  var _page = 0;
  var _query = '';
  var _reminders = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final query = _query.trim().toLowerCase();
    final found = [
      for (final book in books)
        if ('${book.title} ${book.author}'.toLowerCase().contains(query)) book,
    ];
    return AdaptiveNavigation(
      selected: _page,
      onSelected: (page) => setState(() => _page = page),
      header: Text('Harbour Library', style: theme.textTheme.titleLarge),
      destinations: const [
        NavDestination(label: 'Home', icon: Icons.home_outlined, selectedIcon: Icons.home_rounded),
        NavDestination(label: 'Search', icon: Icons.search_rounded, selectedIcon: Icons.manage_search_rounded),
        NavDestination(label: 'Loans', icon: Icons.book_outlined, selectedIcon: Icons.book_rounded, badge: 2),
        NavDestination(label: 'Account', icon: Icons.person_outline_rounded, selectedIcon: Icons.person_rounded),
      ],
      body: IndexedStack(
        index: _page,
        children: [
          _list([
            const PageTitle('New this week'),
            RowGroup(children: [for (final book in books.take(6)) BookRow(book, note: book.shelf)]),
          ]),
          _list([
            const PageTitle('Search'),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: TextField(
                onChanged: (value) => setState(() => _query = value),
                decoration: const InputDecoration(labelText: 'Title or author', prefixIcon: Icon(Icons.search_rounded)),
              ),
            ),
            if (found.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text('No book matches “$_query”.', style: theme.textTheme.bodyLarge),
              )
            else
              RowGroup(children: [for (final book in found) BookRow(book, note: book.shelf)]),
          ]),
          _list([
            const PageTitle('Loans'),
            RowGroup(
              children: [
                BookRow(books[5], note: 'Overdue since 21 Dec', noteColor: theme.colorScheme.error),
                BookRow(books[8], note: 'Due tomorrow', noteColor: theme.colorScheme.secondary),
                BookRow(books[13], note: 'Due 17 Jan'),
              ],
            ),
          ]),
          _list([
            const PageTitle('Account'),
            RowGroup(
              indent: 20,
              children: [
                const ListTile(
                  contentPadding: EdgeInsets.symmetric(horizontal: 20),
                  title: Text('Card number'),
                  subtitle: Text('2041 7730'),
                ),
                SwitchListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                  title: const Text('Remind me before a book is due'),
                  value: _reminders,
                  onChanged: (value) => setState(() => _reminders = value),
                ),
              ],
            ),
          ]),
        ],
      ),
    );
  }

  Widget _list(List<Widget> children) => SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(padding: const EdgeInsets.only(bottom: 24), children: children),
          ),
        ),
      );
}

class SnapDemo extends StatelessWidget {
  const SnapDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final wide = isWide(context);
    final width = wide ? 208.0 : 232.0;
    double lines(double size) => MediaQuery.textScalerOf(context).scale(size);
    return DemoPage(
      maxWidth: 1040,
      child: ListView(
        children: [
          const PageTitle('Picked by the desk'),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Text('Eight books our librarians keep recommending.', style: theme.textTheme.bodyLarge),
          ),
          SnapCarousel(
            label: 'Picked by the desk',
            itemCount: 8,
            itemWidth: width,
            // The cover, its shadow, and room for a title of two lines and the author.
            height: Cover.heightFor(width) + 24 + lines(42) + lines(20),
            itemBuilder: (context, i) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Cover(books[i], width: width),
                const SizedBox(height: 14),
                Text(
                  books[i].title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium,
                ),
                Text(
                  books[i].author,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium!.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SwipeDemo extends StatefulWidget {
  const SwipeDemo({super.key});

  @override
  State<SwipeDemo> createState() => _SwipeDemoState();
}

class _SwipeDemoState extends State<SwipeDemo> {
  final _holds = [books[1], books[4], books[10], books[12], books[14]];
  static final _places = {books[1]: 2, books[10]: 5, books[12]: 3, books[14]: 8};

  /// Waits at the desk. Giving it up cannot be undone, because the next reader gets it.
  static final _ready = books[4];

  void _remove(Book book) {
    final index = _holds.indexOf(book);
    if (index < 0) return;
    setState(() => _holds.removeAt(index));
    if (book == _ready) return;
    showUndo(
      context,
      message: 'Hold on ${book.title} removed',
      onUndo: () {
        if (mounted) setState(() => _holds.insert(index.clamp(0, _holds.length), book));
      },
    );
  }

  Future<bool> _ask(Book book) async =>
      await showAdaptiveSheet<bool>(
        context,
        title: 'Give up this book?',
        builder: (context) => Text(
          '${book.title} is waiting for you at the desk. If you give it up, it goes to the next reader.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        action: (context) => FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Give it up'),
        ),
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DemoPage(
      child: ListView(
        padding: const EdgeInsets.only(bottom: 96),
        children: [
          const PageTitle('Your holds'),
          if (_holds.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text('You have no books on hold.', style: theme.textTheme.bodyLarge),
            )
          else
            RowGroup(
              children: [
                for (final book in _holds)
                  SwipeToRemove(
                    key: ValueKey(book.title),
                    name: book.title,
                    confirm: book == _ready ? () => _ask(book) : null,
                    onRemove: () => _remove(book),
                    child: BookRow(
                      book,
                      note: book == _ready ? 'Ready at the desk' : 'Number ${_places[book]} in line',
                      noteColor: book == _ready ? theme.colorScheme.primary : null,
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class RefreshDemo extends StatefulWidget {
  const RefreshDemo({super.key, this.offline = false});

  final bool offline;

  @override
  State<RefreshDemo> createState() => _RefreshDemoState();
}

class _RefreshDemoState extends State<RefreshDemo> {
  final _places = [4, 9, 2, 6];
  var _minute = 41;

  /// Every answer moves the lines on by one reader.
  Future<void> _refresh() async {
    await Future<void>.delayed(answerTime);
    if (widget.offline) throw Exception('offline');
    if (!mounted) return;
    setState(() {
      _minute++;
      for (final (i, place) in _places.indexed) {
        if (place > 1) _places[i] = place - 1;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DemoPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PageTitle('Waiting lines'),
          Expanded(
            child: Refreshable(
              status: 'Updated at ${9 + _minute ~/ 60}:${'${_minute % 60}'.padLeft(2, '0')}',
              onRefresh: _refresh,
              slivers: [
                SliverToBoxAdapter(
                  child: RowGroup(
                    children: [
                      for (final (i, place) in _places.indexed)
                        BookRow(
                          books[9 + i],
                          note: place == 1 ? 'You are next' : '${place - 1} ${place == 2 ? 'reader' : 'readers'} before you',
                          noteColor: place == 1 ? theme.colorScheme.primary : null,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SkeletonDemo extends StatefulWidget {
  const SkeletonDemo({super.key, this.answer = LoadState.ready});

  /// What the made-up server sends back.
  final LoadState answer;

  @override
  State<SkeletonDemo> createState() => _SkeletonDemoState();
}

class _SkeletonDemoState extends State<SkeletonDemo> {
  var _state = LoadState.loading;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _wait();
  }

  @override
  void didUpdateWidget(SkeletonDemo old) {
    super.didUpdateWidget(old);
    if (old.answer != widget.answer) _wait();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _wait() {
    _state = LoadState.loading;
    _timer?.cancel();
    _timer = Timer(answerTime, () => setState(() => _state = widget.answer));
  }

  void _load() => setState(_wait);

  @override
  Widget build(BuildContext context) => DemoPage(
        child: ListView(
          children: [
            const PageTitle('New this week'),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: _state == LoadState.loading ? null : _load,
                  icon: const Icon(Icons.replay_rounded, size: 20),
                  label: const Text('Load again'),
                ),
              ),
            ),
            SkeletonLoader(
              state: _state,
              skeleton: RowGroup(
                children: [
                  for (final width in [168.0, 92.0, 140.0, 124.0]) BookRow.skeleton(context, titleWidth: width),
                ],
              ),
              builder: (context) =>
                  RowGroup(children: [for (final book in books.take(4)) BookRow(book, note: book.shelf)]),
              emptyText: 'No new books this week. The next delivery is on Friday.',
              failedText: 'The list did not load. Check your connection and try again.',
              onRetry: _load,
            ),
          ],
        ),
      );
}

class FloatingActionDemo extends StatefulWidget {
  const FloatingActionDemo({super.key});

  @override
  State<FloatingActionDemo> createState() => _FloatingActionDemoState();
}

class _FloatingActionDemoState extends State<FloatingActionDemo> {
  final _notes = [
    ('Counting Swifts', 'They sleep on the wing. Page 41.'),
    ('Bread for Forty', 'Try the rye with half the salt.'),
    ('The Night Ferry', 'The captain knew from the start?'),
    ('How Maps Lie', 'Look up the 1884 harbour map.'),
    ('An Orchard Year', 'Prune before the sap rises.'),
    ('Small Repairs', 'Bone glue, not wood glue, for the chair.'),
    ('Tuning by Ear', 'Start from the A below middle C.'),
    ('The Salt Road', 'Reread the chapter on wells.'),
    ('Winter Radio', 'The last broadcast is on page 212.'),
    ('Moss', 'Check the north wall after rain.'),
  ];

  Future<void> _add() async {
    final note = await showAdaptiveSheet<String>(context, title: 'New note', builder: (_) => const _NoteForm());
    if (note != null && mounted) setState(() => _notes.insert(0, ('Just now', note)));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return FloatingActionPage(
      title: 'Reading notes',
      actionLabel: 'Add note',
      actionIcon: Icons.edit_rounded,
      onAction: _add,
      slivers: [
        SliverToBoxAdapter(
          child: RowGroup(
            indent: 20,
            children: [
              for (final (book, note) in _notes)
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                  title: Text(note, style: Theme.of(context).textTheme.bodyLarge),
                  subtitle: Text(book, style: TextStyle(color: colors.onSurfaceVariant)),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _NoteForm extends StatefulWidget {
  const _NoteForm();

  @override
  State<_NoteForm> createState() => _NoteFormState();
}

class _NoteFormState extends State<_NoteForm> {
  final _text = TextEditingController();
  var _missing = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _save() {
    final note = _text.text.trim();
    if (note.isEmpty) return setState(() => _missing = true);
    Navigator.of(context).pop(note);
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _text,
            autofocus: true,
            minLines: 3,
            maxLines: 5,
            onChanged: (_) {
              if (_missing) setState(() => _missing = false);
            },
            decoration: InputDecoration(
              labelText: 'Your note',
              alignLabelWithHint: true,
              errorText: _missing ? 'Write something first' : null,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _save, child: const Text('Save note')),
        ],
      );
}

class StickyDemo extends StatelessWidget {
  const StickyDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final letters = <String, List<Book>>{};
    for (final book in books) {
      letters.putIfAbsent(book.author.split(' ').last[0], () => []).add(book);
    }
    return DemoPage(
      maxWidth: 1040,
      child: StickySections(
        title: 'Catalogue',
        columns: wide ? const _TableLine(cells: ['Title', 'Author', 'Shelf', 'Status'], head: true) : null,
        sections: [
          for (final MapEntry(key: letter, value: shelf) in letters.entries)
            StickySection(
              label: letter,
              children: [
                for (final book in shelf)
                  wide ? _tableRow(context, book) : _row(context, book, last: book == shelf.last),
              ],
            ),
        ],
      ),
    );
  }

  static String _status(Book book) => book.available ? 'On the shelf' : 'On loan';

  Widget _row(BuildContext context, Book book, {required bool last}) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surfaceContainerLowest,
      child: Column(
        children: [
          BookRow(book, note: '${book.shelf} · ${_status(book)}'),
          if (!last) Divider(height: 1, thickness: 1, indent: 80, color: colors.outlineVariant),
        ],
      ),
    );
  }

  Widget _tableRow(BuildContext context, Book book) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        border: Border(bottom: BorderSide(color: colors.outlineVariant)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: _TableLine(cells: [book.title, book.author, book.shelf, _status(book)]),
      ),
    );
  }
}

class _TableLine extends StatelessWidget {
  const _TableLine({required this.cells, this.head = false});

  final List<String> cells;
  final bool head;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          for (final (i, cell) in cells.indexed)
            Expanded(
              flex: const [4, 3, 2, 2][i],
              child: Text(
                cell,
                maxLines: head ? 1 : null,
                style: head
                    ? theme.textTheme.labelMedium!.copyWith(color: muted)
                    : i == 0
                        ? theme.textTheme.titleMedium
                        : theme.textTheme.bodyMedium!.copyWith(color: muted),
              ),
            ),
        ],
      ),
    );
  }
}
