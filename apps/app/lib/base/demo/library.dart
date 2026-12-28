import 'package:flutter/material.dart';

import '../skeleton.dart';

/// The books of a made-up town library. Titles and names are invented.
class Book {
  const Book(this.title, this.author, this.shelf, this.cover, {this.available = true});

  final String title;
  final String author;

  /// Where it stands: the class number and the first letters of the author.
  final String shelf;

  /// Which of the painted covers it wears.
  final int cover;
  final bool available;
}

const books = [
  Book('A Field Guide to Fog', 'Ines Abara', '551.5 ABA', 0),
  Book('Low Water', 'Tomas Adeyemi', 'F ADE', 1, available: false),
  Book('The Quiet Engine', 'Mira Ansel', '621.4 ANS', 2),
  Book('Bread for Forty', 'Lotte Bakker', '641.8 BAK', 3),
  Book('Nine Bridges', 'Samir Belo', '624.2 BEL', 4, available: false),
  Book('Letters to a Lighthouse', 'Oona Brandt', 'F BRA', 5),
  Book('Counting Swifts', 'Wen Caro', '598.7 CAR', 6),
  Book('Clay, Ash, Glaze', 'Petra Costa', '738.1 COS', 7),
  Book('The Night Ferry', 'Jonah Dace', 'F DAC', 1),
  Book('Small Repairs', 'Aiko Dalen', '643.7 DAL', 4),
  Book('Moss', 'Ruben Edo', '588.2 EDO', 6, available: false),
  Book('How Maps Lie', 'Farah Elling', '912.0 ELL', 0),
  Book('Winter Radio', 'Kit Farrow', 'F FAR', 2),
  Book('The Salt Road', 'Amara Finch', '910.4 FIN', 3),
  Book('Tuning by Ear', 'Noor Galan', '786.2 GAL', 5),
  Book('An Orchard Year', 'Peder Holm', '634.1 HOL', 7),
];

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

String dayOf(DateTime date) => '${date.day} ${_months[date.month - 1]}';

/// A painted cover with the title set on it. It is only a picture: the title is always written next to it as well.
class Cover extends StatelessWidget {
  const Cover(this.book, {super.key, required this.width});

  final Book book;
  final double width;

  static double heightFor(double width) => width * 1.46;

  static const _papers = [
    (Color(0xFF2F5D73), Color(0xFFDCE7E4)),
    (Color(0xFF13344A), Color(0xFFE9B44C)),
    (Color(0xFFB23620), Color(0xFFF3E3CF)),
    (Color(0xFFE2A93B), Color(0xFF4A2B18)),
    (Color(0xFF274B3E), Color(0xFFD9C27A)),
    (Color(0xFFE6E0D2), Color(0xFFB23620)),
    (Color(0xFF7FA08C), Color(0xFF14201B)),
    (Color(0xFF70412E), Color(0xFFE8CDB4)),
  ];

  @override
  Widget build(BuildContext context) {
    final (paper, ink) = _papers[book.cover];
    return ExcludeSemantics(
      child: Container(
        width: width,
        height: heightFor(width),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: paper,
          borderRadius: BorderRadius.horizontal(
            left: Radius.circular(width * 0.02),
            right: Radius.circular(width * 0.05),
          ),
          boxShadow: [BoxShadow(color: const Color(0x3314201B), blurRadius: width * 0.07, offset: Offset(0, width * 0.03))],
        ),
        child: CustomPaint(
          painter: _CoverPainter(book.cover, ink),
          child: width < 80
              ? null
              : Padding(
                  padding: EdgeInsets.fromLTRB(width * 0.12, width * 0.1, width * 0.08, 0),
                  child: Text(
                    book.title,
                    maxLines: 3,
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(
                      color: ink,
                      fontSize: width * 0.115,
                      height: 1.08,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

class _CoverPainter extends CustomPainter {
  const _CoverPainter(this.kind, this.ink);

  final int kind;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100);
    final fill = Paint()..color = ink;
    final line = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    switch (kind) {
      case 0: // Banks of fog.
        for (var i = 0; i < 6; i++) {
          final y = 78.0 + i * 11;
          canvas.drawLine(Offset(12.0 + (i * 23) % 31, y), Offset(88.0 - (i * 17) % 27, y), line);
        }
      case 1: // A moon over the water.
        canvas.drawCircle(const Offset(62, 82), 17, fill);
        for (var i = 0; i < 4; i++) {
          canvas.drawLine(Offset(44.0 + i * 5, 112.0 + i * 8), Offset(80.0 - i * 4, 112.0 + i * 8), line);
        }
      case 2: // Rings of a wheel.
        for (final r in [36.0, 25.0, 14.0]) {
          canvas.drawCircle(const Offset(52, 100), r, line);
        }
        canvas.drawCircle(const Offset(52, 100), 5, fill);
      case 3: // Loaves on a shelf.
        for (var i = 0; i < 3; i++) {
          canvas.drawRRect(
            RRect.fromRectAndCorners(
              Rect.fromLTWH(12, 74.0 + i * 22, 58.0 + (i * 13) % 20, 15),
              topLeft: const Radius.circular(12),
              topRight: const Radius.circular(12),
            ),
            fill,
          );
        }
      case 4: // The arches of a bridge.
        canvas.drawRect(const Rect.fromLTWH(0, 88, 100, 8), fill);
        for (var i = 0; i < 3; i++) {
          canvas.drawArc(Rect.fromLTWH(4.0 + i * 32, 100, 28, 60), 3.1416, 3.1416, false, line);
        }
      case 5: // A lighthouse and its beam.
        canvas.drawPath(
          Path()
            ..moveTo(28, 146)
            ..lineTo(34, 80)
            ..lineTo(46, 80)
            ..lineTo(52, 146)
            ..close(),
          fill,
        );
        canvas.drawPath(
          Path()
            ..moveTo(48, 74)
            ..lineTo(100, 60)
            ..lineTo(100, 92)
            ..close(),
          Paint()..color = ink.withValues(alpha: 0.35),
        );
        canvas.drawRect(const Rect.fromLTWH(34, 68, 12, 10), fill);
      case 6: // Birds.
        for (final (x, y, s) in [(24.0, 84.0, 13.0), (58.0, 74.0, 10.0), (48.0, 104.0, 16.0), (76.0, 122.0, 9.0)]) {
          canvas.drawPath(
            Path()
              ..moveTo(x - s, y - s * 0.4)
              ..quadraticBezierTo(x - s * 0.3, y - s * 0.6, x, y)
              ..quadraticBezierTo(x + s * 0.3, y - s * 0.6, x + s, y - s * 0.4),
            line,
          );
        }
      case 7: // A pot.
        canvas.drawPath(
          Path()
            ..moveTo(38, 74)
            ..lineTo(62, 74)
            ..cubicTo(58, 88, 84, 92, 78, 116)
            ..cubicTo(74, 132, 26, 132, 22, 116)
            ..cubicTo(16, 92, 42, 88, 38, 74)
            ..close(),
          fill,
        );
    }
    canvas.restore();
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width * 0.045, size.height), Paint()..color = const Color(0x2E000000));
  }

  @override
  bool shouldRepaint(_CoverPainter old) => old.kind != kind || old.ink != ink;
}

/// A book in a list: cover, title, author, and a line of [note].
class BookRow extends StatelessWidget {
  const BookRow(this.book, {super.key, this.note, this.noteColor, this.trailing, this.onTap});

  final Book book;
  final String? note;
  final Color? noteColor;
  final Widget? trailing;
  final VoidCallback? onTap;

  static const _padding = EdgeInsets.symmetric(horizontal: 20, vertical: 12);
  static const _cover = 44.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final row = Padding(
      padding: _padding,
      child: Row(
        children: [
          Cover(book, width: _cover),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(book.title, style: theme.textTheme.titleMedium),
                Text(book.author, style: theme.textTheme.bodyMedium!.copyWith(color: muted)),
                if (note != null)
                  Text(note!, style: theme.textTheme.bodyMedium!.copyWith(color: noteColor ?? muted)),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    );
    return onTap == null ? row : InkWell(onTap: onTap, child: row);
  }

  /// The outline of a row with a note, as tall as the real one.
  static Widget skeleton(BuildContext context, {double titleWidth = 150}) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: _padding,
      child: Row(
        children: [
          Bone(width: _cover, height: Cover.heightFor(_cover), radius: 3),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Bone.line(context, text.titleMedium!, width: titleWidth),
                Bone.line(context, text.bodyMedium!, width: 96),
                Bone.line(context, text.bodyMedium!, width: 72),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Rows on a white sheet with hairlines between them.
class RowGroup extends StatelessWidget {
  const RowGroup({super.key, required this.children, this.indent = 80});

  final List<Widget> children;

  /// Where the hairlines start: at the text of the rows. A [BookRow] has its cover before it.
  final double indent;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surfaceContainerLowest,
      shape: Border.symmetric(horizontal: BorderSide(color: colors.outlineVariant)),
      child: Column(
        children: [
          for (final (i, child) in children.indexed) ...[
            if (i > 0) Divider(height: 1, thickness: 1, indent: indent, color: colors.outlineVariant),
            child,
          ],
        ],
      ),
    );
  }
}

class PageTitle extends StatelessWidget {
  const PageTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
        child: Semantics(header: true, child: Text(text, style: Theme.of(context).textTheme.headlineMedium)),
      );
}

/// A page whose content does not run wider than is comfortable to read.
class DemoPage extends StatelessWidget {
  const DemoPage({super.key, required this.child, this.maxWidth = 720});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          bottom: false,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(constraints: BoxConstraints(maxWidth: maxWidth), child: child),
          ),
        ),
      );
}
